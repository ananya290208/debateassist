import '../data/msdl_config.dart';
import '../models/debate_models.dart';

double calculateRubricTotal(Map<RubricParameterKey, double> rubric) {
  double sum = 0;
  for (final param in kRubricParameters) {
    sum += rubric[param.key] ?? 7.0;
  }
  return (sum * 10).round() / 10;
}

double calculateRubricAverage(Map<RubricParameterKey, double> rubric) {
  final total = calculateRubricTotal(rubric);
  return ((total / kRubricParameters.length) * 100).round() / 100;
}

/// Maps rubric average (1.0 - 10.0) onto MSDL speaker point scale (25.0 - 30.0).
/// 10.0 -> 30.0, 9.0 -> 29.5, 8.0 -> 29.0, 7.0 -> 28.5, 5.0 -> 27.5, 1.0 -> 25.5
double calculateSpeakerPointsFromRubric(Map<RubricParameterKey, double> rubric) {
  final avg = calculateRubricAverage(rubric);
  final raw = 25.0 + avg * 0.5;
  final clamped = raw.clamp(25.0, 30.0);
  return (clamped * 10).round() / 10;
}

double clampSpeakerPoints(double value) {
  if (value.isNaN || value.isInfinite) return 25.0;
  final clamped = value.clamp(25.0, 30.0);
  return (clamped * 10).round() / 10;
}

double getSideTotalSpeakerPoints(List<SpeakerEntry> speakers) {
  final sum = speakers.fold<double>(0, (acc, s) => acc + s.speakerPoints);
  return (sum * 10).round() / 10;
}

double getSideAverageSpeakerPoints(List<SpeakerEntry> speakers) {
  if (speakers.isEmpty) return 0;
  final total = getSideTotalSpeakerPoints(speakers);
  return ((total / speakers.length) * 100).round() / 100;
}

bool isLowPointWin(RoundState state) {
  final winner = state.winner;
  if (winner == null) return false;
  final side1Total = getSideTotalSpeakerPoints(state.side1.speakers);
  final side2Total = getSideTotalSpeakerPoints(state.side2.speakers);
  if (winner == SideKey.side1) {
    return side1Total < side2Total;
  }
  return side2Total < side1Total;
}

String formatTimeMMSS(int totalSeconds) {
  final safe = totalSeconds < 0 ? 0 : totalSeconds;
  final mins = safe ~/ 60;
  final secs = safe % 60;
  return '${mins.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
}

String formatCurrentTimestamp() {
  final now = DateTime.now();
  final hour12 = now.hour % 12 == 0 ? 12 : now.hour % 12;
  final amPm = now.hour >= 12 ? 'PM' : 'AM';
  final mm = now.minute.toString().padLeft(2, '0');
  final ss = now.second.toString().padLeft(2, '0');
  return '$hour12:$mm:$ss $amPm';
}

String getSideDisplayName(RoundState state, SideKey side) {
  final config = kFormatConfigs[state.format]!;
  final sideLabel = side == SideKey.side1 ? config.side1Name : config.side2Name;
  final sideData = state.sideData(side);
  final names = sideData.speakers
      .map((s) => s.name.trim())
      .where((name) => name.isNotEmpty)
      .toList();

  if (names.isNotEmpty) {
    return '$sideLabel (${names.join(' & ')})';
  }
  if (sideData.schoolCode.trim().isNotEmpty) {
    return '$sideLabel (${sideData.schoolCode.trim()})';
  }
  return sideLabel;
}

SpeakerEntry createSpeaker(String id, String slotLabel) {
  final rubric = Map<RubricParameterKey, double>.from(kDefaultRubricScores);
  return SpeakerEntry(
    id: id,
    slotLabel: slotLabel,
    name: '',
    rubric: rubric,
    speakerPoints: calculateSpeakerPointsFromRubric(rubric),
    manualSpeakerPoints: false,
  );
}

RoundState createInitialRoundState([DebateFormat format = DebateFormat.ld]) {
  final config = kFormatConfigs[format]!;

  List<SpeakerEntry> makeSpeakers(SideKey side) {
    final label = side == SideKey.side1 ? config.side1Name : config.side2Name;
    if (config.speakersPerSide == 1) {
      return [createSpeaker('${side.name}-s1', '$label Debater')];
    }
    return [
      createSpeaker('${side.name}-s1', '$label Speaker 1'),
      createSpeaker('${side.name}-s2', '$label Speaker 2'),
    ];
  }

  return RoundState(
    format: format,
    division: Division.varsity,
    roundNumber: 'Round 1',
    roomNumber: '',
    resolution: config.topicPresets.first,
    side1: SideData(schoolCode: '', speakers: makeSpeakers(SideKey.side1)),
    side2: SideData(schoolCode: '', speakers: makeSpeakers(SideKey.side2)),
    activeSpeechIndex: 0,
    speechTimeRemaining: config.speeches.first.durationSeconds,
    speechDone: const {},
    speechNotes: const {},
    prepRemaining: {
      SideKey.side1: config.defaultPrepSeconds,
      SideKey.side2: config.defaultPrepSeconds,
    },
    audioBeepEnabled: true,
    winner: null,
    rfd: '',
    side1Feedback: '',
    side2Feedback: '',
    lastSavedAt: null,
  );
}
