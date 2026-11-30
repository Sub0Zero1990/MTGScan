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
    WidgetTester tester, {
    FakeSettingsStore? settings,
    List<Override> extra = const [],
  }) {
    usePhoneSurface(tester);
    return pumpScannerApp(
      tester,
      initialLocation: AppRoutes.scan(),
      overrides: [
        recognizerOverride(recognizer),
        inventoryRepositoryProvider.overrideWithValue(inventory),
        if (settings != null) settingsStoreProvider.overrideWithValue(settings),
        ...extra,
      ],
    );
  }

  Future<void> emit(WidgetTester tester, CardPrint card) async {
    recognizer.emit(FakeCardRecognizer.recognitionFor(card));
    await tester.pumpAndSettle();
  }

  Finder feedback(String text) => find.byWidgetPredicate(
    (w) =>
        w is Text && w.key == const ValueKey('scan-feedback') && w.data == text,
  );

  group('modalità unica', () {
    testWidgets('anteprima finta, guida, opzioni rapide e recognizer avviato', (
      tester,
    ) async {
      await pump(tester);
      expect(find.text('Anteprima fotocamera'), findsOneWidget);
      expect(find.text('Carta inquadrata'), findsOneWidget);
      expect(find.text('Inquadra una o più carte'), findsOneWidget);
      expect(find.text('Conferma'), findsOneWidget);
      expect(find.text('Da vendere'), findsOneWidget);
      expect(find.text('Lotto bulk'), findsOneWidget);
      for (final old in ['Singola', 'Raffica', 'Lotto']) {
        expect(find.text(old), findsNothing);
      }
      expect(recognizer.isRunning, isTrue);
      expect(find.byKey(const ValueKey('scan-queue')), findsNothing);
      expect(find.byKey(const ValueKey('scan-added')), findsNothing);
    });

    testWidgets('guida a tutto schermo e invito a inquadrare più carte', (
      tester,
    ) async {
      await pump(tester);
      final guide = tester.getSize(
        find.byKey(const ValueKey('scan-viewfinder')),
      );
      final screen = tester.getSize(find.byType(ScannerScreen));
      // Tutta la larghezza e gran parte dell'altezza: nessuna zona limitata.
      expect(guide.width, screen.width);
      expect(guide.height, greaterThan(screen.height * 0.5));
    });

    testWidgets('opzioni rapide accessibili e su schermi stretti', (
      tester,
    ) async {
      tester.view
        ..physicalSize = const Size(320, 640)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await pumpScannerApp(
        tester,
        initialLocation: AppRoutes.scan(),
        overrides: [
          recognizerOverride(recognizer),
          inventoryRepositoryProvider.overrideWithValue(inventory),
        ],
      );
      expect(tester.takeException(), isNull);
      expect(
        tester.getSemantics(find.byKey(const ValueKey('scan-option-confirm'))),
        isSemantics(isToggled: true, isButton: true),
      );
      expect(
        find.byTooltip(
          'Conferma le carte: attiva. Le carte riconosciute si rivedono in '
          'Conferma carta.',
        ),
        findsOneWidget,
      );
    });
  });

  group('Conferma le carte attiva (default)', () {
    testWidgets('coda con totale, "Rivedi N carte" → Conferma carta', (
      tester,
    ) async {
      final router = await pump(tester);
      for (final p in [
        DemoData.rhysticStudy,
        DemoData.lightningBoltIt,
        DemoData.smotheringTithe,
        DemoData.beastWithin,
      ]) {
        await emit(tester, p);
      }
      expect(find.text('4 da confermare'), findsOneWidget);
      expect(find.text('Totale 65,45 €'), findsOneWidget);
      expect(feedback('Beast Within da confermare'), findsOneWidget);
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
      expect(find.text('2 da confermare'), findsOneWidget);
      expect(find.text('Totale 25,75 €'), findsOneWidget);
      expect(find.text('Rivedi 2 carte'), findsOneWidget);
      expect(recognizer.isRunning, isTrue);
      expect(
        inventory.items.map((i) => i.status),
        containsAll([ItemStatus.toSell, ItemStatus.pendingConfirm]),
      );
    });

    testWidgets('più carte insieme finiscono tutte in coda', (tester) async {
      await pump(tester);
      recognizer.emitAll([
        DemoData.rhysticStudy,
        DemoData.smotheringTithe,
        DemoData.beastWithin,
      ]);
      await tester.pumpAndSettle();
      expect(find.text('Rivedi 3 carte'), findsOneWidget);
      expect(inventory.items, hasLength(3));
    });

    testWidgets('tocco su una carta della coda → Conferma carta solo per '
        'quella', (tester) async {
      final router = await pump(tester);
      await emit(tester, DemoData.rhysticStudy);
      await emit(tester, DemoData.solRing);
      await tester.tap(find.text('Rhystic Study'));
      await tester.pumpAndSettle();
      expect(find.byType(ConfirmCardScreen), findsOneWidget);
      expect(find.text('1 di 1'), findsOneWidget);
      final rhystic = inventory.items.firstWhere(
        (i) => i.cardPrint == DemoData.rhysticStudy,
      );
      expect(router.state.uri.queryParameters['ids'], '${rhystic.id}');
      await tester.tap(find.byKey(const ValueKey('confirm-save')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('confirm-close')));
      await tester.pumpAndSettle();
      expect(find.text('1 da confermare'), findsOneWidget);
      expect(find.text('Sol Ring'), findsOneWidget);
      expect(find.text('Rhystic Study'), findsNothing);
    });

    testWidgets('Lotto bulk con la conferma: Conferma carta parte da '
        '"Lotto bulk"', (tester) async {
      await pump(tester);
      await tester.tap(find.text('Lotto bulk'));
      await tester.pumpAndSettle();
      await emit(tester, DemoData.shock);
      expect(inventory.items.single.status, ItemStatus.pendingConfirm);
      await tester.tap(find.text('Rivedi 1 carta'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('confirm-save')));
      await tester.pumpAndSettle();
      expect(inventory.items.single.status, ItemStatus.bulk);
    });
  });

  group('Conferma le carte disattivata', () {
    testWidgets('da vendere: aggiunte subito, contatore, totale e Annulla', (
      tester,
    ) async {
      final settings = FakeSettingsStore();
      await pump(tester, settings: settings);
      await tester.tap(find.byKey(const ValueKey('scan-option-confirm')));
      await tester.pumpAndSettle();
      expect(await settings.getString('scanner.confirmCards'), 'false');
      expect(
        tester.getSemantics(find.byKey(const ValueKey('scan-option-confirm'))),
        isSemantics(isToggled: false, hasToggledState: true),
      );

      await emit(tester, DemoData.shock);
      await emit(tester, DemoData.grizzlyBears);
      expect(find.text('2 carte aggiunte'), findsOneWidget);
      final total = Money.sum([
        DemoData.shock.priceEur!,
        DemoData.grizzlyBears.priceEur!,
      ]);
      expect(find.text('Totale ${total.format()}'), findsOneWidget);
      expect(feedback('Grizzly Bears aggiunta'), findsOneWidget);
      expect(
        inventory.items.every((i) => i.status == ItemStatus.toSell),
        isTrue,
      );
      expect(find.byKey(const ValueKey('scan-review')), findsNothing);

      await tester.tap(find.byKey(const ValueKey('scan-undo')));
      await tester.pumpAndSettle();
      expect(inventory.items.single.cardPrint, DemoData.shock);
      expect(find.text('1 carta aggiunta'), findsOneWidget);
      expect(find.byKey(const ValueKey('scan-feedback')), findsNothing);
      expect(find.text('Inquadra una o più carte'), findsOneWidget);
    });

    testWidgets('lotto bulk, anche più carte insieme', (tester) async {
      await pump(tester);
      await tester.tap(find.byKey(const ValueKey('scan-option-confirm')));
      await tester.tap(find.text('Lotto bulk'));
      await tester.pumpAndSettle();
      recognizer.emitAll([
        DemoData.shock,
        DemoData.grizzlyBears,
        DemoData.lavaSpike,
      ]);
      await tester.pumpAndSettle();
      expect(find.text('3 carte aggiunte'), findsOneWidget);
      expect(feedback('Lava Spike nel lotto bulk'), findsOneWidget);
      expect(inventory.items.every((i) => i.status == ItemStatus.bulk), isTrue);
    });

    testWidgets('il messaggio breve sparisce da solo', (tester) async {
      await pump(tester);
      await tester.tap(find.byKey(const ValueKey('scan-option-confirm')));
      await tester.pumpAndSettle();
      await emit(tester, DemoData.shock);
      expect(feedback('Shock aggiunta'), findsOneWidget);
      await tester.pump(const Duration(seconds: 3));
      await emit(tester, DemoData.solRing);
      expect(feedback('Sol Ring aggiunta'), findsOneWidget);
      // Il timer riparte con la carta nuova.
      await tester.pump(const Duration(seconds: 3));
      expect(feedback('Sol Ring aggiunta'), findsOneWidget);
      await tester.pump(ScannerScreen.feedbackDuration);
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('scan-feedback')), findsNothing);
      expect(find.text('2 carte aggiunte'), findsOneWidget);
    });
  });

  group('opzioni ricordate', () {
    testWidgets('dalle impostazioni salvate', (tester) async {
      await pump(
        tester,
        settings: FakeSettingsStore({
          'scanner.confirmCards': 'false',
          'scanner.destination': 'bulk',
        }),
      );
      await emit(tester, DemoData.shock);
      expect(inventory.items.single.status, ItemStatus.bulk);
      expect(find.text('1 carta aggiunta'), findsOneWidget);
    });

    testWidgets('migrazione: la vecchia modalità Lotto → bulk senza '
        'conferma', (tester) async {
      final settings = FakeSettingsStore({'scanner.mode': 'lot'});
      await pump(tester, settings: settings);
      await emit(tester, DemoData.shock);
      expect(inventory.items.single.status, ItemStatus.bulk);
      expect(await settings.getString('scanner.mode'), isNull);
      expect(await settings.getString('scanner.destination'), 'bulk');
    });
  });

  testWidgets('carta non risolta: messaggio di aiuto', (tester) async {
    await pump(tester);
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
    expect(inventory.items, isEmpty);
  });

  testWidgets('flash e chiusura', (tester) async {
    final router = await pump(tester);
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

  group('avviso riconoscimento del testo', () {
    testWidgets('appare per un problema persistente e sparisce da solo', (
      tester,
    ) async {
      await pump(tester);
      expect(
        find.text('Riconoscimento del testo non disponibile'),
        findsNothing,
      );
      recognizer.setHealth(RecognizerHealth.textRecognitionFailing);
      await tester.pumpAndSettle();
      expect(
        find.text('Riconoscimento del testo non disponibile'),
        findsOneWidget,
      );
      expect(
        find.text(
          'Il riconoscimento del testo non riesce a leggere le immagini '
          'della fotocamera.',
        ),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('scan-ocr-retry')), findsOneWidget);
      recognizer.setHealth(RecognizerHealth.ok);
      await tester.pumpAndSettle();
      expect(
        find.text('Riconoscimento del testo non disponibile'),
        findsNothing,
      );
    });

    testWidgets('motivi diversi: formato e nessun frame', (tester) async {
      await pump(tester);
      recognizer.setHealth(RecognizerHealth.unsupportedFrames);
      await tester.pumpAndSettle();
      expect(
        find.text(
          'La fotocamera invia immagini in un formato che il '
          'riconoscimento non sa leggere.',
        ),
        findsOneWidget,
      );
      recognizer.setHealth(RecognizerHealth.noFrames);
      await tester.pumpAndSettle();
      expect(
        find.text('La fotocamera non sta inviando immagini.'),
        findsOneWidget,
      );
    });

    testWidgets('Riprova riavvia il recognizer', (tester) async {
      final camera = FakeCameraRecognizer();
      addTearDown(camera.dispose);
      usePhoneSurface(tester);
      await pumpScannerApp(
        tester,
        initialLocation: AppRoutes.scan(),
        overrides: [
          recognizerOverride(camera),
          cameraPermissionProvider.overrideWithValue(
            FakeCameraPermission(CameraPermissionStatus.granted),
          ),
          inventoryRepositoryProvider.overrideWithValue(inventory),
        ],
      );
      expect(camera.starts, 1);
      camera.setHealth(RecognizerHealth.textRecognitionFailing);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('scan-ocr-retry')));
      await tester.pumpAndSettle();
      expect(camera.starts, 2);
      expect(camera.isRunning, isTrue);
      expect(
        find.text('Riconoscimento del testo non disponibile'),
        findsNothing,
      );
      expect(find.byKey(const ValueKey('camera-preview')), findsOneWidget);
    });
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
