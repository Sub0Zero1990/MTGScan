import '../../../core/domain/domain.dart';
import '../../../core/utils/text.dart';
import 'deck_analysis.dart';

/// Staple Commander molto diffuse (le più giocate su EDHREC, lista breve e
/// curata). Usate solo per ordinare i suggerimenti "Upgrade".
const List<String> kCommanderStaples = [
  'Sol Ring',
  'Arcane Signet',
  'Command Tower',
  'Lightning Greaves',
  'Swiftfoot Boots',
  'Swords to Plowshares',
  'Path to Exile',
  'Generous Gift',
  'Counterspell',
  'Swan Song',
  'Negate',
  'Brainstorm',
  'Ponder',
  'Preordain',
  'Beast Within',
  'Chaos Warp',
  'Cultivate',
  "Kodama's Reach",
  'Rampant Growth',
  'Farseek',
  "Nature's Lore",
  'Three Visits',
  'Eternal Witness',
  'Heroic Intervention',
  "Teferi's Protection",
  'Anguished Unmaking',
  "Assassin's Trophy",
  'Feed the Swarm',
  'Reanimate',
  'Dark Ritual',
  'Skullclamp',
  'Fellwar Stone',
  'Mind Stone',
  'Thought Vessel',
  'Talisman of Dominance',
  'Talisman of Progress',
  'Talisman of Indulgence',
  'Talisman of Unity',
  'Talisman of Hierarchy',
  'Talisman of Conviction',
  'Talisman of Creativity',
  'Talisman of Curiosity',
  'Talisman of Resilience',
  'Talisman of Impulse',
  'Exotic Orchard',
  'Reliquary Tower',
  'Blasphemous Act',
  'Wrath of God',
  'Damnation',
  'Mystic Remora',
  'Esper Sentinel',
];

enum UpgradeReason {
  /// Game Changer (alza il bracket).
  gameChanger,

  /// Staple del formato.
  staple,

  /// Carta di valore della collezione.
  value,
}

/// Una carta posseduta che potrebbe entrare nel mazzo.
class UpgradeSuggestion {
  const UpgradeSuggestion({
    required this.cardPrint,
    required this.ownedQuantity,
    required this.status,
    required this.reason,
    this.bracketAfter,
  });

  final CardPrint cardPrint;
  final int ownedQuantity;

  /// Stato della riga principale (Da tenere / Da vendere / Lotto).
  final ItemStatus status;
  final UpgradeReason reason;

  /// Bracket stimato se la si aggiunge, quando lo alza.
  final int? bracketAfter;
}

/// Suggerimenti "Upgrade" semplici e deterministici:
/// carte **possedute** (Da tenere, Da vendere, Lotto; non in un mazzo né da
/// confermare) che non sono nella lista, dentro l'identità di colore del
/// mazzo, non bandite/non legali nel formato, non terre base; sono tenute
/// solo se Game Changer, staple Commander o di valore (≥ [minValue]).
/// Ordine: Game Changer, staple, valore; a parità prezzo decrescente.
abstract final class DeckUpgrades {
  static final Set<String> _staples = kCommanderStaples
      .map(cardNameKey)
      .toSet();

  static const Money minValue = Money(200);

  static List<UpgradeSuggestion> suggest({
    required DeckFormat format,
    required List<DeckEntryDraft> entries,
    required List<InventoryItem> items,
    required List<MtgColor> identity,
    BracketEstimate? bracket,
    int limit = 15,
  }) {
    final inDeck = entries.map((e) => cardNameKey(e.cardName)).toSet();
    final allowed = identity.toSet();
    final gcNow = bracket == null
        ? 0
        : bracket.cardsFor(BracketReasonKind.gameChangers).length +
              bracket.cardsFor(BracketReasonKind.tooManyGameChangers).length;

    final byKey = <String, List<InventoryItem>>{};
    for (final i in items) {
      if (i.status != ItemStatus.toKeep &&
          i.status != ItemStatus.toSell &&
          i.status != ItemStatus.bulk) {
        continue;
      }
      final k = cardNameKey(i.cardPrint.oracleName);
      if (inDeck.contains(k)) continue;
      (byKey[k] ??= []).add(i);
    }

    final out = <UpgradeSuggestion>[];
    for (final rows in byKey.values) {
      final p = rows.first.cardPrint;
      if (DeckAnalyzer.isBasicLand(p.oracleName, p)) continue;
      if (!allowed.containsAll(p.colorIdentity)) continue;
      final legal = p.legalities[format.scryfallKey];
      if (legal == 'banned' || legal == 'not_legal') continue;
      final k = cardNameKey(p.oracleName);
      final reason = p.gameChanger
          ? UpgradeReason.gameChanger
          : _staples.contains(k)
          ? UpgradeReason.staple
          : (p.priceEur ?? Money.zero) >= minValue
          ? UpgradeReason.value
          : null;
      if (reason == null) continue;
      // Riga principale: preferisci "Da tenere".
      rows.sort((a, b) => _rank(a.status).compareTo(_rank(b.status)));
      int? after;
      if (bracket != null && reason == UpgradeReason.gameChanger) {
        final next = gcNow + 1 > 3 ? 4 : 3;
        if (next > bracket.bracket) after = next;
      }
      out.add(
        UpgradeSuggestion(
          cardPrint: p,
          ownedQuantity: rows.fold(0, (s, i) => s + i.quantity),
          status: rows.first.status,
          reason: reason,
          bracketAfter: after,
        ),
      );
    }
    out.sort((a, b) {
      final r = a.reason.index.compareTo(b.reason.index);
      if (r != 0) return r;
      final pa = a.cardPrint.priceEur ?? Money.zero;
      final pb = b.cardPrint.priceEur ?? Money.zero;
      final byPrice = pb.compareTo(pa);
      return byPrice != 0
          ? byPrice
          : a.cardPrint.oracleName.compareTo(b.cardPrint.oracleName);
    });
    return out.take(limit).toList();
  }

  static int _rank(ItemStatus s) => switch (s) {
    ItemStatus.toKeep => 0,
    ItemStatus.toSell => 1,
    _ => 2,
  };
}
