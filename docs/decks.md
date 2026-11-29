# Mazzi (WP-F) – import, completamento, bracket, wantlist

Riferimento tecnico dell'area `lib/features/decks/`. Issue: #8
(`docs/issues/07-wpF-mazzi.md`). Mockup: pagine 8 (Mazzi) e 9 (Dettaglio).

## Struttura

| File | Contenuto |
|---|---|
| `domain/deck_text_parser.dart` | Parser tollerante delle liste testuali |
| `domain/moxfield.dart` | Link Moxfield, endpoint, mapping del JSON |
| `domain/deck_analysis.dart` | Bracket stimato, legalità, identità di colore |
| `domain/bracket_lists.dart` | Liste curate (mass land denial, turni extra, copie illimitate, terre base) |
| `domain/deck_upgrades.dart` | Suggerimenti "Upgrade" + staple Commander |
| `domain/deck_holdings.dart` | Copie possedute che coprono il mazzo (tab "Protette") |
| `domain/wantlist.dart` | Wantlist testuale |
| `data/decks_dao.dart` | DAO Drift di `decks` / `deck_entries` |
| `data/drift_deck_repository.dart` | `DeckRepository` reale |
| `data/text_deck_importer.dart` | `DeckImporter` reale (parser + Moxfield via `dio`) |
| `data/inventory_deck_completion_service.dart` | `DeckCompletionService` reale |
| `data/deck_inventory_sync.dart` | Sincronizzazione dello stato `inDeck` |
| `application/` | Provider di UI, `DeckActions` (import, eliminazione, wantlist), `DeckPrintResolver` |
| `presentation/` | `DecksScreen`, `DeckDetailScreen`, `DeckImportScreen` |

Provider collegati in `lib/core/di/deck_providers.dart`:
`deckRepositoryProvider` (Drift), `deckCompletionServiceProvider`,
`deckImporterProvider`, più `deckHttpClientProvider` (Dio, override nei test)
e `deckInventorySyncProvider` (API non condivisa, ARCHITECTURE §4.2).

## Parser testuale

`DeckTextParser.parse` → `DeckImportResult`. Formati riconosciuti:

- quantità `1 Nome`, `1x Nome`, `1 x Nome`, `x1 Nome`, `Nome x1`, oppure
  nessuna quantità (= 1);
- stampa `Nome (SET) 123` (MTGA/Moxfield), anche `123a`, `2XM-127`, `23★`,
  oppure solo `(SET)`; il set è salvato in minuscolo (solo un suggerimento:
  il matching è per nome); un codice tra parentesi è un set solo se è tutto
  maiuscolo o tutto minuscolo (`Hazmat Suit (Used)` resta un nome);
- marcatori `*F*` (foil), `*E*` (etched, salvato come foil: `DeckEntry` ha
  solo `foil`), `*CMDR*` (comandante), altri `*…*` ignorati;
- categorie Archidekt `[Commander{top}]`, `[Sideboard]`, `[Maybeboard{…}]`
  (altre categorie ignorate) ed etichette colore `^Have,#37d67a^` (ignorate);
- prefisso MTGO `SB: 2 Nome`;
- intestazioni `Commander`, `Deck`, `Main`, `Mainboard`, `Sideboard`,
  `Companion`, `Maybeboard`/`Considering`, `Tokens` (ignorata), `About`
  (MTGA, con `Name …`), con `:`, `**…**`, `// …`, `# …` e conteggi
  (`Commander (1)`, `Sideboard: 15`); in italiano `Comandante`, `Mazzo`,
  `Mazzo principale`, `Riserva`, `Panchina`, `Compagno`, `Forse`,
  `Da valutare`, `Pedine`;
- intestazioni per tipo (`Creatures (30)`, `Instants`, `Terre`, …): ignorate;
- `Name: …` / `Nome: …` / `Deck name: …` → nome del mazzo;
- commenti `#` / `//`, righe vuote, CRLF, BOM, spazi non separabili;
- carte a più facce: `Fire // Ice`; `Fire/Ice` e `Fire / Ice` diventano
  `Fire // Ice`.

Regole aggiuntive:
- il compagno va nel **sideboard** (come in MTGA);
- righe identiche (nome, sezione, stampa, foil) sono unite;
- senza alcuna intestazione, due blocchi separati da una riga vuota: il
  secondo è il **comandante** se ha 1–2 carte e il totale è 100 (export MTGO
  / Moxfield), altrimenti il **sideboard** se ha ≤ 15 carte e il primo ≥ 40;
- formato stimato: `commander` se c'è una sezione comandante o se il main è
  di 99/100 carte singleton (terre base escluse), altrimenti `null`
  (l'utente sceglie il formato nell'anteprima; default "Altro");
- righe non interpretabili (quantità 0, nessuna lettera, testo libero con
  `:` senza quantità) finiscono in `unparsedLines` e sono mostrate.

`parseText` è sincrono (contratto): la **risoluzione dei nomi** sul
catalogo (`CatalogRepository.resolveNames`) avviene in
`DeckActions.prepareImport`. I nomi risolti vengono sostituiti dal nome
oracle (`Fulmine` → `Lightning Bolt`), quelli non trovati sono **esclusi** e
mostrati nell'anteprima ("N carte non trovate nel catalogo (escluse)").

## Import da link Moxfield (best-effort)

- Link accettati: `https://www.moxfield.com/decks/{publicId}` (anche senza
  schema/`www`, con `/primer`, query o frammento).
- Endpoint: `GET https://api2.moxfield.com/v3/decks/all/{publicId}` con
  `Accept: application/json` e `User-Agent: MTGScanner/0.1` (nessun dato
  personale). API **non ufficiale**, può cambiare senza preavviso.
- Errori → `DeckImportException(suggestPaste: true)` con messaggi italiani
  che invitano a incollare la lista: 404 (non trovato o privato), 403/429/503
  o risposta HTML/non JSON (protezione anti-bot), errore di rete.
- Mapping (v3): `boards.{commanders,mainboard,sideboard,companions,
  maybeboard}.cards.{id}` con `quantity`, `finish` (`nonFoil`/`foil`/
  `etched`), `card.{name,scryfall_id,set,cn}`; `companions` → sideboard;
  `tokens`, `attractions`, `stickers`, `signatureSpells` ignorati. Per
  tolleranza è letta anche la forma v2 (board al primo livello). Formati:
  `commander`, `modern`, `standard`, `pioneer`, `legacy`, `vintage`,
  `pauper`, `brawl`/`historicBrawl`/`standardBrawl`; altri → "Altro".

### Verificato / non verificato (29/11/2026)

- **Verificato**: una richiesta reale a
  `api2.moxfield.com/v3/decks/all/{id}` (e alla v2) da questo ambiente
  risponde **403 con la pagina Cloudflare "Attention Required!"**: il
  fallback "incolla la lista" è quindi il percorso normale da aspettarsi.
- **Verificato (fonte terza)**: la forma del JSON v3 (`boards` → `count`,
  `cards` → `quantity`, `finish`, `card.scryfall_id`, `card.name`,
  `printingData[].set/cn`) dal client Go open source di mtgban
  (`github.com/mtgban/mtgban-website/moxfield/moxfield.go`).
- **Non verificato**: la fixture `test/features/decks/fixtures/
  moxfield_deck_v3.json` è **ricostruita** da quella fonte, non catturata da
  una risposta reale (Cloudflare la blocca); i campi `card.set` / `card.cn`
  dentro `card` non sono confermati (il mapping li tratta come opzionali);
  non è noto se dal telefono (IP residenziale) l'endpoint risponda.

## Completamento e costo

`InventoryDeckCompletionService` (stessa semantica del fake):
- richieste = somma delle quantità di commander + mainboard per
  `cardNameKey`; sideboard e maybeboard esclusi;
- possedute = copie in `ItemStatus.owned` con lo stesso `cardNameKey` del
  nome oracle, **qualunque stampa/lingua**, fino alle richieste;
  `ownedButListed` = quante di queste sono "Da vendere";
- stampa delle mancanti: quella della lista (id Scryfall, poi set + numero,
  se è la stessa carta), altrimenti `resolveNames`; cache in memoria (i nomi
  non trovati non sono memorizzati);
- prezzo unitario per marketplace: `PriceSnapshot.priceOn(m)` (NM, non foil;
  ripiega sul prezzo di riferimento se il marketplace non ha dati); costo =
  Σ prezzo × copie mancanti; marketplace più economico = "conviene";
- mancanti ordinate per prezzo massimo decrescente, poi nome;
- reattivo a lista del mazzo, inventario e `watchConditionMultipliers` (il
  contratto prezzi non espone altri segnali di cambio: vedi
  `docs/requests/F.md`).

## Stato `inDeck` (ARCHITECTURE §4.2)

`DeckInventorySync` (provider `deckInventorySyncProvider`):
- **assegna** al mazzo le copie **Da tenere** delle carte richieste
  (dalle righe più vecchie) fino alle copie richieste: riga intera con
  `updateItem(copyWith(status: inDeck, deckId))`, parte di una riga con
  `adjustQuantity(-n)` + `addItem(bozza)` (stessa posizione/pagina/data);
- **non tocca** Da vendere / Lotto (le protegge il piano annunci di WP-E:
  "Esclusa – Serve ad X"), da confermare, vendute, copie in un altro mazzo;
- **libera** (→ Da tenere, dalle più recenti) le copie `inDeck` oltre il
  richiesto e, prima dell'eliminazione, tutte quelle del mazzo (la FK
  `deck_id` → SET NULL lascerebbe righe `inDeck` senza mazzo);
- le righe `inDeck` **senza mazzo** (`deckId == null`, mazzo eliminato
  altrove) sono disponibili come le Da tenere;
- è **serializzata** per inventario (anche tra istanze diverse) e rilegge
  ogni riga prima di spostarla: due sincronizzazioni contemporanee (due
  dettagli aperti in fretta, import + apertura) altrimenti sposterebbero due
  volte le stesse copie e, con `updateItem` su una quantità vecchia,
  creerebbero o perderebbero copie (test di proprietà in
  `test/features/decks/deck_inventory_sync_property_test.dart`);
- è idempotente: senza cambi a lista o inventario non tocca alcuna riga.

Quando: dopo l'import (`DeckActions.saveImport`), all'apertura del
dettaglio (copie acquisite dopo l'import; errori ignorati, si riprova alla
prossima apertura), prima di eliminare un mazzo. `DriftDeckRepository.
deleteDeck` libera **da sé** le copie del mazzo quando ha l'inventario
(così è nel provider `deckRepositoryProvider`): nessun chiamante può
dimenticarlo. Il fake (`FakeDeckRepository`) non lo fa: per questo anche
`DeckActions.deleteDeck` chiama `release` (idempotente).

"N carte dei tuoi mazzi restano fuori dagli annunci" = Σ sulle carte di
`watchProtectedRequirements` di min(copie richieste, copie possedute).

## Bracket Commander (stimato)

Regole (Commander Brackets beta, WotC: annuncio 11/02/2025, aggiornamenti
22/04/2025 e 21/10/2025):

| Condizione | Bracket |
|---|---|
| almeno una carta di mass land denial | 4 |
| più di 3 Game Changer | 4 |
| più di 3 carte turno extra (concatenazione probabile) | 4 |
| 1–3 Game Changer | 3 |
| altrimenti | 2 |

- Game Changer: flag `CardPrint.gameChanger` (campo `game_changer` di
  Scryfall), quindi sempre allineato alla lista ufficiale corrente.
- Mass land denial: lista curata `kMassLandDenialCards` (esempi ufficiali
  WotC "Armageddon, Ruination, Sunder, Winter Orb, Blood Moon" + carte che
  rientrano nella definizione: distruggono/esiliano/fanno rimbalzare/tengono
  TAPpate o cambiano il mana di 4+ terre per giocatore senza rimpiazzarle).
- Turni extra: lista curata `kExtraTurnCards` (ricerca Scryfall
  `o:"extra turn"` ristretta alle carte che danno turni al proprio
  controllore e giocate in Commander). Fino a 3 sono solo un motivo
  ("pochi"), oltre → 4.
- Tutor: dall'aggiornamento di ottobre 2025 non sono più una restrizione
  (i più efficienti sono Game Changer).
- **Non stimati**: bracket 1 (Exhibition) e 5 (cEDH) dipendono dall'intento;
  combo a 2 carte non controllate (lista opzionale omessa). Il motivo è
  sempre mostrato ("Stima automatica…").
- Solo carte di commander + mainboard, una volta per nome.
- UI: "Bracket N" nella lista e nell'intestazione come da mockup;
  "Bracket N (stimato)" con icona ⓘ nel dettaglio apre il foglio con i motivi
  e la legalità. Il bracket salvato nel mazzo viene aggiornato quando
  l'analisi cambia.

## Legalità

Da `CardPrint.legalities[format.scryfallKey]` (Scryfall) per ogni carta:
`banned` / `not_legal` → problema; `restricted` → massimo 1 copia; chiave
assente o carta non risolta → "non verificata". Inoltre:
- Commander/Brawl: singleton (eccetto terre base e carte "qualsiasi numero":
  `kAnyNumberCards`), comandante presente, identità di colore dei
  comandanti, 100 carte (Commander) o 60/100 (Brawl);
- altri formati: almeno 60 carte nel main, sideboard ≤ 15, massimo 4 copie;
- "Altro": nessuna verifica.

Stato: "Non legale" se c'è almeno un problema, "Legale" se nessun problema
e tutte le carte verificate, altrimenti niente etichetta.

## Upgrade

Suggerimenti semplici e deterministici (`DeckUpgrades.suggest`): carte
**possedute** (Da tenere, Da vendere, Lotto) non presenti nella lista, nella
identità di colore del mazzo (comandanti, altrimenti colori del mazzo), non
bandite/non legali nel formato, non terre base, tenute solo se Game Changer,
staple Commander (lista breve `kCommanderStaples`) o di valore (≥ 2,00 €).
Ordine: Game Changer, staple, valore; a parità prezzo decrescente; massimo
15. Per i Game Changer si indica il bracket risultante se lo alza.

## Wantlist ("Esporta wantlist")

Testo condiviso con lo share sheet (`share_plus`), oggetto
"Wantlist – {mazzo}". Una riga per carta mancante:

```
1 Liliana, Dreadhorde General
2 Deepglow Skate
```

`quantità` + spazio + **nome inglese oracle completo** (anche `Fire // Ice`),
senza set, condizione o lingua, righe terminate da `\n`, stesso ordine della
lista delle mancanti. È il formato "decklist" minimo che il parser stesso
rilegge e che gli import testuali dei marketplace accettano lasciando
scegliere la stampa.

**Non verificato**: l'import nella Wants di Cardmarket (Magic) e nella
wishlist/deck import di CardTrader richiede un account; le pagine di aiuto
pubbliche di Cardmarket trovate riguardano altri giochi (nome + numero). Da
provare in WP-H con un account reale.

## Altre scelte

- Banner "Idee di mazzo": il numero viene dalla tabella `ai_deck_ideas`
  (scritta da WP-G, qui solo letta): idee dell'ultima generazione (stessa
  richiesta della più recente, create entro un minuto). Lettura singola
  all'apertura della pagina. Senza idee: "Scopri cosa costruire con le tue
  carte".
- "N da Moxfield" nell'intestazione: mazzi con `source = moxfield`; se non
  ce ne sono, "N mazzi".
- Menu "⋯" del dettaglio: "Tieni le carte fuori dagli annunci"
  (`protectCards`) ed "Elimina mazzo" (libera le copie e torna a Mazzi).
- Il campo "Incolla link o lista Moxfield" apre l'import con il testo; se
  vuoto, "Importa" apre un foglio per incollare una lista su più righe.
