import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/widgets.dart';
import '../l10n/generated/decks_l10n.dart';

/// Segnaposto WP0 — OWNER: WP-F. Sostituire mantenendo nome e costruttore.
class DeckImportScreen extends StatelessWidget {
  const DeckImportScreen({super.key, this.initialText});

  /// Link o lista incollata nella pagina Mazzi.
  final String? initialText;

  @override
  Widget build(BuildContext context) => PlaceholderScreen(
    title: DecksL10n.of(context).deckImportTitle,
    owner: 'WP-F',
    showBack: true,
  );
}
