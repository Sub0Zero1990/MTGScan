# WP-B – Riconoscimento e Scanner (Singola / Raffica / Lotto) + Conferma carta

**Dipende da:** WP0. Usa l'interfaccia di `CatalogRepository`, con i fake finché WP-A non è integrato.

## Scope
- `MlKitCardRecognizer`, l'implementazione di `CardRecognizer`:
  - frame dal `camera` stream;
  - testo letto con `google_mlkit_text_recognition`.
- `OcrParser` in puro Dart, testabile: dai blocchi di testo estrae
  - il titolo;
  - il collector number;
  - il set code;
  - la lingua;
  - l'indizio foil (★).
- `ScanStabilizer`: una carta viene accettata dopo N frame concordi e serve un cambio di frame prima di accettare la successiva.
- Schermata Scanner (mockup pp. 2–3):
  - anteprima con mirino;
  - flash;
  - segmented control Singola / Raffica / Lotto;
  - bottom sheet con il risultato (Correggi / Conferma) per Singola;
  - coda con totale per Raffica.
- Lotto: scansione continua che aggiunge le carte come `bulk` senza conferma, con contatore e totale.
- Schermata Conferma carta (p. 4):
  - "x di N";
  - stampe candidate;
  - lingua, foil, posizione e condizione (stimata NM);
  - scelta Vendi / Tieni;
  - Salta / Conferma, che salva nell'inventario.
- Permessi camera Android con messaggi in italiano.

## Criteri di accettazione
- Unit test di `OcrParser` su almeno 20 stringhe OCR realistiche, compresi frame vecchi e testo rumoroso.
- Unit test di `ScanStabilizer`.
- Widget test di Scanner (con un recognizer fake), Raffica e Conferma.
- Golden test della schermata Conferma.
