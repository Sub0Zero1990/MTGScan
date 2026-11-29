import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/widgets.dart';
import '../l10n/generated/pricing_l10n.dart';

/// Segnaposto WP0 — OWNER: WP-D. Sostituire mantenendo nome e costruttore.
class FeeSettingsScreen extends StatelessWidget {
  const FeeSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) => PlaceholderScreen(
    title: PricingL10n.of(context).feesTitle,
    owner: 'WP-D',
    showBack: true,
  );
}
