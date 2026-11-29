import 'package:material_ui/material_ui.dart';

/// Spaziature (multipli di 4).
abstract final class AppSpacing {
  static const double xxs = 2;
  static const double xs = 4;
  static const double s = 8;
  static const double m = 12;
  static const double l = 16;
  static const double xl = 20;
  static const double xxl = 24;
  static const double xxxl = 32;

  /// Margine orizzontale delle schermate.
  static const double screen = 20;
}

/// Raggi degli angoli.
abstract final class AppRadius {
  static const double xs = 6;
  static const double s = 10;
  static const double m = 14;
  static const double l = 18;
  static const double xl = 24;
  static const double pill = 999;

  static const BorderRadius card = BorderRadius.all(Radius.circular(l));
  static const BorderRadius tile = BorderRadius.all(Radius.circular(m));
  static const BorderRadius button = BorderRadius.all(Radius.circular(m));
  static const BorderRadius pillAll = BorderRadius.all(Radius.circular(pill));
}

/// Dimensioni ricorrenti.
abstract final class AppSizes {
  static const double bottomNavHeight = 72;
  static const double scanButton = 60;
  static const double buttonHeight = 54;
  static const double thumbnailSmall = 40;
  static const double thumbnailMedium = 48;
  static const double iconTile = 40;
  static const double minTouch = 44;
}

/// Durate delle animazioni.
abstract final class AppDurations {
  static const Duration fast = Duration(milliseconds: 150);
  static const Duration medium = Duration(milliseconds: 250);
}
