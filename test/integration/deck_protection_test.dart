import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mtg_scanner/core/di/providers.dart';
import 'package:mtg_scanner/core/fakes/fakes.dart';
import 'package:mtg_scanner/core/router/app_router.dart';
import 'package:mtg_scanner/core/router/routes.dart';
import 'package:mtg_scanner/features/decks/presentation/deck_import_screen.dart';
import 'package:mtg_scanner/features/inventory/data/drift_inventory_repository.dart';

import '../helpers/integration.dart';

Map<String, Object?> _catalogFixture(String name) => (jsonDecode(
  File('test/features/catalog/fixtures/$name').readAsStringSync(),
) as Map).cast<String, Object?>();

String? _homeToSell(WidgetTester tester) => tester
    .widget<Text>(
      find
          .descendant(
            of: find.byKey(const ValueKey('home-stat-toSell')),
            matching: find.byType(Text),
          )
          .first,
    )
    .data;

/// Flusso 2 (WP-H): import di un mazzo incollato → protezione delle carte
/// → esclusione dal piano annunci, sul grafo reale (catalogo Scryfall con
/// fixture registrate, Drift in memoria).
void main() {
  testWidgets('import mazzo → protezione → esclusa dagli annunci', (
    tester,
  ) async {
    final env = IntegrationEnv();
    // Catalogo: indice dei nomi e `cards/collection` da fixture Scryfall
    // vere (Rhystic Study WOT 25, Sol Ring TRC 499).
    env.scryfall
      ..on(
        'GET',
        '/catalog/card-names',
        (_) => HttpReply(_catalogFixture('card_names_trimmed.json')),
      )
      ..on('POST', '/cards/collection', (options) {
        final wanted = {
          for (final id in ((options.data as Map)['identifiers'] as List))
            (id as Map)['name'],
        };
        final all = (_catalogFixture('collection.json')['data']! as List)
            .cast<Map<String, Object?>>();
        return HttpReply({
          'object': 'list',
          'not_found': const <Object>[],
          'data': [
            for (final c in all)
              if (wanted.contains(c['name']) &&
                  (c['set'] == 'wot' || c['name'] != 'Rhystic Study'))
                c,
          ],
        });
      });

    // Inventario: una Rhystic Study e due Sol Ring da vendere, più una
    // carta che nessun mazzo usa.
    final inventory = DriftInventoryRepository(
      env.db,
      clock: () => DemoData.now,
    );
    await inventory.addItem(draftOf(DemoData.rhysticStudy));
    await inventory.addItem(draftOf(DemoData.solRing, quantity: 2));
    await inventory.addItem(draftOf(DemoData.smotheringTithe));

    const list = '1 Rhystic Study\n1 Sol Ring\n';
    await env.pumpApp(tester, initialLocation: AppRoutes.deckImport(list));
    final container = ProviderScope.containerOf(
      tester.element(find.byType(DeckImportScreen)),
    );
    expect(find.byKey(const ValueKey('deck-import-preview')), findsOneWidget);
    expect(
      find.textContaining('non trovata nel catalogo'),
      findsNothing,
      reason: 'entrambi i nomi risolti dal catalogo reale',
    );
    await tester.enterText(
      find.byKey(const ValueKey('deck-import-name')),
      'Control',
    );
    await tester.tap(find.byKey(const ValueKey('deck-import-save')));
    await tester.pumpAndSettle();

    final deck =
        (await container.read(deckRepositoryProvider).getDecks()).single;
    expect(deck.name, 'Control');
    expect(deck.protectCards, isTrue);
    // Le copie "Da vendere" restano tali: le protegge il piano annunci.
    expect(
      await container.read(deckRepositoryProvider).protectedRequirements(),
      hasLength(2),
    );

    // Annunci: Rhystic esclusa, una Sol Ring tenuta per il mazzo, la terza
    // carta in vendita.
    container.read(appRouterProvider).go(AppRoutes.listings);
    await tester.pumpAndSettle();
    expect(find.text('Serve ad Control'), findsOneWidget);
    expect(find.text('1 copia tenuta per Control'), findsOneWidget);
    expect(find.text('2 carte pronte'), findsOneWidget);

    // Home: card gialla e contatore "Da vendere" contano le stesse copie
    // (al netto della Rhystic esclusa e della Sol Ring trattenuta).
    container.read(appRouterProvider).go(AppRoutes.home);
    await tester.pumpAndSettle();
    expect(find.text('2 carte con prezzo suggerito'), findsOneWidget);
    expect(_homeToSell(tester), '2');
    container.read(appRouterProvider).go(AppRoutes.listings);
    await tester.pumpAndSettle();

    // Export per Cardmarket: la carta protetta non c'è.
    await tester.tap(find.text('Esporta file per Cardmarket'));
    await tester.pumpAndSettle();
    final csv = env.sharer.shared.single.content;
    expect(csv, isNot(contains('${DemoData.rhysticStudy.cardmarketId};')));
    expect(csv, contains('${DemoData.solRing.cardmarketId};1;'));

    // Protezione disattivata: la carta torna in vendita.
    await container
        .read(deckRepositoryProvider)
        .updateDeck(deck.copyWith(protectCards: false));
    await tester.pumpAndSettle();
    expect(find.text('Serve ad Control'), findsNothing);
    expect(find.text('4 carte pronte'), findsOneWidget);
    container.read(appRouterProvider).go(AppRoutes.home);
    await tester.pumpAndSettle();
    expect(find.text('4 carte con prezzo suggerito'), findsOneWidget);
    expect(_homeToSell(tester), '4');

    expect(env.cardTrader.requests, isEmpty);
    await env.dispose(tester);
  });
}
