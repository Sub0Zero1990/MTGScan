import 'dart:math' as math;

import '../../../core/domain/domain.dart';
import '../../../core/utils/text.dart';

/// Lettura accettata dallo [ScanStabilizer].
class AcceptedReading {
  const AcceptedReading({
    required this.reading,
    required this.firstSeenAt,
    required this.frames,
  });

  /// Lettura fusa dei frame concordi.
  final OcrReading reading;

  /// Primo frame in cui la carta è stata vista (per misurare il tempo di
  /// riconoscimento).
  final DateTime firstSeenAt;

  /// Frame concordi che hanno portato all'accettazione.
  final int frames;
}

/// Stabilizza le letture OCR frame per frame, **per più carte insieme**.
///
/// Ogni carta vista è una *traccia*, riconosciuta dal contenuto (stesso set
/// + numero, oppure titolo simile; vedi [sameCard]), non dalla posizione:
///
/// - una traccia è **accettata** dopo [requiredAgreeingFrames] letture
///   concordi, o solo [strongAgreeingFrames] se ogni lettura ha titolo,
///   set e numero (lettura "forte": l'errore è molto improbabile). Un frame
///   in cui la carta non viene letta è tollerato ([missTolerance]) senza
///   azzerare il conteggio;
/// - dopo l'accettazione la carta resta **bloccata** finché non manca per
///   [releaseFrames] frame (tolta dall'inquadratura): una carta tenuta
///   ferma non viene aggiunta due volte, una seconda copia dopo averla tolta
///   e rimessa sì; la stessa carta non viene riaccettata prima di
///   [cooldown] dall'accettazione precedente (sfarfallio dell'OCR). Il
///   cooldown vale per carta: carte diverse non si aspettano a vicenda;
/// - una lettura sbagliata di una carta bloccata che resta inquadrata
///   (numero letto male, titolo molto rumoroso: stesso set e titolo simile)
///   la tiene bloccata invece di diventare una carta nuova, per al più
///   [maxLookalikeFrames] frame di fila senza la lettura giusta;
/// - una lettura compatibile con più tracce (solo il titolo, con stampe
///   diverse dello stesso nome inquadrate) tiene viva una di quelle non
///   lette nel frame, senza contare come conferma;
/// - **due copie della stessa carta** inquadrate insieme (due letture
///   concordi nello stesso frame) sono due accettazioni; se una copia si
///   aggiunge mentre l'altra resta inquadrata viene accettata dopo
///   [requiredAgreeingFrames] frame con una copia in più; una copia tolta
///   per [releaseFrames] frame abbassa il conteggio;
/// - [addFrame] accetta una "vista" (la rotazione provata sul frame): un
///   frame conta come assenza solo per le carte già lette in quella vista,
///   così provare un'altra rotazione non sblocca le carte trovate.
///
/// La lettura accettata fonde i frame concordi (il valore più frequente per
/// ogni campo), così un titolo letto in un frame e il numero letto in un
/// altro si completano.
///
/// Puro Dart, senza timer: il tempo arriva dal chiamante.
class ScanStabilizer {
  ScanStabilizer({
    this.requiredAgreeingFrames = 3,
    this.strongAgreeingFrames = 2,
    this.releaseFrames = 3,
    this.missTolerance = 1,
    this.cooldown = const Duration(milliseconds: 1200),
    this.maxLookalikeFrames = 8,
  }) : assert(requiredAgreeingFrames >= 1),
       assert(strongAgreeingFrames >= 1),
       assert(releaseFrames >= 1),
       assert(missTolerance >= 0);

  final int requiredAgreeingFrames;
  final int strongAgreeingFrames;
  final int releaseFrames;
  final int missTolerance;
  final Duration cooldown;

  /// Frame di fila in cui una lettura simile ma discorde (stesso set,
  /// titolo simile) tiene viva una carta bloccata non letta.
  final int maxLookalikeFrames;

  final List<_Track> _tracks = [];

  /// Ultime accettazioni per carta, per il [cooldown].
  final List<(OcrReading, DateTime)> _recent = [];
  List<OcrReading> _lastBatch = const [];
  _Track? _lastLocked;

  /// Ultima carta accettata ancora bloccata (per i test/debug).
  OcrReading? get locked {
    final t = _lastLocked;
    if (t == null || !_tracks.contains(t) || t.accepted.isEmpty) return null;
    return t.accepted.last;
  }

  /// Ci sono carte viste ma non ancora accettate.
  bool get hasPending => _tracks.any((t) => !t.isLocked);

  /// Carte bloccate (una per copia accettata).
  List<OcrReading> get lockedCards => [for (final t in _tracks) ...t.accepted];

  /// Una sola carta per frame (compatibilità): restituisce la lettura
  /// accettata o `null`.
  OcrReading? add(OcrReading reading, DateTime at) {
    final accepted = addFrame([reading], at);
    return accepted.isEmpty ? null : accepted.first.reading;
  }

  /// Aggiunge le letture di un frame (una per carta trovata) e restituisce
  /// quelle accettate in questo frame (eventualmente più d'una).
  List<AcceptedReading> addFrame(
    List<OcrReading> readings,
    DateTime at, {
    int view = 0,
  }) {
    _recent.removeWhere((e) => at.difference(e.$2) >= cooldown);
    final observed = <_Track, List<OcrReading>>{};
    final unmatched = <OcrReading>[];

    // 1. Letture sicuramente di una traccia esistente.
    final ambiguous = <(OcrReading, List<_Track>)>[];
    for (final r in readings) {
      if (isEmptyReading(r)) continue;
      final candidates = [
        for (final t in _tracks)
          if (t.relation(r) == true) t,
      ];
      if (candidates.isEmpty) {
        unmatched.add(r);
      } else if (candidates.length == 1) {
        (observed[candidates.single] ??= []).add(r);
      } else {
        ambiguous.add((r, candidates));
      }
    }

    // 1a. Letture di più tracce insieme (solo il titolo, con stampe diverse
    //     dello stesso nome inquadrate): tengono viva una di quelle non
    //     lette in questo frame, senza contare come conferma (non si sa
    //     quale stampa sia); se sono state lette tutte è una copia in più.
    final kept = <_Track>{};
    for (final (r, candidates) in ambiguous) {
      _Track? best;
      for (final t in candidates) {
        if (observed.containsKey(t) || kept.contains(t)) continue;
        if (best == null || t.score > best.score) best = t;
      }
      if (best != null) {
        kept.add(best);
        continue;
      }
      for (final t in candidates) {
        if (best == null || t.score > best.score) best = t;
      }
      (observed[best!] ??= []).add(r);
    }

    // 1b. Lettura sbagliata di una carta bloccata ancora inquadrata (numero
    //     letto male, titolo molto rumoroso): se la carta non è stata letta
    //     in questo frame la lettura simile la tiene viva invece di
    //     diventare un doppione. Al più per [maxLookalikeFrames] frame di
    //     fila: una carta diversa con un nome simile messa al suo posto
    //     viene accettata poco dopo.
    final lookalike = <_Track>{};
    unmatched.removeWhere((r) {
      for (final t in _tracks) {
        if (!t.isLocked ||
            observed.containsKey(t) ||
            kept.contains(t) ||
            t.lookalikeFrames >= maxLookalikeFrames ||
            !_looksLike(t.accepted.first, r)) {
          continue;
        }
        kept.add(t);
        lookalike.add(t);
        return true;
      }
      return false;
    });

    // 2. Letture non confrontabili (solo titolo contro solo set+numero):
    //    tengono viva l'unica traccia compatibile non ancora vista, senza
    //    contare come conferma; altrimenti sono una carta nuova.
    final created = <_Track>[];
    for (final r in unmatched) {
      final compatible = [
        for (final t in _tracks)
          if (!observed.containsKey(t) &&
              !kept.contains(t) &&
              t.relation(r) == null)
            t,
      ];
      if (compatible.length == 1) {
        kept.add(compatible.single);
        continue;
      }
      // Seconda copia di una carta nuova nello stesso frame.
      final same = created
          .where((t) => sameCard(observed[t]!.first, r) == true)
          .firstOrNull;
      if (same != null) {
        (observed[same] ??= []).add(r);
        continue;
      }
      final t = _Track(firstSeenAt: at)..views.add(view);
      created.add(t);
      _tracks.add(t);
      (observed[t] ??= []).add(r);
    }

    // 3. Aggiorna le tracce.
    final accepted = <AcceptedReading>[];
    for (final t in [..._tracks]) {
      final seen = observed[t];
      if (seen != null) {
        t
          ..views.add(view)
          ..misses = 0
          ..lookalikeFrames = 0;
        accepted.addAll(_observe(t, seen, at));
      } else if (kept.contains(t)) {
        t.misses = 0;
        if (lookalike.contains(t)) t.lookalikeFrames++;
      } else if (t.views.contains(view)) {
        t.misses++;
        if (t.isLocked) {
          if (t.misses >= releaseFrames) _tracks.remove(t);
        } else if (t.misses > missTolerance) {
          _tracks.remove(t);
        }
      }
    }
    if (accepted.isNotEmpty) {
      _lastBatch = [for (final a in accepted) a.reading];
    }
    return accepted;
  }

  List<AcceptedReading> _observe(_Track t, List<OcrReading> seen, DateTime at) {
    final count = seen.length;
    t.observations.addAll(seen);
    if (t.observations.length > 8) {
      t.observations.removeRange(0, t.observations.length - 8);
    }
    t.counts.add(count);
    if (t.counts.length > 8) t.counts.removeAt(0);

    if (!t.isLocked) {
      t.hits++;
      if (seen.every(_isStrong)) {
        t.strongHits++;
      } else {
        t.strongHits = 0;
      }
      final ready =
          t.hits >= requiredAgreeingFrames ||
          t.strongHits >= strongAgreeingFrames;
      if (!ready) return const [];
      final reading = merge(t.observations);
      if (_inCooldown(reading)) return const [];
      // Tante copie quante ne sono state lette in tutti gli ultimi frame.
      final window = math.min(t.counts.length, t.hits);
      final copies = t.counts
          .sublist(t.counts.length - window)
          .reduce(math.min);
      return [for (var i = 0; i < copies; i++) _accept(t, reading, at)];
    }

    // Carta bloccata: copie in più o in meno.
    if (count > t.accepted.length) {
      t.under = 0;
      t.over++;
      if (t.over >= requiredAgreeingFrames) {
        t.over = 0;
        return [_accept(t, merge(t.observations), at)];
      }
    } else if (count < t.accepted.length) {
      t.over = 0;
      t.under++;
      if (t.under >= releaseFrames) {
        t.under = 0;
        t.accepted.removeRange(count, t.accepted.length);
      }
    } else {
      t
        ..over = 0
        ..under = 0;
    }
    return const [];
  }

  AcceptedReading _accept(_Track t, OcrReading reading, DateTime at) {
    // Ogni copia è un oggetto distinto (per [release]).
    final copy = reading.copyWith();
    t.accepted.add(copy);
    _lastLocked = t;
    _recent.add((copy, at));
    return AcceptedReading(
      reading: copy,
      firstSeenAt: t.firstSeenAt,
      frames: t.hits,
    );
  }

  bool _inCooldown(OcrReading r) =>
      _recent.any((e) => sameCard(e.$1, r) == true);

  /// Riavvio della fotocamera (ritorno dal background o da un'altra
  /// schermata): dimentica le carte non ancora accettate ma **non** quelle
  /// bloccate, così una carta rimasta inquadrata non viene aggiunta una
  /// seconda volta.
  void restart() {
    _tracks.removeWhere((t) => !t.isLocked);
    for (final t in _tracks) {
      t
        ..misses = 0
        ..over = 0
        ..under = 0;
    }
  }

  /// Annulla un'accettazione (carta accettata ma poi non consegnata dal
  /// chiamante): se è ancora inquadrata verrà accettata di nuovo. Senza
  /// argomento annulla tutte quelle dell'ultimo frame che ne ha avute.
  void release([OcrReading? accepted]) {
    final targets = accepted == null ? _lastBatch : [accepted];
    for (final a in targets) {
      _recent.removeWhere((e) => identical(e.$1, a));
      for (final t in [..._tracks]) {
        if (t.accepted.remove(a)) {
          if (t.accepted.isEmpty) _tracks.remove(t);
          break;
        }
      }
    }
    if (accepted == null) _lastBatch = const [];
  }

  /// Dimentica tutto, anche le carte bloccate e il cooldown.
  void reset() {
    _tracks.clear();
    _recent.clear();
    _lastBatch = const [];
    _lastLocked = null;
  }

  // ------------------------------------------------------------- Confronti

  static bool isEmptyReading(OcrReading r) =>
      (r.title == null || r.title!.trim().isEmpty) &&
      (r.setCode == null || r.collectorNumber == null);

  /// Titolo, set e numero tutti letti.
  static bool _isStrong(OcrReading r) =>
      _collectorKey(r) != null && _titleKey(r) != null;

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

  /// [r] potrebbe essere una lettura sbagliata di [a]: titoli simili a meno
  /// di un terzo dei caratteri e nessun set diverso.
  static bool _looksLike(OcrReading a, OcrReading r) {
    final ta = _titleKey(a);
    final tr = _titleKey(r);
    if (ta == null || tr == null) return false;
    final sa = a.setCode?.toLowerCase();
    final sr = r.setCode?.toLowerCase();
    if (sa != null && sr != null && sa != sr) return false;
    final longest = math.max(ta.length, tr.length);
    return levenshtein(ta, tr) <= math.max(2, longest ~/ 3);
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

/// Una carta seguita frame per frame.
class _Track {
  _Track({required this.firstSeenAt});

  final DateTime firstSeenAt;

  /// Letture concordi recenti (per la fusione e i confronti).
  final List<OcrReading> observations = [];

  /// Copie lette negli ultimi frame in cui la carta è stata vista.
  final List<int> counts = [];

  /// Viste (rotazioni) in cui la carta è stata letta.
  final Set<int> views = {};

  /// Letture accettate (una per copia); vuota = non ancora accettata.
  final List<OcrReading> accepted = [];

  int hits = 0;
  int strongHits = 0;
  int misses = 0;
  int over = 0;
  int under = 0;

  /// Frame di fila tenuta viva solo da letture simili ma discordi.
  int lookalikeFrames = 0;

  bool get isLocked => accepted.isNotEmpty;

  /// Preferenza tra tracce compatibili con la stessa lettura.
  int get score => (isLocked ? 1000 : 0) + hits;

  /// `false` se una lettura recente (o quella accettata) è di un'altra
  /// carta, `true` se almeno una è sicuramente la stessa, `null` se nessuna
  /// è confrontabile.
  bool? relation(OcrReading r) {
    bool? result;
    for (final o in [...accepted.take(1), ...observations]) {
      final same = ScanStabilizer.sameCard(o, r);
      if (same == false) return false;
      if (same == true) result = true;
    }
    return result;
  }
}
