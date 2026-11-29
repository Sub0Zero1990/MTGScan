# Scanner (WP-B)

Riconoscimento delle carte con la fotocamera, modalità Singola / Raffica /
Lotto e schermata Conferma carta. Flussi: `docs/ARCHITECTURE.md` §4.2.

## Struttura

```
lib/features/scanner/
  application/
    ocr_frame.dart             righe OCR in puro Dart (testo, rettangolo, angoli, angolo)
    card_clusterer.dart        CardClusterer: righe del frame → una lista di righe per carta
    ocr_parser.dart            OcrParser: titolo, riga collezionista, lingua, foil (una carta)
    scan_stabilizer.dart       ScanStabilizer: più carte insieme, frame concordi, blocco, copie
    orientation_scheduler.dart rotazione di prova dei frame (carte di traverso/capovolte)
    recognizer_health.dart     RecognizerHealthMonitor: avviso per OCR/fotocamera guasti
    card_resolver.dart         CardResolver: CatalogRepository → stampe candidate (cache, prefetch)
    camera_card_recognizer.dart  CardRecognizer con anteprima vera (interfaccia)
    camera_permission.dart     CameraPermissionService (interfaccia)
    scan_session.dart          stato di una sessione scanner (Singola/Raffica/Lotto)
    confirm_session.dart       logica di Conferma carta ("x di N")
  data/
    mlkit_card_recognizer.dart MlKitCardRecognizer (pipeline, throttling, log dei tempi)
    camera_frame_source.dart   CameraFrameSource + PluginCameraFrameSource (plugin camera)
    mlkit_text_reader.dart     OcrTextReader + MlKitTextReader (ML Kit, latino)
    input_image_converter.dart CameraImage → InputImage (NV21, YUV_420_888, BGRA8888), rotazione di prova
    permission_handler_camera_permission.dart
  presentation/
    scanner_screen.dart, confirm_card_screen.dart, widgets/
lib/core/di/scanner_providers.dart  cardRecognizerProvider (ML Kit), cameraPermissionProvider
```

## Pipeline

```
fotocamera 1080p NV21 ──(wantsFrame: un frame alla volta)──▶ InputImage
  ──▶ rotazione di prova (+0/+90/+270/+180, OrientationScheduler)
  ──▶ ML Kit Text Recognition (latino, frame intero) ──▶ OcrFrame (righe con angoli)
  ──▶ CardClusterer ──▶ una OcrFrame per carta, in coordinate della carta
  ──▶ OcrParser (per carta) ──▶ OcrReading[]  ──▶ CardResolver.prefetch (subito*)
  ──▶ ScanStabilizer.addFrame ──▶ letture accettate
  ──▶ CardResolver.resolve (in parallelo, già in cache) ──▶ RecognizedCard, una per evento
```

\* con set + numero subito; con il solo titolo dal secondo frame che legge
lo stesso titolo (vedi Velocità).

Lo scanner decide l'anteprima dal tipo del recognizer: con un
`CameraCardRecognizer` (ML Kit) mostra la fotocamera e chiede il permesso;
con il `FakeCardRecognizer` (test, demo, `baseTestOverrides()`) mostra il
segnaposto del mockup e non tocca plugin né permessi.

### Più carte nello stesso frame (`CardClusterer`)

ML Kit legge tutto il frame; le righe vengono separate per carta con un
modello della carta (63 × 88 mm, misure della cornice M15+):

- ogni riga ha una **direzione di lettura** dagli angoli di ML Kit
  (`cornerPoints`, "in senso orario dall'angolo in alto a sinistra"; `angle`
  solo se mancano), quindi i calcoli si fanno nel sistema di riferimento
  della carta: carte ruotate di 90°/180°/270° o inclinate e carte con
  orientamenti diversi nello stesso frame si trattano allo stesso modo. La
  documentazione non dice se quell'angolo in alto a sinistra è del testo o
  dell'immagine, quindi il clustering non ne dipende: l'**asse** della riga
  è il suo lato lungo; il **verso** viene dall'ordine degli angoli (o da
  `angle` se partono da un lato corto) ed è solo un'ipotesi, perché la
  coppia titolo + riga collezionista si cerca in tutti e due i versi (quello
  degli angoli preferito) e dà il verso della carta; i confronti tra righe
  usano solo l'asse e i rettangoli nelle coordinate della carta si
  ricavano dai quattro angoli in qualunque ordine. I test coprono angoli
  nel verso del testo e nell'ordine dell'immagine, con e senza `angle`;
- **ancore**: titoli candidati (`OcrParser.cleanTitle`) e righe
  collezionista (`OcrParser.isCollectorLine`), queste ultime unite in gruppi
  (riga del numero + riga del set);
- un titolo e un gruppo collezionista sono della stessa carta se il gruppo è
  ~78 mm sotto il titolo (14–42 altezze di titolo, 25–90 altezze della riga
  collezionista), allineato a sinistra (pendenza −0,2…0,5) e con la stessa
  direzione (±22°); le coppie migliori vengono scelte per prime e danno
  posizione, rotazione e **scala** (px/mm) della carta; una coppia la cui
  carta conterrebbe, a metà, la riga collezionista di un'altra (coppia che
  "salta" una carta in colonna) è scartata;
- i titoli rimasti fuori diventano carte "solo titolo" (scala dall'altezza
  del titolo, tarata sulle carte misurate nello stesso frame); un titolo
  con una scala lontana da quella delle carte misurate (> ×1,4) o il cui
  rettangolo conterrebbe il titolo di un'altra carta è testo estraneo; i
  gruppi collezionista rimasti diventano carte "solo riga collezionista"
  (la carta è sopra);
- ogni riga va alla carta che la contiene (prima le carte misurate, poi la
  più vicina al centro); il **testo attorno** (scatole, cartellini, altre
  scritte) resta fuori e viene scartato;
- costo: O(n log n) + O(t·c + k·n) confronti (t titoli, c gruppi, k carte):
  ~100 righe / 12 carte in ~3–5 ms nei test (JIT, PC di sviluppo), meno
  in AOT; trascurabile rispetto all'OCR.

Ogni carta viene poi letta da `OcrParser` come prima (titolo = prima riga
"da nome" dall'alto, riga collezionista dal basso) sulle sue sole righe.

Limiti noti: due carte sovrapposte o a contatto perfetto con il titolo di
una allineato alla riga collezionista dell'altra; carte "solo titolo" con
testo estraneo più grande vicino e nessuna carta misurata nel frame (il
testo estraneo può essere preso per titolo); righe che ML Kit fonde tra due
carte affiancate (succede solo con spazi tra le carte di pochi mm).

### Orientamento (`OrientationScheduler`)

ML Kit legge bene il testo dritto o poco inclinato, male quello di
traverso o capovolto. Un frame senza carte viene riprovato **nei frame
successivi** con la rotazione dei metadati aumentata (`0, 90, 0, 270, 0,
180`: la rotazione dritta un frame sì e uno no, così una carta dritta che
entra viene letta al più un frame dopo). Una rotazione che trova carte resta
in uso; con tutte le carte già accettate un frame ogni 4 prova le altre
(carte orientate diversamente sul tavolo). Mentre una carta sta per essere
accettata non si prova niente, ma se qualcosa resta in attesa per più di 12
frame (testo attorno letto a tratti, carta illeggibile) si riprende a
provare un frame ogni 4: altrimenti in una scena piena di scritte le carte
di traverso non verrebbero mai trovate. **Mai più di un OCR per frame**:
il caso comune non rallenta. I byte del frame non vengono copiati. Su iOS
il plugin ignora la rotazione dei metadati: lì vale solo la lettura dritta.

### Stabilizzazione di più carte (`ScanStabilizer`)

Una *traccia* per carta, riconosciuta dal contenuto (set + numero, o
titolo simile), non dalla posizione:

- accettata dopo **2 frame** concordi se ogni lettura ha titolo + set +
  numero (lettura forte), altrimenti dopo **3**; un frame in cui la carta
  non viene letta non azzera il conteggio (due di fila sì);
- poi **bloccata** finché manca per 3 frame letti con la sua rotazione (i
  frame di prova con altre rotazioni non contano): una carta che resta
  inquadrata non viene mai aggiunta due volte, una tolta viene sbloccata
  mentre le altre restano bloccate;
- **cooldown per carta** (1,2 s): la stessa carta non si riaccetta subito
  dopo uno sfarfallio; carte diverse non si aspettano a vicenda;
- una **lettura sbagliata** di una carta bloccata che resta inquadrata
  (numero letto male per qualche frame, titolo molto rumoroso: stesso set,
  titolo simile a meno di 1/3 dei caratteri) la tiene bloccata invece di
  diventare un doppione, per al più 8 frame di fila senza la lettura
  giusta (una carta diversa con un nome simile messa al suo posto viene
  accettata poco dopo); se la carta è letta nello stesso frame la lettura
  diversa è un'altra carta (due stampe dello stesso set con lo stesso
  nome);
- una lettura che va bene per più carte (solo il titolo, con stampe
  diverse dello stesso nome inquadrate, es. Forest di set diversi) tiene
  viva una di quelle non lette nel frame senza contare come conferma: non
  diventa una copia in più dell'altra;
- **due copie della stessa carta** inquadrate insieme (due letture concordi
  nello stesso frame) sono due carte; una copia che si aggiunge mentre
  l'altra resta inquadrata viene accettata dopo 3 frame con una copia in
  più; una copia tolta per 3 frame abbassa il conteggio (rimessa conta di
  nuovo). Due copie identiche non si distinguono tra loro: se una esce e
  un'altra entra nello stesso momento non cambia niente.

Il recognizer emette **una `RecognizedCard` per carta**, nell'ordine in cui
le carte sono state viste.

### Modalità

- **Raffica** e **Lotto**: ogni carta emessa viene aggiunta
  (`pendingConfirm` / `bulk`), anche più carte inquadrate insieme.
- **Singola**: la prima carta apre il bottom sheet (Correggi / Conferma);
  le carte riconosciute mentre il risultato è in attesa formano un gruppo:
  con 2 o più carte il pannello mostra "N carte riconosciute", l'elenco, il
  totale e **Rivedi N carte**, che le salva tutte `pendingConfirm` (in
  ordine di scansione) e apre Conferma carta "1 di N"; **Annulla** le
  scarta.
- Il prezzo arriva dopo la scrittura nell'inventario e non ritarda la carta
  successiva.

### Avviso "Riconoscimento del testo non disponibile"

`CardRecognizer.health` / `healthChanges` (`RecognizerHealth`), calcolato da
`RecognizerHealthMonitor`:

| Stato | Quando | Motivo mostrato |
|---|---|---|
| `textRecognitionFailing` | 5 errori OCR di fila, oppure ≥ 2 di fila e nessuna lettura riuscita da 3 s, oppure una lettura in corso da 6 s (OCR bloccato, né risultato né errore) | "Il riconoscimento del testo non riesce a leggere le immagini della fotocamera." |
| `unsupportedFrames` | 5 frame di fila non convertibili in `InputImage` | "La fotocamera invia immagini in un formato che il riconoscimento non sa leggere." |
| `noFrames` | nessun frame dalla fotocamera per 3 s dall'avvio dello stream o dall'ultimo frame (controllo ogni secondo) | "La fotocamera non sta inviando immagini." |

Gli errori isolati restano silenziosi (solo `debugPrint`, limitato). L'avviso
sparisce da solo al primo frame letto; **Riprova** fa `stop` + `start` del
recognizer (riapre la fotocamera e, dopo errori OCR o un OCR bloccato,
ricrea il `TextRecognizer` di ML Kit). Allo `stop` lo stato torna `ok`.

### Guida dell'inquadratura

Nessun mirino: quattro angoli gialli discreti ai bordi di tutta l'area della
fotocamera e "Inquadra una o più carte". Le carte si riconoscono ovunque
nell'inquadratura, a qualunque distanza leggibile.

## Velocità

Obiettivo: il minor tempo possibile tra l'ingresso di una carta
nell'inquadratura e la sua aggiunta, senza perdere precisione.

| Passo | Scelta | Costo atteso (da misurare) |
|---|---|---|
| Throttling | un frame alla volta, il successivo parte appena finisce l'OCR (nessun intervallo minimo: `minFrameInterval = 0`); i frame scartati non vengono convertiti in `InputImage` (ma il plugin `camera_android_camerax` converte in NV21 e copia in Dart **ogni** frame dell'analisi, prima di `wantsFrame`: a 1080p ~3 MB per frame) | — |
| Risoluzione | 1080p (`ResolutionPreset.veryHigh`): riga collezionista leggibile anche con più carte da lontano (~11 px contro ~7 a 720p) | OCR ~2× i pixel di 720p |
| Fuoco/esposizione | `FocusMode.auto` + `ExposureMode.auto` (continui) | — |
| OCR | ML Kit sul frame intero, una rotazione per frame | 100–300 ms per frame (telefono) |
| Clustering + parser | puro Dart | ~1–5 ms |
| Stabilizzazione | 2 frame (lettura forte) / 3 frame | 2–3 OCR |
| Risoluzione | `prefetch` dalla prima lettura con set + numero (solo titolo: dal secondo frame che lo legge, così il testo attorno, letto ogni volta diverso, non fa una ricerca per nome, cioè una fuzzy su Scryfall a 2/s, a ogni frame), cache LRU (set+numero+lingua, titolo, nome), `warmUp` di set e indice dei nomi all'avvio; carte dello stesso frame in parallelo | ~0 ms all'accettazione se il prefetch è finito |
| Sessione | scrittura in ordine, prezzo dopo | non blocca |

Stima: carta dritta, lettura forte → ~2–3 OCR ≈ 0,3–0,9 s dal primo frame
nitido.

### Log dei tempi

Attivi per default (`kScannerTimingLogs`, si spengono con
`--dart-define=MTG_SCANNER_TIMING=false`). Con il telefono collegato:

```
adb logcat -s flutter
```

- `MTGScan[ocr] 142ms ocr · 2ms analisi · 37 righe · 2 carte · rot +0°`
  (un frame analizzato: tempo ML Kit, clustering + parser + stabilizzatore,
  righe lette, carte trovate, rotazione di prova);
- `MTGScan[card] Rhystic Study (wot 25) in 620ms dal primo frame · 2 frame ·
  risolta in 3ms` (carta emessa: tempo dal primo frame in cui è stata vista,
  frame concordi, tempo di risoluzione dopo l'accettazione).

Se `ocr` supera stabilmente ~350 ms con una sola carta vicina, valutare
720p (`kScannerResolution` in `camera_frame_source.dart`) a scapito delle
carte lontane.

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
riconosce di nuovo). Al riavvio lo stabilizzatore mantiene le carte
bloccate: le carte rimaste inquadrate (ritorno da Conferma carta o dal
background) non vengono aggiunte due volte in Raffica/Lotto.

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
  `google_mlkit_text_recognition` 1.0.3 (`TextLine.cornerPoints` su Android
  e iOS, "in senso orario a partire dall'angolo in alto a sinistra";
  `TextLine.angle` solo su Android, `null` su iOS),
  `google_mlkit_commons` 1.0.3 (`InputImage.fromBytes`, formati supportati:
  Android NV21/YV12/YUV_420_888, iOS YUV420/BGRA8888; rotazione ignorata su
  iOS), `google_mlkit_text_recognition` 1.0.3 (`TextRecognizer(script:
  latin)`), `permission_handler` 13 (su Android `status` non restituisce mai
  `permanentlyDenied`: lo si scopre solo dopo `request()`).

Non verificati:
- Se per una riga ruotata il primo dei `cornerPoints` di ML Kit è
  l'angolo in alto a sinistra del testo o dell'immagine: la documentazione
  (Android `Text.Line.getCornerPoints`, iOS `MLKTextLine.cornerPoints`,
  plugin Flutter) dice solo "in senso orario a partire dall'angolo in alto a
  sinistra"; Cloud Vision documenta esplicitamente il verso del testo e
  `Text.Line.getAngle` ha intervallo [-180, 180] (ha senso solo nel verso
  del testo), quindi è probabile, ma il clustering funziona in entrambi i
  casi (vedi sopra). `angle`: gradi, positivo in senso orario (y verso il
  basso), coerente con l'esempio della documentazione v2 (riga in salita,
  −6,6°).
- Fino a che inclinazione ML Kit legge il testo senza la rotazione di prova,
  e se legge il testo capovolto come spazzatura (lo si assume).
- Codice lingua `SP` per lo spagnolo (noto, non confermato da fonte
  ufficiale: sono accettati sia `SP` sia `ES`).
- Formato esatto della riga su tutte le cornici speciali (showcase, borderless,
  Secret Lair, liste): coperti dai casi generali, non da fixture reali.

## Da verificare sul dispositivo

Fotocamera e ML Kit non girano nel container di sviluppo: la logica è
testata con sorgenti finte e fixture sintetiche (posizioni e angoli
calcolati da un modello della carta), ma servono prove su telefono per:
- **più carte**: 2, 3 e 4 carte in griglia (anche a contatto), con testo
  attorno; ognuna aggiunta una volta in Raffica/Lotto; in Singola
  "N carte riconosciute" → Rivedi → Conferma carta "1 di N";
- **orientamento**: carta ruotata di 90°, 180°, 270° e inclinata di 10–20°;
  tempo per trovarla (log `rot +90°` ecc.); carte con orientamenti diversi
  insieme;
- **distanza**: carta piccola in un angolo dell'inquadratura; fino a che
  distanza si legge la riga collezionista a 1080p (altrimenti resta il
  riconoscimento per titolo);
- **copie**: due copie della stessa carta insieme (due aggiunte), una carta
  tenuta ferma (nessun doppione), tolta e rimessa (una copia in più);
- **velocità**: `MTGScan[ocr]` (ms per frame a 1080p) e `MTGScan[card]`
  (ms dal primo frame) su un telefono di fascia media e bassa; temperatura
  dopo qualche minuto senza intervallo tra un OCR e l'altro; costo
  della copia dei frame a 1080p (il plugin manda in Dart ogni frame, anche
  quelli scartati): jank dell'anteprima o OCR più lento rispetto a 720p?
- **avviso**: non deve comparire durante l'uso normale; per provarlo,
  coprire l'obiettivo non basta (i frame arrivano): serve un errore vero
  (es. build senza le regole R8 di ML Kit) o una fotocamera che non invia
  frame;
- avvio della fotocamera posteriore, anteprima a tutto schermo (ritaglio
  `BoxFit.cover`), torcia, fuoco continuo su carte vicine;
- stream NV21 su Android e BGRA su iOS, rotazione in verticale;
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
