@Tags(['golden'])
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:mtg_scanner/core/di/providers.dart';
import 'package:mtg_scanner/core/domain/domain.dart';
import 'package:mtg_scanner/core/router/routes.dart';
import 'package:mtg_scanner/features/ai/application/deck_ideas_controller.dart';
import 'package:mtg_scanner/features/ai/presentation/deck_idea_detail_screen.dart';
import 'package:mtg_scanner/features/ai/presentation/deck_ideas_screen.dart';
import 'package:mtg_scanner/features/ai/presentation/openrouter_connect_screen.dart';

import '../../fakes/fakes.dart';

void main() {
  testWidgets('Idee di mazzo (mockup p. 10)', (tester) async {
    usePhoneSurface(tester);
    await pumpTestApp(tester, initialLocation: AppRoutes.aiIdeas);
    await expectLater(
      find.byType(DeckIdeasScreen),
      matchesGoldenFile('goldens/deck_ideas.png'),
    );
  });

  testWidgets('Collega OpenRouter (mockup p. 11)', (tester) async {
    usePhoneSurface(tester);
    await pumpTestApp(
      tester,
      initialLocation: AppRoutes.aiConnect,
      overrides: [
        aiConnectionServiceProvider.overrideWith(
          (ref) => FakeAiConnectionService(connected: false),
        ),
      ],
    );
    await expectLater(
      find.byType(OpenRouterConnectScreen),
      matchesGoldenFile('goldens/openrouter_connect.png'),
    );
  });

  testWidgets('Dettaglio idea', (tester) async {
    usePhoneSurface(tester);
    const idea = DeckIdea(
      id: 'g1',
      title: "Atraxa, Praetors' Voice",
      commanderName: "Atraxa, Praetors' Voice",
      colors: [MtgColor.white, MtgColor.blue, MtgColor.black, MtgColor.green],
      theme: 'Proliferare e controllo',
      note: 'Hai già 3 carte. Deepglow Skate ci starebbe bene.',
      cards: [
        DeckEntryDraft(
          cardName: "Atraxa, Praetors' Voice",
          section: DeckSection.commander,
        ),
        DeckEntryDraft(cardName: 'Rhystic Study'),
        DeckEntryDraft(cardName: 'Deepglow Skate'),
        DeckEntryDraft(cardName: 'The Chain Veil'),
        DeckEntryDraft(cardName: 'Evolution Sage'),
        DeckEntryDraft(cardName: 'Sol Ring'),
      ],
      completion: DeckCompletion(requiredCount: 6, ownedCount: 3),
    );
    await pumpTestApp(
      tester,
      initialLocation: AppRoutes.aiIdea('g1'),
      overrides: [
        deckIdeaRegistryProvider.overrideWithValue({'g1': idea}),
      ],
    );
    await expectLater(
      find.byType(DeckIdeaDetailScreen),
      matchesGoldenFile('goldens/deck_idea_detail.png'),
    );
  });
}
