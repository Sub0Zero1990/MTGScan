import 'package:flutter/foundation.dart';

import '../../../core/contracts/contracts.dart';
import '../../../core/domain/domain.dart';

/// Dove vanno le carte scansionate (opzioni rapide dello scanner).
enum ScanDestination {
  /// "Da vendere" (`ItemStatus.toSell`).
  toSell,

  /// "Lotto bulk" (`ItemStatus.bulk`).
  bulk;

  /// Stato della riga nell'inventario quando la carta è aggiunta (o
  /// confermata).
  ItemStatus get status => switch (this) {
    ScanDestination.toSell => ItemStatus.toSell,
    ScanDestination.bulk => ItemStatus.bulk,
  };

  static ScanDestination? fromName(String? name) {
    for (final d in values) {
      if (d.name == name) return d;
    }
    return null;
  }
}

/// Opzioni rapide dello scanner, ricordate tra una sessione e l'altra.
@immutable
class ScannerOptions {
  const ScannerOptions({
    this.confirmCards = true,
    this.destination = ScanDestination.toSell,
  });

  /// Default: le carte si confermano, da vendere.
  static const ScannerOptions defaults = ScannerOptions();

  /// On: le carte riconosciute restano `pendingConfirm` (coda da rivedere
  /// in Conferma carta); off: vanno subito nell'inventario.
  final bool confirmCards;

  /// Stato delle carte aggiunte (o di default in Conferma carta).
  final ScanDestination destination;

  ScannerOptions copyWith({bool? confirmCards, ScanDestination? destination}) =>
      ScannerOptions(
        confirmCards: confirmCards ?? this.confirmCards,
        destination: destination ?? this.destination,
      );

  /// Conversione della vecchia modalità dello scanner (`ScanMode.name`):
  /// Singola e Raffica → conferma, da vendere; Lotto → bulk senza
  /// conferma. `null` per un valore sconosciuto.
  static ScannerOptions? fromLegacyMode(String? mode) => switch (mode) {
    'single' || 'burst' => const ScannerOptions(),
    'lot' => const ScannerOptions(
      confirmCards: false,
      destination: ScanDestination.bulk,
    ),
    _ => null,
  };

  @override
  bool operator ==(Object other) =>
      other is ScannerOptions &&
      other.confirmCards == confirmCards &&
      other.destination == destination;

  @override
  int get hashCode => Object.hash(confirmCards, destination);

  @override
  String toString() =>
      'ScannerOptions(confirm: $confirmCards, ${destination.name})';
}

/// Persistenza delle [ScannerOptions] nelle impostazioni chiave/valore.
///
/// Migrazione: se le nuove chiavi mancano e c'è la vecchia modalità
/// (`scanner.mode`, valore `ScanMode.name`: `single`/`burst`/`lot`), la
/// converte ([ScannerOptions.fromLegacyMode]), salva le nuove chiavi e
/// cancella la vecchia.
class ScannerOptionsStore {
  const ScannerOptionsStore(this._settings);

  final SettingsStore _settings;

  static const confirmCardsKey = 'scanner.confirmCards';
  static const destinationKey = 'scanner.destination';

  /// Vecchia modalità dello scanner (Singola/Raffica/Lotto).
  static const legacyModeKey = 'scanner.mode';

  /// Opzioni salvate (default se mancano o se le impostazioni non si
  /// leggono: lo scanner deve funzionare comunque).
  Future<ScannerOptions> load() async {
    try {
      final confirm = await _settings.getString(confirmCardsKey);
      final destination = ScanDestination.fromName(
        await _settings.getString(destinationKey),
      );
      if (confirm == null && destination == null) {
        final legacy = await _settings.getString(legacyModeKey);
        if (legacy != null) {
          final migrated =
              ScannerOptions.fromLegacyMode(legacy) ?? ScannerOptions.defaults;
          await save(migrated);
          await _settings.setString(legacyModeKey, null);
          return migrated;
        }
      }
      return ScannerOptions(
        confirmCards: confirm != 'false',
        destination: destination ?? ScanDestination.toSell,
      );
    } on Object catch (e) {
      debugPrint('ScannerOptionsStore: impostazioni non leggibili ($e)');
      return ScannerOptions.defaults;
    }
  }

  Future<void> save(ScannerOptions options) async {
    await _settings.setString(confirmCardsKey, '${options.confirmCards}');
    await _settings.setString(destinationKey, options.destination.name);
  }
}
