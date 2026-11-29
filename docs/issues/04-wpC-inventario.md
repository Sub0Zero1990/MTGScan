# WP-C – Inventario, Home e posizioni

**Dipende da:** WP0.

## Scope
- `InventoryRepository` concreto su Drift:
  - CRUD;
  - merge delle quantità quando print, lingua, foil, condizione e posizione coincidono;
  - stream reattivi;
  - query per stato e ricerca testuale;
  - statistiche (conteggi per stato, valore "pronte da vendere").
- `StorageLocation`: gestione di binder, pagine e scatole.
- Schermata Inventario (p. 5):
  - ricerca;
  - filtri Tutte / Da vendere / Da tenere / In mazzo;
  - righe con quantità ×N, set, lingua, condizione e posizione;
  - prezzo e badge di stato;
  - dettaglio con modifica.
- Schermata Home (p. 1):
  - saluto;
  - card "Pronte da vendere" con totale e "Rivedi e pubblica";
  - barra segmentata e contatori;
  - sezione "Da fare" alimentata da un `TodoProvider` con fonti pluggable. Le fonti sono definite in WP0; WP-H aggiunge quelle reali.
- Backup: export/import JSON dell'intero DB, accessibile dalle Impostazioni (icona in alto a destra della Home).

## Criteri di accettazione
- Test del repository con Drift in memoria: merge, stato, statistiche.
- Widget test e golden test di Home e Inventario.
- Test round-trip di export/import.

## Implementazione (WP-C)
- `lib/features/inventory/data/drift_inventory_repository.dart`: repository
  reale, stessa semantica del fake (merge in `addItem`/`updateItem`/
  `setStatus` con spostamento di `listings` e `sale_events` prima di
  eliminare la riga assorbita, in transazione; ricerca con
  `normalizeCardName` su nome oracle/stampato, set, posizione; stream Drift
  con join sulle posizioni).
- `lib/features/inventory/data/drift_backup_service.dart`: JSON
  `{format: "mtg-scanner-backup", schemaVersion, exportedAt, tables}` con le
  righe SQL grezze delle tabelle utente (id conservati). Escluse le cache
  rigenerabili (stampe, nomi, set, quotazioni, price guide, blueprint).
  Import: validazione strutturale, poi svuotamento e reinserimento in una
  transazione, rilettura con i mapper Drift; qualunque errore →
  `FormatException` e rollback.
- Home: card "Pronte da vendere" dal `ListingPlanner` (strategia da
  `SettingsKeys.defaultPricingStrategy`, default Mercato), contatori da
  `watchStats`, "Da fare" da `todoItemsProvider`.
- Inventario: prezzo di riga = `askingPrice` oppure `PriceSnapshot.reference`
  (già corretto per condizione: per questo le carte EX mostrano un prezzo
  più basso del trend NM del mockup).
- Nessuna API esterna usata da WP-C: nulla da verificare.
