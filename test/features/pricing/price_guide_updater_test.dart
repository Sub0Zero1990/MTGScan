import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mtg_scanner/core/db/app_database.dart';
import 'package:mtg_scanner/core/domain/domain.dart';
import 'package:mtg_scanner/core/fakes/fakes.dart';
import 'package:mtg_scanner/features/pricing/application/refresh_policy.dart';
import 'package:mtg_scanner/features/pricing/data/cardmarket_price_guide_client.dart';
import 'package:mtg_scanner/features/pricing/data/price_guide_updater.dart';
import 'package:mtg_scanner/features/pricing/data/pricing_dao.dart';
import 'package:mtg_scanner/features/pricing/data/pricing_settings.dart';

import '../../helpers/test_app.dart';
import 'support.dart';

void main() {
  late AppDatabase db;
  late PricingDao dao;
  late PricingSettings settings;
  late TestClock clock;
  late FakeHttpAdapter http;
  late PriceGuideUpdater updater;
  late String body;
  late int status;
  late String? etag;

  setUp(() {
    db = createTestDatabase();
    dao = PricingDao(db);
    settings = PricingSettings(FakeSettingsStore());
    clock = TestClock(DateTime.utc(2026, 11, 29, 8));
    body = readPriceGuideFixture();
    status = 200;
    etag = '"v1"';
    http = FakeHttpAdapter((options) {
      if (status == 304) return chunkedBody('', statusCode: 304);
      if (status != 200) return chunkedBody('errore', statusCode: status);
      return chunkedBody(
        body,
        headers: {
          'etag': [?etag],
          'content-type': ['application/json'],
        },
      );
    });
    final dio = Dio()..httpClientAdapter = http;
    updater = PriceGuideUpdater(
      dao: dao,
      settings: settings,
      client: CardmarketPriceGuideClient(dio),
      clock: clock.call,
      batchSize: 5,
    );
  });

  tearDown(() => db.close());

  test('primo aggiornamento: importa i singoli Magic in blocchi', () async {
    final outcome = await updater.refresh();
    expect(outcome, PriceGuideRefreshOutcome.updated);
    expect(http.requests.single.uri.toString(), kCardmarketPriceGuideUrl);
    expect(http.requests.single.headers['If-None-Match'], isNull);
    // 16 prodotti − 1 sigillato (categoria 19) − 1 senza prezzi.
    expect(await dao.guideRowCount(), 14);
    final rhystic = (await dao.guideRow(3939))!;
    expect(rhystic.trend, const Money(3722));
    expect(rhystic.low, const Money(2800));
    expect(rhystic.avg7, const Money(3734));
    expect(rhystic.trendFoil, const Money(26500));
    expect(rhystic.updatedAt, clock.now);
    expect(await dao.guideRow(200021), isNull); // sigillato
    expect(await dao.guideRow(16648), isNull); // nessun prezzo

    final meta = await settings.priceGuideMeta();
    expect(meta.lastSuccess, clock.now);
    expect(meta.etag, '"v1"');
    expect(meta.createdAt, '2026-11-29T02:46:32+0100');
    expect(meta.rows, 14);
  });

  test('al massimo una volta al giorno (orologio finto)', () async {
    await updater.refresh();
    clock.advance(const Duration(hours: 23, minutes: 59));
    expect(await updater.refresh(), PriceGuideRefreshOutcome.skipped);
    expect(http.requests, hasLength(1));

    clock.advance(const Duration(minutes: 1));
    status = 304;
    expect(await updater.refresh(), PriceGuideRefreshOutcome.notModified);
    expect(http.requests, hasLength(2));
    expect(http.requests.last.headers['If-None-Match'], '"v1"');
    expect((await settings.priceGuideMeta()).lastSuccess, clock.now);
    expect(await dao.guideRowCount(), 14);

    // Dopo il 304 si riparte dalle 24 ore.
    clock.advance(const Duration(hours: 1));
    expect(await updater.refresh(), PriceGuideRefreshOutcome.skipped);
  });

  test('force scarica comunque, senza richiesta condizionale', () async {
    await updater.refresh();
    expect(
      await updater.refresh(force: true),
      PriceGuideRefreshOutcome.updated,
    );
    expect(http.requests, hasLength(2));
    expect(http.requests.last.headers['If-None-Match'], isNull);
  });

  test('chiamate concorrenti condividono lo stesso download', () async {
    final results = await Future.wait([updater.refresh(), updater.refresh()]);
    expect(results, everyElement(PriceGuideRefreshOutcome.updated));
    expect(http.requests, hasLength(1));
  });

  test('i prodotti spariti dal nuovo file vengono eliminati', () async {
    await updater.refresh();
    clock.advance(const Duration(days: 1));
    body =
        '{"version":1,"createdAt":"2026-11-30T02:40:00+0100","priceGuides":['
        '{"idProduct":3939,"idCategory":1,"trend":40.5,"low":30}]}';
    etag = '"v2"';
    expect(await updater.refresh(), PriceGuideRefreshOutcome.updated);
    expect(await dao.guideRowCount(), 1);
    final row = (await dao.guideRow(3939))!;
    expect(row.trend, const Money(4050));
    expect(row.avg7, isNull);
    expect((await settings.priceGuideMeta()).etag, '"v2"');
  });

  test(
    'errore: registra il tentativo, rilancia e riprova dopo 1 ora',
    () async {
      status = 500;
      await expectLater(updater.refresh(), throwsA(isA<DioException>()));
      final meta = await settings.priceGuideMeta();
      expect(meta.lastSuccess, isNull);
      expect(meta.lastAttempt, clock.now);
      expect(meta.lastError, isNotNull);

      status = 200;
      clock.advance(const Duration(minutes: 30));
      expect(await updater.refresh(), PriceGuideRefreshOutcome.skipped);
      clock.advance(const Duration(minutes: 30));
      expect(await updater.refresh(), PriceGuideRefreshOutcome.updated);
    },
  );

  test('file troncato: errore e righe precedenti conservate', () async {
    await updater.refresh();
    clock.advance(const Duration(days: 1));
    body = body.substring(0, body.length ~/ 2);
    await expectLater(updater.refresh(), throwsFormatException);
    expect(await dao.guideRowCount(), greaterThanOrEqualTo(14));
    final meta = await settings.priceGuideMeta();
    expect(meta.lastSuccess, clock.now.subtract(const Duration(days: 1)));
    expect(meta.lastAttempt, clock.now);
  });

  test('file molto più piccolo del precedente: nessuna eliminazione', () async {
    String guide(int count, double trend) =>
        '{"version":1,"priceGuides":['
        '${[for (var i = 1; i <= count; i++) '{"idProduct":$i,"idCategory":1,"trend":$trend}'].join(',')}'
        ']}';
    body = guide(1200, 1.5);
    await updater.refresh();
    expect(await dao.guideRowCount(), 1200);

    // Un file valido ma con meno della metà dei prodotti (risposta parziale
    // o errata): si aggiornano i prezzi presenti, le altre righe restano.
    clock.advance(const Duration(days: 1));
    body = guide(500, 2);
    expect(await updater.refresh(), PriceGuideRefreshOutcome.updated);
    expect(await dao.guideRowCount(), 1200);
    expect((await dao.guideRow(1))!.trend, const Money(200));
    expect((await dao.guideRow(1200))!.trend, const Money(150));

    // Con almeno metà dei prodotti i prodotti spariti vengono eliminati.
    clock.advance(const Duration(days: 1));
    body = guide(700, 3);
    expect(await updater.refresh(), PriceGuideRefreshOutcome.updated);
    expect(await dao.guideRowCount(), 700);
  });

  test('file senza prodotti Magic: errore, tabella non svuotata', () async {
    await updater.refresh();
    clock.advance(const Duration(days: 1));
    body = '{"version":1,"priceGuides":[]}';
    await expectLater(updater.refresh(), throwsFormatException);
    expect(await dao.guideRowCount(), 14);
  });

  group('PriceGuideRefreshPolicy', () {
    const policy = PriceGuideRefreshPolicy();
    final now = DateTime.utc(2026, 11, 29, 12);

    test('mai scaricato → sì', () {
      expect(
        policy.shouldRefresh(now: now, lastSuccess: null, lastAttempt: null),
        isTrue,
      );
    });

    test('24 ore dall\'ultimo successo', () {
      bool at(Duration ago) => policy.shouldRefresh(
        now: now,
        lastSuccess: now.subtract(ago),
        lastAttempt: now.subtract(ago),
      );
      expect(at(const Duration(hours: 23)), isFalse);
      expect(at(const Duration(hours: 24)), isTrue);
      expect(at(const Duration(days: 3)), isTrue);
    });

    test('dopo un errore aspetta 1 ora anche se i dati sono vecchi', () {
      bool at(Duration sinceFailure) => policy.shouldRefresh(
        now: now,
        lastSuccess: now.subtract(const Duration(days: 2)),
        lastAttempt: now.subtract(sinceFailure),
      );
      expect(at(const Duration(minutes: 10)), isFalse);
      expect(at(const Duration(hours: 1)), isTrue);
    });

    test('force e orologio tornato indietro', () {
      expect(
        policy.shouldRefresh(
          now: now,
          lastSuccess: now,
          lastAttempt: now,
          force: true,
        ),
        isTrue,
      );
      expect(
        policy.shouldRefresh(
          now: now,
          lastSuccess: now.add(const Duration(days: 1)),
          lastAttempt: now.add(const Duration(days: 1)),
        ),
        isTrue,
      );
    });
  });
}
