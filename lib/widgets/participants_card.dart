import 'package:material_ui/material_ui.dart';
import '../data/msdl_config.dart';
import '../models/debate_models.dart';
import '../theme/app_theme.dart';
import '../utils/scoring.dart';

class ParticipantsCard extends StatelessWidget {
  const ParticipantsCard({
    super.key,
    required this.revision,
    required this.format,
    required this.side1,
    required this.side2,
    required this.onUpdateSchoolCode,
    required this.onUpdateSpeakerName,
  });

  final int revision;
  final DebateFormat format;
  final SideData side1;
  final SideData side2;
  final void Function(SideKey side, String value) onUpdateSchoolCode;
  final void Function(SideKey side, int speakerIndex, String value)
      onUpdateSpeakerName;

  @override
  Widget build(BuildContext context) {
    final config = kFormatConfigs[format]!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 12,
          runSpacing: 4,
          children: [
            const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.groups_outlined,
                    size: 18, color: AppColors.textSecondary),
                SizedBox(width: 8),
                Text(
                  'Participants & School Codes',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
            Text(
              config.speakersPerSide == 1
                  ? '1 debater per side (LD)'
                  : '2 speakers per side (PF)',
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textMuted,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        LayoutBuilder(
          builder: (context, constraints) {
            final sideBySide = constraints.maxWidth >= 560;
            final card1 = _SideParticipantCard(
              revision: revision,
              sideKey: SideKey.side1,
              sideTitle: 'Side 1 · ${config.side1Name}',
              data: side1,
              isBlue: true,
              schoolHint: 'e.g. LEX-14 (Lexington HS)',
              onUpdateSchoolCode: (val) => onUpdateSchoolCode(SideKey.side1, val),
              onUpdateSpeakerName: (idx, val) =>
                  onUpdateSpeakerName(SideKey.side1, idx, val),
            );
            final card2 = _SideParticipantCard(
              revision: revision,
              sideKey: SideKey.side2,
              sideTitle: 'Side 2 · ${config.side2Name}',
              data: side2,
              isBlue: false,
              schoolHint: 'e.g. NEW-07 (Newton South HS)',
              onUpdateSchoolCode: (val) => onUpdateSchoolCode(SideKey.side2, val),
              onUpdateSpeakerName: (idx, val) =>
                  onUpdateSpeakerName(SideKey.side2, idx, val),
            );

            if (sideBySide) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: card1),
                  const SizedBox(width: 12),
                  Expanded(child: card2),
                ],
              );
            }
            return Column(
              children: [
                card1,
                const SizedBox(height: 12),
                card2,
              ],
            );
          },
        ),
      ],
    );
  }
}

class _SideParticipantCard extends StatelessWidget {
  const _SideParticipantCard({
    required this.revision,
    required this.sideKey,
    required this.sideTitle,
    required this.data,
    required this.isBlue,
    required this.schoolHint,
    required this.onUpdateSchoolCode,
    required this.onUpdateSpeakerName,
  });

  final int revision;
  final SideKey sideKey;
  final String sideTitle;
  final SideData data;
  final bool isBlue;
  final String schoolHint;
  final ValueChanged<String> onUpdateSchoolCode;
  final void Function(int speakerIndex, String value) onUpdateSpeakerName;

  @override
  Widget build(BuildContext context) {
    final primary = isBlue ? AppColors.bluePrimary : AppColors.redPrimary;
    final soft = isBlue ? AppColors.blueSoft : AppColors.redSoft;
    final border = isBlue ? AppColors.blueBorder : AppColors.redBorder;
    final dark = isBlue ? AppColors.blueDark : AppColors.redDark;
    final totalPts = getSideTotalSpeakerPoints(data.speakers);

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: border),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: soft,
              border: Border(bottom: BorderSide(color: border)),
            ),
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 6,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 9,
                      height: 9,
                      decoration: BoxDecoration(
                        color: primary,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        sideTitle,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                          color: dark,
                        ),
                      ),
                    ),
                  ],
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: border),
                  ),
                  child: Text(
                    data.speakers.length > 1
                        ? 'Team: ${totalPts.toStringAsFixed(1)} pts'
                        : '${totalPts.toStringAsFixed(1)} pts',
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
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'SCHOOL / ENTRY CODE',
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.5,
                    color: AppColors.textMuted,
                  ),
                ),
                const SizedBox(height: 5),
                TextFormField(
                  key: ValueKey('${sideKey.name}-school-$revision'),
                  initialValue: data.schoolCode,
                  onChanged: onUpdateSchoolCode,
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.school_outlined, size: 17),
                    hintText: schoolHint,
                  ),
                ),
                const SizedBox(height: 12),
                for (int i = 0; i < data.speakers.length; i++) ...[
                  if (i > 0) const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        data.speakers[i].slotLabel.toUpperCase(),
                        style: const TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.5,
                          color: AppColors.textMuted,
                        ),
                      ),
                      if (data.speakers.length > 1)
                        Text(
                          '${data.speakers[i].speakerPoints.toStringAsFixed(1)} pts',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textMuted,
                            fontFeatures: [FontFeature.tabularFigures()],
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  TextFormField(
                    key: ValueKey('${data.speakers[i].id}-name-$revision'),
                    initialValue: data.speakers[i].name,
                    onChanged: (val) => onUpdateSpeakerName(i, val),
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.person_outline_rounded, size: 17),
                      hintText:
                          'Enter ${data.speakers[i].slotLabel.toLowerCase()} name',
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
