import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mtg_scanner/core/contracts/contracts.dart';
import 'package:mtg_scanner/core/di/providers.dart';
import 'package:mtg_scanner/core/domain/domain.dart';
import 'package:mtg_scanner/core/router/routes.dart';
import 'package:mtg_scanner/core/widgets/widgets.dart';
import 'package:mtg_scanner/features/pricing/application/price_screen_providers.dart';
import 'package:mtg_scanner/features/pricing/presentation/price_screen.dart';

import '../../fakes/fakes.dart';

/// Rhystic Study, riga 1 dei dati demo (EN, NM, 1 copia): con i fake i
/// numeri sono quelli del mockup.
const rhysticItemId = 1;

Finder priceField() => find.byType(TextField);

String fieldText(WidgetTester tester) =>
    tester.widget<TextField>(priceField()).controller!.text;

Future<FakeInventoryRepository> pumpPrice(
  WidgetTester tester, {
  int itemId = rhysticItemId,
  FakeInventoryRepository? inventory,
}) async {
  final repo = inventory ?? FakeInventoryRepository(clock: () => DemoData.now);
  usePhoneSurface(tester);
  await pumpLocalized(
    tester,
    PriceScreen(itemId: itemId),
    overrides: [inventoryRepositoryProvider.overrideWithValue(repo)],
  );
  return repo;
}

void main() {
  testWidgets('mostra carta, prezzo, riferimenti e netti del mockup', (
    tester,
  ) async {
    await pumpPrice(tester);
    expect(find.text('Prezzo'), findsOneWidget);
    expect(find.text('Rhystic Study'), findsOneWidget);
    expect(find.text('Enchanting Tales · n. 25 · EN · NM'), findsOneWidget);
    expect(find.text('Il tuo prezzo'), findsOneWidget);
    expect(fieldText(tester), '38,50');
    expect(find.text('Allineato al mercato'), findsOneWidget);
    expect(find.text('36,00 €'), findsOneWidget);
    expect(find.text('38,50 €'), findsOneWidget);
    expect(find.text('37,81 €'), findsOneWidget);
    expect(find.text('Netto stimato 35,40 €'), findsOneWidget);
    expect(find.text('Netto stimato 36,05 € · rende di più'), findsOneWidget);
    expect(find.textContaining('È una sola copia'), findsOneWidget);
    expect(find.text('Salva prezzo'), findsOneWidget);
  });

  testWidgets('tocco su un riferimento: usa quel prezzo', (tester) async {
    await pumpPrice(tester);
    await tester.tap(find.text('Più basso'));
    await tester.pump();
    expect(fieldText(tester), '36,00');
    expect(find.text('Sotto il mercato'), findsOneWidget);
    // 36,00: CardTrader 7% + 0,40 = 2,92 → 33,08; Cardmarket 5% + 0,52 =
    // 2,32 → 33,68.
    expect(find.text('Netto stimato 33,08 €'), findsOneWidget);
    expect(find.text('Netto stimato 33,68 € · rende di più'), findsOneWidget);
  });

  testWidgets('prezzo scritto a mano: sopra il mercato o non valido', (
    tester,
  ) async {
    await pumpPrice(tester);
    await tester.enterText(priceField(), '45');
    await tester.pump();
    expect(find.text('Sopra il mercato'), findsOneWidget);
    expect(find.text('Netto stimato 41,45 €'), findsOneWidget);

    // ±2% dal trend è ancora "allineato".
    await tester.enterText(priceField(), '39,20');
    await tester.pump();
    expect(find.text('Allineato al mercato'), findsOneWidget);

    await tester.enterText(priceField(), '3,505');
    await tester.pump();
    expect(find.text('Inserisci un prezzo valido, es. 38,50'), findsOneWidget);
    expect(find.text('Netto stimato —'), findsNWidgets(2));
    final save = tester.widget<PrimaryButton>(find.byType(PrimaryButton));
    expect(save.onPressed, isNull);
  });

  testWidgets('interruttori: "rende di più" solo con più siti', (tester) async {
    await pumpPrice(tester);
    await tester.tap(find.byType(Switch).first); // CardTrader off
    await tester.pump();
    expect(find.text('Netto stimato 36,05 €'), findsOneWidget);
    expect(find.textContaining('rende di più'), findsNothing);
    expect(find.textContaining('È una sola copia'), findsNothing);

    await tester.tap(find.text('Cardmarket')); // anche la riga commuta
    await tester.pump();
    expect(find.text('Non in vendita su nessun sito'), findsOneWidget);
  });

  testWidgets('Salva prezzo: askingPrice e sellOn sulla riga', (tester) async {
    final repo = await pumpPrice(tester);
    await tester.tap(find.text('Media recente'));
    await tester.tap(find.byType(Switch).first);
    await tester.pump();
    await tester.tap(find.text('Salva prezzo'));
    await tester.pumpAndSettle();
    final item = (await repo.getItem(rhysticItemId))!;
    expect(item.askingPrice, const Money(3781));
    expect(item.sellOn, {Marketplace.cardmarket});
    expect(find.text('Prezzo salvato'), findsOneWidget);
  });

  testWidgets('parte dal prezzo già salvato', (tester) async {
    final repo = FakeInventoryRepository(clock: () => DemoData.now);
    final item = (await repo.getItem(rhysticItemId))!;
    await repo.updateItem(
      item.copyWith(
        askingPrice: const Money(4200),
        sellOn: {Marketplace.cardtrader},
      ),
    );
    await pumpPrice(tester, inventory: repo);
    expect(fieldText(tester), '42,00');
    expect(find.text('Sopra il mercato'), findsOneWidget);
    final switches = tester.widgetList<Switch>(find.byType(Switch)).toList();
    expect(switches.map((s) => s.value), [true, false]);
  });

  testWidgets('carta senza prezzi', (tester) async {
    final repo = FakeInventoryRepository(
      items: [
        InventoryItem(
          id: 7,
          cardPrint: DemoData.rhysticStudy.copyWith(
            priceEur: null,
            priceEurFoil: null,
          ),
          language: CardLanguage.en,
          status: ItemStatus.toSell,
          addedAt: DemoData.now,
        ),
      ],
    );
    await pumpPrice(tester, itemId: 7, inventory: repo);
    expect(fieldText(tester), '');
    expect(find.text('Prezzi non disponibili'), findsOneWidget);
    expect(find.text('—'), findsNWidgets(3));
  });

  testWidgets('riga inesistente', (tester) async {
    await pumpPrice(tester, itemId: 999);
    expect(
      find.text('Questa carta non è più nell\'inventario.'),
      findsOneWidget,
    );
  });

  testWidgets('rotta /price/:itemId nell\'app', (tester) async {
    await pumpTestApp(tester, initialLocation: AppRoutes.price(rhysticItemId));
    expect(find.byType(PriceScreen), findsOneWidget);
    expect(fieldText(tester), '38,50');
  });

  test('marketPosition: tolleranza ±2% sul trend', () {
    const trend = Money(10000);
    expect(marketPosition(const Money(10200), trend), MarketPosition.aligned);
    expect(marketPosition(const Money(9800), trend), MarketPosition.aligned);
    expect(marketPosition(const Money(10201), trend), MarketPosition.above);
    expect(marketPosition(const Money(9799), trend), MarketPosition.below);
    expect(marketPosition(const Money(10), null), isNull);
  });

  test('prezzo iniziale: salvato, poi strategia di default', () async {
    final c = createTestContainer(
      overrides: [
        settingsStoreProvider.overrideWithValue(
          FakeSettingsStore({SettingsKeys.defaultPricingStrategy: 'max'}),
        ),
      ],
    );
    final provider = priceScreenDataProvider(rhysticItemId);
    final sub = c.listen(provider, (_, _) {});
    addTearDown(sub.close);
    final data = await c.read(provider.future);
    // FakePriceService: Massimo = trend + 10%.
    expect(data!.suggested, const Money(4235));
    expect(data.initialPrice, const Money(4235));
  });
}
