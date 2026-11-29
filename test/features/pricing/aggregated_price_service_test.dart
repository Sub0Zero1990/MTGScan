import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mtg_scanner/core/db/app_database.dart';
import 'package:mtg_scanner/core/di/providers.dart';
import 'package:mtg_scanner/core/domain/domain.dart';
import 'package:mtg_scanner/core/fakes/fakes.dart';
import 'package:mtg_scanner/features/pricing/application/pricing_rules.dart';
import 'package:mtg_scanner/features/pricing/data/aggregated_price_service.dart';
import 'package:mtg_scanner/features/pricing/data/cardmarket_price_guide_client.dart';
import 'package:mtg_scanner/features/pricing/data/price_guide_parser.dart';
import 'package:mtg_scanner/features/pricing/data/price_guide_updater.dart';
import 'package:mtg_scanner/features/pricing/data/pricing_dao.dart';
import 'package:mtg_scanner/features/pricing/data/pricing_settings.dart';

import '../../helpers/test_app.dart';
import 'support.dart';

/// Rhystic Study (Prophecy): idProduct 3939 nella fixture del price guide.
final rhystic = DemoData.rhysticStudy.copyWith(
  scryfallId: '3394cefd-a3c6-4917-8f46-234e441ecfb6',
  cardmarketId: 3939,
  priceEur: const Money(3696),
  priceEurFoil: const Money(26500),
);

/// Stampa senza riga nel price guide.
final unknown = DemoData.solRing.copyWith(
  scryfallId: 'unknown-print',
  cardmarketId: 123456789,
  priceEur: const Money(150),
  priceEurFoil: null,
);

final ctQuote = PriceQuote(
  source: PriceSource.cardtrader,
  low: const Money(3500),
  trend: const Money(3900),
  fetchedAt: DateTime.utc(2020),
);

void main() {
  late AppDatabase db;
  late PricingDao dao;
  late FakeSettingsStore store;
  late PricingSettings settings;
  late StubCardTraderClient cardTrader;
  late TestClock clock;

  AggregatedPriceService service({
    FakeCatalogRepository? catalog,
    PriceGuideUpdater? updater,
  }) => AggregatedPriceService(
    dao: dao,
    settings: settings,
    cardTrader: cardTrader,
    clock: clock.call,
    catalog: catalog,
    guideUpdater: updater,
  );

  setUp(() async {
    db = createTestDatabase();
    dao = PricingDao(db);
    store = FakeSettingsStore();
    settings = PricingSettings(store);
    cardTrader = StubCardTraderClient(quote: ctQuote);
    clock = TestClock(DateTime.utc(2026, 11, 29, 9));
    final entries = PriceGuideStreamParser().parseString(
      readPriceGuideFixture(),
    );
    await dao.upsertGuideRows([
      for (final e in entries) e.toCompanion(DateTime.utc(2026, 11, 29, 3)),
    ]);
  });

  tearDown(() => db.close());

  group('snapshot', () {
    test('price guide + Scryfall + CardTrader (NM)', () async {
      final s = await service().snapshot(rhystic);
      expect(s.scryfallId, rhystic.scryfallId);
      expect(s.trend, const Money(3722)); // price guide, non Scryfall
      expect(s.low, const Money(2800));
      expect(s.avgRecent, const Money(3734)); // avg7
      expect(s.marketplacePrices, {
        Marketplace.cardmarket: const Money(3722),
        Marketplace.cardtrader: const Money(3500), // più basso CardTrader
      });
      expect(s.quotes.map((q) => q.source), [
        PriceSource.scryfall,
        PriceSource.cardmarketGuide,
        PriceSource.cardtrader,
      ]);
      final guide = s.quotes[1];
      expect(guide.cardmarketId, 3939);
      expect(guide.avg1, const Money(4164));
      expect(guide.avg30, const Money(3788));
      expect(s.quotes.first.trend, const Money(3696));
      expect(s.fetchedAt, clock.now);
    });

    test('foil usa le colonne -foil del price guide', () async {
      final s = await service().snapshot(rhystic, foil: true);
      expect(s.foil, isTrue);
      expect(s.trend, const Money(26500));
      expect(s.low, const Money(14500));
      expect(s.avgRecent, const Money(27057));
    });

    test(
      'foil senza prezzi foil nel price guide: mai i prezzi non foil',
      () async {
        // idProduct 16644 non ha chiavi -foil; 4694 ha trend-foil 0 e il
        // resto null. Nessuna fonte foil → nessun prezzo.
        cardTrader.quote = null;
        for (final id in [16644, 4694]) {
          final card = rhystic.copyWith(
            scryfallId: 'no-foil-$id',
            cardmarketId: id,
            priceEur: const Money(500),
            priceEurFoil: null,
          );
          final s = await service().snapshot(card, foil: true);
          expect(s.low, isNull, reason: '$id');
          expect(s.trend, isNull, reason: '$id');
          expect(s.avgRecent, isNull, reason: '$id');
          expect(s.reference, isNull, reason: '$id');
          expect(s.marketplacePrices, isEmpty, reason: '$id');

          // Con il prezzo foil di Scryfall il trend viene da lì.
          final withScryfall = await service().snapshot(
            card.copyWith(priceEurFoil: const Money(1234)),
            foil: true,
          );
          expect(withScryfall.trend, const Money(1234), reason: '$id');
          expect(withScryfall.low, isNull, reason: '$id');
          expect(withScryfall.avgRecent, isNull, reason: '$id');
        }
      },
    );

    test('moltiplicatore di condizione su tutti gli importi', () async {
      final s = await service().snapshot(
        rhystic,
        condition: Condition.excellent,
      );
      // EX = 90%: 37,22 → 33,50 (33,498); 28,00 → 25,20; 35,00 → 31,50.
      expect(s.condition, Condition.excellent);
      expect(s.trend, const Money(3350));
      expect(s.low, const Money(2520));
      expect(s.marketplacePrices[Marketplace.cardtrader], const Money(3150));
      // Le quotazioni grezze restano NM.
      expect(s.quotes[1].trend, const Money(3722));
    });

    test('moltiplicatori salvati dall\'utente', () async {
      final prices = service();
      final values = <ConditionMultipliers>[];
      final sub = prices.watchConditionMultipliers().listen(values.add);
      await pumpEventQueue();
      expect(values.single, const ConditionMultipliers());

      await prices.saveConditionMultipliers(
        const ConditionMultipliers(basisPoints: {Condition.lightPlayed: 5000}),
      );
      await pumpEventQueue();
      // Valori mancanti completati con i default.
      expect(values.last.of(Condition.lightPlayed), 5000);
      expect(values.last.of(Condition.excellent), 9000);
      final s = await prices.snapshot(
        rhystic,
        condition: Condition.lightPlayed,
      );
      expect(s.trend, const Money(1861));
      await sub.cancel();
    });

    test('senza price guide: trend Scryfall, più basso CardTrader', () async {
      final s = await service().snapshot(unknown);
      expect(s.trend, const Money(150));
      expect(s.low, const Money(3500));
      expect(s.avgRecent, isNull);
      expect(s.marketplacePrices[Marketplace.cardmarket], const Money(150));
      expect(s.reference, const Money(150));
    });

    test('nessuna fonte: snapshot vuoto, priceOn null', () async {
      cardTrader.quote = null;
      final s = await service().snapshot(unknown, foil: true);
      expect(s.trend, isNull);
      expect(s.low, isNull);
      expect(s.marketplacePrices, isEmpty);
      expect(s.priceOn(Marketplace.cardtrader), isNull);
      expect(s.quotes, isEmpty);
    });

    test('stampa aggiornata dal catalogo (prezzo e cardmarketId)', () async {
      final stale = rhystic.copyWith(cardmarketId: null, priceEur: null);
      final s = await service(catalog: FakeCatalogRepository(prints: [rhystic]))
          .snapshot(stale);
      expect(s.quotes.first.trend, const Money(3696));
      expect(s.trend, const Money(3722)); // trovato tramite cardmarketId
    });
  });

  group('cache CardTrader (price_quotes)', () {
    test('valida per 6 ore, poi si richiede di nuovo', () async {
      final prices = service();
      await prices.snapshot(rhystic);
      await prices.snapshot(rhystic);
      expect(cardTrader.calls, 1);
      final row = await dao.quote(
        PriceSource.cardtrader,
        rhystic.scryfallId,
        false,
      );
      expect(row!.low, const Money(3500));
      expect(row.fetchedAt, clock.now);

      clock.advance(const Duration(hours: 6));
      cardTrader.quote = ctQuote.copyWith(low: const Money(3400));
      final s = await prices.snapshot(rhystic);
      expect(cardTrader.calls, 2);
      expect(s.marketplacePrices[Marketplace.cardtrader], const Money(3400));
    });

    test('foil e non foil sono chiavi diverse', () async {
      final prices = service();
      await prices.snapshot(rhystic);
      await prices.snapshot(rhystic, foil: true);
      expect(cardTrader.calls, 2);
    });

    test('client in errore: si usa la cache scaduta', () async {
      final prices = service();
      await prices.snapshot(rhystic);
      clock.advance(const Duration(days: 2));
      cardTrader.error = DioException(requestOptions: RequestOptions());
      final s = await prices.snapshot(rhystic);
      expect(s.marketplacePrices[Marketplace.cardtrader], const Money(3500));
    });

    test('client in errore senza cache: nessun prezzo CardTrader', () async {
      cardTrader.error = StateError('offline');
      final s = await service().snapshot(rhystic);
      expect(s.marketplacePrices.containsKey(Marketplace.cardtrader), isFalse);
      expect(s.priceOn(Marketplace.cardtrader), s.reference);
    });
  });

  test('snapshotsForItems: per riga, una richiesta per stampa', () async {
    InventoryItem item(int id, CardPrint p, Condition c, {bool foil = false}) =>
        InventoryItem(
          id: id,
          cardPrint: p,
          language: p.lang,
          condition: c,
          foil: foil,
          status: ItemStatus.toSell,
          addedAt: clock.now,
        );
    final result = await service().snapshotsForItems([
      item(1, rhystic, Condition.nearMint),
      item(2, rhystic, Condition.excellent),
      item(3, rhystic, Condition.nearMint, foil: true),
      item(4, unknown, Condition.nearMint),
    ]);
    expect(result.keys, [1, 2, 3, 4]);
    expect(result[1]!.trend, const Money(3722));
    expect(result[2]!.trend, const Money(3350));
    expect(result[3]!.trend, const Money(26500));
    expect(result[4]!.trend, const Money(150));
    expect(cardTrader.calls, 3); // (rhystic, NM), (rhystic, foil), unknown
    expect(await service().snapshotsForItems(const []), isEmpty);
  });

  test('suggestedPrice legge le regole salvate', () async {
    final prices = service();
    final s = await prices.snapshot(rhystic);
    expect(
      await prices.suggestedPrice(s, PricingStrategy.market),
      const Money(3720),
    );
    expect(
      await prices.suggestedPrice(s, PricingStrategy.quick),
      const Money(2740), // 28,00 × 0,98 = 27,44 → 27,40
    );
    expect(
      await prices.suggestedPrice(s, PricingStrategy.max),
      const Money(4090), // 37,22 × 1,10 = 40,942 → 40,90
    );
    await settings.saveRules(const PricingRules(roundingStepCents: 100));
    expect(
      await prices.suggestedPrice(s, PricingStrategy.market),
      const Money(3700),
    );
  });

  test('aggiornamento automatico del price guide in background', () async {
    final http = FakeHttpAdapter(
      (_) => chunkedBody(
        readPriceGuideFixture(),
        headers: {
          'etag': ['"x"'],
        },
      ),
    );
    final updater = PriceGuideUpdater(
      dao: dao,
      settings: settings,
      client: CardmarketPriceGuideClient(Dio()..httpClientAdapter = http),
      clock: clock.call,
    );
    final prices = service(updater: updater);
    await prices.snapshot(rhystic);
    await pumpEventQueue();
    expect(http.requests, hasLength(1));
    expect((await settings.priceGuideMeta()).lastSuccess, clock.now);

    // Entro un'ora non si ricontrolla nemmeno la politica.
    await prices.snapshot(rhystic);
    await pumpEventQueue();
    expect(http.requests, hasLength(1));

    // refreshPriceGuide(force) scarica comunque.
    await prices.refreshPriceGuide(force: true);
    expect(http.requests, hasLength(2));
  });

  test('aggiornamento automatico in errore non rompe lo snapshot', () async {
    final http = FakeHttpAdapter((_) => chunkedBody('x', statusCode: 503));
    final updater = PriceGuideUpdater(
      dao: dao,
      settings: settings,
      client: CardmarketPriceGuideClient(Dio()..httpClientAdapter = http),
      clock: clock.call,
    );
    final s = await service(updater: updater).snapshot(rhystic);
    await pumpEventQueue();
    expect(s.trend, const Money(3722));
    expect(http.requests, hasLength(1));
  });

  test('provider reale collegato in pricing_providers.dart', () {
    final c = createTestContainer(fakeServices: false);
    expect(c.read(priceServiceProvider), isA<AggregatedPriceService>());
  });
}
