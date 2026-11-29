import 'dart:convert';

import 'package:collection/collection.dart';

import '../contracts/contracts.dart';
import '../domain/domain.dart';
import '../utils/streams.dart';
import '../utils/text.dart';
import 'demo_data.dart';

/// Inventario in memoria con merge, stream reattivi e statistiche.
class FakeInventoryRepository implements InventoryRepository {
  FakeInventoryRepository({
    List<InventoryItem>? items,
    List<StorageLocation>? locations,
    DateTime Function()? clock,
  }) : _items = ValueStore(List.of(items ?? DemoData.inventory)),
       _locations = ValueStore(List.of(locations ?? DemoData.locations)),
       _clock = clock ?? DateTime.now {
    _nextId = _items.value.fold(0, (m, i) => i.id > m ? i.id : m) + 1;
    _nextLocationId =
        _locations.value.fold(0, (m, l) => l.id > m ? l.id : m) + 1;
  }

  /// Inventario vuoto (utile nei test).
  factory FakeInventoryRepository.empty({DateTime Function()? clock}) =>
      FakeInventoryRepository(
        items: const [],
        locations: const [],
        clock: clock,
      );

  final ValueStore<List<InventoryItem>> _items;
  final ValueStore<List<StorageLocation>> _locations;
  final DateTime Function() _clock;
  late int _nextId;
  late int _nextLocationId;

  /// Snapshot sincrono (per i test).
  List<InventoryItem> get items => List.unmodifiable(_items.value);

  List<InventoryItem> _filter(List<InventoryItem> all, InventoryFilter filter) {
    final statuses = filter.effectiveStatuses;
    final q = normalizeCardName(filter.query);
    final out = all.where((i) {
      if (!statuses.contains(i.status)) return false;
      if (filter.locationId != null && i.location?.id != filter.locationId) {
        return false;
      }
      if (filter.deckId != null && i.deckId != filter.deckId) return false;
      if (q.isEmpty) return true;
      final haystack = normalizeCardName(
        '${i.cardPrint.oracleName} ${i.cardPrint.printedName ?? ''} '
        '${i.cardPrint.setCode} ${i.cardPrint.setName} '
        '${i.location?.name ?? ''}',
      );
      return haystack.contains(q);
    }).toList()..sort((a, b) => b.addedAt.compareTo(a.addedAt));
    return out;
  }

  @override
  Stream<List<InventoryItem>> watchItems([
    InventoryFilter filter = InventoryFilter.all,
  ]) => _items.watch().map((all) => _filter(all, filter));

  @override
  Future<List<InventoryItem>> getItems([
    InventoryFilter filter = InventoryFilter.all,
  ]) async => _filter(_items.value, filter);

  @override
  Stream<InventoryItem?> watchItem(int id) =>
      _items.watch().map((all) => all.firstWhereOrNull((i) => i.id == id));

  @override
  Future<InventoryItem?> getItem(int id) async =>
      _items.value.firstWhereOrNull((i) => i.id == id);

  StorageLocation? _location(int? id) =>
      id == null ? null : _locations.value.firstWhereOrNull((l) => l.id == id);

  @override
  Future<InventoryItem> addItem(InventoryItemDraft draft) async {
    final existing = _items.value.firstWhereOrNull(
      (i) => i.mergeKey == draft.mergeKey,
    );
    if (existing != null) {
      final merged = existing.copyWith(
        quantity: existing.quantity + draft.quantity,
      );
      _replace(merged);
      return merged;
    }
    final item = InventoryItem(
      id: _nextId++,
      cardPrint: draft.cardPrint,
      language: draft.language,
      foil: draft.foil,
      condition: draft.condition,
      location: _location(draft.locationId),
      page: draft.page,
      quantity: draft.quantity,
      status: draft.status,
      askingPrice: draft.askingPrice,
      sellOn: draft.sellOn,
      deckId: draft.deckId,
      notes: draft.notes,
      addedAt: draft.addedAt ?? _clock(),
    );
    _items.value = [..._items.value, item];
    return item;
  }

  @override
  Future<List<InventoryItem>> addItems(List<InventoryItemDraft> drafts) async {
    final out = <InventoryItem>[];
    for (final d in drafts) {
      out.add(await addItem(d));
    }
    return out;
  }

  void _replace(InventoryItem item) {
    _items.value = [
      for (final i in _items.value)
        if (i.id == item.id) item else i,
    ];
  }

  @override
  Future<InventoryItem> updateItem(InventoryItem item) async {
    if (!_items.value.any((i) => i.id == item.id)) {
      throw StateError('Riga d\'inventario ${item.id} inesistente');
    }
    final normalized = item.copyWith(
      location: _location(item.location?.id) ?? item.location,
    );
    final other = _items.value.firstWhereOrNull(
      (i) => i.id != item.id && i.mergeKey == normalized.mergeKey,
    );
    final survivor = other == null
        ? normalized
        : normalized.copyWith(quantity: normalized.quantity + other.quantity);
    _items.value = [
      for (final i in _items.value)
        if (i.id == item.id) survivor else if (i.id != other?.id) i,
    ];
    return survivor;
  }

  @override
  Future<InventoryItem?> setStatus(int id, ItemStatus status) async {
    final item = await getItem(id);
    if (item == null) return null;
    return updateItem(item.copyWith(status: status));
  }

  @override
  Future<void> adjustQuantity(int id, int delta) async {
    final item = await getItem(id);
    if (item == null) return;
    final q = item.quantity + delta;
    if (q <= 0) {
      await deleteItem(id);
    } else {
      _replace(item.copyWith(quantity: q));
    }
  }

  @override
  Future<void> deleteItem(int id) async {
    _items.value = _items.value.where((i) => i.id != id).toList();
  }

  static InventoryStats _stats(List<InventoryItem> all) {
    final byStatus = <ItemStatus, int>{};
    var distinct = 0;
    for (final i in all) {
      byStatus[i.status] = (byStatus[i.status] ?? 0) + i.quantity;
      if (ItemStatus.owned.contains(i.status)) distinct++;
    }
    return InventoryStats(quantityByStatus: byStatus, distinctItems: distinct);
  }

  @override
  Stream<InventoryStats> watchStats() => _items.watch().map(_stats);

  @override
  Future<Map<String, int>> ownedCountsByName({
    Set<ItemStatus>? statuses,
  }) async {
    final allowed = statuses ?? ItemStatus.owned;
    final out = <String, int>{};
    for (final i in _items.value.where((i) => allowed.contains(i.status))) {
      final key = cardNameKey(i.cardPrint.oracleName);
      out[key] = (out[key] ?? 0) + i.quantity;
    }
    return out;
  }

  @override
  Stream<List<StorageLocation>> watchLocations() => _locations.watch();

  @override
  Future<List<StorageLocation>> getLocations() async => _locations.value;

  @override
  Future<StorageLocation> addLocation(
    String name, {
    StorageLocationKind kind = StorageLocationKind.binder,
  }) async {
    final loc = StorageLocation(
      id: _nextLocationId++,
      name: name,
      kind: kind,
      sortOrder: _locations.value.length,
    );
    _locations.value = [..._locations.value, loc];
    return loc;
  }

  @override
  Future<void> updateLocation(StorageLocation location) async {
    _locations.value = [
      for (final l in _locations.value)
        if (l.id == location.id) location else l,
    ];
    _items.value = [
      for (final i in _items.value)
        if (i.location?.id == location.id)
          i.copyWith(location: location)
        else
          i,
    ];
  }

  @override
  Future<void> deleteLocation(int id) async {
    _locations.value = _locations.value.where((l) => l.id != id).toList();
    _items.value = [
      for (final i in _items.value)
        if (i.location?.id == id) i.copyWith(location: null, page: null) else i,
    ];
  }
}

/// Backup finto: serializza l'inventario del fake.
class FakeBackupService implements BackupService {
  FakeBackupService(this._inventory);

  final InventoryRepository _inventory;

  @override
  Future<String> exportJson() async {
    final items = await _inventory.getItems(
      const InventoryFilter(statuses: {...ItemStatus.values}),
    );
    final locations = await _inventory.getLocations();
    return jsonEncode({
      'schemaVersion': 1,
      'exportedAt': DateTime.now().toIso8601String(),
      'locations': locations.map((l) => l.toJson()).toList(),
      'inventory': items.map((i) => i.toJson()).toList(),
    });
  }

  @override
  Future<void> importJson(String json) async {
    final Object? decoded;
    try {
      decoded = jsonDecode(json);
    } on FormatException {
      throw const FormatException('Backup non valido');
    }
    if (decoded is! Map<String, Object?> ||
        decoded['inventory'] is! List ||
        decoded['locations'] is! List) {
      throw const FormatException('Backup non valido');
    }
    final List<InventoryItem> items;
    final List<StorageLocation> locations;
    try {
      items = [
        for (final j in decoded['inventory']! as List<Object?>)
          InventoryItem.fromJson(j! as Map<String, Object?>),
      ];
      locations = [
        for (final j in decoded['locations']! as List<Object?>)
          StorageLocation.fromJson(j! as Map<String, Object?>),
      ];
    } on Object {
      throw const FormatException('Backup non valido');
    }
    // Sostituisce i dati: svuota e reinserisce (gli id delle posizioni
    // vengono rimappati).
    for (final i in await _inventory.getItems(
      const InventoryFilter(statuses: {...ItemStatus.values}),
    )) {
      await _inventory.deleteItem(i.id);
    }
    for (final l in await _inventory.getLocations()) {
      await _inventory.deleteLocation(l.id);
    }
    final locationIds = <int, int>{};
    for (final l in locations) {
      locationIds[l.id] = (await _inventory.addLocation(
        l.name,
        kind: l.kind,
      )).id;
    }
    for (final i in items) {
      await _inventory.addItem(
        InventoryItemDraft(
          cardPrint: i.cardPrint,
          language: i.language,
          foil: i.foil,
          condition: i.condition,
          locationId: locationIds[i.location?.id],
          page: i.page,
          quantity: i.quantity,
          status: i.status,
          askingPrice: i.askingPrice,
          sellOn: i.sellOn,
          deckId: i.deckId,
          notes: i.notes,
          addedAt: i.addedAt,
        ),
      );
    }
  }
}
