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
    // Non si chiude: lo stream non termina e il consumatore cancella
    // l'abbonamento (vedi `onCancel`).
    // ignore: close_sinks
    late final StreamController<T> out;
    out = StreamController<T>(
      onListen: () {
        out.add(_value);
        sub = _changes.stream.listen(out.add);
      },
      // Sincrono e senza restituire future: nei `testWidgets` (zona
      // FakeAsync) un `onCancel` asincrono lascia in sospeso `Stream.first`
      // e `subscription.cancel()` (il seguito degli `await` finisce nei
      // microtask della zona radice). Chiudere `out` non serve: il
      // consumatore ha già cancellato.
      onCancel: () {
        unawaited(sub?.cancel());
        sub = null;
      },
    );
    return out.stream;
  }

  /// Chiude lo store. Non attende la `done` del controller broadcast: nella
  /// zona FakeAsync dei widget test non completerebbe mai.
  Future<void> close() async {
    unawaited(_changes.close());
  }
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
    // Sincrono come in [ValueStore.watch] (vedi il commento lì).
    onCancel: () {
      final list = List<StreamSubscription<T>>.of(subs);
      subs.clear();
      for (final s in list) {
        unawaited(s.cancel());
      }
    },
  );
  return out.stream;
}

/// `switchMap` (come rxdart): per ogni valore di questo stream si ascolta lo
/// stream restituito da [mapper], cancellando quello precedente.
///
/// Da usare al posto di `asyncExpand` quando gli stream interni non
/// terminano mai (es. `watch…()`): `asyncExpand` attende la fine
/// dell'interno e quindi ignorerebbe per sempre i valori successivi.
extension SwitchMapStream<T> on Stream<T> {
  Stream<R> switchMap<R>(Stream<R> Function(T value) mapper) {
    StreamSubscription<T>? outer;
    StreamSubscription<R>? inner;
    var outerDone = false;
    late final StreamController<R> out;

    void closeIfDone() {
      if (outerDone && inner == null && !out.isClosed) unawaited(out.close());
    }

    out = StreamController<R>(
      onListen: () {
        outer = listen(
          (value) {
            final previous = inner;
            inner = null;
            if (previous != null) unawaited(previous.cancel());
            late final StreamSubscription<R> current;
            current = mapper(value).listen(
              out.add,
              onError: out.addError,
              onDone: () {
                if (identical(inner, current)) inner = null;
                closeIfDone();
              },
            );
            inner = current;
          },
          onError: out.addError,
          onDone: () {
            outerDone = true;
            closeIfDone();
          },
        );
      },
      onPause: () {
        outer?.pause();
        inner?.pause();
      },
      onResume: () {
        outer?.resume();
        inner?.resume();
      },
      // Sincrono come in [ValueStore.watch] (vedi il commento lì).
      onCancel: () {
        final i = inner;
        inner = null;
        unawaited(i?.cancel());
        unawaited(outer?.cancel());
        outer = null;
      },
    );
    return out.stream;
  }
}
