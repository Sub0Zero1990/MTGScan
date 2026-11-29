import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Chip a pillola selezionabile (filtri Tutte/Da vendere…, Commander/Modern,
/// stampe "WOT · 25", condizioni "NM").
///
/// Variante compatta per le righe a celle uguali (7 condizioni MT…PO su
/// 360 pt): `dense: true` riduce il padding e rimpicciolisce il testo
/// invece di tagliarlo; [padding] e [height] permettono aggiustamenti
/// puntuali (es. i quattro filtri dell'Inventario).
class AppChip extends StatelessWidget {
  const AppChip({
    super.key,
    required this.label,
    this.selected = false,
    this.onTap,
    this.shape = AppChipShape.pill,
    this.expanded = false,
    this.dense = false,
    this.padding,
    this.height,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;
  final AppChipShape shape;

  /// Se `true` occupa la larghezza disponibile (righe di condizioni).
  final bool expanded;

  /// Padding minimo (4 pt), testo a 15 pt che si riduce se non entra.
  final bool dense;

  /// Padding orizzontale/verticale (default 16 pt, 4 pt se [dense]).
  final EdgeInsetsGeometry? padding;

  /// Altezza fissa (default: almeno `AppSizes.minTouch`).
  final double? height;

  @override
  Widget build(BuildContext context) {
    final radius = shape == AppChipShape.pill
        ? AppRadius.pillAll
        : AppRadius.button;
    return Semantics(
      selected: selected,
      button: onTap != null,
      child: Material(
        color: selected ? AppColors.textPrimary : AppColors.surface,
        borderRadius: radius,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: Container(
            constraints: height == null
                ? const BoxConstraints(minHeight: AppSizes.minTouch)
                : null,
            height: height,
            width: expanded ? double.infinity : null,
            padding:
                padding ??
                EdgeInsets.symmetric(
                  horizontal: dense ? AppSpacing.xs : AppSpacing.l,
                ),
            alignment: Alignment.center,
            child: dense
                ? FittedBox(fit: BoxFit.scaleDown, child: _label())
                : _label(),
          ),
        ),
      ),
    );
  }
}

extension on AppChip {
  Widget _label() => Text(
    label,
    maxLines: 1,
    style: AppTextStyles.label.copyWith(
      fontSize: dense ? 15 : null,
      fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
      color: selected ? AppColors.background : AppColors.textPrimary,
    ),
  );
}

enum AppChipShape {
  /// Completamente arrotondato (filtri).
  pill,

  /// Rettangolo arrotondato (stampe, condizioni).
  rounded,
}
