# WP-D – Prezzi, commissioni e schermata Prezzo

**Dipende da:** WP0.

## Scope
- `PriceService` che aggrega più fonti:
  1. Scryfall: trend e foil.
  2. Price guide JSON di Cardmarket: low, trend, avg1, avg7 e avg30, scaricato una volta al giorno, cachato e collegato tramite `cardmarketId`.
  3. Prezzi del marketplace CardTrader, tramite l'interfaccia `CardTraderClient` di WP0 (WP-E fornisce l'implementazione).
- Moltiplicatori per condizione, configurabili.
- `FeeCalculator`: tabella delle commissioni per marketplace, modificabile nelle impostazioni, che calcola il netto stimato.
- `PricingStrategy`:
  - Rapida: sotto il low;
  - Mercato: al trend;
  - Massimo: sopra il trend.
  - Gli arrotondamenti sono configurabili.
- Schermata Prezzo (p. 7):
  - prezzo personalizzato;
  - "Allineato al mercato";
  - riferimenti Più basso / Trend / Media recente;
  - interruttori per marketplace con il netto e l'evidenza "rende di più";
  - Salva prezzo.

## Criteri di accettazione
- Unit test per commissioni, strategie e arrotondamenti, sempre in centesimi.
- Parsing del price guide da fixture.
- Widget test e golden test di Prezzo.
