# WP-F – Mazzi: import, completamento, bracket, wantlist

**Dipende da:** WP0. Usa i fake per inventario, catalogo e prezzi.

## Scope
- `DeckImporter`:
  - parser tollerante delle liste testuali (`1 Name (SET) 123 *F*`, sezioni Commander/Sideboard, formato MTGA/Moxfield);
  - fetch best-effort da un link Moxfield (API non ufficiale), con fallback e messaggio "incolla la lista".
- Calcolo del completamento: copie possedute rispetto a quelle richieste, matching per nome a prescindere dalla stampa, elenco delle mancanti e costo per marketplace.
- Bracket Commander stimato:
  - Game Changers dal flag di Scryfall;
  - liste curate per mass land denial ed extra turn;
  - etichetta "stimato".
- Formato e legalità.
- Mazzi (p. 8):
  - import;
  - banner "Idee di mazzo";
  - info "N carte restano fuori dagli annunci";
  - card dei mazzi con colori, formato, bracket, progresso, mancanti e costo, oppure "Completo".
- Dettaglio mazzo (p. 9):
  - tab Mancanti / Protette / Upgrade;
  - confronto del costo Cardmarket e CardTrader;
  - lista delle mancanti;
  - "Esporta wantlist", in formato testo compatibile con Cardmarket e CardTrader.
- Lo stato `inDeck` viene sincronizzato con l'inventario.

## Criteri di accettazione
- Test del parser su almeno 15 varianti.
- Test di completamento e bracket.
- Test dell'export della wantlist.
- Widget test e golden test di Mazzi e Dettaglio.
