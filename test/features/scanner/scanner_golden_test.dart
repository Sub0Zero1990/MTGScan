@Tags(['golden'])
library;

import 'package:flutter_test/flutter_test.dart';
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

  testWidgets('Scanner – Singola con risultato (mockup p. 2)', (tester) async {
    usePhoneSurface(tester);
    await pumpScannerApp(
      tester,
      initialLocation: AppRoutes.scan(),
      overrides: [
        recognizerOverride(recognizer),
        inventoryRepositoryProvider.overrideWithValue(emptyInventory()),
      ],
    );
    await emit(tester, DemoData.rhysticStudy);
    await expectLater(
      find.byType(ScannerScreen),
      matchesGoldenFile('goldens/scanner_single_result.png'),
    );
  });

  testWidgets('Scanner – Raffica con coda (mockup p. 3)', (tester) async {
    usePhoneSurface(tester);
    await pumpScannerApp(
      tester,
      initialLocation: AppRoutes.scan(ScanMode.burst),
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
      matchesGoldenFile('goldens/scanner_burst_queue.png'),
    );
  });

  testWidgets('Scanner – Lotto', (tester) async {
    usePhoneSurface(tester);
    await pumpScannerApp(
      tester,
      initialLocation: AppRoutes.scan(ScanMode.lot),
      overrides: [
        recognizerOverride(recognizer),
        inventoryRepositoryProvider.overrideWithValue(emptyInventory()),
      ],
    );
    for (final p in [
      DemoData.shock,
      DemoData.grizzlyBears,
      DemoData.lavaSpike,
    ]) {
      await emit(tester, p);
    }
    await expectLater(
      find.byType(ScannerScreen),
      matchesGoldenFile('goldens/scanner_lot.png'),
    );
  });

  testWidgets('Scanner – Singola con più carte insieme', (tester) async {
    usePhoneSurface(tester);
    await pumpScannerApp(
      tester,
      initialLocation: AppRoutes.scan(),
      overrides: [
        recognizerOverride(recognizer),
        inventoryRepositoryProvider.overrideWithValue(emptyInventory()),
      ],
    );
    recognizer.emitAll([
      DemoData.rhysticStudy,
      DemoData.smotheringTithe,
      DemoData.beastWithin,
    ]);
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(ScannerScreen),
      matchesGoldenFile('goldens/scanner_single_group.png'),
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
