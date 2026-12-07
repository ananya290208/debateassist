import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import '../models/debate_models.dart';
import '../theme/app_theme.dart';
import '../utils/file_exporter.dart';
import '../utils/scoring.dart';
import '../utils/summary_export.dart';

class BallotSummaryDialog extends StatefulWidget {
  const BallotSummaryDialog({
    super.key,
    required this.state,
  });

  final RoundState state;

  @override
  State<BallotSummaryDialog> createState() => _BallotSummaryDialogState();
}

class _BallotSummaryDialogState extends State<BallotSummaryDialog> {
  bool _asMarkdown = false;
  bool _copied = false;
  String? _exportStatus;

  @override
  Widget build(BuildContext context) {
    final plainText =
        generateBallotSummaryText(widget.state, asMarkdown: false);
    final markdownText =
        generateBallotSummaryText(widget.state, asMarkdown: true);
    final activeText = _asMarkdown ? markdownText : plainText;
    final lowPoint = isLowPointWin(widget.state);

    final roundSlug = (widget.state.roundNumber.isNotEmpty
            ? widget.state.roundNumber
            : 'round')
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
        .replaceAll(RegExp(r'^-|-$'), '');
    final baseFileName =
        'msdl-${widget.state.format.name}-$roundSlug-ballot';

    return Dialog(
      insetPadding: const EdgeInsets.all(16),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 780, maxHeight: 740),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Container(
              color: AppColors.navy,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Row(
                children: [
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Tabroom-Ready Ballot Summary',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          'Review, copy, or download your round notes, speaker points, RFD, and feedback.',
                          style: TextStyle(
                            color: Color(0xFFCBD5E1),
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded, color: Colors.white),
                  ),
                ],
              ),
            ),

            // Mode Bar + Flags
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              decoration: const BoxDecoration(
                color: AppColors.canvas,
                border: Border(bottom: BorderSide(color: AppColors.border)),
              ),
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 10,
                runSpacing: 8,
                children: [
                  SegmentedButton<bool>(
                    segments: const [
                      ButtonSegment(
                        value: false,
                        icon: Icon(Icons.notes_rounded, size: 16),
                        label: Text('Plain Text (.txt)'),
                      ),
                      ButtonSegment(
                        value: true,
                        icon: Icon(Icons.code_rounded, size: 16),
                        label: Text('Markdown (.md)'),
                      ),
                    ],
                    selected: {_asMarkdown},
                    onSelectionChanged: (set) =>
                        setState(() => _asMarkdown = set.first),
                  ),
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    children: [
                      if (widget.state.winner == null)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.amberSoft,
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(color: AppColors.amberBorder),
                          ),
                          child: const Text(
                            'Winner not selected',
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.amberDark,
                            ),
                          ),
                        ),
                      if (lowPoint)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.redSoft,
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(color: AppColors.redBorder),
                          ),
                          child: const Text(
                            'Low-Point Win flagged',
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.redPrimary,
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),

            // Summary Preview
            Flexible(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.canvas,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: SingleChildScrollView(
                    child: SelectableText(
                      activeText,
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 12.5,
                        height: 1.5,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                ),
              ),
            ),

            // Export Status Toast Inline
            if (_exportStatus != null)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    _exportStatus!,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.emerald,
                    ),
                  ),
                ),
              ),

            // Footer Actions
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              decoration: const BoxDecoration(
                color: AppColors.canvas,
                border: Border(top: BorderSide(color: AppColors.border)),
              ),
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 12,
                runSpacing: 10,
                children: [
                  const Text(
                    'Official ballot submission must be completed on Tabroom.com.',
                    style: TextStyle(fontSize: 12, color: AppColors.textMuted),
                  ),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      OutlinedButton.icon(
                        onPressed: () async {
                          final msg = await exportTextFile(
                            content: plainText,
                            filename: '$baseFileName.txt',
                            mimeType: 'text/plain;charset=utf-8',
                          );
                          if (mounted) {
                            setState(() => _exportStatus = msg);
                          }
                        },
                        icon: const Icon(Icons.download_rounded, size: 17),
                        label: const Text('Download .txt'),
                      ),
                      OutlinedButton.icon(
                        onPressed: () async {
                          final msg = await exportTextFile(
                            content: markdownText,
                            filename: '$baseFileName.md',
                            mimeType: 'text/markdown;charset=utf-8',
                          );
                          if (mounted) {
                            setState(() => _exportStatus = msg);
                          }
                        },
                        icon: const Icon(Icons.download_rounded, size: 17),
                        label: const Text('Download .md'),
                      ),
                      FilledButton.icon(
                        onPressed: () async {
                          await Clipboard.setData(
                            ClipboardData(text: activeText),
                          );
                          if (!mounted) return;
                          setState(() {
                            _copied = true;
                            _exportStatus = 'Summary copied to clipboard!';
                          });
                          Future.delayed(const Duration(seconds: 2), () {
                            if (mounted) {
                              setState(() => _copied = false);
                            }
                          });
                        },
                        style: FilledButton.styleFrom(
                          backgroundColor: _copied
                              ? AppColors.emerald
                              : AppColors.bluePrimary,
                          foregroundColor: Colors.white,
                        ),
                        icon: Icon(
                          _copied
                              ? Icons.check_rounded
                              : Icons.content_copy_rounded,
                          size: 17,
                        ),
                        label: Text(_copied ? 'Copied!' : 'Copy Summary'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
