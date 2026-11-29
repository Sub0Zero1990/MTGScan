import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_theme.dart';

/// Chip rettangolare stretto per le righe a celle uguali di Conferma carta
/// (stampe "WOT · 23", condizioni "MT … PO").
///
/// Stesso aspetto di `AppChip(shape: AppChipShape.rounded)`, ma con
/// padding orizzontale minimo e testo che si riduce invece di essere
/// tagliato: con 7 condizioni su 360 pt l'`AppChip` condiviso (padding
/// 16 pt) non lascia spazio al testo. Candidato a diventare una variante
/// condivisa (vedi docs/requests/B.md).
class CompactChip extends StatelessWidget {
  const CompactChip({
    super.key,
    required this.label,
    this.selected = false,
    this.onTap,
    this.height = 46,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;
  final double height;

  @override
  Widget build(BuildContext context) => Semantics(
    selected: selected,
    button: onTap != null,
    child: Material(
      color: selected ? AppColors.textPrimary : AppColors.surface,
      borderRadius: AppRadius.button,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.button,
        child: Container(
          height: height,
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
          alignment: Alignment.center,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              maxLines: 1,
              style: AppTextStyles.label.copyWith(
                fontSize: 15,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                color: selected ? AppColors.background : AppColors.textPrimary,
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
