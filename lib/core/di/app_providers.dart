// OWNER: WP-H. Servizi in background tenuti vivi dalla radice dell'app.
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'marketplace_providers.dart';
import 'pricing_providers.dart';

/// Servizi che devono restare attivi finché l'app è aperta, osservati da
/// `MtgScannerApp`:
/// - polling degli ordini CardTrader ogni 15 minuti (vendite → to-do
///   "rimuovila da Cardmarket" anche senza aprire Annunci);
/// - aggiornamento del price guide Cardmarket (una volta al giorno, solo su
///   Wi-Fi salvo consenso per la rete mobile).
///
/// Nei test `baseTestOverrides()` lo sostituisce con un provider vuoto
/// (niente timer né rete); i test d'integrazione chiamano direttamente
/// `orderSyncServiceProvider` / `priceGuideAutoRefreshProvider`.
final backgroundServicesProvider = Provider<void>((ref) {
  ref
    ..watch(orderPollingProvider)
    ..watch(priceGuideAutoRefreshProvider);
});
