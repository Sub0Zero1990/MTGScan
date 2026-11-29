import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/widgets.dart';
import '../l10n/generated/catalog_l10n.dart';

/// Segnaposto WP0 — OWNER: WP-A. Sostituire mantenendo nome e costruttore.
class CardSearchScreen extends StatelessWidget {
  const CardSearchScreen({
    super.key,
    this.initialQuery,
    this.selectMode = false,
  });

  /// Testo iniziale della ricerca (es. il titolo letto dall'OCR).
  final String? initialQuery;

  /// Se `true` la schermata restituisce la `CardPrint` scelta con
  /// `context.pop(print)` (usato da "Correggi" nello scanner).
  final bool selectMode;

  @override
  Widget build(BuildContext context) => PlaceholderScreen(
    title: CatalogL10n.of(context).catalogSearchTitle,
    owner: 'WP-A',
    showBack: true,
    details: 'q=${initialQuery ?? ''} select=$selectMode',
  );
}
