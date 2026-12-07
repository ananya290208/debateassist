import 'package:material_ui/material_ui.dart';
import '../data/msdl_config.dart';
import '../models/debate_models.dart';
import '../theme/app_theme.dart';

class HeaderBar extends StatelessWidget {
  const HeaderBar({
    super.key,
    required this.format,
    required this.division,
    required this.lastSavedAt,
    required this.onOpenQuickGuide,
    required this.onLoadSample,
    required this.onRequestReset,
    required this.onOpenSummary,
  });

  final DebateFormat format;
  final Division division;
  final String? lastSavedAt;
  final VoidCallback onOpenQuickGuide;
  final VoidCallback onLoadSample;
  final VoidCallback onRequestReset;
  final VoidCallback onOpenSummary;

  @override
  Widget build(BuildContext context) {
    final config = kFormatConfigs[format]!;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Main Navy Header
        Container(
          width: double.infinity,
          color: AppColors.navy,
          child: SafeArea(
            bottom: false,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1280),
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final brandSection = Wrap(
                        spacing: 10,
                        runSpacing: 8,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          ConstrainedBox(
                            constraints: BoxConstraints(
                              maxWidth: constraints.maxWidth,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 40,
                                  height: 40,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(12),
                                    gradient: const LinearGradient(
                                      colors: [
                                        Color(0xFF3B82F6),
                                        Color(0xFF4F46E5),
                                      ],
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                    ),
                                  ),
                                  child: const Icon(
                                    Icons.balance_rounded,
                                    color: Colors.white,
                                    size: 22,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                const Flexible(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'MSDL Debate Judge Assistant',
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 18,
                                          fontWeight: FontWeight.w800,
                                          letterSpacing: -0.3,
                                        ),
                                      ),
                                      Text(
                                        'Massachusetts Speech & Debate League · Live Round Companion',
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          color: Color(0xFF94A3B8),
                                          fontSize: 11.5,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          _HeaderPill(
                            label:
                                '${config.shortName} · ${config.speakersPerSide == 1 ? '1v1' : '2v2'}',
                            bg: const Color(0xFF1D4ED8).withValues(alpha: 0.3),
                            border: const Color(0xFF60A5FA).withValues(alpha: 0.4),
                            textColor: const Color(0xFFBFDBFE),
                          ),
                          _HeaderPill(
                            label: division.label,
                            bg: AppColors.navySurface,
                            border: const Color(0xFF334155),
                            textColor: const Color(0xFFE2E8F0),
                          ),
                          _HeaderPill(
                            icon: Icons.check_circle_outline_rounded,
                            iconColor: const Color(0xFF34D399),
                            label: lastSavedAt != null
                                ? 'Auto-saved · $lastSavedAt'
                                : 'Auto-saved',
                            bg: const Color(0xFF059669).withValues(alpha: 0.18),
                            border: const Color(0xFF34D399).withValues(alpha: 0.35),
                            textColor: const Color(0xFF6EE7B7),
                            tabular: true,
                          ),
                        ],
                      );

                      final actionsSection = Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          _HeaderActionButton(
                            icon: Icons.menu_book_rounded,
                            iconColor: const Color(0xFF38BDF8),
                            label: 'Quick Guide',
                            onPressed: onOpenQuickGuide,
                          ),
                          _HeaderActionButton(
                            icon: Icons.auto_awesome_rounded,
                            iconColor: const Color(0xFFFBBF24),
                            label: 'Load Sample Round',
                            onPressed: onLoadSample,
                          ),
                          _HeaderActionButton(
                            icon: Icons.restart_alt_rounded,
                            iconColor: const Color(0xFFFB7185),
                            label: 'Reset Round',
                            onPressed: onRequestReset,
                          ),
                          FilledButton.icon(
                            onPressed: onOpenSummary,
                            style: FilledButton.styleFrom(
                              backgroundColor: AppColors.bluePrimary,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 10,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            icon: const Icon(Icons.content_copy_rounded, size: 16),
                            label: const Text(
                              'Copy / Export Summary',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      );

                      return SizedBox(
                        width: double.infinity,
                        child: Wrap(
                          alignment: WrapAlignment.spaceBetween,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: 16,
                          runSpacing: 12,
                          children: [
                            brandSection,
                            actionsSection,
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        ),

        // Tabroom.com Official Ballot Reminder Banner
        Container(
          width: double.infinity,
          decoration: const BoxDecoration(
            color: AppColors.amberSoft,
            border: Border(
              bottom: BorderSide(color: AppColors.amberBorder),
            ),
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1280),
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(
                  children: [
                    Icon(
                      Icons.info_outline_rounded,
                      size: 18,
                      color: AppColors.amber,
                    ),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text.rich(
                        TextSpan(
                          style: TextStyle(
                            fontSize: 12.5,
                            color: AppColors.amberDark,
                          ),
                          children: [
                            TextSpan(
                              text: 'Companion Tool Notice: ',
                              style: TextStyle(fontWeight: FontWeight.w700),
                            ),
                            TextSpan(
                              text: 'Tabroom.com',
                              style: TextStyle(
                                fontWeight: FontWeight.w800,
                                decoration: TextDecoration.underline,
                              ),
                            ),
                            TextSpan(
                              text:
                                  ' remains the official MSDL ballot entry system. Submit your final decision, speaker points, and RFD directly on Tabroom.',
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _HeaderPill extends StatelessWidget {
  const _HeaderPill({
    required this.label,
    required this.bg,
    required this.border,
    required this.textColor,
    this.icon,
    this.iconColor,
    this.tabular = false,
  });

  final String label;
  final Color bg;
  final Color border;
  final Color textColor;
  final IconData? icon;
  final Color? iconColor;
  final bool tabular;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: iconColor ?? textColor),
            const SizedBox(width: 5),
          ],
          Text(
            label,
            style: TextStyle(
              color: textColor,
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              fontFeatures:
                  tabular ? const [FontFeature.tabularFigures()] : null,
            ),
          ),
        ],
      ),
    );
  }
}

class _HeaderActionButton extends StatelessWidget {
  const _HeaderActionButton({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.onPressed,
  });

  final IconData icon;
  final Color iconColor;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        backgroundColor: AppColors.navySurface,
        foregroundColor: const Color(0xFFF1F5F9),
        side: const BorderSide(color: Color(0xFF334155)),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
      ),
      icon: Icon(icon, size: 16, color: iconColor),
      label: Text(
        label,
        style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
      ),
    );
  }
}
