# Richieste di WP-B (scanner) a WP-H

> **Esito (WP-H)**: ogni punto è stato gestito o motivato in
> [`docs/INTEGRATION.md`](../INTEGRATION.md#b--scanner-docsrequestsbmd).

1. **iOS – macro dei permessi.** `permission_handler` su iOS richiede nel
   `Podfile` (non ancora presente) `PERMISSION_CAMERA=1` in
   `GCC_PREPROCESSOR_DEFINITIONS`, altrimenti `Permission.camera` risulta
   sempre negato. `NSCameraUsageDescription` è già in `Info.plist`.

2. **Variante compatta di `AppChip` (widget condiviso).** In Conferma carta
   le righe a celle uguali (4 stampe, 7 condizioni MT…PO su 360 pt) con
   `AppChip(expanded: true)` tagliano il testo: il padding orizzontale fisso
   di 16 pt lascia ~15 pt alla label. Ho duplicato il widget nella feature
   (`lib/features/scanner/presentation/widgets/compact_chip.dart`, padding
   4 pt e `FittedBox`). Proposta: parametro `dense`/`padding` in `AppChip`
   e rimozione del duplicato.

3. **`AppSegmentedControl` a pillola (facoltativo).** Il selettore
   Singola/Raffica/Lotto del mockup (p. 2–3) è completamente arrotondato;
   il widget condiviso ha raggio fisso 18. Un parametro `borderRadius`
   permetterebbe di replicarlo.

4. **Test di integrazione (nota).** `cardRecognizerProvider` ora crea il
   `MlKitCardRecognizer` reale: `baseTestOverrides()` lo sostituisce già con
   `FakeCardRecognizer`, quindi nessun test tocca fotocamera o permessi.
   Il nuovo `cameraPermissionProvider` (in `scanner_providers.dart`) serve
   solo con un recognizer a fotocamera vera; non va aggiunto a
   `fakeServiceOverrides()`.
