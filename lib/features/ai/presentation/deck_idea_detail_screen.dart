import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/widgets.dart';
import '../l10n/generated/ai_l10n.dart';

/// Segnaposto WP0 — OWNER: WP-G. Sostituire mantenendo nome e costruttore.
class DeckIdeaDetailScreen extends StatelessWidget {
  const DeckIdeaDetailScreen({super.key, required this.ideaId});

  final String ideaId;

  @override
  Widget build(BuildContext context) => PlaceholderScreen(
    title: AiL10n.of(context).aiIdeasTitle,
    owner: 'WP-G',
    showBack: true,
    details: 'ideaId=$ideaId',
  );
}
