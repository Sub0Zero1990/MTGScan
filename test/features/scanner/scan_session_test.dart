import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mtg_scanner/core/contracts/contracts.dart';
import 'package:mtg_scanner/core/domain/domain.dart';
import 'package:mtg_scanner/features/inventory/application/inventory_quick_actions.dart';
import 'package:mtg_scanner/features/scanner/application/scan_session.dart';

import '../../fakes/fakes.dart';

void main() {
  late FakeInventoryRepository inventory;
  late FakeSettingsStore settings;
  late ScanSession session;

  RecognizedCard rec(CardPrint p, {CardLanguage? lang, bool foil = false}) {
    final base = FakeCardRecognizer.recognitionFor(p);
    return base.copyWith(
      reading: base.reading.copyWith(language: lang ?? p.lang, foilHint: foil),
    );
  }

  ScanSession newSession(
    InventoryRepository inv, {
    PriceService? prices,
    SettingsStore? store,
  }) {
    final s = ScanSession(
      inventory: inv,
      prices: prices ?? FakePriceService(clock: () => DemoData.now),
      settings: store ?? settings,
      actions: InventoryQuickActions(inventory: inv),
    );
    addTearDown(s.dispose);
    return s;
  }

  setUp(() {
    inventory = FakeInventoryRepository(
      items: const [],
      clock: () => DemoData.now,
    );
    settings = FakeSettingsStore();
    session = newSession(inventory);
  });

  group('ogni carta va in inventario Da confermare', () {
    test('righe pendingConfirm, conteggio e totale della sessione', () async {
      for (final p in [
        DemoData.rhysticStudy,
        DemoData.lightningBoltIt,
        DemoData.smotheringTithe,
        DemoData.beastWithin,
      ]) {
        await session.onRecognized(rec(p));
      }
      expect(session.count, 4);
      expect(session.pendingCount, 4);
      expect(session.total, const Money(3850 + 120 + 2490 + 85));
      expect(
        inventory.items.every((i) => i.status == ItemStatus.pendingConfirm),
        isTrue,
      );
      expect(session.itemIds, [for (final i in inventory.items) i.id]);
      expect(session.pendingItemIds, session.itemIds);
      expect(session.feedback?.cardPrint, DemoData.beastWithin);
    });

    test(
      'anche con le vecchie opzioni salvate (senza conferma, bulk)',
      () async {
        await settings.setString('scanner.confirmCards', 'false');
        await settings.setString('scanner.destination', 'bulk');
        final s = newSession(inventory);
        await s.onRecognized(rec(DemoData.shock));
        expect(inventory.items.single.status, ItemStatus.pendingConfirm);
      },
    );

    test(
      'lingua, foil e condizione stimata nella posizione di default',
      () async {
        await settings.setString(SettingsKeys.defaultLocationId, '2');
        await session.onRecognized(rec(DemoData.lightningBoltIt));
        await session.onRecognized(rec(DemoData.rhysticStudy, foil: true));
        final bolt = inventory.items.firstWhere(
          (i) => i.cardPrint == DemoData.lightningBoltIt,
        );
        expect(bolt.language, CardLanguage.it);
        expect(bolt.condition, Condition.defaultScanned);
        expect(bolt.location, DemoData.binder2);
        final rhystic = inventory.items.firstWhere(
          (i) => i.cardPrint == DemoData.rhysticStudy,
        );
        expect(rhystic.foil, isTrue);
        expect(session.entries.last.price, const Money(5200));
      },
    );

    test('il foil letto non vale per stampe senza versione foil', () async {
      await session.onRecognized(rec(DemoData.rhysticStudyJ22, foil: true));
      expect(inventory.items.single.foil, isFalse);
    });

    test('due copie identiche: una riga (merge), due copie', () async {
      await session.onRecognized(rec(DemoData.solRing));
      await session.onRecognized(rec(DemoData.solRing));
      expect(session.entries, hasLength(2));
      expect(session.rows.single.copies, 2);
      expect(session.count, 2);
      expect(inventory.items.single.quantity, 2);
      expect(session.total, DemoData.solRing.priceEur! * 2);
    });

    test(
      'una riga che aveva già copie: contano solo quelle scansionate',
      () async {
        await inventory.addItem(
          InventoryItemDraft(
            cardPrint: DemoData.shock,
            language: DemoData.shock.lang,
            condition: Condition.defaultScanned,
            status: ItemStatus.pendingConfirm,
            quantity: 5,
          ),
        );
        await session.onRecognized(rec(DemoData.shock));
        expect(session.rows.single.item.quantity, 6);
        expect(session.count, 1);
      },
    );

    test('il prezzo non blocca le carte successive', () async {
      final prices = _GatedPrices(clock: () => DemoData.now);
      final s = newSession(inventory, prices: prices);
      final first = s.onRecognized(rec(DemoData.rhysticStudy));
      final second = s.onRecognized(rec(DemoData.solRing));
      await pumpEventQueue();
      expect(s.entries.map((e) => e.cardPrint), [
        DemoData.rhysticStudy,
        DemoData.solRing,
      ]);
      expect(s.entries.every((e) => e.price == null), isTrue);
      expect(s.total, Money.zero);
      expect(inventory.items, hasLength(2));
      prices.gate.complete();
      await Future.wait([first, second]);
      expect(s.entries.every((e) => e.price != null), isTrue);
      expect(s.feedback?.price, isNotNull);
    });

    test('più carte insieme restano in ordine di scansione', () async {
      await Future.wait([
        session.onRecognized(rec(DemoData.rhysticStudy)),
        session.onRecognized(rec(DemoData.solRing)),
        session.onRecognized(rec(DemoData.shock)),
      ]);
      expect(session.rows.map((r) => r.item.cardPrint), [
        DemoData.rhysticStudy,
        DemoData.solRing,
        DemoData.shock,
      ]);
    });

    test('vecchie chiavi delle opzioni rimosse dalle impostazioni', () async {
      final store = FakeSettingsStore({
        'scanner.mode': 'lot',
        'scanner.confirmCards': 'false',
        'scanner.destination': 'bulk',
        SettingsKeys.userName: 'Davide',
      });
      newSession(inventory, store: store);
      await pumpEventQueue();
      for (final key in ScanSession.legacySettingsKeys) {
        expect(await store.getString(key), isNull, reason: key);
      }
      expect(await store.getString(SettingsKeys.userName), 'Davide');
    });

    test('impostazioni guaste: lo scanner funziona lo stesso', () async {
      final s = newSession(inventory, store: _BrokenSettings());
      await s.onRecognized(rec(DemoData.shock));
      expect(inventory.items.single.status, ItemStatus.pendingConfirm);
      expect(inventory.items.single.location, isNull);
    });
  });

  group('lista della sessione dal vivo', () {
    test('righe confermate o eliminate altrove si aggiornano', () async {
      await session.onRecognized(rec(DemoData.rhysticStudy));
      await session.onRecognized(rec(DemoData.solRing));
      await session.onRecognized(rec(DemoData.shock));
      final ids = session.itemIds;
      await inventory.setStatus(ids[0], ItemStatus.toSell);
      await inventory.deleteItem(ids[1]);
      await pumpEventQueue();
      expect(session.itemIds, [ids[0], ids[2]]);
      expect(session.rows.first.item.status, ItemStatus.toSell);
      expect(session.count, 2);
      expect(session.pendingCount, 1);
      expect(session.pendingItemIds, [ids[2]]);
    });

    test('notifica i cambi (la lista aperta si aggiorna)', () async {
      await session.onRecognized(rec(DemoData.rhysticStudy));
      var notified = 0;
      session.addListener(() => notified++);
      await inventory.setStatus(session.itemIds.single, ItemStatus.toKeep);
      await pumpEventQueue();
      expect(notified, greaterThan(0));
      expect(session.rows.single.item.status, ItemStatus.toKeep);
    });

    test('refresh rilegge le righe (ritorno da Conferma carta)', () async {
      await session.onRecognized(rec(DemoData.rhysticStudy));
      final id = session.itemIds.single;
      final item = (await inventory.getItem(id))!;
      await inventory.updateItem(item.copyWith(status: ItemStatus.bulk));
      await session.refresh();
      expect(session.rows.single.item.status, ItemStatus.bulk);
      expect(session.pendingCount, 0);
    });

    test('Conferma tutte che assorbe una riga già confermata della sessione: '
        'le copie restano contate', () async {
      await session.onRecognized(rec(DemoData.shock));
      await session.confirm(session.itemIds, ItemStatus.toSell);
      await session.onRecognized(rec(DemoData.shock));
      expect(session.rows, hasLength(2));
      await session.confirmAll(ItemStatus.toSell);
      await pumpEventQueue();
      expect(inventory.items.single.quantity, 2);
      expect(session.rows.single.copies, 2);
      expect(session.count, 2);
      expect(session.pendingCount, 0);
    });
  });

  group('conferma rapida dalla lista', () {
    test('Conferma tutte: solo le righe ancora da confermare, con lo stato '
        'scelto', () async {
      await session.onRecognized(rec(DemoData.rhysticStudy));
      await session.onRecognized(rec(DemoData.solRing));
      await session.onRecognized(rec(DemoData.shock));
      final ids = session.itemIds;
      await inventory.setStatus(ids[1], ItemStatus.bulk);
      final result = await session.confirmAll(ItemStatus.toKeep);
      expect(result.changedCopies, 2);
      expect(
        {for (final i in inventory.items) i.id: i.status},
        {
          ids[0]: ItemStatus.toKeep,
          ids[1]: ItemStatus.bulk,
          ids[2]: ItemStatus.toKeep,
        },
      );
      expect(session.pendingCount, 0);
      // Le copie restano nella sessione (confermate).
      expect(session.count, 3);
    });

    test('Annulla di Conferma tutte: tornano da confermare', () async {
      await session.onRecognized(rec(DemoData.rhysticStudy));
      await session.onRecognized(rec(DemoData.shock));
      final result = await session.confirmAll(ItemStatus.toSell);
      await session.undoConfirm(result);
      expect(
        inventory.items.every((i) => i.status == ItemStatus.pendingConfirm),
        isTrue,
      );
      expect(session.pendingCount, 2);
    });

    test('Annulla dopo un merge con una riga fuori dalla sessione: la copia '
        'scansionata torna da confermare e resta nella lista', () async {
      await inventory.addItem(
        InventoryItemDraft(
          cardPrint: DemoData.shock,
          language: DemoData.shock.lang,
          condition: Condition.defaultScanned,
          status: ItemStatus.toSell,
          quantity: 3,
        ),
      );
      await session.onRecognized(rec(DemoData.shock));
      final result = await session.confirmAll(ItemStatus.toSell);
      expect(inventory.items.single.quantity, 4);
      await session.undoConfirm(result);
      await pumpEventQueue();
      expect(session.rows.single.item.status, ItemStatus.pendingConfirm);
      expect(session.rows.single.item.quantity, 1);
      expect(session.pendingCount, 1);
      expect(
        {for (final i in inventory.items) i.status: i.quantity},
        {ItemStatus.toSell: 3, ItemStatus.pendingConfirm: 1},
      );
    });

    test('rimuovi una riga e Annulla: torna con le sue copie', () async {
      await session.onRecognized(rec(DemoData.solRing));
      await session.onRecognized(rec(DemoData.solRing));
      await session.onRecognized(rec(DemoData.shock));
      final sol = session.itemIds.first;
      final removal = await session.remove(sol);
      expect(removal, isNotNull);
      expect(inventory.items.single.cardPrint, DemoData.shock);
      expect(session.count, 1);
      await session.undoRemove(removal!);
      await pumpEventQueue();
      expect(session.count, 3);
      expect(session.rows.map((r) => r.item.cardPrint), [
        DemoData.solRing,
        DemoData.shock,
      ]);
      expect(
        inventory.items
            .firstWhere((i) => i.cardPrint == DemoData.solRing)
            .quantity,
        2,
      );
      // Una seconda volta non fa niente.
      await session.undoRemove(removal);
      expect(inventory.items, hasLength(2));
    });

    test(
      'rimuovi l\'unica riga e Annulla: le copie tornano nella lista',
      () async {
        await session.onRecognized(rec(DemoData.solRing));
        await session.onRecognized(rec(DemoData.solRing));
        final removal = await session.remove(session.itemIds.single);
        await pumpEventQueue();
        expect(session.count, 0);
        await session.undoRemove(removal!);
        await pumpEventQueue();
        expect(session.count, 2);
        expect(session.rows.single.item.quantity, 2);
      },
    );

    test('rimuovi una riga con copie già presenti prima: tolte solo quelle '
        'scansionate; Annulla le rimette', () async {
      // Una copia rimasta da confermare da una scansione precedente.
      final old = await inventory.addItem(
        InventoryItemDraft(
          cardPrint: DemoData.solRing,
          language: DemoData.solRing.lang,
          condition: Condition.defaultScanned,
          status: ItemStatus.pendingConfirm,
          addedAt: DemoData.now.subtract(const Duration(days: 7)),
        ),
      );
      await session.onRecognized(rec(DemoData.solRing));
      await session.onRecognized(rec(DemoData.solRing));
      expect(inventory.items.single.quantity, 3);
      expect(session.rows.single.copies, 2);

      final removal = await session.remove(old.id);
      await pumpEventQueue();
      expect(removal!.copies, 2);
      expect(inventory.items.single.id, old.id);
      expect(inventory.items.single.quantity, 1, reason: 'la copia di prima');
      expect(inventory.items.single.addedAt, old.addedAt);
      expect(session.count, 0);
      expect(session.rows, isEmpty);

      await session.undoRemove(removal);
      await session.undoRemove(removal);
      await pumpEventQueue();
      expect(inventory.items.single.quantity, 3);
      expect(session.count, 2);
      expect(session.rows.single.copies, 2);
    });

    test('rimuovi una carta confermata su una riga in vendita più grande: '
        'resta il resto della riga', () async {
      await inventory.addItem(
        InventoryItemDraft(
          cardPrint: DemoData.shock,
          language: DemoData.shock.lang,
          condition: Condition.defaultScanned,
          status: ItemStatus.toSell,
          quantity: 9,
        ),
      );
      await session.onRecognized(rec(DemoData.shock));
      await session.confirmAll(ItemStatus.toSell);
      await pumpEventQueue();
      final row = session.rows.single;
      expect(row.item.quantity, 10);
      expect(row.copies, 1);
      final removal = await session.remove(row.item.id);
      await pumpEventQueue();
      expect(inventory.items.single.quantity, 9);
      expect(inventory.items.single.status, ItemStatus.toSell);
      await session.undoRemove(removal!);
      await pumpEventQueue();
      expect(inventory.items.single.quantity, 10);
      expect(session.rows.single.copies, 1);
    });

    test('conferma su una riga della sessione già confermata e Annulla: '
        'ogni copia torna nella sua riga', () async {
      await session.onRecognized(rec(DemoData.solRing));
      await session.confirmAll(ItemStatus.toSell);
      // Seconda copia dopo la conferma: riga nuova da confermare.
      await session.onRecognized(rec(DemoData.solRing));
      await pumpEventQueue();
      expect(session.rows, hasLength(2));
      final result = await session.confirmAll(ItemStatus.toSell);
      await pumpEventQueue();
      expect(session.rows.single.item.quantity, 2);
      expect(session.count, 2);

      await session.undoConfirm(result);
      await pumpEventQueue();
      expect(
        {for (final i in inventory.items) i.status: i.quantity},
        {ItemStatus.toSell: 1, ItemStatus.pendingConfirm: 1},
      );
      expect(session.count, 2);
      expect(
        {for (final r in session.rows) r.item.status: r.copies},
        {ItemStatus.toSell: 1, ItemStatus.pendingConfirm: 1},
      );
    });

    test('rimozione non riuscita: la riga resta nella lista', () async {
      final failing = _FailDeleteInventory(clock: () => DemoData.now);
      final s = newSession(failing);
      await s.onRecognized(rec(DemoData.solRing));
      await expectLater(s.remove(s.itemIds.single), throwsStateError);
      expect(s.count, 1);
      // Di nuovo seguita dal vivo.
      await failing.setStatus(s.itemIds.single, ItemStatus.toKeep);
      await pumpEventQueue();
      expect(s.rows.single.item.status, ItemStatus.toKeep);
    });

    test('rimuovi una riga già sparita: null', () async {
      await session.onRecognized(rec(DemoData.solRing));
      final id = session.itemIds.single;
      await inventory.deleteItem(id);
      expect(await session.remove(id), isNull);
    });
  });

  group('Annulla del messaggio breve', () {
    test('toccato due volte: toglie una copia sola', () async {
      await inventory.addItem(
        InventoryItemDraft(
          cardPrint: DemoData.shock,
          language: DemoData.shock.lang,
          condition: Condition.defaultScanned,
          status: ItemStatus.pendingConfirm,
          quantity: 2,
        ),
      );
      await session.onRecognized(rec(DemoData.shock));
      expect(inventory.items.single.quantity, 3);
      final entry = session.feedback!;
      await Future.wait([session.undo(entry), session.undo(entry)]);
      expect(inventory.items.single.quantity, 2);
      expect(session.entries, isEmpty);
      await session.undo(entry);
      expect(inventory.items.single.quantity, 2);
    });

    test('carta già confermata: niente (il messaggio sparisce)', () async {
      await session.onRecognized(rec(DemoData.shock));
      final entry = session.feedback!;
      await inventory.setStatus(entry.itemId, ItemStatus.toSell);
      await pumpEventQueue();
      await session.undo(entry);
      expect(inventory.items.single.quantity, 1);
      expect(inventory.items.single.status, ItemStatus.toSell);
      expect(session.feedback, isNull);
      expect(session.count, 1);
    });

    test('toglie la riga (a 0 copie) e la carta dalla lista', () async {
      await session.onRecognized(rec(DemoData.rhysticStudy));
      await session.onRecognized(rec(DemoData.shock));
      await session.undo(session.feedback!);
      await pumpEventQueue();
      expect(session.rows.single.item.cardPrint, DemoData.rhysticStudy);
      expect(inventory.items.single.cardPrint, DemoData.rhysticStudy);
      expect(session.feedback, isNull);
    });

    test('non riuscito: la voce resta (si può riprovare)', () async {
      final failing = _FailAdjustInventory(clock: () => DemoData.now);
      final s = newSession(failing);
      await s.onRecognized(rec(DemoData.shock));
      final entry = s.feedback!;
      await expectLater(s.undo(entry), throwsStateError);
      expect(s.count, 1);
      failing.fail = false;
      await s.undo(entry);
      await pumpEventQueue();
      expect(s.count, 0);
      expect(failing.items, isEmpty);
    });

    test(
      'dismissFeedback nasconde solo il messaggio ancora mostrato',
      () async {
        await session.onRecognized(rec(DemoData.shock));
        final first = session.feedback!;
        await session.onRecognized(rec(DemoData.solRing));
        session.dismissFeedback(first);
        expect(session.feedback?.cardPrint, DemoData.solRing);
        session.dismissFeedback(session.feedback!);
        expect(session.feedback, isNull);
      },
    );
  });

  test('carta non risolta (struttura vista ma non trovata): messaggio, '
      'niente in inventario', () async {
    await session.onRecognized(
      RecognizedCard(
        reading: const OcrReading(title: 'Boh'),
        recognizedAt: DemoData.now,
      ),
    );
    expect(session.lastUnrecognized, isTrue);
    expect(inventory.items, isEmpty);
    expect(session.feedback, isNull);
    await session.onRecognized(rec(DemoData.solRing));
    expect(session.lastUnrecognized, isFalse);
  });

  test('defaultLocationId: valore assente o non numerico → null', () async {
    expect(await defaultLocationId(settings), isNull);
    await settings.setString(SettingsKeys.defaultLocationId, 'x');
    expect(await defaultLocationId(settings), isNull);
    await settings.setString(SettingsKeys.defaultLocationId, '3');
    expect(await defaultLocationId(settings), 3);
  });

  test('un errore dell\'inventario non blocca le carte successive', () async {
    final failing = _FailOnceInventory(clock: () => DemoData.now);
    final s = newSession(failing);
    await s.onRecognized(rec(DemoData.solRing));
    expect(s.lastUnrecognized, isTrue);
    expect(s.count, 0);
    await s.onRecognized(rec(DemoData.shock));
    expect(s.rows.single.item.cardPrint, DemoData.shock);
    expect(s.lastUnrecognized, isFalse);
  });
}

/// Impostazioni che non si leggono né si scrivono.
class _BrokenSettings implements SettingsStore {
  @override
  Future<String?> getString(String key) => throw StateError('db');

  @override
  Future<void> setString(String key, String? value) => throw StateError('db');

  @override
  Stream<String?> watchString(String key) => const Stream.empty();
}

/// Prezzi che arrivano solo quando il test apre [gate].
class _GatedPrices extends FakePriceService {
  _GatedPrices({super.clock});

  final Completer<void> gate = Completer<void>();

  @override
  Future<PriceSnapshot> snapshot(
    CardPrint card, {
    bool foil = false,
    Condition condition = Condition.nearMint,
  }) async {
    await gate.future;
    return super.snapshot(card, foil: foil, condition: condition);
  }
}

/// La prima `addItem` fallisce.
class _FailOnceInventory extends FakeInventoryRepository {
  _FailOnceInventory({super.clock}) : super(items: const []);

  int _calls = 0;

  @override
  Future<InventoryItem> addItem(InventoryItemDraft draft) {
    if (++_calls == 1) throw StateError('db');
    return super.addItem(draft);
  }
}

/// `adjustQuantity` fallisce finché [fail] è vero.
class _FailAdjustInventory extends FakeInventoryRepository {
  _FailAdjustInventory({super.clock}) : super(items: const []);

  bool fail = true;

  @override
  Future<void> adjustQuantity(int id, int delta) {
    if (fail) throw StateError('db');
    return super.adjustQuantity(id, delta);
  }
}

/// `deleteItem` fallisce sempre.
class _FailDeleteInventory extends FakeInventoryRepository {
  _FailDeleteInventory({super.clock}) : super(items: const []);

  @override
  Future<void> deleteItem(int id) async => throw StateError('db');
}
