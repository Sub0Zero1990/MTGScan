import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:mtg_scanner/core/domain/domain.dart';
import 'package:mtg_scanner/core/utils/text.dart';
import 'package:mtg_scanner/features/decks/data/deck_inventory_sync.dart';

import '../../fakes/fakes.dart';

/// Inventario finto "lento": ogni operazione cede il controllo prima di
/// eseguire, come un repository Drift reale (le sincronizzazioni
/// concorrenti si intrecciano a ogni `await`).
class _SlowInventory extends FakeInventoryRepository {
  _SlowInventory({super.items, super.locations});

  Future<void> _yield() => Future<void>.delayed(Duration.zero);

  @override
  Future<List<InventoryItem>> getItems([
    InventoryFilter filter = InventoryFilter.all,
  ]) async {
    await _yield();
    return super.getItems(filter);
  }

  @override
  Future<InventoryItem?> getItem(int id) async {
    await _yield();
    return super.getItem(id);
  }

  @override
  Future<InventoryItem> addItem(InventoryItemDraft draft) async {
    await _yield();
    return super.addItem(draft);
  }

  @override
  Future<InventoryItem> updateItem(InventoryItem item) async {
    await _yield();
    return super.updateItem(item);
  }

  @override
  Future<void> adjustQuantity(int id, int delta) async {
    await _yield();
    return super.adjustQuantity(id, delta);
  }
}

final _cards = [
  DemoData.solRing,
  DemoData.arcaneSignet,
  DemoData.counterspell,
  DemoData.lightningGreaves,
];

const _statuses = [
  ItemStatus.toKeep,
  ItemStatus.toKeep,
  ItemStatus.toKeep,
  ItemStatus.toSell,
  ItemStatus.bulk,
  ItemStatus.pendingConfirm,
];

List<InventoryItem> _randomInventory(Random rnd) {
  final out = <InventoryItem>[];
  var id = 1;
  for (final p in _cards) {
    for (var r = rnd.nextInt(4); r >= 0; r--) {
      out.add(
        InventoryItem(
          id: id++,
          cardPrint: p,
          language: p.lang,
          quantity: 1 + rnd.nextInt(4),
          status: _statuses[rnd.nextInt(_statuses.length)],
          // Posizioni/pagine diverse: righe distinte della stessa stampa.
          location: rnd.nextBool() ? DemoData.binder1 : DemoData.binder2,
          page: rnd.nextInt(3),
          addedAt: DemoData.now.subtract(Duration(minutes: rnd.nextInt(500))),
        ),
      );
    }
  }
  return out;
}

List<DeckEntryDraft> _randomEntries(Random rnd) => [
  for (final p in _cards)
    if (rnd.nextInt(3) > 0)
      DeckEntryDraft(
        cardName: p.oracleName,
        quantity: 1 + rnd.nextInt(5),
        section: rnd.nextInt(5) == 0
            ? DeckSection.sideboard
            : DeckSection.mainboard,
      ),
];

Map<String, int> _totals(Iterable<InventoryItem> items) {
  final out = <String, int>{};
  for (final i in items) {
    final k = cardNameKey(i.cardPrint.oracleName);
    out[k] = (out[k] ?? 0) + i.quantity;
  }
  return out;
}

Map<(String, ItemStatus), int> _byStatus(Iterable<InventoryItem> items) {
  final out = <(String, ItemStatus), int>{};
  for (final i in items.where((i) => i.status != ItemStatus.inDeck)) {
    final k = (cardNameKey(i.cardPrint.oracleName), i.status);
    out[k] = (out[k] ?? 0) + i.quantity;
  }
  return out;
}

void main() {
  for (var seed = 0; seed < 60; seed++) {
    test('proprietà (seed $seed): quantità conservate, nessuna copia fuori '
        'posto, idempotente', () async {
      final rnd = Random(seed);
      final inventory = _SlowInventory(
        items: _randomInventory(rnd),
        locations: DemoData.locations,
      );
      final decks = FakeDeckRepository(decks: const [], entries: const []);
      final sync = DeckInventorySync(inventory: inventory, decks: decks);
      final before = _totals(inventory.items);
      final untouched = {
        for (final MapEntry(:key, :value) in _byStatus(inventory.items).entries)
          if (key.$2 != ItemStatus.toKeep) key: value,
      };
      final ids = <int>[];

      for (var step = 0; step < 12; step++) {
        switch (rnd.nextInt(5)) {
          case 0:
            final d = await decks.createDeck(
              DeckDraft(name: 'D$step'),
              _randomEntries(rnd),
            );
            ids.add(d.id);
          case 1 when ids.isNotEmpty:
            await decks.replaceEntries(
              ids[rnd.nextInt(ids.length)],
              _randomEntries(rnd),
            );
          case 2 when ids.isNotEmpty:
            final id = ids.removeAt(rnd.nextInt(ids.length));
            await sync.release(id);
            await decks.deleteDeck(id);
          default:
            // Più sincronizzazioni contemporanee (dettaglio aperto due
            // volte, import + apertura, due mazzi diversi).
            await Future.wait([
              for (var n = 1 + rnd.nextInt(3); n > 0; n--)
                if (ids.isNotEmpty) sync.syncDeck(ids[rnd.nextInt(ids.length)]),
            ]);
        }
        // Le quantità per carta non cambiano mai.
        expect(_totals(inventory.items), before, reason: 'step $step');
        // Da vendere / lotto / da confermare non si toccano.
        final now = _byStatus(inventory.items);
        for (final MapEntry(:key, :value) in untouched.entries) {
          expect(now[key] ?? 0, value, reason: 'step $step $key');
        }
      }

      // Dopo una sincronizzazione sequenziale di tutti i mazzi: ogni mazzo
      // ha al massimo le copie richieste, nessuna riga inDeck orfana, e una
      // seconda passata non cambia nulla.
      for (final id in ids) {
        await sync.syncDeck(id);
      }
      final live = {for (final d in await decks.getDecks()) d.id};
      for (final i in inventory.items.where(
        (i) => i.status == ItemStatus.inDeck,
      )) {
        expect(live, contains(i.deckId));
      }
      for (final id in ids) {
        final need = <String, int>{};
        for (final e in await decks.getEntries(id)) {
          if (e.section != DeckSection.mainboard) continue;
          final k = cardNameKey(e.cardName);
          need[k] = (need[k] ?? 0) + e.quantity;
        }
        final have = _totals(
          inventory.items.where(
            (i) => i.status == ItemStatus.inDeck && i.deckId == id,
          ),
        );
        for (final MapEntry(:key, :value) in have.entries) {
          expect(value, lessThanOrEqualTo(need[key] ?? 0));
        }
      }
      final snapshot = inventory.items.toList();
      for (final id in ids) {
        expect((await sync.syncDeck(id)).changed, isFalse);
      }
      expect(inventory.items, snapshot);
    });
  }

  test('due sincronizzazioni contemporanee dello stesso mazzo non creano '
      'copie', () async {
    final inventory = _SlowInventory(
      items: [
        InventoryItem(
          id: 1,
          cardPrint: DemoData.solRing,
          language: DemoData.solRing.lang,
          quantity: 3,
          status: ItemStatus.toKeep,
          addedAt: DemoData.now,
        ),
      ],
    );
    final decks = FakeDeckRepository(decks: const [], entries: const []);
    final sync = DeckInventorySync(inventory: inventory, decks: decks);
    final d = await decks.createDeck(const DeckDraft(name: 'A'), const [
      DeckEntryDraft(cardName: 'Sol Ring', quantity: 2),
    ]);
    await Future.wait([sync.syncDeck(d.id), sync.syncDeck(d.id)]);
    expect(_totals(inventory.items)['sol ring'], 3);
    expect(
      _totals(
        inventory.items.where((i) => i.status == ItemStatus.inDeck),
      )['sol ring'],
      2,
    );
  });

  test('riga "In mazzo" senza mazzo (mazzo eliminato altrove) viene '
      'riassegnata', () async {
    final inventory = FakeInventoryRepository(
      items: [
        InventoryItem(
          id: 1,
          cardPrint: DemoData.solRing,
          language: DemoData.solRing.lang,
          status: ItemStatus.inDeck,
          addedAt: DemoData.now,
        ),
      ],
    );
    final decks = FakeDeckRepository(decks: const [], entries: const []);
    final sync = DeckInventorySync(inventory: inventory, decks: decks);
    final d = await decks.createDeck(const DeckDraft(name: 'A'), const [
      DeckEntryDraft(cardName: 'Sol Ring'),
    ]);
    expect((await sync.syncDeck(d.id)).assigned, 1);
    expect(inventory.items.single.deckId, d.id);
  });
}
