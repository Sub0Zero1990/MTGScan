import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mtg_scanner/core/di/providers.dart';
import 'package:mtg_scanner/core/domain/domain.dart';
import 'package:mtg_scanner/core/router/routes.dart';
import 'package:mtg_scanner/features/decks/domain/moxfield.dart';
import 'package:mtg_scanner/features/decks/presentation/deck_detail_screen.dart';
import 'package:mtg_scanner/features/decks/presentation/deck_import_screen.dart';

import '../../fakes/fakes.dart';
import 'decks_test_helpers.dart';

void main() {
  const list = '''
Commander
1 Krenko, Mob Boss (DDT) 52
Deck
1 Goblin Warchief
1 Fulmine
1 Carta Inventata
Creato con: un sito
''';

  Future<ProviderContainer> pumpImport(
    WidgetTester tester, {
    String? text,
    List<Override> extra = const [],
  }) async {
    usePhoneSurface(tester);
    await pumpTestApp(
      tester,
      initialLocation: AppRoutes.deckImport(text),
      overrides: [
        deckRepositoryProvider.overrideWith(
          (ref) => FakeDeckRepository(decks: const [], entries: const []),
        ),
        ...realDeckOverrides(),
        ...extra,
      ],
    );
    return ProviderScope.containerOf(
      tester.element(find.byType(DeckImportScreen)),
    );
  }

  testWidgets('lista incollata: anteprima, righe e nomi non trovati, salva', (
    tester,
  ) async {
    final c = await pumpImport(tester, text: list);
    expect(find.byKey(const ValueKey('deck-import-preview')), findsOneWidget);
    expect(find.text('Mazzo importato'), findsOneWidget);
    expect(find.text('3 carte · Bracket 2 (stimato)'), findsOneWidget);
    expect(find.text('Comandante: Krenko, Mob Boss'), findsOneWidget);
    expect(
      find.text('1 carta non trovata nel catalogo (esclusa)'),
      findsOneWidget,
    );
    expect(find.text('Carta Inventata'), findsOneWidget);
    expect(find.text('1 riga non riconosciuta'), findsOneWidget);

    await tester.enterText(
      find.byKey(const ValueKey('deck-import-name')),
      'Goblin',
    );
    await tester.tap(find.byKey(const ValueKey('deck-import-save')));
    await tester.pumpAndSettle();

    final decks = await c.read(deckRepositoryProvider).getDecks();
    expect(decks.single.name, 'Goblin');
    expect(decks.single.format, DeckFormat.commander);
    expect(decks.single.bracket, 2);
    final entries = await c
        .read(deckRepositoryProvider)
        .getEntries(decks.single.id);
    expect(entries.map((e) => e.cardName), [
      'Krenko, Mob Boss',
      'Goblin Warchief',
      'Lightning Bolt',
    ]);
    expect(find.byType(DeckDetailScreen), findsOneWidget);
  });

  testWidgets('scelta del formato prima di salvare', (tester) async {
    final c = await pumpImport(tester, text: '4 Goblin Guide\n4 Lava Spike');
    await tester.tap(find.byKey(const ValueKey('deck-import-format-modern')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('deck-import-save')));
    await tester.pumpAndSettle();
    final deck = (await c.read(deckRepositoryProvider).getDecks()).single;
    expect(deck.format, DeckFormat.modern);
    expect(deck.bracket, isNull);
  });

  testWidgets('link Moxfield: import riuscito dal JSON', (tester) async {
    final json = jsonDecode(
      File('test/features/decks/fixtures/moxfield_deck_v3.json')
          .readAsStringSync(),
    );
    await pumpImport(
      tester,
      text: 'https://www.moxfield.com/decks/AbCdEf123_-x',
      extra: [
        deckImporterOverride(
          http: (a) => a.onGet(
            Moxfield.apiUri('AbCdEf123_-x').toString(),
            (s) => s.reply(200, json),
          ),
        ),
      ],
    );
    expect(find.text('Atraxa Superfriends'), findsOneWidget);
    expect(find.textContaining('7 carte'), findsOneWidget);
  });

  testWidgets('link Moxfield bloccato: errore e invito a incollare la lista', (
    tester,
  ) async {
    await pumpImport(
      tester,
      text: 'moxfield.com/decks/AbCdEf123_-x',
      extra: [
        deckImporterOverride(
          http: (a) => a.onGet(
            Moxfield.apiUri('AbCdEf123_-x').toString(),
            (s) => s.reply(403, '<html>Attention Required!</html>'),
          ),
        ),
      ],
    );
    expect(find.byKey(const ValueKey('deck-import-error')), findsOneWidget);
    expect(find.textContaining('incolla la lista'), findsOneWidget);
    expect(find.byKey(const ValueKey('deck-import-save')), findsNothing);

    // Si può incollare la lista nel campo e rileggerla.
    await tester.enterText(
      find.byKey(const ValueKey('deck-import-input')),
      '1 Sol Ring',
    );
    await tester.tap(find.byKey(const ValueKey('deck-import-read')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('deck-import-error')), findsNothing);
    expect(find.byKey(const ValueKey('deck-import-save')), findsOneWidget);
  });

  testWidgets('nessuna carta riconosciuta', (tester) async {
    await pumpImport(tester, text: 'ciao: come stai');
    expect(
      find.text('Nessuna carta riconosciuta: controlla la lista.'),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('deck-import-save')), findsNothing);
  });

  testWidgets('senza testo iniziale: campo vuoto', (tester) async {
    await pumpImport(tester);
    expect(find.text('Importa mazzo'), findsOneWidget);
    expect(find.byKey(const ValueKey('deck-import-preview')), findsNothing);
  });
}
