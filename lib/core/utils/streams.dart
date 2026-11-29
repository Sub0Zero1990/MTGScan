import 'dart:async';

/// Valore osservabile minimale (usato dai fake in memoria).
///
/// [watch] emette subito il valore corrente e poi ogni cambiamento.
class ValueStore<T> {
  ValueStore(this._value);

  T _value;
  final StreamController<T> _changes = StreamController<T>.broadcast(
    sync: true,
  );

  T get value => _value;

  set value(T next) {
    _value = next;
    _changes.add(next);
  }

  void update(T Function(T current) transform) => value = transform(_value);

  Stream<T> watch() {
    StreamSubscription<T>? sub;
    late final StreamController<T> out;
    out = StreamController<T>(
      onListen: () {
        out.add(_value);
        sub = _changes.stream.listen(out.add);
      },
      onCancel: () async {
        await sub?.cancel();
        await out.close();
      },
    );
    return out.stream;
  }

  Future<void> close() => _changes.close();
}

/// Combina l'ultimo valore di ogni stream in una lista (come
/// `combineLatest` di rxdart). Emette solo quando tutti hanno emesso
/// almeno una volta. Con lista vuota emette subito `[]`.
Stream<List<T>> combineLatestList<T>(List<Stream<T>> streams) {
  if (streams.isEmpty) return Stream.value(<T>[]);
  final subs = <StreamSubscription<T>>[];
  late final StreamController<List<T>> out;
  out = StreamController<List<T>>(
    onListen: () {
      final latest = List<T?>.filled(streams.length, null);
      final has = List<bool>.filled(streams.length, false);
      var done = 0;
      for (var i = 0; i < streams.length; i++) {
        subs.add(
          streams[i].listen(
            (v) {
              latest[i] = v;
              has[i] = true;
              if (has.every((h) => h)) out.add(List<T>.from(latest));
            },
            onError: out.addError,
            onDone: () {
              if (++done == streams.length) unawaited(out.close());
            },
          ),
        );
      }
    },
    onCancel: () async {
      for (final s in subs) {
        await s.cancel();
      }
    },
  );
  return out.stream;
}
