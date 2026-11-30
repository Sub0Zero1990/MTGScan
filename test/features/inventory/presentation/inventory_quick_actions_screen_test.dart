import 'dart:async';

import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mtg_scanner/core/di/providers.dart';
import 'package:mtg_scanner/core/domain/domain.dart';
import 'package:mtg_scanner/core/router/routes.dart';
import 'package:mtg_scanner/core/widgets/widgets.dart';
import 'package:mtg_scanner/features/inventory/application/inventory_controllers.dart';
import 'package:mtg_scanner/features/inventory/application/quick_confirm_settings.dart';
import 'package:mtg_scanner/features/inventory/presentation/inventory_item_screen.dart';
import 'package:mtg_scanner/features/scanner/presentation/confirm_card_screen.dart';

import '../../../fakes/fakes.dart';

/// Swipe e selezione multipla dell'Inventario (issue #17).
void main() {
  late FakeInventoryRepository inventory;
  late FakeSettingsStore settings;
  late FakeListingRepository listings;

  final added = DemoData.now.subtract(const Duration(hours: 1));

  InventoryItem item(
    int id,
    CardPrint p,
    ItemStatus status, {
    int quantity = 1,
    int? deckId,
    int minutesAgo = 0,
  }) => InventoryItem(
    id: id,
    cardPrint: p,
    language: p.lang,
    status: status,
    quantity: quantity,
    deckId: deckId,
    location: DemoData.binder2,
    page: 3,
    addedAt: added.subtract(Duration(minutes: minutesAgo)),
  );

  setUp(() {
    inventory = FakeInventoryRepository(
      items: [
        item(1, DemoData.rhysticStudy, ItemStatus.pendingConfirm),
        item(
          2,
          DemoData.lightningBoltIt,
          ItemStatus.toSell,
          quantity: 3,
          minutesAgo: 1,
        ),
        item(
          3,
          DemoData.solRing,
          ItemStatus.inDeck,
          deckId: DemoData.decks.first.id,
          minutesAgo: 2,
        ),
        item(4, DemoData.beastWithin, ItemStatus.pendingConfirm, minutesAgo: 3),
        item(5, DemoData.smotheringTithe, ItemStatus.sold, minutesAgo: 4),
      ],
      clock: () => DemoData.now,
    );
    settings = FakeSettingsStore();
    listings = FakeListingRepository();
  });

  Future<void> pumpInventory(WidgetTester tester) async {
    usePhoneSurface(tester);
    await pumpTestApp(
      tester,
      initialLocation: AppRoutes.inventory,
      overrides: [
        inventoryRepositoryProvider.overrideWithValue(inventory),
        settingsStoreProvider.overrideWithValue(settings),
        listingRepositoryProvider.overrideWithValue(listings),
      ],
    );
  }

  ItemStatus? statusOf(int id) =>
      inventory.items.where((i) => i.id == id).firstOrNull?.status;

  Finder swipe(int id) => find.byKey(ValueKey('swipe-$id'));
  Finder row(int id) => find.byKey(ValueKey('inventory-row-$id'));

  Future<void> swipeRight(WidgetTester tester, int id) async {
    await tester.drag(swipe(id), const Offset(300, 0));
    await tester.pumpAndSettle();
  }

  Future<void> swipeLeft(WidgetTester tester, int id) async {
    await tester.drag(swipe(id), const Offset(-300, 0));
    await tester.pumpAndSettle();
  }

  Future<void> undo(WidgetTester tester) async {
    await tester.tap(find.byKey(const ValueKey('quick-undo')));
    await tester.pumpAndSettle();
  }

  DismissDirection directionOf(WidgetTester tester, int id) =>
      tester.widget<Dismissible>(swipe(id)).direction;

  group('swipe a destra', () {
    testWidgets('conferma una carta Da confermare con il default (Da '
        'vendere), Annulla la rimette', (tester) async {
      await pumpInventory(tester);
      await swipeRight(tester, 1);
      expect(statusOf(1), ItemStatus.toSell);
      expect(find.text('Rhystic Study: Da vendere'), findsOneWidget);
      // La riga resta, con il nuovo badge.
      expect(swipe(1), findsOneWidget);
      await undo(tester);
      expect(statusOf(1), ItemStatus.pendingConfirm);
    });

    testWidgets('con l\'impostazione Da tenere: sfondo ed esito Da tenere', (
      tester,
    ) async {
      await settings.setString(QuickConfirmSettings.key, 'toKeep');
      await pumpInventory(tester);
      final gesture = await tester.startGesture(tester.getCenter(swipe(4)));
      await gesture.moveBy(const Offset(40, 0));
      await gesture.moveBy(const Offset(60, 0));
      await tester.pump();
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('swipe-confirm-background')),
          matching: find.text('Da tenere'),
        ),
        findsOneWidget,
      );
      await gesture.moveBy(const Offset(200, 0));
      await gesture.up();
      await tester.pumpAndSettle();
      expect(statusOf(4), ItemStatus.toKeep);
    });

    testWidgets('impostazione Da tenere non ancora arrivata dallo stream: '
        'lo swipe usa comunque quella salvata', (tester) async {
      settings = _SlowQuickConfirmSettings({
        QuickConfirmSettings.key: 'toKeep',
      });
      await pumpInventory(tester);
      await swipeRight(tester, 4);
      expect(statusOf(4), ItemStatus.toKeep);
      expect(find.text('Beast Within: Da tenere'), findsOneWidget);
    });

    testWidgets('non disponibile per le carte già confermate o in mazzo', (
      tester,
    ) async {
      await pumpInventory(tester);
      expect(directionOf(tester, 1), DismissDirection.horizontal);
      expect(directionOf(tester, 2), DismissDirection.endToStart);
      expect(directionOf(tester, 3), DismissDirection.endToStart);
      await swipeRight(tester, 2);
      expect(statusOf(2), ItemStatus.toSell);
      expect(inventory.items.firstWhere((i) => i.id == 2).quantity, 3);
      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('azioni di accessibilità al posto dei gesti', (tester) async {
      await pumpInventory(tester);
      Map<CustomSemanticsAction, VoidCallback> actionsOf(int id) => tester
          .widget<Semantics>(
            find
                .ancestor(of: swipe(id), matching: find.byType(Semantics))
                .first,
          )
          .properties
          .customSemanticsActions!;
      final pending = actionsOf(1);
      expect(pending.keys.map((a) => a.label), [
        'Conferma come Da vendere',
        'Rimuovi',
      ]);
      expect(actionsOf(2).keys.map((a) => a.label), ['Rimuovi tutte (3)']);
      pending.entries.first.value();
      await tester.pumpAndSettle();
      expect(statusOf(1), ItemStatus.toSell);
    });
  });

  group('swipe a sinistra', () {
    testWidgets('rimuove la riga intera (×3); Annulla la rimette uguale', (
      tester,
    ) async {
      await pumpInventory(tester);
      final before = inventory.items.firstWhere((i) => i.id == 2);
      await swipeLeft(tester, 2);
      expect(statusOf(2), isNull);
      expect(find.text('Lightning Bolt ×3 rimosse'), findsOneWidget);
      expect(row(2), findsNothing);
      await undo(tester);
      final back = inventory.items.firstWhere(
        (i) => i.cardPrint == DemoData.lightningBoltIt,
      );
      expect(back.copyWith(id: before.id), before);
      expect(row(back.id), findsOneWidget);
    });

    testWidgets('vale anche per le carte in mazzo e da confermare', (
      tester,
    ) async {
      await pumpInventory(tester);
      await swipeLeft(tester, 3);
      expect(statusOf(3), isNull);
      expect(find.text('Sol Ring rimossa'), findsOneWidget);
      await swipeLeft(tester, 1);
      expect(statusOf(1), isNull);
    });

    testWidgets('Annulla dopo aver aperto un\'altra schermata, una volta '
        'sola', (tester) async {
      await pumpInventory(tester);
      await swipeLeft(tester, 4);
      expect(statusOf(4), isNull);
      // Si apre il dettaglio di un'altra riga: il messaggio resta.
      await tester.tap(row(1));
      await tester.pumpAndSettle();
      expect(find.byType(InventoryItemScreen), findsOneWidget);
      final action = tester.widget<SnackBarAction>(
        find.byKey(const ValueKey('quick-undo')),
      );
      action.onPressed();
      action.onPressed();
      await tester.pumpAndSettle();
      final beasts = inventory.items.where(
        (i) => i.cardPrint == DemoData.beastWithin,
      );
      expect(beasts, hasLength(1));
      expect(beasts.single.quantity, 1);
      expect(beasts.single.status, ItemStatus.pendingConfirm);
    });

    testWidgets('il messaggio con Annulla sparisce da solo (non resta '
        'aperto sopra le altre schermate)', (tester) async {
      await pumpInventory(tester);
      await swipeLeft(tester, 4);
      expect(find.byKey(const ValueKey('quick-undo')), findsOneWidget);
      await tester.pump(const Duration(seconds: 7));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('quick-undo')), findsNothing);
    });

    testWidgets('con TalkBack il messaggio con Annulla resta', (tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(accessibleNavigation: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await pumpInventory(tester);
      await swipeLeft(tester, 4);
      await tester.pump(const Duration(seconds: 30));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('quick-undo')), findsOneWidget);
    });

    testWidgets('Rimuovi non riuscita: la riga torna visibile', (tester) async {
      final broken = _FailingDeleteInventory(inventory.items);
      usePhoneSurface(tester);
      await pumpTestApp(
        tester,
        initialLocation: AppRoutes.inventory,
        overrides: [inventoryRepositoryProvider.overrideWithValue(broken)],
      );
      await swipeLeft(tester, 2);
      expect(row(2), findsOneWidget);
      expect(find.text('Qualcosa è andato storto. Riprova.'), findsOneWidget);
    });
  });

  group('selezione multipla', () {
    String count(WidgetTester tester) => tester
        .widget<Text>(find.byKey(const ValueKey('inventory-selection-count')))
        .data!;

    testWidgets('pulsante in alto, tocco per selezionare, contatore, esci', (
      tester,
    ) async {
      await pumpInventory(tester);
      await tester.tap(find.byKey(const ValueKey('inventory-select')));
      await tester.pumpAndSettle();
      expect(count(tester), 'Nessuna selezionata');
      // Niente swipe durante la selezione.
      expect(directionOf(tester, 1), DismissDirection.none);
      await tester.tap(row(1));
      await tester.tap(row(2));
      await tester.pumpAndSettle();
      expect(count(tester), '2 selezionate');
      // Il tocco non apre il dettaglio.
      expect(find.byType(InventoryItemScreen), findsNothing);
      await tester.tap(row(2));
      await tester.pumpAndSettle();
      expect(count(tester), '1 selezionata');
      await tester.tap(find.byKey(const ValueKey('inventory-selection-close')));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('inventory-selection-count')),
        findsNothing,
      );
      expect(directionOf(tester, 1), DismissDirection.horizontal);
    });

    testWidgets('pressione lunga: entra in selezione con la riga scelta', (
      tester,
    ) async {
      await pumpInventory(tester);
      await tester.longPress(row(4));
      await tester.pumpAndSettle();
      expect(count(tester), '1 selezionata');
      final check = tester.widget<Checkbox>(
        find.byKey(const ValueKey('inventory-check-4')),
      );
      expect(check.value, isTrue);
    });

    testWidgets('Seleziona tutte: solo il filtro corrente; vendute escluse', (
      tester,
    ) async {
      await pumpInventory(tester);
      await tester.tap(find.byKey(const ValueKey('inventory-select')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('inventory-select-all')));
      await tester.pumpAndSettle();
      // Tutte le possedute (la venduta non è nella lista).
      expect(count(tester), '4 selezionate');
      expect(find.text('Deseleziona'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('inventory-select-all')));
      await tester.pumpAndSettle();
      expect(count(tester), 'Nessuna selezionata');

      await tester.tap(find.byKey(const ValueKey('inventory-tab-toSell')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('inventory-select-all')));
      await tester.pumpAndSettle();
      expect(count(tester), '1 selezionata');
    });

    testWidgets('Da tenere su carte da confermare e confermate, con '
        'Annulla', (tester) async {
      await pumpInventory(tester);
      await tester.longPress(row(1));
      await tester.pumpAndSettle();
      await tester.tap(row(2));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('inventory-action-toKeep')));
      await tester.pumpAndSettle();
      expect(statusOf(1), ItemStatus.toKeep);
      expect(statusOf(2), ItemStatus.toKeep);
      expect(find.text('4 carte: Da tenere'), findsOneWidget);
      // Esce dalla selezione.
      expect(
        find.byKey(const ValueKey('inventory-selection-count')),
        findsNothing,
      );
      await undo(tester);
      expect(statusOf(1), ItemStatus.pendingConfirm);
      expect(statusOf(2), ItemStatus.toSell);
    });

    testWidgets('Da vendere: le carte in mazzo restano (messaggio)', (
      tester,
    ) async {
      await pumpInventory(tester);
      await tester.tap(find.byKey(const ValueKey('inventory-select')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('inventory-select-all')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('inventory-action-toSell')));
      await tester.pumpAndSettle();
      expect(statusOf(1), ItemStatus.toSell);
      expect(statusOf(4), ItemStatus.toSell);
      expect(statusOf(3), ItemStatus.inDeck);
      expect(
        inventory.items.firstWhere((i) => i.id == 3).deckId,
        DemoData.decks.first.id,
      );
      expect(statusOf(5), ItemStatus.sold);
      expect(
        find.text(
          '2 carte: Da vendere. 1 carta in mazzo non modificata (si gestisce '
          'dal mazzo)',
        ),
        findsOneWidget,
      );
    });

    testWidgets('azioni disattivate senza selezione', (tester) async {
      await pumpInventory(tester);
      await tester.tap(find.byKey(const ValueKey('inventory-select')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('inventory-action-toSell')));
      await tester.tap(find.byKey(const ValueKey('inventory-action-remove')));
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsNothing);
      expect(statusOf(1), ItemStatus.pendingConfirm);
    });

    testWidgets('Rimuovi chiede conferma; Annulla le rimette', (tester) async {
      await pumpInventory(tester);
      await tester.longPress(row(2));
      await tester.pumpAndSettle();
      await tester.tap(row(3));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('inventory-action-remove')));
      await tester.pumpAndSettle();
      expect(find.text('Rimuovere 4 carte dall\'inventario?'), findsOneWidget);
      await tester.tap(find.text('Annulla'));
      await tester.pumpAndSettle();
      expect(statusOf(2), ItemStatus.toSell);
      expect(count(tester), '2 selezionate');

      await tester.tap(find.byKey(const ValueKey('inventory-action-remove')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('inventory-remove-confirm')));
      await tester.pumpAndSettle();
      expect(statusOf(2), isNull);
      expect(statusOf(3), isNull);
      expect(find.text('4 carte rimosse'), findsOneWidget);
      expect(row(2), findsNothing);
      await undo(tester);
      expect({
        for (final i in inventory.items) i.cardPrint.oracleName: i.status,
      }, containsPair('Sol Ring', ItemStatus.inDeck));
      expect(
        inventory.items
            .firstWhere((i) => i.cardPrint == DemoData.lightningBoltIt)
            .quantity,
        3,
      );
    });

    testWidgets('Indietro esce dalla selezione', (tester) async {
      await pumpInventory(tester);
      await tester.longPress(row(2));
      await tester.pumpAndSettle();
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('inventory-selection-count')),
        findsNothing,
      );
      expect(find.byKey(const ValueKey('inventory-select')), findsOneWidget);
    });

    testWidgets('pulsanti di almeno 48 dp', (tester) async {
      await pumpInventory(tester);
      expect(
        tester.getSize(find.byKey(const ValueKey('inventory-select'))).height,
        greaterThanOrEqualTo(48),
      );
      await tester.tap(find.byKey(const ValueKey('inventory-select')));
      await tester.pumpAndSettle();
      for (final key in [
        'inventory-selection-close',
        'inventory-select-all',
        'inventory-action-toSell',
        'inventory-action-toKeep',
        'inventory-action-remove',
      ]) {
        final size = tester.getSize(find.byKey(ValueKey(key)));
        expect(size.height, greaterThanOrEqualTo(48), reason: key);
        expect(size.width, greaterThanOrEqualTo(48), reason: key);
      }
    });
  });

  group('barra "Da confermare"', () {
    Finder bar() => find.byKey(const ValueKey('inventory-pending-filter'));
    String barText(WidgetTester tester) => tester
        .widget<Text>(find.byKey(const ValueKey('inventory-pending-text')))
        .data!;
    bool chipSelected(WidgetTester tester, InventoryTab tab) => tester
        .widget<AppChip>(find.byKey(ValueKey('inventory-tab-${tab.name}')))
        .selected;

    testWidgets('mostra solo le carte da confermare e torna a tutte', (
      tester,
    ) async {
      await pumpInventory(tester);
      expect(barText(tester), '2 carte da confermare');
      expect(find.text('Mostra'), findsOneWidget);
      await tester.tap(bar());
      await tester.pumpAndSettle();
      expect(barText(tester), 'Da confermare: 2');
      expect(row(1), findsOneWidget);
      expect(row(4), findsOneWidget);
      expect(row(2), findsNothing);
      expect(row(3), findsNothing);
      for (final tab in InventoryTab.chips) {
        expect(chipSelected(tester, tab), isFalse, reason: tab.name);
      }

      // Lo swipe a destra la toglie dal filtro.
      await swipeRight(tester, 1);
      expect(row(1), findsNothing);
      expect(barText(tester), 'Da confermare: 1');

      await tester.tap(bar());
      await tester.pumpAndSettle();
      expect(barText(tester), '1 carta da confermare');
      expect(chipSelected(tester, InventoryTab.all), isTrue);
      expect(row(2), findsOneWidget);
    });

    testWidgets('Seleziona tutte + Da tenere conferma tutte le carte da '
        'confermare; la barra resta finché si esce dal filtro', (tester) async {
      await pumpInventory(tester);
      await tester.tap(bar());
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('inventory-select')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('inventory-select-all')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('inventory-action-toKeep')));
      await tester.pumpAndSettle();
      expect(statusOf(1), ItemStatus.toKeep);
      expect(statusOf(4), ItemStatus.toKeep);
      expect(statusOf(2), ItemStatus.toSell, reason: 'non era nel filtro');
      expect(barText(tester), 'Nessuna carta da confermare');
      expect(
        find.byKey(const ValueKey('inventory-pending-review')),
        findsNothing,
      );
      await tester.tap(bar());
      await tester.pumpAndSettle();
      expect(bar(), findsNothing, reason: 'nessuna carta da confermare');
    });

    testWidgets('Rivedi apre Conferma carta', (tester) async {
      await pumpInventory(tester);
      await tester.tap(bar());
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('inventory-pending-review')));
      await tester.pumpAndSettle();
      expect(find.byType(ConfirmCardScreen), findsOneWidget);
    });

    testWidgets('senza carte da confermare la barra non c\'è', (tester) async {
      inventory = FakeInventoryRepository(
        items: [item(2, DemoData.lightningBoltIt, ItemStatus.toSell)],
        clock: () => DemoData.now,
      );
      await pumpInventory(tester);
      expect(bar(), findsNothing);
    });

    testWidgets('accessibile: pulsante di almeno 48 dp con stato', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpInventory(tester);
      expect(tester.getSize(bar()).height, greaterThanOrEqualTo(48));
      await tester.tap(bar());
      await tester.pumpAndSettle();
      expect(
        tester.getSemantics(bar()),
        matchesSemantics(
          isButton: true,
          hasToggledState: true,
          isToggled: true,
          hasTapAction: true,
          hasFocusAction: true,
          isFocusable: true,
          label: 'Mostra tutte le carte\nDa confermare: 2',
        ),
      );
      expect(
        tester
            .getSize(find.byKey(const ValueKey('inventory-pending-review')))
            .height,
        greaterThanOrEqualTo(48),
      );
      handle.dispose();
    });
  });

  testWidgets('Home: "Da confermare" e contatori seguono swipe e '
      'selezione', (tester) async {
    await pumpInventory(tester);
    String? todo() => tester
        .widgetList<AppListRow>(find.byType(AppListRow, skipOffstage: false))
        .map((r) => r.title)
        .where((t) => t.contains('da confermare'))
        .firstOrNull;

    Future<void> goHome() async {
      await tester.tap(find.text('Home'));
      await tester.pumpAndSettle();
    }

    Future<void> goInventory() async {
      await tester.tap(find.text('Inventario').last);
      await tester.pumpAndSettle();
    }

    await goHome();
    expect(todo(), '2 carte da confermare');
    await goInventory();
    await swipeRight(tester, 1);
    await goHome();
    expect(todo(), '1 carta da confermare');
    await goInventory();
    await swipeLeft(tester, 4);
    await goHome();
    expect(todo(), isNull);
    await goInventory();
    await undo(tester);
    await goHome();
    expect(todo(), '1 carta da confermare');
  });
}

/// Inventario in cui l'eliminazione non riesce.
class _FailingDeleteInventory extends FakeInventoryRepository {
  _FailingDeleteInventory(List<InventoryItem> items)
    : super(items: items, clock: () => DemoData.now);

  @override
  Future<void> deleteItem(int id) async => throw StateError('db');
}

/// Impostazioni in cui lo stream della conferma rapida non emette (ancora):
/// conta solo il valore salvato.
class _SlowQuickConfirmSettings extends FakeSettingsStore {
  _SlowQuickConfirmSettings(super.initial);

  @override
  Stream<String?> watchString(String key) => key == QuickConfirmSettings.key
      ? StreamController<String?>.broadcast().stream
      : super.watchString(key);
}
