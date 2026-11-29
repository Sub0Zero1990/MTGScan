import 'package:material_ui/material_ui.dart';

import '../../../core/domain/domain.dart';
import '../../../core/widgets/widgets.dart';
import '../l10n/generated/scanner_l10n.dart';

/// Segnaposto WP0 — OWNER: WP-B. Sostituire mantenendo nome e costruttore.
class ScannerScreen extends StatelessWidget {
  const ScannerScreen({super.key, this.initialMode = ScanMode.single});

  final ScanMode initialMode;

  @override
  Widget build(BuildContext context) => PlaceholderScreen(
    title: ScannerL10n.of(context).scannerCameraPreview,
    owner: 'WP-B',
    showBack: true,
    details: 'mode=${initialMode.name}',
    icon: Icons.document_scanner_outlined,
  );
}
