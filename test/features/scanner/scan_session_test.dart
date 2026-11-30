import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mtg_scanner/core/contracts/contracts.dart';
import 'package:mtg_scanner/core/domain/domain.dart';
import 'package:mtg_scanner/features/scanner/application/scan_session.dart';
import 'package:mtg_scanner/features/scanner/application/scanner_options.dart';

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

  setUp(() {
    inventory = FakeInventoryRepository(
      items: const [],
      clock: () => DemoData.now,
    );
    settings = FakeSettingsStore();
    session = ScanSession(
      inventory: inventory,
      prices: FakePriceService(clock: () => DemoData.now),
      settings: settings,
    );
  });

  tearDown(() => session.dispose());

  group('Conferma le carte (default)', () {
    test('opzioni di default: conferma, da vendere', () async {
      await session.ready;
      expect(session.options, ScannerOptions.defaults);
      expect(session.options.confirmCards, isTrue);
      expect(session.options.destination, ScanDestination.toSell);
    });

    test('ogni carta → pendingConfirm, coda e totale della sessione', () async {
      for (final p in [
        DemoData.rhysticStudy,
        DemoData.lightningBoltIt,
        DemoData.smotheringTithe,
        DemoData.beastWithin,
      ]) {
        await session.onRecognized(rec(p));
      }
      expect(session.queue, hasLength(4));
      expect(session.queueTotal, const Money(3850 + 120 + 2490 + 85));
      expect(
        inventory.items.every((i) => i.status == ItemStatus.pendingConfirm),
        isTrue,
      );
      expect(session.queueItemIds, [for (final i in inventory.items) i.id]);
      expect(session.added, isEmpty);
      expect(session.feedback?.cardPrint, DemoData.beastWithin);
      expect(session.feedback?.status, ItemStatus.pendingConfirm);
    });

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
        expect(session.queue.last.price, const Money(5200));
      },
    );

    test('il foil letto non vale per stampe senza versione foil', () async {
      await session.onRecognized(rec(DemoData.rhysticStudyJ22, foil: true));
      expect(inventory.items.single.foil, isFalse);
    });

    test('due copie identiche: una riga (merge), due voci in coda', () async {
      await session.onRecognized(rec(DemoData.solRing));
      await session.onRecognized(rec(DemoData.solRing));
      expect(session.queue, hasLength(2));
      expect(session.queueItemIds, hasLength(1));
      expect(inventory.items.single.quantity, 2);
    });

    test('il prezzo non blocca le carte successive', () async {
      final prices = _GatedPrices(clock: () => DemoData.now);
      final s = ScanSession(
        inventory: inventory,
        prices: prices,
        settings: settings,
      );
      addTearDown(s.dispose);
      final first = s.onRecognized(rec(DemoData.rhysticStudy));
      final second = s.onRecognized(rec(DemoData.solRing));
      await pumpEventQueue();
      // Entrambe in coda e salvate anche senza prezzi.
      expect(s.queue.map((e) => e.cardPrint), [
        DemoData.rhysticStudy,
        DemoData.solRing,
      ]);
      expect(s.queue.every((e) => e.price == null), isTrue);
      expect(inventory.items, hasLength(2));
      prices.gate.complete();
      await Future.wait([first, second]);
      expect(s.queue.every((e) => e.price != null), isTrue);
      expect(s.feedback?.price, isNotNull);
    });

    test('più carte insieme restano in ordine di scansione', () async {
      await Future.wait([
        session.onRecognized(rec(DemoData.rhysticStudy)),
        session.onRecognized(rec(DemoData.solRing)),
        session.onRecognized(rec(DemoData.shock)),
      ]);
      expect(session.queue.map((e) => e.cardPrint), [
        DemoData.rhysticStudy,
        DemoData.solRing,
        DemoData.shock,
      ]);
    });

    test('refreshQueue toglie le righe confermate o eliminate', () async {
      await session.onRecognized(rec(DemoData.rhysticStudy));
      await session.onRecognized(rec(DemoData.solRing));
      await session.onRecognized(rec(DemoData.shock));
      final ids = session.queueItemIds;
      await inventory.setStatus(ids[0], ItemStatus.toSell);
      await inventory.deleteItem(ids[1]);
      await inventory.setStatus(ids[2], ItemStatus.toKeep);
      await session.refreshQueue();
      expect(session.queueItemIds, isEmpty);
      // Il messaggio breve dell'ultima carta (confermata) sparisce.
      expect(session.feedback, isNull);
    });
  });

  group('Annulla e coda: casi limite', () {
    test('Annulla toccato due volte: toglie una copia sola', () async {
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
      expect(session.queue, isEmpty);
      // E dopo: la voce non c'è più, un altro Annulla non fa niente.
      await session.undo(entry);
      expect(inventory.items.single.quantity, 2);
    });

    test(
      'Annulla di una carta già confermata (uscita dalla coda): niente',
      () async {
        await session.onRecognized(rec(DemoData.shock));
        final entry = session.feedback!;
        await inventory.setStatus(entry.itemId, ItemStatus.toSell);
        await session.refreshQueue();
        await session.undo(entry);
        expect(inventory.items.single.quantity, 1);
        expect(inventory.items.single.status, ItemStatus.toSell);
      },
    );

    test('Annulla con la conferma: toglie la riga da confermare e la voce '
        'della coda (la riga sparisce a 0 copie)', () async {
      await session.onRecognized(rec(DemoData.rhysticStudy));
      await session.onRecognized(rec(DemoData.shock));
      await session.undo(session.feedback!);
      expect(session.queue.single.cardPrint, DemoData.rhysticStudy);
      expect(inventory.items.single.cardPrint, DemoData.rhysticStudy);
      expect(session.queueItemIds, [inventory.items.single.id]);
    });

    test('Annulla non riuscito: la voce resta (si può riprovare)', () async {
      final failing = _FailAdjustInventory(clock: () => DemoData.now);
      final s = ScanSession(
        inventory: failing,
        prices: FakePriceService(clock: () => DemoData.now),
        settings: settings,
      );
      addTearDown(s.dispose);
      await s.onRecognized(rec(DemoData.shock));
      final entry = s.feedback!;
      await expectLater(s.undo(entry), throwsStateError);
      expect(s.queue, hasLength(1));
      failing.fail = false;
      await s.undo(entry);
      expect(s.queue, isEmpty);
      expect(failing.items, isEmpty);
    });

    test('refreshQueue non perde le carte aggiunte mentre controlla', () async {
      final slow = _SlowGetInventory(clock: () => DemoData.now);
      final s = ScanSession(
        inventory: slow,
        prices: FakePriceService(clock: () => DemoData.now),
        settings: settings,
      );
      addTearDown(s.dispose);
      await s.onRecognized(rec(DemoData.rhysticStudy));
      slow.gate = Completer<void>();
      final refresh = s.refreshQueue();
      await s.onRecognized(rec(DemoData.shock));
      slow.gate!.complete();
      await refresh;
      expect(s.queue.map((e) => e.cardPrint), [
        DemoData.rhysticStudy,
        DemoData.shock,
      ]);
    });
  });

  group('senza conferma', () {
    setUp(() => session.setConfirmCards(confirm: false));

    test('da vendere: aggiunte subito toSell, contatore e totale', () async {
      await session.onRecognized(rec(DemoData.shock));
      await session.onRecognized(rec(DemoData.grizzlyBears));
      expect(session.added, hasLength(2));
      expect(
        session.addedTotal,
        Money.sum([DemoData.shock.priceEur!, DemoData.grizzlyBears.priceEur!]),
      );
      expect(
        inventory.items.every((i) => i.status == ItemStatus.toSell),
        isTrue,
      );
      expect(session.queue, isEmpty);
      expect(session.feedback?.status, ItemStatus.toSell);
    });

    test('lotto bulk: aggiunte bulk, anche più carte insieme', () async {
      await session.setDestination(ScanDestination.bulk);
      await Future.wait([
        session.onRecognized(rec(DemoData.shock)),
        session.onRecognized(rec(DemoData.grizzlyBears)),
        session.onRecognized(rec(DemoData.lavaSpike)),
      ]);
      expect(session.added.map((e) => e.cardPrint), [
        DemoData.shock,
        DemoData.grizzlyBears,
        DemoData.lavaSpike,
      ]);
      expect(inventory.items, hasLength(3));
      expect(inventory.items.every((i) => i.status == ItemStatus.bulk), isTrue);
    });

    test('Annulla toglie la carta aggiunta (solo quella copia)', () async {
      await session.onRecognized(rec(DemoData.solRing));
      await session.onRecognized(rec(DemoData.solRing));
      expect(inventory.items.single.quantity, 2);
      await session.undo(session.feedback!);
      expect(inventory.items.single.quantity, 1);
      expect(session.added, hasLength(1));
      expect(session.feedback, isNull);
      await session.undo(session.added.single);
      expect(inventory.items, isEmpty);
      expect(session.added, isEmpty);
    });

    test('Annulla non tocca una riga identica già in inventario', () async {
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
      expect(inventory.items.single.quantity, 4);
      await session.undo(session.feedback!);
      expect(inventory.items.single.quantity, 3);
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

  group('opzioni rapide', () {
    test('salvate nelle impostazioni e rilette dalla sessione dopo', () async {
      await session.setConfirmCards(confirm: false);
      await session.setDestination(ScanDestination.bulk);
      expect(
        await settings.getString(ScannerOptionsStore.confirmCardsKey),
        'false',
      );
      expect(
        await settings.getString(ScannerOptionsStore.destinationKey),
        'bulk',
      );
      final next = ScanSession(
        inventory: inventory,
        prices: FakePriceService(clock: () => DemoData.now),
        settings: settings,
      );
      addTearDown(next.dispose);
      await next.ready;
      expect(
        next.options,
        const ScannerOptions(
          confirmCards: false,
          destination: ScanDestination.bulk,
        ),
      );
      await next.onRecognized(rec(DemoData.shock));
      expect(inventory.items.single.status, ItemStatus.bulk);
    });

    test('le carte riconosciute prima della lettura delle opzioni le '
        'aspettano', () async {
      await settings.setString(ScannerOptionsStore.confirmCardsKey, 'false');
      final s = ScanSession(
        inventory: inventory,
        prices: FakePriceService(clock: () => DemoData.now),
        settings: settings,
      );
      addTearDown(s.dispose);
      await s.onRecognized(rec(DemoData.shock));
      expect(inventory.items.single.status, ItemStatus.toSell);
    });

    test('cambiare la conferma a metà: la coda resta da rivedere', () async {
      await session.onRecognized(rec(DemoData.rhysticStudy));
      await session.setConfirmCards(confirm: false);
      await session.onRecognized(rec(DemoData.shock));
      expect(session.queue.single.cardPrint, DemoData.rhysticStudy);
      expect(session.added.single.cardPrint, DemoData.shock);
    });

    test('impostazioni non scrivibili: l\'opzione vale lo stesso', () async {
      final s = ScanSession(
        inventory: inventory,
        prices: FakePriceService(clock: () => DemoData.now),
        settings: _BrokenSettings(),
      );
      addTearDown(s.dispose);
      await s.ready;
      expect(s.options, ScannerOptions.defaults);
      await s.setConfirmCards(confirm: false);
      expect(s.options.confirmCards, isFalse);
    });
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
    final s = ScanSession(
      inventory: failing,
      prices: FakePriceService(clock: () => DemoData.now),
      settings: settings,
    );
    addTearDown(s.dispose);
    await s.onRecognized(rec(DemoData.solRing));
    expect(s.lastUnrecognized, isTrue);
    expect(s.queue, isEmpty);
    await s.onRecognized(rec(DemoData.shock));
    expect(s.queue.single.cardPrint, DemoData.shock);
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

/// `getItem` aspetta [gate] (se c'è).
class _SlowGetInventory extends FakeInventoryRepository {
  _SlowGetInventory({super.clock}) : super(items: const []);

  Completer<void>? gate;

  @override
  Future<InventoryItem?> getItem(int id) async {
    await gate?.future;
    return super.getItem(id);
  }
}
