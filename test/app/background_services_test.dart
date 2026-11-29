import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mtg_scanner/app.dart';
import 'package:mtg_scanner/core/di/providers.dart';
import 'package:mtg_scanner/core/fakes/fakes.dart';
import 'package:mtg_scanner/core/platform/network_status.dart';
import 'package:mtg_scanner/features/marketplace/application/order_sync_service.dart';
import 'package:mtg_scanner/features/pricing/data/price_guide_updater.dart';

import '../helpers/test_app.dart';

/// Polling ordini che conta le chiamate (nessuna rete, nessun DB).
class _CountingOrderSync extends OrderSyncService {
  _CountingOrderSync()
    : super(
        client: FakeCardTraderClient(),
        inventory: FakeInventoryRepository(),
        listings: FakeListingRepository(),
        sales: FakeSalesRepository(),
        settings: FakeSettingsStore(),
      );

  int polls = 0;

  @override
  Future<OrderSyncResult> poll() async {
    polls++;
    return OrderSyncResult.notConnected;
  }
}

/// Rete senza connessione che conta le letture e i listener dei cambi.
class _CountingNetwork implements NetworkStatus {
  int reads = 0;
  final StreamController<NetworkKind> _changes =
      StreamController<NetworkKind>.broadcast(sync: true);

  bool get hasListener => _changes.hasListener;

  void emit(NetworkKind kind) => _changes.add(kind);

  @override
  Future<NetworkKind> current() async {
    reads++;
    return NetworkKind.none;
  }

  @override
  Stream<NetworkKind> changes() => _changes.stream;
}

/// Override dei test **senza** quello che spegne i servizi in background:
/// qui si prova il provider vero di `lib/core/di/app_providers.dart`.
List<Override> _overridesWithRealBackground(List<Override> extra) {
  final all = mergeOverrides([
    ...baseTestOverrides(),
    ...fakeServiceOverrides(),
    ...extra,
  ]);
  return [
    for (final o in all)
      // ignore: invalid_use_of_visible_for_testing_member
      if (!identical(o.origin, backgroundServicesProvider)) o,
  ];
}

void main() {
  testWidgets('la radice avvia polling ordini e price guide una sola volta '
      'e li ferma quando l\'app viene smontata', (tester) async {
    final sync = _CountingOrderSync();
    final network = _CountingNetwork();
    // Stessa lista a ogni pump, come il `ProviderScope` costante di main.
    final overrides = _overridesWithRealBackground([
      orderSyncServiceProvider.overrideWithValue(sync),
      networkStatusProvider.overrideWithValue(network),
    ]);
    Widget app() =>
        ProviderScope(overrides: overrides, child: const MtgScannerApp());

    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    expect(sync.polls, 1, reason: 'polling all\'avvio');
    expect(network.reads, 1, reason: 'controllo del price guide all\'avvio');
    expect(network.hasListener, isTrue);

    // Ricostruire la radice non riavvia i servizi.
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    expect(sync.polls, 1);
    expect(network.reads, 1);

    // Ogni 15 minuti un polling.
    await tester.pump(const Duration(minutes: 15));
    expect(sync.polls, 2);
    await tester.pump(const Duration(minutes: 15));
    expect(sync.polls, 3);

    // Torna la rete: nuovo controllo del price guide.
    network.emit(NetworkKind.unmetered);
    await tester.pump();
    expect(network.reads, 2);

    // App smontata: timer cancellato e niente più ascolto della rete
    // (un `Timer.periodic` rimasto attivo farebbe fallire il test).
    await tester.pumpWidget(const SizedBox.shrink());
    for (var i = 0; i < 3; i++) {
      await tester.pump(const Duration(milliseconds: 1));
    }
    expect(network.hasListener, isFalse);
    await tester.pump(const Duration(hours: 1));
    expect(sync.polls, 3);
    expect(network.reads, 2);
  });

  test('primo avvio: DB vuoto, grafo reale, servizi in background senza '
      'rete né token', () async {
    // Grafo reale (niente fake dei servizi): SecureStore senza token e
    // nessuna rete. Avviare i servizi non deve lanciare eccezioni.
    final network = FixedNetworkStatus(NetworkKind.none);
    final container = ProviderContainer(
      overrides: [
        for (final o in mergeOverrides([
          ...baseTestOverrides(),
          secureStoreProvider.overrideWithValue(FakeSecureStore()),
          networkStatusProvider.overrideWithValue(network),
        ]))
          // ignore: invalid_use_of_visible_for_testing_member
          if (!identical(o.origin, backgroundServicesProvider)) o,
      ],
    );
    addTearDown(container.dispose);
    container.read(backgroundServicesProvider);
    final polling = container.read(orderPollingProvider);
    expect(
      (await polling.pollSafely())?.connected,
      isFalse,
      reason: 'CardTrader non collegato',
    );
    expect(
      await container.read(priceGuideAutoRefreshProvider).check(),
      PriceGuideRefreshOutcome.deferred,
      reason: 'rimandato senza rete, senza eccezioni',
    );
  });
}
