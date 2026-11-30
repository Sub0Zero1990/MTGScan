import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/contracts/contracts.dart';
import '../../../core/di/providers.dart';
import '../../../core/domain/domain.dart';

/// Una riga a cui la conferma rapida o la selezione multipla ha cambiato
/// lo stato: com'era prima e la riga risultante (dopo un eventuale merge,
/// stesso id).
@immutable
class StatusChange {
  const StatusChange({
    required this.before,
    required this.after,
    this.absorbed,
    this.listingIds = const [],
  });

  final InventoryItem before;
  final InventoryItem after;

  /// La riga identica nel nuovo stato che il merge ha assorbito, com'era
  /// prima (`null` senza merge).
  final InventoryItem? absorbed;

  /// Annunci della riga prima del merge: con l'Annulla tornano con le sue
  /// copie.
  final List<int> listingIds;
}

/// Esito di [InventoryQuickActions.setStatus]. Le quantità sono **copie**
/// (somma delle quantità delle righe), come i contatori della Home.
class QuickStatusResult {
  QuickStatusResult({
    required this.status,
    required this.changes,
    this.skippedInDeck = 0,
    this.skippedSold = 0,
    this.unchanged = 0,
  });

  /// Lo stato applicato.
  final ItemStatus status;
  final List<StatusChange> changes;

  /// Copie in mazzo non toccate: lo stato "In mazzo" lo gestiscono i mazzi.
  final int skippedInDeck;

  /// Copie vendute (storico) non toccate.
  final int skippedSold;

  /// Copie già in quello stato (o non più da confermare, per la conferma
  /// rapida).
  final int unchanged;

  int get changedCopies => changes.fold(0, (s, c) => s + c.before.quantity);
  bool get isEmpty => changes.isEmpty;

  bool _undone = false;
}

/// Una riga rimossa, con i suoi annunci (cancellati dal CASCADE).
@immutable
class RemovedRow {
  const RemovedRow({required this.item, this.listings = const []});

  final InventoryItem item;
  final List<Listing> listings;
}

/// Esito di [InventoryQuickActions.remove], da passare a
/// [InventoryQuickActions.restore] per l'Annulla.
class QuickRemoval {
  QuickRemoval(this.rows);

  final List<RemovedRow> rows;

  int get copies => rows.fold(0, (s, r) => s + r.item.quantity);
  bool get isEmpty => rows.isEmpty;

  bool _restored = false;
}

/// Azioni rapide sull'inventario (swipe e selezione multipla):
///
/// - [setStatus]: "Da vendere" / "Da tenere" su più righe (o la conferma
///   rapida delle sole "Da confermare" con `onlyPending`). Usa
///   `InventoryRepository.setStatus`, atomico e con merge; dopo un merge
///   la riga risultante tiene prezzo, marketplace, note e data di aggiunta
///   della riga che c'era già (il merge del repository terrebbe quelli
///   della riga cambiata, di solito una carta appena scansionata). Le righe **In
///   mazzo** non si toccano (le gestiscono i mazzi, `DeckInventorySync`:
///   `setStatus` lascerebbe il `deckId`), le **vendute** nemmeno. Le copie
///   "Da vendere" trattenute per un mazzo protetto non hanno bisogno di
///   nulla: la protezione è calcolata dal piano annunci sullo stato attuale.
/// - [undoStatus]: rimette lo stato precedente. Se la riga ha assorbito
///   un'altra riga identica (merge), le copie assorbite restano nel nuovo
///   stato con i loro campi e quelle cambiate tornano com'erano in una riga
///   a parte, con i loro annunci. Una riga modificata altrove nel frattempo
///   non si tocca.
/// - [remove] / [restore]: rimuove righe **intere** (tutte le copie) e le
///   rimette uguali (stessi campi, stessa data di aggiunta, gli annunci
///   ricollegati); l'id della riga cambia.
///
/// Gli Annulla valgono una volta sola (doppio tocco) e non dipendono dalla
/// schermata: funzionano anche dopo aver cambiato pagina.
class InventoryQuickActions {
  InventoryQuickActions({required this._inventory, this._listings});

  final InventoryRepository _inventory;
  final ListingRepository? _listings;

  /// Le scelte rapide.
  static const statuses = [ItemStatus.toSell, ItemStatus.toKeep];

  /// Porta le righe [ids] a [status] (`toSell` o `toKeep`). Con
  /// [onlyPending] cambia solo le righe ancora "Da confermare" (conferma
  /// rapida). Le righe sparite nel frattempo vengono ignorate.
  Future<QuickStatusResult> setStatus(
    Iterable<int> ids,
    ItemStatus status, {
    bool onlyPending = false,
  }) async {
    if (!statuses.contains(status)) {
      throw ArgumentError.value(status, 'status', 'non è una scelta rapida');
    }
    final changes = <StatusChange>[];
    var inDeck = 0;
    var sold = 0;
    var unchanged = 0;
    // Righe già nel nuovo stato, per chiave di merge: quelle che un cambio
    // può assorbire (lette una volta sola).
    final targets = <String, int>{
      for (final i in await _inventory.getItems(
        InventoryFilter(statuses: {status}),
      ))
        i.mergeKey: i.id,
    };
    for (final id in {...ids}) {
      final before = await _inventory.getItem(id);
      if (before == null) continue;
      switch (before.status) {
        case ItemStatus.sold:
          sold += before.quantity;
        case ItemStatus.inDeck:
          inDeck += before.quantity;
        case final s
            when s == status || (onlyPending && s != ItemStatus.pendingConfirm):
          unchanged += before.quantity;
        default:
          final key = before.copyWith(status: status).mergeKey;
          final partnerId = targets[key];
          var partner = partnerId == null
              ? null
              : await _inventory.getItem(partnerId);
          if (partner != null && partner.mergeKey != key) partner = null;
          final listingIds = partner == null
              ? const <int>[]
              : [for (final l in await _listingsOf(id)) l.id];
          var after = await _inventory.setStatus(id, status);
          if (after == null) continue;
          final merged = partner != null && after.quantity > before.quantity;
          if (merged) {
            final kept = _keepFields(after, partner, before);
            if (kept != after) after = await _inventory.updateItem(kept);
          }
          targets[key] = after.id;
          changes.add(
            StatusChange(
              before: before,
              after: after,
              absorbed: merged ? partner : null,
              listingIds: listingIds,
            ),
          );
      }
    }
    return QuickStatusResult(
      status: status,
      changes: changes,
      skippedInDeck: inDeck,
      skippedSold: sold,
      unchanged: unchanged,
    );
  }

  /// Annulla [result] (una volta sola). Le righe cambiate di nuovo nel
  /// frattempo (altro stato, prezzo, note...) o eliminate restano come sono.
  ///
  /// Restituisce, per le righe che avevano assorbito altre copie (merge),
  /// l'id della riga in cui tornano le copie cambiate: `{vecchio id: nuovo
  /// id}` (la riga con il vecchio id tiene le copie assorbite, con i loro
  /// campi).
  Future<Map<int, int>> undoStatus(QuickStatusResult result) async {
    if (result._undone) return const {};
    result._undone = true;
    final moved = <int, int>{};
    // Righe assorbite da un cambio successivo dello stesso gruppo: dopo il
    // suo Annulla le loro copie stanno nella riga che le aveva assorbite.
    final now = <int, int>{};
    for (final change in result.changes.reversed) {
      final id = now[change.after.id] ?? change.after.id;
      final current = await _inventory.getItem(id);
      if (current == null || !_sameState(current, change.after)) continue;
      final before = change.before;
      final absorbed = change.absorbed;
      if (absorbed != null) {
        // Merge: la riga tiene le copie assorbite (con i loro campi), le
        // copie cambiate tornano com'erano in una riga a parte. Se nel
        // frattempo la riga ha perso copie (vendute) non si sa più quali:
        // resta com'è.
        final rest = current.quantity - before.quantity;
        if (rest < 1) continue;
        await _inventory.updateItem(
          current.copyWith(
            quantity: rest,
            askingPrice: absorbed.askingPrice,
            sellOn: absorbed.sellOn,
            notes: absorbed.notes,
            addedAt: absorbed.addedAt,
          ),
        );
        final back = await _inventory.addItem(draftOf(before));
        await _moveListings(change.listingIds, from: id, to: back.id);
        now[absorbed.id] = id;
        moved[id] = back.id;
      } else if (current.quantity <= before.quantity) {
        await _inventory.setStatus(id, before.status);
      } else {
        // La riga ha ricevuto altre copie dopo il cambio: tornano indietro
        // solo quelle cambiate.
        await _inventory.adjustQuantity(id, -before.quantity);
        final back = await _inventory.addItem(draftOf(before));
        moved[id] = back.id;
      }
    }
    return moved;
  }

  /// Campi della riga [partner] (che c'era già) nella riga [after] che l'ha
  /// assorbita; quelli che [partner] non ha vengono da [before].
  static InventoryItem _keepFields(
    InventoryItem after,
    InventoryItem partner,
    InventoryItem before,
  ) {
    final notes = {
      for (final n in [partner.notes, before.notes])
        if (n != null && n.trim().isNotEmpty) n,
    };
    return after.copyWith(
      askingPrice: partner.askingPrice ?? before.askingPrice,
      sellOn: partner.sellOn,
      notes: notes.isEmpty ? null : notes.join('\n'),
      addedAt: partner.addedAt.isBefore(before.addedAt)
          ? partner.addedAt
          : before.addedAt,
    );
  }

  /// La riga è ancora come l'ha lasciata il cambio (a parte la quantità).
  static bool _sameState(InventoryItem current, InventoryItem after) =>
      current.status == after.status &&
      current.mergeKey == after.mergeKey &&
      current.askingPrice == after.askingPrice &&
      setEquals(current.sellOn, after.sellOn) &&
      current.notes == after.notes;

  /// Riporta sulla riga [to] gli annunci [ids] ancora sulla riga [from].
  Future<void> _moveListings(
    List<int> ids, {
    required int from,
    required int to,
  }) async {
    if (ids.isEmpty) return;
    for (final l in await _listingsOf(from)) {
      if (!ids.contains(l.id)) continue;
      try {
        await _listings?.saveListing(l.copyWith(inventoryItemId: to));
      } on Object catch (e) {
        debugPrint('InventoryQuickActions: annuncio non spostato ($e)');
      }
    }
  }

  /// Rimuove le righe [ids] intere (le vendute restano: sono lo storico).
  Future<QuickRemoval> remove(Iterable<int> ids) async {
    final rows = <RemovedRow>[];
    for (final id in {...ids}) {
      final item = await _inventory.getItem(id);
      if (item == null || item.status == ItemStatus.sold) continue;
      final listings = await _listingsOf(id);
      await _inventory.deleteItem(id);
      rows.add(RemovedRow(item: item, listings: listings));
    }
    return QuickRemoval(rows);
  }

  /// Rimette le righe di [removal] (una volta sola) e restituisce le righe
  /// risultanti, nello stesso ordine (con merge se nel frattempo è
  /// comparsa una riga identica).
  Future<List<InventoryItem>> restore(QuickRemoval removal) async {
    if (removal._restored) return const [];
    removal._restored = true;
    final out = <InventoryItem>[];
    for (final row in removal.rows) {
      final restored = await _inventory.addItem(draftOf(row.item));
      out.add(restored);
      for (final l in row.listings) {
        try {
          await _listings?.saveListing(
            l.copyWith(id: 0, inventoryItemId: restored.id),
          );
        } on Object catch (e) {
          debugPrint('InventoryQuickActions: annuncio non ripristinato ($e)');
        }
      }
    }
    return out;
  }

  Future<List<Listing>> _listingsOf(int id) async {
    try {
      return await _listings?.listingsForItem(id) ?? const [];
    } on Object {
      return const [];
    }
  }

  /// Bozza identica alla riga (stessi campi e data di aggiunta).
  static InventoryItemDraft draftOf(InventoryItem item) => InventoryItemDraft(
    cardPrint: item.cardPrint,
    language: item.language,
    foil: item.foil,
    condition: item.condition,
    locationId: item.location?.id,
    page: item.page,
    quantity: item.quantity,
    status: item.status,
    askingPrice: item.askingPrice,
    sellOn: item.sellOn,
    deckId: item.deckId,
    notes: item.notes,
    addedAt: item.addedAt,
  );
}

final inventoryQuickActionsProvider = Provider<InventoryQuickActions>(
  (ref) => InventoryQuickActions(
    inventory: ref.watch(inventoryRepositoryProvider),
    listings: ref.watch(listingRepositoryProvider),
  ),
);
