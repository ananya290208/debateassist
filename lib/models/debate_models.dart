enum DebateFormat { ld, pf }

enum Division { varsity, novice, jvOpen }

extension DivisionLabel on Division {
  String get label {
    switch (this) {
      case Division.varsity:
        return 'Varsity';
      case Division.novice:
        return 'Novice';
      case Division.jvOpen:
        return 'JV/Open';
    }
  }

  static Division fromKey(String? key) {
    switch (key) {
      case 'novice':
        return Division.novice;
      case 'jvOpen':
        return Division.jvOpen;
      case 'varsity':
      default:
        return Division.varsity;
    }
  }
}

enum SideKey { side1, side2 }

enum SpeechSide { side1, side2, both }

enum RubricParameterKey {
  caseArgumentation,
  evidenceAnalysis,
  refutationClash,
  crossExamination,
  deliveryEtiquette,
}

class RubricParameterMeta {
  const RubricParameterMeta({
    required this.key,
    required this.label,
    required this.shortLabel,
    required this.description,
  });

  final RubricParameterKey key;
  final String label;
  final String shortLabel;
  final String description;
}

class SpeechStage {
  const SpeechStage({
    required this.id,
    required this.order,
    required this.label,
    required this.fullName,
    required this.durationSeconds,
    required this.side,
    this.noNewArgsNote,
  });

  final String id;
  final int order;
  final String label;
  final String fullName;
  final int durationSeconds;
  final SpeechSide side;
  final String? noNewArgsNote;
}

class FormatDefinition {
  const FormatDefinition({
    required this.id,
    required this.name,
    required this.shortName,
    required this.teamFormatLabel,
    required this.side1Name,
    required this.side1Short,
    required this.side2Name,
    required this.side2Short,
    required this.speakersPerSide,
    required this.defaultPrepSeconds,
    required this.speeches,
    required this.topicPresets,
  });

  final DebateFormat id;
  final String name;
  final String shortName;
  final String teamFormatLabel;
  final String side1Name;
  final String side1Short;
  final String side2Name;
  final String side2Short;
  final int speakersPerSide;
  final int defaultPrepSeconds;
  final List<SpeechStage> speeches;
  final List<String> topicPresets;
}

class SpeakerEntry {
  const SpeakerEntry({
    required this.id,
    required this.slotLabel,
    required this.name,
    required this.rubric,
    required this.speakerPoints,
    required this.manualSpeakerPoints,
  });

  final String id;
  final String slotLabel;
  final String name;
  final Map<RubricParameterKey, double> rubric;
  final double speakerPoints;
  final bool manualSpeakerPoints;

  SpeakerEntry copyWith({
    String? slotLabel,
    String? name,
    Map<RubricParameterKey, double>? rubric,
    double? speakerPoints,
    bool? manualSpeakerPoints,
  }) {
    return SpeakerEntry(
      id: id,
      slotLabel: slotLabel ?? this.slotLabel,
      name: name ?? this.name,
      rubric: rubric ?? this.rubric,
      speakerPoints: speakerPoints ?? this.speakerPoints,
      manualSpeakerPoints: manualSpeakerPoints ?? this.manualSpeakerPoints,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'slotLabel': slotLabel,
        'name': name,
        'rubric': rubric.map((k, v) => MapEntry(k.name, v)),
        'speakerPoints': speakerPoints,
        'manualSpeakerPoints': manualSpeakerPoints,
      };

  static SpeakerEntry fromJson(
    Map<String, dynamic> json, {
    required Map<RubricParameterKey, double> defaultRubric,
  }) {
    final rawRubric = json['rubric'];
    final rubricMap = <RubricParameterKey, double>{...defaultRubric};
    if (rawRubric is Map<String, dynamic>) {
      for (final param in RubricParameterKey.values) {
        final v = rawRubric[param.name];
        if (v is num) {
          rubricMap[param] = v.toDouble().clamp(1.0, 10.0);
        }
      }
    }
    final rawSp = json['speakerPoints'];
    return SpeakerEntry(
      id: (json['id'] as String?) ?? 'speaker',
      slotLabel: (json['slotLabel'] as String?) ?? 'Debater',
      name: (json['name'] as String?) ?? '',
      rubric: rubricMap,
      speakerPoints: rawSp is num ? rawSp.toDouble().clamp(25.0, 30.0) : 28.5,
      manualSpeakerPoints: (json['manualSpeakerPoints'] as bool?) ?? false,
    );
  }
}

class SideData {
  const SideData({
    required this.schoolCode,
    required this.speakers,
  });

  final String schoolCode;
  final List<SpeakerEntry> speakers;

  SideData copyWith({
    String? schoolCode,
    List<SpeakerEntry>? speakers,
  }) {
    return SideData(
      schoolCode: schoolCode ?? this.schoolCode,
      speakers: speakers ?? this.speakers,
    );
  }

  Map<String, dynamic> toJson() => {
        'schoolCode': schoolCode,
        'speakers': speakers.map((s) => s.toJson()).toList(),
      };

  static SideData fromJson(
    Map<String, dynamic> json, {
    required Map<RubricParameterKey, double> defaultRubric,
  }) {
    final rawSpeakers = json['speakers'];
    final speakers = <SpeakerEntry>[];
    if (rawSpeakers is List) {
      for (final item in rawSpeakers) {
        if (item is Map<String, dynamic>) {
          speakers.add(
            SpeakerEntry.fromJson(item, defaultRubric: defaultRubric),
          );
        }
      }
    }
    return SideData(
      schoolCode: (json['schoolCode'] as String?) ?? '',
      speakers: speakers,
    );
  }
}

class RoundState {
  const RoundState({
    required this.format,
    required this.division,
    required this.roundNumber,
    required this.roomNumber,
    required this.resolution,
    required this.side1,
    required this.side2,
    required this.activeSpeechIndex,
    required this.speechTimeRemaining,
    required this.speechDone,
    required this.speechNotes,
    required this.prepRemaining,
    required this.audioBeepEnabled,
    required this.winner,
    required this.rfd,
    required this.side1Feedback,
    required this.side2Feedback,
    required this.lastSavedAt,
  });

  final DebateFormat format;
  final Division division;
  final String roundNumber;
  final String roomNumber;
  final String resolution;
  final SideData side1;
  final SideData side2;
  final int activeSpeechIndex;
  final int speechTimeRemaining;
  final Map<String, bool> speechDone;
  final Map<String, String> speechNotes;
  final Map<SideKey, int> prepRemaining;
  final bool audioBeepEnabled;
  final SideKey? winner;
  final String rfd;
  final String side1Feedback;
  final String side2Feedback;
  final String? lastSavedAt;

  SideData sideData(SideKey side) => side == SideKey.side1 ? side1 : side2;

  RoundState copyWith({
    DebateFormat? format,
    Division? division,
    String? roundNumber,
    String? roomNumber,
    String? resolution,
    SideData? side1,
    SideData? side2,
    int? activeSpeechIndex,
    int? speechTimeRemaining,
    Map<String, bool>? speechDone,
    Map<String, String>? speechNotes,
    Map<SideKey, int>? prepRemaining,
    bool? audioBeepEnabled,
    SideKey? winner,
    bool clearWinner = false,
    String? rfd,
    String? side1Feedback,
    String? side2Feedback,
    String? lastSavedAt,
  }) {
    return RoundState(
      format: format ?? this.format,
      division: division ?? this.division,
      roundNumber: roundNumber ?? this.roundNumber,
      roomNumber: roomNumber ?? this.roomNumber,
      resolution: resolution ?? this.resolution,
      side1: side1 ?? this.side1,
      side2: side2 ?? this.side2,
      activeSpeechIndex: activeSpeechIndex ?? this.activeSpeechIndex,
      speechTimeRemaining: speechTimeRemaining ?? this.speechTimeRemaining,
      speechDone: speechDone ?? this.speechDone,
      speechNotes: speechNotes ?? this.speechNotes,
      prepRemaining: prepRemaining ?? this.prepRemaining,
      audioBeepEnabled: audioBeepEnabled ?? this.audioBeepEnabled,
      winner: clearWinner ? null : (winner ?? this.winner),
      rfd: rfd ?? this.rfd,
      side1Feedback: side1Feedback ?? this.side1Feedback,
      side2Feedback: side2Feedback ?? this.side2Feedback,
      lastSavedAt: lastSavedAt ?? this.lastSavedAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'format': format.name,
        'division': division.name,
        'roundNumber': roundNumber,
        'roomNumber': roomNumber,
        'resolution': resolution,
        'side1': side1.toJson(),
        'side2': side2.toJson(),
        'activeSpeechIndex': activeSpeechIndex,
        'speechTimeRemaining': speechTimeRemaining,
        'speechDone': speechDone,
        'speechNotes': speechNotes,
        'prepRemaining': {
          'side1': prepRemaining[SideKey.side1] ?? 0,
          'side2': prepRemaining[SideKey.side2] ?? 0,
        },
        'audioBeepEnabled': audioBeepEnabled,
        'winner': winner?.name,
        'rfd': rfd,
        'side1Feedback': side1Feedback,
        'side2Feedback': side2Feedback,
        'lastSavedAt': lastSavedAt,
      };
}
