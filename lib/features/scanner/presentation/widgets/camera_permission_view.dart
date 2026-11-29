import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../l10n/generated/scanner_l10n.dart';

/// Perché lo scanner non mostra la fotocamera.
enum CameraBlockReason {
  /// Permesso da chiedere (spiegazione + "Consenti fotocamera").
  needsPermission,

  /// Negato in modo permanente: solo dalle impostazioni.
  permanentlyDenied,

  /// Bloccato da restrizioni del telefono.
  restricted,

  /// Errore all'avvio della fotocamera.
  error,
}

/// Spiegazione in italiano al posto dell'anteprima quando la fotocamera
/// non è disponibile.
class CameraPermissionView extends StatelessWidget {
  const CameraPermissionView({
    super.key,
    required this.reason,
    required this.onRequest,
    required this.onOpenSettings,
    required this.onRetry,
  });

  final CameraBlockReason reason;
  final VoidCallback onRequest;
  final VoidCallback onOpenSettings;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = ScannerL10n.of(context);
    final (body, action, onAction) = switch (reason) {
      CameraBlockReason.needsPermission => (
        l10n.scannerCameraPermissionBody,
        l10n.scannerCameraPermissionAction,
        onRequest,
      ),
      CameraBlockReason.permanentlyDenied => (
        l10n.scannerCameraPermissionDenied,
        l10n.scannerOpenSettings,
        onOpenSettings,
      ),
      CameraBlockReason.restricted => (
        l10n.scannerCameraRestricted,
        l10n.scannerOpenSettings,
        onOpenSettings,
      ),
      CameraBlockReason.error => (
        l10n.scannerCameraError,
        l10n.scannerRetry,
        onRetry,
      ),
    };
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxl),
        child: Column(
          key: ValueKey('camera-blocked-${reason.name}'),
          mainAxisSize: MainAxisSize.min,
          children: [
            const IconTile(icon: Icons.photo_camera, size: 56),
            const SizedBox(height: AppSpacing.l),
            Text(
              l10n.scannerCameraPermissionTitle,
              textAlign: TextAlign.center,
              style: AppTextStyles.titleLarge,
            ),
            const SizedBox(height: AppSpacing.s),
            Text(
              body,
              textAlign: TextAlign.center,
              style: AppTextStyles.body.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            PrimaryButton(
              key: const ValueKey('camera-permission-action'),
              label: action,
              onPressed: onAction,
            ),
          ],
        ),
      ),
    );
  }
}
