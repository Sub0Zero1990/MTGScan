import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/widgets.dart';
import '../l10n/generated/scanner_l10n.dart';

/// Segnaposto WP0 — OWNER: WP-B. Sostituire mantenendo nome e costruttore.
class ConfirmCardScreen extends StatelessWidget {
  const ConfirmCardScreen({super.key, this.itemIds, this.initialIndex = 0});

  /// Righe d'inventario da confermare; `null` = tutte le `pendingConfirm`.
  final List<int>? itemIds;
  final int initialIndex;

  @override
  Widget build(BuildContext context) => PlaceholderScreen(
    title: ScannerL10n.of(context).confirmTitle,
    owner: 'WP-B',
    showBack: true,
    details: 'ids=${itemIds?.join(',') ?? 'pending'} index=$initialIndex',
  );
}
