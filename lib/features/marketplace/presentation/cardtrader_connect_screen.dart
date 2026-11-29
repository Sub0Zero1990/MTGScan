import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/widgets.dart';
import '../l10n/generated/marketplace_l10n.dart';

/// Segnaposto WP0 — OWNER: WP-E. Sostituire mantenendo nome e costruttore.
class CardTraderConnectScreen extends StatelessWidget {
  const CardTraderConnectScreen({super.key});

  @override
  Widget build(BuildContext context) => PlaceholderScreen(
    title: MarketplaceL10n.of(context).cardTraderConnectTitle,
    owner: 'WP-E',
    showBack: true,
  );
}
