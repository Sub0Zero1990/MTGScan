import '../../../core/contracts/contracts.dart';
import '../../../core/domain/domain.dart';
import '../../../core/utils/text.dart';

/// Risolve i nomi delle liste in stampe tramite il catalogo, con una cache
/// in memoria (chiave [cardNameKey]). Bracket e legalità dipendono dalla
/// carta (oracle), non dalla stampa: basta una stampa qualsiasi.
class DeckPrintResolver {
  DeckPrintResolver(this.catalog);

  final CatalogRepository catalog;
  final Map<String, CardPrint> _cache = {};

  /// Stampe per chiave [cardNameKey]; i nomi non trovati sono assenti.
  Future<Map<String, CardPrint>> resolve(List<DeckEntryDraft> entries) async {
    final missing = <String, String>{};
    for (final e in entries) {
      final k = cardNameKey(e.cardName);
      if (!_cache.containsKey(k)) missing[k] = e.cardName;
    }
    if (missing.isNotEmpty) {
      final found = await catalog.resolveNames(missing.values);
      for (final MapEntry(key: k, value: name) in missing.entries) {
        final p = found[name];
        if (p != null) _cache[k] = p;
      }
    }
    final out = <String, CardPrint>{};
    for (final e in entries) {
      final k = cardNameKey(e.cardName);
      final p = _cache[k];
      if (p != null) out[k] = p;
    }
    return out;
  }
}
