import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../application/inventory_controllers.dart';

/// Riga della lista Inventario (p. 5 del mockup):
/// miniatura, "Nome ×N", "SET · LINGUA · COND · posizione", prezzo e badge.
/// In selezione multipla ([selected] non `null`) ha una casella a sinistra.
class InventoryRowTile extends StatelessWidget {
  const InventoryRowTile({
    super.key,
    required this.row,
    this.onTap,
    this.onLongPress,
    this.divider = true,
    this.showImage = true,
    this.selected,
  });

  final InventoryRow row;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final bool divider;
  final bool showImage;

  /// `null` fuori dalla selezione multipla.
  final bool? selected;

  /// "WOT · EN · NM · Binder 2, p. 14" (per le carte in mazzo il nome del
  /// mazzo al posto della posizione, se manca la posizione).
  static String subtitleOf(BuildContext context, InventoryRow row) {
    final item = row.item;
    final where = item.location != null
        ? context.l10n.locationShort(item.location, item.page)
        : row.deckName;
    return [
      item.cardPrint.setLabel,
      item.language.shortLabel,
      item.condition.code,
      if (item.foil) context.l10n.foil,
      if (where != null && where.isNotEmpty) where,
    ].join(' · ');
  }

  @override
  Widget build(BuildContext context) {
    final item = row.item;
    final thumbnail = CardThumbnail(
      cardPrint: item.cardPrint,
      showImage: showImage,
    );
    final selected = this.selected;
    final tile = AppListRow(
      key: ValueKey('inventory-row-${item.id}'),
      leading: selected == null
          ? thumbnail
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                // La casella non riceve il tocco: tutta la riga
                // seleziona (area ben più grande di 48 dp).
                ExcludeSemantics(
                  child: IgnorePointer(
                    child: Checkbox(
                      key: ValueKey('inventory-check-${item.id}'),
                      value: selected,
                      onChanged: (_) {},
                      activeColor: AppColors.accent,
                      checkColor: AppColors.textOnAccent,
                    ),
                  ),
                ),
                thumbnail,
              ],
            ),
      title: item.cardPrint.oracleName,
      titleSuffix: item.quantity > 1
          ? context.l10n.quantityTimes(item.quantity)
          : null,
      subtitle: subtitleOf(context, row),
      divider: divider,
      onTap: onTap,
      onLongPress: onLongPress,
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.s),
      trailing: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (row.unitPrice != null)
            Text(
              row.unitPrice!.format(),
              style: AppTextStyles.rowTitle.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          const SizedBox(height: AppSpacing.xs),
          StatusBadge(status: item.status),
        ],
      ),
    );
    if (selected == null) return tile;
    return Semantics(selected: selected, checked: selected, child: tile);
  }
}
