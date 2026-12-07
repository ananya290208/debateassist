import 'package:material_ui/material_ui.dart';

class AppColors {
  static const Color navy = Color(0xFF0F172A);
  static const Color navySurface = Color(0xFF1E293B);
  static const Color canvas = Color(0xFFF8FAFC);
  static const Color card = Color(0xFFFFFFFF);
  static const Color border = Color(0xFFE2E8F0);
  static const Color textPrimary = Color(0xFF0F172A);
  static const Color textSecondary = Color(0xFF475569);
  static const Color textMuted = Color(0xFF64748B);

  // Side 1 (Blue — Aff / Pro)
  static const Color bluePrimary = Color(0xFF1D4ED8);
  static const Color blueSoft = Color(0xFFEFF6FF);
  static const Color blueBorder = Color(0xFFBFDBFE);
  static const Color blueDark = Color(0xFF1E3A8A);

  // Side 2 (Red — Neg / Con)
  static const Color redPrimary = Color(0xFFBE123C);
  static const Color redSoft = Color(0xFFFFF1F2);
  static const Color redBorder = Color(0xFFFECDD3);
  static const Color redDark = Color(0xFF881337);

  // Crossfire / Both
  static const Color violetPrimary = Color(0xFF6D28D9);
  static const Color violetSoft = Color(0xFFF5F3FF);
  static const Color violetBorder = Color(0xFFDDD6FE);

  // Semantic
  static const Color emerald = Color(0xFF059669);
  static const Color emeraldSoft = Color(0xFFECFDF5);
  static const Color emeraldBorder = Color(0xFFA7F3D0);

  static const Color amber = Color(0xFFD97706);
  static const Color amberSoft = Color(0xFFFFFBEB);
  static const Color amberBorder = Color(0xFFFDE68A);
  static const Color amberDark = Color(0xFF78350F);
}

ThemeData buildAppTheme() {
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.bluePrimary,
      surface: AppColors.card,
    ),
    scaffoldBackgroundColor: AppColors.canvas,
  );

  return base.copyWith(
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.canvas,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.bluePrimary, width: 1.6),
      ),
    ),
    cardTheme: CardThemeData(
      color: AppColors.card,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppColors.border),
      ),
    ),
  );
}
