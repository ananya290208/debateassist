import 'package:material_ui/material_ui.dart';
import '../data/msdl_config.dart';
import '../models/debate_models.dart';
import '../theme/app_theme.dart';
import '../utils/scoring.dart';

class SpeechScheduleNotes extends StatefulWidget {
  const SpeechScheduleNotes({
    super.key,
    required this.revision,
    required this.format,
    required this.activeSpeechIndex,
    required this.speechDone,
    required this.speechNotes,
    required this.onSelectSpeech,
    required this.onToggleSpeechDone,
    required this.onUpdateSpeechNote,
  });

  final int revision;
  final DebateFormat format;
  final int activeSpeechIndex;
  final Map<String, bool> speechDone;
  final Map<String, String> speechNotes;
  final ValueChanged<int> onSelectSpeech;
  final ValueChanged<String> onToggleSpeechDone;
  final void Function(String speechId, String note) onUpdateSpeechNote;

  @override
  State<SpeechScheduleNotes> createState() => _SpeechScheduleNotesState();
}

class _SpeechScheduleNotesState extends State<SpeechScheduleNotes> {
  bool _expandAll = false;
  final Map<String, bool> _expandedIds = {};

  @override
  Widget build(BuildContext context) {
    final config = kFormatConfigs[widget.format]!;
    final speeches = config.speeches;
    final doneCount =
        speeches.where((s) => widget.speechDone[s.id] == true).length;
    final progress = speeches.isEmpty ? 0.0 : doneCount / speeches.length;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              children: [
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 10,
                  runSpacing: 8,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.checklist_rounded,
                            size: 18, color: AppColors.textSecondary),
                        const SizedBox(width: 8),
                        const Text(
                          'Speech Schedule & Flow Notes',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.navy,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            '$doneCount/${speeches.length} Done',
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                              fontFeatures: [FontFeature.tabularFigures()],
                            ),
                          ),
                        ),
                      ],
                    ),
                    OutlinedButton.icon(
                      onPressed: () => setState(() => _expandAll = !_expandAll),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 7,
                        ),
                        side: const BorderSide(color: AppColors.border),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      icon: Icon(
                        _expandAll
                            ? Icons.unfold_less_rounded
                            : Icons.unfold_more_rounded,
                        size: 16,
                      ),
                      label: Text(
                        _expandAll
                            ? 'Collapse Inactive Notes'
                            : 'Expand All Notes',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(999),
                        child: LinearProgressIndicator(
                          value: progress,
                          minHeight: 7,
                          backgroundColor: const Color(0xFFF1F5F9),
                          valueColor: const AlwaysStoppedAnimation(
                            AppColors.emerald,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      '${(progress * 100).round()}%',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textMuted,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: AppColors.border),

          // Speeches List
          for (int i = 0; i < speeches.length; i++) ...[
            if (i > 0) const Divider(height: 1, color: Color(0xFFF1F5F9)),
            _buildSpeechRow(context, config, speeches[i], i),
          ],
        ],
      ),
    );
  }

  Widget _buildSpeechRow(
    BuildContext context,
    FormatDefinition config,
    SpeechStage speech,
    int index,
  ) {
    final isActive = index == widget.activeSpeechIndex;
    final isDone = widget.speechDone[speech.id] == true;
    final noteText = widget.speechNotes[speech.id] ?? '';
    final hasNote = noteText.trim().isNotEmpty;
    final isNoteVisible =
        _expandAll || isActive || (_expandedIds[speech.id] == true);

    final Color sideText;
    final Color sideBg;
    final Color sideBorder;
    final String sideLabel;
    switch (speech.side) {
      case SpeechSide.side1:
        sideText = AppColors.bluePrimary;
        sideBg = AppColors.blueSoft;
        sideBorder = AppColors.blueBorder;
        sideLabel = config.side1Short;
      case SpeechSide.side2:
        sideText = AppColors.redPrimary;
        sideBg = AppColors.redSoft;
        sideBorder = AppColors.redBorder;
        sideLabel = config.side2Short;
      case SpeechSide.both:
        sideText = AppColors.violetPrimary;
        sideBg = AppColors.violetSoft;
        sideBorder = AppColors.violetBorder;
        sideLabel = 'Crossfire';
    }

    return Container(
      color: isActive ? AppColors.blueSoft.withValues(alpha: 0.45) : Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Checkbox(
                value: isDone,
                activeColor: AppColors.emerald,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(5),
                ),
                onChanged: (_) => widget.onToggleSpeechDone(speech.id),
              ),
              Expanded(
                child: InkWell(
                  onTap: () => widget.onSelectSpeech(index),
                  borderRadius: BorderRadius.circular(8),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          '${speech.order}. ${speech.label}',
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w800,
                            decoration:
                                isDone ? TextDecoration.lineThrough : null,
                            color: isDone
                                ? AppColors.textMuted
                                : AppColors.textPrimary,
                          ),
                        ),
                        Text(
                          '(${formatTimeMMSS(speech.durationSeconds)})',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textMuted,
                            fontFeatures: [FontFeature.tabularFigures()],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: sideBg,
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(color: sideBorder),
                          ),
                          child: Text(
                            sideLabel.toUpperCase(),
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              color: sideText,
                            ),
                          ),
                        ),
                        if (isActive)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.navy,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: const Text(
                              'ACTIVE',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        if (speech.noNewArgsNote != null)
                          Tooltip(
                            message: speech.noNewArgsNote!,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.amberSoft,
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(color: AppColors.amberBorder),
                              ),
                              child: const Text(
                                'No new args',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.amberDark,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
              if (!isActive)
                TextButton(
                  onPressed: () => widget.onSelectSpeech(index),
                  style: TextButton.styleFrom(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    minimumSize: Size.zero,
                  ),
                  child: const Text(
                    'Set Clock',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                  ),
                ),
              const SizedBox(width: 4),
              InkWell(
                onTap: () => setState(() {
                  _expandedIds[speech.id] = !(_expandedIds[speech.id] == true);
                }),
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                  decoration: BoxDecoration(
                    color: hasNote ? AppColors.emeraldSoft : Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color:
                          hasNote ? AppColors.emeraldBorder : AppColors.border,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        hasNote ? 'Notes ✓' : 'Notes',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: hasNote
                              ? const Color(0xFF065F46)
                              : AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(width: 2),
                      Icon(
                        isNoteVisible
                            ? Icons.keyboard_arrow_up_rounded
                            : Icons.keyboard_arrow_down_rounded,
                        size: 16,
                        color: hasNote
                            ? const Color(0xFF065F46)
                            : AppColors.textSecondary,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          if (isNoteVisible)
            Padding(
              padding: const EdgeInsets.only(left: 44, top: 6, bottom: 4),
              child: TextFormField(
                key: ValueKey('note-${speech.id}-${widget.revision}'),
                initialValue: noteText,
                minLines: isActive ? 3 : 2,
                maxLines: 6,
                onChanged: (val) => widget.onUpdateSpeechNote(speech.id, val),
                decoration: InputDecoration(
                  fillColor: Colors.white,
                  hintText:
                      'Flow notes for ${speech.order}. ${speech.label} (${speech.fullName}) — contentions, evidence, drops, weighing…',
                  hintStyle: const TextStyle(fontSize: 12.5),
                ),
                style: const TextStyle(fontSize: 13, height: 1.4),
              ),
            ),
        ],
      ),
    );
  }
}
