# Richieste di WP-D (Prezzi) a WP-H

> **Esito (WP-H)**: ogni punto è stato gestito o motivato in
> [`docs/INTEGRATION.md`](../INTEGRATION.md#d--prezzi-docsrequestsdmd).

Cambi a file condivisi/congelati che WP-D non ha fatto. Nessuna è bloccante:
per ognuna c'è un workaround dentro `lib/features/pricing/`.

## 1. `FeeTable.defaults` e seed di `marketplace_fees` (domain, db)

`FeeTable.defaults` (7% + 0,40 € / 5% + 0,52 €) non corrisponde a tariffe
reali (vedi `docs/pricing.md` §3). Workaround: `DriftFeeCalculator`
sostituisce una sola volta il seed ancora intatto con `kPublicFeeTable`
(`lib/features/pricing/application/fee_math.dart`).

Proposta (facoltativa): aggiornare il commento di `FeeTable.defaults`
("WP-D deve verificarli") rimandando a `docs/pricing.md`. **Non** cambiare
i valori: riproducono il mockup e sono usati da fake, test di WP0 e golden.
Se in v2 si vuole seminare direttamente le tariffe pubbliche,
`AppDatabase.seedDefaults` può usare `kPublicFeeTable` (il calcolatore
continua a funzionare: il seed non sarebbe più uguale a
`FeeTable.defaults` e resterebbe com'è).

## 2. Tetto massimo della commissione (domain + schema v2)

Cardmarket applica un massimo di 100 € di commissione per articolo.
`MarketplaceFee` ha solo `minFee`. Proposta: campo `Money? maxFee` in
`MarketplaceFee` e colonna `max_fee` (nullable) in `marketplace_fees`,
formula `fee = min(max(…, minFee), maxFee)`. Impatto oggi: solo copie sopra
2.000 €.

## 3. `ValueStore.watch` (lib/core/utils/streams.dart): `.first` resta in sospeso

Verificato dal revisore. In `testWidgets` (zona FakeAsync)
`await store.watch().first` non completa mai, e nemmeno
`subscription.cancel()`; in un `test()` normale o nell'app completano.
Causa: `onCancel` è `async` (`await sub?.cancel(); await out.close();`).
Le due future attese sono `Future._nullFuture` (già completate nella zona
**radice**): il seguito di `await` viene programmato come microtask della
zona radice, che FakeAsync non esegue finché il test non cede il controllo
all'event loop reale (`tester.runAsync`). Il controller completa la
cancellazione solo dopo la future di `onCancel`, e `Stream.first` attende la
cancellazione prima di restituire il valore.

**Correzione suggerita** (provata dal revisore in `testWidgets`): `onCancel`
sincrono, senza restituire future:

```dart
onCancel: () {
  final s = sub;
  sub = null;
  unawaited(s?.cancel());
},
```

La sola `unawaited(out.close())` proposta in origine **non basta**:
anche `await sub?.cancel()` (o `return sub?.cancel()`) lascia `.first` in
sospeso. Chiudere `out` non serve (il consumatore ha già cancellato).
Stessa revisione consigliata per `combineLatestList` (`onCancel` con
`await s.cancel()` in ciclo). Workaround di WP-D: `firstValue()` in
`lib/features/pricing/application/fee_settings_providers.dart`.

## 4. `DetailBackRow` dentro una `ListView` (lib/core/widgets)

In una `ListView` l'`IconButton` riceve tutta la larghezza e la freccia
indietro finisce **al centro** (visibile anche nell'hub Impostazioni di
WP-H). Proposta: `Align(alignment: Alignment.centerLeft, …)` dentro
`DetailBackRow`. Workaround di WP-D: `Align` attorno al widget nella
schermata Commissioni.

## 5. Avvio dell'app (WP-H)

- Facoltativo: chiamare `ref.read(priceServiceProvider).refreshPriceGuide()`
  all'avvio (senza attendere). Il `PriceService` reale lo fa già da solo
  alla prima richiesta di prezzi, rispettando il limite di una volta al
  giorno.
- Rete: serve `downloads.s3.cardmarket.com` (permesso `INTERNET` già
  previsto).
- Integrazione: con il `CardTraderClient` reale di WP-E, `marketQuote` deve
  restituire quotazioni **NM** (WP-D lo chiama sempre con
  `Condition.nearMint`) con `low` = prezzo più basso sul marketplace.

## 6. ARCHITECTURE.md §7

La riga `price_quotes` dice "`card_key` = id Scryfall o `cm:<idProduct>`":
WP-D usa `price_quotes` solo per CardTrader (chiave id Scryfall); il price
guide si legge da `cardmarket_price_guide`. Aggiornare la nota se si vuole.
