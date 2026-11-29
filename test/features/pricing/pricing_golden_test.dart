@Tags(['golden'])
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mtg_scanner/core/di/providers.dart';
import 'package:mtg_scanner/features/pricing/application/fee_math.dart';
import 'package:mtg_scanner/features/pricing/presentation/fee_settings_screen.dart';
import 'package:mtg_scanner/features/pricing/presentation/price_screen.dart';

import '../../fakes/fakes.dart';

void main() {
  testWidgets('Prezzo (mockup p. 7)', (tester) async {
    usePhoneSurface(tester);
    await pumpLocalized(tester, const PriceScreen(itemId: 1));
    await expectLater(
      find.byType(PriceScreen),
      matchesGoldenFile('goldens/price_screen.png'),
    );
  });

  testWidgets('Prezzo: prezzo sotto il mercato, un solo sito', (tester) async {
    usePhoneSurface(tester);
    await pumpLocalized(tester, const PriceScreen(itemId: 1));
    await tester.tap(find.text('Più basso'));
    await tester.tap(find.text('CardTrader'));
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(PriceScreen),
      matchesGoldenFile('goldens/price_screen_below.png'),
    );
  });

  testWidgets('Commissioni (tariffe pubbliche)', (tester) async {
    usePhoneSurface(tester);
    await pumpLocalized(
      tester,
      const FeeSettingsScreen(),
      overrides: [
        feeCalculatorProvider.overrideWith(
          (ref) => FakeFeeCalculator(table: kPublicFeeTable),
        ),
      ],
    );
    await expectLater(
      find.byType(FeeSettingsScreen),
      matchesGoldenFile('goldens/fee_settings.png'),
    );

    // Fondo della pagina: moltiplicatori, strategie, arrotondamento.
    await tester.drag(find.byType(ListView), const Offset(0, -2000));
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(FeeSettingsScreen),
      matchesGoldenFile('goldens/fee_settings_bottom.png'),
    );
  });
}
