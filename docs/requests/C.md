# Richieste di WP-C a WP-H

> **Esito (WP-H)**: ogni punto è stato gestito o motivato in
> [`docs/INTEGRATION.md`](../INTEGRATION.md#c--inventario-e-home-docsrequestscmd).

Nessun file condiviso è stato modificato da WP-C. Punti da valutare in
integrazione:

1. **`deck_id` con foreign key verso `decks`.** `DriftInventoryRepository`
   salva `deckId` così com'è: se WP-F non ha ancora collegato il proprio
   repository reale (mazzi del fake, non presenti nella tabella `decks`),
   `addItem`/`updateItem` con `status: inDeck, deckId: x` falliscono per la
   FK. Con entrambi i reali collegati il problema non si pone. Per le
   posizioni invece un id inesistente viene scartato (riga senza posizione),
   come fa il fake.
2. **Backup e migrazioni.** `DriftBackupService` accetta solo backup con
   `schemaVersion` uguale a quello del DB (oggi 1). Quando WP-H crea la v2
   va aggiunta la conversione dei backup v1 (o la si accetta esplicitamente)
   in `_parse` e va aggiornata la lista `userTables` se nascono tabelle
   utente nuove.
3. **Permessi `file_picker`/`share_plus`** (manifest Android, `Info.plist`):
   l'import usa `FilePicker.pickFile(type: custom, allowedExtensions:
   ['json'])`, l'export `SharePlus.instance.share` con `XFile.fromData`.
   Non provati su dispositivo (nessun emulatore disponibile).
4. **`DetailBackRow` dentro un `ListView`** viene centrata (il `ListView`
   allarga i figli): nella schermata Backup l'ho avvolta in un `Align`;
   probabilmente lo stesso accade in `SettingsScreen` (WP-H).
5. **`ItemStatus` "Tutte" in Inventario** include `pendingConfirm` e `bulk`
   (= `ItemStatus.owned`), coerente con il totale "N carte" del titolo.

## Aggiunte dalla revisione di WP-C

6. **Nessun vincolo UNIQUE sulla chiave di merge.** Il merge di `addItem`
   è "cerca + inserisci" dentro una transazione Drift: le transazioni sono
   serializzate (verificato anche con il DB in un isolate in background,
   come `drift_flutter`, con 20 `addItem` concorrenti → una sola riga).
   Uno schema v2 potrebbe aggiungere un indice univoco, ma `location_id`,
   `page` e `deck_id` sono nullable (in SQLite i NULL non collidono): serve
   una colonna `merge_key` calcolata. Da valutare in WP-H.
7. **`adjustQuantity` a 0 / `deleteItem`** eliminano la riga: gli annunci
   (`listings`, CASCADE) spariscono, le vendite (`sale_events`, SET NULL)
   restano con `card_name` ma senza riga. Per vendere **tutte** le copie di
   una riga WP-E deve usare `setStatus(sold)` (riga, annunci e vendite
   restano come storico), non `adjustQuantity(-n) + addItem(sold)`.
8. **Quantità ≥ 1**: `DriftInventoryRepository.addItem`/`updateItem`
   lanciano `ArgumentError` per quantità < 1 (il fake le accetta). Una riga
   con quantità 0 renderebbe il backup non reimportabile. Valutare se
   allineare il fake.
9. **Segreti nel backup**: `DriftBackupService` scarta da `app_settings`
   (in export e in import) le chiavi che sembrano segreti (`token`,
   `secret`, `password`, `apikey`, `verifier`, `credential`, `bearer`,
   `….key`, e le chiavi di `SecureKeys`). Nessun package deve comunque
   salvare segreti in `SettingsStore`.
10. **`AppChip` compatto**: i quattro filtri dell'Inventario usano un chip
    locale (`_FilterChip`, padding 12 invece di 16) per entrare in 407 px
    come nel mockup; sotto quella larghezza la riga si riduce
    (`FittedBox`). Una variante `dense` di `AppChip` sarebbe più pulita.
11. **Eliminare una posizione** può lasciare due righe con la stessa chiave
    di merge (stesse copie prima in posizioni/pagine diverse): come il
    fake, non vengono fuse. Innocuo (il merge successivo assorbe una riga
    alla volta), ma visibile come due righe uguali in Inventario.
12. A parità di `addedAt` il reale ordina per id decrescente, il fake per
    ordine d'inserimento.
