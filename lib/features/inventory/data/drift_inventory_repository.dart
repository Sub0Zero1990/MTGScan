import 'dart:convert';

import 'package:drift/drift.dart';

import '../../../core/contracts/contracts.dart';
import '../../../core/db/app_database.dart';
import '../../../core/domain/domain.dart';
import '../../../core/utils/text.dart';

/// [InventoryRepository] reale sulle tabelle `inventory_items` e
/// `storage_locations`.
///
/// Riproduce la semantica di `FakeInventoryRepository` (vedi
/// `test/core/fakes/fakes_behaviour_test.dart` e ARCHITECTURE.md §4.1):
/// - merge per [InventoryItemDraft.mergeKey] in [addItem];
/// - merge anche in [updateItem]/[setStatus]: la riga modificata sopravvive
///   (stesso id, quantità sommata), l'altra viene eliminata **dopo** aver
///   spostato i suoi `listings` e `sale_events` sulla sopravvissuta (il
///   CASCADE altrimenti cancellerebbe gli annunci), tutto in transazione;
/// - stream reattivi (Drift `watch()`): emettono subito e a ogni modifica di
///   righe **o posizioni** (rinomina di un binder).
class DriftInventoryRepository implements InventoryRepository {
  DriftInventoryRepository(this._db, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final AppDatabase _db;
  final DateTime Function() _clock;

  /// Cache delle stampe decodificate da `print_json` (stesso JSON → stessa
  /// stampa), per non ridecodificare tutto a ogni emissione degli stream.
  final _printCache = <String, CardPrint>{};
  static const _printCacheSize = 2048;

  $InventoryItemsTable get _items => _db.inventoryItems;
  $StorageLocationsTable get _locations => _db.storageLocations;

  // ---------------------------------------------------------------- Lettura

  JoinedSelectStatement<HasResultSet, dynamic> _joined({
    Expression<bool>? where,
  }) {
    final q = _db.select(_items).join([
      leftOuterJoin(_locations, _locations.id.equalsExp(_items.locationId)),
    ]);
    if (where != null) q.where(where);
    return q;
  }

  CardPrint _print(String json) {
    final cached = _printCache.remove(json);
    if (cached != null) {
      _printCache[json] = cached;
      return cached;
    }
    final decoded = CardPrint.fromJson(
      (jsonDecode(json) as Map<String, Object?>).cast<String, dynamic>(),
    );
    _printCache[json] = decoded;
    if (_printCache.length > _printCacheSize) {
      _printCache.remove(_printCache.keys.first);
    }
    return decoded;
  }

  static StorageLocation _location(StorageLocationRow r) => StorageLocation(
    id: r.id,
    name: r.name,
    kind: r.kind,
    sortOrder: r.sortOrder,
  );

  InventoryItem _item(TypedResult r) {
    final row = r.readTable(_items);
    final loc = r.readTableOrNull(_locations);
    return InventoryItem(
      id: row.id,
      cardPrint: _print(row.printJson),
      language: row.language,
      foil: row.foil,
      condition: row.condition,
      location: loc == null ? null : _location(loc),
      page: row.page,
      quantity: row.quantity,
      status: row.status,
      askingPrice: row.askingPrice,
      sellOn: row.sellOn,
      deckId: row.deckId,
      notes: row.notes,
      addedAt: row.addedAt,
    );
  }

  Expression<bool> _sqlFilter(InventoryFilter filter) {
    Expression<bool> e = _items.status.isInValues(filter.effectiveStatuses);
    if (filter.locationId != null) {
      e = e & _items.locationId.equals(filter.locationId!);
    }
    if (filter.deckId != null) e = e & _items.deckId.equals(filter.deckId!);
    return e;
  }

  /// Filtro testuale (in Dart: accenti e punteggiatura come il fake) e
  /// ordinamento per `addedAt` decrescente (a parità, id decrescente).
  static List<InventoryItem> _finish(
    List<InventoryItem> items,
    InventoryFilter filter,
  ) {
    final q = normalizeCardName(filter.query);
    final out = q.isEmpty
        ? items
        : items.where((i) => _haystack(i).contains(q)).toList();
    return out..sort((a, b) {
      final byDate = b.addedAt.compareTo(a.addedAt);
      return byDate != 0 ? byDate : b.id.compareTo(a.id);
    });
  }

  /// Testo su cui cercare: nome oracle e stampato, set (codice e nome),
  /// posizione. Normalizzato (minuscolo, senza accenti) come la query.
  static String _haystack(InventoryItem i) => normalizeCardName(
    '${i.cardPrint.oracleName} ${i.cardPrint.printedName ?? ''} '
    '${i.cardPrint.setCode} ${i.cardPrint.setName} '
    '${i.location?.name ?? ''}',
  );

  @override
  Stream<List<InventoryItem>> watchItems([
    InventoryFilter filter = InventoryFilter.all,
  ]) =>
      _joined(where: _sqlFilter(filter))
          .watch()
          .map((rows) => _finish(rows.map(_item).toList(), filter));

  @override
  Future<List<InventoryItem>> getItems([
    InventoryFilter filter = InventoryFilter.all,
  ]) async => _finish(
    (await _joined(where: _sqlFilter(filter)).get()).map(_item).toList(),
    filter,
  );

  @override
  Stream<InventoryItem?> watchItem(int id) =>
      _joined(where: _items.id.equals(id))
          .watchSingleOrNull()
          .map((r) => r == null ? null : _item(r));

  @override
  Future<InventoryItem?> getItem(int id) async {
    final r = await _joined(where: _items.id.equals(id)).getSingleOrNull();
    return r == null ? null : _item(r);
  }

  // -------------------------------------------------------------- Scrittura

  /// Id di posizione valido (esistente) o `null`: come il fake, una
  /// posizione sconosciuta non viene associata alla riga.
  Future<int?> _validLocationId(int? id) async {
    if (id == null) return null;
    final row = await (_db.select(
      _locations,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    return row?.id;
  }

  /// Righe con la stessa stampa (indice `idx_inventory_scryfall`), tra cui
  /// cercare quella con la stessa chiave di merge.
  Future<List<InventoryItem>> _sameprint(String scryfallId) async =>
      (await _joined(
        where: _items.scryfallId.equals(scryfallId),
      ).get()).map(_item).toList();

  /// Una riga ha sempre almeno una copia: quantità ≤ 0 sono un errore del
  /// chiamante (per togliere copie c'è [adjustQuantity]) e renderebbero il
  /// backup non reimportabile.
  static void _checkQuantity(int quantity) {
    if (quantity < 1) {
      throw ArgumentError.value(quantity, 'quantity', 'deve essere almeno 1');
    }
  }

  @override
  Future<InventoryItem> addItem(InventoryItemDraft draft) =>
      _db.transaction(() async {
        _checkQuantity(draft.quantity);
        final locationId = await _validLocationId(draft.locationId);
        final normalized = draft.copyWith(locationId: locationId);
        final existing = (await _sameprint(draft.cardPrint.scryfallId))
            .where((i) => i.mergeKey == normalized.mergeKey)
            .firstOrNull;
        final now = _clock();
        if (existing != null) {
          await (_db.update(
            _items,
          )..where((t) => t.id.equals(existing.id))).write(
            InventoryItemsCompanion(
              quantity: Value(existing.quantity + draft.quantity),
              updatedAt: Value(now),
            ),
          );
          return (await getItem(existing.id))!;
        }
        final id = await _db
            .into(_items)
            .insert(
              InventoryItemsCompanion.insert(
                scryfallId: draft.cardPrint.scryfallId,
                cardName: draft.cardPrint.oracleName,
                printJson: jsonEncode(draft.cardPrint.toJson()),
                language: draft.language,
                foil: Value(draft.foil),
                condition: draft.condition,
                locationId: Value(locationId),
                page: Value(draft.page),
                quantity: Value(draft.quantity),
                status: draft.status,
                askingPrice: Value(draft.askingPrice),
                sellOn: Value(draft.sellOn),
                deckId: Value(draft.deckId),
                notes: Value(draft.notes),
                addedAt: draft.addedAt ?? now,
                updatedAt: now,
              ),
            );
        return (await getItem(id))!;
      });

  @override
  Future<List<InventoryItem>> addItems(List<InventoryItemDraft> drafts) =>
      _db.transaction(() async {
        final out = <InventoryItem>[];
        for (final d in drafts) {
          out.add(await addItem(d));
        }
        return out;
      });

  @override
  Future<InventoryItem> updateItem(InventoryItem item) =>
      _db.transaction(() async {
        _checkQuantity(item.quantity);
        final current = await getItem(item.id);
        if (current == null) {
          throw StateError("Riga d'inventario ${item.id} inesistente");
        }
        final locationId = await _validLocationId(item.location?.id);
        final key = inventoryMergeKey(
          scryfallId: item.cardPrint.scryfallId,
          language: item.language,
          foil: item.foil,
          condition: item.condition,
          locationId: locationId,
          page: item.page,
          status: item.status,
          deckId: item.deckId,
        );
        final other = (await _sameprint(item.cardPrint.scryfallId))
            .where((i) => i.id != item.id && i.mergeKey == key)
            .firstOrNull;

        var quantity = item.quantity;
        if (other != null) {
          quantity += other.quantity;
          // Prima di eliminare la riga assorbita, i suoi annunci e le sue
          // vendite passano alla sopravvissuta (listings è in CASCADE).
          await (_db.update(_db.listings)
                ..where((t) => t.inventoryItemId.equals(other.id)))
              .write(ListingsCompanion(inventoryItemId: Value(item.id)));
          await (_db.update(_db.saleEvents)
                ..where((t) => t.inventoryItemId.equals(other.id)))
              .write(SaleEventsCompanion(inventoryItemId: Value(item.id)));
          await (_db.delete(_items)..where((t) => t.id.equals(other.id))).go();
        }
        await (_db.update(_items)..where((t) => t.id.equals(item.id))).write(
          InventoryItemsCompanion(
            scryfallId: Value(item.cardPrint.scryfallId),
            cardName: Value(item.cardPrint.oracleName),
            printJson: Value(jsonEncode(item.cardPrint.toJson())),
            language: Value(item.language),
            foil: Value(item.foil),
            condition: Value(item.condition),
            locationId: Value(locationId),
            page: Value(item.page),
            quantity: Value(quantity),
            status: Value(item.status),
            askingPrice: Value(item.askingPrice),
            sellOn: Value(item.sellOn),
            deckId: Value(item.deckId),
            notes: Value(item.notes),
            addedAt: Value(item.addedAt),
            updatedAt: Value(_clock()),
          ),
        );
        return (await getItem(item.id))!;
      });

  @override
  Future<InventoryItem?> setStatus(int id, ItemStatus status) =>
      // Lettura e scrittura nella stessa transazione: altrimenti un
      // `adjustQuantity` concorrente tra le due verrebbe sovrascritto con la
      // quantità letta prima (aggiornamento perso).
      _db.transaction(() async {
        final item = await getItem(id);
        if (item == null) return null;
        return updateItem(item.copyWith(status: status));
      });

  @override
  Future<void> adjustQuantity(int id, int delta) => _db.transaction(() async {
    final row = await (_db.select(
      _items,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    if (row == null) return;
    final q = row.quantity + delta;
    if (q <= 0) {
      await deleteItem(id);
    } else {
      await (_db.update(_items)..where((t) => t.id.equals(id))).write(
        InventoryItemsCompanion(quantity: Value(q), updatedAt: Value(_clock())),
      );
    }
  });

  @override
  Future<void> deleteItem(int id) async {
    await (_db.delete(_items)..where((t) => t.id.equals(id))).go();
  }

  // ------------------------------------------------------------ Statistiche

  @override
  Stream<InventoryStats> watchStats() {
    final qty = _items.quantity.sum();
    final rows = _items.id.count();
    final q = _db.selectOnly(_items)
      ..addColumns([_items.status, qty, rows])
      ..groupBy([_items.status]);
    return q.watch().map((result) {
      final byStatus = <ItemStatus, int>{};
      var distinct = 0;
      for (final r in result) {
        final status = r.readWithConverter<ItemStatus?, String>(_items.status)!;
        byStatus[status] = r.read(qty) ?? 0;
        if (ItemStatus.owned.contains(status)) distinct += r.read(rows) ?? 0;
      }
      return InventoryStats(
        quantityByStatus: byStatus,
        distinctItems: distinct,
      );
    });
  }

  @override
  Future<Map<String, int>> ownedCountsByName({
    Set<ItemStatus>? statuses,
  }) async {
    final allowed = statuses ?? ItemStatus.owned;
    final q = _db.selectOnly(_items)
      ..addColumns([_items.cardName, _items.quantity])
      ..where(_items.status.isInValues(allowed));
    final out = <String, int>{};
    for (final r in await q.get()) {
      final key = cardNameKey(r.read(_items.cardName)!);
      out[key] = (out[key] ?? 0) + r.read(_items.quantity)!;
    }
    return out;
  }

  // -------------------------------------------------------------- Posizioni

  SimpleSelectStatement<$StorageLocationsTable, StorageLocationRow>
  get _orderedLocations => _db.select(_locations)
    ..orderBy([
      (t) => OrderingTerm(expression: t.sortOrder),
      (t) => OrderingTerm(expression: t.id),
    ]);

  @override
  Stream<List<StorageLocation>> watchLocations() =>
      _orderedLocations.watch().map((rows) => rows.map(_location).toList());

  @override
  Future<List<StorageLocation>> getLocations() async =>
      (await _orderedLocations.get()).map(_location).toList();

  @override
  Future<StorageLocation> addLocation(
    String name, {
    StorageLocationKind kind = StorageLocationKind.binder,
  }) => _db.transaction(() async {
    final count = await _locations.count().getSingle();
    final id = await _db
        .into(_locations)
        .insert(
          StorageLocationsCompanion.insert(
            name: name.trim(),
            kind: kind,
            sortOrder: Value(count),
            createdAt: _clock(),
          ),
        );
    return StorageLocation(
      id: id,
      name: name.trim(),
      kind: kind,
      sortOrder: count,
    );
  });

  @override
  Future<void> updateLocation(StorageLocation location) async {
    await (_db.update(
      _locations,
    )..where((t) => t.id.equals(location.id))).write(
      StorageLocationsCompanion(
        name: Value(location.name.trim()),
        kind: Value(location.kind),
        sortOrder: Value(location.sortOrder),
      ),
    );
  }

  @override
  Future<void> deleteLocation(int id) => _db.transaction(() async {
    // Come il fake: le righe restano senza posizione **e** senza pagina
    // (la FK in SET NULL azzererebbe solo `location_id`).
    await (_db.update(_items)..where((t) => t.locationId.equals(id))).write(
      const InventoryItemsCompanion(locationId: Value(null), page: Value(null)),
    );
    await (_db.delete(_locations)..where((t) => t.id.equals(id))).go();
  });
}
