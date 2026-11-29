# Richieste di WP-A (catalogo) a WP-H

> **Esito (WP-H)**: ogni punto è stato gestito o motivato in
> [`docs/INTEGRATION.md`](../INTEGRATION.md#a--catalogo-docsrequestsamd).

Nessun file condiviso è stato modificato. Segnalazioni per l'integrazione:

1. **Rhystic Study WOT è il n. 25, non il 23** (verificato su
   api.scryfall.com: WOT 23 = Leyline of Anticipation). Mockup e
   `DemoData.rhysticStudy` (`rhystic-study-wot-23`) usano "WOT · 23": coi
   servizi reali uno scanner che legge "WOT 023" troverebbe un'altra carta.
   Non serve cambiare la demo, ma i test d'integrazione con il catalogo
   reale non devono assumere WOT 23 = Rhystic Study.
2. **`settingsStoreProvider` reale.** Il catalogo salva la data
   dell'ultimo aggiornamento dell'indice nomi in `SettingsStore`
   (`catalog.nameIndexUpdatedAt`). Con il fake in memoria l'indice
   (~700 KB da `catalog/card-names`) viene riscaricato a ogni avvio:
   passare a `DriftSettingsStore` come già previsto.
3. **Client Scryfall condiviso.** Scryfall ha limiti rigidi (2/s per
   `cards/search`, `cards/named`, `cards/collection`; 429 = 30 s di blocco).
   Se un altro package (es. WP-D per i prezzi) chiama Scryfall direttamente,
   deve usare `scryfallClientProvider` (`lib/core/di/catalog_providers.dart`)
   così il rate limiter è uno solo; meglio ancora passare da
   `CatalogRepository.printById` / `printsByIds`, che usano la cache.
4. Facoltativo (v2 dello schema): una colonna `fetched_at` in `card_names`
   o una tabella di metadati del catalogo eviterebbero di dipendere da
   `SettingsStore` per il TTL dell'indice.
