import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/contracts/contracts.dart';
import '../../../core/di/providers.dart';
import '../../../core/domain/domain.dart';
import '../../../core/utils/streams.dart';

/// Nome del saluto ("Ciao Davide"), da `SettingsKeys.userName`.
final homeUserNameProvider = StreamProvider.autoDispose<String?>(
  (ref) => ref
      .watch(settingsStoreProvider)
      .watchString(SettingsKeys.userName)
      .map((n) => n == null || n.trim().isEmpty ? null : n.trim()),
);

/// Strategia di prezzo corrente (`SettingsKeys.defaultPricingStrategy`,
/// default Mercato).
PricingStrategy parseStrategy(String? name) => PricingStrategy.values
    .firstWhere((s) => s.name == name, orElse: () => PricingStrategy.market);

/// Piano annunci per la card gialla "Pronte da vendere": totale e numero di
/// copie con prezzo suggerito, al netto della protezione mazzi (stesso
/// calcolo della schermata Annunci). Segue la strategia scelta.
final homeSellPlanProvider = StreamProvider.autoDispose<SellPlan>((ref) {
  final settings = ref.watch(settingsStoreProvider);
  final planner = ref.watch(listingPlannerProvider);
  return settings
      .watchString(SettingsKeys.defaultPricingStrategy)
      .map(parseStrategy)
      .distinct()
      .switchMap(planner.watchPlan);
});
