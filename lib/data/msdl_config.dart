import '../models/debate_models.dart';

const List<RubricParameterMeta> kRubricParameters = [
  RubricParameterMeta(
    key: RubricParameterKey.caseArgumentation,
    label: 'Case & Argumentation',
    shortLabel: 'Case',
    description:
        'Clarity of framework/contentions, logical structure, and coherent link chains.',
  ),
  RubricParameterMeta(
    key: RubricParameterKey.evidenceAnalysis,
    label: 'Evidence & Analysis',
    shortLabel: 'Evidence',
    description:
        'Quality of warrants, source credibility, data interpretation, and impact calculus.',
  ),
  RubricParameterMeta(
    key: RubricParameterKey.refutationClash,
    label: 'Refutation & Clash',
    shortLabel: 'Clash',
    description:
        'Direct engagement with opponent arguments, defense, weighing, and line-by-line coverage.',
  ),
  RubricParameterMeta(
    key: RubricParameterKey.crossExamination,
    label: 'Cross-Examination / Questioning',
    shortLabel: 'CX / CF',
    description:
        'Strategic questioning, poised responses, clarity, and productive use of cross time.',
  ),
  RubricParameterMeta(
    key: RubricParameterKey.deliveryEtiquette,
    label: 'Delivery & Etiquette',
    shortLabel: 'Delivery',
    description:
        'Pacing, vocal clarity, organization, signposting, and respectful MSDL sportsmanship.',
  ),
];

const Map<RubricParameterKey, double> kDefaultRubricScores = {
  RubricParameterKey.caseArgumentation: 7.0,
  RubricParameterKey.evidenceAnalysis: 7.0,
  RubricParameterKey.refutationClash: 7.0,
  RubricParameterKey.crossExamination: 7.0,
  RubricParameterKey.deliveryEtiquette: 7.0,
};

const Map<DebateFormat, FormatDefinition> kFormatConfigs = {
  DebateFormat.ld: FormatDefinition(
    id: DebateFormat.ld,
    name: 'Lincoln-Douglas',
    shortName: 'LD',
    teamFormatLabel: '1v1 · Affirmative vs. Negative',
    side1Name: 'Affirmative',
    side1Short: 'Aff',
    side2Name: 'Negative',
    side2Short: 'Neg',
    speakersPerSide: 1,
    defaultPrepSeconds: 240, // 4:00
    speeches: [
      SpeechStage(
        id: 'ld-ac',
        order: 1,
        label: 'AC',
        fullName: 'Affirmative Constructive',
        durationSeconds: 360, // 6:00
        side: SpeechSide.side1,
      ),
      SpeechStage(
        id: 'ld-neg-cx',
        order: 2,
        label: 'Neg CX',
        fullName: 'Negative Cross-Examination (Neg questions Aff)',
        durationSeconds: 180, // 3:00
        side: SpeechSide.side2,
      ),
      SpeechStage(
        id: 'ld-nc',
        order: 3,
        label: 'NC',
        fullName: 'Negative Constructive',
        durationSeconds: 420, // 7:00
        side: SpeechSide.side2,
      ),
      SpeechStage(
        id: 'ld-aff-cx',
        order: 4,
        label: 'Aff CX',
        fullName: 'Affirmative Cross-Examination (Aff questions Neg)',
        durationSeconds: 180, // 3:00
        side: SpeechSide.side1,
      ),
      SpeechStage(
        id: 'ld-1ar',
        order: 5,
        label: '1AR',
        fullName: 'First Affirmative Rebuttal',
        durationSeconds: 240, // 4:00
        side: SpeechSide.side1,
      ),
      SpeechStage(
        id: 'ld-nr',
        order: 6,
        label: 'NR',
        fullName: 'Negative Rebuttal',
        durationSeconds: 360, // 6:00
        side: SpeechSide.side2,
        noNewArgsNote:
            'Closing Negative speech — crystallize voters; avoid brand-new independent off-case arguments.',
      ),
      SpeechStage(
        id: 'ld-2ar',
        order: 7,
        label: '2AR',
        fullName: 'Second Affirmative Rebuttal',
        durationSeconds: 180, // 3:00
        side: SpeechSide.side1,
        noNewArgsNote:
            'Final speech — strictly no new arguments; extend and weigh existing clash only.',
      ),
    ],
    topicPresets: [
      'Resolved: The United States ought to substantially reduce its military presence in the West Asia-North Africa region.',
      'Resolved: The primary objective of the United States criminal justice system ought to be rehabilitation.',
      'Resolved: In the United States, national service ought to be compulsory.',
      'Resolved: A just government ought to recognize an unconditional right of workers to strike.',
    ],
  ),
  DebateFormat.pf: FormatDefinition(
    id: DebateFormat.pf,
    name: 'Public Forum',
    shortName: 'PF',
    teamFormatLabel: '2v2 · Pro vs. Con',
    side1Name: 'Pro',
    side1Short: 'Pro',
    side2Name: 'Con',
    side2Short: 'Con',
    speakersPerSide: 2,
    defaultPrepSeconds: 120, // 2:00
    speeches: [
      SpeechStage(
        id: 'pf-pro-con',
        order: 1,
        label: 'Pro Constructive',
        fullName: 'Pro Constructive (Speaker 1)',
        durationSeconds: 240, // 4:00
        side: SpeechSide.side1,
      ),
      SpeechStage(
        id: 'pf-con-con',
        order: 2,
        label: 'Con Constructive',
        fullName: 'Con Constructive (Speaker 1)',
        durationSeconds: 240, // 4:00
        side: SpeechSide.side2,
      ),
      SpeechStage(
        id: 'pf-cf-1',
        order: 3,
        label: '1st Crossfire',
        fullName: 'First Crossfire (1st Speakers)',
        durationSeconds: 180, // 3:00
        side: SpeechSide.both,
      ),
      SpeechStage(
        id: 'pf-pro-reb',
        order: 4,
        label: 'Pro Rebuttal',
        fullName: 'Pro Rebuttal (Speaker 2)',
        durationSeconds: 240, // 4:00
        side: SpeechSide.side1,
      ),
      SpeechStage(
        id: 'pf-con-reb',
        order: 5,
        label: 'Con Rebuttal',
        fullName: 'Con Rebuttal (Speaker 2)',
        durationSeconds: 240, // 4:00
        side: SpeechSide.side2,
      ),
      SpeechStage(
        id: 'pf-cf-2',
        order: 6,
        label: '2nd Crossfire',
        fullName: 'Second Crossfire (2nd Speakers)',
        durationSeconds: 180, // 3:00
        side: SpeechSide.both,
      ),
      SpeechStage(
        id: 'pf-pro-sum',
        order: 7,
        label: 'Pro Summary',
        fullName: 'Pro Summary (Speaker 1)',
        durationSeconds: 180, // 3:00
        side: SpeechSide.side1,
        noNewArgsNote:
            'Late speech — extend key offense/defense and weigh; do not introduce new contentions.',
      ),
      SpeechStage(
        id: 'pf-con-sum',
        order: 8,
        label: 'Con Summary',
        fullName: 'Con Summary (Speaker 1)',
        durationSeconds: 180, // 3:00
        side: SpeechSide.side2,
        noNewArgsNote:
            'Late speech — extend key offense/defense and weigh; do not introduce new contentions.',
      ),
      SpeechStage(
        id: 'pf-grand-cf',
        order: 9,
        label: 'Grand Crossfire',
        fullName: 'Grand Crossfire (All 4 Debaters)',
        durationSeconds: 180, // 3:00
        side: SpeechSide.both,
      ),
      SpeechStage(
        id: 'pf-pro-ff',
        order: 10,
        label: 'Pro Final Focus',
        fullName: 'Pro Final Focus (Speaker 2)',
        durationSeconds: 120, // 2:00
        side: SpeechSide.side1,
        noNewArgsNote:
            'Closing speech — strictly no new arguments; mirror Summary extensions and final weighing.',
      ),
      SpeechStage(
        id: 'pf-con-ff',
        order: 11,
        label: 'Con Final Focus',
        fullName: 'Con Final Focus (Speaker 2)',
        durationSeconds: 120, // 2:00
        side: SpeechSide.side2,
        noNewArgsNote:
            'Closing speech — strictly no new arguments; mirror Summary extensions and final weighing.',
      ),
    ],
    topicPresets: [
      'Resolved: The United States federal government should substantially expand its surveillance infrastructure along its southern border.',
      'Resolved: The United States should accede to the Rome Statute of the International Criminal Court.',
      'Resolved: In the United States, the benefits of artificial intelligence in K-12 education outweigh the harms.',
      'Resolved: The United States federal government should ban the use of generative AI in political advertising.',
    ],
  ),
};

class SpeakerPointsGuideRow {
  const SpeakerPointsGuideRow({
    required this.range,
    required this.tier,
    required this.detail,
  });

  final String range;
  final String tier;
  final String detail;
}

const List<SpeakerPointsGuideRow> kSpeakerPointsGuide = [
  SpeakerPointsGuideRow(
    range: '29.5 – 30.0',
    tier: 'Outstanding / Tournament-Finals Caliber',
    detail:
        'Exceptional argumentation, crisp weighing, commanding delivery, and exemplary sportsmanship.',
  ),
  SpeakerPointsGuideRow(
    range: '28.5 – 29.4',
    tier: 'Strong / Above Average',
    detail:
        'Well-structured case, effective clash and refutation, clear speaking, and solid cross-examination.',
  ),
  SpeakerPointsGuideRow(
    range: '27.5 – 28.4',
    tier: 'Solid / Typical Competitive Round',
    detail:
        'Competent case and responses with minor gaps in weighing, coverage, or pacing.',
  ),
  SpeakerPointsGuideRow(
    range: '26.5 – 27.4',
    tier: 'Developing / Needs Growth',
    detail:
        'Core ideas present, but significant drops, underdeveloped warrants, or unclear delivery.',
  ),
  SpeakerPointsGuideRow(
    range: '25.0 – 26.4',
    tier: 'Major Difficulties / Novice Baseline',
    detail:
        'Incomplete speeches, minimal clash, or serious etiquette issues (reserve <26 for notable concerns).',
  ),
];
