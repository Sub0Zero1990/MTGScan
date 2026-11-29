# Prezzi e commissioni (WP-D)

Come MTG Scanner calcola prezzi, prezzi suggeriti e netti stimati, da quali
fonti, e cosa è stato verificato. Codice in `lib/features/pricing/`, provider
in `lib/core/di/pricing_providers.dart`, test in `test/features/pricing/`.

Tutti gli importi sono interi in centesimi (`Money`); percentuali e
moltiplicatori in basis point (`10000 = 100%`).

## 1. Fonti

| Fonte | Cosa fornisce | Dove | Aggiornamento |
|---|---|---|---|
| Scryfall `prices.eur` / `eur_foil` | un prezzo (trend Cardmarket secondo Scryfall) | `CardPrint` aggiornata dal catalogo (`CatalogRepository.printsByIds`, cache di WP-A), altrimenti la `CardPrint` della riga | gestito da WP-A |
| Price guide Cardmarket | low, trend, avg, avg1, avg7, avg30 + varianti foil | tabella `cardmarket_price_guide` (chiave `idProduct` = `CardPrint.cardmarketId`) | al massimo 1 volta / 24 h |
| Marketplace CardTrader | prezzo più basso (e trend) sul marketplace | `CardTraderClient.marketQuote` (WP-E; fake finché WP-E non lo collega), cache in `price_quotes` (`source = cardtrader`, `card_key` = id Scryfall) | TTL 6 h; in errore si usa la cache scaduta |

Le quotazioni sono sempre **NM**: il moltiplicatore di condizione si applica
solo nello `PriceSnapshot`.

### Composizione dello `PriceSnapshot`

| Campo | Regola |
|---|---|
| `trend` ("Trend") | price guide, poi Scryfall |
| `low` ("Più basso") | price guide, poi il più basso CardTrader |
| `avgRecent` ("Media recente") | price guide: avg7, poi avg1, avg30, avg |
| `marketplacePrices[cardmarket]` | = `trend` |
| `marketplacePrices[cardtrader]` | più basso CardTrader, poi trend CardTrader |
| `quotes` | quotazioni grezze NM nell'ordine Scryfall, price guide, CardTrader |

Un marketplace senza dati è assente dalla mappa (`priceOn` ripiega su
`reference`). Nel price guide **`0` vale "nessun dato"** (es. `trend` delle
stampe solo foil) e diventa `null`.

`price_quotes` è usata solo per CardTrader: le quotazioni del price guide si
leggono direttamente da `cardmarket_price_guide` (la chiave `cm:<idProduct>`
prevista dallo schema non serve), quelle Scryfall stanno già nella cache del
catalogo.

## 2. Price guide Cardmarket

### Verificato (download reale del 29/11/2026)

- URL: `https://downloads.s3.cardmarket.com/productCatalog/priceGuide/price_guide_1.json`
  (`1` = Magic). Pubblico, nessuna autenticazione, servito da S3/CloudFront.
- Risposta: HTTP 200, `content-type: application/json`, `content-length`
  26.732.717 byte (~27 MB, non compresso), header `ETag` e `Last-Modified`
  presenti → si usa `If-None-Match` per evitare di riscaricare lo stesso file.
- Struttura:
  `{"version":1,"createdAt":"2026-11-29T02:46:32+0100","priceGuides":[…]}`,
  JSON su una sola riga. `createdAt` ha l'offset senza i due punti
  (`+0100`). Il file del 29/11 era generato alle 02:46 ora di Berlino.
- 130.762 elementi, `idProduct` univoco. Chiavi: `idProduct`, `idCategory`,
  `avg`, `low`, `trend`, `avg1`, `avg7`, `avg30`, `avg-foil`, `low-foil`,
  `trend-foil`, `avg1-foil`, `avg7-foil`, `avg30-foil`.
- Valori: `double`, `int` (es. `28`) oppure `null`; al massimo 2 decimali;
  `0` presente (13.381 `trend`, 45.482 `trend-foil`). 3.449 elementi non
  hanno affatto le chiavi `-foil`, 24 non hanno nemmeno quelle non foil.
- `idCategory`: 1 = singoli Magic (125.551), poi sigillati/accessori
  (categorie 2, 7, 8, 17–21, 24, 32, 38). Si importano solo i singoli
  (categoria 1) con almeno un prezzo: 123.566 righe.
- Confronto con Scryfall (Rhystic Study, Prophecy, idProduct 3939):
  Scryfall `eur` 36,96 €, price guide `trend` 37,22 €; `eur_foil` 265,00 =
  `trend-foil` 265. Valori vicini ma non sempre identici (aggiornamenti in
  momenti diversi): per questo il price guide ha la precedenza.

Fixture: `test/features/pricing/fixtures/price_guide_1_trimmed.json`, 16
elementi reali dello stesso file (tutte le stampe di Rhystic Study con
`cardmarket_id` noto, casi `trend` 0, chiavi foil assenti, valori interi, un
prodotto senza prezzi e uno di categoria 19).

### Import

- Parser in streaming (`PriceGuideStreamParser`): scorre i caratteri
  tenendo conto di stringhe e profondità e decodifica un elemento alla volta;
  il file intero non viene mai tenuto in memoria. Numeri → centesimi con
  `(x * 100).round()` (mai `Money.parse`). Un file troncato fa fallire
  l'import con `FormatException`.
- Scrittura a blocchi da 2.000 righe (`batch` Drift); a fine import si
  eliminano le righe non toccate (prodotti spariti). Un file senza prodotti
  Magic è considerato un errore e non svuota la tabella. Un file valido ma
  con meno della metà dei prodotti già in tabella (con almeno 1.000 righe)
  aggiorna i prezzi presenti senza eliminare gli altri (risposta parziale o
  errata).
- Misura sul file reale (desktop Linux): parsing 0,8 s, parsing + import in
  SQLite 5 s.

### Politica di aggiornamento (`PriceGuideRefreshPolicy`)

- Al massimo una volta ogni **24 ore** dall'ultimo aggiornamento riuscito
  (anche "non modificato", HTTP 304).
- Dopo un errore si riprova solo dopo **1 ora**.
- `refreshPriceGuide(force: true)` ignora i limiti e non usa l'`ETag`.
- Il `PriceService` avvia il controllo in background alla prima richiesta di
  prezzi (poi al massimo una volta l'ora per istanza); gli errori sono
  ignorati (restano i dati del giorno prima e il fallback Scryfall).
- Stato in `pricing.priceGuide` (JSON: `lastSuccess`, `lastAttempt`,
  `etag`, `createdAt`, `rows`, `lastError`).

## 3. Commissioni

### Formula (contratto `FeeCalculator`)

`fee = max(halfUp(gross × percentBp / 10000) + fixed, minFee)`, poi
`net = max(gross − fee, 0)`; si arrotonda **la commissione** al centesimo e
poi la si sottrae. Con `gross = 0` la commissione è 0.

### Ricerca delle tariffe (novembre 2026)

Le pagine ufficiali (`cardmarket.com/…/Policies/Fees`, `cardtrader.com`,
`static.cardtrader.com/…/faq`) rispondono **403** agli strumenti
automatici: non è stato possibile leggerle direttamente. Fonti usate:

- **Cardmarket, venditore privato: 5% del valore dell'articolo, massimo
  100 € per articolo, nessuna quota fissa.** Il 5% e il tetto di 100 €
  compaiono nell'estratto della pagina ufficiale "Our Fee Table"
  restituito dal motore di ricerca e sono confermati da guide terze
  ([tcg-pricetracker.com](https://tcg-pricetracker.com/en/blog/cardmarket-fees),
  verificato il 29/07/2026; calcolatori come
  [flipzi.io](https://flipzi.io/cardmarket-fee-calculator/)). Il Trustee
  Service (0,5–1% sugli ordini sopra 25 €) e i costi di pagamento non sono
  inclusi: secondo le stesse fonti la commissione è a carico del venditore,
  ma non è stato possibile verificare chi paga il Trustee.
- **CardTrader, vendita diretta da venditore UE: 5,3% + IVA sulla
  commissione, minimo 0,01 €.** Fonte: confronto
  [restock.gg](https://restock.gg/blog/cardmarket-vs-cardtrader-for-sellers)
  (letto dalla pagina commissioni di CardTrader il 07/11/2026): 5,3% diretto
  / 7,3% CardTrader Zero, minimo 1 centesimo, IVA aggiunta; account iscritti
  prima di marzo 2026: 5,0% / 7,0% garantiti fino al 31/12/2026; venditori
  extra UE 7% / 10%. La home di CardTrader (estratto del motore di ricerca)
  riporta ancora "5% sulle vendite dirette, 7% con CardTrader Zero".

**Non verificato**: aliquota IVA effettivamente applicata da CardTrader a un
privato italiano (assunta 22%), eventuale IVA sulle commissioni Cardmarket,
fee di pagamento/prelievo, tariffe venditore professionale.

### Default

| Tabella | CardTrader | Cardmarket | 38,50 € → netti |
|---|---|---|---|
| `FeeTable.defaults` (WP0, seed dello schema v1) | 7% + 0,40 € | 5% + 0,52 € | 35,40 / 36,05 (= mockup) |
| `kPublicFeeTable` (WP-D, **default effettivo**) | 6,47% (5,3% + IVA 22%), min 0,01 € | 5% | 36,01 / 36,57 |

Decisione: i valori WP0 erano segnaposto scelti per riprodurre i numeri del
mockup e non corrispondono a nessuna tariffa reale (nessuno dei due
marketplace ha una quota fissa per articolo). Il `DriftFeeCalculator`, al
primo accesso, sostituisce **una sola volta** il seed segnaposto con
`kPublicFeeTable`, ma solo se la tabella è ancora identica al seed
(`pricing.feesDefaultsVersion = 1`): una tabella personalizzata non viene mai
toccata. I numeri del mockup restano riprodotti dal contratto
(`FeeTable.defaults`) e dai fake usati nei golden.

Il tetto Cardmarket di 100 € per articolo non è rappresentabile
(`MarketplaceFee` non ha un massimo): conta solo sopra i 2.000 € a copia
(richiesta in `docs/requests/D.md`). Si stima la vendita diretta
CardTrader, non CardTrader Zero (7,3%).

Tutto è modificabile in **Impostazioni › Commissioni** (percentuale
0–50%, quota fissa e minimo 0–100 €: valori oltre sono rifiutati come
probabili errori di battitura), con "Ripristina
valori consigliati" (= `kPublicFeeTable` e i default sotto).

## 4. Moltiplicatori per condizione

Default (`kDefaultConditionMultipliers`, WP0, confermati): MT 100%, NM 100%,
EX 90%, GD 80%, LP 70%, PL 55%, PO 35%. Non esiste una tabella ufficiale:
sono un'euristica (i price guide Cardmarket/Scryfall sono di fatto prezzi
NM/EX). Salvati in `pricing.conditionMultipliers` (JSON di
`ConditionMultipliers`); i valori mancanti vengono completati con i default e
limitati a 0–100%.

## 5. Strategie e arrotondamenti (`PricingRules`, `pricing.rules`)

| Strategia | Calcolo (default) | Arrotondamento |
|---|---|---|
| Rapida | più basso × (1 − 2%) (senza più basso: trend) | per difetto (resta sotto il più basso) |
| Mercato | trend (o riferimento) | half-up |
| Massimo | trend × (1 + 10%) | half-up |

- Passo di arrotondamento configurabile: 0,01 / 0,05 / **0,10** / 0,50 /
  1,00 €. Si applica solo da 1,00 € in su (`roundingFromCents`): sotto, i
  prezzi restano al centesimo (una carta da 0,04 € non diventa 0).
- Il prezzo suggerito è sempre almeno 0,01 €; `null` se non ci sono prezzi.
- Esempio (fixture, Rhystic Study PCY NM): trend 37,22 → Mercato 37,20;
  più basso 28,00 → Rapida 27,40; Massimo 40,94 → 40,90.

## 6. Schermata Prezzo (`/price/:itemId`)

- Prezzo iniziale: `askingPrice` della riga, altrimenti il prezzo della
  strategia di default (`listings.defaultStrategy`, poi Mercato).
- "Allineato al mercato" se entro **±2%** dal trend, altrimenti "Sopra" /
  "Sotto il mercato".
- I riferimenti Più basso / Trend / Media recente sono quelli dello
  snapshot (già corretti per condizione); toccarli imposta il prezzo.
- Netto stimato per marketplace sul **prezzo scelto** (stesso lordo per
  tutti, come nel mockup); "rende di più" sul netto migliore tra i siti
  attivi (solo con almeno due siti e senza pari merito).
- "Salva prezzo" → `InventoryRepository.updateItem(item.copyWith(askingPrice,
  sellOn))` (campi `askingPrice` e `sellOn` di `InventoryItem`, ARCHITECTURE
  §4.1), poi torna indietro.

## 7. Limiti noti

- Il price guide (~27 MB) si scarica anche su rete mobile: non c'è un
  pacchetto per sapere se si è in Wi-Fi. L'`ETag` evita download ripetuti
  dello stesso file.
- Il parsing gira nell'isolate principale, a chunk (pochi ms ciascuno); la
  scrittura in SQLite avviene nell'isolate di Drift.
- CardTrader: i prezzi arrivano solo quando WP-E collega il client reale;
  le quotazioni sono NM e non distinguono la lingua.
