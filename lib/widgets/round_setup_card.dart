import 'package:material_ui/material_ui.dart';
import '../data/msdl_config.dart';
import '../models/debate_models.dart';
import '../theme/app_theme.dart';
import '../utils/scoring.dart';

class RoundSetupCard extends StatelessWidget {
  const RoundSetupCard({
    super.key,
    required this.revision,
    required this.format,
    required this.division,
    required this.roundNumber,
    required this.roomNumber,
    required this.resolution,
    required this.onChangeFormat,
    required this.onChangeDivision,
    required this.onChangeRoundNumber,
    required this.onChangeRoomNumber,
    required this.onChangeResolution,
  });

  final int revision;
  final DebateFormat format;
  final Division division;
  final String roundNumber;
  final String roomNumber;
  final String resolution;
  final ValueChanged<DebateFormat> onChangeFormat;
  final ValueChanged<Division> onChangeDivision;
  final ValueChanged<String> onChangeRoundNumber;
  final ValueChanged<String> onChangeRoomNumber;
  final void Function(String value, {bool fromPreset}) onChangeResolution;

  @override
  Widget build(BuildContext context) {
    final activeCfg = kFormatConfigs[format]!;
    final currentPreset =
        activeCfg.topicPresets.contains(resolution) ? resolution : null;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Section Title
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 12,
              runSpacing: 6,
              children: [
                const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.tune_rounded,
                        size: 18, color: AppColors.textSecondary),
                    SizedBox(width: 8),
                    Text(
                      'Round Setup & Resolution',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
                Text(
                  '${activeCfg.speeches.length} speeches · ${formatTimeMMSS(activeCfg.defaultPrepSeconds)} prep per side',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Format Switcher (LD vs PF)
            LayoutBuilder(
              builder: (context, constraints) {
                final isRow = constraints.maxWidth >= 600;
                final cards = DebateFormat.values.map((fmt) {
                  final cfg = kFormatConfigs[fmt]!;
                  final selected = fmt == format;
                  return InkWell(
                    onTap: () => onChangeFormat(fmt),
                    borderRadius: BorderRadius.circular(14),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 160),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: selected ? AppColors.navy : AppColors.canvas,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: selected ? AppColors.navy : AppColors.border,
                          width: selected ? 1.8 : 1,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  '${cfg.name} (${cfg.shortName})',
                                  style: TextStyle(
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w800,
                                    color: selected
                                        ? Colors.white
                                        : AppColors.textPrimary,
                                  ),
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: selected
                                      ? AppColors.bluePrimary
                                          .withValues(alpha: 0.35)
                                      : Colors.white,
                                  borderRadius: BorderRadius.circular(999),
                                  border: Border.all(
                                    color: selected
                                        ? const Color(0xFF60A5FA)
                                            .withValues(alpha: 0.45)
                                        : AppColors.border,
                                  ),
                                ),
                                child: Text(
                                  cfg.speakersPerSide == 1 ? '1v1' : '2v2',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: selected
                                        ? const Color(0xFFBFDBFE)
                                        : AppColors.textSecondary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 5),
                          Text(
                            '${cfg.side1Name} vs. ${cfg.side2Name} · ${cfg.speeches.length} stages · ${formatTimeMMSS(cfg.defaultPrepSeconds)} prep',
                            style: TextStyle(
                              fontSize: 12,
                              color: selected
                                  ? const Color(0xFFCBD5E1)
                                  : AppColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList();

                if (isRow) {
                  return Row(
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
                    const SizedBox(height: 10),
                    cards[1],
                  ],
                );
              },
            ),
            const SizedBox(height: 16),

            // Division, Round #, Room #
            LayoutBuilder(
              builder: (context, constraints) {
                final isWide = constraints.maxWidth >= 680;
                final divisionField = Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'DIVISION',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.6,
                        color: AppColors.textMuted,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Row(
                        children: Division.values.map((div) {
                          final selected = division == div;
                          return Expanded(
                            child: InkWell(
                              onTap: () => onChangeDivision(div),
                              borderRadius: BorderRadius.circular(8),
                              child: Container(
                                padding: const EdgeInsets.symmetric(vertical: 8),
                                decoration: BoxDecoration(
                                  color: selected
                                      ? Colors.white
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(8),
                                  boxShadow: selected
                                      ? [
                                          BoxShadow(
                                            color: Colors.black
                                                .withValues(alpha: 0.06),
                                            blurRadius: 3,
                                            offset: const Offset(0, 1),
                                          ),
                                        ]
                                      : null,
                                ),
                                child: Text(
                                  div.label,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: selected
                                        ? AppColors.textPrimary
                                        : AppColors.textMuted,
                                  ),
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ],
                );

                final roundField = Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'ROUND #',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.6,
                        color: AppColors.textMuted,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextFormField(
                      key: ValueKey('round-$revision'),
                      initialValue: roundNumber,
                      onChanged: onChangeRoundNumber,
                      decoration: const InputDecoration(
                        prefixIcon: Icon(Icons.tag_rounded, size: 18),
                        hintText: 'e.g. Round 2 / Quarters',
                      ),
                    ),
                  ],
                );

                final roomField = Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'ROOM #',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.6,
                        color: AppColors.textMuted,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextFormField(
                      key: ValueKey('room-$revision'),
                      initialValue: roomNumber,
                      onChanged: onChangeRoomNumber,
                      decoration: const InputDecoration(
                        prefixIcon: Icon(Icons.place_outlined, size: 18),
                        hintText: 'e.g. Room 204',
                      ),
                    ),
                  ],
                );

                if (isWide) {
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 5, child: divisionField),
                      const SizedBox(width: 12),
                      Expanded(flex: 4, child: roundField),
                      const SizedBox(width: 12),
                      Expanded(flex: 4, child: roomField),
                    ],
                  );
                }
                return Column(
                  children: [
                    divisionField,
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(child: roundField),
                        const SizedBox(width: 12),
                        Expanded(child: roomField),
                      ],
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 16),

            // Resolution / Topic + Sample Presets
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 10,
              runSpacing: 8,
              children: [
                const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.bookmark_outline_rounded,
                        size: 16, color: AppColors.textMuted),
                    SizedBox(width: 5),
                    Text(
                      'RESOLUTION / TOPIC',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.6,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 380),
                  child: DropdownButtonFormField<String>(
                    key: ValueKey('preset-$format-$revision-${currentPreset ?? 'custom'}'),
                    initialValue: currentPreset,
                    isExpanded: true,
                    decoration: InputDecoration(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 8,
                      ),
                      hintText: 'Load ${activeCfg.shortName} topic preset…',
                      hintStyle: const TextStyle(fontSize: 12),
                    ),
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textPrimary,
                    ),
                    items: [
                      for (int i = 0; i < activeCfg.topicPresets.length; i++)
                        DropdownMenuItem(
                          value: activeCfg.topicPresets[i],
                          child: Text(
                            'Preset ${i + 1}: ${activeCfg.topicPresets[i]}',
                            overflow: TextOverflow.ellipsis,
                            maxLines: 1,
                          ),
                        ),
                    ],
                    onChanged: (val) {
                      if (val != null) {
                        onChangeResolution(val, fromPreset: true);
                      }
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            TextFormField(
              key: ValueKey('resolution-$revision'),
              initialValue: resolution,
              maxLines: 2,
              minLines: 2,
              onChanged: (val) => onChangeResolution(val, fromPreset: false),
              decoration: const InputDecoration(
                hintText: 'Enter the official MSDL / NSDA resolution or custom topic…',
              ),
            ),
          ],
        ),
      ),
    );
  }
}
