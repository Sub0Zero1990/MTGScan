// OWNER: WP-D (prezzi e commissioni).
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/pricing/application/price_guide_auto_refresh.dart';
import '../../features/pricing/data/aggregated_price_service.dart';
import '../../features/pricing/data/cardmarket_price_guide_client.dart';
import '../../features/pricing/data/drift_fee_calculator.dart';
import '../../features/pricing/data/price_guide_updater.dart';
import '../../features/pricing/data/pricing_dao.dart';
import '../../features/pricing/data/pricing_settings.dart';
import '../contracts/contracts.dart';
import 'catalog_providers.dart';
import 'core_providers.dart';
import 'marketplace_providers.dart';

/// Prezzi reali: Scryfall (via catalogo) + price guide Cardmarket +
/// marketplace CardTrader (via `CardTraderClient` di WP-E).
final priceServiceProvider = Provider<PriceService>(
  (ref) => AggregatedPriceService(
    dao: ref.watch(pricingDaoProvider),
    settings: ref.watch(pricingSettingsProvider),
    cardTrader: ref.watch(cardTraderClientProvider),
    catalog: ref.watch(catalogRepositoryProvider),
    guideUpdater: ref.watch(priceGuideUpdaterProvider),
    clock: ref.watch(clockProvider),
  ),
);

/// Commissioni reali sulla tabella `marketplace_fees`.
final feeCalculatorProvider = Provider<FeeCalculator>(
  (ref) => DriftFeeCalculator(
    dao: ref.watch(pricingDaoProvider),
    settings: ref.watch(pricingSettingsProvider),
    clock: ref.watch(clockProvider),
  ),
);

// --- Provider aggiuntivi di WP-D (non fanno parte dei contratti) ----------

final pricingDaoProvider = Provider<PricingDao>(
  (ref) => PricingDao(ref.watch(appDatabaseProvider)),
);

/// Impostazioni `pricing.*` (moltiplicatori, regole di prezzo, price guide).
final pricingSettingsProvider = Provider<PricingSettings>(
  (ref) => PricingSettings(ref.watch(settingsStoreProvider)),
);

/// Client HTTP del price guide (override nei test d'integrazione: nessuna
/// rete).
final cardmarketPriceGuideClientProvider = Provider<CardmarketPriceGuideClient>(
  (ref) => CardmarketPriceGuideClient.standard(),
);

/// Download del price guide. Gli aggiornamenti automatici (avvio, richieste
/// di prezzi, ritorno del Wi-Fi) partono solo su Wi-Fi, o su rete mobile se
/// l'utente lo consente; "Aggiorna ora" (`force`) scarica sempre.
final priceGuideUpdaterProvider = Provider<PriceGuideUpdater>((ref) {
  final settings = ref.watch(pricingSettingsProvider);
  final network = ref.watch(networkStatusProvider);
  return PriceGuideUpdater(
    dao: ref.watch(pricingDaoProvider),
    settings: settings,
    client: ref.watch(cardmarketPriceGuideClientProvider),
    clock: ref.watch(clockProvider),
    automaticDownloadAllowed: () =>
        priceGuideDownloadAllowed(network, settings),
  );
});

/// Controllo periodico del price guide in background (WP-H): tenuto vivo da
/// `backgroundServicesProvider` alla radice dell'app.
final priceGuideAutoRefreshProvider = Provider<PriceGuideAutoRefresh>((ref) {
  final auto = PriceGuideAutoRefresh(
    updater: ref.watch(priceGuideUpdaterProvider),
    network: ref.watch(networkStatusProvider),
    settings: ref.watch(pricingSettingsProvider),
  )..start();
  ref.onDispose(auto.stop);
  return auto;
});
