# Richieste di WP-C a WP-H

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
