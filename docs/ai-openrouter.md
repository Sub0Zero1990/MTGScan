# WP-G – IA con OpenRouter

Note di implementazione e verifiche sulle API di OpenRouter per le idee di
mazzo (`lib/features/ai/`). Verifiche fatte il 29/11/2026 su
<https://openrouter.ai/docs> e con richieste pubbliche reali.

## Flusso OAuth PKCE

1. `PkcePair.generate()`: `code_verifier` da 32 byte casuali
   (`Random.secure`) in base64url senza padding (43 caratteri, alfabeto
   RFC 7636 §4.1); `code_challenge = base64url(SHA-256(verifier))`. Test sul
   vettore dell'Appendice B della RFC 7636.
2. L'app avvia un piccolo server HTTP sul loopback (`127.0.0.1` e, se
   possibile, `::1`, porta libera scelta dal sistema) e apre con
   `flutter_web_auth_2`:

   ```
   https://openrouter.ai/auth?callback_url=http://localhost:<porta>/callback
     &code_challenge=<challenge>&code_challenge_method=S256
     &state=<casuale>&key_label=MTG%20Scanner
   ```
3. Dopo l'autorizzazione OpenRouter porta il browser su
   `http://localhost:<porta>/callback?code=…&state=…`. Il server prende il
   codice (rifiuta con 400 uno `state` diverso) e risponde
   `302 Location: mtgscanner://openrouter-callback`, **senza** il codice:
   il redirect verso lo schema chiude la Custom Tab / la
   `ASWebAuthenticationSession` e `flutter_web_auth_2` restituisce il
   controllo all'app.
4. `POST https://openrouter.ai/api/v1/auth/keys` con
   `{"code", "code_verifier", "code_challenge_method": "S256"}` →
   `{"key": "sk-or-…"}`.
5. La chiave va **solo** in `SecureStore` (`SecureKeys.openRouterKey`).
   "Scollega" la cancella dal telefono; la revoca vera si fa su
   <https://openrouter.ai/settings/keys> (link nella schermata).

### Schema della callback: cosa è verificato

| Fatto | Stato |
|---|---|
| URL `https://openrouter.ai/auth` con `callback_url`, `code_challenge`, `code_challenge_method=S256` | verificato (docs "OAuth PKCE") |
| `code_challenge_method` accetta solo `S256` nel flusso `/auth` | verificato (docs) |
| Callback su `localhost` ammessa su **qualsiasi porta** ("Localhost callbacks are supported on any port") | verificato (docs) |
| Callback `https://` raccomandata per le app ospitate | verificato (docs) |
| `state` restituito tale e quale nella callback (non in caso di rifiuto) | verificato (docs) |
| `key_label` precompila il nome della chiave | verificato (docs) |
| Scambio: `POST /api/v1/auth/keys` → `{ "key": … }`; 400 metodo diverso, 403 codice/verifier errato o scaduto (10 minuti, monouso) | verificato (docs) |
| Lo schema custom (`mtgscanner://…`) come `callback_url` | **non documentato**: la documentazione cita solo https e localhost; l'API server-side `POST /auth/keys/code` dichiara "https URLs and localhost/127.0.0.1 URLs on any port". Non verificabile senza un account (la pagina `/auth` richiede l'accesso). |
| Il redirect 302 da `http://localhost` allo schema chiude la Custom Tab di Android e la sessione iOS | **non verificato su dispositivo** (niente emulatore in questo ambiente); è il comportamento standard dei redirect OAuth verso schemi custom. |

**Scelta:** `OpenRouterCallbackMode.loopback` (default), l'unica strada
documentata senza un backend o un dominio https con App Links / Universal
Links. Lo schema `mtgscanner` configurato da WP0 in `AndroidManifest.xml`
(`CallbackActivity` di `flutter_web_auth_2`) resta invariato e serve solo a
chiudere il browser. Su iOS `ASWebAuthenticationSession` non richiede
`CFBundleURLTypes`. La modalità `customScheme`
(`callback_url=mtgscanner://openrouter-callback`) è implementata e testata
ma non attiva: basta passarla a `OpenRouterConnectionService` se un test
su dispositivo conferma che OpenRouter la accetta.

Effetti collaterali noti del loopback:
- secondo la documentazione, per le callback su localhost la pagina di
  autorizzazione mostra come nome dell'app host e porta
  (`localhost:51423`), non "MTG Scanner"; la chiave creata si chiama
  comunque "MTG Scanner" (`key_label`);
- `state` assente è tollerato (OpenRouter non lo rimanda in caso di
  rifiuto); con PKCE un codice estraneo fallisce comunque allo scambio.

## Modelli

`GET https://openrouter.ai/api/v1/models` è pubblico (verificato: 475
modelli il 29/11/2026). Campi usati: `id`, `name`, `context_length`,
`pricing.prompt/completion` (dollari per token, solo per ordinare),
`supported_parameters` (`structured_outputs`, `response_format`),
`architecture.output_modalities`, `expiration_date`,
`top_provider.max_completion_tokens`.

**Consigliato** = il primo presente e adatto (testo, `response_format`,
contesto ≥ 64k, non in scadenza) tra `anthropic/claude-haiku-5.5`,
`google/gemini-3.1-flash-lite`, `openai/gpt-4.1-mini`,
`deepseek/deepseek-v4-flash`, `google/gemini-2.5-flash-lite`,
`openai/gpt-4o-mini`; se nessuno c'è, il più economico in output con
`structured_outputs` (esclusi gratuiti e `:batch`). La scelta
dell'utente va in `SettingsKeys.aiModelId` (`null` = Consigliato).

Fixture `test/features/ai/fixtures/models.json`: 8 voci reali tagliate
dalla risposta del 29/11/2026.

## Idee di mazzo

- **Privacy.** All'IA va solo il riepilogo `quantità nome` delle carte
  possedute (escluse le vendute), raggruppate per nome oracle; nessun
  set, lingua, condizione, prezzo, posizione, stato o nome utente (test
  dedicato). Massimo 3000 righe distinte (le più numerose).
- **Richiesta.** `POST /api/v1/chat/completions` con istruzioni in
  inglese e testi per l'utente (tema, suggerimento) in italiano. Se il
  modello ha `structured_outputs`: `response_format: {type: json_schema,
  strict: true}` più `provider.require_parameters: true`; se ha solo
  `response_format`: `json_object`; altrimenti solo prompt. Con 400/404
  (schema non supportato / nessun provider adatto) si riprova senza
  `response_format`. `max_tokens` = min(12000, limite del provider).
- **Parsing tollerante.** Blocchi ```json, prosa prima/dopo, virgole
  finali, lista al primo livello, chiavi alternative, carte come stringhe
  `"4x Nome (SET) 123"`. JSON assente o troncato → errore "formato non
  valido".
- **Validazione (mai numeri dell'IA).** Ogni nome passa da
  `CatalogRepository.resolveNames`; i match vengono accettati solo se il
  nome restituito coincide con quello chiesto a meno di refusi
  (`isNearMissName`: stessa `cardNameKey`, stessa forma normalizzata, o
  distanza di Levenshtein 0/1/2 secondo la lunghezza); i mancanti passano
  da `suggestNames` con la stessa regola. Scartati: nomi inventati, carte
  bandite/non legali nel formato, fuori dall'identità di colore del
  comandante; comandante non valido o non leggendario → idea scartata.
  Singleton in Commander (max 4 copie altrove), terre base escluse. Se
  l'idea supera la dimensione del formato si taglia dal fondo; se manca
  poco (almeno metà delle carte valide) si completa con terre base dei
  colori del mazzo; sotto la metà l'idea è scartata.
- **Calcolo locale.** `DeckCompletionService.completionFor` →
  possedute, "negli annunci" (`toSell`), mancanti e costo per marketplace
  (WP-D/F). Nota: "Hai già N carte." + "K sono negli annunci: conviene
  tenerle." se K > 0, altrimenti il suggerimento dell'IA. Filtro "Fino a
  30 €" sul costo calcolato; ordinamento per carte possedute.
- **Cache.** `ai_deck_ideas`: una riga per idea (id idea = id riga),
  stessa `created_at` per una risposta, chiave = JSON della richiesta
  (domanda normalizzata). La schermata usa la cache per filtri già visti
  (al massimo 7 giorni) ricalcolando possesso e costo; "Chiedi…" e "Nuove
  idee" interrogano sempre l'IA. Si tengono al massimo 60 righe.

## Errori

| Caso | Messaggio |
|---|---|
| 401 (chiave revocata) | la chiave viene cancellata, la UI torna a "Collega OpenRouter" |
| 402 | "Il credito OpenRouter è esaurito…" |
| 429 | "Troppe richieste a OpenRouter…" |
| timeout (connessione 15 s, risposta 150 s) | "OpenRouter non ha risposto in tempo…" |
| rete | "Non riesco a raggiungere OpenRouter…" |
| 404 / nessun provider | "Il modello scelto non è disponibile…" |
| 5xx | "OpenRouter ha un problema temporaneo…" |
| JSON non valido / troncato | "L'IA ha risposto in un formato non valido…" |
| OAuth annullato | nessun messaggio |

## Limiti noti

- Flusso OAuth non provato su un dispositivo reale (vedi tabella).
- Il fuzzy dei nomi dipende da `CatalogRepository` (WP-A); con il
  catalogo vero offline i nomi non in cache possono risultare
  "sconosciuti" e venire scartati.
- Le carte che ammettono più copie in Commander (es. Relentless Rats)
  vengono ridotte a 1: il catalogo non espone il testo oracle.
