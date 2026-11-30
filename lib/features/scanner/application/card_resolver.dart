import 'dart:async';
import 'dart:collection';

import '../../../core/contracts/contracts.dart';
import '../../../core/domain/domain.dart';
import '../../../core/utils/text.dart';
import 'scan_stabilizer.dart';

/// Trasforma una lettura OCR stabilizzata in stampe candidate usando il
/// [CatalogRepository]:
///
/// 1. **set + numero (+ lingua)** → `printBySetAndNumber`; se l'OCR ha
///    confuso cifre e lettere nel codice del set (`W0T`), prova le varianti
///    che esistono nell'elenco dei set; senza la stampa nella lingua letta
///    ripiega sulla stampa senza lingua (la lingua fisica resta quella letta);
/// 2. **nome fuzzy** (`suggestNames`, accetta anche nomi stampati non
///    inglesi) → `printsOfName`, ordinate mettendo prima quelle compatibili
///    con set/numero letti;
/// 3. se titolo e set/numero indicano carte diverse:
///    - se la ricerca fuzzy del titolo porta alla stessa carta, il titolo
///      era solo rumoroso e vale set+numero;
///    - se il nome trovato somiglia al titolo letto vince il titolo (il
///      numero è la parte più fragile della lettura), con confidenza bassa;
///    - altrimenti (riga sbagliata presa per titolo) vince set+numero.
///
/// **Velocità**: le richieste al catalogo sono memorizzate (LRU in memoria,
/// per set+numero+lingua, titolo e nome) per la vita del resolver, anche
/// quelle in corso: [prefetch] avvia la risoluzione già dalla prima lettura
/// buona di un frame, così quando lo stabilizzatore accetta la carta la
/// stampa è di solito già pronta. Gli errori non vengono memorizzati.
/// [warmUp] carica subito l'elenco dei set e l'indice dei nomi.
///
/// **Titoli verificati in locale**: una lettura senza prova forte (solo un
/// titolo, vedi `CardEvidenceGate`) si risolve con `verifiedName`, il nome
/// già riconosciuto dall'indice locale (`CatalogRepository.localCardName`):
/// solo le stampe di quel nome, mai `suggestNames` (che senza risultati
/// locali chiederebbe a Scryfall) né set+numero.
class CardResolver {
  CardResolver(
    this._catalog, {
    DateTime Function()? clock,
    this.maxCandidates = 8,
    int cacheSize = 256,
  }) : _clock = clock ?? DateTime.now,
       _bySetCache = _Lru(cacheSize),
       _namesCache = _Lru(cacheSize),
       _printsCache = _Lru(cacheSize);

  final CatalogRepository _catalog;
  final DateTime Function() _clock;
  final int maxCandidates;

  Future<Set<String>>? _setCodes;
  final _Lru<String, Future<CardPrint?>> _bySetCache;
  final _Lru<String, Future<List<String>>> _namesCache;
  final _Lru<String, Future<List<CardPrint>>> _printsCache;

  /// Carica elenco dei set e indice dei nomi prima della prima carta.
  Future<void> warmUp() async {
    await Future.wait([_setCodes ??= _loadSetCodes(), _suggest('a')]);
  }

  /// Risolve in anticipo (senza attendere né segnalare errori): la
  /// [resolve] successiva della stessa lettura trova tutto in cache.
  void prefetch(OcrReading reading, {String? verifiedName}) {
    unawaited(
      resolve(
        reading,
        verifiedName: verifiedName,
      ).then((_) {}, onError: (Object _) {}),
    );
  }

  /// Codici set noti (minuscoli), `null` finché l'elenco non è caricato.
  Set<String>? _known;
  DateTime? _setsLoadedAt;

  /// Con l'elenco dei set vuoto (catalogo offline al primo avvio) si
  /// riprova a caricarlo dopo questo intervallo.
  static const Duration setsRetryInterval = Duration(seconds: 30);

  /// Il codice letto (o una sua variante con le confusioni OCR) è un set
  /// esistente. Sincrono: `false` finché l'elenco dei set non è caricato
  /// (lo carica [warmUp]).
  bool isKnownSet(String setCode) {
    final known = _known;
    if (known == null) {
      _setCodes ??= _loadSetCodes();
      return false;
    }
    if (known.isEmpty) {
      final at = _setsLoadedAt;
      if (at == null || _clock().difference(at) >= setsRetryInterval) {
        _setsLoadedAt = _clock();
        _setCodes = _loadSetCodes();
      }
      return false;
    }
    final read = setCode.toLowerCase();
    if (known.contains(read)) return true;
    return _variants(read).any(known.contains);
  }

  Future<RecognizedCard> resolve(
    OcrReading reading, {
    String? verifiedName,
  }) async {
    if (verifiedName != null) return _resolveVerified(reading, verifiedName);
    final bySet = await _bySetAndNumber(reading);
    final title = reading.title;
    final titleMatches =
        bySet == null || title == null || _matchesTitle(bySet, title);

    if (bySet != null && titleMatches) {
      final others = await _printsOf(bySet.oracleName);
      return _result(reading, [
        bySet,
        ...others,
      ], confidence: title == null ? 0.85 : 0.95);
    }

    final byName = title == null ? const <CardPrint>[] : await _byName(reading);
    if (bySet != null && byName.isNotEmpty) {
      // Titolo e set+numero in disaccordo.
      final setName = cardNameKey(bySet.oracleName);
      if (byName.any((p) => cardNameKey(p.oracleName) == setName)) {
        // Il titolo era solo rumoroso: la ricerca fuzzy porta alla stessa
        // carta del set+numero.
        return _result(reading, [bySet, ...byName], confidence: 0.9);
      }
      if (!byName.any((p) => _matchesTitle(p, title!, loose: true))) {
        // Il nome suggerito non somiglia nemmeno al titolo letto (es. riga
        // del testo presa per titolo): set+numero è più affidabile.
        return _result(reading, [bySet, ...byName], confidence: 0.6);
      }
    }
    if (byName.isNotEmpty) {
      // Con set/numero contraddetti dal titolo la stampa del set resta in
      // fondo alle candidate.
      return _result(
        reading,
        [...byName, ?bySet],
        confidence: bySet != null
            ? 0.6
            : (_narrowedBy(reading, byName.first) ? 0.8 : 0.7),
      );
    }
    if (bySet != null) {
      return _result(reading, [bySet], confidence: 0.6);
    }
    return RecognizedCard(reading: reading, recognizedAt: _clock());
  }

  RecognizedCard _result(
    OcrReading reading,
    List<CardPrint> prints, {
    required double confidence,
  }) {
    final seen = <String>{};
    final candidates = [
      for (final p in prints)
        if (seen.add(p.scryfallId)) p,
    ].take(maxCandidates).toList();
    return RecognizedCard(
      reading: reading,
      best: candidates.first,
      candidates: candidates,
      confidence: confidence,
      recognizedAt: _clock(),
    );
  }

  // ------------------------------------------------------------ set+numero

  Future<CardPrint?> _bySetAndNumber(OcrReading r) async {
    final set = r.setCode;
    final number = r.collectorNumber;
    if (set == null || number == null) return null;
    for (final code in await setCodeVariants(set)) {
      final found = await _lookup(code, number, r.language);
      if (found != null) return found;
    }
    return null;
  }

  Future<CardPrint?> _lookup(
    String set,
    String number,
    CardLanguage? language,
  ) async {
    if (language != null) {
      final localized = await _cached(
        _bySetCache,
        '$set|$number|${language.name}',
        () => _catalog.printBySetAndNumber(set, number, language: language),
        null,
      );
      if (localized != null) return localized;
    }
    return _cached(
      _bySetCache,
      '$set|$number|',
      () => _catalog.printBySetAndNumber(set, number),
      null,
    );
  }

  /// Codici set da provare: quello letto e le varianti con le confusioni
  /// OCR (`0`↔`o`, `1`↔`i`/`l`, `5`↔`s`, `8`↔`b`, `2`↔`z`). Se l'elenco dei
  /// set è disponibile, solo quelli esistenti (il letto per primo).
  Future<List<String>> setCodeVariants(String setCode) async {
    final read = setCode.toLowerCase();
    final variants = _variants(read);
    final known = await (_setCodes ??= _loadSetCodes());
    if (known.isEmpty) return variants.take(4).toList();
    final existing = variants.where(known.contains).toList();
    // Se nessuna variante esiste (set nuovo non ancora in elenco) si prova
    // comunque quello letto.
    return existing.isEmpty ? [read] : existing;
  }

  Future<Set<String>> _loadSetCodes() async {
    final sets = await _safe(_catalog.sets, const <MtgSet>[]);
    final codes = {for (final s in sets) s.code.toLowerCase()};
    _known = codes;
    _setsLoadedAt = _clock();
    return codes;
  }

  static const Map<String, List<String>> _confusions = {
    '0': ['o'],
    'o': ['0'],
    '1': ['i', 'l'],
    'i': ['1'],
    'l': ['1', 'i'],
    '5': ['s'],
    's': ['5'],
    '8': ['b'],
    'b': ['8'],
    '2': ['z'],
    'z': ['2'],
  };

  static List<String> _variants(String code) {
    var out = <String>[''];
    for (final ch in code.split('')) {
      final options = [ch, ...?_confusions[ch]];
      out = [
        for (final prefix in out)
          for (final o in options) '$prefix$o',
      ];
      if (out.length > 64) out = out.take(64).toList();
    }
    // Il codice letto per primo, poi per numero di sostituzioni.
    int changes(String v) {
      var n = 0;
      for (var i = 0; i < v.length; i++) {
        if (v[i] != code[i]) n++;
      }
      return n;
    }

    out.sort((a, b) => changes(a).compareTo(changes(b)));
    return out;
  }

  // ------------------------------------------------------------------ nome

  /// Titolo già riconosciuto dall'indice locale: solo le stampe di quel
  /// nome (nella lingua letta, se ci sono).
  Future<RecognizedCard> _resolveVerified(OcrReading r, String name) async {
    final prints = await _printsOfName(name, r);
    if (prints.isEmpty) {
      return RecognizedCard(reading: r, recognizedAt: _clock());
    }
    final ranked = _ranked(r, prints);
    return _result(
      r,
      ranked,
      confidence: _narrowedBy(r, ranked.first) ? 0.8 : 0.7,
    );
  }

  Future<List<CardPrint>> _printsOfName(String name, OcrReading r) async {
    var prints = const <CardPrint>[];
    if (r.language != null) {
      prints = await _printsOf(name, language: r.language);
    }
    if (prints.isEmpty) prints = await _printsOf(name);
    return prints;
  }

  Future<List<CardPrint>> _byName(OcrReading r) async {
    final names = await _suggest(r.title!);
    if (names.isEmpty) return const [];
    final name = names.first;
    var prints = await _printsOfName(name, r);
    if (prints.isEmpty) {
      final best = await _safe(
        () => _catalog.bestPrintForName(name, language: r.language),
        null,
      );
      prints = [?best];
    }
    return _ranked(r, prints);
  }

  /// Prima le stampe compatibili con set/numero letti (ordinamento stabile).
  static List<CardPrint> _ranked(OcrReading r, List<CardPrint> prints) {
    final ranked = [...prints];
    // Ordinamento stabile: prima le stampe compatibili con set/numero.
    int score(CardPrint p) =>
        (r.setCode != null && p.setCode == r.setCode!.toLowerCase() ? 2 : 0) +
        (r.collectorNumber != null && p.collectorNumber == r.collectorNumber
            ? 1
            : 0);
    final indexed = ranked.asMap().entries.toList()
      ..sort((a, b) {
        final s = score(b.value).compareTo(score(a.value));
        return s != 0 ? s : a.key.compareTo(b.key);
      });
    return [for (final e in indexed) e.value];
  }

  static bool _narrowedBy(OcrReading r, CardPrint p) =>
      (r.setCode != null && p.setCode == r.setCode!.toLowerCase()) ||
      (r.collectorNumber != null && p.collectorNumber == r.collectorNumber);

  /// Il titolo letto è il nome (stampato o oracle) della stampa, a meno di
  /// pochi errori OCR; con [loose] ne tollera fino a un terzo (titolo
  /// rumoroso ma credibile).
  static bool _matchesTitle(CardPrint p, String title, {bool loose = false}) {
    final t = normalizeCardName(title);
    bool similar(String a) {
      if (!loose) return ScanStabilizer.titlesSimilar(a, t);
      final longest = a.length > t.length ? a.length : t.length;
      final tolerance = longest < 6 ? 2 : longest ~/ 3;
      return ScanStabilizer.levenshtein(a, t) <= tolerance;
    }

    for (final name in [p.oracleName, ?p.printedName]) {
      final n = normalizeCardName(name);
      if (n.isEmpty) continue;
      // Carte doppie: basta la prima faccia.
      final front = normalizeCardName(name.split('//').first);
      if (similar(n) || similar(front)) return true;
    }
    return false;
  }

  Future<List<String>> _suggest(String title) => _cached(
    _namesCache,
    normalizeCardName(title),
    () => _catalog.suggestNames(title, limit: 3),
    const <String>[],
  );

  Future<List<CardPrint>> _printsOf(String name, {CardLanguage? language}) =>
      _cached(
        _printsCache,
        '${cardNameKey(name)}|${language?.name ?? ''}',
        () => _catalog.printsOfName(name, language: language),
        const <CardPrint>[],
      );

  /// Richiesta memorizzata (anche mentre è in corso); un errore restituisce
  /// [fallback] e non resta in cache.
  static Future<T> _cached<T>(
    _Lru<String, Future<T>> cache,
    String key,
    Future<T> Function() call,
    T fallback,
  ) {
    final hit = cache[key];
    if (hit != null) return hit;
    late final Future<T> future;
    future = Future.sync(call).catchError((Object _) {
      cache.removeIf(key, future);
      return fallback;
    });
    cache[key] = future;
    return future;
  }

  /// Gli errori del catalogo (rete, 404) non devono fermare lo scanner.
  static Future<T> _safe<T>(Future<T> Function() call, T fallback) async {
    try {
      return await call();
    } on Object {
      return fallback;
    }
  }
}

/// Cache LRU minima (le voci più vecchie escono per prime).
class _Lru<K, V extends Object> {
  _Lru(this.capacity);

  final int capacity;
  final LinkedHashMap<K, V> _map = LinkedHashMap<K, V>();

  V? operator [](K key) {
    final v = _map.remove(key);
    if (v != null) _map[key] = v;
    return v;
  }

  void operator []=(K key, V value) {
    _map
      ..remove(key)
      ..[key] = value;
    while (_map.length > capacity) {
      _map.remove(_map.keys.first);
    }
  }

  void removeIf(K key, V value) {
    if (identical(_map[key], value)) _map.remove(key);
  }
}
