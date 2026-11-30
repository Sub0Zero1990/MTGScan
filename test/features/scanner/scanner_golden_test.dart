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

  testWidgets('Scanner – carte da confermare (mockup p. 3)', (tester) async {
    usePhoneSurface(tester);
    await pumpScannerApp(
      tester,
      initialLocation: AppRoutes.scan(),
      overrides: [
        recognizerOverride(recognizer),
        inventoryRepositoryProvider.overrideWithValue(emptyInventory()),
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
    await expectLater(
      find.byType(ScannerScreen),
      matchesGoldenFile('goldens/scanner_confirm_queue.png'),
    );
  });

  testWidgets('Scanner – senza conferma, nel lotto bulk', (tester) async {
    usePhoneSurface(tester);
    await pumpScannerApp(
      tester,
      initialLocation: AppRoutes.scan(),
      overrides: [
        recognizerOverride(recognizer),
        inventoryRepositoryProvider.overrideWithValue(emptyInventory()),
      ],
    );
    await tester.tap(find.byKey(const ValueKey('scan-option-confirm')));
    await tester.tap(find.text('Lotto bulk'));
    await tester.pumpAndSettle();
    recognizer.emitAll([
      DemoData.shock,
      DemoData.grizzlyBears,
      DemoData.lavaSpike,
    ]);
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(ScannerScreen),
      matchesGoldenFile('goldens/scanner_direct_bulk.png'),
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
