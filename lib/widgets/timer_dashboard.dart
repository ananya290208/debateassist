import 'package:material_ui/material_ui.dart';
import '../data/msdl_config.dart';
import '../models/debate_models.dart';
import '../theme/app_theme.dart';
import '../utils/scoring.dart';

class TimerDashboard extends StatelessWidget {
  const TimerDashboard({
    super.key,
    required this.format,
    required this.activeSpeech,
    required this.activeSpeechIndex,
    required this.totalSpeeches,
    required this.speechTimeRemaining,
    required this.isSpeechRunning,
    required this.prepRemaining,
    required this.runningPrepSide,
    required this.audioBeepEnabled,
    required this.onToggleSpeechTimer,
    required this.onResetSpeechTimer,
    required this.onNextSpeech,
    required this.onToggleAudioBeep,
    required this.onTestBeep,
    required this.onTogglePrepTimer,
    required this.onAdjustPrepTimer,
    required this.onResetPrepTimer,
  });

  final DebateFormat format;
  final SpeechStage activeSpeech;
  final int activeSpeechIndex;
  final int totalSpeeches;
  final int speechTimeRemaining;
  final bool isSpeechRunning;
  final Map<SideKey, int> prepRemaining;
  final SideKey? runningPrepSide;
  final bool audioBeepEnabled;
  final VoidCallback onToggleSpeechTimer;
  final VoidCallback onResetSpeechTimer;
  final VoidCallback onNextSpeech;
  final VoidCallback onToggleAudioBeep;
  final VoidCallback onTestBeep;
  final ValueChanged<SideKey> onTogglePrepTimer;
  final void Function(SideKey side, int deltaSeconds) onAdjustPrepTimer;
  final ValueChanged<SideKey> onResetPrepTimer;

  @override
  Widget build(BuildContext context) {
    final config = kFormatConfigs[format]!;
    final speechProgress = activeSpeech.durationSeconds > 0
        ? (speechTimeRemaining / activeSpeech.durationSeconds).clamp(0.0, 1.0)
        : 0.0;
    final isExpired = speechTimeRemaining == 0;
    final isWarning = speechTimeRemaining > 0 && speechTimeRemaining <= 30;
    final isLastSpeech = activeSpeechIndex >= totalSpeeches - 1;

    final Color sideAccent;
    final Color sideSoft;
    final Color sideBorder;
    final String sideText;

    switch (activeSpeech.side) {
      case SpeechSide.side1:
        sideAccent = AppColors.bluePrimary;
        sideSoft = AppColors.blueSoft;
        sideBorder = AppColors.blueBorder;
        sideText = config.side1Name;
      case SpeechSide.side2:
        sideAccent = AppColors.redPrimary;
        sideSoft = AppColors.redSoft;
        sideBorder = AppColors.redBorder;
        sideText = config.side2Name;
      case SpeechSide.both:
        sideAccent = AppColors.violetPrimary;
        sideSoft = AppColors.violetSoft;
        sideBorder = AppColors.violetBorder;
        sideText = 'Both Sides';
    }

    final clockColor = isExpired
        ? AppColors.redPrimary
        : isWarning
            ? AppColors.amber
            : AppColors.navy;

    final progressColor = isExpired
        ? AppColors.redPrimary
        : isWarning
            ? AppColors.amber
            : sideAccent;

    return Column(
      children: [
        // Main Speech Countdown Card
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Header + Audio Beep Toggle
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.timer_outlined,
                            size: 18, color: AppColors.textSecondary),
                        SizedBox(width: 8),
                        Text(
                          'Speech Countdown Timer',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        InkWell(
                          onTap: onToggleAudioBeep,
                          borderRadius: BorderRadius.circular(10),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: audioBeepEnabled
                                  ? AppColors.emeraldSoft
                                  : const Color(0xFFF1F5F9),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: audioBeepEnabled
                                    ? AppColors.emeraldBorder
                                    : AppColors.border,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  audioBeepEnabled
                                      ? Icons.notifications_active_outlined
                                      : Icons.notifications_off_outlined,
                                  size: 15,
                                  color: audioBeepEnabled
                                      ? AppColors.emerald
                                      : AppColors.textMuted,
                                ),
                                const SizedBox(width: 5),
                                Text(
                                  audioBeepEnabled
                                      ? 'End Beep On'
                                      : 'End Beep Off',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: audioBeepEnabled
                                        ? const Color(0xFF065F46)
                                        : AppColors.textMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        if (audioBeepEnabled) ...[
                          const SizedBox(width: 6),
                          TextButton(
                            onPressed: onTestBeep,
                            style: TextButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 6,
                              ),
                              minimumSize: Size.zero,
                            ),
                            child: const Text(
                              'Test',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // Active Speech Metadata Box
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.canvas,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Wrap(
                              spacing: 8,
                              runSpacing: 4,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Text(
                                  'STAGE ${activeSpeech.order} OF $totalSpeeches',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 0.6,
                                    color: AppColors.textMuted,
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: sideSoft,
                                    borderRadius: BorderRadius.circular(999),
                                    border: Border.all(color: sideBorder),
                                  ),
                                  child: Text(
                                    sideText,
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: sideAccent,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${activeSpeech.order}. ${activeSpeech.label}',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            Text(
                              activeSpeech.fullName,
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          const Text(
                            'ALLOTTED',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textMuted,
                            ),
                          ),
                          Text(
                            formatTimeMMSS(activeSpeech.durationSeconds),
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textPrimary,
                              fontFeatures: [FontFeature.tabularFigures()],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // Late / Closing Speech No-New-Arguments Banner
                if (activeSpeech.noNewArgsNote != null) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.amberSoft,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.amberBorder),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.warning_amber_rounded,
                          size: 18,
                          color: AppColors.amber,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text.rich(
                            TextSpan(
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.amberDark,
                              ),
                              children: [
                                const TextSpan(
                                  text: 'Late / Closing Speech Reminder: ',
                                  style: TextStyle(fontWeight: FontWeight.w800),
                                ),
                                TextSpan(text: activeSpeech.noNewArgsNote),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],

                // Main MM:SS Countdown Display
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  child: Column(
                    children: [
                      Text(
                        formatTimeMMSS(speechTimeRemaining),
                        style: TextStyle(
                          fontSize: 64,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -1.5,
                          height: 1.05,
                          color: clockColor,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                      const SizedBox(height: 8),
                      if (isExpired)
                        _StatusBadge(
                          text: 'Time Expired — Speech Complete',
                          bg: AppColors.redSoft,
                          textColor: AppColors.redPrimary,
                        )
                      else if (isWarning)
                        _StatusBadge(
                          text: 'Under 30 seconds remaining',
                          bg: AppColors.amberSoft,
                          textColor: AppColors.amberDark,
                        )
                      else if (isSpeechRunning)
                        _StatusBadge(
                          text: 'Clock Running',
                          bg: AppColors.emeraldSoft,
                          textColor: AppColors.emerald,
                          dotColor: AppColors.emerald,
                        )
                      else
                        const Text(
                          'Paused · Ready',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.textMuted,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      const SizedBox(height: 16),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(999),
                        child: LinearProgressIndicator(
                          value: speechProgress,
                          minHeight: 9,
                          backgroundColor: const Color(0xFFF1F5F9),
                          valueColor: AlwaysStoppedAnimation(progressColor),
                        ),
                      ),
                    ],
                  ),
                ),

                // Primary Controls (Start/Pause, Reset, Next Speech)
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        onPressed:
                            (isExpired && !isSpeechRunning) ? null : onToggleSpeechTimer,
                        style: FilledButton.styleFrom(
                          backgroundColor: isSpeechRunning
                              ? AppColors.amber
                              : AppColors.navy,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        icon: Icon(
                          isSpeechRunning
                              ? Icons.pause_rounded
                              : Icons.play_arrow_rounded,
                          size: 20,
                        ),
                        label: Text(
                          isSpeechRunning ? 'Pause' : 'Start',
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: onResetSpeechTimer,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.textPrimary,
                          backgroundColor: AppColors.canvas,
                          side: const BorderSide(color: AppColors.border),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        icon: const Icon(Icons.refresh_rounded, size: 18),
                        label: const Text(
                          'Reset',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: isLastSpeech ? null : onNextSpeech,
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.bluePrimary,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        icon: const Icon(Icons.skip_next_rounded, size: 19),
                        label: Text(
                          isLastSpeech ? 'Final' : 'Next',
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),

        // Independent Side 1 (Blue) & Side 2 (Red) Prep Timers
        LayoutBuilder(
          builder: (context, constraints) {
            final sideBySide = constraints.maxWidth >= 520;
            final cards = [
              _PrepTimerCard(
                side: SideKey.side1,
                sideName: config.side1Name,
                defaultPrepSeconds: config.defaultPrepSeconds,
                remainingSeconds: prepRemaining[SideKey.side1] ?? 0,
                isRunning: runningPrepSide == SideKey.side1,
                isBlue: true,
                onToggle: () => onTogglePrepTimer(SideKey.side1),
                onAdjust: (delta) => onAdjustPrepTimer(SideKey.side1, delta),
                onReset: () => onResetPrepTimer(SideKey.side1),
              ),
              _PrepTimerCard(
                side: SideKey.side2,
                sideName: config.side2Name,
                defaultPrepSeconds: config.defaultPrepSeconds,
                remainingSeconds: prepRemaining[SideKey.side2] ?? 0,
                isRunning: runningPrepSide == SideKey.side2,
                isBlue: false,
                onToggle: () => onTogglePrepTimer(SideKey.side2),
                onAdjust: (delta) => onAdjustPrepTimer(SideKey.side2, delta),
                onReset: () => onResetPrepTimer(SideKey.side2),
              ),
            ];

            if (sideBySide) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: cards[0]),
                  const SizedBox(width: 12),
                  Expanded(child: cards[1]),
                ],
              );
            }
            return Column(
              children: [
                cards[0],
                const SizedBox(height: 12),
                cards[1],
              ],
            );
          },
        ),
      ],
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({
    required this.text,
    required this.bg,
    required this.textColor,
    this.dotColor,
  });

  final String text;
  final Color bg;
  final Color textColor;
  final Color? dotColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (dotColor != null) ...[
            Container(
              width: 7,
              height: 7,
              decoration: BoxDecoration(
                color: dotColor,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 6),
          ],
          Text(
            text,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }
}

class _PrepTimerCard extends StatelessWidget {
  const _PrepTimerCard({
    required this.side,
    required this.sideName,
    required this.defaultPrepSeconds,
    required this.remainingSeconds,
    required this.isRunning,
    required this.isBlue,
    required this.onToggle,
    required this.onAdjust,
    required this.onReset,
  });

  final SideKey side;
  final String sideName;
  final int defaultPrepSeconds;
  final int remainingSeconds;
  final bool isRunning;
  final bool isBlue;
  final VoidCallback onToggle;
  final ValueChanged<int> onAdjust;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    final primary = isBlue ? AppColors.bluePrimary : AppColors.redPrimary;
    final soft = isBlue ? AppColors.blueSoft : AppColors.redSoft;
    final border = isBlue ? AppColors.blueBorder : AppColors.redBorder;
    final dark = isBlue ? AppColors.blueDark : AppColors.redDark;

    final progress = defaultPrepSeconds > 0
        ? (remainingSeconds / defaultPrepSeconds).clamp(0.0, 1.0)
        : 0.0;
    final isZero = remainingSeconds == 0;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isRunning ? soft : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isRunning ? primary : border,
          width: isRunning ? 1.8 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 9,
                height: 9,
                decoration: BoxDecoration(
                  color: primary,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  '$sideName Prep',
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    color: dark,
                  ),
                ),
              ),
              Text(
                formatTimeMMSS(defaultPrepSeconds),
                style: const TextStyle(
                  fontSize: 11,
                  color: AppColors.textMuted,
                  fontWeight: FontWeight.w600,
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 4,
            children: [
              Text(
                formatTimeMMSS(remainingSeconds),
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w800,
                  color: isZero ? AppColors.redPrimary : primary,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: isZero
                      ? AppColors.redSoft
                      : isRunning
                          ? soft
                          : const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  isZero
                      ? 'Exhausted'
                      : isRunning
                          ? 'Running'
                          : 'Paused',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: isZero
                        ? AppColors.redPrimary
                        : isRunning
                            ? primary
                            : AppColors.textMuted,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 6,
              backgroundColor: const Color(0xFFF1F5F9),
              valueColor: AlwaysStoppedAnimation(primary),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                flex: 5,
                child: FilledButton.icon(
                  onPressed: (isZero && !isRunning) ? null : onToggle,
                  style: FilledButton.styleFrom(
                    backgroundColor: isRunning ? AppColors.amber : primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  icon: Icon(
                    isRunning ? Icons.pause_rounded : Icons.play_arrow_rounded,
                    size: 16,
                  ),
                  label: Text(
                    isRunning ? 'Pause' : 'Start',
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                flex: 3,
                child: OutlinedButton(
                  onPressed: () => onAdjust(-15),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    side: const BorderSide(color: AppColors.border),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: const Text(
                    '-15s',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                flex: 3,
                child: OutlinedButton(
                  onPressed: () => onAdjust(15),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    side: const BorderSide(color: AppColors.border),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: const Text(
                    '+15s',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          OutlinedButton.icon(
            onPressed: onReset,
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 8),
              side: const BorderSide(color: AppColors.border),
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            icon: const Icon(Icons.refresh_rounded,
                size: 14, color: AppColors.textSecondary),
            label: Text(
              'Reset to ${formatTimeMMSS(defaultPrepSeconds)}',
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
