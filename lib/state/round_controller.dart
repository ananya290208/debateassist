import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/msdl_config.dart';
import '../data/sample_rounds.dart';
import '../models/debate_models.dart';
import '../utils/scoring.dart';
import '../utils/sound_alert.dart';

class RoundController extends ChangeNotifier {
  static const String storageKey = 'msdl_debate_judge_assistant_flutter_v1';

  RoundState _state = createInitialRoundState(DebateFormat.ld);
  bool _isSpeechRunning = false;
  SideKey? _runningPrepSide;
  Timer? _speechTimer;
  Timer? _prepTimer;
  int _revision = 0;

  RoundState get state => _state;
  bool get isSpeechRunning => _isSpeechRunning;
  SideKey? get runningPrepSide => _runningPrepSide;

  /// Incremented on bulk replacements (load from storage, load sample, reset, format switch)
  /// so TextFormFields can re-sync cleanly without breaking cursor position on normal edits.
  int get revision => _revision;

  FormatDefinition get config => kFormatConfigs[_state.format]!;

  int get safeSpeechIndex =>
      _state.activeSpeechIndex.clamp(0, config.speeches.length - 1);

  SpeechStage get activeSpeech => config.speeches[safeSpeechIndex];

  Future<void> init() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(storageKey);
      if (raw == null || raw.isEmpty) return;

      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return;

      final format =
          decoded['format'] == 'pf' ? DebateFormat.pf : DebateFormat.ld;
      final base = createInitialRoundState(format);
      final cfg = kFormatConfigs[format]!;

      final side1Raw = decoded['side1'];
      final side2Raw = decoded['side2'];
      final side1 = side1Raw is Map<String, dynamic>
          ? SideData.fromJson(side1Raw, defaultRubric: kDefaultRubricScores)
          : base.side1;
      final side2 = side2Raw is Map<String, dynamic>
          ? SideData.fromJson(side2Raw, defaultRubric: kDefaultRubricScores)
          : base.side2;

      final speechDone = <String, bool>{};
      if (decoded['speechDone'] is Map) {
        (decoded['speechDone'] as Map).forEach((k, v) {
          if (k is String && v is bool) speechDone[k] = v;
        });
      }

      final speechNotes = <String, String>{};
      if (decoded['speechNotes'] is Map) {
        (decoded['speechNotes'] as Map).forEach((k, v) {
          if (k is String && v is String) speechNotes[k] = v;
        });
      }

      final prepRaw = decoded['prepRemaining'];
      final prepMap = <SideKey, int>{
        SideKey.side1: cfg.defaultPrepSeconds,
        SideKey.side2: cfg.defaultPrepSeconds,
      };
      if (prepRaw is Map) {
        if (prepRaw['side1'] is num) {
          prepMap[SideKey.side1] = (prepRaw['side1'] as num).toInt().clamp(0, 3600);
        }
        if (prepRaw['side2'] is num) {
          prepMap[SideKey.side2] = (prepRaw['side2'] as num).toInt().clamp(0, 3600);
        }
      }

      final activeIdx = (decoded['activeSpeechIndex'] is num)
          ? (decoded['activeSpeechIndex'] as num)
              .toInt()
              .clamp(0, cfg.speeches.length - 1)
          : 0;
      final remaining = (decoded['speechTimeRemaining'] is num)
          ? (decoded['speechTimeRemaining'] as num).toInt().clamp(0, 3600)
          : cfg.speeches[activeIdx].durationSeconds;

      SideKey? winner;
      if (decoded['winner'] == 'side1') winner = SideKey.side1;
      if (decoded['winner'] == 'side2') winner = SideKey.side2;

      _state = RoundState(
        format: format,
        division: DivisionLabel.fromKey(decoded['division'] as String?),
        roundNumber: (decoded['roundNumber'] as String?) ?? base.roundNumber,
        roomNumber: (decoded['roomNumber'] as String?) ?? '',
        resolution: (decoded['resolution'] as String?) ?? base.resolution,
        side1: side1.speakers.length == cfg.speakersPerSide ? side1 : base.side1,
        side2: side2.speakers.length == cfg.speakersPerSide ? side2 : base.side2,
        activeSpeechIndex: activeIdx,
        speechTimeRemaining: remaining,
        speechDone: speechDone,
        speechNotes: speechNotes,
        prepRemaining: prepMap,
        audioBeepEnabled: (decoded['audioBeepEnabled'] as bool?) ?? true,
        winner: winner,
        rfd: (decoded['rfd'] as String?) ?? '',
        side1Feedback: (decoded['side1Feedback'] as String?) ?? '',
        side2Feedback: (decoded['side2Feedback'] as String?) ?? '',
        lastSavedAt: decoded['lastSavedAt'] as String?,
      );
      _revision++;
      notifyListeners();
    } catch (_) {
      // Fall back safely to initial state
    }
  }

  Future<void> _persist() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(storageKey, jsonEncode(_state.toJson()));
    } catch (_) {
      // Ignore storage failure
    }
  }

  void _update(RoundState next, {bool bumpRevision = false}) {
    _state = next.copyWith(lastSavedAt: formatCurrentTimestamp());
    if (bumpRevision) _revision++;
    notifyListeners();
    unawaited(_persist());
  }

  void _stopAllTimers() {
    _speechTimer?.cancel();
    _speechTimer = null;
    _isSpeechRunning = false;
    _prepTimer?.cancel();
    _prepTimer = null;
    _runningPrepSide = null;
  }

  void changeFormat(DebateFormat newFormat) {
    if (newFormat == _state.format) return;
    _stopAllTimers();

    final oldCfg = kFormatConfigs[_state.format]!;
    final nextCfg = kFormatConfigs[newFormat]!;

    List<SpeakerEntry> adaptSpeakers(SideKey side) {
      final label = side == SideKey.side1 ? nextCfg.side1Name : nextCfg.side2Name;
      final existing = _state.sideData(side).speakers;
      if (nextCfg.speakersPerSide == 1) {
        final first = existing.isNotEmpty
            ? existing.first
            : createSpeaker('${side.name}-s1', '$label Debater');
        return [first.copyWith(slotLabel: '$label Debater')];
      }
      final first = existing.isNotEmpty
          ? existing[0]
          : createSpeaker('${side.name}-s1', '$label Speaker 1');
      final second = existing.length > 1
          ? existing[1]
          : createSpeaker('${side.name}-s2', '$label Speaker 2');
      return [
        first.copyWith(slotLabel: '$label Speaker 1'),
        second.copyWith(slotLabel: '$label Speaker 2'),
      ];
    }

    final shouldReplaceRes = _state.resolution.trim().isEmpty ||
        oldCfg.topicPresets.contains(_state.resolution);

    _update(
      _state.copyWith(
        format: newFormat,
        resolution: shouldReplaceRes ? nextCfg.topicPresets.first : _state.resolution,
        side1: _state.side1.copyWith(speakers: adaptSpeakers(SideKey.side1)),
        side2: _state.side2.copyWith(speakers: adaptSpeakers(SideKey.side2)),
        activeSpeechIndex: 0,
        speechTimeRemaining: nextCfg.speeches.first.durationSeconds,
        speechDone: const {},
        speechNotes: const {},
        prepRemaining: {
          SideKey.side1: nextCfg.defaultPrepSeconds,
          SideKey.side2: nextCfg.defaultPrepSeconds,
        },
        clearWinner: true,
      ),
      bumpRevision: true,
    );
  }

  void setDivision(Division division) =>
      _update(_state.copyWith(division: division));

  void setRoundNumber(String value) =>
      _update(_state.copyWith(roundNumber: value));

  void setRoomNumber(String value) =>
      _update(_state.copyWith(roomNumber: value));

  void setResolution(String value, {bool fromPreset = false}) =>
      _update(_state.copyWith(resolution: value), bumpRevision: fromPreset);

  void toggleAudioBeep() =>
      _update(_state.copyWith(audioBeepEnabled: !_state.audioBeepEnabled));

  void testBeep() => playEndOfTimeBeep();

  void toggleSpeechTimer() {
    if (_isSpeechRunning) {
      _speechTimer?.cancel();
      _speechTimer = null;
      _isSpeechRunning = false;
      notifyListeners();
      unawaited(_persist());
      return;
    }
    if (_state.speechTimeRemaining <= 0) return;

    // Pause any running prep timer
    _prepTimer?.cancel();
    _prepTimer = null;
    _runningPrepSide = null;

    _isSpeechRunning = true;
    notifyListeners();

    _speechTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_state.speechTimeRemaining <= 1) {
        _speechTimer?.cancel();
        _speechTimer = null;
        _isSpeechRunning = false;
        if (_state.audioBeepEnabled) {
          playEndOfTimeBeep();
        }
        final activeId = activeSpeech.id;
        _update(
          _state.copyWith(
            speechTimeRemaining: 0,
            speechDone: {..._state.speechDone, activeId: true},
          ),
        );
      } else {
        final nextSec = _state.speechTimeRemaining - 1;
        if (nextSec == 30 && _state.audioBeepEnabled) {
          playWarningChime();
        }
        _state = _state.copyWith(speechTimeRemaining: nextSec);
        notifyListeners();
        unawaited(_persist());
      }
    });
  }

  void resetSpeechTimer() {
    _speechTimer?.cancel();
    _speechTimer = null;
    _isSpeechRunning = false;
    _update(_state.copyWith(speechTimeRemaining: activeSpeech.durationSeconds));
  }

  void selectSpeech(int index) {
    _stopAllTimers();
    final clamped = index.clamp(0, config.speeches.length - 1);
    _update(
      _state.copyWith(
        activeSpeechIndex: clamped,
        speechTimeRemaining: config.speeches[clamped].durationSeconds,
      ),
    );
  }

  void nextSpeech() {
    _stopAllTimers();
    final currentId = activeSpeech.id;
    final nextIdx = (safeSpeechIndex + 1).clamp(0, config.speeches.length - 1);
    _update(
      _state.copyWith(
        speechDone: {..._state.speechDone, currentId: true},
        activeSpeechIndex: nextIdx,
        speechTimeRemaining: config.speeches[nextIdx].durationSeconds,
      ),
    );
  }

  void toggleSpeechDone(String speechId) {
    final current = _state.speechDone[speechId] ?? false;
    _update(
      _state.copyWith(
        speechDone: {..._state.speechDone, speechId: !current},
      ),
    );
  }

  void updateSpeechNote(String speechId, String note) {
    _update(
      _state.copyWith(
        speechNotes: {..._state.speechNotes, speechId: note},
      ),
    );
  }

  void togglePrepTimer(SideKey side) {
    if (_runningPrepSide == side) {
      _prepTimer?.cancel();
      _prepTimer = null;
      _runningPrepSide = null;
      notifyListeners();
      unawaited(_persist());
      return;
    }
    final remaining = _state.prepRemaining[side] ?? 0;
    if (remaining <= 0) return;

    // Pause main speech timer or other side prep timer
    _speechTimer?.cancel();
    _speechTimer = null;
    _isSpeechRunning = false;
    _prepTimer?.cancel();

    _runningPrepSide = side;
    notifyListeners();

    _prepTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      final current = _state.prepRemaining[side] ?? 0;
      if (current <= 1) {
        _prepTimer?.cancel();
        _prepTimer = null;
        _runningPrepSide = null;
        if (_state.audioBeepEnabled) {
          playEndOfTimeBeep();
        }
        _update(
          _state.copyWith(
            prepRemaining: {..._state.prepRemaining, side: 0},
          ),
        );
      } else {
        _state = _state.copyWith(
          prepRemaining: {..._state.prepRemaining, side: current - 1},
        );
        notifyListeners();
        unawaited(_persist());
      }
    });
  }

  void adjustPrepTimer(SideKey side, int deltaSeconds) {
    final current = _state.prepRemaining[side] ?? 0;
    final updated = (current + deltaSeconds).clamp(0, 3600);
    _update(
      _state.copyWith(
        prepRemaining: {..._state.prepRemaining, side: updated},
      ),
    );
  }

  void resetPrepTimer(SideKey side) {
    if (_runningPrepSide == side) {
      _prepTimer?.cancel();
      _prepTimer = null;
      _runningPrepSide = null;
    }
    _update(
      _state.copyWith(
        prepRemaining: {
          ..._state.prepRemaining,
          side: config.defaultPrepSeconds,
        },
      ),
    );
  }

  void updateSchoolCode(SideKey side, String schoolCode) {
    if (side == SideKey.side1) {
      _update(_state.copyWith(side1: _state.side1.copyWith(schoolCode: schoolCode)));
    } else {
      _update(_state.copyWith(side2: _state.side2.copyWith(schoolCode: schoolCode)));
    }
  }

  void updateSpeakerName(SideKey side, int speakerIndex, String name) {
    final sideData = _state.sideData(side);
    final updatedSpeakers = [
      for (int i = 0; i < sideData.speakers.length; i++)
        if (i == speakerIndex) sideData.speakers[i].copyWith(name: name) else sideData.speakers[i],
    ];
    if (side == SideKey.side1) {
      _update(_state.copyWith(side1: sideData.copyWith(speakers: updatedSpeakers)));
    } else {
      _update(_state.copyWith(side2: sideData.copyWith(speakers: updatedSpeakers)));
    }
  }

  void updateRubric(
    SideKey side,
    int speakerIndex,
    RubricParameterKey param,
    double value,
  ) {
    final clamped = ((value * 2).round() / 2).clamp(1.0, 10.0);
    final sideData = _state.sideData(side);
    final updatedSpeakers = [
      for (int i = 0; i < sideData.speakers.length; i++)
        if (i == speakerIndex)
          () {
            final speaker = sideData.speakers[i];
            final nextRubric = {...speaker.rubric, param: clamped};
            return speaker.copyWith(
              rubric: nextRubric,
              speakerPoints: speaker.manualSpeakerPoints
                  ? speaker.speakerPoints
                  : calculateSpeakerPointsFromRubric(nextRubric),
            );
          }()
        else
          sideData.speakers[i],
    ];

    if (side == SideKey.side1) {
      _update(_state.copyWith(side1: sideData.copyWith(speakers: updatedSpeakers)));
    } else {
      _update(_state.copyWith(side2: sideData.copyWith(speakers: updatedSpeakers)));
    }
  }

  void updateSpeakerPoints(
    SideKey side,
    int speakerIndex,
    double value, {
    bool bumpRevision = false,
  }) {
    final clamped = clampSpeakerPoints(value);
    final sideData = _state.sideData(side);
    final updatedSpeakers = [
      for (int i = 0; i < sideData.speakers.length; i++)
        if (i == speakerIndex)
          sideData.speakers[i].copyWith(
            speakerPoints: clamped,
            manualSpeakerPoints: true,
          )
        else
          sideData.speakers[i],
    ];
    if (side == SideKey.side1) {
      _update(
        _state.copyWith(side1: sideData.copyWith(speakers: updatedSpeakers)),
        bumpRevision: bumpRevision,
      );
    } else {
      _update(
        _state.copyWith(side2: sideData.copyWith(speakers: updatedSpeakers)),
        bumpRevision: bumpRevision,
      );
    }
  }

  void syncSpeakerPointsFromRubric(SideKey side, int speakerIndex) {
    final sideData = _state.sideData(side);
    final updatedSpeakers = [
      for (int i = 0; i < sideData.speakers.length; i++)
        if (i == speakerIndex)
          sideData.speakers[i].copyWith(
            speakerPoints:
                calculateSpeakerPointsFromRubric(sideData.speakers[i].rubric),
            manualSpeakerPoints: false,
          )
        else
          sideData.speakers[i],
    ];
    if (side == SideKey.side1) {
      _update(
        _state.copyWith(side1: sideData.copyWith(speakers: updatedSpeakers)),
        bumpRevision: true,
      );
    } else {
      _update(
        _state.copyWith(side2: sideData.copyWith(speakers: updatedSpeakers)),
        bumpRevision: true,
      );
    }
  }

  void selectWinner(SideKey winner) =>
      _update(_state.copyWith(winner: winner));

  void updateRfd(String value) => _update(_state.copyWith(rfd: value));

  void updateSide1Feedback(String value) =>
      _update(_state.copyWith(side1Feedback: value));

  void updateSide2Feedback(String value) =>
      _update(_state.copyWith(side2Feedback: value));

  void loadSampleRound() {
    _stopAllTimers();
    final sample = buildSampleRound(_state.format);
    _update(sample, bumpRevision: true);
  }

  void resetRound() {
    _stopAllTimers();
    final fresh = createInitialRoundState(_state.format).copyWith(
      division: _state.division,
      audioBeepEnabled: _state.audioBeepEnabled,
    );
    _update(fresh, bumpRevision: true);
  }

  @override
  void dispose() {
    _stopAllTimers();
    super.dispose();
  }
}
