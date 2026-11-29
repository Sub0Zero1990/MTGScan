# [Epic] MTG Scanner – app Flutter v1

App Flutter per gestire una collezione di Magic: The Gathering: scansione delle carte, inventario, prezzi, annunci su CardTrader e Cardmarket, mazzi e idee di mazzo con IA. Il riferimento è il mockup `MTG_Scanner.pdf`, 11 schermate con UI in italiano.

## Decisioni prese con il product owner
| Tema | Decisione |
|---|---|
| Piattaforme | Si parte da Android. Il codice resta predisposto per iOS, che arriva in seguito con una CI macOS. |
| Backend | Nessuno. I dati stanno sul telefono in SQLite (Drift). I token sono cifrati sul dispositivo. Il backup è un export/import di file JSON. |
| CardTrader | API v2 con il token personale. Gli annunci sono reali, con anteprima prima della pubblicazione (dry-run). Gli ordini vengono letti periodicamente (polling) per registrare le vendite. |
| Cardmarket | Le API sono chiuse alle nuove app, quindi solo export di un file CSV per lo stock. Le vendite si segnano a mano. |
| Lotto (scanner) | Bulk veloce: scansione continua senza conferma carta per carta, tutto confluisce nel lotto bulk. |
| Riconoscimento | OCR on-device con ML Kit, che legge la riga in basso (collector number, set, lingua) e il titolo. La ricerca della stampa usa Scryfall. Solo lingue in alfabeto latino. |
| Catalogo | Scryfall interrogato al bisogno, con cache locale. L'indice dei nomi viene da `catalog/card-names`. |
| Prezzi | Scryfall (`prices.eur`, cioè il trend Cardmarket) più il price guide JSON pubblico di Cardmarket (low, trend, avg) e i prezzi del marketplace CardTrader. Commissioni e moltiplicatori per condizione sono configurabili. Gli importi sono interi in centesimi. |
| Mazzi | L'import principale è la lista testuale. Il link Moxfield è best-effort, senza garanzia di funzionare. Il bracket Commander è calcolato e mostrato come "stimato". |
| IA | OpenRouter con OAuth PKCE. La chiave è cifrata con `flutter_secure_storage`. All'IA si inviano solo nomi e quantità delle carte. |
| Condizioni | Scala MT, NM, EX, GD, LP, PL, PO, con mappatura verso le condizioni di CardTrader. |

## Stack
- Gestione dello stato: Riverpod.
- Navigazione: `go_router` con `StatefulShellRoute`, 5 tab più il pulsante Scan centrale.
- Persistenza e rete: Drift, `dio`, `freezed`/`json_serializable`, `flutter_secure_storage`.
- Localizzazione: file ARB, solo in italiano.

## Processo
Ogni work package ha una propria issue e passa da tre passi:
1. Un agente sviluppatore implementa il pacchetto e scrive i test.
2. Un agente revisore indipendente rivede il codice, esegue i test e ne aggiunge altri.
3. Il lavoro viene integrato sul branch `claude/youthful-dirac-w6jcg7`.

## Work package
- WP0 Fondamenta e contratti, da completare per primo.
- WP-A Catalogo Scryfall
- WP-B Riconoscimento e scanner
- WP-C Inventario, Home e Inventario
- WP-D Prezzi e commissioni
- WP-E Marketplace e Annunci
- WP-F Mazzi
- WP-G IA e OpenRouter
- WP-H Integrazione, to-do della Home, build Android
