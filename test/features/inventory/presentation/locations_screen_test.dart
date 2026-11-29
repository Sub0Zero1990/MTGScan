import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mtg_scanner/app.dart';
import 'package:mtg_scanner/core/di/providers.dart';
import 'package:mtg_scanner/core/domain/domain.dart';
import 'package:mtg_scanner/core/router/app_router.dart';
import 'package:mtg_scanner/core/router/routes.dart';
import 'package:mtg_scanner/features/inventory/presentation/locations_screen.dart';

import '../../../fakes/fakes.dart';

GoRouter _router(WidgetTester tester) =>
    ProviderScope.containerOf(tester.element(find.byType(MtgScannerApp)))
        .read(appRouterProvider);

void main() {
  late FakeInventoryRepository inventory;

  setUp(() => inventory = FakeInventoryRepository(clock: () => DemoData.now));

  Future<void> pump(WidgetTester tester, {bool select = false}) async {
    usePhoneSurface(tester);
    await pumpLocalized(
      tester,
      LocationsScreen(selectMode: select),
      overrides: [inventoryRepositoryProvider.overrideWithValue(inventory)],
    );
  }

  testWidgets('elenco con tipo e numero di carte', (tester) async {
    await pump(tester);
    expect(find.text('Posizioni'), findsOneWidget);
    expect(find.text('Binder 1'), findsOneWidget);
    expect(find.text('Binder · 1 carta'), findsOneWidget);
    expect(find.text('Binder · 2 carte'), findsOneWidget);
    // Scatola blu: Bolt ×3, Beast, Bears ×10, Shock ×8.
    expect(find.text('Scatola · 22 carte'), findsOneWidget);
  });

  testWidgets('aggiunge una scatola', (tester) async {
    await pump(tester);
    await tester.tap(find.byKey(const ValueKey('locations-add')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('location-name')),
      'Scatola rossa',
    );
    await tester.tap(find.byKey(const ValueKey('location-kind-box')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('location-save')));
    await tester.pumpAndSettle();
    final added = (await inventory.getLocations()).last;
    expect(added.name, 'Scatola rossa');
    expect(added.kind, StorageLocationKind.box);
    expect(find.text('Scatola · Nessuna carta'), findsOneWidget);
  });

  testWidgets('nome vuoto: niente da salvare', (tester) async {
    await pump(tester);
    await tester.tap(find.byKey(const ValueKey('locations-add')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('location-save')));
    await tester.pumpAndSettle();
    expect(await inventory.getLocations(), hasLength(3));
  });

  testWidgets('rinomina una posizione', (tester) async {
    await pump(tester);
    await tester.tap(find.text('Binder 1'));
    await tester.pumpAndSettle();
    expect(find.text('Modifica posizione'), findsOneWidget);
    await tester.enterText(
      find.byKey(const ValueKey('location-name')),
      'Binder rosso',
    );
    await tester.tap(find.byKey(const ValueKey('location-save')));
    await tester.pumpAndSettle();
    expect(find.text('Binder rosso'), findsOneWidget);
    expect(
      inventory.items.firstWhere((i) => i.id == 5).location?.name,
      'Binder rosso',
    );
  });

  testWidgets('elimina con conferma: le carte restano senza posizione', (
    tester,
  ) async {
    await pump(tester);
    await tester.tap(find.text('Binder 2'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('location-delete')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Eliminare «Binder 2»?'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('confirm-delete-location')));
    await tester.pumpAndSettle();
    expect(find.text('Binder 2'), findsNothing);
    final rhystic = (await inventory.getItem(1))!;
    expect(rhystic.location, isNull);
    expect(rhystic.page, isNull);
  });

  testWidgets('nessuna posizione', (tester) async {
    inventory = FakeInventoryRepository.empty();
    await pump(tester);
    expect(find.textContaining('Nessuna posizione.'), findsOneWidget);
  });

  testWidgets('selettore: il tocco restituisce la posizione', (tester) async {
    usePhoneSurface(tester);
    await pumpTestApp(
      tester,
      initialLocation: AppRoutes.inventory,
      overrides: [inventoryRepositoryProvider.overrideWithValue(inventory)],
    );
    final result = _router(tester)
        .push<StorageLocation>(AppRoutes.settingsLocationsPicker);
    await tester.pumpAndSettle();
    expect(find.text('Scegli la posizione'), findsOneWidget);
    await tester.tap(find.text('Scatola blu'));
    await tester.pumpAndSettle();
    expect(await result, DemoData.blueBox);
    expect(find.byType(LocationsScreen), findsNothing);
  });

  testWidgets('selettore: una posizione nuova è anche la scelta', (
    tester,
  ) async {
    usePhoneSurface(tester);
    await pumpTestApp(
      tester,
      initialLocation: AppRoutes.inventory,
      overrides: [inventoryRepositoryProvider.overrideWithValue(inventory)],
    );
    final result = _router(tester)
        .push<StorageLocation>(AppRoutes.settingsLocationsPicker);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('locations-add')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('location-name')),
      'Binder 3',
    );
    await tester.tap(find.byKey(const ValueKey('location-save')));
    await tester.pumpAndSettle();
    final picked = await result;
    expect(picked?.name, 'Binder 3');
    expect(picked?.kind, StorageLocationKind.binder);
  });
}
