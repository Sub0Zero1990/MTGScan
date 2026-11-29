import '../../../core/domain/domain.dart';
import '../../../core/utils/text.dart';

/// Stabilizza le letture OCR frame per frame:
///
/// - una carta è **accettata** dopo [requiredAgreeingFrames] letture
///   consecutive concordi (stesso set + numero, oppure titolo simile);
/// - dopo un'accettazione la stessa carta resta **bloccata** finché non c'è
///   un **cambio di frame**: [releaseFrames] frame vuoti o di un'altra carta
///   (così una carta tenuta ferma non viene aggiunta due volte, mentre una
///   seconda copia dopo averla tolta e rimessa sì);
/// - tra due accettazioni passa almeno [cooldown].
///
/// La lettura accettata fonde i frame concordi (il valore più frequente per
/// ogni campo), così un titolo letto in un frame e il numero letto in un
/// altro si completano.
///
/// Puro Dart, senza timer: il tempo arriva dal chiamante ([add]).
class ScanStabilizer {
  ScanStabilizer({
    this.requiredAgreeingFrames = 3,
    this.releaseFrames = 3,
    this.cooldown = const Duration(milliseconds: 1200),
  }) : assert(requiredAgreeingFrames >= 1),
       assert(releaseFrames >= 1);

  final int requiredAgreeingFrames;
  final int releaseFrames;
  final Duration cooldown;

  final List<OcrReading> _streak = [];
  OcrReading? _locked;
  int _changeFrames = 0;
  DateTime? _lastAcceptedAt;

  /// Carta bloccata in attesa di un cambio di frame (per i test/debug).
  OcrReading? get locked => _locked;

  /// Aggiunge la lettura di un frame; restituisce la lettura accettata
  /// (fusa) quando la carta è stabile, altrimenti `null`.
  OcrReading? add(OcrReading reading, DateTime at) {
    if (isEmptyReading(reading)) {
      _streak.clear();
      _registerChange();
      return null;
    }

    final locked = _locked;
    if (locked != null) {
      final same = sameCard(locked, reading);
      if (same != false) {
        // La carta bloccata è ancora inquadrata (o non si può escludere).
        _changeFrames = 0;
        _streak.clear();
        return null;
      }
      _registerChange();
    }

    // Tutta la sequenza deve concordare (non solo l'ultimo frame), così la
    // fusione non mescola i campi di due carte.
    if (_streak.isNotEmpty &&
        (sameCard(_streak.last, reading) != true ||
            _streak.any((r) => sameCard(r, reading) == false))) {
      _streak.clear();
    }
    _streak.add(reading);
    if (_streak.length < requiredAgreeingFrames) return null;

    final last = _lastAcceptedAt;
    if (last != null && at.difference(last) < cooldown) return null;

    final accepted = merge(_streak);
    _streak.clear();
    _locked = accepted;
    _changeFrames = 0;
    _lastAcceptedAt = at;
    return accepted;
  }

  /// Riavvio della fotocamera (ritorno dal background o da un'altra
  /// schermata): dimentica i frame in corso ma **non** la carta bloccata,
  /// così la carta rimasta inquadrata non viene aggiunta una seconda volta.
  void restart() {
    _streak.clear();
    _changeFrames = 0;
  }

  /// Annulla l'ultima accettazione (carta accettata ma poi scartata dal
  /// chiamante): se è ancora inquadrata verrà accettata di nuovo.
  void release() {
    _locked = null;
    _changeFrames = 0;
    _lastAcceptedAt = null;
  }

  /// Dimentica tutto, anche la carta bloccata e il cooldown.
  void reset() {
    _streak.clear();
    _locked = null;
    _changeFrames = 0;
    _lastAcceptedAt = null;
  }

  void _registerChange() {
    if (_locked == null) return;
    _changeFrames++;
    if (_changeFrames >= releaseFrames) {
      _locked = null;
      _changeFrames = 0;
    }
  }

  // ------------------------------------------------------------- Confronti

  static bool isEmptyReading(OcrReading r) =>
      (r.title == null || r.title!.trim().isEmpty) &&
      (r.setCode == null || r.collectorNumber == null);

  static String? _collectorKey(OcrReading r) =>
      r.setCode == null || r.collectorNumber == null
      ? null
      : '${r.setCode!.toLowerCase()}|${r.collectorNumber}';

  static String? _titleKey(OcrReading r) {
    final t = r.title;
    if (t == null) return null;
    final k = normalizeCardName(t);
    return k.isEmpty ? null : k;
  }

  /// `true` stessa carta, `false` carta diversa, `null` non confrontabile
  /// (es. una lettura ha solo il titolo e l'altra solo set + numero).
  static bool? sameCard(OcrReading a, OcrReading b) {
    final ca = _collectorKey(a);
    final cb = _collectorKey(b);
    if (ca != null && cb != null) return ca == cb;
    final ta = _titleKey(a);
    final tb = _titleKey(b);
    if (ta != null && tb != null) return titlesSimilar(ta, tb);
    return null;
  }

  /// Titoli normalizzati uguali a meno di pochi errori OCR.
  static bool titlesSimilar(String a, String b) {
    if (a == b) return true;
    final longest = a.length > b.length ? a.length : b.length;
    final tolerance = longest <= 6 ? 1 : (longest / 6).floor();
    return levenshtein(a, b) <= tolerance;
  }

  static int levenshtein(String a, String b) {
    if (a == b) return 0;
    if (a.isEmpty) return b.length;
    if (b.isEmpty) return a.length;
    var prev = List<int>.generate(b.length + 1, (i) => i);
    for (var i = 1; i <= a.length; i++) {
      final cur = List<int>.filled(b.length + 1, 0)..[0] = i;
      for (var j = 1; j <= b.length; j++) {
        final cost = a[i - 1] == b[j - 1] ? 0 : 1;
        final del = prev[j] + 1;
        final ins = cur[j - 1] + 1;
        final sub = prev[j - 1] + cost;
        cur[j] = del < ins ? (del < sub ? del : sub) : (ins < sub ? ins : sub);
      }
      prev = cur;
    }
    return prev[b.length];
  }

  /// Fonde più letture: per ogni campo il valore più frequente (a parità,
  /// il più recente); foil se la maggioranza lo indica.
  static OcrReading merge(List<OcrReading> readings) {
    T? mostCommon<T>(Iterable<T?> values) {
      final counts = <T, int>{};
      T? best;
      var bestCount = 0;
      for (final v in values) {
        if (v == null) continue;
        final c = (counts[v] ?? 0) + 1;
        counts[v] = c;
        if (c >= bestCount) {
          best = v;
          bestCount = c;
        }
      }
      return best;
    }

    final collectors = readings
        .where((r) => _collectorKey(r) != null)
        .map((r) => (r.setCode!.toLowerCase(), r.collectorNumber!));
    final collector = mostCommon(collectors);
    final foilVotes = readings.where((r) => r.foilHint).length;
    final withSet = readings.where((r) => r.setCode != null);
    return OcrReading(
      title: mostCommon(readings.map((r) => r.title)),
      setCode: collector?.$1 ?? mostCommon(withSet.map((r) => r.setCode)),
      collectorNumber:
          collector?.$2 ?? mostCommon(readings.map((r) => r.collectorNumber)),
      language: mostCommon(readings.map((r) => r.language)),
      foilHint: withSet.isNotEmpty && foilVotes * 2 > withSet.length,
      rawText: readings.last.rawText,
    );
  }
}
