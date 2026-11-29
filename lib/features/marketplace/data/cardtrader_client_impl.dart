import 'dart:async';
import 'dart:convert';

import 'package:collection/collection.dart';
import 'package:drift/drift.dart' show Value;

import '../../../core/contracts/contracts.dart';
import '../../../core/db/app_database.dart';
import '../../../core/domain/domain.dart';
import '../../../core/l10n/delegates.dart';
import '../../../core/utils/text.dart';
import '../l10n/generated/marketplace_l10n.dart';
import 'cardtrader_api.dart';
import 'cardtrader_mapping.dart';
import 'cardtrader_models.dart';
import 'marketplace_dao.dart';

/// Implementazione reale di [CardTraderClient] su CardTrader API v2.
///
/// - Token solo in [SecureStore] (`SecureKeys.cardTraderToken`).
/// - Mappatura stampa → blueprint: cache `card_trader_blueprints` per
///   `scryfall_id`; se manca, `/expansions` (codice set Scryfall = `code`
///   CardTrader, poi nome) e `/blueprints/export?expansion_id=`; le stampe
///   non inglesi (id Scryfall diverso dal blueprint) si abbinano per nome +
///   id Cardmarket o numero da collezione, **mai** per il solo nome; più
///   blueprint candidati = nessun abbinamento (meglio fallire che pubblicare
///   la carta sbagliata).
/// - Pubblicazione: `POST /products/bulk_create` (asincrono) → `GET
///   /jobs/:uuid` → `GET /products/export` per leggere gli id creati,
///   riconosciuti da `user_data_field` (`mtgscanner:item:<id riga>`).
/// - **Niente doppioni**: prima di creare si leggono i propri product e le
///   righe con un product già taggato vengono solo collegate; gli esiti
///   incerti (timeout, rete) diventano `pending:<uuid job>` (annuncio
///   `draft`, da verificare) e non si ricreano finché il job è in corso.
class CardTraderApiClient implements CardTraderClient {
  CardTraderApiClient({
    required this.secureStore,
    required this.dao,
    CardTraderApi? api,
    DateTime Function()? clock,
    Future<void> Function(Duration)? sleep,
    this.jobPollInterval = const Duration(seconds: 2),
    this.maxJobPolls = 60,
    this.maxOrderPages = 20,
    this.pendingHold = const Duration(minutes: 10),
  }) : _clock = clock ?? DateTime.now,
       _sleep = sleep ?? Future<void>.delayed {
    this.api =
        api ?? CardTraderApi(token: _readToken, clock: _clock, sleep: _sleep);
  }

  final SecureStore secureStore;
  final MarketplaceDao dao;
  final DateTime Function() _clock;
  final Future<void> Function(Duration) _sleep;
  late final CardTraderApi api;
  final Duration jobPollInterval;
  final int maxJobPolls;
  final int maxOrderPages;

  /// Dopo un esito incerto senza uuid del job (rete caduta durante
  /// `bulk_create`), attesa prima di permettere una nuova creazione.
  final Duration pendingHold;

  static const int _ordersPageSize = 100;

  Future<List<CtExpansion>>? _expansions;
  final Map<int, Future<List<CtBlueprint>>> _blueprintsByExpansion = {};
  final Map<int, CtBlueprint> _blueprintsById = {};

  MarketplaceL10n get _l10n => lookupMarketplaceL10n(kAppLocale);

  Future<String?> _readToken() => secureStore.read(SecureKeys.cardTraderToken);

  // -------------------------------------------------------- connessione

  @override
  Future<bool> isConnected() async {
    final token = await _readToken();
    return token != null && token.trim().isNotEmpty;
  }

  @override
  Future<CardTraderAccount> connect(String token) async {
    final trimmed = token.trim();
    if (trimmed.isEmpty) {
      throw const CardTraderException(
        CardTraderErrorKind.unauthorized,
        'Token vuoto',
      );
    }
    final info = await api.info(overrideToken: trimmed);
    await secureStore.write(SecureKeys.cardTraderToken, trimmed);
    return _account(info);
  }

  @override
  Future<void> disconnect() async {
    await secureStore.delete(SecureKeys.cardTraderToken);
    _expansions = null;
    _blueprintsByExpansion.clear();
    _blueprintsById.clear();
  }

  @override
  Future<CardTraderAccount> info() async => _account(await api.info());

  static CardTraderAccount _account(CtInfo info) => CardTraderAccount(
    id: info.userId ?? info.appId,
    username: info.username ?? info.appName,
    email: info.email,
  );

  // ------------------------------------------------------------- prezzi

  /// Prezzi del marketplace per una stampa: offerte NM (o Mint) nella
  /// lingua della stampa e con lo stesso foil, escluse firmate, alterate e
  /// gradate. `low` = più economica, `trend` = **mediana** delle offerte
  /// valide tra le ≤ 25 più economiche restituite dall'API (non è un trend
  /// storico: è il prezzo "tipico" delle offerte correnti; la mediana non si
  /// fa spostare da una singola offerta fuori scala). [condition] è ignorata:
  /// le quotazioni sono NM e il moltiplicatore lo applica `PriceService`.
  @override
  Future<PriceQuote?> marketQuote(
    CardPrint card, {
    bool foil = false,
    Condition condition = Condition.nearMint,
  }) async {
    if (!await isConnected()) return null;
    try {
      final bp = await resolveBlueprint(card);
      if (bp == null) return null;
      final language = CardTraderMapping.language(card.lang);
      final offers = await api.marketplaceProducts(
        bp.id,
        foil: foil,
        language: language,
      );
      final prices = [
        for (final o in offers)
          if (_isComparableOffer(o, foil: foil, language: language))
            o.priceCents,
      ]..sort();
      if (prices.isEmpty) return null;
      final mid = prices.length ~/ 2;
      final median = prices.length.isOdd
          ? Money(prices[mid])
          : Money(prices[mid - 1] + prices[mid]).multiplyRatio(1, 2);
      return PriceQuote(
        source: PriceSource.cardtrader,
        scryfallId: card.scryfallId,
        cardmarketId: card.cardmarketId,
        foil: foil,
        low: Money(prices.first),
        trend: median,
        fetchedAt: _clock(),
      );
    } on CardTraderException {
      return null;
    }
  }

  static const Set<String> _nmOrBetter = {'mint', 'near mint'};

  static bool _isComparableOffer(
    CtMarketplaceProduct o, {
    required bool foil,
    required String language,
  }) =>
      o.currency.toUpperCase() == 'EUR' &&
      _nmOrBetter.contains(o.condition?.toLowerCase()) &&
      (o.foil ?? false) == foil &&
      (o.language == null || o.language!.toLowerCase() == language) &&
      !o.signed &&
      !o.altered &&
      !o.graded;

  // ---------------------------------------------------------- blueprint

  /// Blueprint CardTrader della stampa, `null` se non trovato. Con i dati
  /// di dettaglio (proprietà ammesse) solo se scaricati in questa sessione.
  Future<({int id, CtBlueprint? details})?> resolveBlueprint(
    CardPrint card,
  ) async {
    final cached = await dao.blueprintFor(card.scryfallId);
    if (cached != null) {
      return (
        id: cached.blueprintId,
        details: _blueprintsById[cached.blueprintId],
      );
    }
    final expansion = await _expansionFor(card);
    if (expansion == null) return null;
    final blueprints = await _blueprintsOf(expansion.id);
    final match = _match(card, blueprints);
    if (match == null) return null;
    if (match.scryfallId != card.scryfallId) {
      await dao.upsertBlueprints([
        CardTraderBlueprintsCompanion.insert(
          scryfallId: card.scryfallId,
          blueprintId: match.id,
          expansionId: Value(match.expansionId),
          fetchedAt: _clock(),
        ),
      ]);
    }
    return (id: match.id, details: match);
  }

  Future<CtExpansion?> _expansionFor(CardPrint card) async {
    final List<CtExpansion> all;
    try {
      // Una sola richiesta anche con più ricerche in parallelo.
      all = await (_expansions ??= api.expansions());
    } on Object {
      _expansions = null;
      rethrow;
    }
    final code = card.setCode.toLowerCase();
    return all.firstWhereOrNull((e) => e.code.toLowerCase() == code) ??
        all.firstWhereOrNull(
          (e) => e.name.toLowerCase() == card.setName.toLowerCase(),
        );
  }

  /// Blueprint di un'espansione: un solo download anche con più ricerche
  /// in parallelo (es. `marketQuote` per molte carte insieme).
  Future<List<CtBlueprint>> _blueprintsOf(int expansionId) async {
    final future = _blueprintsByExpansion[expansionId] ??= _downloadBlueprints(
      expansionId,
    );
    try {
      return await future;
    } on Object {
      if (identical(_blueprintsByExpansion[expansionId], future)) {
        unawaited(_blueprintsByExpansion.remove(expansionId));
      }
      rethrow;
    }
  }

  Future<List<CtBlueprint>> _downloadBlueprints(int expansionId) async {
    final list = await api.blueprints(expansionId);
    for (final b in list) {
      _blueprintsById[b.id] = b;
    }
    // In cache solo gli scryfall_id che identificano un solo blueprint.
    final counts = <String, int>{};
    for (final b in list) {
      final id = b.scryfallId;
      if (id != null && id.isNotEmpty) counts[id] = (counts[id] ?? 0) + 1;
    }
    final now = _clock();
    await dao.upsertBlueprints([
      for (final b in list)
        if (b.scryfallId case final String id when counts[id] == 1)
          CardTraderBlueprintsCompanion.insert(
            scryfallId: id,
            blueprintId: b.id,
            expansionId: Value(b.expansionId),
            fetchedAt: now,
          ),
    ]);
    return list;
  }

  static String _number(String? n) {
    final s = (n ?? '').trim().toLowerCase();
    final stripped = s.replaceFirst(RegExp('^0+(?=.)'), '');
    return stripped;
  }

  /// Blueprint della stampa, o `null` se non c'è un abbinamento **certo**:
  /// pubblicare la carta sbagliata è peggio che non pubblicarla.
  ///
  /// 1. stesso `scryfall_id` (un solo blueprint; più di uno = ambiguo);
  /// 2. stampe non inglesi (id Scryfall proprio): stesso nome **e** stesso
  ///    id Cardmarket (`card_market_ids`, condiviso tra le lingue della
  ///    stampa) senza numero da collezione in conflitto;
  /// 3. altrimenti stesso nome **e** stesso numero da collezione, se unico
  ///    e senza id Cardmarket in conflitto.
  ///
  /// Mai per il solo nome: una variante (showcase, borderless…) con numero
  /// diverso finirebbe online come la versione base.
  static CtBlueprint? _match(CardPrint card, List<CtBlueprint> blueprints) {
    final exact = blueprints
        .where((b) => b.scryfallId == card.scryfallId)
        .toList();
    if (exact.isNotEmpty) return exact.length == 1 ? exact.single : null;
    final name = cardNameKey(card.oracleName);
    final sameName = blueprints
        .where((b) => cardNameKey(b.name) == name)
        .toList();
    final number = _number(card.collectorNumber);
    bool numberAgrees(CtBlueprint b) {
      final n = _number(b.collectorNumber);
      return n.isEmpty || number.isEmpty || n == number;
    }

    final cardmarketId = card.cardmarketId;
    if (cardmarketId != null) {
      final byCardmarket = sameName
          .where((b) => b.cardMarketIds.contains(cardmarketId))
          .toList();
      if (byCardmarket.isNotEmpty) {
        return byCardmarket.length == 1 && numberAgrees(byCardmarket.single)
            ? byCardmarket.single
            : null;
      }
    }
    if (number.isEmpty) return null;
    // Un blueprint con id Cardmarket diversi da quello della stampa è
    // un'altra stampa (es. stesso numero in un set con lo stesso codice).
    bool cardmarketAgrees(CtBlueprint b) =>
        cardmarketId == null ||
        b.cardMarketIds.isEmpty ||
        b.cardMarketIds.contains(cardmarketId);
    final byNumber = sameName
        .where(
          (b) => _number(b.collectorNumber) == number && cardmarketAgrees(b),
        )
        .toList();
    return byNumber.length == 1 ? byNumber.single : null;
  }

  // -------------------------------------------------------- pubblicazione

  /// Dry-run: solo richieste GET (blueprint e propri product), nessuna
  /// scrittura su CardTrader. Il payload è quello che [publishListings]
  /// invierebbe ora: senza le carte già online (stesso `user_data_field`).
  @override
  Future<ListingPreview> previewListings(List<ListingRequest> requests) async {
    final connected = await isConnected();
    Map<int, CtProduct>? existing;
    var existingUnchecked = false;
    if (connected && requests.isNotEmpty) {
      try {
        existing = await _ownProductsByItem();
      } on CardTraderException {
        existingUnchecked = true;
      }
    }
    final prepared = await _prepare(requests, existing: existing);
    final warnings = <String>[
      if (!connected) _l10n.ctWarningNotConnected,
      if (existingUnchecked) _l10n.ctWarningExistingUnchecked,
      for (final p in prepared) ...p.warnings,
    ];
    return ListingPreview(
      marketplace: Marketplace.cardtrader,
      requests: requests,
      payload: _encode([
        for (final p in prepared)
          if (p.payload != null) p.payload!,
      ]),
      warnings: warnings,
    );
  }

  /// Corpo esatto di `POST /products/bulk_create`.
  static String _encode(List<Json> products) =>
      const JsonEncoder.withIndent('  ').convert({'products': products});

  /// Pubblica con `bulk_create`, senza mai creare doppioni:
  /// 1. righe con una pubblicazione precedente dall'esito incerto
  ///    (annuncio `draft` con `pending:<uuid>`): se il job è ancora in corso
  ///    (o, senza uuid, entro [pendingHold]) non si ricreano;
  /// 2. si leggono i propri product (`/products/export`): le righe che ne
  ///    hanno già uno con il proprio tag vengono solo collegate; se la
  ///    lettura fallisce non si crea nulla;
  /// 3. `bulk_create` per le restanti, poi job ed export per gli id.
  ///
  /// Esiti: `success` con l'id del product; fallita (nulla creato) con
  /// `externalId` `null`; **incerta** (forse creata) con `externalId`
  /// `pending:<uuid>` ([CardTraderMapping.isPending]).
  @override
  Future<List<ListingResult>> publishListings(
    List<ListingRequest> requests,
  ) async {
    if (requests.isEmpty) return const [];
    if (!await isConnected()) {
      return [
        for (final r in requests)
          ListingResult(
            request: r,
            success: false,
            errorMessage: _l10n.ctErrorNotConnected,
          ),
      ];
    }
    final results = <ListingRequest, ListingResult>{};

    // 1. Pubblicazioni precedenti non confermate.
    final jobStates = <String, bool>{};
    final open = <ListingRequest>[];
    for (final r in requests) {
      final blocked = await _blockedByPending(r, jobStates);
      if (blocked != null) {
        results[r] = blocked;
      } else {
        open.add(r);
      }
    }

    // 2. Product già online con il tag della riga.
    if (open.isNotEmpty) {
      Map<int, CtProduct>? existing;
      try {
        existing = await _ownProductsByItem();
      } on CardTraderException {
        for (final r in open) {
          results[r] = ListingResult(
            request: r,
            success: false,
            errorMessage: _l10n.ctErrorExistingUnchecked,
          );
        }
      }
      if (existing != null) {
        final prepared = await _prepare(open, existing: existing);
        final valid = <_Prepared>[];
        for (final p in prepared) {
          final product = p.existing;
          if (product != null) {
            results[p.request] = ListingResult(
              request: p.request.copyWith(
                price: product.priceCents == null
                    ? p.request.price
                    : Money(product.priceCents!),
                quantity: product.quantity > 0
                    ? product.quantity
                    : p.request.quantity,
              ),
              success: true,
              externalId: product.id.toString(),
              errorMessage: _l10n.ctInfoAlreadyOnCardTrader,
            );
          } else if (p.payload == null) {
            results[p.request] = ListingResult(
              request: p.request,
              success: false,
              errorMessage: p.error ?? _l10n.ctErrorBlueprintNotFound,
            );
          } else {
            valid.add(p);
          }
        }
        // 3. Creazione.
        if (valid.isNotEmpty) {
          final outcome = await _bulkCreate(valid);
          for (final e in outcome.entries) {
            results[e.key.request] = e.value;
          }
        }
      }
    }
    return [for (final r in requests) results[r]!];
  }

  /// Propri product creati dall'app, per riga d'inventario (a parità di
  /// tag vince l'id più alto).
  Future<Map<int, CtProduct>> _ownProductsByItem() async {
    final out = <int, CtProduct>{};
    for (final p in await api.exportProducts()) {
      final itemId = CardTraderMapping.inventoryItemIdFrom(p.userDataField);
      if (itemId == null || p.quantity <= 0) continue;
      final current = out[itemId];
      if (current == null || p.id > current.id) out[itemId] = p;
    }
    return out;
  }

  /// Esito "ancora incerto" se la riga ha una pubblicazione precedente non
  /// confermata il cui job non è finito (o, senza uuid, è troppo recente).
  /// `null` = si può procedere (il controllo dei propri product evita i
  /// doppioni).
  Future<ListingResult?> _blockedByPending(
    ListingRequest r,
    Map<String, bool> jobStates,
  ) async {
    final pending = (await dao.listingsForItem(r.inventoryItemId))
        .where(
          (l) =>
              l.marketplace == Marketplace.cardtrader &&
              l.status == ListingStatus.draft &&
              CardTraderMapping.isPending(l.externalId),
        )
        .lastOrNull;
    if (pending == null) return null;
    final uuid = CardTraderMapping.pendingJob(pending.externalId);
    final bool running;
    if (uuid == null) {
      running = _clock().difference(pending.updatedAt) < pendingHold;
    } else {
      running = await (() async {
        final known = jobStates[uuid];
        if (known != null) return known;
        try {
          return jobStates[uuid] = !(await api.job(uuid)).isFinished;
        } on CardTraderException catch (e) {
          // Job scaduto/sconosciuto: si verifica con i propri product.
          return jobStates[uuid] = e.kind != CardTraderErrorKind.notFound;
        }
      })();
    }
    if (!running) return null;
    return ListingResult(
      request: r,
      success: false,
      externalId: pending.externalId,
      errorMessage: _l10n.ctErrorStillProcessing,
    );
  }

  Future<Map<_Prepared, ListingResult>> _bulkCreate(
    List<_Prepared> valid,
  ) async {
    ListingResult fail(_Prepared p, String message) => ListingResult(
      request: p.request,
      success: false,
      errorMessage: message,
    );
    Map<_Prepared, ListingResult> failAll(String message) => {
      for (final p in valid) p: fail(p, message),
    };
    // Forse creati: da verificare, mai da ricreare alla cieca.
    Map<_Prepared, ListingResult> uncertainAll(String? uuid, String message) =>
        {
          for (final p in valid)
            p: ListingResult(
              request: p.request,
              success: false,
              externalId: CardTraderMapping.pendingExternalId(uuid),
              errorMessage: message,
            ),
        };
    String reason(CardTraderException e) => e.message ?? e.kind.name;

    final String uuid;
    try {
      uuid = await api.bulkCreate([for (final p in valid) p.payload!]);
    } on CardTraderException catch (e) {
      // Nessuna risposta o errore del server: la richiesta potrebbe essere
      // stata accettata. Un 4xx invece è un rifiuto certo.
      return switch (e.kind) {
        CardTraderErrorKind.network || CardTraderErrorKind.server =>
          uncertainAll(null, _l10n.ctErrorUncertain(reason(e))),
        _ => failAll(_l10n.ctErrorPublish(reason(e))),
      };
    }

    final CtJob job;
    try {
      var current = await api.job(uuid);
      var polls = 1;
      while (!current.isFinished && polls < maxJobPolls) {
        await _sleep(jobPollInterval);
        current = await api.job(uuid);
        polls++;
      }
      job = current;
    } on CardTraderException catch (e) {
      return uncertainAll(uuid, _l10n.ctErrorUncertain(reason(e)));
    }
    if (job.isFailed) {
      return failAll(_l10n.ctErrorPublish(job.message ?? job.state));
    }
    if (!job.isCompleted) return uncertainAll(uuid, _l10n.ctErrorJobTimeout);

    final List<CtProduct> own;
    try {
      own = await api.exportProducts();
    } on CardTraderException catch (e) {
      return uncertainAll(uuid, _l10n.ctErrorUncertain(reason(e)));
    }
    final used = <int>{};
    final out = <_Prepared, ListingResult>{};
    for (final p in valid) {
      final tag = CardTraderMapping.userDataFor(p.request.inventoryItemId);
      final candidates =
          own
              .where(
                (o) =>
                    o.userDataField == tag &&
                    o.blueprintId == p.blueprintId &&
                    !used.contains(o.id),
              )
              .toList()
            ..sort((a, b) {
              int score(CtProduct o) =>
                  (o.priceCents == p.request.price.cents ? 2 : 0) +
                  (o.quantity == p.request.quantity ? 1 : 0);
              final s = score(b).compareTo(score(a));
              return s != 0 ? s : b.id.compareTo(a.id);
            });
      final product = candidates.firstOrNull;
      if (product == null) {
        out[p] = fail(p, _l10n.ctErrorProductNotFound);
      } else {
        used.add(product.id);
        out[p] = ListingResult(
          request: p.request,
          success: true,
          externalId: product.id.toString(),
        );
      }
    }
    return out;
  }

  /// Payload per ogni richiesta. Con [existing] (propri product per riga)
  /// le righe già online non hanno payload ma `existing`.
  Future<List<_Prepared>> _prepare(
    List<ListingRequest> requests, {
    Map<int, CtProduct>? existing,
  }) async {
    final connected = await isConnected();
    final out = <_Prepared>[];
    for (final r in requests) {
      final card = r.cardPrint.oracleName;
      if (!connected) {
        out.add(
          _Prepared(r, payload: _payload(r, null, r.condition.cardTraderName)),
        );
        continue;
      }
      final online = existing?[r.inventoryItemId];
      if (online != null) {
        out.add(
          _Prepared(
            r,
            existing: online,
            warnings: [_l10n.ctWarningAlreadyOnCardTrader(card)],
          ),
        );
        continue;
      }
      ({int id, CtBlueprint? details})? bp;
      try {
        bp = await resolveBlueprint(r.cardPrint);
      } on CardTraderException {
        final msg = _l10n.ctWarningLookupFailed(card);
        out.add(_Prepared(r, error: msg, warnings: [msg]));
        continue;
      }
      if (bp == null) {
        final msg = _l10n.ctWarningBlueprintNotFound(card);
        out.add(_Prepared(r, error: msg, warnings: [msg]));
        continue;
      }
      final details = bp.details;
      final language = CardTraderMapping.language(r.language);
      final languages = details?.possibleValues('mtg_language');
      if (languages != null &&
          !languages.map((l) => l.toLowerCase()).contains(language)) {
        final msg = _l10n.ctWarningLanguageUnavailable(
          card,
          r.language.shortLabel,
        );
        out.add(_Prepared(r, error: msg, warnings: [msg]));
        continue;
      }
      final foils = details?.possibleValues('mtg_foil');
      if (r.foil && foils != null && !foils.contains('true')) {
        final msg = _l10n.ctWarningFoilUnavailable(card);
        out.add(_Prepared(r, error: msg, warnings: [msg]));
        continue;
      }
      final condition = CardTraderMapping.conditionFor(
        r.condition,
        details?.possibleValues('condition'),
      );
      if (condition == null) {
        final msg = _l10n.ctWarningConditionUnavailable(card);
        out.add(_Prepared(r, error: msg, warnings: [msg]));
        continue;
      }
      out.add(
        _Prepared(
          r,
          blueprintId: bp.id,
          payload: _payload(r, bp.id, condition),
          warnings: [
            if (condition != r.condition.cardTraderName)
              _l10n.ctWarningConditionAdjusted(
                card,
                r.condition.cardTraderName,
                condition,
              ),
          ],
        ),
      );
    }
    return out;
  }

  static Json _payload(ListingRequest r, int? blueprintId, String condition) =>
      {
        'blueprint_id': blueprintId,
        'price': CardTraderMapping.priceForPayload(r.price),
        'quantity': r.quantity,
        'error_mode': 'strict',
        'user_data_field': CardTraderMapping.userDataFor(r.inventoryItemId),
        'properties': {
          'condition': condition,
          'mtg_language': CardTraderMapping.language(r.language),
          'mtg_foil': r.foil,
        },
      };

  // --------------------------------------------------------------- ordini

  /// Ordini come venditore pagati (o oltre) dopo [since]. Gli ordini
  /// annullati o con richiesta di annullamento sono esclusi. Senza token
  /// restituisce una lista vuota.
  @override
  Future<List<MarketplaceOrder>> ordersSince(DateTime since) async {
    if (!await isConnected()) return const [];
    final all = <CtOrder>[];
    for (var page = 1; page <= maxOrderPages; page++) {
      final batch = await api.orders(
        from: since,
        page: page,
        limit: _ordersPageSize,
      );
      all.addAll(batch);
      if (batch.length < _ordersPageSize) break;
    }
    final seen = <int>{};
    return [
      for (final o in all)
        if (seen.add(o.id) &&
            o.isSale &&
            (o.orderAs == null || o.orderAs == 'seller') &&
            o.soldAt != null &&
            o.soldAt!.isAfter(since))
          MarketplaceOrder(
            externalId: o.id.toString(),
            marketplace: Marketplace.cardtrader,
            createdAt: o.soldAt!,
            lines: [
              for (final i in o.items)
                OrderLine(
                  cardName: i.name,
                  scryfallId: i.scryfallId,
                  blueprintId: i.blueprintId,
                  externalProductId: i.productId?.toString(),
                  quantity: i.quantity,
                  unitPrice: i.priceCents == null ? null : Money(i.priceCents!),
                ),
            ],
          ),
    ]..sort((a, b) => a.createdAt.compareTo(b.createdAt));
  }

  // ------------------------------------------------- API non condivise

  /// I propri product su CardTrader (`/products/export`).
  Future<List<CtProduct>> listOwnProducts() => api.exportProducts();
}

class _Prepared {
  _Prepared(
    this.request, {
    this.payload,
    this.blueprintId,
    this.existing,
    this.error,
    this.warnings = const [],
  });

  final ListingRequest request;
  final Json? payload;
  final int? blueprintId;

  /// Product già online con il tag della riga (nessun payload).
  final CtProduct? existing;

  /// Motivo per cui la richiesta non è pubblicabile.
  final String? error;
  final List<String> warnings;
}
