import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:meta/meta.dart';

import '../../../core/di/providers.dart';
import '../../../core/domain/domain.dart';
import 'pricing_rules.dart';

/// Valori attuali mostrati nella schermata Commissioni.
@immutable
class FeeSettingsData {
  const FeeSettingsData({
    required this.fees,
    required this.multipliers,
    required this.rules,
  });

  final FeeTable fees;
  final ConditionMultipliers multipliers;
  final PricingRules rules;
}

/// Lettura una tantum (la schermata è un modulo: non si aggiorna mentre
/// l'utente scrive).
final feeSettingsDataProvider = FutureProvider.autoDispose<FeeSettingsData>((
  ref,
) async {
  final fees = ref.watch(feeCalculatorProvider);
  final prices = ref.watch(priceServiceProvider);
  final settings = ref.watch(pricingSettingsProvider);
  return FeeSettingsData(
    fees: await fees.currentTable(),
    multipliers: await firstValue(prices.watchConditionMultipliers()),
    rules: await settings.rules(),
  );
});

/// Primo valore di uno stream che non termina, **senza attendere** la
/// cancellazione dell'abbonamento: `Stream.first` la attende, e con stream
/// il cui `onCancel` non completa subito (es. `ValueStore.watch` dei fake)
/// resterebbe in sospeso.
Future<T> firstValue<T>(Stream<T> stream) {
  final completer = Completer<T>();
  late final StreamSubscription<T> sub;
  sub = stream.listen(
    (value) {
      if (completer.isCompleted) return;
      completer.complete(value);
      unawaited(sub.cancel());
    },
    onError: (Object e, StackTrace s) {
      if (!completer.isCompleted) completer.completeError(e, s);
    },
    onDone: () {
      if (!completer.isCompleted) {
        completer.completeError(StateError('Stream senza valori'));
      }
    },
  );
  return completer.future;
}

/// Salva le tre parti della schermata Commissioni.
Future<void> saveFeeSettings(WidgetRef ref, FeeSettingsData data) async {
  await ref.read(feeCalculatorProvider).saveTable(data.fees);
  await ref
      .read(priceServiceProvider)
      .saveConditionMultipliers(data.multipliers);
  await ref.read(pricingSettingsProvider).saveRules(data.rules);
}
