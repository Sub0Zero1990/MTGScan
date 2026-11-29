# WP-A – Catalogo carte (Scryfall)

**Dipende da:** WP0.

## Scope
- `ScryfallClient` con dio:
  - User-Agent e header `Accept`;
  - rate limit di 10 richieste al secondo;
  - retry con backoff.
- Endpoint usati:
  - `cards/{set}/{number}/{lang}`;
  - `cards/{id}`;
  - `cards/named?fuzzy`;
  - `cards/search` con `unique=prints` e `lang:`;
  - `cards/collection`, in batch da 75;
  - `catalog/card-names`;
  - `sets`.
- Mapping delle risposte su `CardPrint`, inclusi `cardmarket_id`, `prices.eur`/`eur_foil` e `game_changer`.
- `CatalogRepository` concreto:
  - cache Drift con TTL;
  - indice locale dei nomi con ricerca fuzzy (normalizzazione, Levenshtein e trigrammi);
  - lista delle stampe di un nome;
  - risoluzione di set + numero + lingua.
- Supporto ai nomi in lingua latina non inglese, tramite `printed_name` e la ricerca con `lang:`.

## Criteri di accettazione
- Test con fixture JSON registrate, senza rete.
- Test del rate limiter e del fuzzy match: per esempio "Rhystic Studv" deve trovare Rhystic Study.
- Verifica che la cache venga invalidata alla scadenza.
