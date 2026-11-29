import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/di/providers.dart';
import '../../../core/domain/domain.dart';

/// Stato della connessione OpenRouter (pill "OpenRouter collegato").
final aiStatusProvider = StreamProvider.autoDispose<AiConnectionStatus>(
  (ref) => ref.watch(aiConnectionServiceProvider).watchStatus(),
);

/// Carte possedute ("…con le tue 355 carte").
final aiOwnedCardCountProvider = StreamProvider.autoDispose<int>(
  (ref) => ref
      .watch(inventoryRepositoryProvider)
      .watchStats()
      .map((s) => s.totalCards),
);

/// Lista dei modelli per il selettore (consigliato per primo).
final aiModelsProvider = FutureProvider.autoDispose<List<AiModelInfo>>(
  (ref) => ref.watch(aiConnectionServiceProvider).models(),
);

/// Nome del modello scelto, `null` = "Consigliato". Se la lista non è
/// raggiungibile mostra l'id.
final aiSelectedModelNameProvider = FutureProvider.autoDispose<String?>((
  ref,
) async {
  final status = await ref.watch(aiStatusProvider.future);
  final id = status.modelId;
  if (id == null) return null;
  try {
    final models = await ref.watch(aiModelsProvider.future);
    for (final m in models) {
      if (m.id == id) return m.name;
    }
  } on Object {
    // rete assente: si mostra l'id
  }
  return id;
});
