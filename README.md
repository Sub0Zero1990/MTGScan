# MTG Scanner

App Flutter (UI in italiano) per gestire una collezione di Magic: The
Gathering: scansione delle carte, inventario, prezzi, annunci su CardTrader e
Cardmarket, mazzi e idee di mazzo con IA. Mockup: `docs/design/MTG_Scanner.pdf`.
Piano di lavoro: `docs/issues/`. Architettura, contratti e ownership dei file:
**`docs/ARCHITECTURE.md`**.

## Sviluppo

Requisiti: Flutter 3.50.1 (Dart 3.14). Per i test del database serve
`libsqlite3` sulla macchina.

```bash
flutter pub get
flutter analyze
flutter test                                  # tutti i test
flutter test --update-goldens --tags golden   # rigenera i golden
tool/codegen.sh                               # freezed/json/drift + l10n
tool/gen_l10n.sh <area>                       # solo le stringhe di un'area
flutter run                                   # Android (parte sui dati demo)
```

L'app parte con implementazioni finte (dati demo) finché i work package non
collegano quelle reali (`lib/core/di/`).
