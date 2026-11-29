import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mtg_scanner/core/utils/streams.dart';
import 'package:mtg_scanner/core/utils/text.dart';

void main() {
  test('ValueStore emette il valore corrente e i cambiamenti', () async {
    final store = ValueStore(1);
    final values = <int>[];
    final sub = store.watch().listen(values.add);
    await pumpEventQueue();
    store.value = 2;
    store.update((v) => v + 1);
    await pumpEventQueue();
    await sub.cancel();
    expect(values, [1, 2, 3]);
    await store.close();
  });

  test('combineLatestList', () async {
    final a = StreamController<int>();
    final b = StreamController<int>();
    final out = <List<int>>[];
    final sub = combineLatestList([a.stream, b.stream]).listen(out.add);
    a.add(1);
    await pumpEventQueue();
    expect(out, isEmpty);
    b.add(10);
    a.add(2);
    await pumpEventQueue();
    expect(out, [
      [1, 10],
      [2, 10],
    ]);
    await sub.cancel();
    await a.close();
    await b.close();
    expect(await combineLatestList<int>([]).first, isEmpty);
  });

  test('normalizeCardName / cardNameKey', () {
    expect(
      normalizeCardName("Atraxa, Praetors' Voice"),
      'atraxa praetors voice',
    );
    expect(normalizeCardName('Évolution  Sage!'), 'evolution sage');
    expect(normalizeCardName('Urza’s Saga'), normalizeCardName("Urza's Saga"));
    expect(cardNameKey('  Sol   Ring '), 'sol ring');
  });

  test('cardNameKey: facce multiple, apostrofi, accenti', () {
    // Scryfall usa "Fronte // Retro", le liste MTGA spesso solo il fronte.
    expect(
      cardNameKey('Delver of Secrets // Insectile Aberration'),
      cardNameKey('Delver of Secrets'),
    );
    expect(cardNameKey('Fire // Ice'), 'fire');
    expect(cardNameKey('Fire//Ice'), 'fire');
    expect(cardNameKey('Urza’s Saga'), cardNameKey("Urza's Saga"));
    expect(cardNameKey("Lim-Dûl's Vault"), cardNameKey("Lim-Dul's Vault"));
    // Punteggiatura significativa preservata (non è un fuzzy match).
    expect(cardNameKey("Atraxa, Praetors' Voice"), "atraxa, praetors' voice");
    expect(cardNameKey('Sol Ring'), isNot(cardNameKey('Sol Rings')));
  });

  group('switchMap', () {
    test('passa al nuovo stream interno e cancella il precedente', () async {
      final outer = StreamController<int>();
      final inners = <int, StreamController<String>>{};
      final cancelled = <int>[];
      final out = <String>[];
      final sub = outer.stream
          .switchMap((i) {
            // Chiusi a fine test (ciclo su `inners`).
            // ignore: close_sinks
            final c = StreamController<String>(
              onCancel: () => cancelled.add(i),
            );
            inners[i] = c;
            return c.stream;
          })
          .listen(out.add);
      outer.add(1);
      await pumpEventQueue();
      inners[1]!.add('1a');
      outer.add(2); // gli interni non finiscono mai (come i watch…()).
      await pumpEventQueue();
      inners[2]!.add('2a');
      await pumpEventQueue();
      expect(out, ['1a', '2a']);
      expect(cancelled, [1]);
      await sub.cancel();
      expect(cancelled, [1, 2]);
      await outer.close();
      for (final c in inners.values) {
        await c.close();
      }
    });

    test('chiude quando esterno e interno sono finiti', () async {
      final values = await Stream.fromIterable([1, 2])
          .switchMap((i) => Stream.value(i * 10))
          .toList();
      expect(values.last, 20);
    });
  });

  group('cancel (onCancel sincrono)', () {
    test('ValueStore: dopo il cancel i cambi non arrivano né lanciano; '
        'gli altri osservatori continuano', () async {
      final store = ValueStore(1);
      final a = <int>[];
      final b = <int>[];
      final subA = store.watch().listen(a.add);
      final subB = store.watch().listen(b.add);
      await pumpEventQueue();
      await subA.cancel();
      store.value = 2;
      await pumpEventQueue();
      expect(a, [1]);
      expect(b, [1, 2]);
      // Un nuovo watch dopo il cancel riparte dal valore corrente.
      expect(await store.watch().first, 2);
      await subB.cancel();
      store.value = 3;
      await store.close();
    });

    test(
      'ValueStore: nessun cambio perso tra valore iniziale e ascolto',
      () async {
        final store = ValueStore(0);
        final values = <int>[];
        final sub = store.watch().listen(values.add);
        // Cambi sincroni subito dopo listen (prima di qualsiasi microtask).
        store.value = 1;
        store.value = 2;
        await pumpEventQueue();
        expect(values, [0, 1, 2]);
        await sub.cancel();
        await store.close();
      },
    );

    test('combineLatestList: cancel cancella tutte le sorgenti; eventi '
        'successivi ignorati', () async {
      final cancelled = <String>[];
      final a = StreamController<int>(onCancel: () => cancelled.add('a'));
      final b = StreamController<int>(onCancel: () => cancelled.add('b'));
      final out = <List<int>>[];
      final sub = combineLatestList([a.stream, b.stream]).listen(out.add);
      a.add(1);
      b.add(2);
      await pumpEventQueue();
      await sub.cancel();
      expect(cancelled, ['a', 'b']);
      expect(a.hasListener || b.hasListener, isFalse);
      expect(out, [
        [1, 2],
      ]);
      await a.close();
      await b.close();
    });

    test('combineLatestList: chiude quando tutte le sorgenti finiscono e '
        'inoltra gli errori', () async {
      final a = StreamController<int>();
      final b = StreamController<int>();
      final errors = <Object>[];
      final done = Completer<void>();
      combineLatestList([a.stream, b.stream])
          .listen((_) {}, onError: errors.add, onDone: done.complete);
      a.add(1);
      b.addError(StateError('x'));
      await a.close();
      await pumpEventQueue();
      expect(done.isCompleted, isFalse);
      await b.close();
      await done.future;
      expect(errors.single, isA<StateError>());
    });

    test('combineLatestList su ValueStore: cancel e nuovo ascolto', () async {
      final x = ValueStore(1);
      final y = ValueStore('a');
      Stream<List<Object>> combined() =>
          combineLatestList<Object>([x.watch(), y.watch()]);
      final first = <List<Object>>[];
      final sub = combined().listen(first.add);
      await pumpEventQueue();
      await sub.cancel();
      x.value = 2;
      expect(await combined().first, [2, 'a']);
      expect(first, [
        [1, 'a'],
      ]);
      await x.close();
      await y.close();
    });
  });

  // Regressione (docs/requests/D.md §3, E.md §4): nella zona FakeAsync dei
  // widget test `.first` non completava perché gli `onCancel` erano
  // asincroni. (Attenzione: nei `testWidgets` non attendere
  // `subscription.cancel()` di uno stream qualsiasi, vale lo stesso
  // problema per la future già completata nella zona radice.)
  testWidgets('.first completa dentro testWidgets', (tester) async {
    final store = ValueStore(7);
    final other = ValueStore('x');
    expect(await store.watch().first, 7);
    expect(
      await combineLatestList<Object>([store.watch(), other.watch()]).first,
      [7, 'x'],
    );
    expect(await other.watch().switchMap((_) => store.watch()).first, 7);
    store.value = 8;
    expect(await store.watch().first, 8);
  }, timeout: const Timeout(Duration(seconds: 20)));
}
