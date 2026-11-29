import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/di/providers.dart';
import '../../../core/domain/domain.dart';
import '../../../core/l10n/delegates.dart';
import '../data/deck_idea_validator.dart';
import '../l10n/generated/ai_l10n.dart';

/// Budget del filtro "Fino a 30 €".
const Money kAiBudgetFilter = Money.euro(30);

/// Età massima delle idee in cache prima di chiederne di nuove.
const Duration kAiIdeasCacheMaxAge = Duration(days: 7);

/// Filtri e risultato della schermata Idee di mazzo.
class DeckIdeasState {
  const DeckIdeasState({
    this.format = DeckFormat.commander,
    this.budget = false,
    this.question,
    this.ideas = const AsyncLoading(),
  });

  final DeckFormat format;

  /// Filtro "Fino a 30 €".
  final bool budget;

  /// Domanda libera ("draghi sotto i 20 €"), `null` = idee generiche.
  final String? question;
  final AsyncValue<List<DeckIdea>> ideas;

  DeckIdeaRequest get request => DeckIdeaRequest(
    format: format,
    maxCostToComplete: budget ? kAiBudgetFilter : null,
    prompt: question,
  );

  DeckIdeasState copyWith({
    DeckFormat? format,
    bool? budget,
    String? Function()? question,
    AsyncValue<List<DeckIdea>>? ideas,
  }) => DeckIdeasState(
    format: format ?? this.format,
    budget: budget ?? this.budget,
    question: question == null ? this.question : question(),
    ideas: ideas ?? this.ideas,
  );
}

/// Ultime idee mostrate, per aprire il dettaglio senza rileggere la cache
/// (serve anche con idee che non passano dal DB, es. i fake).
final deckIdeaRegistryProvider = Provider<Map<String, DeckIdea>>((ref) => {});

final deckIdeasControllerProvider =
    NotifierProvider.autoDispose<DeckIdeasController, DeckIdeasState>(
      DeckIdeasController.new,
    );

/// Carica le idee: prima la cache `ai_deck_ideas` (con possesso e costo
/// ricalcolati in locale), altrimenti chiede all'IA. Le domande libere e
/// "Nuove idee" interrogano sempre l'IA.
class DeckIdeasController extends Notifier<DeckIdeasState> {
  int _generation = 0;
  bool _started = false;

  AiL10n get _l10n => lookupAiL10n(kAppLocale);

  @override
  DeckIdeasState build() => const DeckIdeasState();

  /// Primo caricamento (chiamato quando OpenRouter risulta collegato).
  Future<void> start() async {
    if (_started) return;
    _started = true;
    await _load();
  }

  Future<void> setFormat(DeckFormat format) async {
    if (format == state.format) return;
    state = state.copyWith(format: format);
    await _load();
  }

  Future<void> toggleBudget() async {
    state = state.copyWith(budget: !state.budget);
    await _load();
  }

  /// Campo "Chiedi…". Testo vuoto = torna alle idee generiche.
  Future<void> ask(String text) async {
    final q = text.trim();
    state = state.copyWith(question: () => q.isEmpty ? null : q);
    await _load(force: q.isNotEmpty);
  }

  Future<void> clearQuestion() => ask('');

  /// "Nuove idee" / riprova dopo un errore.
  Future<void> refresh({bool force = true}) => _load(force: force);

  Future<void> _load({bool force = false}) async {
    _started = true;
    final generation = ++_generation;
    final request = state.request;
    state = state.copyWith(ideas: const AsyncLoading());
    final result = await AsyncValue.guard(() async {
      if (!force && request.prompt == null) {
        final cached = await _fromCache(request);
        if (cached != null) return cached;
      }
      return ref.read(aiDeckAdvisorProvider).suggestIdeas(request);
    });
    if (!ref.mounted || generation != _generation) return;
    if (result case AsyncData(:final value)) {
      final registry = ref.read(deckIdeaRegistryProvider);
      for (final idea in value) {
        registry[idea.id] = idea;
      }
    }
    state = state.copyWith(ideas: result);
  }

  Future<List<DeckIdea>?> _fromCache(DeckIdeaRequest request) async {
    final cached = await ref
        .read(deckIdeaStoreProvider)
        .latestFor(
          request,
          now: ref.read(clockProvider)(),
          maxAge: kAiIdeasCacheMaxAge,
        );
    if (cached == null || cached.ideas.isEmpty) return null;
    final completion = ref.read(deckCompletionServiceProvider);
    final ideas = <DeckIdea>[];
    for (final idea in cached.ideas) {
      final fresh = idea.cards.isEmpty
          ? idea
          : withFreshCompletion(
              _l10n,
              idea,
              await completion.completionFor(idea.cards),
            );
      final max = request.maxCostToComplete;
      final cost = fresh.completion.cheapestCost;
      if (max != null &&
          !fresh.completion.ownsAll &&
          (cost == null || cost > max)) {
        continue;
      }
      ideas.add(fresh);
    }
    ideas.sort(
      (a, b) => b.completion.ownedCount.compareTo(a.completion.ownedCount),
    );
    return ideas.isEmpty ? null : ideas;
  }
}

/// Un'idea per id (dettaglio): dalle ultime mostrate o dalla cache, con il
/// completamento ricalcolato in locale.
final deckIdeaProvider = FutureProvider.autoDispose.family<DeckIdea?, String>((
  ref,
  ideaId,
) async {
  final idea =
      ref.read(deckIdeaRegistryProvider)[ideaId] ??
      await ref.read(deckIdeaStoreProvider).byId(ideaId);
  if (idea == null || idea.cards.isEmpty) return idea;
  final fresh = await ref
      .read(deckCompletionServiceProvider)
      .completionFor(idea.cards);
  return withFreshCompletion(lookupAiL10n(kAppLocale), idea, fresh);
});
