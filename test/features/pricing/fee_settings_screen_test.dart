import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mtg_scanner/core/di/providers.dart';
import 'package:mtg_scanner/core/domain/domain.dart';
import 'package:mtg_scanner/core/router/routes.dart';
import 'package:mtg_scanner/features/pricing/application/fee_settings_providers.dart';
import 'package:mtg_scanner/features/pricing/application/pricing_format.dart';
import 'package:mtg_scanner/features/pricing/data/pricing_settings.dart';
import 'package:mtg_scanner/features/pricing/presentation/fee_settings_screen.dart';

import '../../fakes/fakes.dart';

Finder field(String key) => find.descendant(
  of: find.byKey(ValueKey(key)),
  matching: find.byType(TextField),
);

String text(WidgetTester tester, String key) =>
    tester.widget<TextField>(field(key)).controller!.text;

void main() {
  late FakeFeeCalculator fees;
  late FakePriceService prices;
  late FakeSettingsStore store;

  setUp(() {
    fees = FakeFeeCalculator();
    prices = FakePriceService(clock: () => DemoData.now);
    store = FakeSettingsStore();
  });

  Future<void> pump(WidgetTester tester) => pumpLocalized(
    tester,
    const FeeSettingsScreen(),
    surfaceSize: const Size(407, 2600),
    overrides: [
      feeCalculatorProvider.overrideWithValue(fees),
      priceServiceProvider.overrideWithValue(prices),
      settingsStoreProvider.overrideWithValue(store),
    ],
  );

  testWidgets('mostra tabella, moltiplicatori e regole correnti', (
    tester,
  ) async {
    await pump(tester);
    expect(find.text('Commissioni'), findsOneWidget);
    expect(text(tester, 'fee-cardtrader-percent'), '7');
    expect(text(tester, 'fee-cardtrader-fixed'), '0,40');
    expect(text(tester, 'fee-cardtrader-minimum'), '0,00');
    expect(text(tester, 'fee-cardmarket-percent'), '5');
    expect(text(tester, 'fee-cardmarket-fixed'), '0,52');
    expect(find.text('Su 10,00 € incassi 8,90 €'), findsOneWidget);
    expect(find.text('Su 10,00 € incassi 8,98 €'), findsOneWidget);
    expect(text(tester, 'multiplier-EX'), '90');
    expect(text(tester, 'multiplier-PL'), '55');
    expect(find.text('EX · Excellent'), findsOneWidget);
    expect(text(tester, 'rules-quick'), '2');
    expect(text(tester, 'rules-max'), '10');
  });

  testWidgets('l\'esempio si aggiorna mentre si scrive', (tester) async {
    await pump(tester);
    await tester.enterText(field('fee-cardtrader-percent'), '5,3');
    await tester.enterText(field('fee-cardtrader-fixed'), '');
    await tester.pump();
    expect(find.text('Su 10,00 € incassi 9,47 €'), findsOneWidget);
  });

  testWidgets('Salva scrive commissioni, moltiplicatori e regole', (
    tester,
  ) async {
    await pump(tester);
    await tester.enterText(field('fee-cardtrader-percent'), '5,3');
    await tester.enterText(field('fee-cardtrader-minimum'), '0,01');
    await tester.enterText(field('fee-cardmarket-fixed'), '0');
    await tester.enterText(field('multiplier-LP'), '65');
    await tester.enterText(field('rules-quick'), '3,5');
    await tester.tap(find.text('0,50'));
    await tester.pump();
    await tester.tap(find.text('Salva'));
    await tester.pumpAndSettle();

    expect(find.text('Commissioni salvate'), findsOneWidget);
    final table = await fees.currentTable();
    expect(
      table.of(Marketplace.cardtrader),
      const MarketplaceFee(
        marketplace: Marketplace.cardtrader,
        percentBp: 530,
        fixed: Money(40),
        minFee: Money(1),
      ),
    );
    expect(table.of(Marketplace.cardmarket).fixed, Money.zero);
    final multipliers = await firstValue(prices.watchConditionMultipliers());
    expect(multipliers.of(Condition.lightPlayed), 6500);
    expect(multipliers.of(Condition.excellent), 9000);
    final rules = PricingSettings.parseRules(
      await store.getString(PricingSettingsKeys.rules),
    );
    expect(rules.quickDiscountBp, 350);
    expect(rules.roundingStepCents, 50);
    expect(
      jsonDecode((await store.getString(PricingSettingsKeys.rules))!),
      containsPair('maxMarkupBp', 1000),
    );
  });

  testWidgets('valori non validi: niente salvataggio', (tester) async {
    await pump(tester);
    await tester.enterText(field('fee-cardmarket-percent'), '150');
    await tester.pump();
    expect(find.text('Valore non valido'), findsOneWidget);
    await tester.tap(find.text('Salva'));
    await tester.pumpAndSettle();
    expect(find.text('Correggi i valori evidenziati'), findsOneWidget);
    expect(await fees.currentTable(), FeeTable.defaults);
  });

  testWidgets('valori assurdi: commissione > 50% o quota > 100 €', (
    tester,
  ) async {
    await pump(tester);
    await tester.enterText(field('fee-cardtrader-percent'), '60');
    await tester.enterText(field('fee-cardmarket-fixed'), '500');
    await tester.pump();
    expect(find.text('Valore non valido'), findsNWidgets(2));
    await tester.enterText(field('fee-cardtrader-percent'), '50');
    await tester.enterText(field('fee-cardmarket-fixed'), '100');
    await tester.enterText(field('fee-cardmarket-minimum'), '100,01');
    await tester.pump();
    expect(find.text('Valore non valido'), findsOneWidget);
    await tester.tap(find.text('Salva'));
    await tester.pumpAndSettle();
    expect(find.text('Correggi i valori evidenziati'), findsOneWidget);
    expect(await fees.currentTable(), FeeTable.defaults);
  });

  testWidgets('Ripristina valori consigliati (tariffe pubbliche)', (
    tester,
  ) async {
    await pump(tester);
    await tester.enterText(field('multiplier-EX'), '50');
    await tester.tap(find.text('Ripristina valori consigliati'));
    await tester.pump();
    expect(text(tester, 'fee-cardtrader-percent'), '6,47');
    expect(text(tester, 'fee-cardtrader-minimum'), '0,01');
    expect(text(tester, 'fee-cardmarket-fixed'), '0,00');
    expect(text(tester, 'multiplier-EX'), '90');
    // Non salva finché non si tocca Salva.
    expect(await fees.currentTable(), FeeTable.defaults);
  });

  testWidgets('rotta /settings/fees nell\'app', (tester) async {
    await pumpTestApp(tester, initialLocation: AppRoutes.settingsFees);
    expect(find.byType(FeeSettingsScreen), findsOneWidget);
    expect(find.text('Commissioni'), findsOneWidget);
  });

  group('percentuali', () {
    test('parsePercentBp', () {
      expect(parsePercentBp('5'), 500);
      expect(parsePercentBp('5,3'), 530);
      expect(parsePercentBp('6.47'), 647);
      expect(parsePercentBp(' 7 %'), 700);
      expect(parsePercentBp('0,05'), 5);
      expect(parsePercentBp('5,'), 500);
      expect(parsePercentBp('5,333'), isNull);
      expect(parsePercentBp(''), isNull);
      expect(parsePercentBp('-1'), isNull);
      expect(parsePercentBp('abc'), isNull);
    });

    test('formatPercentBp', () {
      expect(formatPercentBp(647), '6,47');
      expect(formatPercentBp(530), '5,3');
      expect(formatPercentBp(500), '5');
      expect(formatPercentBp(5), '0,05');
      expect(formatPercentBp(10000), '100');
    });
  });
}
