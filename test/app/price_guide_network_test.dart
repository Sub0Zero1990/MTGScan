import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mtg_scanner/core/db/app_database.dart';
import 'package:mtg_scanner/core/fakes/fakes.dart';
import 'package:mtg_scanner/core/platform/network_status.dart';
import 'package:mtg_scanner/features/pricing/application/price_guide_auto_refresh.dart';
import 'package:mtg_scanner/features/pricing/data/cardmarket_price_guide_client.dart';
import 'package:mtg_scanner/features/pricing/data/price_guide_updater.dart';
import 'package:mtg_scanner/features/pricing/data/pricing_dao.dart';
import 'package:mtg_scanner/features/pricing/data/pricing_settings.dart';

import '../features/pricing/support.dart';
import '../helpers/test_app.dart';

/// Decisione del product owner: il price guide Cardmarket (~27 MB) si
/// scarica in automatico solo su Wi-Fi, salvo "Consenti download su rete
/// mobile"; "Aggiorna ora" scarica sempre.
void main() {
  late AppDatabase db;
  late PricingSettings settings;
  late FixedNetworkStatus network;
  late FakeHttpAdapter http;
  late PriceGuideUpdater updater;
  late TestClock clock;

  setUp(() {
    db = createTestDatabase();
    settings = PricingSettings(FakeSettingsStore());
    network = FixedNetworkStatus(NetworkKind.metered);
    clock = TestClock(DateTime.utc(2026, 11, 29, 8));
    final body = readPriceGuideFixture();
    http = FakeHttpAdapter(
      (_) => chunkedBody(
        body,
        headers: {
          'content-type': ['application/json'],
        },
      ),
    );
    updater = PriceGuideUpdater(
      dao: PricingDao(db),
      settings: settings,
      client: CardmarketPriceGuideClient(Dio()..httpClientAdapter = http),
      clock: clock.call,
      automaticDownloadAllowed: () =>
          priceGuideDownloadAllowed(network, settings),
    );
  });

  tearDown(() => db.close());

  test(
    'rete mobile senza consenso: rimandato, nessun tentativo registrato',
    () async {
      expect(await updater.refresh(), PriceGuideRefreshOutcome.deferred);
      expect(http.requests, isEmpty);
      expect((await settings.priceGuideMeta()).lastAttempt, isNull);

      // Senza rete: idem.
      network.kind = NetworkKind.none;
      expect(await updater.refresh(), PriceGuideRefreshOutcome.deferred);
      expect(http.requests, isEmpty);
    },
  );

  test('rete mobile con consenso: scarica', () async {
    await settings.savePriceGuideOnMobileData(allowed: true);
    expect(await settings.priceGuideOnMobileData(), isTrue);
    expect(await updater.refresh(), PriceGuideRefreshOutcome.updated);
    expect(http.requests, hasLength(1));
  });

  test(
    'Wi-Fi: scarica; "Aggiorna ora" (force) scarica anche su mobile',
    () async {
      network.kind = NetworkKind.unmetered;
      expect(await updater.refresh(), PriceGuideRefreshOutcome.updated);
      // Una volta al giorno: il secondo controllo automatico non scarica.
      expect(await updater.refresh(), PriceGuideRefreshOutcome.skipped);
      network.kind = NetworkKind.metered;
      expect(
        await updater.refresh(force: true),
        PriceGuideRefreshOutcome.updated,
      );
      expect(http.requests, hasLength(2));
    },
  );

  test(
    'aggiornamento automatico: al ritorno del Wi-Fi e al consenso',
    () async {
      final auto = PriceGuideAutoRefresh(
        updater: updater,
        network: network,
        settings: settings,
      )..start();
      addTearDown(auto.stop);
      await pumpEventQueue();
      expect(http.requests, isEmpty, reason: 'avvio su rete mobile');

      network.kind = NetworkKind.unmetered;
      await pumpEventQueue();
      expect(http.requests, hasLength(1), reason: 'tornato il Wi-Fi');

      // Il giorno dopo, su rete mobile: parte appena l'utente lo consente.
      clock.now = clock.now.add(const Duration(days: 1, minutes: 1));
      network.kind = NetworkKind.metered;
      await pumpEventQueue();
      expect(http.requests, hasLength(1));
      await settings.savePriceGuideOnMobileData(allowed: true);
      await pumpEventQueue();
      expect(http.requests, hasLength(2));
    },
  );

  group('"Aggiorna ora" con un controllo automatico in corso', () {
    test('rimandato (rete mobile): scarica comunque', () async {
      final gate = Completer<bool>();
      final updater = PriceGuideUpdater(
        dao: PricingDao(db),
        settings: settings,
        client: CardmarketPriceGuideClient(Dio()..httpClientAdapter = http),
        clock: clock.call,
        automaticDownloadAllowed: () => gate.future,
      );
      final auto = updater.refresh();
      await pumpEventQueue();
      final manual = updater.refresh(force: true);
      gate.complete(false);
      expect(await auto, PriceGuideRefreshOutcome.deferred);
      expect(await manual, PriceGuideRefreshOutcome.updated);
      expect(http.requests, hasLength(1));
    });

    test('saltato (già aggiornato oggi): scarica comunque', () async {
      await settings.savePriceGuideMeta(
        PriceGuideMeta(lastSuccess: clock.now, lastAttempt: clock.now),
      );
      network.kind = NetworkKind.unmetered;
      final auto = updater.refresh();
      final manual = updater.refresh(force: true);
      expect(await auto, PriceGuideRefreshOutcome.skipped);
      expect(await manual, PriceGuideRefreshOutcome.updated);
      expect(http.requests, hasLength(1));
    });

    test('download automatico già partito: lo condivide', () async {
      network.kind = NetworkKind.unmetered;
      final results = await Future.wait([
        updater.refresh(),
        updater.refresh(force: true),
        updater.refresh(),
      ]);
      expect(results, everyElement(PriceGuideRefreshOutcome.updated));
      expect(http.requests, hasLength(1));
    });

    test('controllo automatico fallito: riprova il download', () async {
      network.kind = NetworkKind.unmetered;
      var calls = 0;
      final failingOnce = FakeHttpAdapter((options) {
        if (calls++ == 0) {
          throw DioException.connectionError(
            requestOptions: options,
            reason: 'rete assente',
          );
        }
        return chunkedBody(
          readPriceGuideFixture(),
          headers: {
            'content-type': ['application/json'],
          },
        );
      });
      final updater = PriceGuideUpdater(
        dao: PricingDao(db),
        settings: settings,
        client: CardmarketPriceGuideClient(
          Dio()..httpClientAdapter = failingOnce,
        ),
        clock: clock.call,
        automaticDownloadAllowed: () async => true,
      );
      final auto = updater.refresh();
      final manual = updater.refresh(force: true);
      await expectLater(auto, throwsA(isA<DioException>()));
      expect(await manual, PriceGuideRefreshOutcome.updated);
      expect(failingOnce.requests, hasLength(2));
      expect((await settings.priceGuideMeta()).lastError, isNull);
    });
  });

  test('controllo automatico che fallisce: nessuna eccezione, riprova al '
      'cambio di rete solo dopo l\'attesa della politica', () async {
    network.kind = NetworkKind.unmetered;
    final failing = FakeHttpAdapter(
      (options) => throw DioException.connectionError(
        requestOptions: options,
        reason: 'rete assente',
      ),
    );
    final updater = PriceGuideUpdater(
      dao: PricingDao(db),
      settings: settings,
      client: CardmarketPriceGuideClient(Dio()..httpClientAdapter = failing),
      clock: clock.call,
      automaticDownloadAllowed: () =>
          priceGuideDownloadAllowed(network, settings),
    );
    final auto = PriceGuideAutoRefresh(
      updater: updater,
      network: network,
      settings: settings,
    );
    expect(await auto.check(), isNull);
    expect(failing.requests, hasLength(1));
    expect((await settings.priceGuideMeta()).lastError, isNotNull);
    // Subito dopo un errore la politica aspetta un'ora.
    expect(await auto.check(), PriceGuideRefreshOutcome.skipped);
    expect(failing.requests, hasLength(1));
  });

  test('stop(): niente più controlli ai cambi di rete', () async {
    final auto = PriceGuideAutoRefresh(
      updater: updater,
      network: network,
      settings: settings,
    )..start();
    await pumpEventQueue();
    auto.stop();
    network.kind = NetworkKind.unmetered;
    await settings.savePriceGuideOnMobileData(allowed: true);
    await pumpEventQueue();
    expect(http.requests, isEmpty);
  });

  test(
    'errori degli stream di rete: ignorati, il controllo continua',
    () async {
      final changes = StreamController<NetworkKind>.broadcast();
      addTearDown(changes.close);
      final auto = PriceGuideAutoRefresh(
        updater: updater,
        network: _StreamNetwork(network, changes.stream),
        settings: settings,
      )..start();
      addTearDown(auto.stop);
      await pumpEventQueue();
      changes.addError(StateError('plugin assente'));
      await pumpEventQueue();
      network.kind = NetworkKind.unmetered;
      changes.add(NetworkKind.unmetered);
      await pumpEventQueue();
      expect(http.requests, hasLength(1));
    },
  );

  test('tipo di rete da connectivity_plus', () {
    NetworkKind kind(List<ConnectivityResult> r) =>
        ConnectivityNetworkStatus.kindOf(r);
    expect(kind([ConnectivityResult.wifi]), NetworkKind.unmetered);
    expect(kind([ConnectivityResult.ethernet]), NetworkKind.unmetered);
    expect(
      kind([ConnectivityResult.mobile, ConnectivityResult.wifi]),
      NetworkKind.unmetered,
    );
    expect(kind([ConnectivityResult.mobile]), NetworkKind.metered);
    expect(kind([ConnectivityResult.vpn]), NetworkKind.metered);
    expect(kind([ConnectivityResult.none]), NetworkKind.none);
    expect(kind(const []), NetworkKind.none);
  });
}

/// [NetworkStatus] con lo stato di [base] e i cambi da [changesStream].
class _StreamNetwork implements NetworkStatus {
  _StreamNetwork(this.base, this.changesStream);

  final NetworkStatus base;
  final Stream<NetworkKind> changesStream;

  @override
  Future<NetworkKind> current() => base.current();

  @override
  Stream<NetworkKind> changes() => changesStream;
}
