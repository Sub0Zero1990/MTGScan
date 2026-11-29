import 'package:freezed_annotation/freezed_annotation.dart';

import 'card_print.dart';
import 'enums.dart';
import 'money.dart';

part 'deck.freezed.dart';
part 'deck.g.dart';

@freezed
abstract class Deck with _$Deck {
  const factory Deck({
    required int id,
    required String name,
    @Default(DeckFormat.commander) DeckFormat format,
    @Default(<MtgColor>[]) List<MtgColor> colors,
    @Default(<String>[]) List<String> commanderNames,
    @Default(DeckSource.manual) DeckSource source,
    String? sourceUrl,

    /// Bracket Commander stimato (1..5), `null` se non calcolato.
    int? bracket,

    /// Se `true` le copie richieste dal mazzo non vengono mai pubblicate.
    @Default(true) bool protectCards,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) = _Deck;

  factory Deck.fromJson(Map<String, dynamic> json) => _$DeckFromJson(json);
}

@freezed
abstract class DeckDraft with _$DeckDraft {
  const factory DeckDraft({
    required String name,
    @Default(DeckFormat.commander) DeckFormat format,
    @Default(<MtgColor>[]) List<MtgColor> colors,
    @Default(<String>[]) List<String> commanderNames,
    @Default(DeckSource.manual) DeckSource source,
    String? sourceUrl,
    int? bracket,
    @Default(true) bool protectCards,
  }) = _DeckDraft;

  factory DeckDraft.fromJson(Map<String, dynamic> json) =>
      _$DeckDraftFromJson(json);
}

/// Una riga della lista del mazzo. Il matching con l'inventario avviene
/// per [cardName] (nome oracle) a prescindere dalla stampa.
@freezed
abstract class DeckEntry with _$DeckEntry {
  const factory DeckEntry({
    required int id,
    required int deckId,
    required String cardName,
    @Default(1) int quantity,
    @Default(DeckSection.mainboard) DeckSection section,
    String? scryfallId,
    String? setCode,
    String? collectorNumber,
    @Default(false) bool foil,
  }) = _DeckEntry;

  factory DeckEntry.fromJson(Map<String, dynamic> json) =>
      _$DeckEntryFromJson(json);
}

@freezed
abstract class DeckEntryDraft with _$DeckEntryDraft {
  const factory DeckEntryDraft({
    required String cardName,
    @Default(1) int quantity,
    @Default(DeckSection.mainboard) DeckSection section,
    String? scryfallId,
    String? setCode,
    String? collectorNumber,
    @Default(false) bool foil,
  }) = _DeckEntryDraft;

  factory DeckEntryDraft.fromJson(Map<String, dynamic> json) =>
      _$DeckEntryDraftFromJson(json);
}

/// Una carta mancante per completare un mazzo o un'idea.
@freezed
abstract class MissingCard with _$MissingCard {
  const factory MissingCard({
    required String cardName,
    required int quantity,

    /// Stampa suggerita (la più economica o quella indicata nella lista).
    CardPrint? cardPrint,

    /// Prezzo unitario stimato per marketplace.
    @Default(<Marketplace, Money>{}) Map<Marketplace, Money> unitPrice,
  }) = _MissingCard;

  factory MissingCard.fromJson(Map<String, dynamic> json) =>
      _$MissingCardFromJson(json);
}

/// Stato di completamento di un mazzo rispetto all'inventario.
@freezed
abstract class DeckCompletion with _$DeckCompletion {
  const factory DeckCompletion({
    /// `null` per le idee IA non ancora salvate.
    int? deckId,

    /// Copie richieste (somma quantità, sezioni commander+mainboard).
    required int requiredCount,

    /// Copie richieste già possedute.
    required int ownedCount,
    @Default(<MissingCard>[]) List<MissingCard> missing,

    /// Costo per completare, per marketplace.
    @Default(<Marketplace, Money>{}) Map<Marketplace, Money> costByMarketplace,

    /// Copie possedute che sono attualmente "da vendere" (nota IA
    /// "9 sono negli annunci: conviene tenerle").
    @Default(0) int ownedButListed,
  }) = _DeckCompletion;

  const DeckCompletion._();

  factory DeckCompletion.fromJson(Map<String, dynamic> json) =>
      _$DeckCompletionFromJson(json);

  int get missingCount => missing.fold(0, (s, m) => s + m.quantity);
  bool get isComplete => missingCount == 0;

  /// Progresso 0..1 per le barre.
  double get progress => requiredCount == 0 ? 1 : ownedCount / requiredCount;

  /// Marketplace più conveniente, se ci sono prezzi.
  Marketplace? get cheapestMarketplace {
    if (costByMarketplace.isEmpty) return null;
    return costByMarketplace.entries
        .reduce((a, b) => a.value <= b.value ? a : b)
        .key;
  }

  Money? get cheapestCost => cheapestMarketplace == null
      ? null
      : costByMarketplace[cheapestMarketplace];
}

/// Esito del parsing / import di una lista mazzo (WP-F).
@freezed
abstract class DeckImportResult with _$DeckImportResult {
  const factory DeckImportResult({
    String? name,
    DeckFormat? format,
    @Default(<DeckEntryDraft>[]) List<DeckEntryDraft> entries,

    /// Righe non interpretate (mostrate all'utente).
    @Default(<String>[]) List<String> unparsedLines,
    @Default(DeckSource.text) DeckSource source,
    String? sourceUrl,
  }) = _DeckImportResult;

  const DeckImportResult._();

  factory DeckImportResult.fromJson(Map<String, dynamic> json) =>
      _$DeckImportResultFromJson(json);

  int get cardCount => entries.fold(0, (s, e) => s + e.quantity);
}
