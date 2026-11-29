import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/widgets.dart';
import '../l10n/generated/inventory_l10n.dart';

/// Segnaposto WP0 — OWNER: WP-C. Sostituire mantenendo nome e costruttore.
class InventoryItemScreen extends StatelessWidget {
  const InventoryItemScreen({super.key, required this.itemId});

  final int itemId;

  @override
  Widget build(BuildContext context) => PlaceholderScreen(
    title: InventoryL10n.of(context).inventoryItemTitle,
    owner: 'WP-C',
    showBack: true,
    details: 'itemId=$itemId',
  );
}
