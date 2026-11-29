import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/widgets.dart';
import '../l10n/generated/home_l10n.dart';

/// Segnaposto WP0 — OWNER: WP-C. Sostituire mantenendo nome e costruttore.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) => PlaceholderScreen(
    title: HomeL10n.of(context).homeTitle,
    owner: 'WP-C',
    showBack: false,
  );
}
