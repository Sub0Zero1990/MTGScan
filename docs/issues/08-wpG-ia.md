# WP-G – Idee di mazzo con IA (OpenRouter)

**Dipende da:** WP0. Usa i fake per inventario e mazzi.

## Scope
- OAuth PKCE con OpenRouter tramite `flutter_web_auth_2`:
  - `code_verifier`/`code_challenge` S256;
  - callback;
  - scambio del codice su `/api/v1/auth/keys`;
  - chiave salvata in `SecureStore`;
  - disconnessione.
  - Va verificato se OpenRouter accetta uno schema custom per la callback.
- Lista dei modelli (`/api/v1/models`) con un modello "Consigliato" di default.
- `AiDeckAdvisor`:
  - prompt con il riepilogo della collezione (solo nomi e quantità);
  - richiesta di output JSON con schema;
  - validazione di ogni nome contro il catalogo;
  - possesso e costo per completare calcolati localmente, non dall'IA.
- Idee di mazzo (p. 10):
  - stato "OpenRouter collegato";
  - filtri Commander / Modern / Fino a 30 €;
  - card con il comandante, i colori e il tema;
  - una nota, per esempio "9 sono negli annunci: conviene tenerle";
  - progresso e costo per completare;
  - campo "Chiedi…".
- Collega OpenRouter (p. 11): i passaggi, la scelta del modello, il box sulla privacy, "Collega" e "Non ora".

## Criteri di accettazione
- Test di PKCE.
- Parsing e validazione dell'output dell'IA da fixture, compresi nomi inventati e JSON malformato.
- Widget test e golden test delle due schermate.
