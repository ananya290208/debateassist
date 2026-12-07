import 'package:material_ui/material_ui.dart';
import '../data/msdl_config.dart';
import '../models/debate_models.dart';
import '../theme/app_theme.dart';

class ResetConfirmDialog extends StatelessWidget {
  const ResetConfirmDialog({
    super.key,
    required this.format,
  });

  final DebateFormat format;

  @override
  Widget build(BuildContext context) {
    final config = kFormatConfigs[format]!;

    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      icon: Container(
        width: 44,
        height: 44,
        decoration: const BoxDecoration(
          color: AppColors.redSoft,
          shape: BoxShape.circle,
        ),
        child: const Icon(
          Icons.warning_amber_rounded,
          color: AppColors.redPrimary,
        ),
      ),
      title: Text(
        'Reset Current ${config.shortName} Round?',
        style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 17),
      ),
      content: Text(
        'Resetting will clear all participant names, flow notes, rubric scores, speaker points, RFD, feedback, and reset speech & prep timers back to default ${config.name} settings. Consider exporting your summary first if you have not submitted on Tabroom.com yet.',
        style: const TextStyle(
          fontSize: 13.5,
          color: AppColors.textSecondary,
          height: 1.45,
        ),
      ),
      actions: [
        OutlinedButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Cancel'),
        ),
        FilledButton.icon(
          onPressed: () => Navigator.of(context).pop(true),
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.redPrimary,
            foregroundColor: Colors.white,
          ),
          icon: const Icon(Icons.restart_alt_rounded, size: 18),
          label: const Text('Yes, Reset Round'),
        ),
      ],
    );
  }
}
