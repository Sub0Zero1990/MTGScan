import 'dart:async';

import '../contracts/contracts.dart';
import '../domain/domain.dart';
import '../utils/streams.dart';

/// Connessione OpenRouter finta (default: collegata, modello consigliato).
class FakeAiConnectionService implements AiConnectionService {
  FakeAiConnectionService({bool connected = true})
    : _status = ValueStore(AiConnectionStatus(connected: connected));

  final ValueStore<AiConnectionStatus> _status;

  static const List<AiModelInfo> demoModels = [
    AiModelInfo(
      id: 'demo/recommended',
      name: 'Consigliato',
      contextLength: 128000,
      recommended: true,
    ),
    AiModelInfo(id: 'demo/fast', name: 'Veloce ed economico'),
  ];

  @override
  Stream<AiConnectionStatus> watchStatus() => _status.watch();

  @override
  Future<AiConnectionStatus> status() async => _status.value;

  @override
  Future<void> connect() async =>
      _status.update((s) => s.copyWith(connected: true));

  @override
  Future<void> disconnect() async =>
      _status.update((s) => s.copyWith(connected: false));

  @override
  Future<List<AiModelInfo>> models() async => demoModels;

  @override
  Future<void> selectModel(String? modelId) async =>
      _status.update((s) => s.copyWith(modelId: modelId));
}

/// Idee di mazzo fisse, come nel mockup (pagina 10).
class FakeAiDeckAdvisor implements AiDeckAdvisor {
  static DeckCompletion _c(int owned, int cents, {int listed = 0}) =>
      DeckCompletion(
        requiredCount: 100,
        ownedCount: owned,
        costByMarketplace: {Marketplace.cardmarket: Money(cents)},
        ownedButListed: listed,
      );

  static final List<DeckIdea> demoIdeas = [
    DeckIdea(
      id: 'demo-idea-tatyova',
      title: 'Tatyova, Benthic Druid',
      commanderName: 'Tatyova, Benthic Druid',
      colors: const [MtgColor.blue, MtgColor.green],
      theme: 'Terre e pescate',
      note: 'Hai già 68 carte. 9 sono negli annunci: conviene tenerle.',
      completion: _c(68, 2460, listed: 9),
    ),
    DeckIdea(
      id: 'demo-idea-zada',
      title: 'Zada, Hedron Grinder',
      commanderName: 'Zada, Hedron Grinder',
      colors: const [MtgColor.red],
      theme: 'Goblin e magie a bersaglio',
      note: 'Hai già 61 carte, quasi tutte comuni destinate al lotto bulk.',
      completion: _c(61, 1890),
    ),
    DeckIdea(
      id: 'demo-idea-teysa',
      title: 'Teysa Karlov',
      commanderName: 'Teysa Karlov',
      colors: const [MtgColor.white, MtgColor.black],
      theme: 'Sacrifici e pedine',
      note: 'Hai già 57 carte. Smothering Tithe ci starebbe bene.',
      completion: _c(57, 3120),
    ),
  ];

  @override
  Future<List<DeckIdea>> suggestIdeas(DeckIdeaRequest request) async {
    final max = request.maxCostToComplete;
    return demoIdeas
        .where((i) => i.format == request.format)
        .where(
          (i) =>
              max == null || (i.completion.cheapestCost ?? Money.zero) <= max,
        )
        .take(request.count)
        .toList();
  }
}
