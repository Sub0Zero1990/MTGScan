import 'package:json_annotation/json_annotation.dart';

// Enum di dominio condivisi. Le etichette italiane NON stanno qui ma nel
// file ARB core (vedi `lib/core/l10n/labels.dart`); qui restano solo codici
// stabili e mappature verso i servizi esterni.

/// Scala condizioni MT..PO (identica a quella di Cardmarket).
///
/// JSON e CSV usano [code] (`'NM'`); il DB usa il nome dell'enum.
@JsonEnum(valueField: 'code')
enum Condition {
  mint('MT', cardmarketId: 1, cardTraderName: 'Mint'),
  nearMint('NM', cardmarketId: 2, cardTraderName: 'Near Mint'),
  excellent('EX', cardmarketId: 3, cardTraderName: 'Slightly Played'),
  good('GD', cardmarketId: 4, cardTraderName: 'Moderately Played'),
  lightPlayed('LP', cardmarketId: 5, cardTraderName: 'Played'),
  played('PL', cardmarketId: 6, cardTraderName: 'Heavily Played'),
  poor('PO', cardmarketId: 7, cardTraderName: 'Poor');

  const Condition(
    this.code, {
    required this.cardmarketId,
    required this.cardTraderName,
  });

  /// Codice breve mostrato in UI e usato nel CSV Cardmarket: `NM`.
  final String code;

  /// Id numerico della condizione su Cardmarket (1 = MT … 7 = PO).
  final int cardmarketId;

  /// Valore della proprietà `condition` di CardTrader API v2.
  /// Da verificare in WP-E contro la documentazione ufficiale.
  final String cardTraderName;

  /// Condizione stimata di default quando si scansiona una carta.
  static const Condition defaultScanned = Condition.nearMint;

  static Condition fromCode(String code) {
    final upper = code.trim().toUpperCase();
    return Condition.values.firstWhere(
      (c) => c.code == upper,
      orElse: () => throw ArgumentError.value(code, 'code', 'Condizione'),
    );
  }

  static Condition? tryFromCode(String? code) {
    if (code == null) return null;
    final upper = code.trim().toUpperCase();
    for (final c in Condition.values) {
      if (c.code == upper) return c;
    }
    return null;
  }

  static Condition fromCardTrader(String name) {
    final lower = name.trim().toLowerCase();
    return Condition.values.firstWhere(
      (c) => c.cardTraderName.toLowerCase() == lower,
      orElse: () => throw ArgumentError.value(name, 'name', 'CardTrader'),
    );
  }

  static Condition fromCardmarketId(int id) => Condition.values.firstWhere(
    (c) => c.cardmarketId == id,
    orElse: () => throw ArgumentError.value(id, 'id', 'Cardmarket'),
  );

  /// `true` se questa condizione è migliore o uguale a [other].
  bool isAtLeast(Condition other) => index <= other.index;
}

/// Stato di una riga d'inventario.
enum ItemStatus {
  /// Da vendere (giallo).
  toSell,

  /// Da tenere (grigio).
  toKeep,

  /// Nel mazzo, protetta dagli annunci (blu).
  inDeck,

  /// Scansionata a raffica, in attesa di conferma.
  pendingConfirm,

  /// Lotto bulk (scansione "Lotto" o carte sotto soglia).
  bulk,

  /// Venduta (resta in inventario come storico; esclusa dai conteggi).
  sold;

  /// Stati che contano come "carte possedute" (esclude [sold]).
  static const Set<ItemStatus> owned = {
    toSell,
    toKeep,
    inDeck,
    pendingConfirm,
    bulk,
  };
}

enum Marketplace {
  cardtrader('CardTrader'),
  cardmarket('Cardmarket');

  const Marketplace(this.displayName);

  /// Nome proprio del marketplace (non tradotto).
  final String displayName;
}

/// Strategia di prezzo degli annunci (WP-D implementa il calcolo).
enum PricingStrategy {
  /// Rapida: sotto il prezzo più basso.
  quick,

  /// Mercato: al trend.
  market,

  /// Massimo: sopra il trend.
  max,
}

/// Lingua di stampa. [code] è il codice Scryfall.
@JsonEnum(valueField: 'code')
enum CardLanguage {
  en('en', 'EN', cardmarketId: 1, cardTraderCode: 'en', latin: true),
  it('it', 'IT', cardmarketId: 5, cardTraderCode: 'it', latin: true),
  fr('fr', 'FR', cardmarketId: 2, cardTraderCode: 'fr', latin: true),
  de('de', 'DE', cardmarketId: 3, cardTraderCode: 'de', latin: true),
  es('es', 'ES', cardmarketId: 4, cardTraderCode: 'es', latin: true),
  pt('pt', 'PT', cardmarketId: 8, cardTraderCode: 'pt', latin: true),
  ja('ja', 'JP', cardmarketId: 7, cardTraderCode: 'jp', latin: false),
  ko('ko', 'KR', cardmarketId: 10, cardTraderCode: 'kr', latin: false),
  ru('ru', 'RU', cardmarketId: 9, cardTraderCode: 'ru', latin: false),
  zhs('zhs', 'ZHS', cardmarketId: 6, cardTraderCode: 'zh-CN', latin: false),
  zht('zht', 'ZHT', cardmarketId: 11, cardTraderCode: 'zh-TW', latin: false);

  const CardLanguage(
    this.code,
    this.shortLabel, {
    required this.cardmarketId,
    required this.cardTraderCode,
    required this.latin,
  });

  /// Codice lingua Scryfall (`en`, `it`, `zhs`…).
  final String code;

  /// Etichetta breve mostrata nelle righe lista: `EN`, `IT`.
  final String shortLabel;

  /// Id lingua di Cardmarket (1 = inglese, 5 = italiano…).
  final int cardmarketId;

  /// Valore `mtg_language` di CardTrader. Da verificare in WP-E.
  final String cardTraderCode;

  /// Alfabeto latino: le uniche lingue riconosciute dall'OCR (WP-B).
  final bool latin;

  static CardLanguage? tryFromCode(String? code) {
    if (code == null) return null;
    final lower = code.trim().toLowerCase();
    for (final l in CardLanguage.values) {
      if (l.code == lower || l.shortLabel.toLowerCase() == lower) return l;
    }
    return null;
  }

  static CardLanguage fromCode(String code) =>
      tryFromCode(code) ??
      (throw ArgumentError.value(code, 'code', 'Lingua sconosciuta'));
}

/// Colori di Magic in ordine WUBRG.
@JsonEnum(valueField: 'symbol')
enum MtgColor {
  white('W'),
  blue('U'),
  black('B'),
  red('R'),
  green('G');

  const MtgColor(this.symbol);

  final String symbol;

  static MtgColor? tryFromSymbol(String symbol) {
    final upper = symbol.trim().toUpperCase();
    for (final c in MtgColor.values) {
      if (c.symbol == upper) return c;
    }
    return null;
  }

  /// `"WUG"` → `[white, blue, green]` (ignora simboli sconosciuti, ordina WUBRG).
  static List<MtgColor> parseSymbols(String symbols) {
    final out = <MtgColor>{};
    for (final ch in symbols.split('')) {
      final c = tryFromSymbol(ch);
      if (c != null) out.add(c);
    }
    return out.toList()..sort((a, b) => a.index.compareTo(b.index));
  }

  /// `[green, white]` → `"WG"` (ordinato WUBRG).
  static String toSymbols(Iterable<MtgColor> colors) {
    final list = colors.toSet().toList()
      ..sort((a, b) => a.index.compareTo(b.index));
    return list.map((c) => c.symbol).join();
  }
}

enum Rarity {
  common,
  uncommon,
  rare,
  mythic,
  special,
  bonus;

  static Rarity fromScryfall(String? value) => switch (value) {
    'common' => common,
    'uncommon' => uncommon,
    'rare' => rare,
    'mythic' => mythic,
    'bonus' => bonus,
    _ => special,
  };
}

enum DeckFormat {
  commander,
  modern,
  standard,
  pioneer,
  legacy,
  vintage,
  pauper,
  brawl,
  other;

  /// Chiave del formato nel campo `legalities` di Scryfall.
  String get scryfallKey => name;

  /// Numero di carte tipico del mazzo principale (per i progressi).
  int get typicalSize => switch (this) {
    commander => 100,
    brawl => 60,
    _ => 60,
  };
}

enum DeckSection { commander, mainboard, sideboard, maybeboard }

/// Provenienza di un mazzo.
enum DeckSource { manual, text, moxfield, ai }

enum StorageLocationKind { binder, box, deck, other }

enum ListingStatus { draft, published, sold, removed, failed }

/// Fonte di una quotazione.
enum PriceSource {
  /// `prices.eur` / `eur_foil` di Scryfall (trend Cardmarket).
  scryfall,

  /// Price guide JSON pubblico di Cardmarket.
  cardmarketGuide,

  /// Prezzi del marketplace CardTrader.
  cardtrader,

  /// Inserito a mano.
  manual,
}

/// Tipologia di voce "Da fare" in Home (determina l'icona).
enum TodoKind {
  /// Carte da confermare dalla scansione a raffica.
  confirmScans,

  /// Vendita su un marketplace: rimuovere l'annuncio dall'altro.
  removeListing,

  /// Mazzo con carte mancanti.
  deckMissing,

  /// Generica.
  info,
}

/// Modalità dello scanner.
enum ScanMode {
  /// Singola: risultato con Correggi / Conferma.
  single,

  /// Raffica: coda, conferma successiva.
  burst,

  /// Lotto: tutto nel lotto bulk, nessuna conferma.
  lot;

  static ScanMode fromName(String? name) => ScanMode.values.firstWhere(
    (m) => m.name == name,
    orElse: () => ScanMode.single,
  );
}
