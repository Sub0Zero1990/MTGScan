import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/contracts/contracts.dart';
import '../../../core/di/providers.dart';
import '../../../core/domain/domain.dart';
import 'order_sync_service.dart';

/// Strategia selezionata nella schermata Annunci (persistita in
/// `SettingsKeys.defaultPricingStrategy`).
class ListingsStrategyNotifier extends Notifier<PricingStrategy> {
  @override
  PricingStrategy build() {
    unawaited(_restore());
    return PricingStrategy.market;
  }

  Future<void> _restore() async {
    final saved = await ref
        .read(settingsStoreProvider)
        .getString(SettingsKeys.defaultPricingStrategy);
    final strategy = PricingStrategy.values
        .where((s) => s.name == saved)
        .firstOrNull;
    if (strategy != null && ref.mounted) state = strategy;
  }

  Future<void> select(PricingStrategy strategy) async {
    state = strategy;
    await ref
        .read(settingsStoreProvider)
        .setString(SettingsKeys.defaultPricingStrategy, strategy.name);
  }
}

final listingsStrategyProvider =
    NotifierProvider<ListingsStrategyNotifier, PricingStrategy>(
      ListingsStrategyNotifier.new,
    );

/// Piano annunci per una strategia.
final sellPlanProvider = StreamProvider.autoDispose
    .family<SellPlan, PricingStrategy>(
      (ref, strategy) => ref.watch(listingPlannerProvider).watchPlan(strategy),
    );

/// Vendite con il to-do "rimuovila dall'altro marketplace" ancora aperto.
final unresolvedSalesProvider = StreamProvider.autoDispose<List<SaleEvent>>(
  (ref) => ref.watch(salesRepositoryProvider).watchSales(unresolvedOnly: true),
);

/// Stato del collegamento CardTrader.
class CardTraderStatus {
  const CardTraderStatus({required this.connected, this.account});

  static const CardTraderStatus disconnected = CardTraderStatus(
    connected: false,
  );

  final bool connected;

  /// `null` se collegato ma `/info` non è raggiungibile ora.
  final CardTraderAccount? account;
}

class CardTraderStatusNotifier extends AsyncNotifier<CardTraderStatus> {
  CardTraderClient get _client => ref.read(cardTraderClientProvider);

  @override
  Future<CardTraderStatus> build() async {
    final client = ref.watch(cardTraderClientProvider);
    if (!await client.isConnected()) return CardTraderStatus.disconnected;
    try {
      return CardTraderStatus(connected: true, account: await client.info());
    } on Object {
      return const CardTraderStatus(connected: true);
    }
  }

  /// Verifica il token con `/info` e lo salva. Rilancia l'errore del
  /// client se il token non è valido o la rete non risponde.
  Future<CardTraderAccount> connect(String token) async {
    final account = await _client.connect(token);
    // Le vendite si leggono da qui in avanti (niente storico precedente).
    await ref
        .read(settingsStoreProvider)
        .setString(
          SettingsKeys.lastOrdersPoll,
          ref.read(clockProvider)().toUtc().toIso8601String(),
        );
    state = AsyncData(CardTraderStatus(connected: true, account: account));
    return account;
  }

  Future<void> disconnect() async {
    await _client.disconnect();
    state = const AsyncData(CardTraderStatus.disconnected);
  }
}

final cardTraderStatusProvider =
    AsyncNotifierProvider.autoDispose<
      CardTraderStatusNotifier,
      CardTraderStatus
    >(CardTraderStatusNotifier.new);

/// Polling periodico degli ordini finché il provider è vivo. WP-H lo tiene
/// attivo a livello di app (`ref.watch(orderPollingProvider)`); le
/// schermate eseguono invece un polling singolo all'apertura.
class OrderPolling {
  OrderPolling(this.service, {this.interval = const Duration(minutes: 15)});

  final OrderSyncService service;
  final Duration interval;
  Timer? _timer;

  void start() {
    _timer?.cancel();
    unawaited(pollSafely());
    _timer = Timer.periodic(interval, (_) => unawaited(pollSafely()));
  }

  void stop() {
    _timer?.cancel();
    _timer = null;
  }

  /// Polling che non lancia (rete assente, token revocato…).
  Future<OrderSyncResult?> pollSafely() async {
    try {
      return await service.poll();
    } on Object {
      return null;
    }
  }
}
