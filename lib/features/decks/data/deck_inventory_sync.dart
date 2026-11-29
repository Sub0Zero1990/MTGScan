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
/// - spostare parte di una riga: `adjustQuantity(-n)` + `addItem(bozza)`;
///   riga intera: `updateItem(copyWith(...))` (che fa merge).
class DeckInventorySync {
  DeckInventorySync({required this.inventory, required this.decks});

  final InventoryRepository inventory;
  final DeckRepository decks;

  /// Allinea l'inventario alla lista attuale del mazzo [deckId].
  Future<DeckSyncResult> syncDeck(int deckId) async {
    final deck = await decks.getDeck(deckId);
    if (deck == null) return release(deckId);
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
  }

  /// Libera tutte le copie assegnate a [deckId] (prima di eliminarlo).
  Future<DeckSyncResult> release(int deckId) => _apply(deckId, const {});

  Future<DeckSyncResult> _apply(int deckId, Map<String, int> required) async {
    final items = await inventory.getItems();
    final inDeck = <String, List<InventoryItem>>{};
    final keep = <String, List<InventoryItem>>{};
    for (final i in items) {
      final k = cardNameKey(i.cardPrint.oracleName);
      if (i.status == ItemStatus.inDeck && i.deckId == deckId) {
        (inDeck[k] ??= []).add(i);
      } else if (i.status == ItemStatus.toKeep) {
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
        final n = excess < row.quantity ? excess : row.quantity;
        await _move(row, n, status: ItemStatus.toKeep, deckId: null);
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
        final n = lacking < row.quantity ? lacking : row.quantity;
        await _move(row, n, status: ItemStatus.inDeck, deckId: deckId);
        lacking -= n;
        assigned += n;
      }
    }
    return DeckSyncResult(assigned: assigned, released: released);
  }

  Future<void> _move(
    InventoryItem row,
    int n, {
    required ItemStatus status,
    required int? deckId,
  }) async {
    if (n >= row.quantity) {
      await inventory.updateItem(row.copyWith(status: status, deckId: deckId));
      return;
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
  }
}
