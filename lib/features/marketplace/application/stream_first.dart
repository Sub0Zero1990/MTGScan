import 'dart:async';

/// Primo valore di uno stream "che non termina" (contratti `watch…`).
///
/// A differenza di `Stream.first` non attende il completamento della
/// cancellazione dell'abbonamento: alcuni stream composti (es.
/// `combineLatestList`) chiudono i controller interni solo in modo
/// asincrono, e `first` resterebbe in attesa.
Future<T> firstValue<T>(Stream<T> stream) {
  final completer = Completer<T>();
  late final StreamSubscription<T> sub;
  sub = stream.listen(
    (value) {
      if (completer.isCompleted) return;
      completer.complete(value);
      unawaited(sub.cancel());
    },
    onError: (Object error, StackTrace stack) {
      if (completer.isCompleted) return;
      completer.completeError(error, stack);
      unawaited(sub.cancel());
    },
    onDone: () {
      if (!completer.isCompleted) {
        completer.completeError(StateError('Stream senza valori'));
      }
    },
    cancelOnError: true,
  );
  return completer.future;
}
