# WP0 – Fondamenta, contratti e design system

**Dipende da:** nessun work package. **Blocca:** tutti gli altri.

## Obiettivo
Creare lo scheletro dell'app e i contratti condivisi, così che A–G possano procedere in parallelo senza toccare gli stessi file.

## Scope
- Progetto Flutter `mtg_scanner`: Android come target principale, cartella iOS presente.
- Lint `flutter_lints` più regole strict.
- Struttura feature-first:
  - `lib/core/`: modelli, DB, rete, tema, router, l10n.
  - `lib/features/<area>/`: le singole aree funzionali.
- Modelli di dominio (freezed):
  - `Money`, in centesimi.
  - `CardPrint`, con `scryfallId`, `cardmarketId`, `oracleName`, set, numero, lingua, rarità, colori, `gameChanger` e URL delle immagini.
  - `Condition`, la scala MT..PO.
  - `InventoryItem`, con print, lingua, foil, condizione, posizione, quantità, stato e `addedAt`.
  - `ItemStatus`: `toSell`, `toKeep`, `inDeck`, `pendingConfirm`, `bulk`.
  - `StorageLocation`.
  - `Deck` e `DeckEntry`.
  - `PriceQuote`, con fonte, low, trend, avgRecent e foil.
  - `Listing`, con marketplace, prezzo, stato ed `externalId`.
  - `Marketplace`: `cardtrader` e `cardmarket`.
  - `PricingStrategy`: rapida, mercato, massimo.
  - `TodoItem`.
- Database Drift con lo schema completo di tutte le tabelle e le migrazioni versionate, test in memoria.
- Interfacce dei repository e dei servizi in `lib/core/contracts/`: `CatalogRepository`, `CardRecognizer`, `InventoryRepository`, `DeckRepository`, `PriceService`, `FeeCalculator`, `CardTraderClient`, `CardmarketExporter`, `DeckImporter`, `AiDeckAdvisor` e `SecureStore`.
- Fake in memoria per ogni interfaccia in `test/fakes/` e `lib/core/fakes/`, usabili anche come dati demo.
- Tema scuro fedele al mockup:
  - accento giallo `#F2B544`;
  - sfondo quasi nero;
  - card con angoli arrotondati;
  - colore blu per lo stato "in mazzo".
  - Font con licenza OFL: Space Grotesk per i titoli e Inter per il testo, inclusi nel progetto per i golden test.
- Widget comuni:
  - miniatura della carta;
  - badge di stato;
  - segmented control;
  - chip;
  - barre di progresso;
  - riga lista;
  - pulsante primario.
- Router con `StatefulShellRoute`:
  - tab Home, Inventario, [Scan], Annunci, Mazzi;
  - route placeholder per tutte le schermate.
- File ARB `it`.
- Provider Riverpod per DI, con override nei test.
- `docs/ARCHITECTURE.md` con i contratti e le regole di ownership dei file per area.

## Criteri di accettazione
- `flutter analyze` termina senza warning.
- `flutter test` passa.
- L'app si avvia sui fake e la navigazione tra i 5 tab funziona.
- Test unitari per `Money`, `Condition` e lo schema DB.
- Golden test della shell.
