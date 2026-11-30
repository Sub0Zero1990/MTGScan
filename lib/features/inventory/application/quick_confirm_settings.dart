import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/contracts/contracts.dart';
import '../../../core/di/providers.dart';
import '../../../core/domain/domain.dart';

/// Comportamento predefinito della **conferma rapida**: lo stato che
/// ricevono le carte "Da confermare" con lo swipe a destra (Inventario e
/// lista delle carte scansionate) e con "Conferma tutte" dello scanner. È
/// anche la scelta iniziale di "Cosa ne fai" in Conferma carta.
///
/// Solo "Da vendere" (default) o "Da tenere": "In mazzo" e "Lotto bulk"
/// non sono scelte rapide (si scelgono in Conferma carta o nel dettaglio).
class QuickConfirmSettings {
  const QuickConfirmSettings(this._store);

  final SettingsStore _store;

  /// Chiave in `SettingsStore`, valore `ItemStatus.name`.
  static const key = 'inventory.quickConfirmStatus';

  static const defaultStatus = ItemStatus.toSell;

  /// Le scelte possibili, nell'ordine dell'interfaccia.
  static const options = [ItemStatus.toSell, ItemStatus.toKeep];

  /// Valore salvato → stato (default per valori mancanti o sconosciuti).
  static ItemStatus parse(String? value) {
    for (final s in options) {
      if (s.name == value) return s;
    }
    return defaultStatus;
  }

  /// Stato salvato (default anche se le impostazioni non si leggono: la
  /// conferma rapida deve funzionare comunque).
  Future<ItemStatus> load() async {
    try {
      return parse(await _store.getString(key));
    } on Object catch (e) {
      debugPrint('QuickConfirmSettings: impostazione non leggibile ($e)');
      return defaultStatus;
    }
  }

  /// Emette subito il valore corrente e poi a ogni cambio.
  Stream<ItemStatus> watch() => _store.watchString(key).map(parse).distinct();

  /// Solo [options]; un altro stato viene rifiutato con [ArgumentError].
  Future<void> save(ItemStatus status) {
    if (!options.contains(status)) {
      throw ArgumentError.value(status, 'status', 'non è una scelta rapida');
    }
    return _store.setString(key, status.name);
  }
}

final quickConfirmSettingsProvider = Provider<QuickConfirmSettings>(
  (ref) => QuickConfirmSettings(ref.watch(settingsStoreProvider)),
);

/// Stato della conferma rapida, reattivo (etichette dello swipe,
/// Impostazioni, "Conferma tutte").
final quickConfirmStatusProvider = StreamProvider.autoDispose<ItemStatus>(
  (ref) => ref.watch(quickConfirmSettingsProvider).watch(),
);

/// Stato della conferma rapida al momento di un'azione (swipe, "Conferma
/// tutte"): quello già arrivato da [quickConfirmStatusProvider] o, se lo
/// stream non ha ancora emesso (lista appena aperta), quello salvato. Mai
/// il default al posto di una scelta diversa salvata.
Future<ItemStatus> resolveQuickConfirmStatus(WidgetRef ref) async =>
    ref.read(quickConfirmStatusProvider).value ??
    await ref.read(quickConfirmSettingsProvider).load();
