import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/widgets.dart';
import '../l10n/generated/decks_l10n.dart';

/// Segnaposto WP0 — OWNER: WP-F. Sostituire mantenendo nome e costruttore.
class DeckDetailScreen extends StatelessWidget {
  const DeckDetailScreen({super.key, required this.deckId});

  final int deckId;

  @override
  Widget build(BuildContext context) => PlaceholderScreen(
    title: DecksL10n.of(context).decksTitle,
    owner: 'WP-F',
    showBack: true,
    details: 'deckId=$deckId',
  );
}
