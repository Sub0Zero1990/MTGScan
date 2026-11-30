import 'dart:async';
import 'dart:isolate';

import 'package:meta/meta.dart';

import '../../../core/contracts/contracts.dart';
import '../../../core/db/app_database.dart';
import '../../../core/domain/domain.dart';
import '../../../core/utils/text.dart';
import 'catalog_dao.dart';
import 'name_index.dart';
import 'scryfall/scryfall_client.dart';
import 'scryfall/scryfall_mapper.dart';

/// [CatalogRepository] reale: Scryfall + cache Drift con TTL + indice locale
/// dei nomi per la ricerca fuzzy.
///
/// - **Cache first**: le stampe in `cached_cards` più recenti di [cardTtl]
///   non generano richieste. Scadute → nuova richiesta; se la rete fallisce
///   si usa comunque la copia scaduta (modalità offline).
/// - **Indice nomi** (`card_names`): nomi oracle da `catalog/card-names`
///   (`lang = en`), più i nomi stampati delle lingue latine visti nelle
///   stampe scaricate (`lang` della stampa, `oracle_name` valorizzato).
/// - **Dati di mercato delle stampe non inglesi**: Scryfall non riporta
///   `cardmarket_id`/`prices.eur` sulle stampe non inglesi (verificato su
///   WOT 25 IT e ISD 51 IT); il prodotto Cardmarket è lo stesso della stampa
///   inglese con lo stesso set e numero, quindi i campi mancanti vengono
///   copiati da quella.
class ScryfallCatalogRepository implements CatalogRepository {
  ScryfallCatalogRepository({
    required AppDatabase db,
    required this.client,
    required this.settings,
    DateTime Function()? clock,
    this.cardTtl = const Duration(hours: 24),
    this.setsTtl = const Duration(days: 7),
    this.nameIndexTtl = const Duration(days: 7),
    this.maxRemoteFuzzyLookups = 20,
  }) : _dao = CatalogDao(db),
       _clock = clock ?? DateTime.now;

  /// Chiave di [SettingsStore] con l'ultimo aggiornamento dell'indice nomi
  /// (ISO-8601 UTC).
  static const nameIndexUpdatedAtKey = 'catalog.nameIndexUpdatedAt';

  final ScryfallClient client;

  /// Durata della cache delle stampe. Scryfall aggiorna i prezzi una volta
  /// al giorno e chiede di tenere i dati in cache almeno 24 ore.
  final Duration cardTtl;
  final Duration setsTtl;
  final Duration nameIndexTtl;

  /// Massimo di `cards/named?fuzzy` singole in [resolveNames] (2 req/s).
  final int maxRemoteFuzzyLookups;

  final CatalogDao _dao;

  /// Dove salvare la data dell'ultimo aggiornamento dell'indice nomi.
  final SettingsStore settings;
  final DateTime Function() _clock;

  CardNameIndex? _nameIndex;
  Future<CardNameIndex>? _indexLoading;
  Future<void>? _refreshing;
  final Map<String, ({DateTime at, List<CardPrint> prints})> _printsOfName = {};

  DateTime get _now => _clock().toUtc();

  bool _isFresh(DateTime fetchedAt, Duration ttl) =>
      _now.difference(fetchedAt.toUtc()) < ttl;

  /// Aggiornamento dell'indice avviato in background (indice scaduto).
  @visibleForTesting
  Future<void>? get backgroundRefresh => _refreshing;

  // ---------------------------------------------------------------------------
  // Stampe
  // ---------------------------------------------------------------------------

  @override
  Future<CardPrint?> printById(String scryfallId) async {
    final cached = await _dao.printById(scryfallId);
    if (cached != null && _isFresh(cached.fetchedAt, cardTtl)) {
      return cached.print;
    }
    try {
      final print = ScryfallMapper.cardPrint(await client.card(scryfallId));
      if (print == null) return null;
      return (await _storeAll([print])).single;
    } on ScryfallException catch (e) {
      if (e.isNotFound) return null;
      if (cached != null) return cached.print;
      rethrow;
    }
  }

  @override
  Future<List<CardPrint>> printsByIds(Iterable<String> scryfallIds) async {
    final ids = scryfallIds.toSet().toList();
    final cached = {
      for (final c in await _dao.printsByIds(ids)) c.print.scryfallId: c,
    };
    final byId = <String, CardPrint>{
      for (final c in cached.values)
        if (_isFresh(c.fetchedAt, cardTtl)) c.print.scryfallId: c.print,
    };
    final missing = ids.where((id) => !byId.containsKey(id)).toList();
    if (missing.isNotEmpty) {
      try {
        final page = await client.collection([
          for (final id in missing) {'id': id},
        ]);
        final fetched = await _storeAll(_mapAll(page.data));
        for (final p in fetched) {
          byId[p.scryfallId] = p;
        }
      } on ScryfallException catch (e) {
        if (!e.isTransient) rethrow;
        // Offline: stampe scadute meglio di niente.
        for (final id in missing) {
          final stale = cached[id];
          if (stale != null) byId[id] = stale.print;
        }
        if (byId.isEmpty) rethrow;
      }
    }
    return [for (final id in ids) ?byId[id]];
  }

  @override
  Future<CardPrint?> printBySetAndNumber(
    String setCode,
    String collectorNumber, {
    CardLanguage? language,
  }) async {
    final set = setCode.trim().toLowerCase();
    final raw = collectorNumber.trim();
    if (set.isEmpty || raw.isEmpty) return null;
    // Sulle carte il numero è spesso stampato con zeri iniziali ("025/281")
    // ma Scryfall usa "25" (con "025" risponde 404, verificato).
    final number = raw.replaceFirst(RegExp(r'^0+(?=\d)'), '');
    final found = await _printBySetAndNumber(set, number, language);
    if (found != null || number == raw) return found;
    return _printBySetAndNumber(set, raw, language);
  }

  Future<CardPrint?> _printBySetAndNumber(
    String set,
    String number,
    CardLanguage? language,
  ) async {
    final lang = language ?? CardLanguage.en;

    final cached = await _dao.printBySetAndNumber(set, number, lang);
    if (cached != null && _isFresh(cached.fetchedAt, cardTtl)) {
      return cached.print;
    }
    try {
      final json = await client.cardBySetAndNumber(
        set,
        number,
        lang: lang.code,
      );
      final print = ScryfallMapper.cardPrint(json);
      if (print == null) return null;
      return (await _storeAll([print])).single;
    } on ScryfallException catch (e) {
      if (!e.isNotFound) {
        if (cached != null) return cached.print;
        rethrow;
      }
      if (lang != CardLanguage.en) {
        // Stampa non disponibile in quella lingua: ripiego sull'inglese.
        return _printBySetAndNumber(set, number, CardLanguage.en);
      }
      if (language == null) {
        // Set senza stampa inglese (es. solo giapponese): lingua di default.
        try {
          final json = await client.cardBySetAndNumber(set, number);
          final print = ScryfallMapper.cardPrint(json);
          return print == null ? null : (await _storeAll([print])).single;
        } on ScryfallException catch (e) {
          if (e.isNotFound) return null;
          rethrow;
        }
      }
      return null;
    }
  }

  @override
  Future<List<CardPrint>> printsOfName(
    String name, {
    CardLanguage? language,
  }) async {
    if (name.trim().isEmpty) return const [];
    final oracle = await _oracleNameFor(name) ?? name.trim();
    final memoKey = '${cardNameKey(oracle)}|${language?.code ?? '*'}';
    final memo = _printsOfName[memoKey];
    if (memo != null && _isFresh(memo.at, cardTtl)) return memo.prints;

    final query = StringBuffer(
      '!"${oracle.replaceAll('"', r'\"')}" game:paper',
    );
    if (language != null) query.write(' lang:${language.code}');
    try {
      final data = await client.searchAll(query.toString());
      final prints = await _storeAll(
        _mapAll(data).where((p) => language == null || p.lang == language),
      );
      _printsOfName[memoKey] = (at: _now, prints: prints);
      return prints;
    } on ScryfallException catch (e) {
      if (!e.isTransient) rethrow;
      final stale = await _dao.printsByOracleName(oracle, lang: language);
      if (stale.isEmpty) rethrow;
      return [for (final s in stale) s.print];
    }
  }

  @override
  Future<CardPrint?> bestPrintForName(
    String name, {
    CardLanguage? language,
  }) async {
    if (normalizeCardName(name).isEmpty) return null;
    final index = await _index();
    var oracle = index.exactOracleName(name) ?? index.best(name)?.oracleName;
    if (oracle == null) {
      // Non nell'indice locale (nome stampato mai visto, indice assente):
      // `cards/named?fuzzy` accetta anche i nomi stampati.
      final CardPrint? remote;
      try {
        remote = ScryfallMapper.cardPrint(await client.namedFuzzy(name));
      } on ScryfallException catch (e) {
        if (e.isNotFound) return null;
        rethrow;
      }
      if (remote == null) return null;
      final stored = (await _storeAll([remote])).single;
      if (language == null || stored.lang == language) return stored;
      oracle = stored.oracleName;
    }
    var prints = await printsOfName(oracle, language: language);
    if (prints.isEmpty && language != null && language != CardLanguage.en) {
      prints = await printsOfName(oracle);
    }
    return pickDefaultPrint(prints);
  }

  /// Stampa "di default" tra quelle di un nome (già ordinate dalla più
  /// recente): la più recente con prezzo EUR non foil, altrimenti la più
  /// recente.
  @visibleForTesting
  static CardPrint? pickDefaultPrint(List<CardPrint> prints) {
    for (final p in prints) {
      if (p.priceEur != null && p.hasNonFoil) return p;
    }
    return prints.isEmpty ? null : prints.first;
  }

  @override
  Future<Map<String, CardPrint>> resolveNames(Iterable<String> names) async {
    final requested = {
      for (final n in names)
        if (n.trim().isNotEmpty) n,
    };
    if (requested.isEmpty) return const {};
    final index = await _index();

    // Nome da cercare per ogni nome richiesto (oracle se noto) e stampe
    // trovate per `cardNameKey` del nome oracle.
    final target = {
      for (final n in requested) n: index.exactOracleName(n) ?? n.trim(),
    };
    final found = <String, CardPrint>{};
    final direct = <String, CardPrint>{};
    CardPrint? hit(String n) => direct[n] ?? found[cardNameKey(target[n]!)];

    Future<void> fromCache(Iterable<String> oracleNames) async {
      for (final oracle in oracleNames.toSet()) {
        final key = cardNameKey(oracle);
        if (found.containsKey(key)) continue;
        final cached = await _dao.printsByOracleName(
          oracle,
          lang: CardLanguage.en,
        );
        final pick = pickDefaultPrint([
          for (final c in cached)
            if (_isFresh(c.fetchedAt, cardTtl)) c.print,
        ]);
        if (pick != null) found[key] = pick;
      }
    }

    // `cards/collection` per nome esatto. Solo la prima faccia: con
    // "A // B" Scryfall risponde not_found (verificato).
    Future<void> collect(Iterable<String> lookup) async {
      final missing = {
        for (final name in lookup)
          if (!found.containsKey(cardNameKey(name))) _frontFace(name),
      };
      if (missing.isEmpty) return;
      final page = await client.collection([
        for (final name in missing) {'name': name},
      ]);
      for (final p in await _storeAll(_mapAll(page.data))) {
        found.putIfAbsent(cardNameKey(p.oracleName), () => p);
      }
    }

    try {
      // 1. Cache, poi collection per i nomi esatti.
      await fromCache([
        for (final n in requested)
          if (index.exactOracleName(n) != null) target[n]!,
      ]);
      await collect(target.values);

      // 2. Nomi non trovati: match fuzzy locale sicuro, poi cache/collection.
      final retry = <String>[];
      for (final n in requested.where((n) => hit(n) == null)) {
        final match = index.best(n);
        if (match != null) {
          target[n] = match.oracleName;
          retry.add(match.oracleName);
        }
      }
      await fromCache(retry);
      await collect(retry);

      // 3. Ultima spiaggia: `cards/named?fuzzy`, uno per uno (2 req/s).
      var remote = 0;
      for (final n in requested.where((n) => hit(n) == null)) {
        if (remote++ >= maxRemoteFuzzyLookups) break;
        try {
          final p = ScryfallMapper.cardPrint(await client.namedFuzzy(n));
          if (p != null) direct[n] = (await _storeAll([p])).single;
        } on ScryfallException catch (e) {
          if (!e.isNotFound) rethrow;
        }
      }
    } on ScryfallException catch (e) {
      if (!e.isTransient) rethrow;
      // Offline: stampe (anche scadute) dalla cache.
      for (final n in requested.where((n) => hit(n) == null)) {
        final stale = await _dao.printsByOracleName(target[n]!);
        final pick = pickDefaultPrint([for (final s in stale) s.print]);
        if (pick != null) direct[n] = pick;
      }
    }
    return {for (final n in requested) n: ?hit(n)};
  }

  // ---------------------------------------------------------------------------
  // Nomi
  // ---------------------------------------------------------------------------

  @override
  Future<List<String>> suggestNames(String query, {int limit = 10}) async {
    final q = normalizeCardName(query);
    if (q.isEmpty || limit <= 0) return const [];
    final index = await _index();
    final local = index.search(query, limit: limit);
    if (local.isNotEmpty) return [for (final m in local) m.oracleName];
    if (q.length < 3) return const [];
    // Nessun risultato locale (es. nome stampato mai visto): Scryfall.
    try {
      final p = ScryfallMapper.cardPrint(await client.namedFuzzy(query));
      if (p == null) return const [];
      await _storeAll([p]);
      return [p.oracleName];
    } on ScryfallException {
      return const [];
    }
  }

  @override
  Future<String?> localCardName(String title) async {
    if (normalizeCardName(title).length < 3) return null;
    final index = _nameIndex;
    if (index == null) {
      // Indice non ancora in memoria: si carica (dal DB; scaricato solo se
      // manca del tutto) per le verifiche successive, senza aspettarlo e
      // senza chiedere il titolo a Scryfall.
      unawaited(_index().then<void>((_) {}, onError: (Object _) {}));
      return null;
    }
    if (index.oracleCount == 0) _retryMissingIndex();
    return index.best(title)?.oracleName;
  }

  @override
  Future<bool> isKnownCardName(String name) async {
    if (normalizeCardName(name).isEmpty) return false;
    final index = await _index();
    if (index.oracleCount > 0) {
      return index.exactOracleName(name, oracleOnly: true) != null;
    }
    // Indice non disponibile: chiedo a Scryfall.
    try {
      final p = ScryfallMapper.cardPrint(
        await client.namedExact(_frontFace(name)),
      );
      return p != null && cardNameKey(p.oracleName) == cardNameKey(name);
    } on ScryfallException catch (e) {
      if (e.isNotFound) return false;
      rethrow;
    }
  }

  @override
  Future<void> refreshNameIndex({bool force = false}) =>
      _refreshing ??= _refreshNameIndex(force).whenComplete(() {
        _refreshing = null;
      });

  Future<void> _refreshNameIndex(bool force) async {
    if (!force && await _nameIndexIsFresh()) return;
    final names = await client.cardNames();
    if (names.isEmpty) return;
    await _dao.replaceOracleNames(names);
    await settings.setString(nameIndexUpdatedAtKey, _now.toIso8601String());
    _nameIndex = await _buildIndex(await _dao.allNames());
  }

  Future<bool> _nameIndexIsFresh() async {
    final raw = await settings.getString(nameIndexUpdatedAtKey);
    final at = raw == null ? null : DateTime.tryParse(raw);
    if (at == null || !_isFresh(at, nameIndexTtl)) return false;
    return await _dao.countOracleNames() > 0;
  }

  /// Indice in memoria, caricato dal DB al primo uso. Se l'indice non è mai
  /// stato scaricato lo scarica (errori ignorati: si lavora con quello che
  /// c'è); se è scaduto lo aggiorna in background.
  Future<CardNameIndex> _index() async {
    final ready = _nameIndex;
    if (ready != null) {
      if (ready.oracleCount == 0) _retryMissingIndex();
      return ready;
    }
    return _indexLoading ??= _loadIndex().whenComplete(() {
      _indexLoading = null;
    });
  }

  /// Ultimo tentativo di scaricare l'indice quando non ce n'è uno.
  DateTime? _lastIndexAttempt;

  /// Indice mai scaricato (es. primo avvio offline): nuovo tentativo in
  /// background, al massimo uno al minuto, invece di aspettare il riavvio.
  void _retryMissingIndex() {
    final last = _lastIndexAttempt;
    if (_refreshing != null ||
        (last != null && _now.difference(last) < const Duration(minutes: 1))) {
      return;
    }
    _lastIndexAttempt = _now;
    unawaited(refreshNameIndex().catchError((Object _) {}));
  }

  Future<CardNameIndex> _loadIndex() async {
    _nameIndex = await _buildIndex(await _dao.allNames());
    if (!await _nameIndexIsFresh()) {
      _lastIndexAttempt = _now;
      final hasOracleNames = _nameIndex!.oracleCount > 0;
      final refresh = refreshNameIndex().catchError((Object _) {});
      if (!hasOracleNames) {
        await refresh;
      } else {
        unawaited(refresh);
      }
    }
    return _nameIndex!;
  }

  /// Sopra questa soglia l'indice si costruisce in un isolate: con i ~36k
  /// nomi di `catalog/card-names` la costruzione richiede centinaia di
  /// millisecondi e bloccherebbe l'interfaccia.
  static const _isolateBuildThreshold = 5000;

  static Future<CardNameIndex> _buildIndex(List<CardNameRow> rows) async {
    final entries = [
      for (final r in rows)
        NameIndexEntry(
          name: r.name,
          oracleName: r.oracleName ?? r.name,
          lang: r.lang,
        ),
    ];
    if (entries.length < _isolateBuildThreshold) return CardNameIndex(entries);
    return Isolate.run(() => CardNameIndex(entries));
  }

  Future<String?> _oracleNameFor(String name) async =>
      (await _index()).exactOracleName(name);

  // ---------------------------------------------------------------------------
  // Set
  // ---------------------------------------------------------------------------

  @override
  Future<List<MtgSet>> sets() async {
    final rows = await _dao.allSets();
    final fresh =
        rows.isNotEmpty && rows.every((r) => _isFresh(r.fetchedAt, setsTtl));
    if (fresh) return _sortedSets(rows.map(_setFromRow));
    try {
      final sets = [
        for (final json in await client.sets())
          if (json['digital'] != true) ?ScryfallMapper.set(json),
      ];
      await _dao.replaceSets(sets, _now);
      return _sortedSets(sets);
    } on ScryfallException catch (e) {
      if (!e.isTransient || rows.isEmpty) rethrow;
      return _sortedSets(rows.map(_setFromRow));
    }
  }

  static MtgSet _setFromRow(CardSetRow r) => MtgSet(
    code: r.code,
    name: r.name,
    releasedAt: r.releasedAt,
    iconSvgUri: r.iconSvgUri,
    cardCount: r.cardCount,
  );

  static List<MtgSet> _sortedSets(Iterable<MtgSet> sets) =>
      sets.toList()..sort((a, b) {
        final ra = a.releasedAt;
        final rb = b.releasedAt;
        if (ra == null || rb == null) {
          return ra == rb ? a.code.compareTo(b.code) : (ra == null ? 1 : -1);
        }
        final byDate = rb.compareTo(ra);
        return byDate != 0 ? byDate : a.code.compareTo(b.code);
      });

  // ---------------------------------------------------------------------------
  // Salvataggio in cache
  // ---------------------------------------------------------------------------

  static List<CardPrint> _mapAll(Iterable<JsonMap> data) => [
    for (final json in data) ?ScryfallMapper.cardPrint(json),
  ];

  static String _frontFace(String name) {
    final i = name.indexOf('//');
    return (i >= 0 ? name.substring(0, i) : name).trim();
  }

  /// Completa i dati di mercato delle stampe non inglesi, salva tutto in
  /// cache e aggiorna l'indice dei nomi. Restituisce le stampe salvate,
  /// nello stesso ordine.
  Future<List<CardPrint>> _storeAll(Iterable<CardPrint> input) async {
    final prints = await _withMarketData(input.toList());
    if (prints.isEmpty) return prints;
    await _dao.upsertPrints(prints, _now);

    final printed = <CardNameRow>[];
    final index = _nameIndex;
    for (final p in prints) {
      if (p.lang == CardLanguage.en) {
        index?.add(NameIndexEntry.oracle(p.oracleName));
        continue;
      }
      final printedName = p.printedName;
      if (printedName == null || !p.lang.latin) continue;
      final row = CardNameRow(
        name: printedName,
        normalized: normalizeCardName(printedName),
        lang: p.lang,
        oracleName: p.oracleName,
      );
      printed.add(row);
      index?.add(
        NameIndexEntry(
          name: printedName,
          oracleName: p.oracleName,
          lang: p.lang,
        ),
      );
    }
    if (printed.isNotEmpty) await _dao.upsertPrintedNames(printed);
    return prints;
  }

  /// Per le stampe non inglesi senza `cardmarket_id` o prezzo EUR copia i
  /// valori dalla stampa inglese con lo stesso set e numero (cache, poi un
  /// solo `cards/collection` per tutte quelle mancanti). Errori ignorati.
  Future<List<CardPrint>> _withMarketData(List<CardPrint> prints) async {
    bool lacks(CardPrint p) =>
        p.lang != CardLanguage.en &&
        (p.cardmarketId == null || p.priceEur == null);
    final needing = prints.where(lacks).toList();
    if (needing.isEmpty) return prints;

    String key(String set, String number) => '$set|$number';
    final english = <String, CardPrint>{};
    for (final p in prints.where((p) => p.lang == CardLanguage.en)) {
      english[key(p.setCode, p.collectorNumber)] = p;
    }
    final toFetch = <String, JsonMap>{};
    for (final p in needing) {
      final k = key(p.setCode, p.collectorNumber);
      if (english.containsKey(k)) continue;
      final cached = await _dao.printBySetAndNumber(
        p.setCode,
        p.collectorNumber,
        CardLanguage.en,
      );
      if (cached != null && _isFresh(cached.fetchedAt, cardTtl)) {
        english[k] = cached.print;
      } else {
        toFetch[k] = {'set': p.setCode, 'collector_number': p.collectorNumber};
      }
    }
    if (toFetch.isNotEmpty) {
      try {
        final page = await client.collection(toFetch.values.toList());
        final fetched = [
          for (final p in _mapAll(page.data))
            if (p.lang == CardLanguage.en) p,
        ];
        await _dao.upsertPrints(fetched, _now);
        for (final p in fetched) {
          english[key(p.setCode, p.collectorNumber)] = p;
        }
      } on ScryfallException {
        // Dati di mercato non disponibili ora: restano vuoti.
      }
    }
    return [
      for (final p in prints)
        if (lacks(p) &&
            _sameCard(p, english[key(p.setCode, p.collectorNumber)]))
          _copyMarketData(p, english[key(p.setCode, p.collectorNumber)]!)
        else
          p,
    ];
  }

  /// La stampa inglese con lo stesso set e numero è la stessa carta (stesso
  /// `oracle_id`, o almeno lo stesso nome oracle): altrimenti i dati
  /// Cardmarket non si copiano.
  static bool _sameCard(CardPrint target, CardPrint? en) {
    if (en == null) return false;
    if (target.oracleId != null && en.oracleId != null) {
      return target.oracleId == en.oracleId;
    }
    return target.oracleName == en.oracleName;
  }

  static CardPrint _copyMarketData(CardPrint target, CardPrint en) =>
      target.copyWith(
        cardmarketId: target.cardmarketId ?? en.cardmarketId,
        priceEur: target.priceEur ?? (target.hasNonFoil ? en.priceEur : null),
        priceEurFoil:
            target.priceEurFoil ?? (target.hasFoil ? en.priceEurFoil : null),
      );
}
