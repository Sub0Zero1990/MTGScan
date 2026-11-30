import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Un segmento di [AppSegmentedControl].
class AppSegment<T> {
  const AppSegment({required this.value, required this.label});

  final T value;
  final String label;
}

/// Segmented control a pillola del mockup (Da vendere/Lotto bulk,
/// Rapida/Mercato/Massimo, Vendi/Tieni, Mancanti/Protette/Upgrade).
class AppSegmentedControl<T> extends StatelessWidget {
  const AppSegmentedControl({
    super.key,
    required this.segments,
    required this.selected,
    required this.onChanged,
    this.selectedColor = AppColors.textPrimary,
    this.selectedTextColor = AppColors.background,
    this.expanded = true,
    this.height = 48,
    this.pill = false,
  });

  final List<AppSegment<T>> segments;
  final T selected;
  final ValueChanged<T>? onChanged;

  /// Bianco di default; giallo per Vendi/Tieni.
  final Color selectedColor;
  final Color selectedTextColor;

  /// A tutta larghezza (segmenti uguali) o compatto.
  final bool expanded;
  final double height;

  /// Completamente arrotondato (destinazione nelle opzioni rapide dello
  /// scanner, mockup p. 2–3); altrimenti raggio fisso.
  final bool pill;

  @override
  Widget build(BuildContext context) {
    final children = [
      for (final s in segments) _segment(s, s.value == selected),
    ];
    return Container(
      height: height,
      padding: const EdgeInsets.all(AppSpacing.xs),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: pill
            ? AppRadius.pillAll
            : BorderRadius.circular(AppRadius.m + AppSpacing.xs),
      ),
      child: Row(
        mainAxisSize: expanded ? MainAxisSize.max : MainAxisSize.min,
        children: [for (final c in children) expanded ? Expanded(child: c) : c],
      ),
    );
  }

  Widget _segment(AppSegment<T> s, bool isSelected) => Semantics(
    selected: isSelected,
    button: true,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onChanged == null ? null : () => onChanged!(s.value),
      child: AnimatedContainer(
        duration: AppDurations.fast,
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.l),
        decoration: BoxDecoration(
          color: isSelected ? selectedColor : Colors.transparent,
          borderRadius: pill ? AppRadius.pillAll : AppRadius.button,
        ),
        child: Text(
          s.label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyles.label.copyWith(
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
            color: isSelected ? selectedTextColor : AppColors.textPrimary,
          ),
        ),
      ),
    ),
  );
}
