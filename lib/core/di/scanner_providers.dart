// OWNER: WP-B (scanner).
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/scanner/application/camera_permission.dart';
import '../../features/scanner/data/mlkit_card_recognizer.dart';
import '../../features/scanner/data/permission_handler_camera_permission.dart';
import '../contracts/contracts.dart';
import 'catalog_providers.dart';

/// Recognizer della fotocamera (ML Kit + plugin `camera`). Viene distrutto
/// quando nessuno lo ascolta (es. uscita dallo scanner), rilasciando la
/// fotocamera. Nei test `baseTestOverrides()` lo sostituisce con
/// `FakeCardRecognizer` (lo scanner mostra allora l'anteprima finta).
final cardRecognizerProvider = Provider.autoDispose<CardRecognizer>((ref) {
  final recognizer = MlKitCardRecognizer(
    catalog: ref.watch(catalogRepositoryProvider),
  );
  ref.onDispose(recognizer.dispose);
  return recognizer;
});

/// Permesso fotocamera (usato solo con un recognizer a fotocamera vera).
final cameraPermissionProvider = Provider<CameraPermissionService>(
  (ref) => const PermissionHandlerCameraPermission(),
);
