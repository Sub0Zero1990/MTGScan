import '../../../core/domain/domain.dart';
import '../../../core/utils/text.dart';
import 'bracket_lists.dart';

/// Motivo che concorre alla stima del bracket.
enum BracketReasonKind {
  /// Carte Game Changer (flag `game_changer` di Scryfall).
  gameChangers,

  /// Più di 3 Game Changer: oltre il limite del bracket 3.
  tooManyGameChangers,

  /// Mass land denial (lista curata).
  massLandDenial,

  /// Turni extra (lista curata): pochi.
  extraTurns,

  /// Turni extra numerosi: probabile concatenazione.
  manyExtraTurns,

  /// Nessuna carta che alzi il bracket.
  noRestrictedCards,

  /// Bracket 1 (Exhibition) e 5 (cEDH) dipendono dall'intento del mazzo e
  /// non sono stimabili dalla sola lista. Le combo a 2 carte non sono
  /// controllate.
  intentNotEstimated,
}

class BracketReason {
  const BracketReason(this.kind, {this.cards = const []});

  final BracketReasonKind kind;
  final List<String> cards;

  @override
  bool operator ==(Object other) =>
      other is BracketReason &&
      other.kind == kind &&
      _sameList(other.cards, cards);

  @override
  int get hashCode => Object.hash(kind, Object.hashAll(cards));

  @override
  String toString() => 'BracketReason($kind, $cards)';
}

/// Bracket Commander **stimato** (2–4) con i motivi.
class BracketEstimate {
  const BracketEstimate({required this.bracket, required this.reasons});

  final int bracket;
  final List<BracketReason> reasons;

  List<String> cardsFor(BracketReasonKind kind) => [
    for (final r in reasons)
      if (r.kind == kind) ...r.cards,
  ];
}

enum LegalityStatus { legal, notLegal, unknown }

enum LegalityIssueKind {
  /// Bandita nel formato.
  banned,

  /// Non legale nel formato (set non ammesso, ecc.).
  notLegal,

  /// Troppe copie (singleton, limite di 4, ristrette).
  tooManyCopies,

  /// Numero di carte del mazzo principale non valido.
  deckSize,

  /// Sideboard oltre 15 carte.
  sideboardSize,

  /// Fuori dall'identità di colore del comandante.
  colorIdentity,

  /// Mazzo Commander senza comandante.
  noCommander,
}

class LegalityIssue {
  const LegalityIssue(this.kind, {this.card, this.count});

  final LegalityIssueKind kind;
  final String? card;

  /// Copie / carte contate (per `tooManyCopies`, `deckSize`, …).
  final int? count;

  @override
  bool operator ==(Object other) =>
      other is LegalityIssue &&
      other.kind == kind &&
      other.card == card &&
      other.count == count;

  @override
  int get hashCode => Object.hash(kind, card, count);

  @override
  String toString() => 'LegalityIssue($kind, $card, $count)';
}

class DeckLegality {
  const DeckLegality({
    required this.status,
    this.issues = const [],
    this.unresolved = const [],
  });

  final LegalityStatus status;
  final List<LegalityIssue> issues;

  /// Carte senza dati di catalogo: legalità non verificabile.
  final List<String> unresolved;
}

/// Analisi di una lista: bracket stimato (solo Commander), legalità e
/// identità di colore.
class DeckAnalysis {
  const DeckAnalysis({
    required this.format,
    required this.legality,
    required this.colors,
    this.bracket,
  });

  final DeckFormat format;

  /// `null` per i formati senza bracket (non Commander).
  final BracketEstimate? bracket;
  final DeckLegality legality;

  /// Identità di colore (comandanti, altrimenti tutte le carte), WUBRG.
  final List<MtgColor> colors;
}

/// Calcoli puri su lista + stampe risolte (chiave [cardNameKey]).
abstract final class DeckAnalyzer {
  static final Set<String> _mld = kMassLandDenialCards.map(cardNameKey).toSet();
  static final Set<String> _extraTurns = kExtraTurnCards
      .map(cardNameKey)
      .toSet();
  static final Map<String, int?> _anyNumber = {
    for (final e in kAnyNumberCards.entries) cardNameKey(e.key): e.value,
  };
  static final Set<String> _basics = kBasicLandNames.map(cardNameKey).toSet();

  static bool _counts(DeckSection s) =>
      s == DeckSection.commander || s == DeckSection.mainboard;

  static DeckAnalysis analyze({
    required DeckFormat format,
    required List<DeckEntryDraft> entries,
    required Map<String, CardPrint> printsByKey,
  }) {
    final isCommanderLike =
        format == DeckFormat.commander || format == DeckFormat.brawl;
    return DeckAnalysis(
      format: format,
      bracket: format == DeckFormat.commander
          ? estimateBracket(entries: entries, printsByKey: printsByKey)
          : null,
      legality: legality(
        format: format,
        entries: entries,
        printsByKey: printsByKey,
      ),
      colors: colorIdentity(
        entries: entries,
        printsByKey: printsByKey,
        commanderOnly: isCommanderLike,
      ),
    );
  }

  /// Stima del bracket (Commander Brackets, aggiornamento ott. 2025):
  /// - mass land denial → 4;
  /// - più di 3 Game Changer → 4;
  /// - più di 3 carte turno extra (concatenazione probabile) → 4;
  /// - 1–3 Game Changer → 3;
  /// - altrimenti 2 (1 e 5 dipendono dall'intento, non stimabili).
  /// I tutor non contano più (ott. 2025): quelli efficienti sono Game
  /// Changer. Le combo a 2 carte non sono controllate.
  static BracketEstimate estimateBracket({
    required List<DeckEntryDraft> entries,
    required Map<String, CardPrint> printsByKey,
  }) {
    final gc = <String>[];
    final mld = <String>[];
    final turns = <String>[];
    final seen = <String>{};
    for (final e in entries.where((e) => _counts(e.section))) {
      final k = cardNameKey(e.cardName);
      if (!seen.add(k)) continue;
      final p = printsByKey[k];
      final name = p?.oracleName ?? e.cardName;
      if (p?.gameChanger ?? false) gc.add(name);
      if (_mld.contains(k)) mld.add(name);
      if (_extraTurns.contains(k)) turns.add(name);
    }
    var bracket = 2;
    final reasons = <BracketReason>[];
    if (gc.isNotEmpty) {
      reasons.add(
        BracketReason(
          gc.length > 3
              ? BracketReasonKind.tooManyGameChangers
              : BracketReasonKind.gameChangers,
          cards: gc,
        ),
      );
      bracket = gc.length > 3 ? 4 : 3;
    }
    if (mld.isNotEmpty) {
      reasons.add(BracketReason(BracketReasonKind.massLandDenial, cards: mld));
      bracket = 4;
    }
    if (turns.length > 3) {
      reasons.add(
        BracketReason(BracketReasonKind.manyExtraTurns, cards: turns),
      );
      bracket = 4;
    } else if (turns.isNotEmpty) {
      reasons.add(BracketReason(BracketReasonKind.extraTurns, cards: turns));
    }
    if (reasons.isEmpty) {
      reasons.add(const BracketReason(BracketReasonKind.noRestrictedCards));
    }
    reasons.add(const BracketReason(BracketReasonKind.intentNotEstimated));
    return BracketEstimate(bracket: bracket, reasons: reasons);
  }

  static bool isBasicLand(String name, [CardPrint? print]) =>
      _basics.contains(cardNameKey(name)) ||
      (print?.typeLine?.startsWith('Basic') ?? false);

  /// Legalità secondo `legalities` di Scryfall, numero di copie, taglia del
  /// mazzo e identità di colore (Commander/Brawl).
  static DeckLegality legality({
    required DeckFormat format,
    required List<DeckEntryDraft> entries,
    required Map<String, CardPrint> printsByKey,
  }) {
    if (format == DeckFormat.other) {
      return const DeckLegality(status: LegalityStatus.unknown);
    }
    final issues = <LegalityIssue>[];
    final unresolved = <String>[];
    final isCommanderLike =
        format == DeckFormat.commander || format == DeckFormat.brawl;

    // Copie per nome nel mazzo (main + commander + side).
    final copies = <String, int>{};
    final names = <String, String>{};
    var mainCount = 0;
    var sideCount = 0;
    for (final e in entries) {
      if (e.section == DeckSection.maybeboard) continue;
      final k = cardNameKey(e.cardName);
      copies[k] = (copies[k] ?? 0) + e.quantity;
      names[k] ??= printsByKey[k]?.oracleName ?? e.cardName;
      if (_counts(e.section)) {
        mainCount += e.quantity;
      } else {
        sideCount += e.quantity;
      }
    }

    for (final MapEntry(key: k, value: n) in copies.entries) {
      final p = printsByKey[k];
      final name = names[k]!;
      if (p == null) {
        unresolved.add(name);
        continue;
      }
      final status = p.legalities[format.scryfallKey];
      if (status == 'banned') {
        issues.add(LegalityIssue(LegalityIssueKind.banned, card: name));
      } else if (status == 'not_legal') {
        issues.add(LegalityIssue(LegalityIssueKind.notLegal, card: name));
      } else if (status == null) {
        unresolved.add(name);
      }
      if (isBasicLand(name, p)) continue;
      final max = _anyNumber.containsKey(k)
          ? _anyNumber[k]
          : (status == 'restricted' || isCommanderLike ? 1 : 4);
      if (max != null && n > max) {
        issues.add(
          LegalityIssue(LegalityIssueKind.tooManyCopies, card: name, count: n),
        );
      }
    }

    if (isCommanderLike) {
      final commanders = entries
          .where((e) => e.section == DeckSection.commander)
          .toList();
      if (commanders.isEmpty) {
        issues.add(const LegalityIssue(LegalityIssueKind.noCommander));
      } else {
        final identity = colorIdentity(
          entries: entries,
          printsByKey: printsByKey,
          commanderOnly: true,
        ).toSet();
        final commanderKeys = commanders
            .map((e) => cardNameKey(e.cardName))
            .toSet();
        for (final e in entries.where(
          (e) => e.section == DeckSection.mainboard,
        )) {
          final k = cardNameKey(e.cardName);
          if (commanderKeys.contains(k)) continue;
          final p = printsByKey[k];
          if (p == null) continue;
          if (!identity.containsAll(p.colorIdentity)) {
            issues.add(
              LegalityIssue(
                LegalityIssueKind.colorIdentity,
                card: p.oracleName,
              ),
            );
          }
        }
      }
      final validSize = format == DeckFormat.commander
          ? mainCount == 100
          : (mainCount == 60 || mainCount == 100);
      if (!validSize) {
        issues.add(LegalityIssue(LegalityIssueKind.deckSize, count: mainCount));
      }
    } else {
      if (mainCount < 60) {
        issues.add(LegalityIssue(LegalityIssueKind.deckSize, count: mainCount));
      }
      if (sideCount > 15) {
        issues.add(
          LegalityIssue(LegalityIssueKind.sideboardSize, count: sideCount),
        );
      }
    }

    return DeckLegality(
      status: issues.isNotEmpty
          ? LegalityStatus.notLegal
          : (unresolved.isEmpty
                ? LegalityStatus.legal
                : LegalityStatus.unknown),
      issues: issues,
      unresolved: unresolved,
    );
  }

  /// Identità di colore: dei comandanti se [commanderOnly] e presenti,
  /// altrimenti di tutte le carte di commander + mainboard.
  static List<MtgColor> colorIdentity({
    required List<DeckEntryDraft> entries,
    required Map<String, CardPrint> printsByKey,
    bool commanderOnly = false,
  }) {
    final commanders = entries.where((e) => e.section == DeckSection.commander);
    final source = commanderOnly && commanders.isNotEmpty
        ? commanders
        : entries.where((e) => _counts(e.section));
    final out = <MtgColor>{};
    for (final e in source) {
      final p = printsByKey[cardNameKey(e.cardName)];
      if (p != null) out.addAll(p.colorIdentity);
    }
    return out.toList()..sort((a, b) => a.index.compareTo(b.index));
  }
}

bool _sameList(List<String> a, List<String> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}
