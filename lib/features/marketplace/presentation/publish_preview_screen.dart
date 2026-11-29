import 'package:material_ui/material_ui.dart';

import '../../../core/domain/domain.dart';
import '../../../core/widgets/widgets.dart';
import '../l10n/generated/marketplace_l10n.dart';

/// Segnaposto WP0 — OWNER: WP-E. Sostituire mantenendo nome e costruttore.
class PublishPreviewScreen extends StatelessWidget {
  const PublishPreviewScreen({
    super.key,
    this.strategy = PricingStrategy.market,
  });

  final PricingStrategy strategy;

  @override
  Widget build(BuildContext context) => PlaceholderScreen(
    title: MarketplaceL10n.of(context).listingsPreviewTitle,
    owner: 'WP-E',
    showBack: true,
    details: 'strategy=${strategy.name}',
  );
}
