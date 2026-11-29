import 'package:freezed_annotation/freezed_annotation.dart';

import 'enums.dart';
import 'money.dart';

part 'card_print.freezed.dart';
part 'card_print.g.dart';

/// Una specifica stampa di una carta (un oggetto "card" di Scryfall).
@freezed
abstract class CardPrint with _$CardPrint {
  const factory CardPrint({
    /// `id` Scryfall della stampa (UUID). Chiave primaria ovunque.
    required String scryfallId,

    /// `oracle_id` Scryfall: uguale per tutte le stampe della stessa carta.
    String? oracleId,

    /// Nome oracle in inglese (`name`). Si usa per il matching dei mazzi.
    required String oracleName,

    /// Nome stampato nella lingua della stampa (`printed_name`), se diverso.
    String? printedName,

    /// Codice set Scryfall in minuscolo (`wot`).
    required String setCode,

    /// Nome del set (`Enchanting Tales`).
    required String setName,

    /// Collector number come stringa (`23`, `23★`, `123a`).
    required String collectorNumber,
    @Default(CardLanguage.en) CardLanguage lang,
    @Default(Rarity.common) Rarity rarity,
    @Default(<MtgColor>[]) List<MtgColor> colors,
    @Default(<MtgColor>[]) List<MtgColor> colorIdentity,
    String? typeLine,
    String? manaCost,

    /// Mana value (Scryfall `cmc`). Non è un importo: il double è ammesso.
    @Default(0) double cmc,

    /// `cardmarket_id` Scryfall (idProduct di Cardmarket).
    int? cardmarketId,

    /// `game_changer` Scryfall, per il bracket Commander.
    @Default(false) bool gameChanger,
    String? imageSmall,
    String? imageNormal,
    String? imageArtCrop,

    /// `prices.eur` (trend Cardmarket) al momento del fetch.
    Money? priceEur,

    /// `prices.eur_foil`.
    Money? priceEurFoil,
    @Default(true) bool hasNonFoil,
    @Default(false) bool hasFoil,

    /// `legalities` Scryfall: formato → `legal` / `not_legal` / `banned` / `restricted`.
    @Default(<String, String>{}) Map<String, String> legalities,
    DateTime? releasedAt,
  }) = _CardPrint;

  const CardPrint._();

  factory CardPrint.fromJson(Map<String, dynamic> json) =>
      _$CardPrintFromJson(json);

  /// Nome da mostrare: il nome stampato se presente, altrimenti l'oracle.
  String get displayName => printedName ?? oracleName;

  /// Codice set maiuscolo per la UI (`WOT`).
  String get setLabel => setCode.toUpperCase();

  /// Prezzo Scryfall di riferimento per foil/non foil.
  Money? scryfallPrice({required bool foil}) => foil ? priceEurFoil : priceEur;
}

/// Un set (espansione) di Scryfall.
@freezed
abstract class MtgSet with _$MtgSet {
  const factory MtgSet({
    required String code,
    required String name,
    DateTime? releasedAt,
    String? iconSvgUri,
    @Default(0) int cardCount,
  }) = _MtgSet;

  factory MtgSet.fromJson(Map<String, dynamic> json) => _$MtgSetFromJson(json);
}
