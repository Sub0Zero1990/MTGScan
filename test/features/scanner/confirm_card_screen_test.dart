import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mtg_scanner/core/contracts/contracts.dart';
import 'package:mtg_scanner/core/di/providers.dart';
import 'package:mtg_scanner/core/domain/domain.dart';
import 'package:mtg_scanner/core/router/routes.dart';

import '../../fakes/fakes.dart';
import 'scanner_test_utils.dart';

void main() {
  late FakeInventoryRepository inventory;

  InventoryItem pending(int id, CardPrint p, {int minutesAgo = 0}) =>
      InventoryItem(
        id: id,
        cardPrint: p,
        language: p.lang,
        status: ItemStatus.pendingConfirm,
        addedAt: DemoData.now.subtract(Duration(minutes: minutesAgo)),
      );

  setUp(() {
    inventory = FakeInventoryRepository(
      items: [
        pending(1, DemoData.rhysticStudy, minutesAgo: 3),
        pending(2, DemoData.solRing, minutesAgo: 2),
        pending(3, DemoData.lightningBoltIt, minutesAgo: 1),
      ],
      locations: DemoData.locations,
      clock: () => DemoData.now,
    );
  });

  Future<void> pump(
    WidgetTester tester, {
    List<int>? ids,
    int index = 0,
    CardPrint? pickedPrint,
    List<Override> extra = const [],
  }) async {
    usePhoneSurface(tester);
    await pumpScannerApp(
      tester,
      initialLocation: AppRoutes.confirm(itemIds: ids, index: index),
      pickedPrint: pickedPrint,
      overrides: [
        inventoryRepositoryProvider.overrideWithValue(inventory),
        ...extra,
      ],
    );
  }

  testWidgets('mostra la carta come nel mockup', (tester) async {
    await pump(tester, ids: [1, 2, 3]);
    expect(find.text('Conferma carta'), findsOneWidget);
    expect(find.text('1 di 3'), findsOneWidget);
    expect(find.text('Rhystic Study'), findsOneWidget);
    expect(find.text('Enchanting Tales · 23'), findsOneWidget);
    expect(find.text('38,50 €'), findsOneWidget);
    expect(find.text('trend di mercato'), findsOneWidget);
    expect(find.text('Stampa'), findsOneWidget);
    expect(find.text('3 possibili'), findsOneWidget);
    for (final chip in ['WOT · 23', 'J22 · 82', 'PCY · 45', 'Altre']) {
      expect(find.text(chip), findsOneWidget, reason: chip);
    }
    expect(find.text('Lingua'), findsOneWidget);
    expect(find.text('Inglese'), findsOneWidget);
    expect(find.text('Foil'), findsOneWidget);
    expect(find.text('Posizione'), findsOneWidget);
    expect(find.text('Nessuna'), findsOneWidget);
    expect(find.text('Condizione'), findsOneWidget);
    expect(find.text('Stimata NM: controlla tu'), findsOneWidget);
    for (final c in Condition.values) {
      expect(find.text(c.code), findsOneWidget);
    }
    expect(find.text('Cosa ne fai'), findsOneWidget);
    expect(find.text('Vendi'), findsOneWidget);
    expect(find.text('Tieni'), findsOneWidget);
    expect(find.text('Salta'), findsOneWidget);
  });

  testWidgets('senza id apre tutte le pendingConfirm', (tester) async {
    await pump(tester);
    expect(find.text('1 di 3'), findsOneWidget);
    expect(find.text('Rhystic Study'), findsOneWidget);
  });

  testWidgets('indice iniziale', (tester) async {
    await pump(tester, ids: [1, 2, 3], index: 2);
    expect(find.text('3 di 3'), findsOneWidget);
    expect(find.text('Lightning Bolt'), findsOneWidget);
    expect(find.text('Italiano'), findsOneWidget);
  });

  testWidgets('stampa, foil e condizione aggiornano il prezzo', (tester) async {
    await pump(tester, ids: [1]);
    await tester.tap(find.text('J22 · 82'));
    await tester.pumpAndSettle();
    expect(find.text('Jumpstart 2022 · 82'), findsOneWidget);
    expect(find.text('32,90 €'), findsOneWidget);

    await tester.tap(find.text('WOT · 23'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('confirm-foil')));
    await tester.pumpAndSettle();
    expect(find.text('52,00 €'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('condition-EX')));
    await tester.pumpAndSettle();
    expect(find.text('Stimata NM: controlla tu'), findsNothing);
    expect(find.text('38,50 €'), findsNothing);
  });

  testWidgets('Altre apre la ricerca carte in modalità selettore', (
    tester,
  ) async {
    await pump(tester, ids: [1], pickedPrint: DemoData.rhysticStudyPcy);
    await tester.tap(find.text('Altre'));
    await tester.pumpAndSettle();
    // La ricerca parte dal nome della carta.
    await tester.tap(
      find.byKey(const ValueKey('fake-picker-print:Rhystic Study')),
    );
    await tester.pumpAndSettle();
    expect(find.text('Prophecy · 45'), findsOneWidget);
  });

  testWidgets('lingua dal selettore', (tester) async {
    await pump(tester, ids: [1]);
    await tester.tap(find.byKey(const ValueKey('confirm-language')));
    await tester.pumpAndSettle();
    expect(find.text('Lingua della carta'), findsOneWidget);
    // Solo lingue latine (OCR) più quella attuale.
    expect(find.text('Giapponese'), findsNothing);
    await tester.tap(find.byKey(const ValueKey('language-it')));
    await tester.pumpAndSettle();
    expect(find.text('Italiano'), findsOneWidget);
  });

  testWidgets('posizione dal selettore di WP-C e pagina chiesta da B', (
    tester,
  ) async {
    await pump(tester, ids: [1]);
    await tester.tap(find.byKey(const ValueKey('confirm-location')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('fake-picker-loc')));
    await tester.pumpAndSettle();
    expect(find.text('Pagina del binder'), findsOneWidget);
    await tester.enterText(
      find.byKey(const ValueKey('confirm-page-field')),
      '14',
    );
    await tester.tap(find.byKey(const ValueKey('confirm-page-save')));
    await tester.pumpAndSettle();
    expect(find.text('Binder 2, pagina 14'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('confirm-save')));
    await tester.pumpAndSettle();
    final saved = (await inventory.getItem(1))!;
    expect(saved.location, DemoData.binder2);
    expect(saved.page, 14);
  });

  testWidgets('Conferma salva toSell/toKeep, Salta lascia in attesa', (
    tester,
  ) async {
    await pump(tester, ids: [1, 2, 3]);
    await tester.tap(find.byKey(const ValueKey('condition-LP')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('confirm-save')));
    await tester.pumpAndSettle();
    final first = (await inventory.getItem(1))!;
    expect(first.status, ItemStatus.toSell);
    expect(first.condition, Condition.lightPlayed);
    expect(find.text('2 di 3'), findsOneWidget);
    expect(find.text('Sol Ring'), findsOneWidget);
    // La condizione torna "stimata" per la carta successiva.
    expect(find.text('Stimata NM: controlla tu'), findsOneWidget);

    await tester.tap(find.text('Tieni'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('confirm-save')));
    await tester.pumpAndSettle();
    expect((await inventory.getItem(2))!.status, ItemStatus.toKeep);

    await tester.tap(find.byKey(const ValueKey('confirm-skip')));
    await tester.pumpAndSettle();
    expect((await inventory.getItem(3))!.status, ItemStatus.pendingConfirm);
    expect(
      find.text('1 carta resta da confermare: la ritrovi in Home.'),
      findsOneWidget,
    );
  });

  testWidgets('tutte confermate: messaggio finale', (tester) async {
    await pump(tester, ids: [2]);
    await tester.tap(find.byKey(const ValueKey('confirm-save')));
    await tester.pumpAndSettle();
    expect(find.text('Tutte le carte sono state confermate'), findsOneWidget);
  });

  testWidgets('niente da confermare', (tester) async {
    inventory = FakeInventoryRepository.empty(clock: () => DemoData.now);
    await pump(tester);
    expect(find.text('Nessuna carta da confermare'), findsOneWidget);
  });

  testWidgets('posizione di default dalle impostazioni', (tester) async {
    await pump(
      tester,
      ids: [1],
      extra: [
        settingsStoreProvider.overrideWithValue(
          FakeSettingsStore({SettingsKeys.defaultLocationId: '3'}),
        ),
      ],
    );
    expect(find.text('Scatola blu'), findsOneWidget);
  });

  testWidgets('inventario non leggibile: messaggio e Riprova', (tester) async {
    final failing = _FlakyInventory(
      items: inventory.items,
      locations: DemoData.locations,
      clock: () => DemoData.now,
    )..fail = true;
    inventory = failing;
    await pump(tester, ids: [1, 2]);
    expect(find.byKey(const ValueKey('confirm-error')), findsOneWidget);
    expect(tester.takeException(), isNull);
    failing.fail = false;
    await tester.tap(find.byKey(const ValueKey('confirm-retry')));
    await tester.pumpAndSettle();
    expect(find.text('1 di 2'), findsOneWidget);
    expect(find.text('Rhystic Study'), findsOneWidget);
  });
}

class _FlakyInventory extends FakeInventoryRepository {
  _FlakyInventory({super.items, super.locations, super.clock});

  bool fail = false;

  @override
  Future<InventoryItem?> getItem(int id) async {
    if (fail) throw StateError('db');
    return super.getItem(id);
  }
}
