import '../../../core/domain/domain.dart';
import '../../../core/utils/text.dart';

/// Copie possedute di una carta del mazzo, per stato (tab "Protette").
class HeldCard {
  const HeldCard({
    required this.cardPrint,
    required this.quantity,
    required this.status,
    this.otherDeck = false,
  });

  final CardPrint cardPrint;
  final int quantity;
  final ItemStatus status;

  /// Copie `inDeck` assegnate a un altro mazzo.
  final bool otherDeck;
}

/// Copie possedute che coprono la lista del mazzo (commander + mainboard),
/// fino alle copie richieste, scelte in quest'ordine: in questo mazzo, Da
/// tenere, in un altro mazzo, Da vendere (trattenute dagli annunci), lotto,
/// da confermare. La somma delle quantità è `DeckCompletion.ownedCount`.
abstract final class DeckHoldings {
  static List<HeldCard> of({
    required int deckId,
    required List<DeckEntry> entries,
    required List<InventoryItem> items,
  }) {
    final required = <String, int>{};
    final order = <String>[];
    for (final e in entries.where(
      (e) =>
          e.section == DeckSection.commander ||
          e.section == DeckSection.mainboard,
    )) {
      final k = cardNameKey(e.cardName);
      if (!required.containsKey(k)) order.add(k);
      required[k] = (required[k] ?? 0) + e.quantity;
    }
    final byKey = <String, List<InventoryItem>>{};
    for (final i in items.where((i) => ItemStatus.owned.contains(i.status))) {
      final k = cardNameKey(i.cardPrint.oracleName);
      if (required.containsKey(k)) (byKey[k] ??= []).add(i);
    }
    final out = <HeldCard>[];
    for (final k in order) {
      final rows = byKey[k];
      if (rows == null) continue;
      rows.sort((a, b) {
        final r = _rank(a, deckId).compareTo(_rank(b, deckId));
        return r != 0 ? r : a.addedAt.compareTo(b.addedAt);
      });
      var left = required[k]!;
      for (final row in rows) {
        if (left <= 0) break;
        final n = left < row.quantity ? left : row.quantity;
        final otherDeck =
            row.status == ItemStatus.inDeck && row.deckId != deckId;
        final last = out.isEmpty ? null : out.last;
        if (last != null &&
            cardNameKey(last.cardPrint.oracleName) == k &&
            last.status == row.status &&
            last.otherDeck == otherDeck) {
          out[out.length - 1] = HeldCard(
            cardPrint: last.cardPrint,
            quantity: last.quantity + n,
            status: last.status,
            otherDeck: otherDeck,
          );
        } else {
          out.add(
            HeldCard(
              cardPrint: row.cardPrint,
              quantity: n,
              status: row.status,
              otherDeck: otherDeck,
            ),
          );
        }
        left -= n;
      }
    }
    return out;
  }

  static int _rank(InventoryItem i, int deckId) => switch (i.status) {
    ItemStatus.inDeck when i.deckId == deckId => 0,
    ItemStatus.toKeep => 1,
    ItemStatus.inDeck => 2,
    ItemStatus.toSell => 3,
    ItemStatus.bulk => 4,
    _ => 5,
  };
}
