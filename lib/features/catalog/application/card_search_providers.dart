import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/di/providers.dart';
import '../../../core/domain/domain.dart';
import '../../../core/utils/text.dart';

/// I servizi di catalogo gestiscono già i retry HTTP: niente retry
/// automatici di Riverpod sopra (eviterebbero richieste ripetute a Scryfall).
Duration? _noRetry(int retryCount, Object error) => null;

/// Nomi oracle suggeriti per il testo digitato (fuzzy, anche nomi stampati).
final catalogNameSuggestionsProvider = FutureProvider.autoDispose
    .family<List<String>, String>((ref, query) async {
      if (normalizeCardName(query).isEmpty) return const [];
      return ref
          .watch(catalogRepositoryProvider)
          .suggestNames(query, limit: 12);
    }, retry: _noRetry);

/// Stampe di un nome oracle, dalla più recente.
final catalogPrintsOfNameProvider = FutureProvider.autoDispose
    .family<List<CardPrint>, String>(
      (ref, name) => ref.watch(catalogRepositoryProvider).printsOfName(name),
      retry: _noRetry,
    );
