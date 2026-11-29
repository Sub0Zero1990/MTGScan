# WP-A – Catalogo Scryfall

Implementazione reale di `CatalogRepository` (`ScryfallCatalogRepository`),
collegata in `lib/core/di/catalog_providers.dart`.

## File

| File | Contenuto |
|---|---|
| `lib/features/catalog/data/scryfall/scryfall_client.dart` | `ScryfallClient` (dio): header, rate limit, retry, errori (`ScryfallException`), paginazione, `cards/collection` a blocchi da 75 |
| `lib/features/catalog/data/scryfall/rate_limiter.dart` | `TokenBucket` (aritmetica intera, FIFO, `pauseFor`) e `ScryfallRateLimiter` (10/s globale + 2/s per gli endpoint di ricerca) |
| `lib/features/catalog/data/scryfall/scryfall_mapper.dart` | oggetti `card`/`set` → `CardPrint`/`MtgSet`; prezzi stringa → `Money` senza `double` |
| `lib/features/catalog/data/catalog_dao.dart` | DAO Drift di `cached_cards`, `card_names`, `card_sets` |
| `lib/features/catalog/data/name_index.dart` | `CardNameIndex`: indice fuzzy in memoria |
| `lib/features/catalog/data/scryfall_catalog_repository.dart` | il repository |
| `lib/features/catalog/application/card_search_providers.dart` | provider della schermata (suggerimenti, stampe di un nome) |
| `lib/features/catalog/presentation/card_search_screen.dart` | schermata "Cerca carta" (`/catalog/search?q=&select=1`) |

Provider aggiuntivo: `scryfallClientProvider` (un solo client, quindi un solo
rate limiter, per tutta l'app). Chi deve chiamare Scryfall direttamente
(es. WP-D) dovrebbe usare questo client per condividere i limiti.

## Comportamento

- **Cache first con TTL.** Stampe: 24 ore (Scryfall aggiorna i prezzi una
  volta al giorno e chiede cache di almeno 24 ore). Set e indice nomi: 7
  giorni. A cache scaduta si riscarica; se la rete fallisce (errore di
  connessione, 429, 5xx dopo i retry) si restituisce la copia scaduta. Senza
  cache l'errore (`ScryfallException`) arriva al chiamante. I "non trovato"
  (404) diventano `null` / lista vuota / chiave assente.
- **`printBySetAndNumber`**: `cards/{set}/{number}/{lang}` (lingua di
  default `en`). 404 in una lingua diversa da `en` → ripiego sull'inglese.
  Con `language: null` e 404 in inglese → `cards/{set}/{number}` (lingua di
  default del set, es. set solo giapponesi).
- **`printsOfName`**: `cards/search?q=!"<nome oracle>" game:paper[ lang:xx]
  &unique=prints&order=released&dir=desc`, seguendo `next_page` (al massimo
  10 pagine). Il nome può essere anche un nome stampato già indicizzato
  (`Studio Ristico` → `Rhystic Study`). Risultato memorizzato in memoria per
  il TTL; offline → stampe del nome presenti in `cached_cards`.
- **Dati di mercato delle stampe non inglesi.** Scryfall non riporta
  `cardmarket_id` né `prices.eur` sulle stampe non inglesi. Il prodotto
  Cardmarket è lo stesso della stampa inglese (stesso set e numero), quindi
  i campi mancanti vengono copiati da quella (cache, oppure un solo
  `cards/collection` con identificatori `{set, collector_number}`). Il
  prezzo foil si copia solo se la stampa esiste foil.
- **`bestPrintForName`**: nome oracle dall'indice locale (esatto, poi fuzzy
  con punteggio ≥ 0,8); altrimenti `cards/named?fuzzy` (accetta anche nomi
  stampati in altre lingue). Poi `printsOfName` (nella lingua chiesta, con
  ripiego sull'inglese) e scelta della stampa più recente con prezzo EUR non
  foil (`pickDefaultPrint`).
- **`resolveNames`**: cache → `cards/collection` per nome (batch da 75; si
  invia solo la **prima faccia**, perché con `"A // B"` Scryfall risponde
  `not_found`) → per i non trovati match fuzzy locale sicuro e di nuovo
  collection → al massimo 20 `cards/named?fuzzy`. Chiavi = nomi richiesti
  (vuoti esclusi).
- **`isKnownCardName`**: nome oracle esatto (a meno di `cardNameKey`)
  nell'indice locale; senza indice `cards/named?exact`.
- **`sets`**: `sets`, esclusi i set `digital`, ordinati dal più recente.
- **`refreshNameIndex`**: `catalog/card-names` → righe `card_names` con
  `lang = en`, `oracle_name = null` (le righe oracle vecchie vengono
  sostituite, i nomi stampati restano). Data dell'aggiornamento nella chiave
  `catalog.nameIndexUpdatedAt` di `SettingsStore`. Al primo uso l'indice si
  scarica automaticamente; se è scaduto si aggiorna in background.
- **Nomi stampati.** Ogni stampa scaricata in una lingua latina non inglese
  con `printed_name` aggiunge una riga `card_names` (`name` = nome stampato,
  `lang` = lingua, `oracle_name` = nome oracle). Per le carte a più facce il
  nome stampato è composto dalle facce (`Scopritore di Segreti // Insetto
  Aberrante`). Non esiste un catalogo Scryfall dei nomi stampati (il bulk
  "all cards" pesa GB): i nomi stampati sconosciuti passano da
  `cards/named?fuzzy`, che li riconosce, e da lì entrano nell'indice.

## Ricerca fuzzy (`CardNameIndex`)

1. Normalizzazione con `normalizeCardName` (minuscolo, accenti e
   punteggiatura rimossi); per le carte a più facce si indicizza anche la
   prima faccia. Match esatto con `cardNameKey`.
2. Candidati da un indice invertito di trigrammi, ordinati per coefficiente
   di Dice (i primi 400).
3. Punteggio: Damerau-Levenshtein (OSA) pesata — le confusioni tipiche
   dell'OCR (`0/o`, `1/l`, `1/i`, `l/i`, `5/s`, `8/b`, `v/y`, `u/v`, `c/e`,
   `h/n`, `m/n`, …) costano 0,5 — combinata con Dice; bonus per prefisso
   (autocompletamento) e prefisso di parola; confronto con la testa del nome
   per i titoli troncati.
4. Un risultato per nome oracle; a parità prima i nomi oracle, poi i più
   corti. Soglie: 0,5 per i suggerimenti, 0,8 per la risoluzione automatica.
5. Risoluzione automatica (`best`, usata da `bestPrintForName` e
   `resolveNames`): un nome sbagliato risolto con sicurezza è peggio di
   nessun match. Il punteggio non dà bonus di autocompletamento (conta il
   nome intero, oppure un prefisso di almeno 8 caratteri che copre ≥ 60%
   del nome, con gli errori pesati doppio) e il match è scartato se il
   secondo nome con prima faccia diversa è entro 0,05. Così `Sol`,
   `Lightning`, `Teferi`, `Atraxa`, `Rhystic` non diventano `Soliton`,
   `Lightning Axe`, `Teferi's Imp`, `Atraxa's Fall`, `Rhystic Study`
   (passano a `cards/named?fuzzy`, che risponde `ambiguous`), mentre
   `Rhystic Studv`, `Mountian`, `Swords to Plow` restano risolti.

Verifica sul catalogo completo (35.667 nomi, 2026-11-29): tutti i casi dei
test (`Rhystic Studv`, `Rhyst1c 5tudy`, `Smothering Tlthe`, `Swords t0
P1owshares`, `Jace, the Mlnd Scu1ptor`, `Studio Rist1co`…) hanno la carta
giusta al primo posto; costruzione dell'indice ~0,5 s e ricerca 5–50 ms in
modalità debug (JIT) su Linux.

## Fatti verificati (richieste reali ad api.scryfall.com, 2026-11-29)

- Header obbligatori `User-Agent` (nome app/versione) e `Accept`
  (docs/api, "Required Headers"). Usiamo `MTGScanner/0.1` e
  `application/json`.
- Rate limit (docs/api/rate-limits): `/cards/search`, `/cards/named`,
  `/cards/random`, `/cards/collection` 2/s (500 ms); `/cards/manifest`
  10/min; tutto il resto 10/s (100 ms). Un 429 limita l'accesso per 30 s e
  va rispettato. Cache consigliata ≥ 24 h; prezzi aggiornati una volta al
  giorno.
- Oggetto errore: `object: error`, `status`, `code`, `details`, `type`
  facoltativo (es. `ambiguous` per `cards/named?fuzzy=bolt`), `warnings`.
- `cards/{set}/{number}/{lang}` → 404 `not_found` se la stampa non esiste in
  quella lingua (FCA 31 in italiano).
- **Rhystic Study di WOT è il n. 25** (anche 71 e 91), non il 23: WOT 23 è
  Leyline of Anticipation. Il mockup e `DemoData` usano "WOT · 23".
- Stampe non inglesi: `cardmarket_id` e `prices.*` assenti (WOT 25 IT, ISD
  51 IT). Carte a più facce non inglesi: `printed_name` solo nelle
  `card_faces`.
- `game_changer` presente sugli oggetti card (Rhystic Study: `true`).
- Carte `transform`: `image_uris` solo nelle `card_faces`; carte `split`
  (Fire // Ice): `image_uris` al livello principale.
- `cards/collection`: massimo 75 identificatori (con 76 → 400
  `bad_request`); identificatori `id` devono essere UUID validi (altrimenti
  400); `name` trova solo la prima faccia (`Fire` sì, `Fire // Ice` no) e
  non è fuzzy; con `{set, collector_number}` restituisce la stampa nella
  lingua di default del set (EN, ma STA 105 → JA).
- `cards/named?fuzzy` accetta nomi stampati (`Studio Ristico` → stampa IT
  WOT 25); un nome troppo corto/inesistente → 404.
- `cards/search`: nessun risultato → 404 `not_found`; pagine da 175 carte
  con `has_more`/`next_page` (URL assoluto); `game:paper` esclude le stampe
  solo MTGO; con `lang:xx` restituisce le stampe in quella lingua e il nome
  cercato con `!"…"` corrisponde anche al nome stampato con `lang:any`;
  senza `lang:` una stampa per printing nella lingua di default.
- `catalog/card-names`: `total_values` 35.667, solo nomi oracle inglesi.

## Non verificato

- Il formato esatto della risposta 429 (status/code e presenza di
  `Retry-After`): non provocato di proposito. Il client gestisce entrambi i
  casi (con `Retry-After` usa quel valore, altrimenti 30 s) e i test usano
  una risposta costruita a mano.
- Comportamento con nomi contenenti doppi apici nella query `!"…"`
  (vengono preceduti da `\`).
- Che la stampa inglese con lo stesso set/numero abbia sempre lo stesso
  `idProduct` Cardmarket della stampa non inglese (vero per il modello di
  Cardmarket, un prodotto per stampa con la lingua come attributo
  dell'articolo; da confermare con WP-D sul price guide).

## Fixture (`test/features/catalog/fixtures/`)

Risposte reali di api.scryfall.com registrate il 2026-11-29 con
`User-Agent: MTGScanner/0.1`, salvate con indentazione. Ridotte (solo
`data` accorciato, il resto invariato): `search_llanowar_page*_trimmed`
(3 + 2 carte), `sets_trimmed` (6 set + 1 digitale), `card_names_trimmed`
(un nome ogni 12 più quelli dei test, `total_values` aggiornato). Nei test
alcune risposte `list` sono composte con oggetti `card` registrati
(`listOf(...)`), indicato nel codice. `error_collection_too_many.json` è il
corpo reale di un 400 (ricopiato a mano).

## Limiti noti

- L'indice dei nomi (≥ 5000 nomi) si costruisce in un isolate
  (`Isolate.run`, ~0,6 s in debug per 35k nomi); occupa circa 10–30 MB di
  heap. Una ricerca costa ~10 ms (JIT) sull'isolate principale.
- Se al primo avvio l'indice non si scarica (offline), si riprova in
  background al massimo una volta al minuto.
- `printBySetAndNumber` toglie gli zeri iniziali del numero (`025` → `25`,
  Scryfall risponde 404 a `025`), con ripiego sul numero originale.
- I nomi stampati entrano nell'indice solo quando una stampa in quella
  lingua viene scaricata (o tramite `cards/named?fuzzy`).
- `printsOfName` memorizza in memoria l'elenco completo delle stampe; dopo un
  riavvio la prima richiesta torna in rete (le singole stampe restano in
  cache).
- La data dell'ultimo aggiornamento dell'indice vive in `SettingsStore`:
  finché `settingsStoreProvider` è il fake in memoria (WP-H lo sostituisce)
  l'indice viene riscaricato a ogni avvio.
