import '../contracts/contracts.dart';
import '../domain/domain.dart';
import '../utils/text.dart';
import 'demo_data.dart';

/// Catalogo in memoria sui dati demo. Ricerca fuzzy semplificata
/// (WP-A implementa quella vera).
class FakeCatalogRepository implements CatalogRepository {
  FakeCatalogRepository({List<CardPrint>? prints})
    : _prints = prints ?? DemoData.prints;

  final List<CardPrint> _prints;

  Iterable<String> get _names => _prints.map((p) => p.oracleName).toSet();

  @override
  Future<CardPrint?> printById(String scryfallId) async {
    for (final p in _prints) {
      if (p.scryfallId == scryfallId) return p;
    }
    return null;
  }

  @override
  Future<List<CardPrint>> printsByIds(Iterable<String> scryfallIds) async {
    final ids = scryfallIds.toSet();
    return _prints.where((p) => ids.contains(p.scryfallId)).toList();
  }

  @override
  Future<CardPrint?> printBySetAndNumber(
    String setCode,
    String collectorNumber, {
    CardLanguage? language,
  }) async {
    for (final p in _prints) {
      if (p.setCode == setCode.toLowerCase() &&
          p.collectorNumber == collectorNumber &&
          (language == null || p.lang == language)) {
        return p;
      }
    }
    return null;
  }

  @override
  Future<List<CardPrint>> printsOfName(
    String name, {
    CardLanguage? language,
  }) async {
    final key = cardNameKey(name);
    return _prints
        .where(
          (p) =>
              (cardNameKey(p.oracleName) == key ||
                  (p.printedName != null &&
                      cardNameKey(p.printedName!) == key)) &&
              (language == null || p.lang == language),
        )
        .toList();
  }

  @override
  Future<List<String>> suggestNames(String query, {int limit = 10}) async {
    final q = normalizeCardName(query);
    if (q.isEmpty) return const [];
    final scored = <(String, int)>[];
    for (final p in _prints) {
      for (final candidate in {p.oracleName, ?p.printedName}) {
        final n = normalizeCardName(candidate);
        final score = n.contains(q) ? 0 : _distance(n, q);
        if (score <= (q.length / 3).ceil()) {
          scored.add((p.oracleName, score));
        }
      }
    }
    scored.sort((a, b) => a.$2.compareTo(b.$2));
    return scored.map((e) => e.$1).toSet().take(limit).toList();
  }

  /// Match "sicuro" semplificato: un solo nome (oracle o stampato) a
  /// distanza di edit ≤ 1 ogni 6 caratteri (almeno 1), più vicino di tutti
  /// gli altri. Nessuna rete, come quello vero.
  @override
  Future<String?> localCardName(String title) async {
    final q = normalizeCardName(title);
    if (q.length < 3) return null;
    final tolerance = q.length < 6 ? 1 : q.length ~/ 6;
    final best = <String, int>{};
    for (final p in _prints) {
      for (final candidate in {p.oracleName, ?p.printedName}) {
        final d = _distance(normalizeCardName(candidate), q);
        if (d > tolerance) continue;
        final current = best[p.oracleName];
        if (current == null || d < current) best[p.oracleName] = d;
      }
    }
    if (best.isEmpty) return null;
    final ranked = best.entries.toList()
      ..sort((a, b) => a.value.compareTo(b.value));
    if (ranked.length > 1 && ranked[1].value == ranked.first.value) {
      return null; // ambiguo
    }
    return ranked.first.key;
  }

  @override
  Future<CardPrint?> bestPrintForName(
    String name, {
    CardLanguage? language,
  }) async {
    final names = await suggestNames(name, limit: 1);
    if (names.isEmpty) return null;
    final prints = await printsOfName(names.first, language: language);
    return prints.isEmpty ? null : prints.first;
  }

  @override
  Future<Map<String, CardPrint>> resolveNames(Iterable<String> names) async {
    final out = <String, CardPrint>{};
    for (final n in names) {
      final prints = await printsOfName(n);
      if (prints.isNotEmpty) out[n] = prints.first;
    }
    return out;
  }

  @override
  Future<bool> isKnownCardName(String name) async =>
      _names.any((n) => cardNameKey(n) == cardNameKey(name));

  @override
  Future<List<MtgSet>> sets() async {
    final bySet = <String, MtgSet>{};
    for (final p in _prints) {
      bySet[p.setCode] = MtgSet(code: p.setCode, name: p.setName);
    }
    return bySet.values.toList();
  }

  @override
  Future<void> refreshNameIndex({bool force = false}) async {}

  /// Distanza di Levenshtein (versione semplice per il fake).
  static int _distance(String a, String b) {
    final prev = List<int>.generate(b.length + 1, (i) => i);
    for (var i = 1; i <= a.length; i++) {
      var diag = prev[0];
      prev[0] = i;
      for (var j = 1; j <= b.length; j++) {
        final temp = prev[j];
        prev[j] = [
          prev[j] + 1,
          prev[j - 1] + 1,
          diag + (a[i - 1] == b[j - 1] ? 0 : 1),
        ].reduce((x, y) => x < y ? x : y);
        diag = temp;
      }
    }
    return prev[b.length];
  }
}
