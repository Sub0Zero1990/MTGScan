# WP-H – Integrazione, to-do Home, build Android

**Dipende da:** A–G.

## Scope
- Sostituire i fake con le implementazioni reali nel grafo dei provider.
- Fonti del "Da fare" in Home:
  - carte da confermare dalla scansione a raffica;
  - vendite su CardTrader da rimuovere da Cardmarket;
  - carte mancanti nei mazzi.
- Flussi end-to-end testati con widget test e DB in memoria:
  1. Scansione → conferma → inventario → annuncio → export.
  2. Import mazzo → protezione → esclusione dagli annunci.
- Configurazione Android:
  - `applicationId`;
  - permessi;
  - minSdk compatibile con ML Kit;
  - icona;
  - deep link della callback OpenRouter.
- Build `flutter build apk --debug`.
- CI GitHub Actions con analyze, test e build dell'APK.
- README con le istruzioni.

## Criteri di accettazione
- La CI passa.
- L'APK debug viene generato.
- Tutti i test sono verdi.
