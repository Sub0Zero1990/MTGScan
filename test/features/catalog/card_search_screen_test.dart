import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mtg_scanner/core/di/providers.dart';
import 'package:mtg_scanner/core/domain/domain.dart';
import 'package:mtg_scanner/core/router/routes.dart';
import 'package:mtg_scanner/features/catalog/data/scryfall/scryfall_client.dart';
import 'package:mtg_scanner/features/catalog/presentation/card_search_screen.dart';

import '../../fakes/fakes.dart';

/// Catalogo finto con indice lento e/o rete assente.
class _ScriptedCatalog extends FakeCatalogRepository {
  _ScriptedCatalog({this.offline = false, this.indexRefresh});

  final bool offline;
  final Completer<void>? indexRefresh;

  static const _networkError = ScryfallException(
    status: null,
    code: 'network',
    details: 'offline',
  );

  @override
  Future<List<String>> suggestNames(String query, {int limit = 10}) =>
      offline ? Future.error(_networkError) : super.suggestNames(query);

  @override
  Future<void> refreshNameIndex({bool force = false}) =>
      indexRefresh?.future ?? Future.value();
}

void main() {
  testWidgets('stato iniziale: titolo, campo di ricerca, suggerimento', (
    tester,
  ) async {
    await pumpLocalized(tester, const CardSearchScreen());

    expect(find.text('Cerca carta'), findsOneWidget);
    expect(find.text('Nome della carta'), findsOneWidget);
    expect(
      find.text(
        'Scrivi il nome di una carta, anche in italiano o con qualche errore.',
      ),
      findsOneWidget,
    );
    expect(find.text("Aggiornamento dell'indice dei nomi…"), findsNothing);
  });

  testWidgets('digitando con un refuso compaiono i nomi; scelto il nome, '
      'le stampe', (tester) async {
    await pumpLocalized(tester, const CardSearchScreen());

    await tester.enterText(find.byType(TextField), 'Rhystic Studv');
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();

    expect(find.text('Carte'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('catalog-name-Rhystic Study')));
    await tester.pumpAndSettle();

    expect(find.text('Stampe'), findsOneWidget);
    expect(find.text('3 stampe'), findsOneWidget);
    expect(find.text('WOT · n. 25 · EN'), findsOneWidget);
    expect(find.text('J22 · n. 82 · EN'), findsOneWidget);
    expect(find.text('38,50 €'), findsOneWidget);
    expect(find.text('Rhystic Study'), findsWidgets);

    // Modificando il testo si torna ai suggerimenti.
    await tester.enterText(find.byType(TextField), 'Smothering');
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();
    expect(find.text('Stampe'), findsNothing);
    expect(
      find.byKey(const ValueKey('catalog-name-Smothering Tithe')),
      findsOneWidget,
    );
  });

  testWidgets('query iniziale (titolo OCR): suggerimenti subito', (
    tester,
  ) async {
    await pumpLocalized(
      tester,
      const CardSearchScreen(initialQuery: 'Cyclonic Rlft'),
    );
    expect(
      find.byKey(const ValueKey('catalog-name-Cyclonic Rift')),
      findsOneWidget,
    );
  });

  testWidgets('nessun risultato', (tester) async {
    await pumpLocalized(tester, const CardSearchScreen(initialQuery: 'xyzzy'));
    expect(find.text('Nessuna carta trovata'), findsOneWidget);
  });

  testWidgets('offline: messaggio dedicato', (tester) async {
    await pumpLocalized(
      tester,
      const CardSearchScreen(initialQuery: 'Rhystic'),
      overrides: [
        catalogRepositoryProvider.overrideWithValue(
          _ScriptedCatalog(offline: true),
        ),
      ],
    );
    expect(
      find.text('Sei offline: mostro solo le carte già in cache.'),
      findsOneWidget,
    );
  });

  testWidgets('banner durante l\'aggiornamento dell\'indice dei nomi', (
    tester,
  ) async {
    final refresh = Completer<void>();
    await pumpLocalized(
      tester,
      const CardSearchScreen(),
      overrides: [
        catalogRepositoryProvider.overrideWithValue(
          _ScriptedCatalog(indexRefresh: refresh),
        ),
      ],
    );
    expect(find.text("Aggiornamento dell'indice dei nomi…"), findsOneWidget);

    refresh.complete();
    await tester.pumpAndSettle();
    expect(find.text("Aggiornamento dell'indice dei nomi…"), findsNothing);
  });

  testWidgets('selectMode via router: il tocco su una stampa la restituisce', (
    tester,
  ) async {
    await pumpTestApp(tester);
    final router = GoRouter.of(tester.element(find.byType(Scaffold).first));

    CardPrint? picked;
    unawaited(
      router
          .push<CardPrint>(
            AppRoutes.catalogSearch(query: 'Rhystic Study', select: true),
          )
          .then((p) => picked = p),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('catalog-name-Rhystic Study')));
    await tester.pumpAndSettle();
    expect(find.text('Scegli la stampa'), findsOneWidget);

    await tester.tap(
      find.byKey(
        ValueKey('catalog-print-${DemoData.rhysticStudyJ22.scryfallId}'),
      ),
    );
    await tester.pumpAndSettle();

    expect(picked, DemoData.rhysticStudyJ22);
    expect(find.byType(CardSearchScreen), findsNothing);
  });
}
