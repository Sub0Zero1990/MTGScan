import 'dart:async';

import '../../../core/platform/network_status.dart';
import '../data/price_guide_updater.dart';
import '../data/pricing_settings.dart';

/// Rete adatta al download **automatico** del price guide (~27 MB): sempre
/// su Wi-Fi/Ethernet, su rete mobile solo con "Consenti download su rete
/// mobile" attivo, mai senza rete.
Future<bool> priceGuideDownloadAllowed(
  NetworkStatus network,
  PricingSettings settings,
) async => switch (await network.current()) {
  NetworkKind.unmetered => true,
  NetworkKind.metered => settings.priceGuideOnMobileData(),
  NetworkKind.none => false,
};

/// Aggiornamento del price guide in background, tenuto vivo dalla radice
/// dell'app: controlla all'avvio, quando torna il Wi-Fi (o cambia la
/// connessione) e quando l'utente consente la rete mobile. La politica di
/// [PriceGuideUpdater] limita comunque il download a una volta al giorno;
/// gli errori vengono ignorati (restano i prezzi del giorno prima e il
/// ripiego Scryfall).
class PriceGuideAutoRefresh {
  PriceGuideAutoRefresh({
    required this.updater,
    required this.network,
    required this.settings,
  });

  final PriceGuideUpdater updater;
  final NetworkStatus network;
  final PricingSettings settings;
  final List<StreamSubscription<Object?>> _subs = [];

  void start() {
    unawaited(check());
    _subs
      ..add(
        network.changes().listen(
          (kind) {
            if (kind != NetworkKind.none) unawaited(check());
          },
          // Plugin di rete o DB non disponibili: nessun crash, al massimo
          // si perde un'occasione di aggiornare (resta il prossimo avvio).
          onError: (Object _) {},
        ),
      )
      ..add(
        settings.watchPriceGuideOnMobileData().skip(1).listen((allowed) {
          if (allowed) unawaited(check());
        }, onError: (Object _) {}),
      );
  }

  /// Un controllo (mai eccezioni).
  Future<PriceGuideRefreshOutcome?> check() async {
    try {
      return await updater.refresh();
    } on Object {
      return null;
    }
  }

  void stop() {
    for (final s in _subs) {
      unawaited(s.cancel());
    }
    _subs.clear();
  }
}
