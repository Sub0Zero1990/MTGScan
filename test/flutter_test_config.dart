import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Configurazione globale dei test (eseguita da `flutter test` prima di ogni
/// file):
/// - carica i font reali del progetto (Inter, Space Grotesk, Material Icons)
///   così i golden mostrano il testo vero invece dei rettangoli Ahem;
/// - installa un comparatore golden con tolleranza ([kGoldenTolerance]) per
///   assorbire minime differenze di rasterizzazione tra macchine Linux.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  await loadAppFonts();
  final current = goldenFileComparator;
  if (current is LocalFileComparator) {
    goldenFileComparator = TolerantGoldenComparator(
      Uri.parse('${current.basedir}flutter_test_config.dart'),
    );
  }
  await testMain();
}

/// Differenza massima ammessa nei golden (frazione 0..1 dei pixel).
const double kGoldenTolerance = 0.005;

bool _fontsLoaded = false;

/// Carica tutti i font dichiarati nel FontManifest del bundle di test.
Future<void> loadAppFonts() async {
  if (_fontsLoaded) return;
  _fontsLoaded = true;
  final manifest = jsonDecode(
    await rootBundle.loadString('FontManifest.json'),
  ) as List<Object?>;
  for (final entry in manifest.cast<Map<String, Object?>>()) {
    final family = entry['family']! as String;
    final loader = FontLoader(
      // I font dei package sono registrati come "packages/x/Family": per
      // Material Icons e i nostri font il nome è già quello giusto.
      family,
    );
    for (final font
        in (entry['fonts']! as List<Object?>).cast<Map<String, Object?>>()) {
      loader.addFont(rootBundle.load(font['asset']! as String));
    }
    await loader.load();
  }
}

/// [LocalFileComparator] che accetta differenze fino a [kGoldenTolerance].
class TolerantGoldenComparator extends LocalFileComparator {
  TolerantGoldenComparator(super.testFile);

  @override
  Future<bool> compare(Uint8List imageBytes, Uri golden) async {
    final result = await GoldenFileComparator.compareLists(
      imageBytes,
      await getGoldenBytes(golden),
    );
    if (result.passed || result.diffPercent <= kGoldenTolerance) {
      result.dispose();
      return true;
    }
    final error = await generateFailureOutput(result, golden, basedir);
    result.dispose();
    throw FlutterError(error);
  }
}
