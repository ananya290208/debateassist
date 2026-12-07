import 'package:material_ui/material_ui.dart';
import '../data/msdl_config.dart';
import '../state/round_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/ballot_summary_dialog.dart';
import '../widgets/decision_feedback_card.dart';
import '../widgets/grading_rubric.dart';
import '../widgets/header_bar.dart';
import '../widgets/participants_card.dart';
import '../widgets/quick_guide_dialog.dart';
import '../widgets/reset_confirm_dialog.dart';
import '../widgets/round_setup_card.dart';
import '../widgets/speech_schedule_notes.dart';
import '../widgets/timer_dashboard.dart';

class JudgeAssistantScreen extends StatefulWidget {
  const JudgeAssistantScreen({
    super.key,
    this.controller,
  });

  final RoundController? controller;

  @override
  State<JudgeAssistantScreen> createState() => _JudgeAssistantScreenState();
}

class _JudgeAssistantScreenState extends State<JudgeAssistantScreen> {
  late final RoundController _controller;
  late final bool _ownsController;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _controller = widget.controller ?? RoundController();
    _controller.init();
  }

  @override
  void dispose() {
    if (_ownsController) {
      _controller.dispose();
    }
    super.dispose();
  }

  void _showSnack(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 3),
        ),
      );
  }

  Future<void> _openQuickGuide() async {
    await showDialog<void>(
      context: context,
      builder: (_) => const QuickGuideDialog(),
    );
  }

  Future<void> _openBallotSummary() async {
    await showDialog<void>(
      context: context,
      builder: (_) => BallotSummaryDialog(state: _controller.state),
    );
  }

  Future<void> _requestReset() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => ResetConfirmDialog(format: _controller.state.format),
    );
    if (confirmed == true) {
      _controller.resetRound();
      if (mounted) {
        _showSnack(
          'Reset ${_controller.config.shortName} round to defaults',
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) {
        final state = _controller.state;
        final cfg = _controller.config;
        final rev = _controller.revision;

        return Scaffold(
          body: Column(
            children: [
              // Sticky Header + Tabroom Reminder Banner
              HeaderBar(
                format: state.format,
                division: state.division,
                lastSavedAt: state.lastSavedAt,
                onOpenQuickGuide: _openQuickGuide,
                onLoadSample: () {
                  _controller.loadSampleRound();
                  _showSnack('Loaded sample ${cfg.shortName} Varsity round');
                },
                onRequestReset: _requestReset,
                onOpenSummary: _openBallotSummary,
              ),

              // Main Scrollable Responsive Workspace
              Expanded(
                child: SingleChildScrollView(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1280),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 20,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // 1. Round Setup & Resolution
                            RoundSetupCard(
                              revision: rev,
                              format: state.format,
                              division: state.division,
                              roundNumber: state.roundNumber,
                              roomNumber: state.roomNumber,
                              resolution: state.resolution,
                              onChangeFormat: (fmt) {
                                _controller.changeFormat(fmt);
                                _showSnack(
                                  'Switched to ${kFormatConfigs[fmt]!.name} (${kFormatConfigs[fmt]!.shortName})',
                                );
                              },
                              onChangeDivision: _controller.setDivision,
                              onChangeRoundNumber: _controller.setRoundNumber,
                              onChangeRoomNumber: _controller.setRoomNumber,
                              onChangeResolution: _controller.setResolution,
                            ),
                            const SizedBox(height: 20),

                            // 2. Timers + Participants & Flow Schedule (2-column on wide screens)
                            LayoutBuilder(
                              builder: (context, constraints) {
                                final isWide = constraints.maxWidth >= 1040;

                                final timerPanel = TimerDashboard(
                                  format: state.format,
                                  activeSpeech: _controller.activeSpeech,
                                  activeSpeechIndex:
                                      _controller.safeSpeechIndex,
                                  totalSpeeches: cfg.speeches.length,
                                  speechTimeRemaining:
                                      state.speechTimeRemaining,
                                  isSpeechRunning: _controller.isSpeechRunning,
                                  prepRemaining: state.prepRemaining,
                                  runningPrepSide: _controller.runningPrepSide,
                                  audioBeepEnabled: state.audioBeepEnabled,
                                  onToggleSpeechTimer:
                                      _controller.toggleSpeechTimer,
                                  onResetSpeechTimer:
                                      _controller.resetSpeechTimer,
                                  onNextSpeech: _controller.nextSpeech,
                                  onToggleAudioBeep:
                                      _controller.toggleAudioBeep,
                                  onTestBeep: _controller.testBeep,
                                  onTogglePrepTimer:
                                      _controller.togglePrepTimer,
                                  onAdjustPrepTimer:
                                      _controller.adjustPrepTimer,
                                  onResetPrepTimer: _controller.resetPrepTimer,
                                );

                                final rightColumn = Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    ParticipantsCard(
                                      revision: rev,
                                      format: state.format,
                                      side1: state.side1,
                                      side2: state.side2,
                                      onUpdateSchoolCode:
                                          _controller.updateSchoolCode,
                                      onUpdateSpeakerName:
                                          _controller.updateSpeakerName,
                                    ),
                                    const SizedBox(height: 20),
                                    SpeechScheduleNotes(
                                      revision: rev,
                                      format: state.format,
                                      activeSpeechIndex:
                                          _controller.safeSpeechIndex,
                                      speechDone: state.speechDone,
                                      speechNotes: state.speechNotes,
                                      onSelectSpeech: _controller.selectSpeech,
                                      onToggleSpeechDone:
                                          _controller.toggleSpeechDone,
                                      onUpdateSpeechNote:
                                          _controller.updateSpeechNote,
                                    ),
                                  ],
                                );

                                if (isWide) {
                                  return Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Expanded(flex: 5, child: timerPanel),
                                      const SizedBox(width: 20),
                                      Expanded(flex: 7, child: rightColumn),
                                    ],
                                  );
                                }

                                return Column(
                                  children: [
                                    timerPanel,
                                    const SizedBox(height: 20),
                                    rightColumn,
                                  ],
                                );
                              },
                            ),
                            const SizedBox(height: 24),

                            // 3. 5-Parameter Grading Rubric & Speaker Points
                            GradingRubric(
                              revision: rev,
                              format: state.format,
                              side1: state.side1,
                              side2: state.side2,
                              onUpdateRubric: _controller.updateRubric,
                              onUpdateSpeakerPoints:
                                  _controller.updateSpeakerPoints,
                              onSyncSpeakerPoints:
                                  _controller.syncSpeakerPointsFromRubric,
                            ),
                            const SizedBox(height: 24),

                            // 4. Decision, RFD & Feedback
                            DecisionFeedbackCard(
                              revision: rev,
                              state: state,
                              onSelectWinner: _controller.selectWinner,
                              onUpdateRfd: _controller.updateRfd,
                              onUpdateSide1Feedback:
                                  _controller.updateSide1Feedback,
                              onUpdateSide2Feedback:
                                  _controller.updateSide2Feedback,
                              onOpenBallotSummary: _openBallotSummary,
                            ),
                            const SizedBox(height: 28),

                            // Footer
                            const Divider(color: AppColors.border),
                            const Padding(
                              padding: EdgeInsets.symmetric(vertical: 12),
                              child: Wrap(
                                alignment: WrapAlignment.spaceBetween,
                                spacing: 12,
                                runSpacing: 6,
                                children: [
                                  Text(
                                    'MSDL Debate Judge Assistant · Massachusetts Speech & Debate League Companion (LD & PF)',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: AppColors.textMuted,
                                    ),
                                  ),
                                  Text(
                                    'All round data auto-saves locally on your device.',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: AppColors.textMuted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
