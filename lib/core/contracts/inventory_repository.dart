import '../domain/domain.dart';

/// Inventario e posizioni. Owner: **WP-C**.
abstract interface class InventoryRepository {
  /// Righe filtrate, ordinate per `addedAt` decrescente. Stream reattivo.
  Stream<List<InventoryItem>> watchItems([
    InventoryFilter filter = InventoryFilter.all,
  ]);

  Future<List<InventoryItem>> getItems([
    InventoryFilter filter = InventoryFilter.all,
  ]);

  Stream<InventoryItem?> watchItem(int id);

  Future<InventoryItem?> getItem(int id);

  /// Aggiunge una riga; se esiste una riga con la stessa
  /// [InventoryItemDraft.mergeKey] ne somma la quantità e restituisce
  /// quella riga.
  Future<InventoryItem> addItem(InventoryItemDraft draft);

  /// Inserimento in blocco (lotto bulk), con merge.
  Future<List<InventoryItem>> addItems(List<InventoryItemDraft> drafts);

  /// Sostituisce i campi modificabili della riga con id `item.id` e
  /// restituisce la riga risultante.
  ///
  /// **Merge**: se dopo la modifica un'altra riga ha la stessa
  /// [InventoryItem.mergeKey] (es. Conferma carta che porta una
  /// `pendingConfirm` su una `toSell` identica già presente), l'altra riga
  /// viene assorbita: la riga `item.id` sopravvive (stesso id), con quantità
  /// sommata; gli annunci/vendite dell'altra riga vengono spostati sulla
  /// sopravvissuta prima di eliminarla. Lancia [StateError] se la riga non
  /// esiste.
  Future<InventoryItem> updateItem(InventoryItem item);

  /// Cambia lo stato (con lo stesso merge di [updateItem]). Restituisce la
  /// riga risultante, `null` se non esiste. Per lo stato `inDeck` usare
  /// [updateItem] impostando anche `deckId`.
  Future<InventoryItem?> setStatus(int id, ItemStatus status);

  /// Somma [delta] alla quantità; a 0 la riga viene eliminata.
  ///
  /// Per spostare **parte** delle copie (vendita di 1 copia su 3, 1 copia
  /// assegnata a un mazzo): `adjustQuantity(id, -n)` e poi [addItem] con la
  /// bozza della parte spostata (che fa merge se la destinazione esiste).
  Future<void> adjustQuantity(int id, int delta);

  Future<void> deleteItem(int id);

  /// Conteggi per stato (somma quantità). Stream reattivo.
  Stream<InventoryStats> watchStats();

  /// Copie possedute per nome oracle (case-insensitive, chiave in minuscolo),
  /// limitate a [statuses] (default [ItemStatus.owned]).
  /// Usato da mazzi (WP-F), IA (WP-G) e protezione annunci (WP-E).
  Future<Map<String, int>> ownedCountsByName({Set<ItemStatus>? statuses});

  // --- Posizioni ---------------------------------------------------------

  Stream<List<StorageLocation>> watchLocations();

  Future<List<StorageLocation>> getLocations();

  Future<StorageLocation> addLocation(
    String name, {
    StorageLocationKind kind = StorageLocationKind.binder,
  });

  Future<void> updateLocation(StorageLocation location);

  /// Le righe in quella posizione restano senza posizione.
  Future<void> deleteLocation(int id);
}

/// Backup dell'intero database in JSON (export/import). Owner: **WP-C**.
abstract interface class BackupService {
  /// JSON con `schemaVersion`, `exportedAt` e le tabelle utente.
  Future<String> exportJson();

  /// Sostituisce i dati utente con quelli del backup.
  /// Lancia [FormatException] se il file non è valido.
  Future<void> importJson(String json);
}
