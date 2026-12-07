import '../models/debate_models.dart';
import '../utils/scoring.dart';
import 'msdl_config.dart';

RoundState buildSampleRound(DebateFormat format) {
  final now = formatCurrentTimestamp();

  if (format == DebateFormat.ld) {
    final config = kFormatConfigs[DebateFormat.ld]!;
    return RoundState(
      format: DebateFormat.ld,
      division: Division.varsity,
      roundNumber: 'Round 3',
      roomNumber: 'Room 204',
      resolution: config.topicPresets[1],
      side1: const SideData(
        schoolCode: 'LEX-14 (Lexington HS)',
        speakers: [
          SpeakerEntry(
            id: 'side1-s1',
            slotLabel: 'Affirmative Debater',
            name: 'Maya Patel',
            rubric: {
              RubricParameterKey.caseArgumentation: 8.5,
              RubricParameterKey.evidenceAnalysis: 8.5,
              RubricParameterKey.refutationClash: 9.0,
              RubricParameterKey.crossExamination: 8.0,
              RubricParameterKey.deliveryEtiquette: 9.0,
            },
            speakerPoints: 29.3,
            manualSpeakerPoints: false,
          ),
        ],
      ),
      side2: const SideData(
        schoolCode: 'NEW-07 (Newton South HS)',
        speakers: [
          SpeakerEntry(
            id: 'side2-s1',
            slotLabel: 'Negative Debater',
            name: 'Ethan Brooks',
            rubric: {
              RubricParameterKey.caseArgumentation: 8.5,
              RubricParameterKey.evidenceAnalysis: 8.0,
              RubricParameterKey.refutationClash: 8.0,
              RubricParameterKey.crossExamination: 8.5,
              RubricParameterKey.deliveryEtiquette: 8.5,
            },
            speakerPoints: 29.2,
            manualSpeakerPoints: true,
          ),
        ],
      ),
      activeSpeechIndex: 6,
      speechTimeRemaining: 0,
      speechDone: const {
        'ld-ac': true,
        'ld-neg-cx': true,
        'ld-nc': true,
        'ld-aff-cx': true,
        'ld-1ar': true,
        'ld-nr': true,
        'ld-2ar': true,
      },
      speechNotes: const {
        'ld-ac':
            'Value: Justice | Criterion: Minimizing Recidivism & Restoring Autonomy.\nC1: Punitive incarceration cycles harm marginalized communities (DOJ 2023).\nC2: Nordic & Massachusetts pilot rehab programs cut 3-year recidivism by 34%.',
        'ld-neg-cx':
            'Neg pressed Aff on violent repeat offenders & victim closure. Aff conceded incapacitation can remain a secondary tool under "primary objective".',
        'ld-nc':
            'Value: Justice | Criterion: Retributive Proportionality (Kant / moral desert).\nC1: Justice requires proportional accountability, not purely utilitarian outcomes.\nC2: Forced rehabilitation risks state paternalism and indeterminate sentencing.',
        'ld-aff-cx':
            'Aff asked whether retributive systems that increase future victimization fulfill justice. Neg maintained moral accountability precedes deterrence.',
        'ld-1ar':
            'Strong framework clash: argued preventing future victims is itself a core requirement of justice. Answered indeterminate sentencing with statutory caps on rehab programs.',
        'ld-nr':
            'Clean crystallization on retributive accountability and state overreach. Effectively pressed moral desert, though spent less time directly refuting Aff empirical recidivism delta.',
        'ld-2ar':
            'Very crisp weighing (no new arguments). Extended statutory caps response and showed that Aff\'s "primary" framing accommodates proportional accountability while reducing future harm.',
      },
      prepRemaining: const {
        SideKey.side1: 45,
        SideKey.side2: 30,
      },
      audioBeepEnabled: true,
      winner: SideKey.side1,
      rfd:
          'Affirmative wins a close, thoughtful round on framework synthesis and comparative impact weighing. While Negative presented a principled defense of retributive proportionality, Affirmative effectively demonstrated that making rehabilitation the primary objective still permits proportional sentencing caps while measurably reducing future victimization. In the 1AR and 2AR, Affirmative clearly answered the indeterminate-sentencing concern and carried the empirical recidivism advantage through the final ballot.',
      side1Feedback:
          'Excellent organization, clear signposting, and disciplined 2AR weighing without introducing new arguments. To push even higher, consider pre-empting moral desert arguments earlier in the AC framework.',
      side2Feedback:
          'Strong philosophical grounding and sharp cross-examination questions. In the NR, allocate a bit more time directly comparing your retributive criterion against Aff\'s future-victim framing rather than relying solely on theoretical definitions.',
      lastSavedAt: now,
    );
  }

  // Public Forum (PF) Sample Round
  final config = kFormatConfigs[DebateFormat.pf]!;
  return RoundState(
    format: DebateFormat.pf,
    division: Division.varsity,
    roundNumber: 'Round 4',
    roomNumber: 'Room 118',
    resolution: config.topicPresets[2],
    side1: const SideData(
      schoolCode: 'ACT-22 (Acton-Boxborough)',
      speakers: [
        SpeakerEntry(
          id: 'side1-s1',
          slotLabel: 'Pro Speaker 1',
          name: 'Chloe Kim',
          rubric: {
            RubricParameterKey.caseArgumentation: 8.5,
            RubricParameterKey.evidenceAnalysis: 8.0,
            RubricParameterKey.refutationClash: 8.0,
            RubricParameterKey.crossExamination: 8.0,
            RubricParameterKey.deliveryEtiquette: 8.5,
          },
          speakerPoints: 29.1,
          manualSpeakerPoints: false,
        ),
        SpeakerEntry(
          id: 'side1-s2',
          slotLabel: 'Pro Speaker 2',
          name: 'Liam O\'Connor',
          rubric: {
            RubricParameterKey.caseArgumentation: 8.0,
            RubricParameterKey.evidenceAnalysis: 8.5,
            RubricParameterKey.refutationClash: 8.5,
            RubricParameterKey.crossExamination: 8.0,
            RubricParameterKey.deliveryEtiquette: 8.0,
          },
          speakerPoints: 29.1,
          manualSpeakerPoints: false,
        ),
      ],
    ),
    side2: const SideData(
      schoolCode: 'BHS-09 (Brookline HS)',
      speakers: [
        SpeakerEntry(
          id: 'side2-s1',
          slotLabel: 'Con Speaker 1',
          name: 'Sofia Alvarez',
          rubric: {
            RubricParameterKey.caseArgumentation: 8.5,
            RubricParameterKey.evidenceAnalysis: 9.0,
            RubricParameterKey.refutationClash: 8.5,
            RubricParameterKey.crossExamination: 8.5,
            RubricParameterKey.deliveryEtiquette: 8.5,
          },
          speakerPoints: 29.3,
          manualSpeakerPoints: false,
        ),
        SpeakerEntry(
          id: 'side2-s2',
          slotLabel: 'Con Speaker 2',
          name: 'Noah Feldman',
          rubric: {
            RubricParameterKey.caseArgumentation: 8.0,
            RubricParameterKey.evidenceAnalysis: 8.5,
            RubricParameterKey.refutationClash: 9.0,
            RubricParameterKey.crossExamination: 8.5,
            RubricParameterKey.deliveryEtiquette: 8.5,
          },
          speakerPoints: 29.3,
          manualSpeakerPoints: false,
        ),
      ],
    ),
    activeSpeechIndex: 10,
    speechTimeRemaining: 0,
    speechDone: const {
      'pf-pro-con': true,
      'pf-con-con': true,
      'pf-cf-1': true,
      'pf-pro-reb': true,
      'pf-con-reb': true,
      'pf-cf-2': true,
      'pf-pro-sum': true,
      'pf-con-sum': true,
      'pf-grand-cf': true,
      'pf-pro-ff': true,
      'pf-con-ff': true,
    },
    speechNotes: const {
      'pf-pro-con':
          'C1: Personalized Tutoring — closes math/literacy gaps in under-resourced districts (Stanford 2024).\nC2: Teacher Burnout — automates grading & IEP admin, retaining educators.',
      'pf-con-con':
          'C1: Cognitive Offloading — longitudinal studies show reduced critical writing & problem-solving retention.\nC2: Algorithmic Bias & Student Data Privacy — disproportionately flags ELL students for plagiarism.',
      'pf-cf-1':
          'Con asked how underfunded districts afford vetted AI licenses; Pro cited free non-profit tools like Khanmigo pilots.',
      'pf-pro-reb':
          'Frontlined equity access with federal E-Rate grants; argued teacher-guided AI prevents cognitive offloading.',
      'pf-con-reb':
          'Strong evidence indictment: showed Pro\'s pilot study had 1:1 teacher oversight unavailable in large Title I classes. Pressed ELL false-positive harms.',
      'pf-cf-2':
          'Lively exchange on whether plagiarism detectors are separable from tutoring AI. Con held that districts bundle both in procurement contracts.',
      'pf-pro-sum':
          'Extended Teacher Burnout and Personalized Tutoring; weighed scope of daily instructional gains.',
      'pf-con-sum':
          'Cleanly collapsed to Cognitive Offloading + Title I implementation gap. Weighed long-term skill erosion as prerequisite to educational benefit.',
      'pf-grand-cf':
          'Both teams stayed respectful and focused on the core comparative question: real-world district deployment vs. ideal classroom integration.',
      'pf-pro-ff':
          'Focused cleanly on teacher retention & tutoring gains; mirrored Summary well.',
      'pf-con-ff':
          'Very persuasive Final Focus: synthesized the Title I oversight gap with cognitive-offloading evidence and clearly won prerequisite weighing.',
    },
    prepRemaining: const {
      SideKey.side1: 15,
      SideKey.side2: 25,
    },
    audioBeepEnabled: true,
    winner: SideKey.side2,
    rfd:
        'Con wins on the comparative reality of K-12 deployment and prerequisite weighing. While Pro made a compelling case for the potential of AI tutoring and teacher workload relief, Con convincingly demonstrated through rebuttal and Summary/Final Focus extensions that Pro\'s strongest evidence relies on high-oversight pilot settings not matched in typical public classrooms. Con\'s cognitive-offloading and ELL false-positive impacts outweighed Pro\'s theoretical gains.',
    side1Feedback:
        'Well-paced speeches and strong teamwork in Grand Crossfire. Make sure to directly answer evidence-context critiques (like pilot conditions vs. broad district rollout) in Summary so they do not undercut your main contention in Final Focus.',
    side2Feedback:
        'Excellent evidence comparison and clean Summary-to-Final Focus alignment. Both speakers maintained great poise and respectful tone throughout crossfires while keeping weighing front and center.',
    lastSavedAt: now,
  );
}
