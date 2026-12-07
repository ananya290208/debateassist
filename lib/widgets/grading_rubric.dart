import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import '../data/msdl_config.dart';
import '../models/debate_models.dart';
import '../theme/app_theme.dart';
import '../utils/scoring.dart';

class GradingRubric extends StatelessWidget {
  const GradingRubric({
    super.key,
    required this.revision,
    required this.format,
    required this.side1,
    required this.side2,
    required this.onUpdateRubric,
    required this.onUpdateSpeakerPoints,
    required this.onSyncSpeakerPoints,
  });

  final int revision;
  final DebateFormat format;
  final SideData side1;
  final SideData side2;
  final void Function(
    SideKey side,
    int speakerIndex,
    RubricParameterKey param,
    double value,
  ) onUpdateRubric;
  final void Function(
    SideKey side,
    int speakerIndex,
    double value, {
    bool bumpRevision,
  }) onUpdateSpeakerPoints;
  final void Function(SideKey side, int speakerIndex) onSyncSpeakerPoints;

  @override
  Widget build(BuildContext context) {
    final config = kFormatConfigs[format]!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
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
                Icon(Icons.calculate_outlined,
                    size: 18, color: AppColors.textSecondary),
                SizedBox(width: 8),
                Text(
                  '5-Parameter Grading Rubric & Speaker Points',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
            Text(
              'Scale: 1.0–10.0 (0.5 steps) · Speaker Points: 25.0–30.0',
              style: TextStyle(fontSize: 12, color: AppColors.textMuted),
            ),
          ],
        ),
        const SizedBox(height: 12),
        LayoutBuilder(
          builder: (context, constraints) {
            final sideBySide = constraints.maxWidth >= 900;
            final side1Panel = _SideGradingPanel(
              revision: revision,
              sideKey: SideKey.side1,
              sideName: config.side1Name,
              data: side1,
              isBlue: true,
              onUpdateRubric: onUpdateRubric,
              onUpdateSpeakerPoints: onUpdateSpeakerPoints,
              onSyncSpeakerPoints: onSyncSpeakerPoints,
            );
            final side2Panel = _SideGradingPanel(
              revision: revision,
              sideKey: SideKey.side2,
              sideName: config.side2Name,
              data: side2,
              isBlue: false,
              onUpdateRubric: onUpdateRubric,
              onUpdateSpeakerPoints: onUpdateSpeakerPoints,
              onSyncSpeakerPoints: onSyncSpeakerPoints,
            );

            if (sideBySide) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: side1Panel),
                  const SizedBox(width: 14),
                  Expanded(child: side2Panel),
                ],
              );
            }
            return Column(
              children: [
                side1Panel,
                const SizedBox(height: 14),
                side2Panel,
              ],
            );
          },
        ),
      ],
    );
  }
}

class _SideGradingPanel extends StatelessWidget {
  const _SideGradingPanel({
    required this.revision,
    required this.sideKey,
    required this.sideName,
    required this.data,
    required this.isBlue,
    required this.onUpdateRubric,
    required this.onUpdateSpeakerPoints,
    required this.onSyncSpeakerPoints,
  });

  final int revision;
  final SideKey sideKey;
  final String sideName;
  final SideData data;
  final bool isBlue;
  final void Function(
    SideKey side,
    int speakerIndex,
    RubricParameterKey param,
    double value,
  ) onUpdateRubric;
  final void Function(
    SideKey side,
    int speakerIndex,
    double value, {
    bool bumpRevision,
  }) onUpdateSpeakerPoints;
  final void Function(SideKey side, int speakerIndex) onSyncSpeakerPoints;

  @override
  Widget build(BuildContext context) {
    final primary = isBlue ? AppColors.bluePrimary : AppColors.redPrimary;
    final soft = isBlue ? AppColors.blueSoft : AppColors.redSoft;
    final border = isBlue ? AppColors.blueBorder : AppColors.redBorder;
    final dark = isBlue ? AppColors.blueDark : AppColors.redDark;

    final teamTotal = getSideTotalSpeakerPoints(data.speakers);
    final teamAvg = getSideAverageSpeakerPoints(data.speakers);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: soft.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 6,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: primary,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    data.schoolCode.trim().isNotEmpty
                        ? '$sideName · ${data.schoolCode.trim()}'
                        : sideName,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: dark,
                    ),
                  ),
                ],
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: border),
                ),
                child: Text(
                  data.speakers.length > 1
                      ? 'Team Total: ${teamTotal.toStringAsFixed(1)} (Avg ${teamAvg.toStringAsFixed(1)})'
                      : 'Speaker Points: ${teamTotal.toStringAsFixed(1)} / 30.0',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    color: primary,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          for (int idx = 0; idx < data.speakers.length; idx++) ...[
            if (idx > 0) const SizedBox(height: 12),
            _SpeakerRubricCard(
              revision: revision,
              sideKey: sideKey,
              speaker: data.speakers[idx],
              speakerIndex: idx,
              isBlue: isBlue,
              onUpdateRubric: (param, value) =>
                  onUpdateRubric(sideKey, idx, param, value),
              onUpdateSpeakerPoints: (value, {bool bumpRevision = false}) =>
                  onUpdateSpeakerPoints(
                sideKey,
                idx,
                value,
                bumpRevision: bumpRevision,
              ),
              onSyncSpeakerPoints: () => onSyncSpeakerPoints(sideKey, idx),
            ),
          ],
        ],
      ),
    );
  }
}

class _SpeakerRubricCard extends StatelessWidget {
  const _SpeakerRubricCard({
    required this.revision,
    required this.sideKey,
    required this.speaker,
    required this.speakerIndex,
    required this.isBlue,
    required this.onUpdateRubric,
    required this.onUpdateSpeakerPoints,
    required this.onSyncSpeakerPoints,
  });

  final int revision;
  final SideKey sideKey;
  final SpeakerEntry speaker;
  final int speakerIndex;
  final bool isBlue;
  final void Function(RubricParameterKey param, double value) onUpdateRubric;
  final void Function(double value, {bool bumpRevision}) onUpdateSpeakerPoints;
  final VoidCallback onSyncSpeakerPoints;

  @override
  Widget build(BuildContext context) {
    final primary = isBlue ? AppColors.bluePrimary : AppColors.redPrimary;
    final soft = isBlue ? AppColors.blueSoft : AppColors.redSoft;
    final border = isBlue ? AppColors.blueBorder : AppColors.redBorder;

    final rubricAvg = calculateRubricAverage(speaker.rubric);
    final rubricTotal = calculateRubricTotal(speaker.rubric);
    final calculatedPts = calculateSpeakerPointsFromRubric(speaker.rubric);
    final displayName =
        speaker.name.trim().isNotEmpty ? speaker.name.trim() : speaker.slotLabel;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Speaker Name + Avg/Total Pill
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      displayName,
                      style: const TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    Text(
                      speaker.slotLabel,
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: AppColors.canvas,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    const Text(
                      'AVG / TOTAL',
                      style: TextStyle(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textMuted,
                      ),
                    ),
                    Text(
                      '${rubricAvg.toStringAsFixed(2)}/10 · ${rubricTotal.toStringAsFixed(1)}/50',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const Divider(height: 20, color: Color(0xFFF1F5F9)),

          // 5 Rubric Parameters (1.0 - 10.0 in 0.5 steps)
          for (final param in kRubricParameters) ...[
            _RubricParameterRow(
              meta: param,
              value: speaker.rubric[param.key] ?? 7.0,
              primary: primary,
              soft: soft,
              onChanged: (v) => onUpdateRubric(param.key, v),
            ),
            const SizedBox(height: 8),
          ],

          // Speaker Points Box (25.0 - 30.0)
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: soft.withValues(alpha: 0.7),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 10,
                  runSpacing: 8,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.workspace_premium_outlined,
                                size: 16, color: primary),
                            const SizedBox(width: 5),
                            const Text(
                              'Speaker Points (25.0 – 30.0)',
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w800,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          speaker.manualSpeakerPoints
                              ? 'Manual override · Rubric suggests ${calculatedPts.toStringAsFixed(1)}'
                              : 'Auto-calculated from rubric (0.1 / 0.5 decimals supported)',
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                    _SpeakerPointsEditor(
                      value: speaker.speakerPoints,
                      revision: revision,
                      onChanged: (val, {bool bumpRevision = false}) =>
                          onUpdateSpeakerPoints(val, bumpRevision: bumpRevision),
                    ),
                  ],
                ),
                if (speaker.manualSpeakerPoints) ...[
                  const SizedBox(height: 6),
                  InkWell(
                    onTap: onSyncSpeakerPoints,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.sync_rounded,
                            size: 13, color: AppColors.textSecondary),
                        const SizedBox(width: 4),
                        Text(
                          'Re-sync to rubric suggestion (${calculatedPts.toStringAsFixed(1)})',
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textSecondary,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RubricParameterRow extends StatelessWidget {
  const _RubricParameterRow({
    required this.meta,
    required this.value,
    required this.primary,
    required this.soft,
    required this.onChanged,
  });

  final RubricParameterMeta meta;
  final double value;
  final Color primary;
  final Color soft;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    meta.label,
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  Text(
                    meta.description,
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _StepButton(
                  label: '-',
                  onTap: () => onChanged((value - 0.5).clamp(1.0, 10.0)),
                ),
                const SizedBox(width: 4),
                Container(
                  width: 40,
                  padding: const EdgeInsets.symmetric(vertical: 3),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: soft,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    value.toStringAsFixed(1),
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: primary,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                _StepButton(
                  label: '+',
                  onTap: () => onChanged((value + 0.5).clamp(1.0, 10.0)),
                ),
              ],
            ),
          ],
        ),
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            activeTrackColor: primary,
            inactiveTrackColor: AppColors.border,
            thumbColor: primary,
            overlayColor: primary.withValues(alpha: 0.14),
            trackHeight: 4,
            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 7),
            overlayShape: const RoundSliderOverlayShape(overlayRadius: 14),
          ),
          child: Slider(
            min: 1.0,
            max: 10.0,
            divisions: 18, // 0.5 steps from 1.0 to 10.0
            value: value.clamp(1.0, 10.0),
            onChanged: (v) => onChanged((v * 2).round() / 2),
          ),
        ),
      ],
    );
  }
}

class _StepButton extends StatelessWidget {
  const _StepButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Container(
        width: 24,
        height: 24,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: const Color(0xFFF1F5F9),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: AppColors.border),
        ),
        child: Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
          ),
        ),
      ),
    );
  }
}

class _SpeakerPointsEditor extends StatefulWidget {
  const _SpeakerPointsEditor({
    required this.value,
    required this.revision,
    required this.onChanged,
  });

  final double value;
  final int revision;
  final void Function(double value, {bool bumpRevision}) onChanged;

  @override
  State<_SpeakerPointsEditor> createState() => _SpeakerPointsEditorState();
}

class _SpeakerPointsEditorState extends State<_SpeakerPointsEditor> {
  late final TextEditingController _controller;
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.value.toStringAsFixed(1));
  }

  @override
  void didUpdateWidget(covariant _SpeakerPointsEditor oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_focusNode.hasFocus || oldWidget.revision != widget.revision) {
      final formatted = widget.value.toStringAsFixed(1);
      if (_controller.text != formatted) {
        _controller.text = formatted;
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _NudgeButton(
          label: '-.1',
          onTap: () {
            final next = clampSpeakerPoints(widget.value - 0.1);
            _controller.text = next.toStringAsFixed(1);
            widget.onChanged(next);
          },
        ),
        const SizedBox(width: 5),
        SizedBox(
          width: 68,
          child: TextField(
            controller: _controller,
            focusNode: _focusNode,
            textAlign: TextAlign.center,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'^\d{0,2}(\.\d{0,1})?$')),
            ],
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
              fontFeatures: [FontFeature.tabularFigures()],
            ),
            decoration: const InputDecoration(
              fillColor: Colors.white,
              contentPadding: EdgeInsets.symmetric(horizontal: 6, vertical: 8),
            ),
            onChanged: (raw) {
              final parsed = double.tryParse(raw);
              if (parsed != null && parsed >= 25.0 && parsed <= 30.0) {
                widget.onChanged(parsed);
              }
            },
            onEditingComplete: () {
              final parsed = double.tryParse(_controller.text);
              final clamped =
                  parsed != null ? clampSpeakerPoints(parsed) : widget.value;
              _controller.text = clamped.toStringAsFixed(1);
              widget.onChanged(clamped);
              _focusNode.unfocus();
            },
          ),
        ),
        const SizedBox(width: 5),
        _NudgeButton(
          label: '+.1',
          onTap: () {
            final next = clampSpeakerPoints(widget.value + 0.1);
            _controller.text = next.toStringAsFixed(1);
            widget.onChanged(next);
          },
        ),
      ],
    );
  }
}

class _NudgeButton extends StatelessWidget {
  const _NudgeButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        height: 34,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.border),
        ),
        child: Text(
          label,
          style: const TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w800,
            color: AppColors.textSecondary,
            fontFeatures: [FontFeature.tabularFigures()],
          ),
        ),
      ),
    );
  }
}
