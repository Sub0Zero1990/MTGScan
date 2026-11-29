# Richieste di WP-E (Marketplace) per WP-H

> **Esito (WP-H)**: ogni punto è stato gestito o motivato in
> [`docs/INTEGRATION.md`](../INTEGRATION.md#e--marketplace-docsrequestsemd).

Modifiche a file condivisi che WP-E non ha applicato. Ognuna ha un
workaround già presente dentro il package.

## 1. Polling periodico degli ordini a livello di app
`orderPollingProvider` (in `lib/core/di/marketplace_providers.dart`) fa
partire un polling ogni 15 minuti, più uno subito, finché qualcuno lo
osserva. Va tenuto vivo dalla radice dell'app, per esempio con
`ref.watch(orderPollingProvider)` in `MtgScannerApp` o in `main.dart`.
Altrimenti le vendite CardTrader arrivano solo quando si apre la scheda
Annunci, che fa un polling singolo all'apertura e al pull-to-refresh, e il
to-do della Home compare in ritardo.
Nei test va escluso o sovrascritto, perché usa un `Timer.periodic`.

## 2. Annunci/vendite su Drift e inventario reale insieme
`DriftListingRepository` e `DriftSalesRepository` sono già collegati in
`marketplace_providers.dart`. Le tabelle `listings` e `sale_events` hanno
una FK verso `inventory_items`: finché `inventoryRepositoryProvider` resta
`FakeInventoryRepository`, salvare un annuncio o una vendita per una riga
che esiste solo nel fake fallisce con un errore di FK. All'integrazione
inventario reale e marketplace reale vanno attivati **insieme**: nei test
non cambia nulla, perché `fakeServiceOverrides()` sostituisce tutto.

## 3. `DetailBackRow` dentro una `ListView` è centrato
`DetailBackRow` (`lib/core/widgets/placeholder_screen.dart`) è pensato per
una `Column` con allineamento a sinistra. In una `ListView`, che allarga
il figlio a tutta la larghezza, il pulsante indietro finisce al centro, e
succede già nell'hub Impostazioni. WP-E lo avvolge in
`Align(alignment: Alignment.centerLeft)`. Proposta: mettere l'`Align`
dentro il widget condiviso.

## 4. `Stream.first` non si completa nei widget test
Dentro `testWidgets` (FakeAsync), `.first` su `watchPlan` dei planner basati
su `combineLatestList` e su `watchListings` dei fake **non si completa mai**,
mentre nei test normali funziona. `Stream.first` attende la fine della
cancellazione dell'abbonamento: gli `onCancel` di `ValueStore.watch`
(`await out.close()`) e di `combineLatestList` sembrano non concludersi
nella zona fake. WP-E usa `firstValue()`
(`lib/features/marketplace/application/stream_first.dart`), che non attende
la cancellazione. Proposta: valutare un `firstValue` condiviso in
`lib/core/utils/streams.dart`, oppure rendere non bloccante l'`onCancel`
dei fake.

## 5. Spec dei fake: idempotenza di `recordSale`
Secondo ARCHITECTURE §4.2, `SalesRepository.recordSale` è idempotente su
`marketplace` + `externalOrderId` + nome carta. `DriftSalesRepository` lo
è, `FakeSalesRepository` no. L'`OrderSyncService` deduplica comunque
prima di chiamarlo. Proposta: allineare il fake e aggiungere un caso in
`fakes_behaviour_test.dart`.

## 6. Testi di `SalesTodoSource` nell'ARB
`SalesTodoSource` (`lib/core/fakes/fake_todo_sources.dart`) ha i testi in
codice. L'ARB di marketplace contiene già `saleSoldOn` ("{card} venduta su
{marketplace}") e `saleRemoveFrom` ("Rimuovila da {marketplace}"):
`lookupMarketplaceL10n(kAppLocale)` li rende disponibili fuori dal
`BuildContext`.

## 7. (Facoltativo, schema v2) Proprietà dei blueprint in cache
`card_trader_blueprints` salva solo scryfallId → blueprintId/expansionId.
I valori ammessi per condizione, lingua e foil (`editable_properties`) si
conoscono quindi solo per i blueprint scaricati nella sessione in corso:
per quelli presi dalla cache l'anteprima non può avvisare in anticipo (vedi
`docs/cardmarket-csv.md`). Una colonna `properties_json TEXT NULL` lo
permetterebbe.

## 8. Commissioni e moltiplicatori
Nessuna richiesta: il piano usa `FeeCalculator.estimate` e i
moltiplicatori di WP-D tramite i contratti.

## 9. (Revisione) Stato "da verificare" per gli annunci
`ListingStatus` non ha uno stato per gli esiti incerti (bulk_create forse
eseguito ma non confermato: timeout, rete, job ancora in corso). WP-E usa
`ListingStatus.draft` con `externalId = pending:<uuid job>`
(`CardTraderMapping.pendingPrefix`) e il client non ricrea queste carte
finché il job è in corso. Proposta (schema v2): un valore esplicito
`ListingStatus.pending` e una colonna per l'uuid del job, così la UI di
altre aree (es. dettaglio carta) può mostrare "da verificare".

## 10. (Revisione) `OrderLine` senza `user_data_field`
Le righe d'ordine CardTrader riportano `user_data_field` (il client Java
`nicho92/cardtrader-api-java` lo legge in `OrderItem`), che per i product
creati dall'app vale `mtgscanner:item:<id riga>`: identificherebbe la riga
d'inventario venduta anche senza l'annuncio salvato. `OrderLine` (contratto
congelato) non ha un campo per passarlo. Proposta: `String? externalRef` (o
`int? inventoryItemId`) in `OrderLine`. Oggi l'abbinamento usa l'id del
product (annuncio salvato), poi stampa/blueprint, e nel dubbio non segna
nessuna copia.
