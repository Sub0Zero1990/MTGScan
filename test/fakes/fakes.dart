/// Punto d'ingresso dei fake per i test: riesporta i fake di
/// `lib/core/fakes/` (gli stessi usati come dati demo) e gli helper.
///
/// ```dart
/// import '../fakes/fakes.dart';
/// final inventory = FakeInventoryRepository.empty();
/// await pumpTestApp(tester, overrides: [
///   inventoryRepositoryProvider.overrideWithValue(inventory),
/// ]);
/// ```
library;

export 'package:mtg_scanner/core/fakes/fakes.dart';

export '../helpers/test_app.dart';
