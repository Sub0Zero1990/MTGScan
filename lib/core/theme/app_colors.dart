import 'package:material_ui/material_ui.dart';

import '../domain/domain.dart';

/// Design token colore, ricavati dal mockup `docs/design/MTG_Scanner.pdf`.
/// Usare SEMPRE questi token (o `Theme.of(context)`), mai colori letterali
/// nelle feature.
abstract final class AppColors {
  // Superfici
  static const Color background = Color(0xFF0C0D0F);
  static const Color surface = Color(0xFF18191C);
  static const Color surfaceRaised = Color(0xFF202125);
  static const Color surfaceHighlight = Color(0xFF2A2C31);
  static const Color divider = Color(0xFF26282C);
  static const Color scrim = Color(0xCC000000);

  // Header sfumato (Conferma carta, Prezzo)
  static const Color headerGradientTop = Color(0xFF1B2540);
  static const Color headerGradientBottom = Color(0xFF111520);

  // Testo
  static const Color textPrimary = Color(0xFFF5F5F7);
  static const Color textSecondary = Color(0xFF9C9FA6);
  static const Color textTertiary = Color(0xFF6C6F76);
  static const Color textOnAccent = Color(0xFF1B1407);

  // Accento giallo
  static const Color accent = Color(0xFFF2B544);
  static const Color accentPressed = Color(0xFFD99E31);
  static const Color accentMuted = Color(0xFF3A2E14);
  static const Color accentSurface = Color(0xFF2A2212);

  /// Bottone scuro dentro la card gialla ("Rivedi e pubblica").
  static const Color accentInk = Color(0xFF1E1709);

  // Stato "in mazzo" / informazioni (blu)
  static const Color inDeck = Color(0xFF6E9CF0);
  static const Color inDeckMuted = Color(0xFF1A2640);
  static const Color infoSurface = Color(0xFF141E33);

  // Stato "da tenere" (grigio)
  static const Color keep = Color(0xFFDADBDE);
  static const Color keepMuted = Color(0xFF2C2E33);

  // Esiti
  static const Color success = Color(0xFF5CC98A);
  static const Color successMuted = Color(0xFF16301F);
  static const Color warning = Color(0xFFF2B544);
  static const Color error = Color(0xFFE5534B);
  static const Color errorMuted = Color(0xFF3A1A19);

  // Colori di mana (pallini dei mazzi)
  static const Color manaWhite = Color(0xFFF1E4BF);
  static const Color manaBlue = Color(0xFF6E9CF0);
  static const Color manaBlack = Color(0xFFA98AD3);
  static const Color manaRed = Color(0xFFEF6B57);
  static const Color manaGreen = Color(0xFF5CC98A);
  static const Color colorless = Color(0xFFB7BAC1);

  static Color mana(MtgColor c) => switch (c) {
    MtgColor.white => manaWhite,
    MtgColor.blue => manaBlue,
    MtgColor.black => manaBlack,
    MtgColor.red => manaRed,
    MtgColor.green => manaGreen,
  };

  /// Colore pieno usato dalle miniature segnaposto delle carte.
  static Color cardFrame(List<MtgColor> colors) {
    if (colors.isEmpty) return const Color(0xFF5A5E66);
    if (colors.length > 1) return const Color(0xFF8C7A4A);
    return switch (colors.first) {
      MtgColor.white => const Color(0xFF8E8460),
      MtgColor.blue => const Color(0xFF2F5296),
      MtgColor.black => const Color(0xFF4A3D60),
      MtgColor.red => const Color(0xFF8C3A2E),
      MtgColor.green => const Color(0xFF2E6A45),
    };
  }

  /// Colore e sfondo del badge di stato.
  static ({Color foreground, Color background}) status(ItemStatus s) =>
      switch (s) {
        ItemStatus.toSell => (foreground: accent, background: accentMuted),
        ItemStatus.toKeep => (foreground: keep, background: keepMuted),
        ItemStatus.inDeck => (foreground: inDeck, background: inDeckMuted),
        ItemStatus.pendingConfirm => (
          foreground: textPrimary,
          background: surfaceHighlight,
        ),
        ItemStatus.bulk => (foreground: textSecondary, background: keepMuted),
        ItemStatus.sold => (foreground: success, background: successMuted),
      };
}
