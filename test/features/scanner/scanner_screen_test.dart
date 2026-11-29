import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mtg_scanner/core/di/providers.dart';
import 'package:mtg_scanner/core/domain/domain.dart';
import 'package:mtg_scanner/core/router/routes.dart';
import 'package:mtg_scanner/features/scanner/application/camera_permission.dart';
import 'package:mtg_scanner/features/scanner/presentation/confirm_card_screen.dart';
import 'package:mtg_scanner/features/scanner/presentation/scanner_screen.dart';

import '../../fakes/fakes.dart';
import 'scanner_test_utils.dart';

void main() {
  late FakeCardRecognizer recognizer;
  late FakeInventoryRepository inventory;

  setUp(() {
    recognizer = FakeCardRecognizer();
    inventory = emptyInventory();
  });

  tearDown(() => recognizer.dispose());

  Future<GoRouter> pump(
    WidgetTester tester,
    ScanMode mode, {
    List<Override> extra = const [],
  }) {
    usePhoneSurface(tester);
    return pumpScannerApp(
      tester,
      initialLocation: AppRoutes.scan(mode),
      overrides: [
        recognizerOverride(recognizer),
        inventoryRepositoryProvider.overrideWithValue(inventory),
        ...extra,
      ],
    );
  }

  Future<void> emit(WidgetTester tester, CardPrint card) async {
    recognizer.emit(FakeCardRecognizer.recognitionFor(card));
    await tester.pumpAndSettle();
  }

  group('Singola', () {
    testWidgets('anteprima finta, mirino e recognizer avviato', (tester) async {
      await pump(tester, ScanMode.single);
      expect(find.text('Anteprima fotocamera'), findsOneWidget);
      expect(find.text('Carta inquadrata'), findsOneWidget);
      expect(find.text('Singola'), findsOneWidget);
      expect(find.text('Raffica'), findsOneWidget);
      expect(find.text('Lotto'), findsOneWidget);
      expect(recognizer.isRunning, isTrue);
      expect(find.byKey(const ValueKey('scan-result-sheet')), findsNothing);
    });

    testWidgets('carta riconosciuta → bottom sheet, Conferma → toSell', (
      tester,
    ) async {
      await pump(tester, ScanMode.single);
      await emit(tester, DemoData.rhysticStudy);

      expect(find.text('Carta riconosciuta'), findsOneWidget);
      expect(find.text('Rhystic Study'), findsOneWidget);
      expect(find.text('Enchanting Tales · n. 23'), findsOneWidget);
      expect(find.text('Inglese · Non foil · NM'), findsOneWidget);
      expect(find.text('38,50 €'), findsOneWidget);
      expect(find.text('trend'), findsOneWidget);
      expect(find.text('Correggi'), findsOneWidget);

      // Le carte successive non sostituiscono quella in attesa.
      await emit(tester, DemoData.solRing);
      expect(find.text('Sol Ring'), findsNothing);

      await tester.tap(find.byKey(const ValueKey('scan-confirm')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('scan-result-sheet')), findsNothing);
      expect(
        find.text("Rhystic Study aggiunta all'inventario"),
        findsOneWidget,
      );
      final item = inventory.items.single;
      expect(item.cardPrint, DemoData.rhysticStudy);
      expect(item.status, ItemStatus.toSell);
      expect(item.condition, Condition.defaultScanned);

      // Pronto per la carta successiva.
      await emit(tester, DemoData.solRing);
      expect(find.text('Sol Ring'), findsOneWidget);
    });

    testWidgets('Correggi → riga pendingConfirm aperta in Conferma carta', (
      tester,
    ) async {
      final router = await pump(tester, ScanMode.single);
      await emit(tester, DemoData.lightningBoltIt);
      expect(find.text('Italiano · Non foil · NM'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('scan-fix')));
      await tester.pumpAndSettle();

      final item = inventory.items.single;
      expect(item.status, ItemStatus.pendingConfirm);
      expect(find.byType(ConfirmCardScreen), findsOneWidget);
      expect(router.state.uri.queryParameters['ids'], '${item.id}');
      expect(find.text('1 di 1'), findsOneWidget);
      // Lo scanner sotto è in pausa.
      expect(recognizer.isRunning, isFalse);

      await tester.tap(find.byKey(const ValueKey('confirm-save')));
      await tester.pumpAndSettle();
      expect(inventory.items.single.status, ItemStatus.toSell);
      await tester.tap(find.byKey(const ValueKey('confirm-close')));
      await tester.pumpAndSettle();
      expect(find.byType(ScannerScreen), findsOneWidget);
      expect(recognizer.isRunning, isTrue);
    });

    testWidgets('carta non risolta: messaggio di aiuto', (tester) async {
      await pump(tester, ScanMode.single);
      recognizer.emit(
        RecognizedCard(
          reading: const OcrReading(title: 'Boh'),
          recognizedAt: DemoData.now,
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.text(
          'Carta non riconosciuta: prova a inquadrare meglio la riga in basso.',
        ),
        findsOneWidget,
      );
    });
  });

  group('Raffica', () {
    testWidgets('coda con totale, "Rivedi N carte" → Conferma carta', (
      tester,
    ) async {
      final router = await pump(tester, ScanMode.burst);
      expect(find.text('In coda'), findsOneWidget);
      expect(find.text('Passa la prossima carta'), findsOneWidget);
      expect(find.text('0 carte · 0,00 €'), findsOneWidget);

      for (final p in [
        DemoData.rhysticStudy,
        DemoData.lightningBoltIt,
        DemoData.smotheringTithe,
        DemoData.beastWithin,
      ]) {
        await emit(tester, p);
      }
      expect(find.text('4 carte · 65,45 €'), findsOneWidget);
      // Ultime tre in ordine di scansione, come nel mockup.
      expect(find.text('Lightning Bolt'), findsOneWidget);
      expect(find.text('Smothering Tithe'), findsOneWidget);
      expect(find.text('Beast Within'), findsOneWidget);
      expect(find.text('Rhystic Study'), findsNothing);
      expect(find.text('CLB'), findsOneWidget);
      expect(find.text('24,90 €'), findsOneWidget);
      expect(
        inventory.items.every((i) => i.status == ItemStatus.pendingConfirm),
        isTrue,
      );

      await tester.tap(find.text('Rivedi 4 carte'));
      await tester.pumpAndSettle();
      expect(find.byType(ConfirmCardScreen), findsOneWidget);
      expect(
        router.state.uri.queryParameters['ids'],
        inventory.items.map((i) => i.id).join(','),
      );
      expect(find.text('1 di 4'), findsOneWidget);
      expect(recognizer.isRunning, isFalse);

      // Conferma le prime due, salta le altre.
      await tester.tap(find.byKey(const ValueKey('confirm-save')));
      await tester.pumpAndSettle();
      expect(find.text('2 di 4'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('confirm-save')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('confirm-skip')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('confirm-skip')));
      await tester.pumpAndSettle();
      expect(
        find.text('2 carte restano da confermare: le ritrovi in Home.'),
        findsOneWidget,
      );
      await tester.tap(find.byKey(const ValueKey('confirm-close')));
      await tester.pumpAndSettle();

      // In coda restano solo le saltate.
      expect(find.text('2 carte · 25,75 €'), findsOneWidget);
      expect(find.text('Rivedi 2 carte'), findsOneWidget);
      expect(recognizer.isRunning, isTrue);
    });
  });

  group('Lotto', () {
    testWidgets('aggiunge come bulk senza conferma, contatore e totale', (
      tester,
    ) async {
      await pump(tester, ScanMode.lot);
      expect(find.text('0 carte nel lotto'), findsOneWidget);
      await emit(tester, DemoData.shock);
      await emit(tester, DemoData.grizzlyBears);
      await emit(tester, DemoData.grizzlyBears);
      expect(find.text('3 carte nel lotto'), findsOneWidget);
      final total = Money.sum([
        DemoData.shock.priceEur!,
        DemoData.grizzlyBears.priceEur!,
        DemoData.grizzlyBears.priceEur!,
      ]);
      expect(find.text('Totale lotto ${total.format()}'), findsOneWidget);
      expect(inventory.items, hasLength(2));
      expect(inventory.items.every((i) => i.status == ItemStatus.bulk), isTrue);
      expect(find.byKey(const ValueKey('scan-result-sheet')), findsNothing);
      expect(find.byKey(const ValueKey('scan-review')), findsNothing);
    });
  });

  testWidgets('il segmented control cambia modalità', (tester) async {
    await pump(tester, ScanMode.single);
    await tester.tap(find.text('Raffica'));
    await tester.pumpAndSettle();
    expect(find.text('In coda'), findsOneWidget);
    await tester.tap(find.text('Lotto'));
    await tester.pumpAndSettle();
    expect(find.text('0 carte nel lotto'), findsOneWidget);
    await emit(tester, DemoData.shock);
    expect(inventory.items.single.status, ItemStatus.bulk);
  });

  testWidgets('flash e chiusura', (tester) async {
    final router = await pump(tester, ScanMode.single);
    await tester.tap(find.byKey(const ValueKey('scan-torch')));
    await tester.pumpAndSettle();
    expect(recognizer.torchEnabled, isTrue);
    await tester.tap(find.byKey(const ValueKey('scan-torch')));
    await tester.pumpAndSettle();
    expect(recognizer.torchEnabled, isFalse);

    await tester.tap(find.byKey(const ValueKey('scan-close')));
    await tester.pumpAndSettle();
    expect(find.byType(ScannerScreen), findsNothing);
    expect(router.state.uri.path, AppRoutes.home);
    expect(recognizer.isRunning, isFalse);
  });

  group('permesso fotocamera', () {
    late FakeCameraRecognizer camera;

    setUp(() => camera = FakeCameraRecognizer());
    tearDown(() => camera.dispose());

    Future<void> pumpCamera(
      WidgetTester tester,
      FakeCameraPermission permission,
    ) async {
      usePhoneSurface(tester);
      await pumpScannerApp(
        tester,
        initialLocation: AppRoutes.scan(),
        overrides: [
          recognizerOverride(camera),
          cameraPermissionProvider.overrideWithValue(permission),
          inventoryRepositoryProvider.overrideWithValue(inventory),
        ],
      );
    }

    testWidgets('già concesso: anteprima vera, niente segnaposto', (
      tester,
    ) async {
      await pumpCamera(
        tester,
        FakeCameraPermission(CameraPermissionStatus.granted),
      );
      expect(find.byKey(const ValueKey('camera-preview')), findsOneWidget);
      expect(find.text('Carta inquadrata'), findsNothing);
      expect(find.text('Anteprima fotocamera'), findsNothing);
      expect(camera.isRunning, isTrue);
    });

    testWidgets('da chiedere: spiegazione in italiano, poi avvio', (
      tester,
    ) async {
      final permission = FakeCameraPermission(
        CameraPermissionStatus.denied,
        afterRequest: CameraPermissionStatus.granted,
      );
      await pumpCamera(tester, permission);
      expect(camera.isRunning, isFalse);
      expect(find.text('Serve la fotocamera'), findsOneWidget);
      expect(
        find.text(
          'Per riconoscere le carte MTG Scanner deve usare la fotocamera. '
          'Le immagini restano sul telefono.',
        ),
        findsOneWidget,
      );
      await tester.tap(find.text('Consenti fotocamera'));
      await tester.pumpAndSettle();
      expect(permission.requests, 1);
      expect(camera.isRunning, isTrue);
      expect(find.byKey(const ValueKey('camera-preview')), findsOneWidget);
    });

    testWidgets('primo rifiuto (Android): si può chiedere di nuovo', (
      tester,
    ) async {
      final permission = FakeCameraPermission(
        CameraPermissionStatus.denied,
        afterRequest: CameraPermissionStatus.denied,
      );
      await pumpCamera(tester, permission);
      await tester.tap(find.text('Consenti fotocamera'));
      await tester.pumpAndSettle();
      expect(find.text('Consenti fotocamera'), findsOneWidget);
      expect(find.text('Apri impostazioni'), findsNothing);
      permission.afterRequest = CameraPermissionStatus.granted;
      await tester.tap(find.text('Consenti fotocamera'));
      await tester.pumpAndSettle();
      expect(permission.requests, 2);
      expect(camera.isRunning, isTrue);
    });

    testWidgets('negato in modo permanente: apri impostazioni', (tester) async {
      final permission = FakeCameraPermission(
        CameraPermissionStatus.denied,
        afterRequest: CameraPermissionStatus.permanentlyDenied,
      );
      await pumpCamera(tester, permission);
      await tester.tap(find.text('Consenti fotocamera'));
      await tester.pumpAndSettle();
      expect(
        find.text(
          'Accesso alla fotocamera negato. Puoi abilitarlo dalle '
          'impostazioni del telefono.',
        ),
        findsOneWidget,
      );
      await tester.tap(find.text('Apri impostazioni'));
      await tester.pumpAndSettle();
      expect(permission.settingsOpened, 1);
      expect(camera.isRunning, isFalse);

      // Ritorno dalle impostazioni con il permesso concesso.
      permission.current = CameraPermissionStatus.granted;
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();
      expect(camera.isRunning, isTrue);
    });

    testWidgets('errore della fotocamera: messaggio e Riprova', (tester) async {
      final failing = _FailingCameraRecognizer();
      addTearDown(failing.dispose);
      usePhoneSurface(tester);
      await pumpScannerApp(
        tester,
        initialLocation: AppRoutes.scan(),
        overrides: [
          recognizerOverride(failing),
          cameraPermissionProvider.overrideWithValue(
            FakeCameraPermission(CameraPermissionStatus.granted),
          ),
        ],
      );
      expect(find.text('Non riesco ad avviare la fotocamera.'), findsOneWidget);
      failing.fail = false;
      await tester.tap(find.text('Riprova'));
      await tester.pumpAndSettle();
      expect(failing.isRunning, isTrue);
    });

    testWidgets('app in background: fotocamera fermata e ripresa', (
      tester,
    ) async {
      await pumpCamera(
        tester,
        FakeCameraPermission(CameraPermissionStatus.granted),
      );
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      await tester.pumpAndSettle();
      expect(camera.isRunning, isFalse);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();
      expect(camera.isRunning, isTrue);
    });
  });
}

class _FailingCameraRecognizer extends FakeCameraRecognizer {
  bool fail = true;

  @override
  Future<void> start() async {
    if (fail) throw StateError('camera');
    await super.start();
  }
}
