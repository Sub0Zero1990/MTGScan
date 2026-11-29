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
