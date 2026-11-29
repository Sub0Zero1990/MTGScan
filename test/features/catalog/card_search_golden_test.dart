@Tags(['golden'])
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mtg_scanner/features/catalog/presentation/card_search_screen.dart';

import '../../fakes/fakes.dart';

void main() {
  testWidgets('ricerca: suggerimenti per un titolo OCR con errori', (
    tester,
  ) async {
    usePhoneSurface(tester);
    await pumpLocalized(
      tester,
      const CardSearchScreen(initialQuery: 'Rhystic Studv', selectMode: true),
    );
    await expectLater(
      find.byType(CardSearchScreen),
      matchesGoldenFile('goldens/card_search_suggestions.png'),
    );
  });

  testWidgets('ricerca: scelta della stampa', (tester) async {
    usePhoneSurface(tester);
    await pumpLocalized(
      tester,
      const CardSearchScreen(initialQuery: 'Rhystic Study', selectMode: true),
    );
    await tester.tap(find.byKey(const ValueKey('catalog-name-Rhystic Study')));
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(CardSearchScreen),
      matchesGoldenFile('goldens/card_search_prints.png'),
    );
  });
}
