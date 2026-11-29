import 'package:material_ui/material_ui.dart';

import '../../../../core/domain/domain.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../l10n/generated/marketplace_l10n.dart';

/// Larghezza delle miniature nelle righe degli annunci (mockup p. 6).
const double kListingThumbWidth = 32;

/// Stile degli importi a destra delle righe ("38,50 €").
const TextStyle kListingPriceStyle = TextStyle(
  fontFamily: AppFonts.body,
  fontSize: 17,
  fontWeight: FontWeight.w700,
  color: AppColors.textPrimary,
);

/// "WOT · EN · NM" (+ " · Foil").
String listingCardSubtitle(BuildContext context, InventoryItem item) {
  final l10n = MarketplaceL10n.of(context);
  final base = l10n.listingsCardSubtitle(
    item.cardPrint.setLabel,
    item.language.shortLabel,
    item.condition.code,
  );
  return item.foil ? l10n.listingsFoilSuffix(base) : base;
}

/// Riga del piano annunci: prezzo e chevron, oppure "Esclusa" con lucchetto
/// per le copie che servono ai mazzi.
class PlanLineRow extends StatelessWidget {
  const PlanLineRow({
    super.key,
    required this.line,
    this.onTap,
    this.divider = true,
    this.showImage = true,
  });

  final SellPlanLine line;
  final VoidCallback? onTap;
  final bool divider;
  final bool showImage;

  @override
  Widget build(BuildContext context) {
    final l10n = MarketplaceL10n.of(context);
    final item = line.item;
    final excluded = line.excluded;
    final shownQuantity = excluded ? item.quantity : line.sellableQuantity;
    final deck = line.excludedForDeck ?? line.reservedForDecks.firstOrNull;

    String subtitle;
    Color? subtitleColor;
    if (excluded) {
      subtitle = deck == null || deck.isEmpty
          ? l10n.listingsExcluded
          : l10n.listingsNeededBy(deck);
      subtitleColor = AppColors.inDeck;
    } else if (line.reservedQuantity > 0 && deck != null && deck.isNotEmpty) {
      subtitle = l10n.listingsReservedFor(line.reservedQuantity, deck);
      subtitleColor = AppColors.inDeck;
    } else {
      subtitle = listingCardSubtitle(context, item);
    }

    return AppListRow(
      leading: CardThumbnail(
        cardPrint: item.cardPrint,
        width: kListingThumbWidth,
        showImage: showImage,
        dimmed: excluded,
      ),
      // Nome inglese, come sui marketplace (mockup: "Lightning Bolt" IT).
      title: item.cardPrint.oracleName,
      titleSuffix: shownQuantity > 1
          ? context.l10n.quantityTimes(shownQuantity)
          : null,
      subtitle: subtitle,
      subtitleColor: subtitleColor,
      dimmed: excluded,
      divider: divider,
      showChevron: true,
      onTap: onTap,
      trailing: excluded
          ? Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.lock_outline,
                  size: 16,
                  color: AppColors.inDeck,
                ),
                const SizedBox(width: AppSpacing.xs),
                Text(
                  l10n.listingsExcluded,
                  style: AppTextStyles.label.copyWith(
                    color: AppColors.inDeck,
                    fontSize: 15,
                  ),
                ),
              ],
            )
          : Text(line.unitPrice.format(), style: kListingPriceStyle),
    );
  }
}

/// Riquadro con icona delle carte sovrapposte ("Lotto bulk").
class BulkLotIcon extends StatelessWidget {
  const BulkLotIcon({super.key});

  @override
  Widget build(BuildContext context) => Container(
    width: kListingThumbWidth,
    height: kListingThumbWidth / CardThumbnail.aspectRatio,
    decoration: BoxDecoration(
      color: AppColors.surfaceRaised,
      borderRadius: BorderRadius.circular(AppRadius.xs),
    ),
    child: const Icon(
      Icons.copy_outlined,
      size: 16,
      color: AppColors.textSecondary,
    ),
  );
}
