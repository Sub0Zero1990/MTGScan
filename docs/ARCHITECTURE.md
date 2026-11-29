# MTG Scanner – Architettura, contratti e ownership

Documento di riferimento per i work package A–H. Descrive come è fatto lo
scheletro creato in WP0 e **quali file può toccare ciascun package**, così che
A–G lavorino in parallelo (worktree separate) senza conflitti.

> Regola d'oro: ogni package modifica **solo** i file elencati come suoi nella
> sezione [Ownership](#5-ownership-per-package). Tutto il resto è in sola
> lettura. Se serve cambiare un file condiviso, lo si segnala nella PR e lo
> integra WP-H.

---

## 1. Stack e versioni

| Ambito | Scelta |
|---|---|
| SDK | Flutter 3.50.1 / Dart 3.14 (`environment: sdk ^3.14.0`) |
| UI | **`package:material_ui/material_ui.dart`** e `package:cupertino_ui/cupertino_ui.dart`. In Flutter 3.50 `package:flutter/material.dart` è deprecato: non importarlo (l'analyzer segnalerebbe `deprecated_member_use`). |
| Stato / DI | `flutter_riverpod` 3.x, provider scritti a mano (niente generatore) |
| Navigazione | `go_router` 18 con `StatefulShellRoute.indexedStack` |
| DB | `drift` 2.35 + `drift_flutter` (sqlite3 3.x incluso tramite build hooks: `sqlite3_flutter_libs` è EOL e non serve) |
| Rete | `dio` (+ `http_mock_adapter` nei test) |
| Modelli | `freezed` 4 + `json_serializable` |
| Segreti | `flutter_secure_storage` |
| Altri | `camera`, `google_mlkit_text_recognition`, `flutter_web_auth_2`, `share_plus`, `path_provider`, `crypto`, `intl`, `collection` |
| Test | `flutter_test`, `mocktail`, `http_mock_adapter`, Drift in memoria (`NativeDatabase.memory()`, richiede `libsqlite3` sulla macchina) |

**Tutte** le dipendenze previste da A–H sono già in `pubspec.yaml`. Aggiungerne
di nuove è un cambio a un file condiviso: chiederlo a WP-H.

## 2. Struttura delle cartelle

```
lib/
  main.dart, app.dart              WP0/H – avvio, MaterialApp.router
  core/
    domain/        modelli condivisi (freezed) + Money + enum      [WP0, sola lettura]
    contracts/     interfacce astratte dei servizi                   [WP0, sola lettura]
    db/            schema Drift completo, converter, connessione     [WP0 → WP-H]
    di/            provider Riverpod, UN FILE PER PACKAGE            [vedi §5]
    fakes/         fake in memoria + DemoData                        [WP0, sola lettura]
    platform/      SecureStore e SettingsStore reali                 [WP0 → WP-H]
    router/        routes.dart, app_router.dart, app_shell.dart      [WP0 → WP-H]
    l10n/          ARB core + registro dei delegate                  [WP0 → WP-H]
    theme/         design token, tipografia, ThemeData               [WP0, sola lettura]
    widgets/       widget condivisi (design system)                  [WP0, sola lettura]
    utils/         stream helper, normalizzazione nomi               [WP0, sola lettura]
  features/<area>/
    l10n/          <area>_it.arb + generated/                        [owner dell'area]
    presentation/  schermate e widget dell'area                      [owner dell'area]
    data/          implementazioni concrete, DAO Drift, client HTTP  [owner dell'area]
    application/   logica/controller/provider di UI dell'area        [owner dell'area]
test/
  flutter_test_config.dart         font reali + comparatore golden   [WP0]
  helpers/test_app.dart            pumpTestApp, pumpLocalized, DB    [WP0]
  fakes/fakes.dart                 entry point dei fake per i test   [WP0]
  core/ app/ goldens/              test di WP0
  features/<area>/                 test dell'area                    [owner dell'area]
assets/fonts/                      Inter + Space Grotesk (OFL)       [WP0]
drift_schemas/                     dump JSON degli schemi Drift      [WP0 → WP-H]
tool/gen_l10n.sh, tool/codegen.sh  generazione codice                [WP0]
```

Le cartelle `data/` e `application/` non esistono ancora: le crea l'owner.

## 3. Regole trasversali

### 3.1 Soldi: interi in centesimi
- Tipo unico: `Money` (`lib/core/domain/money.dart`), valore `cents` intero, solo EUR.
- **Mai `double` per importi.** Percentuali e moltiplicatori sono in
  *basis point* (`10000 = 100%`): `price.applyBasisPoints(9000)`.
- Arrotondamenti: `multiplyRatio`, `applyBasisPoints`, `roundToStep` con
  `MoneyRounding.halfUp` (default) / `up` / `down`.
- Formato: `Money(3850).format()` → `38,50 €` (spazio normale prima di `€`,
  punto per le migliaia). `format(symbol: false)` → `38,50`.
- Parsing input utente: `Money.parse('38,50')` / `Money.tryParse(...)`.
- JSON: intero (centesimi). DB: colonna `INTEGER` con `MoneyConverter`.

### 3.2 Condizioni (`Condition`)
Scala `MT, NM, EX, GD, LP, PL, PO` (enum `mint … poor`, in quest'ordine).

| Enum | `code` | `cardmarketId` | `cardTraderName` (da verificare in WP-E) |
|---|---|---|---|
| mint | MT | 1 | Mint |
| nearMint | NM | 2 | Near Mint |
| excellent | EX | 3 | Slightly Played |
| good | GD | 4 | Moderately Played |
| lightPlayed | LP | 5 | Played |
| played | PL | 6 | Heavily Played |
| poor | PO | 7 | Poor |

- Default di scansione: `Condition.defaultScanned` (NM, "stimata: controlla tu").
- JSON/CSV usano `code`; il DB usa il nome dell'enum.
- Etichette estese localizzate: `context.l10n.condition(c)`.

### 3.3 Stato delle righe (`ItemStatus`)
`toSell` (Da vendere, giallo), `toKeep` (Da tenere, grigio), `inDeck` (In
mazzo, blu, con `deckId`), `pendingConfirm` (raffica da confermare), `bulk`
(lotto), **`sold`** (venduta: resta come storico, esclusa dai conteggi).
`ItemStatus.owned` = tutti tranne `sold`. Colori: `AppColors.status(s)`;
badge: `StatusBadge(status: s)`.

### 3.4 Lingue, colori, altri enum
- `CardLanguage` (codice Scryfall in `code`, `shortLabel` `EN`/`IT`,
  `cardmarketId`, `cardTraderCode`, `latin`). OCR solo per `latin == true`.
- `MtgColor` in ordine WUBRG (`parseSymbols('WUG')`, `toSymbols`).
- `Marketplace` (`cardtrader`, `cardmarket`), `PricingStrategy`
  (`quick`=Rapida, `market`=Mercato, `max`=Massimo), `DeckFormat`,
  `DeckSection`, `DeckSource`, `ListingStatus`, `PriceSource`, `TodoKind`,
  `ScanMode` (`single`/`burst`/`lot`).
- Le etichette italiane degli enum stanno nell'ARB core, non negli enum:
  `context.l10n.itemStatus(s)`, `.language(l)`, `.pricingStrategy(s)`,
  `.deckFormat(f)`, `.locationShort(loc, page)` (`Binder 2, p. 14`).

### 3.5 Matching per nome
Inventario ↔ mazzi ↔ IA si confrontano per **nome oracle**, a prescindere
dalla stampa, con `cardNameKey(name)` (minuscolo, spazi normalizzati). Per
ricerche fuzzy: `normalizeCardName` (`lib/core/utils/text.dart`).

### 3.6 UI
- Solo token di `lib/core/theme/` (`AppColors`, `AppSpacing`, `AppRadius`,
  `AppSizes`, `AppTextStyles`) o `Theme.of(context)`: niente colori o font
  letterali nelle feature.
- Font: **Space Grotesk** per titoli e importi (`AppTextStyles.screenTitle`,
  `amountHero`, `titleLarge`, `amount`), **Inter** per il resto.
- Widget condivisi (`lib/core/widgets/widgets.dart`): `PrimaryButton`,
  `SecondaryButton`, `InkButton`, `AppTextButton`, `AppCard`,
  `CardThumbnail`, `StatusBadge`/`AppBadge`, `AppSegmentedControl`,
  `AppChip`, `AppProgressBar`, `SegmentedProgressBar`, `AppListRow`,
  `ColorDots`, `IconTile`, `InfoBanner`, `SectionHeader`, `AppSearchField`,
  `ScreenTitle`, `DetailHeader`, `DetailBackRow`, `AsyncValueView`,
  `PlaceholderScreen`. Riferimento visivo:
  `test/goldens/goldens/design_system.png`.
- Un widget che serve a una sola feature resta nella feature. Se un widget
  dovrebbe diventare condiviso, lo si duplica nella feature e si segnala a
  WP-H.

## 4. Contratti (`lib/core/contracts/`)

Interfacce `abstract interface class`. Firme congelate: cambiarle richiede
WP-H. Ogni interfaccia ha un fake in `lib/core/fakes/` e un provider in
`lib/core/di/`.

| Interfaccia | Owner | Metodi principali | Fake | Provider |
|---|---|---|---|---|
| `CatalogRepository` | A | `printById`, `printsByIds`, `printBySetAndNumber(set, number, language:)`, `printsOfName(name, language:)`, `suggestNames(query, limit:)`, `bestPrintForName`, `resolveNames(names)`, `isKnownCardName`, `sets`, `refreshNameIndex` | `FakeCatalogRepository` | `catalogRepositoryProvider` |
| `CardRecognizer` | B | `recognitions` (stream di `RecognizedCard`), `isRunning`, `start`, `stop`, `setTorch(enabled:)`, `dispose` | `FakeCardRecognizer` (`emit`, `emitNext`, `autoPlayInterval`) | `cardRecognizerProvider` (autoDispose) |
| `InventoryRepository` | C | `watchItems(filter)`, `getItems`, `watchItem`, `getItem`, `addItem(draft)` (merge), `addItems`, `updateItem`, `setStatus`, `adjustQuantity`, `deleteItem`, `watchStats`, `ownedCountsByName(statuses:)`, posizioni (`watchLocations`, `getLocations`, `addLocation`, `updateLocation`, `deleteLocation`) | `FakeInventoryRepository` | `inventoryRepositoryProvider` |
| `BackupService` | C | `exportJson`, `importJson` | `FakeBackupService` | `backupServiceProvider` |
| `PriceService` | D | `snapshot(card, foil:, condition:)` → `PriceSnapshot` (low/trend/avgRecent), `snapshotsForItems`, `quotes`, `suggestedPrice(snapshot, strategy)`, `watchConditionMultipliers`, `saveConditionMultipliers`, `refreshPriceGuide` | `FakePriceService` | `priceServiceProvider` |
| `FeeCalculator` | D | `watchTable`, `currentTable`, `saveTable`, `estimate(table, marketplace, gross)` → `FeeEstimate` | `FakeFeeCalculator` | `feeCalculatorProvider` |
| `CardTraderClient` | E | `isConnected`, `connect(token)` (verifica `/info`), `disconnect`, `info`, `marketQuote(card, foil:, condition:)` (usato da D), `previewListings` (dry-run), `publishListings`, `ordersSince` | `FakeCardTraderClient` | `cardTraderClientProvider` |
| `CardmarketExporter` | E | `exportStock(requests)` → `ExportFile` | `FakeCardmarketExporter` | `cardmarketExporterProvider` |
| `ListingPlanner` | E | `watchPlan(strategy)` → `SellPlan` (righe, esclusioni mazzo, lotto bulk, totale, netto). Usato anche dalla Home (card "Pronte da vendere"). | `FakeListingPlanner` | `listingPlannerProvider` |
| `ListingRepository` | E | `watchListings`, `listingsForItem`, `saveListing` (id 0 = nuovo), `updateStatus` | `FakeListingRepository` | `listingRepositoryProvider` |
| `SalesRepository` | E | `watchSales(unresolvedOnly:)`, `recordSale`, `markResolved` | `FakeSalesRepository` | `salesRepositoryProvider` |
| `DeckRepository` | F | `watchDecks`, `getDecks`, `watchDeck`, `getDeck`, `watchEntries`, `getEntries`, `createDeck(draft, entries)`, `updateDeck`, `replaceEntries`, `deleteDeck`, `protectedRequirements()` → `Map<nomeKey, DeckRequirement>` | `FakeDeckRepository` | `deckRepositoryProvider` |
| `DeckCompletionService` | F | `watchDeckCompletion(deckId)`, `completionFor(entries)` → `DeckCompletion` | `FakeDeckCompletionService` | `deckCompletionServiceProvider` |
| `DeckImporter` | F | `parseText`, `importFromUrl` (lancia `DeckImportException(suggestPaste:)`), `isSupportedUrl` | `FakeDeckImporter` | `deckImporterProvider` |
| `AiConnectionService` | G | `watchStatus`, `status`, `connect` (OAuth PKCE), `disconnect`, `models`, `selectModel` | `FakeAiConnectionService` | `aiConnectionServiceProvider` |
| `AiDeckAdvisor` | G | `suggestIdeas(DeckIdeaRequest)` → `List<DeckIdea>` (nomi validati, completamento calcolato in locale) | `FakeAiDeckAdvisor` | `aiDeckAdvisorProvider` |
| `SecureStore` | WP0/H | `read`, `write`, `delete`; chiavi in `SecureKeys` (`cardTraderToken`, `openRouterKey`) | `FakeSecureStore` (reale: `FlutterSecureStore`) | `secureStoreProvider` |
| `SettingsStore` | WP0/H | `getString`, `watchString`, `setString` (JSON per i tipi complessi); chiavi note in `SettingsKeys`, nuove chiavi con prefisso del package (`pricing.…`) nel codice del package | `FakeSettingsStore` (reale: `DriftSettingsStore`) | `settingsStoreProvider` |
| `TodoSource` | H | `id`, `watch()` → `List<TodoItem>` | `PendingConfirmTodoSource`, `SalesTodoSource`, `DeckMissingTodoSource` | `scanTodoSourceProvider`, `salesTodoSourceProvider`, `deckTodoSourceProvider` → `todoItemsProvider` |

Modelli principali (`lib/core/domain/`, tutti freezed con JSON):
`CardPrint` (`scryfallId`, `oracleId`, `oracleName`, `printedName`, `setCode`,
`setName`, `collectorNumber`, `lang`, `rarity`, `colors`, `colorIdentity`,
`cardmarketId`, `gameChanger`, immagini, `priceEur`/`priceEurFoil`,
`legalities`…), `MtgSet`, `InventoryItem`/`InventoryItemDraft` (campo
`cardPrint`, `language`, `foil`, `condition`, `location`+`page`, `quantity`,
`status`, `askingPrice`, `sellOn`, `deckId`, `addedAt`; `mergeKey`),
`StorageLocation`, `InventoryFilter`, `InventoryStats`, `Deck`/`DeckDraft`,
`DeckEntry`/`DeckEntryDraft`, `DeckCompletion`, `MissingCard`,
`DeckImportResult`, `PriceQuote`, `PriceSnapshot`, `ConditionMultipliers`,
`MarketplaceFee`, `FeeTable` (default: CardTrader 7% + 0,40 €, Cardmarket
5% + 0,52 €, scelti per riprodurre il mockup; **WP-D li verifica**),
`FeeEstimate`, `Listing`, `ListingRequest`, `ListingResult`,
`ListingPreview`, `ExportFile`, `SellPlan`/`SellPlanLine`, `SaleEvent`,
`MarketplaceOrder`/`OrderLine`, `CardTraderAccount`, `TodoItem`,
`OcrReading`, `RecognizedCard`, `AiModelInfo`, `AiConnectionStatus`,
`DeckIdeaRequest`, `DeckIdea`.

Nota: il campo "print" dei modelli si chiama `cardPrint` (`print` collide con
la funzione `print` di `dart:core`).

## 5. Ownership per package

"Possiede" = può creare/modificare/eliminare. Tutti i package possono
**leggere/importare** qualunque file. In ogni package si possono aggiungere
liberamente file nuovi sotto le proprie cartelle.

| Package | Possiede |
|---|---|
| **A – Catalogo** | `lib/features/catalog/**`, `lib/core/di/catalog_providers.dart`, `test/features/catalog/**` (fixture JSON in `test/features/catalog/fixtures/`). Scrive le tabelle `cached_cards`, `card_names`, `card_sets`. |
| **B – Scanner** | `lib/features/scanner/**` (Scanner, Raffica, Lotto, Conferma carta, permessi camera, `OcrParser`, `ScanStabilizer`, `MlKitCardRecognizer`), `lib/core/di/scanner_providers.dart`, `test/features/scanner/**`. Scrive nell'inventario solo tramite `InventoryRepository`. |
| **C – Inventario e Home** | `lib/features/inventory/**` (Inventario, dettaglio riga, Posizioni, Backup), `lib/features/home/**`, `lib/core/di/inventory_providers.dart`, `test/features/inventory/**`, `test/features/home/**`. Scrive `inventory_items`, `storage_locations`; il backup legge tutte le tabelle utente. |
| **D – Prezzi** | `lib/features/pricing/**` (Prezzo, Commissioni), `lib/core/di/pricing_providers.dart`, `test/features/pricing/**`. Scrive `price_quotes`, `cardmarket_price_guide`, `marketplace_fees`, chiavi `pricing.*` di `SettingsStore`. |
| **E – Marketplace e Annunci** | `lib/features/marketplace/**` (Annunci, Lotto bulk, Anteprima pubblicazione, Collega CardTrader, client CardTrader, exporter CSV, planner, polling ordini), `lib/core/di/marketplace_providers.dart`, `docs/cardmarket-csv.md` (nuovo), `test/features/marketplace/**`. Scrive `listings`, `sale_events`, `card_trader_blueprints`, chiavi `listings.*`/`marketplace.*`. |
| **F – Mazzi** | `lib/features/decks/**` (Mazzi, Dettaglio, Import, parser, completamento, bracket, wantlist), `lib/core/di/deck_providers.dart`, `test/features/decks/**`. Scrive `decks`, `deck_entries`; aggiorna lo stato `inDeck` via `InventoryRepository`. |
| **G – IA** | `lib/features/ai/**` (Idee di mazzo, dettaglio idea, Collega OpenRouter, PKCE, client OpenRouter), `lib/core/di/ai_providers.dart`, `test/features/ai/**`. Scrive `ai_deck_ideas`, chiavi `ai.*`. |
| **H – Integrazione** | Tutto ciò che è "WP0 → WP-H": `lib/main.dart`, `lib/app.dart`, `lib/core/di/core_providers.dart`, `lib/core/di/todo_providers.dart`, `lib/core/router/**`, `lib/core/db/**`, `lib/core/l10n/**`, `lib/core/platform/**`, `lib/features/settings/**`, `pubspec.yaml`/`pubspec.lock`, `android/**`, `ios/**`, `.github/**`, `README.md`, `test/helpers/**`, `test/app/**`, `drift_schemas/**`, `todo_dismissals`/`app_settings`. Sostituisce i fake nel grafo dei provider quando un package non l'ha già fatto, aggiunge le fonti "Da fare" reali. |
| **WP0 (congelati)** | `lib/core/domain/**`, `lib/core/contracts/**`, `lib/core/fakes/**`, `lib/core/theme/**`, `lib/core/widgets/**`, `lib/core/utils/**`, `test/core/**`, `test/goldens/**`, `test/fakes/**`, `test/flutter_test_config.dart`, `assets/fonts/**`, `tool/**`, `analysis_options.yaml`, `build.yaml`, `dart_test.yaml`. Dopo WP0 li modifica solo WP-H. |

Mappa delle schermate (tutte già instradate; il file contiene un segnaposto
`PlaceholderScreen` da sostituire **mantenendo nome della classe e
costruttore**):

| Route (`AppRoutes`) | Classe | File | Owner |
|---|---|---|---|
| `/home` (tab) | `HomeScreen()` | `features/home/presentation/home_screen.dart` | C |
| `/inventory` (tab) | `InventoryScreen()` | `features/inventory/presentation/inventory_screen.dart` | C |
| `/inventory/item/:itemId` | `InventoryItemScreen(itemId:)` | `features/inventory/presentation/inventory_item_screen.dart` | C |
| `/settings/locations` | `LocationsScreen()` | `features/inventory/presentation/locations_screen.dart` | C |
| `/settings/backup` | `BackupScreen()` | `features/inventory/presentation/backup_screen.dart` | C |
| `/scan?mode=` | `ScannerScreen(initialMode:)` | `features/scanner/presentation/scanner_screen.dart` | B |
| `/confirm?ids=&index=` | `ConfirmCardScreen(itemIds:, initialIndex:)` | `features/scanner/presentation/confirm_card_screen.dart` | B |
| `/catalog/search?q=&select=1` | `CardSearchScreen(initialQuery:, selectMode:)` (in `selectMode` fa `context.pop(cardPrint)`) | `features/catalog/presentation/card_search_screen.dart` | A |
| `/price/:itemId` | `PriceScreen(itemId:)` | `features/pricing/presentation/price_screen.dart` | D |
| `/settings/fees` | `FeeSettingsScreen()` | `features/pricing/presentation/fee_settings_screen.dart` | D |
| `/listings` (tab) | `ListingsScreen()` | `features/marketplace/presentation/listings_screen.dart` | E |
| `/listings/bulk` | `BulkLotScreen()` | `features/marketplace/presentation/bulk_lot_screen.dart` | E |
| `/listings/publish?strategy=` | `PublishPreviewScreen(strategy:)` | `features/marketplace/presentation/publish_preview_screen.dart` | E |
| `/settings/cardtrader` | `CardTraderConnectScreen()` | `features/marketplace/presentation/cardtrader_connect_screen.dart` | E |
| `/decks` (tab) | `DecksScreen()` | `features/decks/presentation/decks_screen.dart` | F |
| `/decks/import?text=` | `DeckImportScreen(initialText:)` | `features/decks/presentation/deck_import_screen.dart` | F |
| `/decks/:deckId` | `DeckDetailScreen(deckId:)` | `features/decks/presentation/deck_detail_screen.dart` | F |
| `/ai/ideas` | `DeckIdeasScreen()` | `features/ai/presentation/deck_ideas_screen.dart` | G |
| `/ai/ideas/:ideaId` | `DeckIdeaDetailScreen(ideaId:)` | `features/ai/presentation/deck_idea_detail_screen.dart` | G |
| `/ai/connect` | `OpenRouterConnectScreen()` | `features/ai/presentation/openrouter_connect_screen.dart` | G |
| `/settings` | `SettingsScreen()` (hub, già implementato) | `features/settings/presentation/settings_screen.dart` | H |

Navigare sempre con gli helper: `context.push(AppRoutes.price(item.id))`,
`context.push(AppRoutes.scan(ScanMode.burst))`, `context.go(AppRoutes.decks)`.
Le route non-tab si aprono sul navigator radice (senza barra inferiore, come
nel mockup). Se una schermata ha bisogno di parametri in più: query
parameter opzionali gestiti dentro la schermata stessa, oppure richiesta a
WP-H.

**Il pulsante "Scan"** apre `/scan`. Lotto e Raffica sono modalità interne
dello scanner (`ScanMode`). La card "Rivedi e pubblica" della Home naviga a
`AppRoutes.listings`; la riga "Lotto bulk" degli Annunci a
`AppRoutes.listingsBulk`; "Idee di mazzo" a `AppRoutes.aiIdeas`.

## 6. Dependency injection (Riverpod)

- `lib/core/di/providers.dart` riesporta tutti i provider.
- Ogni file `lib/core/di/<area>_providers.dart` ha un solo owner (header
  `OWNER:`). **Per collegare l'implementazione reale si modifica solo quel
  file**, mantenendo nome e tipo del provider:

  ```dart
  // lib/core/di/catalog_providers.dart (WP-A)
  final catalogRepositoryProvider = Provider<CatalogRepository>(
    (ref) => ScryfallCatalogRepository(
      db: ref.watch(appDatabaseProvider),
      client: ScryfallClient(...),
    ),
  );
  ```
- I fake dipendono dalle altre interfacce tramite provider (es.
  `FakeListingPlanner` legge inventario, prezzi, mazzi e commissioni): quando
  un package collega il reale, gli altri lo usano automaticamente.
- Provider di UI specifici di una feature (StreamProvider, Notifier…) stanno
  in `lib/features/<area>/application/`, non in `core/di`.
- Provider trasversali (`core_providers.dart`): `clockProvider`,
  `appDatabaseProvider` (file `mtg_scanner.sqlite`), `secureStoreProvider`,
  `settingsStoreProvider`. Router: `appRouterProvider`,
  `initialLocationProvider`.
- L'app parte sui fake (`main.dart` → `ProviderScope`). WP-H passa a
  `FlutterSecureStore` / `DriftSettingsStore` e verifica che ogni area usi il
  reale.

## 7. Database (Drift)

`lib/core/db/app_database.dart`, `tables.dart`, `converters.dart`.
Schema **v1 completo** (dump in `drift_schemas/app/drift_schema_v1.json`):

| Tabella (classe riga) | Scrive | Note |
|---|---|---|
| `cached_cards` (`CachedCardRow`) | A | cache stampe Scryfall, TTL su `fetched_at`, `raw_json` opzionale |
| `card_names` (`CardNameRow`) | A | indice fuzzy: `name`, `normalized`, `lang`/`oracle_name` per i nomi stampati |
| `card_sets` (`CardSetRow`) | A | |
| `storage_locations` (`StorageLocationRow`) | C | |
| `inventory_items` (`InventoryItemRow`) | C (B/E/F via repository) | `print_json` = snapshot `CardPrint` (nessuna FK verso la cache), `card_name` denormalizzato, FK `location_id`/`deck_id` → SET NULL |
| `decks`, `deck_entries` | F | `deck_entries` in CASCADE |
| `price_quotes` (`PriceQuoteRow`) | D | unico (`source`, `card_key`, `foil`); `card_key` = id Scryfall o `cm:<idProduct>` |
| `cardmarket_price_guide` (`PriceGuideRow`) | D | una riga per `idProduct` |
| `marketplace_fees` | D | seed con `FeeTable.defaults` alla creazione |
| `listings` | E | FK → inventario in CASCADE |
| `sale_events` | E | `resolved` chiude il to-do |
| `card_trader_blueprints` | E | scryfallId → blueprintId |
| `ai_deck_ideas` | G | JSON di richiesta/idea |
| `todo_dismissals` | H | voci "Da fare" nascoste |
| `app_settings` | tutti via `SettingsStore` | chiave/valore |

- Le classi riga hanno suffisso `Row` (niente collisioni con il dominio).
- `PRAGMA foreign_keys = ON` in `beforeOpen`.
- **DAO**: ogni package scrive i propri `@DriftAccessor` in
  `lib/features/<area>/data/` (generati da build_runner, vedi `build.yaml`) e
  li istanzia con `MyDao(db)`: non serve registrarli in `@DriftDatabase`.
- **Nessun package modifica lo schema** in parallelo. Se una colonna manca:
  usarne una esistente / `app_settings`, e segnalarlo a WP-H che crea la v2.
- Migrazioni (WP-H): aumentare `schemaVersion`, aggiornare le tabelle, poi
  `dart run drift_dev make-migrations` (genera `drift_schemas/app/drift_schema_vN.json`,
  i passi `stepByStep` e i test di migrazione in `test/core/db/generated/`),
  e implementare `onUpgrade`.
- Test: `AppDatabase(NativeDatabase.memory())` (helper `createTestDatabase()`).

## 8. Localizzazione

Solo italiano. **Un ARB per area**, così nessun package tocca l'ARB di un
altro:

| ARB | Classe generata | Owner |
|---|---|---|
| `lib/core/l10n/core_it.arb` | `CoreL10n` (`context.l10n`) | WP0/H – nav, stati, condizioni, lingue, strategie, formati, azioni comuni |
| `lib/features/<area>/l10n/<area>_it.arb` | `<Area>L10n` (es. `DecksL10n.of(context)`) | owner dell'area |

Aree: `catalog`, `scanner`, `home`, `inventory`, `pricing`, `marketplace`,
`decks`, `ai`, `settings`. Gli ARB contengono già le stringhe del mockup
per tutte le schermate; aggiungerne altre nel proprio ARB e rigenerare:

```bash
tool/gen_l10n.sh decks   # oppure senza argomenti per tutti
```

I file generati (`l10n/generated/`) si committano. Tutti i delegate sono già
registrati in `lib/core/l10n/delegates.dart` (`kLocalizationsDelegates`).
Fuori dal `BuildContext` (servizi, fonti to-do): `lookupDecksL10n(kAppLocale)`
o `coreL10nIt`. Convenzione chiavi: prefisso dell'area (`decks…`, `price…`).

## 9. Voci "Da fare" (Home)

- Contratto `TodoSource` (`id`, `watch()`); le voci hanno id `"<id>:<chiave>"`,
  `route` da aprire al tocco e `priority` (più basso = più in alto).
- Registro in `lib/core/di/todo_providers.dart` (owner H):
  `scanTodoSourceProvider` (carte `pendingConfirm` → `/confirm`),
  `salesTodoSourceProvider` (vendite non risolte → `/listings`),
  `deckTodoSourceProvider` (mazzi con mancanti → `/decks/:id`), unite da
  `todoItemsProvider` (ordinate per priorità).
- La Home (C) legge **solo** `todoItemsProvider` e mappa `TodoKind` →
  icona (`confirmScans` scan giallo, `removeListing` etichetta gialla,
  `deckMissing` layers blu).
- Aggiungere una fonte: classe che implementa `TodoSource` nel package che
  possiede i dati + provider in `todo_providers.dart` e voce in
  `todoSourcesProvider` (quest'ultimo passo lo fa WP-H). Le implementazioni
  attuali sono quelle definitive salvo i testi, che WP-H sposta nell'ARB.

## 10. Test

- Ogni package mette i test in `test/features/<area>/`.
- Fake: `import '../../fakes/fakes.dart';` (riesporta `lib/core/fakes/` e gli
  helper). Ogni fake ha costruttori per dati vuoti o personalizzati (es.
  `FakeInventoryRepository.empty()`, `FakeDeckRepository(decks: [...])`) e
  stato sincrono ispezionabile.
- Helper (`test/helpers/test_app.dart`):
  - `pumpTestApp(tester, overrides:, initialLocation:)` – app completa;
  - `pumpLocalized(tester, widget, overrides:)` – un widget con tema e l10n;
  - `baseTestOverrides()` – DB in memoria, `clockProvider` fisso su
    `DemoData.now`, recognizer **senza timer** (il default dell'app emette ogni
    3 s: nei test usare sempre questi override);
  - `createTestDatabase()`, `usePhoneSurface(tester)`, `kPhoneSize` (407×880).
- Override tipici:
  `inventoryRepositoryProvider.overrideWithValue(FakeInventoryRepository.empty())`.
- Per i mock di interfacce usare `mocktail`; per HTTP `http_mock_adapter` con
  fixture JSON registrate (nessuna rete nei test).

### Golden
- File in `test/<…>/goldens/<nome>.png` accanto al test, tag `golden`:
  ```dart
  @Tags(['golden'])
  library;
  ```
- Superficie del mockup: `usePhoneSurface(tester)` (407×880, DPR 1).
- `test/flutter_test_config.dart` carica i font veri da `FontManifest.json`
  (Inter, Space Grotesk – OFL, in `assets/fonts/` con le licenze – e
  Material Icons) e installa un comparatore con tolleranza 0,5%.
- Generare/aggiornare: `flutter test --update-goldens --tags golden` (o il
  singolo file). I golden sono generati su Linux: rigenerarli solo per
  modifiche intenzionali, e solo i propri.
- Le miniature usano il segnaposto colorato (i fake non hanno URL immagine);
  con URL reali passare `showImage: false` nei golden.
- Fonti dei font: `google/fonts` (`ofl/inter`, `ofl/spacegrotesk`), istanze
  statiche (400/500/600/700, Space Grotesk 500/600/700) ricavate dai font
  variabili con `fontTools.varLib.instancer`.

## 11. Generazione codice

```bash
tool/codegen.sh          # build_runner (freezed, json, drift) + gen-l10n
dart run build_runner build --delete-conflicting-outputs
```

I file generati (`*.g.dart`, `*.freezed.dart`, `l10n/generated/`) sono
committati: le worktree non devono rigenerarli salvo modifiche ai propri
modelli/DAO/ARB. Il codice generato è escluso dall'analyzer.

## 12. Flusso di lavoro nelle worktree

1. Partire dal branch `claude/youthful-dirac-w6jcg7` dopo WP0.
2. Lavorare solo nei file posseduti (§5). Sostituire i segnaposto mantenendo
   nome classe e costruttore.
3. Collegare il reale nel proprio `lib/core/di/<area>_providers.dart` quando
   è pronto (o lasciare il fake e segnalarlo a WP-H).
4. `flutter analyze` pulito, `flutter test` verde (inclusi i test di WP0).
5. Se serve un cambio a un file condiviso (schema, contratti, router,
   pubspec, manifest): descriverlo nella PR; lo applica WP-H.

## 13. Predisposizioni piattaforma (da completare in WP-H)

- Android: `minSdk = 24`, permessi `INTERNET` e `CAMERA`, label "MTG Scanner",
  activity `CallbackActivity` di `flutter_web_auth_2` con schema
  `mtgscanner` (da confermare in WP-G). `applicationId` ancora quello di
  default (`it.mtgscanner.mtg_scanner`): lo decide WP-H.
- iOS: `NSCameraUsageDescription` in italiano, display name "MTG Scanner".

## 14. Assunzioni da verificare

- Nomi condizioni/lingue CardTrader (`cardTraderName`, `cardTraderCode`): WP-E.
- Commissioni di default (`FeeTable.defaults`) e moltiplicatori per
  condizione (`kDefaultConditionMultipliers`): WP-D.
- Schema di callback OAuth accettato da OpenRouter: WP-G.
- `ItemStatus.sold` non era nella lista originale di WP0: aggiunto per
  registrare le vendite (WP-E).
- I dati demo (`DemoData`) hanno id Scryfall/Cardmarket **finti** (`demo-…`,
  `9000xx`): non usarli come fixture di API reali.
