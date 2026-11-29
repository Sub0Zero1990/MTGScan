# WP-E – Marketplace (CardTrader API, export Cardmarket) + Annunci

**Dipende da:** WP0. Usa le interfacce di WP-C e WP-D tramite i fake.

## Scope
- `CardTraderClient` per l'API v2, con bearer token salvato in `SecureStore`:
  - info, expansions, blueprints (mappatura tramite `scryfall_id`);
  - marketplace products, per leggere i prezzi;
  - create e bulk create dei products;
  - lista dei propri products;
  - ordini.
- Mappatura delle condizioni e delle lingue.
- Dry-run: anteprima del payload prima della pubblicazione.
- Polling degli ordini: alla vendita la carta viene segnata come venduta e si genera il TodoItem "rimuovila da Cardmarket".
- `CardmarketExporter`: CSV per l'import dello stock (formato documentato in `docs/`) e condivisione del file con `share_plus`.
- Annunci (p. 6):
  - strategia Rapida / Mercato / Massimo;
  - lista delle carte da vendere;
  - esclusione delle carte che servono ai mazzi ("Esclusa – Serve ad X");
  - Lotto bulk, che raggruppa le carte sotto 0,10 €;
  - totale e netto stimato;
  - pulsanti "Pubblica su CardTrader" ed "Esporta file per Cardmarket".
- Regola di protezione dei mazzi: le copie richieste dai mazzi non vengono mai pubblicate.
- Schermata Impostazioni → Collega CardTrader: inserimento del token con verifica tramite `/info`.

## Criteri di accettazione
- Test del client con fixture (dio mock adapter).
- Test del formato CSV.
- Test della regola di protezione dei mazzi e della generazione dei todo dagli ordini.
- Widget test e golden test di Annunci.
