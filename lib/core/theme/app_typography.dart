import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

/// Famiglie di font incluse in `assets/fonts/` (OFL).
abstract final class AppFonts {
  /// Titoli e importi grandi.
  static const String display = 'SpaceGrotesk';

  /// Testo.
  static const String body = 'Inter';
}

/// Stili tipografici del mockup. Le feature usano `Theme.of(context)
/// .textTheme` oppure questi stili con `copyWith`.
abstract final class AppTextStyles {
  /// "184,20 €" nella card gialla, "38,50" nella schermata Prezzo.
  static const TextStyle amountHero = TextStyle(
    fontFamily: AppFonts.display,
    fontSize: 44,
    fontWeight: FontWeight.w700,
    height: 1.1,
    letterSpacing: -0.5,
    color: AppColors.textPrimary,
  );

  /// Titolo di schermata: "La tua collezione", "Inventario".
  static const TextStyle screenTitle = TextStyle(
    fontFamily: AppFonts.display,
    fontSize: 30,
    fontWeight: FontWeight.w700,
    height: 1.15,
    color: AppColors.textPrimary,
  );

  /// Titolo carta/mazzo: "Rhystic Study", "Atraxa Superfriends".
  static const TextStyle titleLarge = TextStyle(
    fontFamily: AppFonts.display,
    fontSize: 22,
    fontWeight: FontWeight.w700,
    height: 1.2,
    color: AppColors.textPrimary,
  );

  /// Importi medi: "38,50 €", "46,30 €".
  static const TextStyle amount = TextStyle(
    fontFamily: AppFonts.display,
    fontSize: 22,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
  );

  static const TextStyle sectionTitle = TextStyle(
    fontFamily: AppFonts.body,
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
  );

  static const TextStyle rowTitle = TextStyle(
    fontFamily: AppFonts.body,
    fontSize: 16,
    fontWeight: FontWeight.w500,
    color: AppColors.textPrimary,
  );

  static const TextStyle rowSubtitle = TextStyle(
    fontFamily: AppFonts.body,
    fontSize: 13,
    fontWeight: FontWeight.w400,
    color: AppColors.textSecondary,
  );

  static const TextStyle body = TextStyle(
    fontFamily: AppFonts.body,
    fontSize: 15,
    fontWeight: FontWeight.w400,
    height: 1.4,
    color: AppColors.textPrimary,
  );

  static const TextStyle caption = TextStyle(
    fontFamily: AppFonts.body,
    fontSize: 13,
    fontWeight: FontWeight.w400,
    color: AppColors.textSecondary,
  );

  static const TextStyle label = TextStyle(
    fontFamily: AppFonts.body,
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: AppColors.textPrimary,
  );

  static const TextStyle badge = TextStyle(
    fontFamily: AppFonts.body,
    fontSize: 12,
    fontWeight: FontWeight.w600,
    height: 1.2,
  );

  static const TextStyle button = TextStyle(
    fontFamily: AppFonts.body,
    fontSize: 16,
    fontWeight: FontWeight.w600,
  );

  static const TextStyle navLabel = TextStyle(
    fontFamily: AppFonts.body,
    fontSize: 12,
    fontWeight: FontWeight.w500,
  );

  static TextTheme get textTheme => const TextTheme(
    displayLarge: amountHero,
    headlineLarge: screenTitle,
    headlineMedium: titleLarge,
    headlineSmall: amount,
    titleLarge: TextStyle(
      fontFamily: AppFonts.display,
      fontSize: 18,
      fontWeight: FontWeight.w700,
      color: AppColors.textPrimary,
    ),
    titleMedium: sectionTitle,
    titleSmall: rowTitle,
    bodyLarge: body,
    bodyMedium: TextStyle(
      fontFamily: AppFonts.body,
      fontSize: 14,
      height: 1.4,
      color: AppColors.textPrimary,
    ),
    bodySmall: caption,
    labelLarge: button,
    labelMedium: label,
    labelSmall: badge,
  );
}
