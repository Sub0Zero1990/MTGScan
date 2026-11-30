import 'dart:async';
import 'dart:collection';

import '../../../core/contracts/contracts.dart';
import '../../../core/utils/text.dart';

/// Verifica dei titoli letti **senza la struttura di una carta** (prova
/// `CardEvidence.title`) sull'indice locale dei nomi
/// ([CatalogRepository.localCardName]): mai una ricerca su Scryfall.
///
/// [verified] è sincrono, per la pipeline dei frame: restituisce il nome
/// oracle già verificato, altrimenti `null` e avvia la verifica (al più
/// [maxInFlight] insieme), così il frame successivo la trova pronta. I
/// titoli sconosciuti vengono ricontrollati solo dopo [retryAfter]
/// (l'indice locale potrebbe non essere ancora pronto).
class LocalTitleVerifier {
  LocalTitleVerifier(
    this._catalog, {
    DateTime Function()? clock,
    this.retryAfter = const Duration(seconds: 2),
    this.maxInFlight = 4,
    this.cacheSize = 256,
  }) : _clock = clock ?? DateTime.now;

  final CatalogRepository _catalog;
  final DateTime Function() _clock;
  final Duration retryAfter;
  final int maxInFlight;
  final int cacheSize;

  /// Titolo normalizzato → nome oracle (`null`: nessun match sicuro, con
  /// l'ora del controllo).
  final LinkedHashMap<String, (String?, DateTime)> _results = LinkedHashMap();
  final Map<String, Future<String?>> _inFlight = {};

  /// Verifiche avviate sull'indice locale (diagnostica/test).
  int checks = 0;

  /// Nome oracle se [title] è già stato verificato, altrimenti `null` (e
  /// la verifica parte in background).
  String? verified(String title) {
    final key = normalizeCardName(title);
    if (key.isEmpty) return null;
    final hit = _results[key];
    if (hit != null) {
      if (hit.$1 != null || _clock().difference(hit.$2) < retryAfter) {
        return hit.$1;
      }
    }
    if (_inFlight.length < maxInFlight) unawaited(_check(key, title));
    return null;
  }

  /// Verifica (o risultato in cache) di [title].
  Future<String?> check(String title) {
    final key = normalizeCardName(title);
    if (key.isEmpty) return Future.value();
    final hit = _results[key];
    if (hit != null &&
        (hit.$1 != null || _clock().difference(hit.$2) < retryAfter)) {
      return Future.value(hit.$1);
    }
    return _check(key, title);
  }

  // Il callback di `whenComplete` non deve restituire il future stesso
  // (`_inFlight.remove` lo restituirebbe): `whenComplete` lo aspetterebbe
  // e la verifica non finirebbe mai.
  Future<String?> _check(String key, String title) => _inFlight[key] ??=
      () async {
        checks++;
        String? name;
        try {
          name = await _catalog.localCardName(title);
        } on Object {
          name = null;
        }
        _results
          ..remove(key)
          ..[key] = (name, _clock());
        while (_results.length > cacheSize) {
          _results.remove(_results.keys.first);
        }
        return name;
      }().whenComplete(() {
        _inFlight.remove(key);
      });
}
