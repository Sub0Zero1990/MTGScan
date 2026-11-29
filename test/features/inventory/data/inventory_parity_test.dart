import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:mtg_scanner/core/contracts/contracts.dart';
import 'package:mtg_scanner/core/db/app_database.dart';
import 'package:mtg_scanner/core/domain/domain.dart';
import 'package:mtg_scanner/features/inventory/data/drift_inventory_repository.dart';

import '../../../fakes/fakes.dart';

/// Parità tra `DriftInventoryRepository` e `FakeInventoryRepository` (la
/// specifica eseguibile): la stessa sequenza di operazioni sui dati demo
/// deve dare gli stessi risultati (righe, id, statistiche, conteggi).
void main() {
  late AppDatabase db;
  late DriftInventoryRepository drift;
  late FakeInventoryRepository fake;

  setUp(() async {
    db = createTestDatabase();
    drift = DriftInventoryRepository(db, clock: () => DemoData.now);
    fake = FakeInventoryRepository.empty(clock: () => DemoData.now);
    for (final d in DemoData.decks) {
      await db
          .into(db.decks)
          .insert(
            DecksCompanion.insert(
              id: Value(d.id),
              name: d.name,
              format: d.format,
              source: d.source,
              createdAt: d.createdAt,
              updatedAt: d.updatedAt,
            ),
          );
    }
    for (final repo in <InventoryRepository>[drift, fake]) {
      for (final l in DemoData.locations) {
        await repo.addLocation(l.name, kind: l.kind);
      }
      for (final i in DemoData.inventory) {
        await repo.addItem(
          InventoryItemDraft(
            cardPrint: i.cardPrint,
            language: i.language,
            condition: i.condition,
            locationId: i.location?.id,
            page: i.page,
            quantity: i.quantity,
            status: i.status,
            deckId: i.deckId,
            addedAt: i.addedAt,
          ),
        );
      }
    }
  });
  tearDown(() => db.close());

  const filters = [
    InventoryFilter.all,
    InventoryFilter(statuses: {...ItemStatus.values}),
    InventoryFilter(statuses: {ItemStatus.toSell}),
    InventoryFilter(statuses: {ItemStatus.sold}),
    InventoryFilter(query: 'fulmine'),
    InventoryFilter(query: 'BINDER'),
    InventoryFilter(query: 'goblin'),
    InventoryFilter(query: 'cmm'),
    InventoryFilter(query: 'scatola', statuses: {ItemStatus.bulk}),
    InventoryFilter(locationId: 3),
    InventoryFilter(deckId: DemoData.atraxaDeckId),
  ];

  // Nota: a parità di `addedAt` il fake lascia l'ordine d'inserimento, il
  // reale ordina per id decrescente; qui le date sono tutte diverse.
  Future<void> expectSame(String step) async {
    for (final f in filters) {
      final a = await drift.getItems(f);
      final b = await fake.getItems(f);
      expect(
        a.map((i) => i.id).toList(),
        b.map((i) => i.id).toList(),
        reason: '$step: ordine/insieme diverso per $f',
      );
      expect(a.toSet(), b.toSet(), reason: '$step: righe diverse per $f');
    }
    final sa = await drift.watchStats().first;
    final sb = await fake.watchStats().first;
    expect(sa.quantityByStatus, sb.quantityByStatus, reason: step);
    expect(sa.distinctItems, sb.distinctItems, reason: step);
    expect(await drift.ownedCountsByName(), await fake.ownedCountsByName());
    expect(
      await drift.ownedCountsByName(statuses: {ItemStatus.inDeck}),
      await fake.ownedCountsByName(statuses: {ItemStatus.inDeck}),
    );
    expect(await drift.getLocations(), await fake.getLocations());
  }

  test('stessi risultati del fake dopo una sequenza di operazioni', () async {
    await expectSame('seed');

    Future<void> both(Future<void> Function(InventoryRepository r) op) async {
      await op(drift);
      await op(fake);
    }

    // Conferma carta: pendingConfirm → toSell (nessuna riga uguale).
    await both((r) => r.setStatus(13, ItemStatus.toSell));
    await expectSame('setStatus');
    // Una seconda Counterspell pending, poi confermata: merge.
    await both(
      (r) => r.addItem(
        InventoryItemDraft(
          cardPrint: DemoData.counterspell,
          language: DemoData.counterspell.lang,
          status: ItemStatus.pendingConfirm,
          addedAt: DemoData.now.add(const Duration(minutes: 1)),
        ),
      ),
    );
    await both((r) async {
      final p = (await r.getItems(
        const InventoryFilter(statuses: {ItemStatus.pendingConfirm}),
      )).firstWhere((i) => i.cardPrint == DemoData.counterspell);
      await r.updateItem(p.copyWith(status: ItemStatus.toSell));
    });
    await expectSame('merge in updateItem');
    // Vendita parziale.
    await both((r) => r.adjustQuantity(4, -1));
    await both(
      (r) => r.addItem(
        InventoryItemDraft(
          cardPrint: DemoData.lightningBoltIt,
          language: DemoData.lightningBoltIt.lang,
          status: ItemStatus.sold,
          locationId: 3,
          addedAt: DemoData.now.add(const Duration(minutes: 2)),
        ),
      ),
    );
    await expectSame('vendita parziale');
    // Copia spostata in un mazzo, poi tolta: quantità a 0 elimina.
    await both((r) => r.adjustQuantity(7, -1));
    await expectSame('adjustQuantity a 0');
    // Rinomina ed eliminazione di una posizione.
    await both(
      (r) => r.updateLocation(DemoData.binder2.copyWith(name: 'Binder rosso')),
    );
    await expectSame('updateLocation');
    await both((r) => r.deleteLocation(DemoData.binder1.id));
    await expectSame('deleteLocation');
    await both((r) => r.deleteItem(1));
    await expectSame('deleteItem');
  });
}
