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
    test(
      'mostra il risultato con prezzo e ignora le carte successive',
      () async {
        await session.onRecognized(rec(DemoData.rhysticStudy));
        final p = session.pending!;
        expect(p.cardPrint, DemoData.rhysticStudy);
        expect(p.price, const Money(3850));
        expect(p.language, CardLanguage.en);
        expect(p.foil, isFalse);
        expect(p.condition, Condition.nearMint);
        await session.onRecognized(rec(DemoData.solRing));
        expect(session.pending!.cardPrint, DemoData.rhysticStudy);
        expect(inventory.items, isEmpty);
      },
    );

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

class _FailOnceInventory extends FakeInventoryRepository {
  _FailOnceInventory({super.clock}) : super(items: const []);

  bool _failed = false;

  @override
  Future<InventoryItem> addItem(InventoryItemDraft draft) {
    if (!_failed) {
      _failed = true;
      throw StateError('db');
    }
    return super.addItem(draft);
  }
}
