import 'package:drift/drift.dart';

import '../domain/domain.dart';
import 'converters.dart';

// Schema completo v1. Owner: WP0 (modifiche solo via WP-H, vedi
// docs/ARCHITECTURE.md § Database). Le classi dati generate hanno suffisso
// `Row` per non collidere con i modelli di dominio.

// ---------------------------------------------------------------------------
// Catalogo (scrive WP-A)
// ---------------------------------------------------------------------------

/// Cache delle stampe Scryfall (TTL gestito da WP-A tramite [fetchedAt]).
@DataClassName('CachedCardRow')
@TableIndex(name: 'idx_cached_cards_name', columns: {#oracleName})
@TableIndex(
  name: 'idx_cached_cards_set_number',
  columns: {#setCode, #collectorNumber, #lang},
)
class CachedCards extends Table {
  TextColumn get scryfallId => text()();
  TextColumn get oracleId => text().nullable()();
  TextColumn get oracleName => text()();
  TextColumn get printedName => text().nullable()();
  TextColumn get setCode => text()();
  TextColumn get setName => text()();
  TextColumn get collectorNumber => text()();
  TextColumn get lang => textEnum<CardLanguage>()();
  TextColumn get rarity => textEnum<Rarity>()();
  TextColumn get colors =>
      text().map(const MtgColorsConverter()).withDefault(const Constant(''))();
  TextColumn get colorIdentity =>
      text().map(const MtgColorsConverter()).withDefault(const Constant(''))();
  TextColumn get typeLine => text().nullable()();
  TextColumn get manaCost => text().nullable()();
  RealColumn get cmc => real().withDefault(const Constant(0))();
  IntColumn get cardmarketId => integer().nullable()();
  BoolColumn get gameChanger => boolean().withDefault(const Constant(false))();
  TextColumn get imageSmall => text().nullable()();
  TextColumn get imageNormal => text().nullable()();
  TextColumn get imageArtCrop => text().nullable()();
  IntColumn get priceEur => integer().map(const MoneyConverter()).nullable()();
  IntColumn get priceEurFoil =>
      integer().map(const MoneyConverter()).nullable()();
  BoolColumn get hasNonFoil => boolean().withDefault(const Constant(true))();
  BoolColumn get hasFoil => boolean().withDefault(const Constant(false))();
  TextColumn get legalities => text()
      .map(const StringMapConverter())
      .withDefault(const Constant('{}'))();
  DateTimeColumn get releasedAt => dateTime().nullable()();

  /// JSON Scryfall originale (facoltativo, per debug/remapping).
  TextColumn get rawJson => text().nullable()();
  DateTimeColumn get fetchedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {scryfallId};
}

/// Indice locale dei nomi (`catalog/card-names`) per la ricerca fuzzy.
///
/// Chiave (`name`, `lang`): lo stesso nome stampato può esistere in più
/// lingue, e un nome stampato può coincidere con un nome oracle.
@DataClassName('CardNameRow')
@TableIndex(name: 'idx_card_names_normalized', columns: {#normalized})
@TableIndex(name: 'idx_card_names_oracle', columns: {#oracleName})
class CardNames extends Table {
  /// Nome come appare sulla carta (oracle inglese o `printed_name`).
  TextColumn get name => text()();

  /// Nome normalizzato (minuscolo, senza accenti/punteggiatura,
  /// `normalizeCardName`).
  TextColumn get normalized => text()();

  /// Lingua del nome: `en` per i nomi oracle (default), la lingua della
  /// stampa per i nomi stampati non inglesi.
  TextColumn get lang =>
      textEnum<CardLanguage>().withDefault(const Constant('en'))();

  /// Per i nomi stampati: il nome oracle corrispondente; `null` se [name] è
  /// già il nome oracle.
  TextColumn get oracleName => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {name, lang};
}

@DataClassName('CardSetRow')
class CardSets extends Table {
  TextColumn get code => text()();
  TextColumn get name => text()();
  DateTimeColumn get releasedAt => dateTime().nullable()();
  TextColumn get iconSvgUri => text().nullable()();
  IntColumn get cardCount => integer().withDefault(const Constant(0))();
  DateTimeColumn get fetchedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {code};
}

// ---------------------------------------------------------------------------
// Inventario (scrive WP-C; WP-B/E/F tramite InventoryRepository)
// ---------------------------------------------------------------------------

@DataClassName('StorageLocationRow')
class StorageLocations extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  TextColumn get kind => textEnum<StorageLocationKind>()();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  DateTimeColumn get createdAt => dateTime()();
}

@DataClassName('InventoryItemRow')
@TableIndex(name: 'idx_inventory_status', columns: {#status})
@TableIndex(name: 'idx_inventory_card_name', columns: {#cardName})
@TableIndex(name: 'idx_inventory_scryfall', columns: {#scryfallId})
@TableIndex(name: 'idx_inventory_location', columns: {#locationId})
@TableIndex(name: 'idx_inventory_deck', columns: {#deckId})
class InventoryItems extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// Id Scryfall della stampa. Nessuna FK verso [CachedCards]: la cache può
  /// essere invalidata, l'inventario no. Lo snapshot è in [printJson].
  TextColumn get scryfallId => text()();

  /// Nome oracle denormalizzato (ricerca e matching mazzi): salvare
  /// `CardPrint.oracleName`; il matching usa `cardNameKey` in Dart.
  TextColumn get cardName => text()();

  /// `CardPrint.toJson()` al momento dell'inserimento/ultimo refresh.
  TextColumn get printJson => text()();
  TextColumn get language => textEnum<CardLanguage>()();
  BoolColumn get foil => boolean().withDefault(const Constant(false))();
  TextColumn get condition => textEnum<Condition>()();
  IntColumn get locationId => integer().nullable().references(
    StorageLocations,
    #id,
    onDelete: KeyAction.setNull,
  )();
  IntColumn get page => integer().nullable()();
  IntColumn get quantity => integer().withDefault(const Constant(1))();
  TextColumn get status => textEnum<ItemStatus>()();
  IntColumn get askingPrice =>
      integer().map(const MoneyConverter()).nullable()();
  TextColumn get sellOn => text()
      .map(const MarketplaceSetConverter())
      .withDefault(const Constant('cardmarket,cardtrader'))();
  IntColumn get deckId => integer().nullable().references(
    Decks,
    #id,
    onDelete: KeyAction.setNull,
  )();
  TextColumn get notes => text().nullable()();
  DateTimeColumn get addedAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
}

// ---------------------------------------------------------------------------
// Mazzi (scrive WP-F)
// ---------------------------------------------------------------------------

@DataClassName('DeckRow')
class Decks extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  TextColumn get format => textEnum<DeckFormat>()();
  TextColumn get colors =>
      text().map(const MtgColorsConverter()).withDefault(const Constant(''))();
  TextColumn get commanderNames => text()
      .map(const StringListConverter())
      .withDefault(const Constant('[]'))();
  TextColumn get source => textEnum<DeckSource>()();
  TextColumn get sourceUrl => text().nullable()();
  IntColumn get bracket => integer().nullable()();
  BoolColumn get protectCards => boolean().withDefault(const Constant(true))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
}

@DataClassName('DeckEntryRow')
@TableIndex(name: 'idx_deck_entries_deck', columns: {#deckId})
class DeckEntries extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get deckId =>
      integer().references(Decks, #id, onDelete: KeyAction.cascade)();
  TextColumn get cardName => text()();
  IntColumn get quantity => integer().withDefault(const Constant(1))();
  TextColumn get section => textEnum<DeckSection>()();
  TextColumn get scryfallId => text().nullable()();
  TextColumn get setCode => text().nullable()();
  TextColumn get collectorNumber => text().nullable()();
  BoolColumn get foil => boolean().withDefault(const Constant(false))();
}

// ---------------------------------------------------------------------------
// Prezzi e commissioni (scrive WP-D)
// ---------------------------------------------------------------------------

/// Cache delle quotazioni per fonte. Le quotazioni sono sempre **NM**: il
/// moltiplicatore di condizione si applica dopo, nel `PriceSnapshot`
/// (per questo la condizione non è nella chiave unica).
@DataClassName('PriceQuoteRow')
class PriceQuotes extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get source => textEnum<PriceSource>()();

  /// Chiave carta: id Scryfall, oppure `cm:<idProduct>` per il price guide.
  TextColumn get cardKey => text()();
  BoolColumn get foil => boolean().withDefault(const Constant(false))();
  IntColumn get low => integer().map(const MoneyConverter()).nullable()();
  IntColumn get trend => integer().map(const MoneyConverter()).nullable()();
  IntColumn get avgRecent => integer().map(const MoneyConverter()).nullable()();
  IntColumn get avg1 => integer().map(const MoneyConverter()).nullable()();
  IntColumn get avg7 => integer().map(const MoneyConverter()).nullable()();
  IntColumn get avg30 => integer().map(const MoneyConverter()).nullable()();
  DateTimeColumn get fetchedAt => dateTime()();

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {source, cardKey, foil},
  ];
}

/// Price guide Cardmarket (una riga per idProduct), sostituito ogni giorno.
@DataClassName('PriceGuideRow')
class CardmarketPriceGuide extends Table {
  IntColumn get idProduct => integer()();
  IntColumn get low => integer().map(const MoneyConverter()).nullable()();
  IntColumn get trend => integer().map(const MoneyConverter()).nullable()();
  IntColumn get avg => integer().map(const MoneyConverter()).nullable()();
  IntColumn get avg1 => integer().map(const MoneyConverter()).nullable()();
  IntColumn get avg7 => integer().map(const MoneyConverter()).nullable()();
  IntColumn get avg30 => integer().map(const MoneyConverter()).nullable()();
  IntColumn get lowFoil => integer().map(const MoneyConverter()).nullable()();
  IntColumn get trendFoil => integer().map(const MoneyConverter()).nullable()();
  IntColumn get avgFoil => integer().map(const MoneyConverter()).nullable()();
  IntColumn get avg1Foil => integer().map(const MoneyConverter()).nullable()();
  IntColumn get avg7Foil => integer().map(const MoneyConverter()).nullable()();
  IntColumn get avg30Foil => integer().map(const MoneyConverter()).nullable()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {idProduct};
}

/// Tabella commissioni (seed con [FeeTable.defaults] alla creazione).
@DataClassName('MarketplaceFeeRow')
class MarketplaceFees extends Table {
  TextColumn get marketplace => textEnum<Marketplace>()();
  IntColumn get percentBp => integer()();
  IntColumn get fixedFee =>
      integer().map(const MoneyConverter()).withDefault(const Constant(0))();
  IntColumn get minFee =>
      integer().map(const MoneyConverter()).withDefault(const Constant(0))();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {marketplace};
}

// ---------------------------------------------------------------------------
// Marketplace e annunci (scrive WP-E)
// ---------------------------------------------------------------------------

@DataClassName('ListingRow')
@TableIndex(name: 'idx_listings_item', columns: {#inventoryItemId})
@TableIndex(name: 'idx_listings_external', columns: {#marketplace, #externalId})
class Listings extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get inventoryItemId =>
      integer().references(InventoryItems, #id, onDelete: KeyAction.cascade)();
  TextColumn get marketplace => textEnum<Marketplace>()();
  IntColumn get price => integer().map(const MoneyConverter())();
  IntColumn get quantity => integer().withDefault(const Constant(1))();
  TextColumn get status => textEnum<ListingStatus>()();
  TextColumn get externalId => text().nullable()();

  /// Payload inviato (dry-run / pubblicazione), per debug.
  TextColumn get payloadJson => text().nullable()();
  TextColumn get errorMessage => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
}

/// Vendite registrate. Idempotenza del polling ordini (WP-E): prima di
/// inserire verificare (`marketplace`, `external_order_id`, `card_name`).
@DataClassName('SaleEventRow')
@TableIndex(
  name: 'idx_sale_events_order',
  columns: {#marketplace, #externalOrderId},
)
@TableIndex(name: 'idx_sale_events_resolved', columns: {#resolved})
class SaleEvents extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get marketplace => textEnum<Marketplace>()();
  TextColumn get externalOrderId => text().nullable()();
  IntColumn get inventoryItemId => integer().nullable().references(
    InventoryItems,
    #id,
    onDelete: KeyAction.setNull,
  )();
  TextColumn get cardName => text()();
  IntColumn get quantity => integer().withDefault(const Constant(1))();
  IntColumn get unitPrice => integer().map(const MoneyConverter()).nullable()();
  DateTimeColumn get soldAt => dateTime()();
  BoolColumn get resolved => boolean().withDefault(const Constant(false))();
  DateTimeColumn get resolvedAt => dateTime().nullable()();
}

/// Mappatura stampa Scryfall → blueprint CardTrader (cache).
@DataClassName('CardTraderBlueprintRow')
class CardTraderBlueprints extends Table {
  TextColumn get scryfallId => text()();
  IntColumn get blueprintId => integer()();
  IntColumn get expansionId => integer().nullable()();
  DateTimeColumn get fetchedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {scryfallId};
}

// ---------------------------------------------------------------------------
// IA (scrive WP-G)
// ---------------------------------------------------------------------------

/// Ultime idee generate (per non richiamare l'IA a ogni apertura).
@DataClassName('AiDeckIdeaRow')
class AiDeckIdeas extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// `DeckIdeaRequest.toJson()`.
  TextColumn get requestJson => text()();

  /// `DeckIdea.toJson()`.
  TextColumn get ideaJson => text()();
  TextColumn get modelId => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
}

// ---------------------------------------------------------------------------
// Trasversali (WP0 / WP-H)
// ---------------------------------------------------------------------------

/// Voci "Da fare" nascoste dall'utente (per id stabile `fonte:chiave`).
@DataClassName('TodoDismissalRow')
class TodoDismissals extends Table {
  TextColumn get todoId => text()();
  DateTimeColumn get dismissedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {todoId};
}

/// Impostazioni chiave/valore (vedi `SettingsKeys`).
@DataClassName('AppSettingRow')
class AppSettings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column<Object>> get primaryKey => {key};
}
