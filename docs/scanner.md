# Scanner (WP-B)

Riconoscimento delle carte con la fotocamera, modalità Singola / Raffica /
Lotto e schermata Conferma carta. Flussi: `docs/ARCHITECTURE.md` §4.2.

## Struttura

```
lib/features/scanner/
  application/
    ocr_frame.dart             righe OCR in puro Dart (testo + posizione)
    ocr_parser.dart            OcrParser: titolo, riga collezionista, lingua, foil
    scan_stabilizer.dart       ScanStabilizer: N frame concordi, cambio frame, cooldown
    card_resolver.dart         CardResolver: CatalogRepository → stampe candidate
    camera_card_recognizer.dart  CardRecognizer con anteprima vera (interfaccia)
    camera_permission.dart     CameraPermissionService (interfaccia)
    scan_session.dart          stato di una sessione scanner (Singola/Raffica/Lotto)
    confirm_session.dart       logica di Conferma carta ("x di N")
  data/
    mlkit_card_recognizer.dart MlKitCardRecognizer (pipeline + throttling)
    camera_frame_source.dart   CameraFrameSource + PluginCameraFrameSource (plugin camera)
    mlkit_text_reader.dart     OcrTextReader + MlKitTextReader (ML Kit, latino)
    input_image_converter.dart CameraImage → InputImage (NV21, YUV_420_888, BGRA8888)
    permission_handler_camera_permission.dart
  presentation/
    scanner_screen.dart, confirm_card_screen.dart, widgets/
lib/core/di/scanner_providers.dart  cardRecognizerProvider (ML Kit), cameraPermissionProvider
```

Pipeline: frame della fotocamera → (throttling: un frame alla volta, almeno
300 ms tra due frame analizzati) → `InputImage` → ML Kit Text Recognition
(script latino) → `OcrFrame` → `OcrParser` → `ScanStabilizer` →
`CardResolver` → `RecognizedCard` sullo stream `recognitions`.

Lo scanner decide l'anteprima dal tipo del recognizer: con un
`CameraCardRecognizer` (ML Kit) mostra la fotocamera e chiede il permesso;
con il `FakeCardRecognizer` (test, demo, `baseTestOverrides()`) mostra il
segnaposto del mockup e non tocca plugin né permessi.

## Riga collezionista riconosciuta

| Cornice | Esempio | Note |
|---|---|---|
| M15–2022 | `023/271 R` + `WOT • EN Artista` | frazione numero/totale |
| 2023+ (da March of the Machine) | `R 0023` + `WOT • EN` | 4 cifre, rarità davanti; accettato anche `0023 R` |
| Premium (foil) | `WOT ★ EN` | stella al posto del pallino → `foilHint` |
| 8th Edition–M14 | `… Wizards of the Coast, Inc. 45/143` | solo numero, nessun set |
| Pre-8th | — | solo il titolo (ricerca fuzzy) |

Rumore tollerato: `O/o/Q/D→0`, `I/l/i/|/!→1`, `S/s→5`, `B→8`, `Z/z→2`,
`G→6` nei numeri; `lT/1T→IT`, `K0→KO`, `5P→SP` nelle lingue; pallino letto
come `·`, `.`, `-` o perso (con set e lingua in maiuscolo); stella letta come
`*` o `☆`; spazi attorno alla `/`; righe fuse; cifre nei titoli (`L1ghtning`,
`Rhy5tic`); costo di mana letto come lettere in coda al titolo. Le frazioni
con totale < 20 (forza/costituzione `3/3`) sono scartate, salvo numero con
zeri iniziali (`001/008` di Signature Spellbook, `07/15` di From the Vault:
F/C non li hanno mai). I set code letti
male (`W0T`) sono corretti dal resolver confrontando le varianti con
`CatalogRepository.sets()`.

Lingue: `EN IT DE FR ES PT` (+ `SP` per lo spagnolo), e `JP KO/KR RU CS CT`
mappate su `CardLanguage` (lingua letta, ma titolo non latino ignorato).

## Titolo e set+numero in disaccordo

`CardResolver`: se la ricerca fuzzy del titolo porta alla stessa carta di
set+numero, il titolo era solo rumoroso (vale set+numero, confidenza 0,9);
se il nome trovato somiglia al titolo letto (fino a ~1/3 di errori) vince il
titolo (numero letto male, confidenza 0,6); altrimenti (riga del testo presa
per titolo) vince set+numero.

## Ciclo di vita del recognizer

`start`/`stop`/`dispose` sono serializzati: uno `stop` arrivato mentre la
fotocamera si apre la chiude appena aperta. Una carta risolta dopo `stop`
non viene emessa (e lo stabilizzatore la sblocca, così al riavvio si
riconosce di nuovo). Al riavvio lo stabilizzatore mantiene la carta
bloccata: la carta rimasta inquadrata (ritorno da Conferma carta o dal
background) non viene aggiunta due volte in Raffica/Lotto.

## Fatti verificati / da verificare

Verificati (fonti pubbliche, novembre 2026):
- Collector number a 4 cifre senza totale e rarità spostata davanti al numero
  a partire da March of the Machine (mtg.wiki "Collector number" tramite
  ricerca; pagina non scaricabile direttamente).
- Le carte premium separano set e lingua con una stella invece del pallino
  (blog regole dei Magic Judges).
- API dei plugin dal sorgente nel pub cache: `camera` 0.12.2 /
  `camera_android_camerax` 0.7.6+2 (con `ImageFormatGroup.nv21` lo stream
  CameraX restituisce un solo piano NV21, formato raw 17),
  `google_mlkit_commons` 1.0.3 (`InputImage.fromBytes`, formati supportati:
  Android NV21/YV12/YUV_420_888, iOS YUV420/BGRA8888; rotazione ignorata su
  iOS), `google_mlkit_text_recognition` 1.0.3 (`TextRecognizer(script:
  latin)`), `permission_handler` 13 (su Android `status` non restituisce mai
  `permanentlyDenied`: lo si scopre solo dopo `request()`).

Non verificati:
- Codice lingua `SP` per lo spagnolo (noto, non confermato da fonte
  ufficiale: sono accettati sia `SP` sia `ES`).
- Formato esatto della riga su tutte le cornici speciali (showcase, borderless,
  Secret Lair, liste): coperti dai casi generali, non da fixture reali.

## Da verificare sul dispositivo

Fotocamera e ML Kit non girano nel container di sviluppo: la logica è
testata con sorgenti finte, ma servono prove su telefono per:
- avvio della fotocamera posteriore, anteprima a tutto schermo (ritaglio
  `BoxFit.cover`) e torcia;
- stream NV21 su Android e BGRA su iOS, rotazione in verticale (ML Kit deve
  restituire le righe dritte: altrimenti titolo e riga collezionista non
  vengono letti);
- qualità dell'OCR sulla riga collezionista (testo di ~6 pt): eventualmente
  aumentare la risoluzione (`ResolutionPreset.veryHigh`) o ritagliare il
  frame sul mirino;
- taratura di `ScanStabilizer` (3 frame concordi, 3 frame di cambio,
  1,2 s di cooldown) e del throttling (300 ms) su telefoni di fascia bassa;
- permesso negato / negato per sempre / ritorno dalle impostazioni;
- rilascio della fotocamera in background e sopra lo scanner (Conferma
  carta, ricerca carte, posizioni).

## Dipendenze da altri package

- WP-A: `CardSearchScreen(selectMode: true)` fa `context.pop(cardPrint)`
  ("Altre" in Conferma carta).
- WP-C: `LocationsScreen(selectMode: true)` fa `context.pop(location)`
  (Posizione); la pagina del binder la chiede lo scanner.
- WP-D: `PriceService.snapshot` per trend e totali.
- Impostazione `SettingsKeys.defaultLocationId`: posizione delle nuove carte.
