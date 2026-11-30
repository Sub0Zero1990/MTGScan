# MTG Scanner

App Flutter (Android, predisposta per iOS) per gestire una collezione di
**Magic: The Gathering**: scansioni le carte con la fotocamera, tieni
l'inventario, vedi i prezzi, prepari gli annunci per **CardTrader** e
**Cardmarket** e controlli quali mazzi puoi costruire, anche con idee
suggerite dall'IA. Interfaccia in italiano, nessun server: i dati stanno sul
telefono.

Mockup: `docs/design/MTG_Scanner.pdf` · Architettura, contratti e
ownership: [`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md) · Stato
dell'integrazione e richieste dei package:
[`docs/INTEGRATION.md`](docs/INTEGRATION.md).

## Funzioni

- **Scanner** (ML Kit on-device): riconosce in continuo una o più carte
  ovunque nell'inquadratura e in qualsiasi orientamento, legge titolo e
  riga del collezionista (set, numero, lingua) e cerca la stampa su
  Scryfall; le scritte che non sono carte (scatole, libri, cartellini) non
  fanno partire nessuna ricerca. Ogni carta riconosciuta entra
  nell'inventario *Da confermare* (con Annulla); il pulsante *Carte
  scansionate (N)* apre la lista della sessione: rivedi in Conferma carta,
  *Conferma tutte* o swipe sulle singole carte.
- **Inventario**: stato di ogni copia (da vendere, da tenere, in mazzo,
  lotto bulk, venduta), condizione MT…PO, lingua, foil, posizione (binder e
  pagina, scatole), ricerca e filtri; la barra *N carte da confermare*
  mostra solo quelle (e *Rivedi* apre Conferma carta). Conferma rapida:
  swipe a destra su una carta da confermare (Da vendere o Da tenere,
  scelto nelle Impostazioni), swipe a sinistra per rimuoverla, selezione
  multipla per cambiare stato o rimuovere più carte insieme, sempre con
  Annulla. Backup e ripristino in un file JSON.
- **Prezzi**: trend Scryfall, listino prezzi Cardmarket (low/trend/medie,
  scaricato una volta al giorno) e prezzi del marketplace CardTrader;
  moltiplicatori per condizione e commissioni configurabili. Importi
  sempre in centesimi.
- **Annunci**: piano di vendita con tre strategie (Rapida, Mercato,
  Massimo), netto stimato dopo le commissioni, lotto bulk a parte,
  pubblicazione reale su CardTrader con anteprima, file CSV per lo stock
  Cardmarket. Le vendite CardTrader arrivano da sole (lettura degli ordini
  ogni 15 minuti) e compare il promemoria "rimuovila da Cardmarket".
- **Mazzi**: import da lista testuale (Arena/MTGO/Moxfield) o link Moxfield
  (best effort), carte mancanti con costo per marketplace, bracket
  Commander stimato, wantlist. Le carte dei mazzi protetti non finiscono
  negli annunci.
- **Idee di mazzo con IA** (OpenRouter, a consumo sul tuo account): all'IA
  vanno solo nomi e quantità delle carte.
- **Home**: totale "Pronte da vendere", contatori per stato e lista "Da
  fare" (carte da confermare, vendite da sistemare, mazzi incompleti).

## Requisiti e avvio

- Flutter **3.50.1** (Dart 3.14), JDK 17+ (consigliato 21) e Android SDK
  con piattaforma 37 per la build Android.
- Per i test del database serve `libsqlite3` sulla macchina
  (`sudo apt-get install libsqlite3-dev` su Ubuntu).

```bash
flutter pub get
flutter run                 # su un telefono Android collegato
```

L'app parte **vuota** (nessun dato demo): i dati demo (`DemoData`) esistono
solo nei test.

### Codice generato

Modelli `freezed`/`json_serializable`, DAO e schema Drift e localizzazioni
sono generati e **committati**. Dopo aver modificato un modello, una
tabella o un file ARB:

```bash
tool/codegen.sh             # build_runner (freezed, json, drift) + tutte le l10n
tool/gen_l10n.sh <area>     # solo le stringhe di un'area (core, home, decks…)
python3 tool/gen_launcher_icon.py   # icona dell'app (richiede Pillow)
```

## Collegare gli account

Le chiavi sono salvate solo sul telefono, cifrate (Android Keystore / iOS
Keychain tramite `flutter_secure_storage`), e non finiscono nel backup.

- **CardTrader**: Impostazioni → CardTrader. Il token API personale si
  trova, da utente autenticato, nella pagina della documentazione API di
  CardTrader (il link è nella schermata). L'app verifica il token con
  `/info`; da lì in poi pubblica gli annunci (sempre dopo l'anteprima) e
  legge gli ordini per registrare le vendite.
- **OpenRouter**: Impostazioni → OpenRouter → "Collega". Si apre il login
  di OpenRouter (OAuth PKCE); dopo l'autorizzazione la chiave viene
  salvata e si sceglie il modello. "Scollega" cancella la chiave dal
  telefono; per revocarla davvero c'è il link alle chiavi di OpenRouter.
- **Cardmarket**: le API sono chiuse alle nuove app. "Esporta file per
  Cardmarket" in Annunci crea il CSV dello stock da caricare dal sito; le
  vendite Cardmarket si segnano a mano.
- **Listino prezzi Cardmarket** (~27 MB): si aggiorna da solo al massimo
  una volta al giorno, **solo su Wi-Fi**. In Impostazioni → Prezzi si può
  consentire il download su rete mobile o premere "Aggiorna ora".

## Test

```bash
flutter analyze
flutter test                                  # tutti: unit, widget, golden, integrazione
flutter test test/integration                 # solo i flussi end-to-end
flutter test --tags golden                    # solo i golden
flutter test --update-goldens --tags golden   # rigenera i golden (solo modifiche volute)
```

- I servizi nei test sono i fake di `lib/core/fakes/` (default degli helper
  in `test/helpers/test_app.dart`), con database Drift in memoria.
- I test d'integrazione (`test/integration/`, helper
  `test/helpers/integration.dart`) usano il grafo **reale** dei provider
  con i soli client HTTP finti: nessuna richiesta di rete. Flussi coperti:
  scansione → conferma → inventario → annuncio → export CSV; import mazzo →
  protezione → esclusione dagli annunci; ordine CardTrader → venduta e
  to-do; backup → ripristino; servizi in background.
- I golden caricano i font del progetto (Inter, Space Grotesk, Material
  Icons) dal bundle: il risultato non dipende dai font installati e la
  tolleranza è dello 0,5%. Sono generati su Linux.

## Build

```bash
flutter build apk --debug       # build/app/outputs/flutter-apk/app-debug.apk
flutter build apk --release     # firmata con la chiave di debug (solo prove)
flutter build apk --release --split-per-abi   # APK più piccoli, uno per ABI
```

- `applicationId` e bundle id iOS: `it.mtgscanner.app`; nome "MTG
  Scanner"; `minSdk` 24, `compileSdk` 37 (richiesto da
  `permission_handler_android`).
- Per pubblicare serve un keystore di release (`android/key.properties`,
  escluso da git) al posto della chiave di debug.
- iOS: le dipendenze native passano da Swift Package Manager (ML Kit 1.0.3
  esiste solo così); serve un Mac con Xcode (`flutter build ios
  --no-codesign`, job manuale nella CI).

## CI

`.github/workflows/ci.yml` (GitHub Actions, Ubuntu): `pub get`, controllo
che il codice generato sia aggiornato, `dart format`, `flutter analyze`,
`flutter test` (golden inclusi), `flutter build apk --debug` con l'APK
caricato come artifact. Un job manuale (`workflow_dispatch`, opzione
"ios") compila iOS senza firma su macOS.

## Architettura in breve

Riverpod per lo stato e l'iniezione delle dipendenze, `go_router` con una
shell a 5 tab, Drift (SQLite) per i dati, `dio` per la rete. Ogni area
(`lib/features/<area>/`) implementa contratti condivisi
(`lib/core/contracts/`) collegati in `lib/core/di/`; i fake degli stessi
contratti servono come specifica e nei test. Dettagli in
[`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md); note per area in
`docs/scryfall.md`, `docs/scanner.md`, `docs/pricing.md`,
`docs/cardmarket-csv.md`, `docs/decks.md`, `docs/ai-openrouter.md`.

## Limiti noti e verifiche sul dispositivo

Lo sviluppo è avvenuto senza emulatore né telefono: la logica è coperta da
test con sorgenti finte, ma queste parti vanno provate su un dispositivo
vero prima di un rilascio.

- **Fotocamera e OCR**: avvio e rilascio della fotocamera, torcia,
  rotazione dei frame, qualità della lettura della riga del collezionista
  (testo minuscolo), taratura dello stabilizzatore, permesso negato o
  negato per sempre (`docs/scanner.md`). Solo lingue in alfabeto latino.
- **OAuth OpenRouter**: ritorno dal browser con il server locale
  (`http://localhost:<porta>/callback`) e chiusura della Custom Tab /
  `ASWebAuthenticationSession` (`docs/ai-openrouter.md`).
- **CardTrader con un token vero**: nessun endpoint autenticato è stato
  chiamato davvero (la reference è dietro Cloudflare). Da provare `/info`,
  quotazioni, `bulk_create` + job, lettura degli ordini e mappature di
  condizioni/lingue (`docs/cardmarket-csv.md` §2).
- **Import CSV su Cardmarket** per un venditore privato: formato ricavato
  dall'export, l'import non è stato provato (`docs/cardmarket-csv.md` §1).
- **Backup**: scelta del file (`file_picker`) e condivisione (`share_plus`)
  su Android e iOS.
- **Rete**: rilevamento Wi-Fi / rete mobile (`connectivity_plus`) per il
  listino prezzi.
- La firma di release, le icone adattive su launcher diversi e la build
  iOS non sono state verificate.
- Bracket Commander "stimato" e import da link Moxfield sono best effort.
