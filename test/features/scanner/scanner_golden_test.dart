@Tags(['golden'])
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mtg_scanner/core/di/providers.dart';
import 'package:mtg_scanner/core/domain/domain.dart';
import 'package:mtg_scanner/core/router/routes.dart';
import 'package:mtg_scanner/features/scanner/presentation/confirm_card_screen.dart';
import 'package:mtg_scanner/features/scanner/presentation/scanner_screen.dart';

import '../../fakes/fakes.dart';
import 'scanner_test_utils.dart';

void main() {
  late FakeCardRecognizer recognizer;

  setUp(() => recognizer = FakeCardRecognizer());
  tearDown(() => recognizer.dispose());

  Future<void> emit(WidgetTester tester, CardPrint card) async {
    recognizer.emit(FakeCardRecognizer.recognitionFor(card));
    await tester.pumpAndSettle();
  }

  Future<FakeInventoryRepository> scanFour(WidgetTester tester) async {
    final inventory = emptyInventory();
    usePhoneSurface(tester);
    await pumpScannerApp(
      tester,
      initialLocation: AppRoutes.scan(),
      overrides: [
        recognizerOverride(recognizer),
        inventoryRepositoryProvider.overrideWithValue(inventory),
      ],
    );
    for (final p in [
      DemoData.rhysticStudy,
      DemoData.lightningBoltIt,
      DemoData.smotheringTithe,
      DemoData.beastWithin,
    ]) {
      await emit(tester, p);
    }
    return inventory;
  }

  testWidgets('Scanner – carte scansionate (pulsante)', (tester) async {
    await scanFour(tester);
    await expectLater(
      find.byType(ScannerScreen),
      matchesGoldenFile('goldens/scanner_scanned.png'),
    );
  });

  testWidgets('Scanner – lista delle carte scansionate', (tester) async {
    final inventory = await scanFour(tester);
    await tester.pump(ScannerScreen.feedbackDuration);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('scan-list-button')));
    await tester.pumpAndSettle();
    // Una carta già confermata (es. con lo swipe a destra).
    await inventory.setStatus(1, ItemStatus.toSell);
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/scanner_list_sheet.png'),
    );
  });

  testWidgets('Scanner – avviso riconoscimento del testo', (tester) async {
    usePhoneSurface(tester);
    await pumpScannerApp(
      tester,
      initialLocation: AppRoutes.scan(),
      overrides: [
        recognizerOverride(recognizer),
        inventoryRepositoryProvider.overrideWithValue(emptyInventory()),
      ],
    );
    recognizer.setHealth(RecognizerHealth.textRecognitionFailing);
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(ScannerScreen),
      matchesGoldenFile('goldens/scanner_ocr_warning.png'),
    );
  });

  testWidgets('Conferma carta – 3 di 14 (mockup p. 4)', (tester) async {
    final prints = [
      DemoData.solRing,
      DemoData.shock,
      DemoData.rhysticStudy,
      DemoData.smotheringTithe,
      DemoData.beastWithin,
      DemoData.lightningBoltIt,
      DemoData.cyclonicRift,
      DemoData.toxicDeluge,
      DemoData.counterspell,
      DemoData.arcaneSignet,
      DemoData.grizzlyBears,
      DemoData.lavaSpike,
      DemoData.goblinGuide,
      DemoData.chainVeil,
    ];
    final inventory = FakeInventoryRepository(
      items: [
        for (var i = 0; i < prints.length; i++)
          InventoryItem(
            id: i + 1,
            cardPrint: prints[i],
            language: prints[i].lang,
            location: prints[i] == DemoData.rhysticStudy
                ? DemoData.binder2
                : null,
            page: prints[i] == DemoData.rhysticStudy ? 14 : null,
            status: ItemStatus.pendingConfirm,
            addedAt: DemoData.now.subtract(Duration(minutes: 20 - i)),
          ),
      ],
      locations: DemoData.locations,
      clock: () => DemoData.now,
    );
    usePhoneSurface(tester);
    await pumpScannerApp(
      tester,
      initialLocation: AppRoutes.confirm(
        itemIds: [for (var i = 1; i <= prints.length; i++) i],
        index: 2,
      ),
      overrides: [inventoryRepositoryProvider.overrideWithValue(inventory)],
    );
    await expectLater(
      find.byType(ConfirmCardScreen),
      matchesGoldenFile('goldens/confirm_card.png'),
    );
  });
}
