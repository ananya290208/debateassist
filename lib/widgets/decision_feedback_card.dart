import 'package:material_ui/material_ui.dart';
import '../data/msdl_config.dart';
import '../models/debate_models.dart';
import '../theme/app_theme.dart';
import '../utils/scoring.dart';

class DecisionFeedbackCard extends StatelessWidget {
  const DecisionFeedbackCard({
    super.key,
    required this.revision,
    required this.state,
    required this.onSelectWinner,
    required this.onUpdateRfd,
    required this.onUpdateSide1Feedback,
    required this.onUpdateSide2Feedback,
    required this.onOpenBallotSummary,
  });

  final int revision;
  final RoundState state;
  final ValueChanged<SideKey> onSelectWinner;
  final ValueChanged<String> onUpdateRfd;
  final ValueChanged<String> onUpdateSide1Feedback;
  final ValueChanged<String> onUpdateSide2Feedback;
  final VoidCallback onOpenBallotSummary;

  @override
  Widget build(BuildContext context) {
    final config = kFormatConfigs[state.format]!;
    final side1Display = getSideDisplayName(state, SideKey.side1);
    final side2Display = getSideDisplayName(state, SideKey.side2);
    final side1Points = getSideTotalSpeakerPoints(state.side1.speakers);
    final side2Points = getSideTotalSpeakerPoints(state.side2.speakers);
    final lowPointWarning = isLowPointWin(state);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 12,
              runSpacing: 4,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.gavel_rounded,
                        size: 18, color: AppColors.textSecondary),
                    SizedBox(width: 8),
                    Text(
                      'Decision, RFD & Constructive Feedback',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
                Text(
                  'Prepare notes before entering final ballot on Tabroom.com',
                  style: TextStyle(fontSize: 12, color: AppColors.textMuted),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Winner Selector
            const Text(
              'ROUND DECISION — SELECT WINNER',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.6,
                color: AppColors.textMuted,
              ),
            ),
            const SizedBox(height: 8),

            LayoutBuilder(
              builder: (context, constraints) {
                final isWide = constraints.maxWidth >= 560;
                final side1Card = _WinnerButton(
                  title: '${config.side1Name} Wins',
                  subtitle: side1Display,
                  pointsText:
                      'Total Speaker Points: ${side1Points.toStringAsFixed(1)}',
                  selected: state.winner == SideKey.side1,
                  isBlue: true,
                  onTap: () => onSelectWinner(SideKey.side1),
                );
                final side2Card = _WinnerButton(
                  title: '${config.side2Name} Wins',
                  subtitle: side2Display,
                  pointsText:
                      'Total Speaker Points: ${side2Points.toStringAsFixed(1)}',
                  selected: state.winner == SideKey.side2,
                  isBlue: false,
                  onTap: () => onSelectWinner(SideKey.side2),
                );

                if (isWide) {
                  return Row(
                    children: [
                      Expanded(child: side1Card),
                      const SizedBox(width: 12),
                      Expanded(child: side2Card),
                    ],
                  );
                }
                return Column(
                  children: [
                    side1Card,
                    const SizedBox(height: 10),
                    side2Card,
                  ],
                );
              },
            ),

            // Automatic Low-Point Win Warning Badge
            if (lowPointWarning) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.amberSoft,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.amber, width: 1.5),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.warning_amber_rounded,
                      color: AppColors.amber,
                      size: 22,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(
                            spacing: 8,
                            runSpacing: 4,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 9,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFDE68A),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: const Text(
                                  'LOW-POINT WIN WARNING',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.amberDark,
                                  ),
                                ),
                              ),
                              Text(
                                '${config.side1Name}: ${side1Points.toStringAsFixed(1)} pts vs. ${config.side2Name}: ${side2Points.toStringAsFixed(1)} pts',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.amberDark,
                                  fontFeatures: [FontFeature.tabularFigures()],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 5),
                          const Text(
                            'The selected winner currently has fewer total speaker points than the losing side. Low-point wins are permitted in MSDL debate when strategic argumentation outweighs speaking polish, but please verify both your decision and speaker points before submitting on Tabroom.com.',
                            style: TextStyle(
                              fontSize: 12.5,
                              color: AppColors.amberDark,
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 18),

            // Reason for Decision (RFD)
            const Text(
              'REASON FOR DECISION (RFD)',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.6,
                color: AppColors.textMuted,
              ),
            ),
            const SizedBox(height: 6),
            TextFormField(
              key: ValueKey('rfd-$revision'),
              initialValue: state.rfd,
              minLines: 4,
              maxLines: 8,
              onChanged: onUpdateRfd,
              decoration: const InputDecoration(
                hintText:
                    'Explain the key voting issues, framework/weighing comparison, and decisive clash that determined the ballot…',
              ),
            ),
            const SizedBox(height: 16),

            // Side 1 & Side 2 Feedback
            LayoutBuilder(
              builder: (context, constraints) {
                final isWide = constraints.maxWidth >= 640;
                final fb1 = Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${config.side1Name.toUpperCase()} FEEDBACK',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.6,
                        color: AppColors.bluePrimary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextFormField(
                      key: ValueKey('s1-fb-$revision'),
                      initialValue: state.side1Feedback,
                      minLines: 4,
                      maxLines: 7,
                      onChanged: onUpdateSide1Feedback,
                      decoration: InputDecoration(
                        fillColor: AppColors.blueSoft.withValues(alpha: 0.35),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide:
                              const BorderSide(color: AppColors.blueBorder),
                        ),
                        hintText:
                            'Constructive strengths & next steps for $side1Display…',
                      ),
                    ),
                  ],
                );
                final fb2 = Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${config.side2Name.toUpperCase()} FEEDBACK',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.6,
                        color: AppColors.redPrimary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextFormField(
                      key: ValueKey('s2-fb-$revision'),
                      initialValue: state.side2Feedback,
                      minLines: 4,
                      maxLines: 7,
                      onChanged: onUpdateSide2Feedback,
                      decoration: InputDecoration(
                        fillColor: AppColors.redSoft.withValues(alpha: 0.35),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide:
                              const BorderSide(color: AppColors.redBorder),
                        ),
                        hintText:
                            'Constructive strengths & next steps for $side2Display…',
                      ),
                    ),
                  ],
                );

                if (isWide) {
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: fb1),
                      const SizedBox(width: 14),
                      Expanded(child: fb2),
                    ],
                  );
                }
                return Column(
                  children: [
                    fb1,
                    const SizedBox(height: 14),
                    fb2,
                  ],
                );
              },
            ),
            const SizedBox(height: 18),
            const Divider(height: 1, color: AppColors.border),
            const SizedBox(height: 14),

            // Generate Ballot Summary Bar
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 12,
              runSpacing: 10,
              children: [
                const Text(
                  'Ready to submit? Generate a clean, Tabroom-ready ballot summary to copy or download.',
                  style: TextStyle(fontSize: 12.5, color: AppColors.textMuted),
                ),
                FilledButton.icon(
                  onPressed: onOpenBallotSummary,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.navy,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 14,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: const Icon(Icons.description_outlined, size: 18),
                  label: const Text(
                    'Generate Ballot Summary',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _WinnerButton extends StatelessWidget {
  const _WinnerButton({
    required this.title,
    required this.subtitle,
    required this.pointsText,
    required this.selected,
    required this.isBlue,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final String pointsText;
  final bool selected;
  final bool isBlue;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final primary = isBlue ? AppColors.bluePrimary : AppColors.redPrimary;
    final soft = isBlue ? AppColors.blueSoft : AppColors.redSoft;
    final border = isBlue ? AppColors.blueBorder : AppColors.redBorder;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: selected ? primary : soft.withValues(alpha: 0.6),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? primary : border,
            width: 2,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.emoji_events_rounded,
                      size: 20,
                      color: selected ? const Color(0xFFFDE047) : primary,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: selected ? Colors.white : AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
                if (selected)
                  const Icon(
                    Icons.check_circle_rounded,
                    color: Colors.white,
                    size: 20,
                  ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: selected
                    ? Colors.white.withValues(alpha: 0.92)
                    : AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              pointsText,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: selected
                    ? Colors.white.withValues(alpha: 0.8)
                    : AppColors.textMuted,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
