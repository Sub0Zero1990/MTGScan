import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mtg_scanner/core/contracts/contracts.dart';
import 'package:mtg_scanner/core/domain/domain.dart';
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

  group('Singola', () {
    test('mostra il risultato con prezzo; le carte riconosciute mentre è '
        'in attesa si aggiungono al gruppo', () async {
      await session.onRecognized(rec(DemoData.rhysticStudy));
      final p = session.pending!;
      expect(p.cardPrint, DemoData.rhysticStudy);
      expect(p.price, const Money(3850));
      expect(p.language, CardLanguage.en);
      expect(p.foil, isFalse);
      expect(p.condition, Condition.nearMint);
      await session.onRecognized(rec(DemoData.solRing));
      expect(session.pending!.cardPrint, DemoData.rhysticStudy);
      expect(session.pendingGroup.map((r) => r.cardPrint), [
        DemoData.rhysticStudy,
        DemoData.solRing,
      ]);
      expect(inventory.items, isEmpty);
    });

    test('più carte insieme → "Rivedi N carte": tutte pendingConfirm, in '
        'ordine, per Conferma carta "1 di N"', () async {
      await Future.wait([
        session.onRecognized(rec(DemoData.rhysticStudy)),
        session.onRecognized(rec(DemoData.smotheringTithe)),
        session.onRecognized(rec(DemoData.beastWithin)),
      ]);
      expect(session.pendingGroup, hasLength(3));
      expect(
        session.pendingTotal,
        Money.sum([
          DemoData.rhysticStudy.priceEur!,
          DemoData.smotheringTithe.priceEur!,
          DemoData.beastWithin.priceEur!,
        ]),
      );
      final ids = await session.reviewPendingGroup();
      expect(ids, hasLength(3));
      expect(session.pendingGroup, isEmpty);
      final items = [for (final id in ids) (await inventory.getItem(id))!];
      expect(items.map((i) => i.cardPrint), [
        DemoData.rhysticStudy,
        DemoData.smotheringTithe,
        DemoData.beastWithin,
      ]);
      expect(items.every((i) => i.status == ItemStatus.pendingConfirm), isTrue);
    });

    test('due copie insieme in Singola: una riga con quantità 2', () async {
      await session.onRecognized(rec(DemoData.solRing));
      await session.onRecognized(rec(DemoData.solRing));
      final ids = await session.reviewPendingGroup();
      expect(ids, hasLength(1));
      expect(inventory.items.single.quantity, 2);
    });

    test('dismissPending scarta tutto il gruppo', () async {
      await session.onRecognized(rec(DemoData.solRing));
      await session.onRecognized(rec(DemoData.shock));
      session.dismissPending();
      expect(session.pendingGroup, isEmpty);
      expect(await session.reviewPendingGroup(), isEmpty);
    });

    test('Conferma → riga toSell NM nella posizione di default', () async {
      await settings.setString(SettingsKeys.defaultLocationId, '2');
      await session.onRecognized(rec(DemoData.rhysticStudy, foil: true));
      expect(session.pending!.foil, isTrue);
      expect(session.pending!.price, const Money(5200));
      final item = await session.confirmPending();
      expect(session.pending, isNull);
      expect(session.lastAdded, DemoData.rhysticStudy);
      expect(item!.status, ItemStatus.toSell);
      expect(item.condition, Condition.defaultScanned);
      expect(item.foil, isTrue);
      expect(item.location, DemoData.binder2);
      expect(inventory.items, hasLength(1));
    });

    test(
      'Correggi → riga pendingConfirm da aprire in Conferma carta',
      () async {
        await session.onRecognized(rec(DemoData.lightningBoltIt));
        final id = await session.fixPending();
        final item = await inventory.getItem(id!);
        expect(item!.status, ItemStatus.pendingConfirm);
        expect(item.language, CardLanguage.it);
        expect(session.pending, isNull);
      },
    );

    test('il foil letto non vale per stampe senza versione foil', () async {
      await session.onRecognized(rec(DemoData.rhysticStudyJ22, foil: true));
      expect(session.pending!.foil, isFalse);
    });

    test('carta non risolta: messaggio, nessun risultato', () async {
      await session.onRecognized(
        RecognizedCard(
          reading: const OcrReading(title: 'Boh'),
          recognizedAt: DemoData.now,
        ),
      );
      expect(session.lastUnrecognized, isTrue);
      expect(session.pending, isNull);
      await session.onRecognized(rec(DemoData.solRing));
      expect(session.lastUnrecognized, isFalse);
    });

    test('cambiare modalità scarta il risultato in attesa', () async {
      await session.onRecognized(rec(DemoData.solRing));
      session.setMode(ScanMode.burst);
      expect(session.pending, isNull);
      session.dismissPending();
    });
  });

  group('Raffica', () {
    setUp(() => session.setMode(ScanMode.burst));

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
        mode: ScanMode.burst,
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
    });

    test('più carte inquadrate insieme: tutte aggiunte', () async {
      await Future.wait([
        for (final p in [
          DemoData.rhysticStudy,
          DemoData.smotheringTithe,
          DemoData.beastWithin,
        ])
          session.onRecognized(rec(p)),
      ]);
      expect(session.queue, hasLength(3));
      expect(inventory.items, hasLength(3));
    });

    test('le chiamate concorrenti restano in ordine di scansione', () async {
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
      await session.refreshQueue();
      expect(session.queueItemIds, [ids[2]]);
    });
  });

  group('Lotto', () {
    setUp(() => session.setMode(ScanMode.lot));

    test('ogni carta → bulk senza conferma, contatore e totale', () async {
      await session.onRecognized(rec(DemoData.shock));
      await session.onRecognized(rec(DemoData.grizzlyBears));
      expect(session.lot, hasLength(2));
      expect(
        session.lotTotal,
        Money.sum([DemoData.shock.priceEur!, DemoData.grizzlyBears.priceEur!]),
      );
      expect(inventory.items.every((i) => i.status == ItemStatus.bulk), isTrue);
      expect(session.pending, isNull);
      expect(session.queue, isEmpty);
    });

    test('più carte inquadrate insieme: tutte nel lotto', () async {
      await Future.wait([
        session.onRecognized(rec(DemoData.shock)),
        session.onRecognized(rec(DemoData.grizzlyBears)),
        session.onRecognized(rec(DemoData.lavaSpike)),
      ]);
      expect(session.lot.map((e) => e.cardPrint), [
        DemoData.shock,
        DemoData.grizzlyBears,
        DemoData.lavaSpike,
      ]);
      expect(inventory.items, hasLength(3));
    });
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
      mode: ScanMode.burst,
    );
    addTearDown(s.dispose);
    await s.onRecognized(rec(DemoData.solRing));
    expect(s.lastUnrecognized, isTrue);
    expect(s.queue, isEmpty);
    await s.onRecognized(rec(DemoData.shock));
    expect(s.queue.single.cardPrint, DemoData.shock);
    expect(s.lastUnrecognized, isFalse);
  });

  test('Rivedi N carte interrotto da un errore: le carte non salvate '
      'restano in ordine, quelle salvate entrano nella revisione '
      'successiva', () async {
    final failing = _FailOnceInventory(clock: () => DemoData.now, failAt: 2);
    final s = ScanSession(
      inventory: failing,
      prices: FakePriceService(clock: () => DemoData.now),
      settings: settings,
    );
    addTearDown(s.dispose);
    await s.onRecognized(rec(DemoData.rhysticStudy));
    await s.onRecognized(rec(DemoData.smotheringTithe));
    await s.onRecognized(rec(DemoData.beastWithin));
    await expectLater(s.reviewPendingGroup(), throwsStateError);
    expect(s.pendingGroup.map((p) => p.cardPrint), [
      DemoData.smotheringTithe,
      DemoData.beastWithin,
    ]);
    expect(failing.items.map((i) => i.cardPrint), [DemoData.rhysticStudy]);
    final ids = await s.reviewPendingGroup();
    expect(ids, hasLength(3));
    final items = [for (final id in ids) (await failing.getItem(id))!];
    expect(items.map((i) => i.cardPrint), [
      DemoData.rhysticStudy,
      DemoData.smotheringTithe,
      DemoData.beastWithin,
    ]);
  });

  test('Conferma/Correggi falliti: il risultato resta per riprovare', () async {
    final failing = _FailOnceInventory(clock: () => DemoData.now);
    final s = ScanSession(
      inventory: failing,
      prices: FakePriceService(clock: () => DemoData.now),
      settings: settings,
    );
    addTearDown(s.dispose);
    await s.onRecognized(rec(DemoData.rhysticStudy));
    await expectLater(s.confirmPending(), throwsStateError);
    expect(s.pending?.cardPrint, DemoData.rhysticStudy);
    final item = await s.confirmPending();
    expect(item!.status, ItemStatus.toSell);
    expect(s.pending, isNull);
  });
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

/// Fallisce una volta, alla [failAt]-esima `addItem` (la prima per
/// default).
class _FailOnceInventory extends FakeInventoryRepository {
  _FailOnceInventory({super.clock, this.failAt = 1}) : super(items: const []);

  final int failAt;
  int _calls = 0;

  @override
  Future<InventoryItem> addItem(InventoryItemDraft draft) {
    if (++_calls == failAt) throw StateError('db');
    return super.addItem(draft);
  }
}
