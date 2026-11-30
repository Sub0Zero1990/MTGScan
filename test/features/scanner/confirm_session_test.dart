import 'package:flutter_test/flutter_test.dart';
import 'package:mtg_scanner/core/contracts/contracts.dart';
import 'package:mtg_scanner/core/domain/domain.dart';
import 'package:mtg_scanner/features/inventory/application/quick_confirm_settings.dart';
import 'package:mtg_scanner/features/scanner/application/confirm_session.dart';

import '../../fakes/fakes.dart';

void main() {
  late FakeInventoryRepository inventory;
  late FakeSettingsStore settings;

  InventoryItem pending(int id, CardPrint p, {int minutesAgo = 0}) =>
      InventoryItem(
        id: id,
        cardPrint: p,
        language: p.lang,
        status: ItemStatus.pendingConfirm,
        addedAt: DemoData.now.subtract(Duration(minutes: minutesAgo)),
      );

  ConfirmSession session({List<int>? ids, int index = 0}) {
    final s = ConfirmSession(
      inventory: inventory,
      catalog: FakeCatalogRepository(),
      prices: FakePriceService(clock: () => DemoData.now),
      settings: settings,
      itemIds: ids,
      initialIndex: index,
    );
    addTearDown(s.dispose);
    return s;
  }

  setUp(() {
    inventory = FakeInventoryRepository(
      items: [
        pending(1, DemoData.rhysticStudy, minutesAgo: 1),
        pending(2, DemoData.solRing, minutesAgo: 3),
        pending(3, DemoData.shock, minutesAgo: 2),
        InventoryItem(
          id: 4,
          cardPrint: DemoData.rhysticStudy,
          language: CardLanguage.en,
          location: DemoData.binder2,
          page: 14,
          status: ItemStatus.toSell,
          addedAt: DemoData.now,
        ),
      ],
      locations: DemoData.locations,
      clock: () => DemoData.now,
    );
    settings = FakeSettingsStore();
  });

  test('senza id: tutte le pendingConfirm dalla più vecchia', () async {
    final s = session();
    await s.load();
    expect(s.total, 3);
    expect(s.item!.id, 2);
    expect(s.position, 1);
  });

  test('con id e indice iniziale ("3 di 14")', () async {
    final s = session(ids: [1, 2, 3], index: 2);
    await s.load();
    expect(s.item!.id, 3);
    expect(s.position, 3);
    expect(s.total, 3);
  });

  test('stampe candidate: quella della riga per prima, poi le altre', () async {
    final s = session(ids: [1]);
    await s.load();
    expect(s.prints.map((p) => p.setCode), ['wot', 'j22', 'pcy']);
    expect(s.price, const Money(3850));
    expect(s.conditionEstimated, isTrue);
    expect(s.draft!.outcome, ItemStatus.toSell);
  });

  test('Conferma → updateItem con le scelte e stato toKeep', () async {
    final s = session(ids: [2, 3]);
    await s.load();
    s
      ..setLanguage(CardLanguage.it)
      ..setFoil(foil: true)
      ..setCondition(Condition.excellent)
      ..setLocation(DemoData.binder1, page: 3)
      ..setOutcome(ItemStatus.toKeep);
    expect(s.conditionEstimated, isFalse);
    final saved = await s.confirm();
    expect(saved!.id, 2);
    expect(saved.status, ItemStatus.toKeep);
    expect(saved.language, CardLanguage.it);
    expect(saved.foil, isTrue);
    expect(saved.condition, Condition.excellent);
    expect(saved.location, DemoData.binder1);
    expect(saved.page, 3);
    expect(s.item!.id, 3);
    expect(s.position, 2);
    expect(s.confirmedCount, 1);
  });

  test('conferma rapida Da tenere nelle Impostazioni: scelta iniziale Da '
      'tenere; Lotto bulk resta una scelta della schermata', () async {
    await QuickConfirmSettings(settings).save(ItemStatus.toKeep);
    final s = session(ids: [2, 3, 4]);
    await s.load();
    expect(s.draft!.outcome, ItemStatus.toKeep);
    final saved = await s.confirm();
    expect(saved!.status, ItemStatus.toKeep);
    expect(s.draft!.outcome, ItemStatus.toKeep);
    s.setOutcome(ItemStatus.bulk);
    expect((await s.confirm())!.status, ItemStatus.bulk);
    // Una riga già confermata tiene il suo stato.
    expect(s.draft!.outcome, ItemStatus.toSell);
    s.setOutcome(ItemStatus.pendingConfirm); // non è una scelta
    expect(s.draft!.outcome, ItemStatus.toSell);
  });

  test(
    'vecchia destinazione dello scanner ignorata: default Da vendere',
    () async {
      await settings.setString('scanner.destination', 'bulk');
      final s = session(ids: [2]);
      await s.load();
      expect(s.draft!.outcome, ItemStatus.toSell);
    },
  );

  test('Conferma fa merge con una riga identica già presente', () async {
    final s = session(ids: [1]);
    await s.load();
    s.setLocation(DemoData.binder2, page: 14);
    final saved = await s.confirm();
    // La riga confermata sopravvive e assorbe la toSell identica (id 4).
    expect(saved!.id, 1);
    expect(saved.quantity, 2);
    expect(await inventory.getItem(4), isNull);
    expect(s.finished, isTrue);
  });

  test('Salta lascia la riga pendingConfirm', () async {
    final s = session(ids: [1, 2]);
    await s.load();
    await s.skip();
    expect((await inventory.getItem(1))!.status, ItemStatus.pendingConfirm);
    expect(s.item!.id, 2);
    await s.skip();
    expect(s.finished, isTrue);
    expect(s.skippedCount, 2);
  });

  test('righe sparite vengono saltate; nessuna riga → finito', () async {
    final s = session(ids: [99, 3]);
    await s.load();
    expect(s.item!.id, 3);
    final empty = session(ids: [98]);
    await empty.load();
    expect(empty.finished, isTrue);
  });

  test('cambio stampa: il foil resta solo se la stampa lo prevede', () async {
    final s = session(ids: [1]);
    await s.load();
    s.setFoil(foil: true);
    s.selectPrint(DemoData.rhysticStudyJ22);
    expect(s.draft!.cardPrint, DemoData.rhysticStudyJ22);
    expect(s.draft!.foil, isFalse);
    await pumpEventQueue();
    expect(s.price, const Money(3290));
    // Una stampa scelta da "Altre" si aggiunge alle candidate.
    s.selectPrint(DemoData.solRing);
    expect(s.prints.last, DemoData.solRing);
  });

  test(
    'posizione di default dalle impostazioni se la riga non ne ha',
    () async {
      await settings.setString(SettingsKeys.defaultLocationId, '3');
      final s = session(ids: [1]);
      await s.load();
      expect(s.draft!.location, DemoData.blueBox);
      final saved = await s.confirm();
      expect(saved!.location, DemoData.blueBox);
    },
  );

  test('la pagina si azzera cambiando posizione senza pagina', () async {
    final s = session(ids: [1]);
    await s.load();
    s.setLocation(DemoData.binder1, page: 7);
    expect(s.draft!.page, 7);
    s.setLocation(DemoData.blueBox);
    expect(s.draft!.page, isNull);
  });

  test('riga eliminata mentre era aperta: Conferma passa oltre', () async {
    final s = session(ids: [1, 2]);
    await s.load();
    await inventory.deleteItem(1);
    expect(await s.confirm(), isNull);
    expect(s.item!.id, 2);
    expect(s.saving, isFalse);
  });

  test('errore dell\'inventario nel caricamento: errore e Riprova', () async {
    final failing = _FailingInventory(
      items: inventory.items,
      locations: DemoData.locations,
      clock: () => DemoData.now,
    );
    final s = ConfirmSession(
      inventory: failing,
      catalog: FakeCatalogRepository(),
      prices: FakePriceService(clock: () => DemoData.now),
      settings: settings,
      itemIds: const [1, 2],
    );
    addTearDown(s.dispose);
    failing.failGetItem = true;
    await s.load();
    expect(s.loading, isFalse);
    expect(s.loadFailed, isTrue);
    expect(s.finished, isFalse);
    failing.failGetItem = false;
    await s.retry();
    expect(s.loadFailed, isFalse);
    expect(s.item?.id, 1);
  });

  test('errore dopo un salvataggio riuscito: la carta resta salvata', () async {
    final failing = _FailingInventory(
      items: inventory.items,
      locations: DemoData.locations,
      clock: () => DemoData.now,
    );
    final s = ConfirmSession(
      inventory: failing,
      catalog: FakeCatalogRepository(),
      prices: FakePriceService(clock: () => DemoData.now),
      settings: settings,
      itemIds: const [1, 2],
    );
    addTearDown(s.dispose);
    await s.load();
    failing.failGetItem = true;
    final saved = await s.confirm();
    expect(saved!.status, ItemStatus.toSell);
    expect(s.confirmedCount, 1);
    expect(s.loadFailed, isTrue);
    expect(s.saving, isFalse);
    failing.failGetItem = false;
    await s.retry();
    expect(s.item?.id, 2);
    expect(s.position, 2);
  });
}

class _FailingInventory extends FakeInventoryRepository {
  _FailingInventory({super.items, super.locations, super.clock});

  bool failGetItem = false;

  @override
  Future<InventoryItem?> getItem(int id) async {
    if (failGetItem) throw StateError('db');
    return super.getItem(id);
  }
}
