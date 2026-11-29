# Marketplace: formato CSV Cardmarket e API CardTrader (WP-E)

Questo documento raccoglie i formati esterni usati dal package Marketplace e
indica, per ciascun dato, se è **verificato** e da quale fonte, oppure se
resta **da verificare**. Le ricerche risalgono al 29/11/2026.

Codice: `lib/features/marketplace/data/` (`cardmarket_csv_exporter.dart`,
`cardtrader_api.dart`, `cardtrader_client_impl.dart`,
`cardtrader_mapping.dart`, `cardtrader_models.dart`).

---

## 1. Export dello stock per Cardmarket

Cardmarket non accetta nuove app sulle sue API, quindi l'app genera un file
CSV da importare nella gestione dello stock e lo condivide con `share_plus`
(`ListingPublisher.exportCardmarket` → `FileSharer`).

### Formato generato

```
idProduct;groupCount;price;idLanguage;condition;isFoil;isSigned;isAltered;isPlayset;isReverseHolo;isFirstEd;isFullArt;isUberRare;isWithDie
727001;1;38.50;1;2;;;;;;;;;
650187;3;1.20;5;3;1;;;;;;;;
```

| Colonna | Valore scritto dall'app |
|---|---|
| `idProduct` | `CardPrint.cardmarketId`, cioè il `cardmarket_id` di Scryfall. Le versioni in lingue diverse della stessa stampa condividono lo stesso `idProduct`. |
| `groupCount` | Copie: `SellPlanLine.sellableQuantity`, al netto delle copie trattenute per i mazzi. |
| `price` | Prezzo unitario in euro con il punto e due decimali (`12.00`). Si calcola dagli interi in centesimi, senza `double`. |
| `idLanguage` | `CardLanguage.cardmarketId`: 1 EN, 2 FR, 3 DE, 4 ES, 5 IT, 6 ZHS, 7 JA, 8 PT, 9 RU, 10 KO, 11 ZHT. |
| `condition` | `Condition.cardmarketId`: 1 MT, 2 NM, 3 EX, 4 GD, 5 LP, 6 PL, 7 PO. |
| `isFoil` | `1` se foil, altrimenti vuoto. |
| `isSigned` … `isWithDie` | Sempre vuoti: l'app non gestisce questi attributi. |

Il file usa `;` come separatore, ha una riga di intestazione, termina ogni
riga con `\n` ed è in UTF-8 senza BOM; tutti i campi sono numerici. Il nome
è `cardmarket-stock-AAAAMMGG-hhmm.csv` e il MIME è `text/csv`.

Il file contiene **tutte** le carte in vendita su Cardmarket, comprese
quelle già esportate in precedenza. Ne restano fuori:
- le righe escluse per i mazzi;
- il lotto bulk;
- le carte con Cardmarket spento in "Dove la vendi".

Le righe senza `idProduct` non si possono importare: vengono saltate e
l'utente vede quante sono ("N carte senza id Cardmarket non esportate").
Ogni riga esportata è registrata come `Listing` Cardmarket `published`, con
`externalId` uguale al nome del file.

### Verificato
- **Colonne, ordine e separatore** coincidono con l'export reale di "Manage
  Stock" di cardmarket.com: un file reale di 113 righe è usato come fixture
  dal progetto open source `StepKie/MtgCsvHelper`
  (`MtgCsvHelper/Resources/SampleCsvs/Tests/cardmarket-real-export.csv`,
  `SITE_BEHAVIOR.md`).
- **`idLanguage` 1–11**: documentazione MKM API 2.0 (`API_2.0:Stock`) e
  wrapper `andli/pymkm`.
- **`condition` come intero 1–7**: osservato nell'export reale citato sopra
  e in `demogorgon1/mkmcsv`. La API REST usa invece i codici `MT`…`PO`.
- **Prezzo con il punto decimale** (`12.00`, `0.75`) e **`isFoil` = `1`/vuoto**:
  dallo stesso export reale.

### Da verificare
- Che l'**import** dello stock tramite CSV accetti questo file per un
  **venditore privato**. Il formato è quello dell'export; non è stato
  possibile provare un import senza un account. In passato l'export via API
  (`pymkm`, 2020) usava un altro formato, con colonne `idArticle`,
  `English Name`, `Exp.`, `Foil?` ecc.: se l'import rifiutasse il file,
  questo è il formato alternativo da provare.
- Se l'import aggiunge allo stock o lo sostituisce, e come gestisce i
  duplicati. L'app esporta sempre lo stock completo destinato a Cardmarket.
- Le colonne `isFirstEd` … `isWithDie` sono specifiche di altri giochi:
  lasciarle vuote per Magic dovrebbe essere innocuo, ma non è verificato.

---

## 2. CardTrader API v2

Base URL `https://api.cardtrader.com/api/v2`, header
`Authorization: Bearer <token>`. Il token personale si legge nella pagina
della documentazione API quando si è autenticati
(`https://www.cardtrader.com/docs/api/full/reference`, "with your API token
already set"). Nell'app sta **solo** in `SecureStore`
(`SecureKeys.cardTraderToken`).

> La reference ufficiale è dietro una challenge Cloudflare: non è stato
> possibile scaricarla da questo ambiente (HTTP 403 sia con curl sia con il
> fetcher). Le informazioni qui sotto vengono dai risultati di ricerca che
> citano la reference ufficiale e da fonti secondarie: il client Java open
> source `nicho92/cardtrader-api-java` e il file di istruzioni
> `Eomm/cardtrader-api-skills`, che riporta esempi JSON della reference. Senza
> un token reale **nessun endpoint autenticato è stato chiamato**.

### Endpoint usati

| Endpoint | Uso | Stato |
|---|---|---|
| `GET /info` | Verifica del token (Collega CardTrader). Risposta: oggetto "App" `{id, name, shared_secret, user_id}`. L'app mostra `name` come nome dell'account e ignora `shared_secret`. | Endpoint e scopo verificati (reference). Il 401 senza token è **registrato dal vero** (`fixtures/cardtrader/error_unauthorized.json`). Che la risposta sia proprio l'oggetto App: **da verificare** (il client Java la legge così). |
| `GET /expansions` | Mappa il codice set Scryfall al `code` CardTrader (`m19`, `pgrn`, `gnt`… coincidono negli esempi), con ripiego sul nome. Solo `game_id = 1` (Magic). | Schema verificato (esempio). Che i codici coincidano **per tutti** i set: da verificare. |
| `GET /blueprints/export?expansion_id=` | Blueprint del set con `scryfall_id`, `card_market_ids`, `fixed_properties.collector_number` ed `editable_properties` (valori ammessi). Mettiamo in cache tutti gli `scryfall_id` in `card_trader_blueprints`. | Schema verificato (esempio). |
| `GET /marketplace/products?blueprint_id=&foil=&language=` | Le 25 offerte più economiche per blueprint, risposta `{"<blueprint_id>": [product]}` con `price.cents`, `price.currency` e `properties_hash` (`condition`, `mtg_language`, `mtg_foil`, `signed`, `altered`) più `graded`. | Schema verificato (esempio). I filtri `foil` e `language` sono **da verificare** (fonte secondaria): l'app filtra comunque anche in locale. |
| `POST /products/bulk_create` | Pubblicazione `{"products": [...]}`, asincrona. Risposta `{"job": "<uuid>"}`. | Endpoint e asincronia verificati. Forma esatta della risposta: **da verificare** (si accettano anche `{"job": {"uuid"}}` e `{"uuid"}`). |
| `GET /jobs/:uuid` | Stato `pending`, `running`, `completed`, `unprocessable`. Polling ogni 2 s, al massimo 60 volte. | Stati verificati. Il dettaglio dei risultati per product non è documentato: per questo si usa `/products/export`. |
| `GET /products/export` | I propri product (`id`, `blueprint_id`, `quantity`, `price_cents`, `properties_hash`, `user_data_field`): ricava l'id dei product appena creati. | Endpoint verificato. Campi letti dal client Java; `user_data_field` è documentato per la creazione. |
| `GET /orders?order_as=seller&from=AAAA-MM-GG&sort=date.asc&page=&limit=100` | Polling delle vendite. Ordine: `id`, `state`, `paid_at`, `created_at`, `order_items[]` con `product_id`, `blueprint_id`, `name`, `quantity`, `seller_price.cents`, `scryfall_id`. | Parametri e stati da fonte secondaria. Campi dal client Java. `from` filtra per giorno, quindi l'app filtra anche per ora in locale. |

`POST /products` (creazione singola, risposta `{"resource": {"id"}}`) non è
usato: si pubblica sempre con `bulk_create`.

### Payload di pubblicazione (dry-run = payload esatto)

```json
{
  "products": [
    {
      "blueprint_id": 260001,
      "price": 38.5,
      "quantity": 1,
      "error_mode": "strict",
      "user_data_field": "mtgscanner:item:1",
      "properties": {
        "condition": "Near Mint",
        "mtg_language": "en",
        "mtg_foil": false
      }
    }
  ]
}
```

- `price` è un numero in euro, con la conversione da centesimi solo al
  confine con l'API (verificato: esempio `"price": 62.58`). Si assume che
  l'account sia in EUR (**da verificare** per account in altra valuta).
- `error_mode: "strict"` serve perché, in modalità non strict, una proprietà
  non valida viene sostituita dal valore di default: una carta Played
  finirebbe online come "Near Mint" (verificato dalla reference). Che
  `error_mode` sia accettato **per product** dentro `bulk_create`, come nella
  creazione singola, è **da verificare**.
- `user_data_field` = `mtgscanner:item:<id riga>` (campo documentato). Dopo
  il job serve a ritrovare l'id del product: a parità di tag vince il
  product con prezzo e quantità uguali, poi quello con l'id più alto.

### Condizioni

| App (Cardmarket) | CardTrader `condition` |
|---|---|
| MT | Mint |
| NM | Near Mint |
| EX | Slightly Played |
| GD | Moderately Played |
| LP | Played |
| PL | Heavily Played |
| PO | Poor |

- **Verificato**: l'elenco dei sette valori ("Very Poor" non è valido)
  viene dalla reference (risultati di ricerca), dall'enum del client Java e
  dagli esempi. La corrispondenza è uno a uno, nell'ordine delle due scale.
- **Verificato**: non tutti i blueprint ammettono tutte le condizioni.
  Nell'esempio reale mancano Mint e Heavily Played. Con il blueprint
  scaricato nella sessione, l'app sceglie la prima condizione ammessa
  **uguale o peggiore** (Mint → Near Mint, PL → Poor) e lo segnala
  nell'anteprima. Se il blueprint viene dalla cache su DB, i valori ammessi
  non sono noti e si invia la mappatura diretta: con `error_mode: strict`
  l'eventuale errore torna per quella carta.
- **Da verificare**: che le *definizioni* coincidano, cioè che EX di
  Cardmarket corrisponda davvero a Slightly Played. È la convenzione
  comunemente usata, ma non l'abbiamo trovata scritta da CardTrader.

### Lingue (`mtg_language`)

| App | CardTrader | Stato |
|---|---|---|
| en, it, fr | `en`, `it`, `fr` | Verificati (esempi di blueprint e product) |
| ja | `jp` | Verificato (esempio di blueprint) |
| de, es, pt, ru | `de`, `es`, `pt`, `ru` | Da verificare |
| ko | `kr` | Da verificare |
| zhs, zht | `zh-CN`, `zh-TW` | Da verificare |

Se il blueprint non ammette la lingua della copia, la carta viene esclusa
dalla pubblicazione con un avviso, perché non si può vendere un'italiana
come inglese. Allo stesso modo si esclude una foil se il blueprint non
ammette `mtg_foil: true`.

### Quotazioni (`marketQuote`, usato da WP-D)

L'app considera le offerte del blueprint che hanno:
- valuta EUR;
- condizione Near Mint o Mint;
- stesso foil e stessa lingua della stampa;
- nessuna firma, alterazione o gradazione.

Da queste offerte si ricavano due prezzi:
- **`low`** = l'offerta più economica;
- **`trend`** = la media, arrotondata half-up, delle offerte valide tra le
  ≤ 25 più economiche restituite.

La condizione passata è ignorata: le quotazioni in cache sono NM e il
moltiplicatore lo applica `PriceService`. Senza token o in caso di errore il
risultato è `null`.

### Ordini → vendite

L'app conta come vendite tutti gli stati tranne `canceled`,
`request_for_cancel` e `cancelled`: quindi `hub_pending`, `paid`, `sent`,
`arrived`, `done` e `lost`. Gli ordini CardTrader Zero in `hub_pending` sono
già venduti (la documentazione indica di scalare lo stock in quel momento).
L'ora della vendita è `paid_at`, oppure `created_at`, oppure `updated_at`.

Funzionamento del polling (`OrderSyncService`):
- **Finestra**: al primo polling si guarda indietro di 7 giorni; poi si
  parte da `marketplace.lastOrdersPoll` meno 1 ora. Collegando l'account il
  punto di partenza diventa "adesso", così i vecchi ordini non generano
  to-do.
- **Idempotenza**: chiave marketplace + id ordine + nome carta (§4.2 di
  ARCHITECTURE). Più righe con la stessa carta nello stesso ordine
  diventano una sola vendita, con quantità sommata.
- **Riga d'inventario**: si cerca l'annuncio con `externalId` uguale al
  `product_id`. In mancanza si cerca una riga `toSell`/`bulk` della stessa
  stampa (`scryfall_id`), poi una dello stesso nome.
- **Venduta**: tutta la riga, oppure solo una parte
  (`adjustQuantity` + `addItem(sold)`).
- **Annuncio**: diventa `sold`, oppure scende di quantità.
- **To-do**: la vendita resta "da risolvere", e la Home mostra il to-do
  "venduta su CardTrader → rimuovila da Cardmarket", solo se la copia era in
  vendita anche su Cardmarket (`sellOn` o un annuncio Cardmarket
  pubblicato).

### Limiti di frequenza

- 200 richieste ogni 10 s in generale;
- 10 richieste/s per `/marketplace/products`;
- 1 richiesta/s per `/jobs`.

Il client li rispetta in anticipo con finestre scorrevoli. Se riceve
comunque un 429 riprova fino a 3 volte, aspettando quanto indica
`Retry-After` oppure 1, 2 e 4 s. La risposta 429 documentata è `{"error":
"Too many requests: max 200 requests per 10 seconds"}`. I valori vengono da
fonte secondaria: **da verificare**.

### Errori

Il formato `{"error_code", "errors", "extra": {"message"}, "request_id"}` è
**verificato** sul 401 reale. Gli errori vengono mappati così:

| HTTP | Errore |
|---|---|
| 401 / 403 | `unauthorized` |
| 404 | `notFound` |
| 400 / 422 | `invalid` |
| 429 | `rateLimited` |
| nessuna risposta | `network` |
| altri | `server` |

### Fixture dei test (`test/features/marketplace/fixtures/cardtrader/`)

Solo `error_unauthorized.json` è una risposta registrata dal vero. Le altre
sono costruite a mano sugli schemi descritti sopra, con id Scryfall
inventati:
- `info`
- `expansions`
- `blueprints_*`
- `marketplace_products`
- `bulk_create`
- `job_*`
- `products_export`
- `orders`

### Fonti
- CardTrader Full API reference: `https://www.cardtrader.com/docs/api/full/reference`
  (en-US/en-EU), letta tramite i risultati di ricerca.
- `github.com/nicho92/cardtrader-api-java` (modelli `Order`, `OrderItem`,
  `App`, `ConditionEnum`, parsing di `/products/export` e
  `/marketplace/products`).
- `github.com/Eomm/cardtrader-api-skills` (limiti, job, ordini, esempi JSON
  di blueprint/expansions/marketplace).
- `github.com/StepKie/MtgCsvHelper` (export reale Cardmarket, mapping lingue
  e condizioni).
- `github.com/andli/pymkm` (vecchio formato CSV stock, id lingue).
