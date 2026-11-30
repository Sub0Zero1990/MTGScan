# Integrazione v1 (WP-H)

Esito dell'integrazione dei package A–G e delle richieste registrate in
`docs/requests/A.md` … `G.md`. Legenda: **fatto**, **non serve** (superato
o già risolto), **rinviato** (motivato, candidato a una v2).

## Decisioni del product owner

| # | Decisione | Dove |
|---|---|---|
| 1 | Il listino prezzi Cardmarket (~27 MB) si scarica in automatico **solo su Wi-Fi**; interruttore "Consenti download su rete mobile" e pulsante "Aggiorna ora" in Impostazioni → Prezzi. Al massimo un download al giorno. | `connectivity_plus` → `NetworkStatus` (`lib/core/platform/network_status.dart`, `networkStatusProvider`); `PriceGuideUpdater.automaticDownloadAllowed` (esito `deferred`, nessun tentativo registrato); `PriceGuideAutoRefresh` (avvio, ritorno del Wi-Fi, consenso); chiave `pricing.priceGuideOnMobileData`. "Aggiorna ora" (`refresh(force: true)`) arrivato durante un controllo automatico ne attende la fine e scarica comunque se quello non ha scaricato. |
| 2 | Il contatore "Da vendere" e la card gialla "Pronte da vendere" contano la stessa cosa: copie **singole** pronte da vendere, **senza bulk**; il bulk compare a parte ("Lotto bulk: N carte"), come in Annunci. | `SellPlan.singlesCount` / `singlesTotal` / `bulkTotal`; Home (`home_screen.dart`) e "N carte pronte" in Annunci. Le copie trattenute per i mazzi non sono "da vendere". |
| 3 | `applicationId` e bundle id iOS `it.mtgscanner.app`, nome "MTG Scanner". | `android/app/build.gradle.kts`, `MainActivity` in `it.mtgscanner.app`, `ios/Runner.xcodeproj`, `Info.plist`. |
| 4 | L'app reale parte con il database **vuoto**; i dati demo restano nei test. | `core_providers.dart` (nessun seed). Il seed demo di debug facoltativo non è stato aggiunto. |

## Grafo dei provider (app reale)

Tutti i contratti puntano alle implementazioni reali; i test continuano a
usare i fake per default (`fakeServiceOverrides()`).

| Provider | Implementazione |
|---|---|
| `appDatabaseProvider` | Drift su file `mtg_scanner.sqlite` (`drift_flutter`, isolate in background) |
| `secureStoreProvider` | `FlutterSecureStore` (Keystore / Keychain) |
| `settingsStoreProvider` | `DriftSettingsStore` (`app_settings`) |
| `networkStatusProvider` | `ConnectivityNetworkStatus` (nuovo) |
| catalogo, scanner, inventario/backup, prezzi/commissioni, marketplace, mazzi, IA | quelli collegati da A–G nei rispettivi `lib/core/di/<area>_providers.dart` |
| `backgroundServicesProvider` | nuovo (`app_providers.dart`), osservato da `MtgScannerApp`: tiene vivi `orderPollingProvider` (ordini CardTrader ogni 15 minuti) e `priceGuideAutoRefreshProvider` |

- **Cicli di provider**: nessuno. `deckRepositoryProvider` dipende da
  `inventoryRepositoryProvider`, l'inventario non dipende dai mazzi
  (verificato dai test d'integrazione sul grafo reale).
- **Scryfall**: un solo `scryfallClientProvider` (un solo rate limiter);
  i prezzi passano da `CatalogRepository.printsByIds`.
- **Test d'integrazione**: `test/helpers/integration.dart`
  (`IntegrationEnv`) sostituisce solo i client HTTP (Scryfall, price
  guide, CardTrader, OpenRouter, import da link), il `SecureStore` e la
  condivisione file. `baseTestOverrides()` mette una rete Wi-Fi finta e
  spegne i servizi in background in tutti i test, tranne
  `test/app/background_services_test.dart`, che prova il provider vero
  (avvio unico, polling ogni 15 minuti, stop allo smontaggio).

## Schema del database: resta v1

Nessuna richiesta accettata richiede una colonna nuova. Le richieste di
schema v2 sono state valutate e **rinviate**: valore basso per la v1 e
rischio non nullo (migrazione, conversione dei backup v1, aggiornamento di
più package).

| Proposta | Valore oggi | Perché rinviata |
|---|---|---|
| `max_fee` in `marketplace_fees` (tetto 100 € di Cardmarket, D §2) | solo copie sopra 2.000 € | cambia anche `MarketplaceFee` (contratto) e la formula di D |
| `merge_key` univoco in `inventory_items` (C §6) | nessuno: le transazioni Drift sono serializzate (verificato da C con 20 `addItem` concorrenti) | colonna calcolata da mantenere in tutte le scritture |
| `fetched_at` del catalogo nomi (A §4) | nessuno: `SettingsStore` ora è persistente | — |
| `properties_json` dei blueprint CardTrader (E §7) | avvisi anticipati nell'anteprima per i blueprint in cache | l'anteprima di CardTrader segnala comunque gli errori |
| `ListingStatus.pending` + uuid del job (E §9) | stato "da verificare" visibile fuori da Annunci | oggi `draft` + `pending:<uuid>` funziona ed è testato |

Il backup continua ad accettare solo `schemaVersion` 1 (C §2): la
conversione v1→v2 andrà scritta insieme alla v2.

## Richieste dei package

### A – Catalogo (`docs/requests/A.md`)
1. Rhystic Study WOT è il n. 25 — **fatto**: `DemoData.rhysticStudy` ora
   `wot`/`25` (`rhystic-study-wot-25`), test e golden aggiornati.
2. `settingsStoreProvider` reale — **fatto** (`DriftSettingsStore`).
3. Client Scryfall condiviso — **fatto/verificato**: nessun altro package
   crea un `ScryfallClient`.
4. `fetched_at` per l'indice nomi — **rinviato** (v2, vedi sopra).

### B – Scanner (`docs/requests/B.md`)
1. Macro `PERMISSION_CAMERA=1` nel `Podfile` — **non serve**: in Flutter
   3.50 iOS usa Swift Package Manager e `google_mlkit_text_recognition`
   1.0.3 non ha podspec (solo `Package.swift`), quindi non c'è un
   `Podfile`. Il `Package.swift` di `permission_handler_apple` abilita la
   fotocamera leggendo `NSCameraUsageDescription` da `Info.plist` (già
   presente). Da verificare con la prima build su Mac.
2. `AppChip` compatto — **fatto**: `dense`, `padding`, `height`;
   rimosso `CompactChip`.
3. `AppSegmentedControl` a pillola — **fatto**: `pill: true`, usato dal
   selettore della destinazione nelle opzioni rapide dello scanner (le tre
   modalità sono state sostituite da una sola con #15).
4. Recognizer nei test — **fatto**: `baseTestOverrides()` usa
   `FakeCardRecognizer`; `cameraPermissionProvider` non è tra i fake.

### C – Inventario e Home (`docs/requests/C.md`)
1. FK `deck_id` con fake/reale misti — **non serve**: inventario e mazzi
   sono entrambi reali.
2. Backup e migrazioni — **fatto per v1**: lo schema resta v1.
3. Permessi `file_picker`/`share_plus` — **fatto**: nessun permesso di
   archiviazione (selettore di sistema e `FileProvider` del plugin);
   rimossi `RECORD_AUDIO`, `WRITE_EXTERNAL_STORAGE` e il
   `READ_EXTERNAL_STORAGE` implicito, dichiarati dal plugin camera. Prova
   su dispositivo da fare.
4. `DetailBackRow` in una `ListView` — **fatto** (vedi D §4).
5. "Tutte" include `pendingConfirm` e `bulk` — nota, nessuna azione.
6. `merge_key` univoco — **rinviato** (v2).
7. `setStatus(sold)` per vendere tutte le copie — nota per E, rispettata
   da `OrderSyncService`.
8. Fake con quantità < 1 — **rinviato**: il fake è solo per i test; il
   reale lancia `ArgumentError`.
9. Segreti esclusi dal backup — verificato dal test d'integrazione 4.
10. `AppChip` compatto — **fatto**: rimosso `_FilterChip` dell'Inventario.
11. Righe uguali dopo l'eliminazione di una posizione — nota, innocuo.
12. Ordinamento a parità di `addedAt` — nota.

### D – Prezzi (`docs/requests/D.md`)
1. Commento di `FeeTable.defaults` — **fatto** (rimanda a
   `docs/pricing.md`); valori e seed invariati, `DriftFeeCalculator`
   applica le tariffe pubbliche al primo avvio.
2. Tetto massimo della commissione — **rinviato** (v2).
3. `ValueStore.watch` / `combineLatestList` — **fatto**: `onCancel`
   sincrono (`unawaited(cancel())`, niente `out.close()`), anche in
   `switchMap`; `ValueStore.close()` non attende la `done` del broadcast.
   Regressione in `test/core/utils/streams_test.dart` (`testWidgets`). I
   `firstValue()` di D ed E restano: servono anche per gli stream Drift
   nei widget test.
4. `DetailBackRow` centrata — **fatto**: `Align` dentro il widget, tolti
   gli `Align` locali (catalogo, Lotto bulk, Collega CardTrader, Backup,
   Commissioni).
5. Avvio — **fatto**: controllo del price guide all'avvio e al ritorno del
   Wi-Fi (decisione 1). `marketQuote` di CardTrader è chiamato da D sempre
   con NM e restituisce il prezzo più basso del marketplace (WP-E).
6. Nota `price_quotes` — **fatto** in `ARCHITECTURE.md` §7.

### E – Marketplace (`docs/requests/E.md`)
1. Polling ordini alla radice — **fatto** (`backgroundServicesProvider`).
2. Annunci/vendite con l'inventario reale — **fatto** (tutto reale).
3. `DetailBackRow` — **fatto**.
4. `Stream.first` nei widget test — **fatto** (vedi D §3).
5. `FakeSalesRepository.recordSale` idempotente — **fatto**, con test in
   `fakes_behaviour_test.dart`.
6. Testi di `SalesTodoSource` nell'ARB — **fatto**: tutte e tre le fonti
   "Da fare" usano l'ARB core (`todo…`).
7. `properties_json` — **rinviato** (v2).
8. Nessuna richiesta.
9. `ListingStatus.pending` — **rinviato** (v2).
10. `OrderLine.externalRef` (`user_data_field`) — **rinviato**: cambio di
    contratto congelato; oggi l'abbinamento usa il product salvato, poi
    stampa/blueprint, e nel dubbio non segna nulla.

### F – Mazzi (`docs/requests/F.md`)
1. `PriceService.watchPriceUpdates()` — **rinviato**: cambio di contratto
   (fake, D, F); il completamento si aggiorna comunque a ogni cambio di
   lista, inventario o moltiplicatori.
2. Contatore delle idee salvate — **rinviato**: la lettura in sola lettura
   di `ai_deck_ideas` funziona; un provider di G andrebbe aggiunto insieme.
3. Eliminazione di un mazzo — già risolto in F.
4. Integrazione — **fatto**: app reale vuota, nessun seed demo; i test
   d'integrazione smontano l'albero prima della fine (timer Drift).
   `DetailHeader.titleStyle` — **rinviato** (header locale di F
   funzionante).
5. Finish *etched* — **rinviato** (modello).

### G – IA (`docs/requests/G.md`)
1. Schema `mtgscanner` — **fatto**: commento del manifest aggiornato.
2. Store reali — **fatto**: chiave e modello sopravvivono al riavvio.
3. Prova su dispositivo — da fare (README, "Limiti noti").
4. Override di `openRouterClientProvider` nei test d'integrazione —
   **fatto** (`IntegrationEnv`).
5. `android:taskAffinity=""` sul `CallbackActivity` — **fatto**.

## "Da fare" in Home

| Fonte | Dati | Route |
|---|---|---|
| `PendingConfirmTodoSource` | righe `pendingConfirm` (Drift) | `AppRoutes.confirm()` (tutte) |
| `SalesTodoSource` | `sale_events` non risolte | `AppRoutes.listings` ("Fatto" chiude) |
| `DeckMissingTodoSource` | mazzi con carte mancanti | `AppRoutes.deck(id)` |

Testi nell'ARB core; coperte dai test d'integrazione 1 e 3.

## Piattaforme

- **Android**: `it.mtgscanner.app`, `minSdk` 24 (massimo richiesto dai
  plugin), `compileSdk` 37 (`permission_handler_android`), `targetSdk` di
  Flutter (36). Permessi: `INTERNET`, `ACCESS_NETWORK_STATE`, `CAMERA`
  (fotocamera facoltativa, `camera.any` non obbligatoria); nessun permesso
  di audio o archiviazione. Icona adattiva
  (`tool/gen_launcher_icon.py`), splash scuro. R8: regole per i
  riconoscitori ML Kit non inclusi (`proguard-rules.pro`). Release firmata
  con la chiave di debug finché non c'è un keystore.
- **iOS** (non compilabile qui): bundle id `it.mtgscanner.app`,
  `CFBundleName` "MTG Scanner", `NSCameraUsageDescription`,
  `LSApplicationQueriesSchemes` (https), SPM (vedi B §1), deployment
  target 15.0 (quello di ML Kit). Nessun `CFBundleURLTypes` (G §1).

## Build e CI

- `flutter build apk --debug` / `--release`; vedi il README.
- CI: `.github/workflows/ci.yml` (dettagli nel README).
