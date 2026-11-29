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
    expect(cardNameKey('  Sol   Ring '), 'sol ring');
  });
}
