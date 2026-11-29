import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/widgets.dart';
import '../l10n/generated/inventory_l10n.dart';

/// Segnaposto WP0 — OWNER: WP-C. Sostituire mantenendo nome e costruttore.
class LocationsScreen extends StatelessWidget {
  const LocationsScreen({super.key});

  @override
  Widget build(BuildContext context) => PlaceholderScreen(
    title: InventoryL10n.of(context).locationsTitle,
    owner: 'WP-C',
    showBack: true,
  );
}
