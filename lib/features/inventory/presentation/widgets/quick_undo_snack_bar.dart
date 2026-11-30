import 'dart:async';

import 'package:material_ui/material_ui.dart';

/// Quanto resta il messaggio con Annulla delle azioni rapide.
const quickUndoDuration = Duration(seconds: 6);

/// Messaggio breve delle azioni rapide, con "Annulla" se [onUndo] non è
/// `null`. Sostituisce il messaggio precedente.
///
/// [messenger] va preso **prima** dell'azione: l'Annulla funziona anche se
/// nel frattempo la schermata è cambiata (il messaggio segue la schermata
/// visibile) e una sola volta (il pulsante si disattiva al primo tocco; le
/// azioni rapide ignorano comunque un secondo Annulla). Un errore
/// dell'Annulla non arriva all'utente come eccezione.
///
/// Il messaggio sparisce da solo dopo [quickUndoDuration] (un `SnackBar`
/// con un'azione resterebbe altrimenti aperto per sempre, sopra tutte le
/// schermate, con un Annulla sempre più vecchio); con la navigazione
/// accessibile (TalkBack) resta finché non viene chiuso.
void showQuickUndoSnackBar(
  ScaffoldMessengerState messenger, {
  required String text,
  required String undoLabel,
  Future<Object?> Function()? onUndo,
}) {
  final accessible =
      MediaQuery.maybeAccessibleNavigationOf(messenger.context) ?? false;
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(text),
        duration: quickUndoDuration,
        persist: accessible,
        action: onUndo == null
            ? null
            : SnackBarAction(
                key: const ValueKey('quick-undo'),
                label: undoLabel,
                onPressed: () => unawaited(
                  onUndo().then<void>(
                    (_) {},
                    onError: (Object e) =>
                        debugPrint('Annulla non riuscito ($e)'),
                  ),
                ),
              ),
      ),
    );
}
