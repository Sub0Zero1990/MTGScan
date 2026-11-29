import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/widgets.dart';
import '../l10n/generated/pricing_l10n.dart';

/// Segnaposto WP0 — OWNER: WP-D. Sostituire mantenendo nome e costruttore.
class PriceScreen extends StatelessWidget {
  const PriceScreen({super.key, required this.itemId});

  /// Riga d'inventario di cui impostare il prezzo.
  final int itemId;

  @override
  Widget build(BuildContext context) => PlaceholderScreen(
    title: PricingL10n.of(context).priceTitle,
    owner: 'WP-D',
    showBack: true,
    details: 'itemId=$itemId',
  );
}
