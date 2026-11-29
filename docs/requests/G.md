# Richieste di WP-G a WP-H

> **Esito (WP-H)**: ogni punto è stato gestito o motivato in
> [`docs/INTEGRATION.md`](../INTEGRATION.md#g--ia-docsrequestsgmd).

Nessuna modifica bloccante ai file condivisi. Punti da tenere presenti
nell'integrazione:

1. **Schema `mtgscanner`: nessun cambio.** Il `CallbackActivity` di
   `flutter_web_auth_2` già presente in `android/app/src/main/AndroidManifest.xml`
   va bene così: OpenRouter richiama `http://localhost:<porta>/callback`
   (server loopback dell'app) e lo schema serve solo a chiudere il
   browser (dettagli in `docs/ai-openrouter.md`). Su iOS non servono
   `CFBundleURLTypes` (`ASWebAuthenticationSession`). Il commento "Lo
   schema mtgscanner va verificato da WP-G" nel manifest e la voce in
   ARCHITECTURE.md §13/§14 si possono aggiornare con questo esito.
2. **`secureStoreProvider` e `settingsStoreProvider`** sono ancora i fake
   in memoria (`core_providers.dart`): finché WP-H non passa a
   `FlutterSecureStore` / `DriftSettingsStore`, la chiave OpenRouter e il
   modello scelto si perdono al riavvio dell'app.
3. **Prova su dispositivo** del collegamento (Android Custom Tab e iOS):
   autorizzare, verificare che il browser si chiuda e che "OpenRouter
   collegato" compaia. Se OpenRouter accettasse anche lo schema custom
   come `callback_url`, si può passare a
   `OpenRouterCallbackMode.customScheme` in `lib/core/di/ai_providers.dart`
   (owner WP-G).
4. **Test d'integrazione** (`fakeServices: false`): `aiDeckAdvisorProvider`
   reale chiama la rete. Nei test di WP-H sovrascrivere
   `openRouterClientProvider` con un `OpenRouterClient(dio: …)` su un
   adapter finto (vedi `ScriptedAdapter` in
   `test/features/ai/ai_test_utils.dart`).
5. **`android:taskAffinity=""` sul `CallbackActivity`** di
   `flutter_web_auth_2` in `AndroidManifest.xml`: il README della 6.x lo
   raccomanda per tutte le activity esportate (la `MainActivity` lo ha
   già, il `CallbackActivity` no). Serve solo al ripiego Custom Tab
   quando l'Auth Tab non è disponibile.
