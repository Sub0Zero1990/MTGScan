import '../../../core/contracts/contracts.dart';
import '../../../core/domain/domain.dart';
import '../../../core/utils/text.dart';

/// Esito di una sincronizzazione.
class DeckSyncResult {
  const DeckSyncResult({this.assigned = 0, this.released = 0});

  /// Copie portate in `inDeck` per il mazzo.
  final int assigned;

  /// Copie liberate (tornate "Da tenere").
  final int released;

  bool get changed => assigned > 0 || released > 0;
}

/// Mantiene lo stato `inDeck` dell'inventario allineato alla lista di un
/// mazzo (ARCHITECTURE §4.2, flusso Mazzi).
///
/// Regole:
/// - per ogni carta richiesta (commander + mainboard, per [cardNameKey]) le
///   copie `inDeck` di questo mazzo vengono portate al numero richiesto
///   prendendole dalle copie **Da tenere**, dalle più vecchie;
/// - le copie **Da vendere** / lotto restano dove sono: le protegge il piano
///   annunci (WP-E, "Esclusa – Serve ad X"); `pendingConfirm`, vendute e
///   copie già in un altro mazzo non vengono toccate;
/// - le copie `inDeck` in eccesso (carta tolta dalla lista, mazzo
///   eliminato) tornano **Da tenere**, dalle più recenti;
/// - le righe `inDeck` senza mazzo (`deckId == null`: mazzo eliminato
///   altrove, FK `ON DELETE SET NULL`) sono disponibili come le "Da tenere";
/// - spostare parte di una riga: `adjustQuantity(-n)` + `addItem(bozza)`;
///   riga intera: `updateItem(copyWith(...))` (che fa merge).
///
/// Le sincronizzazioni sullo stesso inventario sono **serializzate** (anche
/// tra istanze diverse): due sincronizzazioni contemporanee (dettaglio di
/// due mazzi aperti in fretta, import + apertura) leggerebbero la stessa
/// istantanea e sposterebbero due volte le stesse copie; `updateItem` con
/// una quantità vecchia creerebbe o perderebbe copie. Ogni riga viene
/// inoltre riletta prima di spostarla.
class DeckInventorySync {
  DeckInventorySync({required this.inventory, required this.decks});

  final InventoryRepository inventory;
  final DeckRepository decks;

  /// Coda per inventario: l'ultima operazione in corso.
  static final Expando<Future<void>> _queues = Expando('deckInventorySync');

  Future<T> _serialized<T>(Future<T> Function() body) {
    final previous = _queues[inventory] ?? Future<void>.value();
    final result = previous.then((_) => body());
    _queues[inventory] = result.then<void>((_) {}, onError: (_) {});
    return result;
  }

  /// Allinea l'inventario alla lista attuale del mazzo [deckId].
  Future<DeckSyncResult> syncDeck(int deckId) => _serialized(() async {
    final deck = await decks.getDeck(deckId);
    if (deck == null) return _apply(deckId, const {});
    final entries = await decks.getEntries(deckId);
    final required = <String, int>{};
    for (final e in entries.where(
      (e) =>
          e.section == DeckSection.commander ||
          e.section == DeckSection.mainboard,
    )) {
      final k = cardNameKey(e.cardName);
      required[k] = (required[k] ?? 0) + e.quantity;
    }
    return _apply(deckId, required);
  });

  /// Libera tutte le copie assegnate a [deckId] (prima di eliminarlo).
  Future<DeckSyncResult> release(int deckId) =>
      _serialized(() => _apply(deckId, const {}));

  Future<DeckSyncResult> _apply(int deckId, Map<String, int> required) async {
    final items = await inventory.getItems();
    final inDeck = <String, List<InventoryItem>>{};
    final keep = <String, List<InventoryItem>>{};
    for (final i in items) {
      final k = cardNameKey(i.cardPrint.oracleName);
      if (i.status == ItemStatus.inDeck && i.deckId == deckId) {
        (inDeck[k] ??= []).add(i);
      } else if (i.status == ItemStatus.toKeep ||
          (i.status == ItemStatus.inDeck && i.deckId == null)) {
        (keep[k] ??= []).add(i);
      }
    }
    var assigned = 0;
    var released = 0;

    // Eccessi: dalle righe più recenti.
    for (final MapEntry(key: k, value: rows) in inDeck.entries) {
      var excess = rows.fold(0, (s, i) => s + i.quantity) - (required[k] ?? 0);
      if (excess <= 0) continue;
      rows.sort((a, b) => b.addedAt.compareTo(a.addedAt));
      for (final row in rows) {
        if (excess <= 0) break;
        final n = await _move(
          row,
          excess < row.quantity ? excess : row.quantity,
          status: ItemStatus.toKeep,
          deckId: null,
        );
        excess -= n;
        released += n;
      }
    }

    // Mancanze: dalle righe "Da tenere" più vecchie.
    for (final MapEntry(key: k, value: need) in required.entries) {
      final have = (inDeck[k] ?? const <InventoryItem>[]).fold(
        0,
        (s, i) => s + i.quantity,
      );
      var lacking = need - have;
      if (lacking <= 0) continue;
      final rows = [...?keep[k]]
        ..sort((a, b) => a.addedAt.compareTo(b.addedAt));
      for (final row in rows) {
        if (lacking <= 0) break;
        final n = await _move(
          row,
          lacking < row.quantity ? lacking : row.quantity,
          status: ItemStatus.inDeck,
          deckId: deckId,
        );
        lacking -= n;
        assigned += n;
      }
    }
    return DeckSyncResult(assigned: assigned, released: released);
  }

  /// Sposta fino a [wanted] copie di [row]; restituisce quante ne ha
  /// spostate (0 se nel frattempo la riga è sparita o cambiata).
  Future<int> _move(
    InventoryItem stale,
    int wanted, {
    required ItemStatus status,
    required int? deckId,
  }) async {
    final row = await inventory.getItem(stale.id);
    if (row == null ||
        row.status != stale.status ||
        row.deckId != stale.deckId ||
        row.mergeKey != stale.mergeKey) {
      return 0;
    }
    final n = wanted < row.quantity ? wanted : row.quantity;
    if (n <= 0) return 0;
    if (n == row.quantity) {
      await inventory.updateItem(row.copyWith(status: status, deckId: deckId));
      return n;
    }
    await inventory.adjustQuantity(row.id, -n);
    await inventory.addItem(
      InventoryItemDraft(
        cardPrint: row.cardPrint,
        language: row.language,
        foil: row.foil,
        condition: row.condition,
        locationId: row.location?.id,
        page: row.page,
        quantity: n,
        status: status,
        askingPrice: row.askingPrice,
        sellOn: row.sellOn,
        deckId: deckId,
        notes: row.notes,
        addedAt: row.addedAt,
      ),
    );
    return n;
  }
}
