// OWNER: WP-B (scanner).
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../contracts/contracts.dart';
import '../fakes/fakes.dart';

/// Recognizer della fotocamera. Viene distrutto quando nessuno lo ascolta
/// (es. uscita dallo scanner).
final cardRecognizerProvider = Provider.autoDispose<CardRecognizer>((ref) {
  final recognizer = FakeCardRecognizer(
    autoPlayInterval: const Duration(seconds: 3),
  );
  ref.onDispose(recognizer.dispose);
  return recognizer;
});
