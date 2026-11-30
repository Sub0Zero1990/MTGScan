# MTG Scanner – Architettura, contratti e ownership

Documento di riferimento per i work package A–H. Descrive come è fatto lo
scheletro creato in WP0 e **quali file può toccare ciascun package**, così che
A–G lavorino in parallelo (worktree separate) senza conflitti.

> **Stato (WP-H, v1 integrata):** tutti i contratti sono collegati alle
> implementazioni reali, l'app parte con il database vuoto e i fake restano
> la specifica eseguibile e il default dei test. Esito delle richieste dei
> package, decisioni del product owner e schema: [`INTEGRATION.md`](INTEGRATION.md).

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
| Rete del dispositivo | `connectivity_plus` (WP-H: listino prezzi solo su Wi-Fi, vedi §6) |
| Altri | `camera`, `google_mlkit_text_recognition`, `permission_handler` (B: permesso negato in modo permanente → `openAppSettings`), `flutter_web_auth_2`, `url_launcher` (link esterni: pagina token CardTrader, revoca OpenRouter), `share_plus`, `file_picker` (C: scelta del file di backup da importare), `path_provider`, `crypto`, `intl`, `collection` |
| Test | `flutter_test`, `mocktail`, `http_mock_adapter`, Drift in memoria (`NativeDatabase.memory()`, richiede `libsqlite3` sulla macchina) |

**Tutte** le dipendenze previste da A–H sono già in `pubspec.yaml`. Aggiungerne
di nuove è un cambio a un file condiviso: chiederlo a WP-H.

iOS usa Swift Package Manager (default di Flutter 3.50): ML Kit 1.0.3 non
ha podspec, quindi non c'è un `Podfile`.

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
  Regole pensate per non moltiplicare mai un prezzo per 1000: la virgola da
  sola è **sempre** decimale (`3,505` non è valido); il punto da solo con
  gruppi da 3 cifre è il separatore delle migliaia (`1.234` = 1234 €) salvo
  parte intera che inizia con `0` (`0.850` non valido); con entrambi i
  separatori l'ultimo è il decimale e l'altro deve raggruppare a 3; massimo
  2 decimali.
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
mazzo, blu, con `deckId`), `pendingConfirm` (scansionata, da confermare), `bulk`
(lotto), **`sold`** (venduta: resta come storico, esclusa dai conteggi).
`ItemStatus.owned` = tutti tranne `sold`. Colori: `AppColors.status(s)`;
badge: `StatusBadge(status: s)`.

### 3.4 Lingue, colori, altri enum
- `CardLanguage` (codice Scryfall in `code`, `shortLabel` `EN`/`IT`,
  `cardmarketId`, `cardTraderCode`, `latin`). OCR solo per `latin == true`.
- `MtgColor` in ordine WUBRG (`parseSymbols('WUG')`, `toSymbols`).
- `Marketplace` (`cardtrader`, `cardmarket`), `PricingStrategy`
  (`quick`=Rapida, `market`=Mercato, `max`=Massimo), `DeckFormat`,
  `DeckSection`, `DeckSource`, `ListingStatus`, `PriceSource`, `TodoKind`.
  Lo scanner ha una sola modalità e nessuna opzione: ogni carta entra
  "Da confermare". Lo stato della conferma rapida (`toSell`/`toKeep`) è
  un'impostazione dell'inventario (`QuickConfirmSettings`).
- Le etichette italiane degli enum stanno nell'ARB core, non negli enum:
  `context.l10n.itemStatus(s)`, `.language(l)`, `.pricingStrategy(s)`,
  `.deckFormat(f)`, `.locationShort(loc, page)` (`Binder 2, p. 14`).

### 3.5 Matching per nome
Inventario ↔ mazzi ↔ IA ↔ protezione annunci si confrontano per **nome
oracle**, a prescindere dalla stampa, **sempre** con `cardNameKey(name)`
(`lib/core/utils/text.dart`): minuscolo, spazi normalizzati, accenti rimossi,
apostrofi tipografici = `'`, e per le carte a più facce solo la **prima
faccia** (`Fire // Ice` = `Fire`, `Delver of Secrets // Insectile
Aberration` = `Delver of Secrets`: Scryfall usa il nome completo, le liste
MTGA spesso solo il fronte). Le mappe con chiave "nome" dei contratti
(`ownedCountsByName`, `protectedRequirements`) usano questa chiave. Per
ricerche fuzzy: `normalizeCardName`.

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
| `CatalogRepository` | A | `printById`, `printsByIds`, `printBySetAndNumber(set, number, language:)`, `printsOfName(name, language:)`, `suggestNames(query, limit:)`, `localCardName(title)` (solo indice locale, mai rete), `bestPrintForName`, `resolveNames(names)`, `isKnownCardName`, `sets`, `refreshNameIndex` | `FakeCatalogRepository` | `catalogRepositoryProvider` |
| `CardRecognizer` | B | `recognitions` (stream di `RecognizedCard`, una per carta: più carte inquadrate insieme = più eventi), `health` + `healthChanges` (`RecognizerHealth`: avviso per OCR/fotocamera guasti in modo persistente), `isRunning`, `start`, `stop`, `setTorch(enabled:)`, `dispose` | `FakeCardRecognizer` (`emit`, `emitAll`, `emitNext`, `setHealth`, `autoPlayInterval`) | `cardRecognizerProvider` (autoDispose) |
| `InventoryRepository` | C | `watchItems(filter)`, `getItems`, `watchItem`, `getItem`, `addItem(draft)` (merge), `addItems`, `updateItem` → riga risultante (**merge anche in modifica**, vedi §4.1), `setStatus` → riga risultante, `adjustQuantity`, `deleteItem`, `watchStats`, `ownedCountsByName(statuses:)`, posizioni (`watchLocations`, `getLocations`, `addLocation`, `updateLocation`, `deleteLocation`) | `FakeInventoryRepository` | `inventoryRepositoryProvider` |
| `BackupService` | C | `exportJson`, `importJson` | `FakeBackupService` | `backupServiceProvider` |
| `PriceService` | D | `snapshot(card, foil:, condition:)` → `PriceSnapshot` (low/trend/avgRecent + `marketplacePrices` per marketplace), `snapshotsForItems`, `quotes`, `suggestedPrice(snapshot, strategy)` (**asincrono**: legge gli arrotondamenti), `watchConditionMultipliers`, `saveConditionMultipliers`, `refreshPriceGuide` | `FakePriceService` | `priceServiceProvider` |
| `FeeCalculator` | D | `watchTable`, `currentTable`, `saveTable`, `estimate(table, marketplace, gross)` → `FeeEstimate` (arrotondamento half-up sulla commissione, poi netto = lordo − commissione) | `FakeFeeCalculator` | `feeCalculatorProvider` |
| `CardTraderClient` | E | `isConnected`, `connect(token)` (verifica `/info`), `disconnect`, `info`, `marketQuote(card, foil:, condition:)` (usato da D), `previewListings` (dry-run), `publishListings`, `ordersSince` | `FakeCardTraderClient` | `cardTraderClientProvider` |
| `CardmarketExporter` | E | `exportStock(requests)` → `ExportFile` | `FakeCardmarketExporter` | `cardmarketExporterProvider` |
| `ListingPlanner` | E | `watchPlan(strategy)` → `SellPlan` (righe, esclusioni mazzo anche parziali con `reservedQuantity`/`reservedForDecks`, lotto bulk, totale, netto). Reattivo a inventario, requisiti dei mazzi, commissioni, moltiplicatori. Usato anche dalla Home (card "Pronte da vendere"). | `FakeListingPlanner` | `listingPlannerProvider` |
| `ListingRepository` | E | `watchListings`, `listingsForItem`, `saveListing` (id 0 = nuovo), `updateStatus` | `FakeListingRepository` | `listingRepositoryProvider` |
| `SalesRepository` | E | `watchSales(unresolvedOnly:)`, `recordSale`, `markResolved` | `FakeSalesRepository` | `salesRepositoryProvider` |
| `DeckRepository` | F | `watchDecks`, `getDecks`, `watchDeck`, `getDeck`, `watchEntries`, `getEntries`, `createDeck(draft, entries)`, `updateDeck`, `replaceEntries`, `deleteDeck`, `protectedRequirements()` → `Map<cardNameKey, DeckRequirement>` (max tra i mazzi protetti), `watchProtectedRequirements()` (emette anche a ogni `replaceEntries`) | `FakeDeckRepository` | `deckRepositoryProvider` |
| `DeckCompletionService` | F | `watchDeckCompletion(deckId)` (si aggiorna con lista **e** inventario), `completionFor(entries)` → `DeckCompletion` (costo per marketplace da `PriceSnapshot.marketplacePrices`) | `FakeDeckCompletionService` | `deckCompletionServiceProvider` |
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
`OcrReading`, `RecognizedCard`, `RecognizerHealth`, `AiModelInfo`,
`AiConnectionStatus`, `DeckIdeaRequest`, `DeckIdea`.

Nota: il campo "print" dei modelli si chiama `cardPrint` (`print` collide con
la funzione `print` di `dart:core`).

### 4.1 Semantica condivisa (le implementazioni reali devono rispettarla)

I fake sono la specifica eseguibile: `test/core/fakes/fakes_behaviour_test.dart`
descrive i comportamenti che il reale deve replicare.

- **Merge inventario.** `mergeKey` = stampa, lingua, foil, condizione,
  posizione + pagina, stato **e `deckId`** (copie in mazzi diversi non si
  fondono). Prezzo, `sellOn`, note e data non fanno parte della chiave.
  `addItem` fonde nella riga esistente (che sopravvive). `updateItem` e
  `setStatus` fondono a loro volta: se dopo la modifica un'altra riga ha la
  stessa chiave, la riga **modificata sopravvive** (stesso id, quantità
  sommata) e l'altra viene eliminata dopo averle spostato `listings` e
  `sale_events` (UPDATE `inventory_item_id`), altrimenti il CASCADE li
  cancellerebbe.
- **Spostare parte delle copie** (vendita di 1 copia su 3, 1 copia
  assegnata a un mazzo): `adjustQuantity(id, -n)` + `addItem(bozza)` della
  parte spostata (`status: sold`, oppure `status: inDeck, deckId: x`).
- **Stream.** Ogni `watch…()` emette subito il valore corrente e poi a ogni
  cambiamento, supporta più ascoltatori e non termina. Per comporre stream
  che non terminano usare `combineLatestList` o `.switchMap` di
  `lib/core/utils/streams.dart`, **mai `asyncExpand`** (attende la fine
  dell'interno e ignora i valori successivi).
- **Prezzi.** Le quotazioni in cache sono NM; il moltiplicatore di
  condizione si applica nello `PriceSnapshot`. `marketplacePrices`:
  Cardmarket = trend, CardTrader = prezzo più basso del marketplace CardTrader;
  `snapshot.priceOn(m)` ripiega su `reference`.
- **Protezione mazzi (E).** Per ogni nome: copie richieste
  (`protectedRequirements`) − copie già `inDeck`/`toKeep` = copie da
  trattenere tra le `toSell`/`bulk` (dalle righe più vecchie). Riga
  interamente trattenuta → `excludedForDeck` ("Esclusa – Serve ad X"); in
  parte → `reservedQuantity` > 0 e `sellableQuantity` ridotta.
- **Netto stimato.** Per riga: miglior netto tra i marketplace di
  `item.sellOn` sul totale della riga; il piano somma le righe.

### 4.2 Flussi tra package

- **Scanner (B), modalità unica.** Il recognizer emette solo carte vere
  (`CardEvidenceGate`: set esistente + numero, struttura della carta, o un
  titolo verificato sull'indice locale con
  `CatalogRepository.localCardName`; un testo qualunque non fa ricerche
  su Scryfall). Ogni carta riconosciuta, anche più insieme, →
  `addItem(pendingConfirm)` (condizione `Condition.defaultScanned`), senza
  opzioni (le vecchie chiavi `scanner.mode`, `scanner.confirmCards`,
  `scanner.destination` vengono cancellate all'apertura dello scanner).
  - Dopo ogni carta un messaggio breve ("Lightning Bolt da confermare")
    con **Annulla** → `adjustQuantity(id, -1)` (toglie solo quella copia,
    mai per una carta già confermata).
  - "Carte scansionate (N) · Totale" apre la lista della sessione: righe
    seguite con `watchItem` (stato dal vivo, righe rimosse che spariscono,
    merge tra righe della sessione). Tocco → `AppRoutes.confirm(itemIds:
    [id])`; "Rivedi tutte" → `AppRoutes.confirm(itemIds: ids)` ("1 di N");
    "Conferma tutte" e swipe → `InventoryQuickActions` (sotto).
  - Le `pendingConfirm` restano in inventario finché non confermate: la
    Home le mostra nel "Da fare" (`AppRoutes.confirm()` senza id = tutte
    le `pendingConfirm`), l'Inventario con il badge "Da confermare" e la
    barra "N carte da confermare" sopra la lista (`InventoryTab.pending`,
    non un chip: un quinto chip non entra a 320 dp; con il filtro attivo
    "Rivedi" → `AppRoutes.confirm()`).
  - Prezzo (`PriceService.snapshot`) dopo la scrittura, senza bloccare la
    carta successiva.
- **Conferma rapida (C, usata anche da B).** `InventoryQuickActions`
  (`features/inventory/application`): stato della conferma rapida da
  `QuickConfirmSettings` (chiave `inventory.quickConfirmStatus`, `toSell`
  di default o `toKeep`, scelta in Impostazioni).
  - **Swipe a destra** (Inventario e lista dello scanner, solo
    `pendingConfirm`) e **Conferma tutte** → `setStatus(id, stato)`
    (atomico, con merge). Dopo un merge la riga risultante tiene prezzo,
    marketplace, note e `addedAt` (il più vecchio) della riga che c'era già
    (`updateItem` subito dopo). Annulla → `setStatus(id, stato di prima)`,
    o, se la riga aveva assorbito un'altra riga, `updateItem` (copie e
    campi della riga assorbita) + `addItem(bozza di prima)` con i suoi
    annunci riportati (`saveListing`); le righe assorbite da un'altra
    dello stesso gruppo si seguono. Una riga modificata altrove nel
    frattempo (stato, prezzo, note, marketplace) non si tocca.
  - **Selezione multipla** dell'Inventario: "Da vendere" / "Da tenere"
    con `setStatus` su righe da confermare e già confermate; le righe
    **`inDeck` non si toccano** (le gestisce `DeckInventorySync`;
    `setStatus` lascerebbe il `deckId`), le `sold` non sono nella lista né
    si toccano. Le copie trattenute per i mazzi protetti non richiedono
    nulla: il piano annunci le ricalcola dallo stato.
  - **Swipe a sinistra** e "Rimuovi" (con conferma) → `deleteItem` della
    riga **intera** (l'etichetta dice "Rimuovi tutte (N)"); Annulla →
    `addItem` della stessa bozza (stessi campi e `addedAt`, nuovo id) e
    `ListingRepository.saveListing` degli annunci cancellati dal CASCADE,
    ricollegati alla nuova riga. Le vendite (`sale_events`, `SET NULL`)
    restano senza riga.
  - Ogni Annulla vale una volta sola e non dipende dalla schermata (il
    messaggio segue la schermata visibile e sparisce dopo 6 secondi; con
    TalkBack resta finché non viene chiuso).
- **Conferma carta (B).** Conferma → `updateItem(item.copyWith(...,
  status: toSell|toKeep|bulk))` (fa merge e restituisce la riga); per le
  `pendingConfirm` la scelta iniziale di "Cosa ne fai" è lo stato della
  conferma rapida (Lotto bulk resta una scelta di questa schermata). Salta
  → passa alla successiva lasciando la riga `pendingConfirm`. Posizione:
  `await context.push<StorageLocation>(AppRoutes.settingsLocationsPicker)`
  (schermata di C in modalità selettore), pagina chiesta da B. Posizione di
  default: `SettingsKeys.defaultLocationId`.
- **Mazzi (F).** Import → `createDeck`; sincronizzazione `inDeck`: per le
  copie richieste e possedute, spostarle con `adjustQuantity` + `addItem
  (inDeck, deckId)` o `updateItem(copyWith(status: inDeck, deckId:))`.
- **Vendite (E).** Polling `ordersSince(SettingsKeys.lastOrdersPoll)` →
  per ogni riga d'ordine: riga venduta (`setStatus(sold)` o vendita
  parziale come sopra), `ListingRepository.updateStatus(sold)`,
  `SalesRepository.recordSale` (idempotente su `marketplace` +
  `externalOrderId` + nome carta) → il to-do "rimuovila da Cardmarket"
  appare da solo (`SalesTodoSource`). Vendita su Cardmarket segnata a mano:
  stessa cosa con `marketplace: cardmarket`.
- **API non condivise.** Metodi che servono a un solo package (es. ritirare
  un product CardTrader, lista dei propri products) stanno nella classe
  concreta del package e, se serve un provider, in un provider **aggiuntivo**
  nel proprio `lib/core/di/<area>_providers.dart` o in
  `lib/features/<area>/application/`: non serve cambiare i contratti.

## 5. Ownership per package

"Possiede" = può creare/modificare/eliminare. Tutti i package possono
**leggere/importare** qualunque file. In ogni package si possono aggiungere
liberamente file nuovi sotto le proprie cartelle.

| Package | Possiede |
|---|---|
| **A – Catalogo** | `lib/features/catalog/**`, `lib/core/di/catalog_providers.dart`, `test/features/catalog/**` (fixture JSON in `test/features/catalog/fixtures/`). Scrive le tabelle `cached_cards`, `card_names`, `card_sets`. |
| **B – Scanner** | `lib/features/scanner/**` (Scanner con la lista delle carte scansionate, Conferma carta, permessi camera, `OcrParser`, `CardEvidenceGate`, `ScanStabilizer`, `MlKitCardRecognizer`), `lib/core/di/scanner_providers.dart`, `test/features/scanner/**`. Scrive nell'inventario solo tramite `InventoryRepository`. |
| **C – Inventario e Home** | `lib/features/inventory/**` (Inventario con swipe e selezione multipla, azioni e impostazione della conferma rapida, dettaglio riga, Posizioni anche come selettore `selectMode`, Backup), `lib/features/home/**`, `lib/core/di/inventory_providers.dart`, `test/features/inventory/**`, `test/features/home/**`. Scrive `inventory_items`, `storage_locations`; il backup legge tutte le tabelle utente. |
| **D – Prezzi** | `lib/features/pricing/**` (Prezzo, Commissioni), `lib/core/di/pricing_providers.dart`, `test/features/pricing/**`. Scrive `price_quotes`, `cardmarket_price_guide`, `marketplace_fees`, chiavi `pricing.*` di `SettingsStore`. |
| **E – Marketplace e Annunci** | `lib/features/marketplace/**` (Annunci, Lotto bulk, Anteprima pubblicazione, Collega CardTrader, client CardTrader, exporter CSV, planner, polling ordini), `lib/core/di/marketplace_providers.dart`, `docs/cardmarket-csv.md` (nuovo), `test/features/marketplace/**`. Scrive `listings`, `sale_events`, `card_trader_blueprints`, chiavi `listings.*`/`marketplace.*`. |
| **F – Mazzi** | `lib/features/decks/**` (Mazzi, Dettaglio, Import, parser, completamento, bracket, wantlist), `lib/core/di/deck_providers.dart`, `test/features/decks/**`. Scrive `decks`, `deck_entries`; aggiorna lo stato `inDeck` via `InventoryRepository`. |
| **G – IA** | `lib/features/ai/**` (Idee di mazzo, dettaglio idea, Collega OpenRouter, PKCE, client OpenRouter), `lib/core/di/ai_providers.dart`, `test/features/ai/**`. Scrive `ai_deck_ideas`, chiavi `ai.*`. |
| **H – Integrazione** | Tutto ciò che è "WP0 → WP-H": `lib/main.dart`, `lib/app.dart`, `lib/core/di/core_providers.dart`, `lib/core/di/app_providers.dart`, `lib/core/di/todo_providers.dart`, `test/integration/**`, `test/helpers/integration.dart`, `tool/gen_launcher_icon.py`, `docs/INTEGRATION.md`, `lib/core/router/**`, `lib/core/db/**`, `lib/core/l10n/**`, `lib/core/platform/**`, `lib/features/settings/**`, `pubspec.yaml`/`pubspec.lock`, `android/**`, `ios/**`, `.github/**`, `README.md`, `test/helpers/**`, `test/app/**`, `drift_schemas/**`, `todo_dismissals`/`app_settings`. Sostituisce i fake nel grafo dei provider quando un package non l'ha già fatto, aggiunge le fonti "Da fare" reali. |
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
| `/settings/locations?select=1` | `LocationsScreen(selectMode: true)`: al tocco fa `context.pop(storageLocation)` | `features/inventory/presentation/locations_screen.dart` | C |
| `/settings/backup` | `BackupScreen()` | `features/inventory/presentation/backup_screen.dart` | C |
| `/scan` | `ScannerScreen()` (un vecchio `?mode=` viene ignorato) | `features/scanner/presentation/scanner_screen.dart` | B |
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
| `/settings` | `SettingsScreen()` (hub, già implementato; anche la conferma rapida "Swipe a destra") | `features/settings/presentation/settings_screen.dart` | H |

Selettori (schermate che restituiscono un valore con `context.pop(valore)`):
`await context.push<CardPrint>(AppRoutes.catalogSearch(select: true))`,
`await context.push<StorageLocation>(AppRoutes.settingsLocationsPicker)`.

Navigare sempre con gli helper: `context.push(AppRoutes.price(item.id))`,
`context.push(AppRoutes.scan())`, `context.go(AppRoutes.decks)`.
Ogni router ha il proprio navigator radice (nessuna `GlobalKey` globale):
per dialog/sheet sopra la shell usare `Navigator.of(context, rootNavigator:
true)` / `useRootNavigator: true`.
Le route non-tab si aprono sul navigator radice (senza barra inferiore, come
nel mockup). Se una schermata ha bisogno di parametri in più: query
parameter opzionali gestiti dentro la schermata stessa, oppure richiesta a
WP-H.

**Il pulsante "Scan"** apre `/scan` (una sola modalità, senza opzioni né
parametri: un vecchio `?mode=` viene ignorato). La card "Rivedi e pubblica" della Home naviga a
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
  `appDatabaseProvider` (file `mtg_scanner.sqlite`), `secureStoreProvider`
  (`FlutterSecureStore`), `settingsStoreProvider` (`DriftSettingsStore`),
  `networkStatusProvider` (`ConnectivityNetworkStatus`: Wi-Fi / rete
  mobile). Router: `appRouterProvider`, `initialLocationProvider`.
- Servizi in background (`app_providers.dart`, WP-H):
  `backgroundServicesProvider`, osservato da `MtgScannerApp`, tiene vivi
  `orderPollingProvider` (ordini CardTrader ogni 15 minuti) e
  `priceGuideAutoRefreshProvider` (listino Cardmarket: all'avvio, al
  ritorno del Wi-Fi e al consenso per la rete mobile; al massimo una volta
  al giorno; in automatico solo su Wi-Fi salvo
  `pricing.priceGuideOnMobileData`). Nei test è un provider vuoto.
- Nei test i servizi sono sempre i fake di WP0 (`fakeServiceOverrides()`,
  default degli helper di §10), qualunque cosa sia collegata in `core/di`.
- L'app usa solo implementazioni reali e parte con il database **vuoto**
  (nessun dato demo). I fake servono ai test e come specifica.
- Nessun ciclo di provider: `deckRepositoryProvider` dipende da
  `inventoryRepositoryProvider`, mai il contrario.

## 7. Database (Drift)

`lib/core/db/app_database.dart`, `tables.dart`, `converters.dart`.
Schema **v1 completo** (dump in `drift_schemas/app/drift_schema_v1.json`).
In integrazione (WP-H) lo schema è rimasto **v1**: le proposte di v2
(`max_fee`, `merge_key` univoco, `properties_json`, stato `pending` degli
annunci…) sono state rinviate, motivazioni in `INTEGRATION.md`.

| Tabella (classe riga) | Scrive | Note |
|---|---|---|
| `cached_cards` (`CachedCardRow`) | A | cache stampe Scryfall, TTL su `fetched_at`, `raw_json` opzionale |
| `card_names` (`CardNameRow`) | A | indice fuzzy: `name`, `normalized`, `lang`/`oracle_name` per i nomi stampati |
| `card_sets` (`CardSetRow`) | A | |
| `storage_locations` (`StorageLocationRow`) | C | |
| `inventory_items` (`InventoryItemRow`) | C (B/E/F via repository) | `print_json` = snapshot `CardPrint` (nessuna FK verso la cache), `card_name` denormalizzato, FK `location_id`/`deck_id` → SET NULL |
| `decks`, `deck_entries` | F | `deck_entries` in CASCADE |
| `price_quotes` (`PriceQuoteRow`) | D | unico (`source`, `card_key`, `foil`); oggi solo quotazioni CardTrader con `card_key` = id Scryfall (il listino Cardmarket sta in `cardmarket_price_guide`) |
| `cardmarket_price_guide` (`PriceGuideRow`) | D | una riga per `idProduct` |
| `marketplace_fees` | D | seed con `FeeTable.defaults` (valori del mockup) alla creazione; `DriftFeeCalculator` lo sostituisce una volta con le tariffe pubbliche (`kPublicFeeTable`) |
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
- `DateTime` salvati come **testo ISO-8601** (`store_date_time_values_as_text:
  true` in `build.yaml`): millisecondi preservati (ordinamento stabile delle
  scansioni ravvicinate). Salvare preferibilmente in UTC o ora locale in modo
  coerente nella propria tabella.
- `card_names`: chiave (`name`, `lang`), `lang` = `en` per i nomi oracle,
  `oracle_name` valorizzato solo per i nomi stampati.
- Indici già presenti per gli accessi previsti: inventario per stato, nome,
  stampa, posizione, mazzo; `listings` per riga e (`marketplace`,
  `external_id`) (match ordini → annunci); `sale_events` per
  (`marketplace`, `external_order_id`) (idempotenza del polling) e
  `resolved`; `card_names` per `normalized` e `oracle_name`.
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
  `todoSourcesProvider` (quest'ultimo passo lo fa WP-H). Le tre fonti
  attuali (`lib/core/fakes/fake_todo_sources.dart`) sono quelle definitive
  e lavorano sui repository reali; i testi stanno nell'ARB core (`todo…`).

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
  - `createTestDatabase()`, `usePhoneSurface(tester)`, `kPhoneSize` (407×880);
  - `createTestContainer(overrides:)` – `ProviderContainer` per unit test
    di provider/servizi (dispose automatico);
  - `fakeServiceOverrides()` – forza **tutti** i servizi dei contratti sui
    fake di WP0. È il default di `pumpTestApp`, `pumpLocalized` e
    `createTestContainer` (`fakeServices: true`): i test di un package non
    cambiano quando un altro package collega il proprio reale nel suo
    `*_providers.dart`. I test d'integrazione di WP-H passano
    `fakeServices: false`;
  - `mergeOverrides(list)` – lo stesso provider sovrascritto più volte:
    vince l'ultimo (gli `overrides:` passati agli helper vincono sempre sui
    default, senza l'errore "override a provider twice").
- Override tipici:
  `inventoryRepositoryProvider.overrideWithValue(FakeInventoryRepository.empty())`;
  per testare il proprio reale: `catalogRepositoryProvider.overrideWith((ref)
  => ScryfallCatalogRepository(...))`.
- Per i mock di interfacce usare `mocktail`; per HTTP `http_mock_adapter` con
  fixture JSON registrate (nessuna rete nei test).
- `baseTestOverrides()` mette anche una rete Wi-Fi finta
  (`FixedNetworkStatus`) e spegne `backgroundServicesProvider`.
- **Integrazione (WP-H)**: `test/integration/` con `IntegrationEnv`
  (`test/helpers/integration.dart`): grafo reale, Drift in memoria, solo i
  client HTTP finti (`RoutedHttpAdapter`, con `SyncTransformer`: il
  transformer di default di dio decodifica in un isolate, che nella zona
  FakeAsync non completa). Nei `testWidgets` niente `Stream.first` sugli
  stream Drift (attende una cancellazione che non arriva): usare la UI,
  metodi `Future` o `tester.runAsync`; a fine test `env.dispose(tester)`.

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

## 13. Piattaforme (completate in WP-H)

- Android: `applicationId`/namespace `it.mtgscanner.app`, label "MTG
  Scanner", `minSdk = 24`, `compileSdk = 37`; permessi `INTERNET`,
  `ACCESS_NETWORK_STATE`, `CAMERA` (fotocamera non obbligatoria; tolti
  `RECORD_AUDIO` e i permessi di archiviazione del plugin camera);
  `CallbackActivity` di `flutter_web_auth_2` con schema `mtgscanner` e
  `taskAffinity=""` (lo schema chiude solo il browser: la callback OAuth è
  il server loopback, vedi `docs/ai-openrouter.md`); icona adattiva
  generata da `tool/gen_launcher_icon.py`; regole R8 per ML Kit.
- iOS: bundle id `it.mtgscanner.app`, `NSCameraUsageDescription` in
  italiano, display name "MTG Scanner", Swift Package Manager (nessun
  `Podfile`: `permission_handler` abilita la fotocamera da `Info.plist`).

## 14. Assunzioni da verificare

- Nomi condizioni/lingue CardTrader (`cardTraderName`, `cardTraderCode`): WP-E.
- Commissioni di default (`FeeTable.defaults`) e moltiplicatori per
  condizione (`kDefaultConditionMultipliers`): WP-D.
- Schema di callback OAuth accettato da OpenRouter: WP-G (risolto con il
  server loopback; prova su dispositivo da fare).
- `ItemStatus.sold` non era nella lista originale di WP0: aggiunto per
  registrare le vendite (WP-E).
- `Money.parse`: la virgola da sola è sempre decimale (scelta prudente per
  l'input in italiano). Il CSV Cardmarket e il price guide **non** passano
  da `Money.parse`: WP-D/E convertono i numeri JSON/CSV in centesimi con il
  proprio parser (attenzione al `double`: `(x * 100).round()`).
- Mockup vs dati demo: i numeri della Home/Annunci (184,20 €, 47 carte,
  "8 mancanti") non sono riprodotti dai dati demo, solo il Prezzo
  (38,50 → 36,00 / 37,8x, netti 35,40 / 36,05). La card "Pronte da
  vendere", il contatore "Da vendere" e "N carte pronte" in Annunci
  contano le stesse copie: singole pronte da vendere, senza il lotto bulk
  (decisione del product owner, `SellPlan.singlesCount`).
- Permessi Android/iOS per `permission_handler` e `file_picker` (manifest,
  `Info.plist`, macro dei permessi in `Podfile`) e il `minSdk` richiesto dai
  plugin: WP-H.
- I dati demo (`DemoData`) hanno id Scryfall/Cardmarket **finti** (`demo-…`,
  `9000xx`): non usarli come fixture di API reali.
