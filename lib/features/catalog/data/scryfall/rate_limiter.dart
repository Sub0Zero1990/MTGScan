import 'dart:async';

/// Tempo monotono (iniettabile nei test con un orologio finto).
typedef MonotonicClock = Duration Function();

/// Attesa (iniettabile nei test: l'orologio finto avanza invece di dormire).
typedef Sleeper = Future<void> Function(Duration duration);

/// Orologio e attese reali basati su [Stopwatch] / [Future.delayed].
class SystemTimeSource {
  SystemTimeSource() : _watch = Stopwatch()..start();

  final Stopwatch _watch;

  Duration now() => _watch.elapsed;

  Future<void> sleep(Duration d) =>
      d <= Duration.zero ? Future<void>.value() : Future<void>.delayed(d);
}

/// Token bucket con aritmetica intera (microsecondi di "credito").
///
/// Ogni gettone vale [interval]; il secchio contiene al massimo [capacity]
/// gettoni. Con `capacity: 1` le richieste sono distanziate di almeno
/// [interval] (10/s → 100 ms): è l'unico modo per garantire "≤ N richieste in
/// qualunque finestra di un secondo" (con capacità N si potrebbero fare N
/// richieste a raffica più N ricaricate nello stesso secondo).
///
/// Le richieste sono servite in ordine FIFO.
class TokenBucket {
  TokenBucket({
    required this.interval,
    this.capacity = 1,
    required MonotonicClock now,
    required this.sleep,
  }) : assert(capacity >= 1),
       _now = now,
       _creditUs = interval.inMicroseconds * capacity,
       _lastUs = now().inMicroseconds;

  /// Tempo di ricarica di un gettone (100 ms = 10 richieste/s).
  final Duration interval;
  final int capacity;
  final MonotonicClock _now;

  /// Attesa usata quando mancano gettoni.
  final Sleeper sleep;

  int _creditUs;
  int _lastUs;
  int _blockedUntilUs = 0;
  Future<void> _tail = Future<void>.value();

  int get _maxCreditUs => interval.inMicroseconds * capacity;

  /// Attende un gettone. Le chiamate concorrenti vengono messe in coda.
  Future<void> acquire() {
    final next = _tail.then((_) => _take());
    _tail = next.catchError((Object _) {});
    return next;
  }

  /// Blocca tutte le richieste per [duration] (es. dopo un HTTP 429) e
  /// svuota il secchio.
  void pauseFor(Duration duration) {
    final until = _now().inMicroseconds + duration.inMicroseconds;
    if (until > _blockedUntilUs) _blockedUntilUs = until;
    _creditUs = 0;
    _lastUs = _now().inMicroseconds;
  }

  void _refill() {
    final nowUs = _now().inMicroseconds;
    final elapsed = nowUs - _lastUs;
    if (elapsed > 0) {
      _creditUs = (_creditUs + elapsed).clamp(0, _maxCreditUs);
      _lastUs = nowUs;
    }
  }

  Future<void> _take() async {
    final cost = interval.inMicroseconds;
    // Si ricontrolla dopo ogni attesa: un `pauseFor` (429) può arrivare
    // mentre questa richiesta aspetta il gettone.
    while (true) {
      final blockedFor = _blockedUntilUs - _now().inMicroseconds;
      if (blockedFor > 0) {
        await sleep(Duration(microseconds: blockedFor));
        // Il credito riparte da zero alla fine della pausa.
        _lastUs = _now().inMicroseconds;
        continue;
      }
      _refill();
      if (_creditUs >= cost) break;
      await sleep(Duration(microseconds: cost - _creditUs));
    }
    _creditUs = (_creditUs - cost).clamp(0, _maxCreditUs);
  }
}

/// Limiti di Scryfall (https://scryfall.com/docs/api/rate-limits, verificati
/// il 2026-11-29): 10 richieste/s in generale; 2 richieste/s per
/// `/cards/search`, `/cards/named`, `/cards/random`, `/cards/collection`.
///
/// Ogni richiesta prende un gettone dal secchio globale e, per gli endpoint
/// "lenti", anche da quello dedicato.
class ScryfallRateLimiter {
  ScryfallRateLimiter({
    MonotonicClock? now,
    Sleeper? sleep,
    Duration globalInterval = const Duration(milliseconds: 100),
    Duration slowInterval = const Duration(milliseconds: 500),
  }) : this._(
         now ?? _defaultSource.now,
         sleep ?? _defaultSource.sleep,
         globalInterval,
         slowInterval,
       );

  ScryfallRateLimiter._(
    MonotonicClock now,
    Sleeper sleep,
    Duration globalInterval,
    Duration slowInterval,
  ) : global = TokenBucket(interval: globalInterval, now: now, sleep: sleep),
      slow = TokenBucket(interval: slowInterval, now: now, sleep: sleep);

  static final SystemTimeSource _defaultSource = SystemTimeSource();

  /// Endpoint con limite ridotto (2/s).
  static const slowPaths = {
    '/cards/search',
    '/cards/named',
    '/cards/random',
    '/cards/collection',
  };

  final TokenBucket global;
  final TokenBucket slow;

  static bool isSlowPath(String path) => slowPaths.contains(path);

  /// Attende il permesso di inviare una richiesta verso [path].
  Future<void> acquire(String path) async {
    if (isSlowPath(path)) await slow.acquire();
    await global.acquire();
  }

  /// Dopo un 429: nessuna richiesta per [duration].
  void pauseFor(Duration duration) {
    global.pauseFor(duration);
    slow.pauseFor(duration);
  }
}
