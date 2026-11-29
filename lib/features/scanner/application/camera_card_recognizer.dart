import 'package:material_ui/material_ui.dart';

import '../../../core/contracts/contracts.dart';

/// [CardRecognizer] che usa la fotocamera vera: oltre al contratto espone
/// l'anteprima e richiede il permesso della fotocamera.
///
/// Lo scanner controlla `recognizer is CameraCardRecognizer`: con il
/// `FakeCardRecognizer` (test, demo) mostra invece l'anteprima finta del
/// mockup e non chiede permessi.
abstract interface class CameraCardRecognizer implements CardRecognizer {
  /// Anteprima a tutto schermo (riempie lo spazio, ritagliata).
  Widget buildPreview(BuildContext context);
}
