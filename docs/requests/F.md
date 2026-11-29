# Richieste di WP-F (Mazzi) per WP-H / altri package

Nessun file condiviso è stato modificato. Queste sono le modifiche che
servirebbero e come WP-F le ha aggirate.

## 1. Segnale di cambio prezzi in `PriceService` (WP-D / WP-H)

`DeckCompletionService.watchDeckCompletion` deve reagire ai prezzi, ma il
contratto espone solo `watchConditionMultipliers()`. Il completamento reale
si aggiorna con lista, inventario e moltiplicatori; un aggiornamento della
cache `price_quotes` (refresh price guide, quotazioni CardTrader) non lo
fa ripartire finché non cambia altro.

Proposta: `Stream<void> watchPriceUpdates()` (o un contatore/versione) in
`PriceService`, emesso dopo ogni scrittura in `price_quotes` /
`cardmarket_price_guide`. WP-F lo aggiungerebbe al `combineLatestList` di
`InventoryDeckCompletionService`.

## 2. Numero di idee salvate per il banner "Idee di mazzo" (WP-G / WP-H)

Il banner della pagina Mazzi mostra "3 mazzi che puoi quasi costruire".
Non c'è un contratto per leggere le idee già generate senza richiamare
l'IA, quindi `deckIdeasCountProvider` legge in sola lettura la tabella
`ai_deck_ideas` (idee con la stessa richiesta della più recente, create
entro un minuto).

Proposta: un metodo/provider di WP-G (es. `AiDeckAdvisor.cachedIdeas()` o
`aiCachedIdeasCountProvider`) da usare al posto della lettura diretta.

## 3. Eliminazione di un mazzo e righe `inDeck` (WP-C / WP-H)

`inventory_items.deck_id` ha FK `ON DELETE SET NULL`: eliminare un mazzo
con `DeckRepository.deleteDeck` lascia righe `inDeck` senza mazzo. Le
schermate di WP-F passano da `DeckActions.deleteDeck`, che prima libera le
copie (→ Da tenere). Chi elimina mazzi da altrove deve fare lo stesso
(`deckInventorySyncProvider.release(id)`), oppure l'inventario reale (WP-C)
può trattare `inDeck` con `deckId == null` come "Da tenere".

## 4. Integrazione (WP-H)

- `deckRepositoryProvider` è ora il repository Drift: all'avvio sui fake
  degli altri package l'app non ha mazzi, mentre l'inventario demo ha righe
  `inDeck` per i mazzi demo 1–3. Va bene per l'app reale (DB vuoto);
  eventuale seed demo da decidere in WP-H.
- Gli stream Drift lasciano un timer a durata zero alla chiusura: nei test
  d'integrazione con `fakeServices: false` serve smontare l'albero
  (`pumpWidget(SizedBox())` + `pump`) prima della fine del test.
- `DetailHeader` (widget condiviso) usa uno stile titolo bianco 17 px; la
  pagina 9 del mockup ha l'intestazione grigia piccola ("Commander ·
  Bracket 3 · Legale"). WP-F usa un header locale; un parametro
  `titleStyle` in `DetailHeader` permetterebbe di riusarlo.

## 5. Modello (bassa priorità)

`DeckEntry` ha solo `foil`: le carte *etched* (`*E*`, finish `etched` di
Moxfield) sono salvate come foil. Un campo `finish` sarebbe più preciso.
