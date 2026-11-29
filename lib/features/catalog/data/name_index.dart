import 'dart:math' as math;

import '../../../core/domain/domain.dart';
import '../../../core/utils/text.dart';

/// Un nome indicizzato: oracle inglese ([isPrinted] `false`) o nome stampato
/// in un'altra lingua latina con il relativo nome oracle.
class NameIndexEntry {
  const NameIndexEntry({
    required this.name,
    required this.oracleName,
    this.lang = CardLanguage.en,
  });

  /// Voce per un nome oracle.
  const NameIndexEntry.oracle(this.name)
    : oracleName = name,
      lang = CardLanguage.en;

  final String name;
  final String oracleName;
  final CardLanguage lang;

  bool get isPrinted => name != oracleName || lang != CardLanguage.en;
}

/// Risultato di una ricerca nell'indice.
class NameMatch {
  const NameMatch({
    required this.oracleName,
    required this.matchedName,
    required this.lang,
    required this.score,
  });

  final String oracleName;

  /// Il nome effettivamente confrontato (oracle o stampato).
  final String matchedName;
  final CardLanguage lang;

  /// Somiglianza in `[0, 1]` (1 = identico dopo la normalizzazione).
  final double score;

  @override
  String toString() =>
      'NameMatch($oracleName ← $matchedName [${lang.code}] '
      '${score.toStringAsFixed(3)})';
}

/// Indice in memoria dei nomi carta per la ricerca fuzzy.
///
/// Pipeline:
/// 1. normalizzazione con [normalizeCardName] (minuscolo, accenti e
///    punteggiatura rimossi), per le carte a più facce si indicizza anche la
///    prima faccia (`Fire // Ice` → `fire`);
/// 2. candidati dal confronto di trigrammi (indice invertito), ordinati per
///    coefficiente di Dice;
/// 3. punteggio finale con la distanza di Damerau-Levenshtein (OSA) pesata:
///    le sostituzioni tipiche dell'OCR (`0/o`, `1/l`, `v/y`, `rn`…) costano
///    meno; bonus per prefisso (autocompletamento) e prefisso di parola.
class CardNameIndex {
  CardNameIndex([Iterable<NameIndexEntry> entries = const []]) {
    addAll(entries);
  }

  /// Soglia sotto cui un risultato non viene suggerito.
  static const double suggestThreshold = 0.5;

  /// Soglia per considerare un match "sicuro" (risoluzione automatica).
  static const double confidentThreshold = 0.8;

  /// Candidati valutati con la distanza di edit dopo il filtro a trigrammi.
  static const int _maxCandidates = 400;

  final List<NameIndexEntry> _entries = [];
  final Set<(String, CardLanguage)> _seen = {};

  final List<String> _keys = [];
  final List<int> _keyEntry = [];
  final List<int> _keyTrigrams = [];
  final Map<String, List<int>> _postings = {};

  /// `cardNameKey` → indice della voce (preferisce i nomi oracle).
  final Map<String, int> _exact = {};
  int _oracleCount = 0;

  int get length => _entries.length;
  bool get isEmpty => _entries.isEmpty;

  /// Numero di nomi oracle (inglesi) nell'indice.
  int get oracleCount => _oracleCount;

  void addAll(Iterable<NameIndexEntry> entries) => entries.forEach(add);

  void add(NameIndexEntry entry) {
    if (!_seen.add((entry.name, entry.lang))) return;
    final index = _entries.length;
    _entries.add(entry);
    if (!entry.isPrinted) _oracleCount++;

    final full = normalizeCardName(entry.name);
    _addKey(full, index);
    final faces = entry.name.indexOf('//');
    if (faces > 0) {
      final front = normalizeCardName(entry.name.substring(0, faces));
      if (front.isNotEmpty && front != full) _addKey(front, index);
    }

    final exactKey = cardNameKey(entry.name);
    final existing = _exact[exactKey];
    if (existing == null ||
        (_entries[existing].isPrinted && !entry.isPrinted)) {
      _exact[exactKey] = index;
    }
  }

  void _addKey(String key, int entry) {
    if (key.isEmpty) return;
    final keyIndex = _keys.length;
    _keys.add(key);
    _keyEntry.add(entry);
    final grams = _trigrams(key);
    _keyTrigrams.add(grams.length);
    for (final g in grams) {
      (_postings[g] ??= <int>[]).add(keyIndex);
    }
  }

  /// Nome oracle per un nome scritto esattamente (a meno di maiuscole,
  /// accenti, apostrofi e seconda faccia, vedi [cardNameKey]).
  /// Con [oracleOnly] ignora i nomi stampati.
  String? exactOracleName(String name, {bool oracleOnly = false}) {
    final i = _exact[cardNameKey(name)];
    if (i == null) return null;
    final entry = _entries[i];
    if (oracleOnly && entry.isPrinted) return null;
    return entry.oracleName;
  }

  /// Distacco minimo dal secondo nome perché un match sia "sicuro".
  static const double ambiguityMargin = 0.05;

  /// Match "sicuro" per la risoluzione automatica (import mazzi, IA, OCR),
  /// oppure `null`: un nome sbagliato risolto con sicurezza è peggio di
  /// nessun match.
  ///
  /// Rispetto a [search] il punteggio non premia l'autocompletamento
  /// (`Sol` non diventa `Soliton`, `Teferi` non diventa `Teferi's Imp`):
  /// conta la somiglianza del nome intero, oppure un prefisso lungo che copre
  /// buona parte del nome (titolo troncato dall'OCR). Se il secondo nome
  /// (con una prima faccia diversa) è entro [ambiguityMargin], il match è
  /// ambiguo e non viene restituito.
  NameMatch? best(String query, {double minScore = confidentThreshold}) {
    final results = search(
      query,
      limit: 5,
      minScore: minScore - ambiguityMargin,
      strict: true,
    );
    if (results.isEmpty) return null;
    final top = results.first;
    if (top.score < minScore) return null;
    if (top.score >= 1) return top;
    final topKey = cardNameKey(top.oracleName);
    for (final other in results.skip(1)) {
      if (cardNameKey(other.oracleName) == topKey) continue;
      if (top.score - other.score < ambiguityMargin) return null;
      break;
    }
    return top;
  }

  /// Nomi più simili a [query], uno per nome oracle, il migliore per primo.
  ///
  /// Con [strict] si usa il punteggio di [best] (senza bonus di
  /// autocompletamento).
  List<NameMatch> search(
    String query, {
    int limit = 10,
    double minScore = suggestThreshold,
    bool strict = false,
  }) {
    final q = normalizeCardName(query);
    if (q.isEmpty || _keys.isEmpty || limit <= 0) return const [];

    // 1. Candidati per trigrammi condivisi.
    final qGrams = _trigrams(q);
    final shared = <int, int>{};
    for (final g in qGrams) {
      final posting = _postings[g];
      if (posting == null) continue;
      for (final k in posting) {
        shared[k] = (shared[k] ?? 0) + 1;
      }
    }
    final exact = _exact[cardNameKey(query)];
    final candidates =
        shared.entries
            .map(
              (e) => (
                key: e.key,
                dice: 2 * e.value / (qGrams.length + _keyTrigrams[e.key]),
              ),
            )
            .toList()
          ..sort((a, b) => b.dice.compareTo(a.dice));

    // 2. Punteggio fine sui migliori candidati.
    final bestByOracle = <String, NameMatch>{};
    void consider(int entryIndex, double score) {
      if (score < minScore) return;
      final entry = _entries[entryIndex];
      final current = bestByOracle[entry.oracleName];
      final match = NameMatch(
        oracleName: entry.oracleName,
        matchedName: entry.name,
        lang: entry.lang,
        score: score,
      );
      if (current == null || _better(match, current)) {
        bestByOracle[entry.oracleName] = match;
      }
    }

    if (exact != null) consider(exact, 1);
    for (final c in candidates.take(_maxCandidates)) {
      final key = _keys[c.key];
      consider(
        _keyEntry[c.key],
        strict ? _strictScore(q, key, c.dice) : _score(q, key, c.dice),
      );
    }

    final results = bestByOracle.values.toList()..sort(_compare);
    return results.take(limit).toList();
  }

  static bool _better(NameMatch a, NameMatch b) => _compare(a, b) < 0;

  static int _compare(NameMatch a, NameMatch b) {
    final byScore = b.score.compareTo(a.score);
    if (byScore != 0) return byScore;
    // A parità: prima i nomi oracle, poi i più corti, poi alfabetico.
    final aPrinted = a.matchedName != a.oracleName ? 1 : 0;
    final bPrinted = b.matchedName != b.oracleName ? 1 : 0;
    if (aPrinted != bPrinted) return aPrinted - bPrinted;
    final byLength = a.oracleName.length.compareTo(b.oracleName.length);
    if (byLength != 0) return byLength;
    return a.oracleName.compareTo(b.oracleName);
  }

  /// Punteggio di somiglianza tra query e chiave normalizzate.
  static double _score(String q, String key, double dice) {
    if (q == key) return 1;
    var score = 0.0;

    // Autocompletamento: la chiave inizia con la query (o una sua parola).
    final ratio = q.length / key.length;
    if (key.startsWith(q)) {
      score = 0.9 + 0.08 * ratio;
    } else if (q.length >= 3 && key.contains(' $q')) {
      score = 0.85 + 0.08 * ratio;
    }

    // Nome intero con errori (OCR, refusi).
    final maxLen = math.max(q.length, key.length);
    final whole = 1 - weightedEditDistance(q, key) / maxLen;
    score = math.max(score, 0.8 * whole + 0.2 * dice);

    // Nome troncato con errori ("Rhystc Stu" → "rhystic study").
    if (q.length >= 4 && key.length > q.length) {
      final head = key.substring(0, q.length);
      final partial = 1 - weightedEditDistance(q, head) / q.length;
      score = math.max(score, 0.82 * partial * (0.9 + 0.1 * ratio));
    }
    return score.clamp(0, 0.999);
  }

  /// Punteggio per i match sicuri: nome intero con errori, oppure prefisso
  /// lungo (≥ 8 caratteri e ≥ 60% del nome) con pochi errori.
  static double _strictScore(String q, String key, double dice) {
    if (q == key) return 1;
    final maxLen = math.max(q.length, key.length);
    final whole = 1 - weightedEditDistance(q, key) / maxLen;
    var score = 0.8 * whole + 0.2 * dice;
    final ratio = q.length / key.length;
    if (q.length >= 8 && key.length > q.length && ratio >= 0.6) {
      final head = key.substring(0, q.length);
      final partial = 1 - weightedEditDistance(q, head) / q.length;
      // Gli errori pesano doppio sul prefisso: a parità di refusi vince il
      // nome intero ("Mountian" → Mountain, non Mountain Goat).
      score = math.max(score, partial * partial * (0.75 + 0.25 * ratio));
    }
    return score.clamp(0, 0.999);
  }

  static List<String> _trigrams(String key) {
    final padded = '  $key ';
    final out = <String>{};
    for (var i = 0; i + 3 <= padded.length; i++) {
      out.add(padded.substring(i, i + 3));
    }
    return out.toList();
  }

  /// Coppie di caratteri che l'OCR o la tastiera confondono spesso: la
  /// sostituzione costa [confusableCost] invece di 1.
  static const Set<String> _confusable = {
    '0o',
    '1l',
    '1i',
    'il',
    '5s',
    '8b',
    '6g',
    '2z',
    'vy',
    'uv',
    'ce',
    'hn',
    'mn',
    'ao',
    'eo',
    'ij',
    'gq',
  };

  static const double confusableCost = 0.5;

  static double _substitutionCost(String a, String b) {
    if (a == b) return 0;
    final pair = a.compareTo(b) < 0 ? '$a$b' : '$b$a';
    return _confusable.contains(pair) ? confusableCost : 1;
  }

  /// Distanza di Damerau-Levenshtein (optimal string alignment) con
  /// sostituzioni pesate (vedi [_confusable]).
  static double weightedEditDistance(String a, String b) {
    if (a == b) return 0;
    if (a.isEmpty) return b.length.toDouble();
    if (b.isEmpty) return a.length.toDouble();
    final m = b.length;
    var prevPrev = List<double>.filled(m + 1, 0);
    var prev = List<double>.generate(m + 1, (j) => j.toDouble());
    var cur = List<double>.filled(m + 1, 0);
    for (var i = 1; i <= a.length; i++) {
      cur[0] = i.toDouble();
      final ai = a[i - 1];
      for (var j = 1; j <= m; j++) {
        final bj = b[j - 1];
        var v = math.min(
          math.min(prev[j] + 1, cur[j - 1] + 1),
          prev[j - 1] + _substitutionCost(ai, bj),
        );
        if (i > 1 && j > 1 && ai == b[j - 2] && a[i - 2] == bj) {
          v = math.min(v, prevPrev[j - 2] + 1);
        }
        cur[j] = v;
      }
      final tmp = prevPrev;
      prevPrev = prev;
      prev = cur;
      cur = tmp;
    }
    return prev[m];
  }
}
