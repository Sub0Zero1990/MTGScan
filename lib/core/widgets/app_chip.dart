import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Chip a pillola selezionabile (filtri Tutte/Da vendere…, Commander/Modern,
/// stampe "WOT · 23", condizioni "NM").
class AppChip extends StatelessWidget {
  const AppChip({
    super.key,
    required this.label,
    this.selected = false,
    this.onTap,
    this.shape = AppChipShape.pill,
    this.expanded = false,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;
  final AppChipShape shape;

  /// Se `true` occupa la larghezza disponibile (righe di condizioni).
  final bool expanded;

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
            constraints: const BoxConstraints(minHeight: AppSizes.minTouch),
            width: expanded ? double.infinity : null,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.l),
            alignment: Alignment.center,
            child: Text(
              label,
              maxLines: 1,
              style: AppTextStyles.label.copyWith(
                fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                color: selected ? AppColors.background : AppColors.textPrimary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

enum AppChipShape {
  /// Completamente arrotondato (filtri).
  pill,

  /// Rettangolo arrotondato (stampe, condizioni).
  rounded,
}
