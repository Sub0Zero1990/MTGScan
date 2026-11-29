import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/widgets.dart';
import '../l10n/generated/inventory_l10n.dart';

/// Segnaposto WP0 — OWNER: WP-C. Sostituire mantenendo nome e costruttore.
///
/// In [selectMode] (`/settings/locations?select=1`) la schermata serve da
/// selettore: al tocco di una posizione fa `context.pop(storageLocation)`
/// (usato da Conferma carta, WP-B, e dal dettaglio riga).
class LocationsScreen extends StatelessWidget {
  const LocationsScreen({super.key, this.selectMode = false});

  final bool selectMode;

  @override
  Widget build(BuildContext context) => PlaceholderScreen(
    title: InventoryL10n.of(context).locationsTitle,
    owner: 'WP-C',
    showBack: true,
    details: selectMode ? 'select=1' : null,
  );
}
