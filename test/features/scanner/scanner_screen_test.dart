import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mtg_scanner/core/di/providers.dart';
import 'package:mtg_scanner/core/domain/domain.dart';
import 'package:mtg_scanner/core/router/routes.dart';
import 'package:mtg_scanner/features/scanner/application/camera_permission.dart';
import 'package:mtg_scanner/features/scanner/presentation/confirm_card_screen.dart';
import 'package:mtg_scanner/features/scanner/presentation/scanner_screen.dart';
import 'package:mtg_scanner/features/scanner/presentation/widgets/scanned_cards_sheet.dart';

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

  Finder button() => find.byKey(const ValueKey('scan-list-button'));
  String buttonText(WidgetTester tester, String key) =>
      tester.widget<Text>(find.byKey(ValueKey(key))).data!;
  Finder row(int id) => find.byKey(ValueKey('inventory-row-$id'));
  Finder swipe(int id) => find.byKey(ValueKey('swipe-$id'));
  int idOf(CardPrint p) =>
      inventory.items.firstWhere((i) => i.cardPrint == p).id;
  ItemStatus statusOf(CardPrint p) =>
      inventory.items.firstWhere((i) => i.cardPrint == p).status;

  Future<void> openList(WidgetTester tester) async {
    await tester.tap(button());
    await tester.pumpAndSettle();
    expect(find.byType(ScannedCardsSheet), findsOneWidget);
  }

  Future<void> closeList(WidgetTester tester) async {
    // Tocco sopra il modale (barriera).
    await tester.tapAt(const Offset(200, 20));
    await tester.pumpAndSettle();
    expect(find.byType(ScannedCardsSheet), findsNothing);
  }

  group('modalità unica, senza opzioni', () {
    testWidgets('anteprima finta, guida, nessuna opzione rapida, recognizer '
        'avviato', (tester) async {
      await pump(tester);
      expect(find.text('Anteprima fotocamera'), findsOneWidget);
      expect(find.text('Carta inquadrata'), findsOneWidget);
      expect(find.text('Inquadra una o più carte'), findsOneWidget);
      for (final old in [
        'Conferma',
        'Da vendere',
        'Lotto bulk',
        'Singola',
        'Raffica',
        'Lotto',
      ]) {
        expect(find.text(old), findsNothing, reason: old);
      }
      expect(find.byKey(const ValueKey('scan-option-confirm')), findsNothing);
      expect(find.byKey(const ValueKey('scan-destination')), findsNothing);
      expect(recognizer.isRunning, isTrue);
      // Il pulsante c'è sempre: a zero carte non apre niente.
      expect(buttonText(tester, 'scan-list-title'), 'Carte scansionate (0)');
      await tester.tap(button());
      await tester.pumpAndSettle();
      expect(find.byType(ScannedCardsSheet), findsNothing);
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

    testWidgets('pulsante accessibile, grande e su schermi stretti', (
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
      await emit(tester, DemoData.smotheringTithe);
      expect(tester.takeException(), isNull);
      expect(tester.getSize(button()).height, greaterThanOrEqualTo(48));
      expect(
        tester.getSemantics(button()),
        isSemantics(
          isButton: true,
          isEnabled: true,
          hasEnabledState: true,
          label: 'Carte scansionate (1). 1 da confermare. Totale 24,90 €',
          hint: 'Apri la lista delle carte scansionate',
        ),
      );
    });
  });

  group('carte scansionate', () {
    testWidgets('ogni carta va in inventario Da confermare: pulsante con '
        'conteggio e totale, messaggio con Annulla', (tester) async {
      await pump(tester);
      for (final p in [
        DemoData.rhysticStudy,
        DemoData.lightningBoltIt,
        DemoData.smotheringTithe,
        DemoData.beastWithin,
      ]) {
        await emit(tester, p);
      }
      expect(buttonText(tester, 'scan-list-title'), 'Carte scansionate (4)');
      expect(buttonText(tester, 'scan-list-subtitle'), '4 da confermare');
      expect(buttonText(tester, 'scan-list-total'), 'Totale 65,45 €');
      expect(feedback('Beast Within da confermare'), findsOneWidget);
      expect(
        inventory.items.every((i) => i.status == ItemStatus.pendingConfirm),
        isTrue,
      );
      await tester.tap(find.byKey(const ValueKey('scan-undo')));
      await tester.pumpAndSettle();
      expect(inventory.items, hasLength(3));
      expect(buttonText(tester, 'scan-list-title'), 'Carte scansionate (3)');
      expect(find.byKey(const ValueKey('scan-feedback')), findsNothing);
    });

    testWidgets('più carte insieme finiscono tutte nella lista', (
      tester,
    ) async {
      await pump(tester);
      recognizer.emitAll([
        DemoData.rhysticStudy,
        DemoData.smotheringTithe,
        DemoData.beastWithin,
      ]);
      await tester.pumpAndSettle();
      expect(buttonText(tester, 'scan-list-title'), 'Carte scansionate (3)');
      expect(inventory.items, hasLength(3));
    });

    testWidgets('il messaggio breve sparisce da solo', (tester) async {
      await pump(tester);
      await emit(tester, DemoData.shock);
      expect(feedback('Shock da confermare'), findsOneWidget);
      await tester.pump(const Duration(seconds: 3));
      await emit(tester, DemoData.solRing);
      expect(feedback('Sol Ring da confermare'), findsOneWidget);
      // Il timer riparte con la carta nuova.
      await tester.pump(const Duration(seconds: 3));
      expect(feedback('Sol Ring da confermare'), findsOneWidget);
      await tester.pump(ScannerScreen.feedbackDuration);
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('scan-feedback')), findsNothing);
      expect(buttonText(tester, 'scan-list-title'), 'Carte scansionate (2)');
    });

    testWidgets('lista: nome, set, prezzo e totale; fotocamera ferma finché '
        'è aperta', (tester) async {
      await pump(tester);
      await emit(tester, DemoData.lightningBoltIt);
      await emit(tester, DemoData.smotheringTithe);
      await openList(tester);
      expect(recognizer.isRunning, isFalse);
      expect(find.text('Carte scansionate'), findsOneWidget);
      expect(
        tester
            .widget<Text>(find.byKey(const ValueKey('scan-sheet-total')))
            .data,
        'Totale 26,10 €',
      );
      expect(
        tester
            .widget<Text>(find.byKey(const ValueKey('scan-sheet-summary')))
            .data,
        '2 carte · 2 da confermare',
      );
      expect(row(idOf(DemoData.lightningBoltIt)), findsOneWidget);
      expect(find.textContaining('CLB · IT · NM'), findsOneWidget);
      expect(find.text('24,90 €'), findsOneWidget);
      expect(find.text('Da confermare'), findsNWidgets(2));
      expect(find.text('Conferma tutte: Da vendere'), findsOneWidget);
      await closeList(tester);
      expect(recognizer.isRunning, isTrue);
    });

    testWidgets('Rivedi tutte → Conferma carta "1 di N" sopra la lista; al '
        'ritorno la lista è aggiornata', (tester) async {
      final router = await pump(tester);
      await emit(tester, DemoData.rhysticStudy);
      await emit(tester, DemoData.solRing);
      await openList(tester);
      await tester.tap(find.byKey(const ValueKey('scan-review-all')));
      await tester.pumpAndSettle();
      expect(find.byType(ConfirmCardScreen), findsOneWidget);
      expect(find.text('1 di 2'), findsOneWidget);
      expect(
        router.state.uri.queryParameters['ids'],
        inventory.items.map((i) => i.id).join(','),
      );
      expect(recognizer.isRunning, isFalse);
      await tester.tap(find.byKey(const ValueKey('confirm-save')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('confirm-skip')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('confirm-close')));
      await tester.pumpAndSettle();
      // Di nuovo la lista, con lo stato nuovo.
      expect(find.byType(ScannedCardsSheet), findsOneWidget);
      expect(statusOf(DemoData.rhysticStudy), ItemStatus.toSell);
      expect(
        tester
            .widget<Text>(find.byKey(const ValueKey('scan-sheet-summary')))
            .data,
        '2 carte · 1 da confermare',
      );
      expect(
        find.descendant(
          of: row(idOf(DemoData.rhysticStudy)),
          matching: find.text('Da vendere'),
        ),
        findsOneWidget,
      );
      await closeList(tester);
      expect(recognizer.isRunning, isTrue);
      expect(buttonText(tester, 'scan-list-subtitle'), '1 da confermare');
    });

    testWidgets('tocco su una carta → Conferma carta solo per quella', (
      tester,
    ) async {
      final router = await pump(tester);
      await emit(tester, DemoData.rhysticStudy);
      await emit(tester, DemoData.solRing);
      await openList(tester);
      final rhystic = idOf(DemoData.rhysticStudy);
      await tester.tap(row(rhystic));
      await tester.pumpAndSettle();
      expect(find.text('1 di 1'), findsOneWidget);
      expect(router.state.uri.queryParameters['ids'], '$rhystic');
    });

    testWidgets('Conferma tutte con il default (Da vendere), poi Annulla', (
      tester,
    ) async {
      await pump(tester);
      await emit(tester, DemoData.rhysticStudy);
      await emit(tester, DemoData.solRing);
      await openList(tester);
      await tester.tap(find.byKey(const ValueKey('scan-confirm-all')));
      await tester.pumpAndSettle();
      expect(
        inventory.items.every((i) => i.status == ItemStatus.toSell),
        isTrue,
      );
      expect(find.text('2 carte: Da vendere'), findsOneWidget);
      expect(
        tester
            .widget<Text>(find.byKey(const ValueKey('scan-sheet-summary')))
            .data,
        '2 carte',
      );
      // Niente più da confermare: pulsante disattivato.
      await tester.tap(find.byKey(const ValueKey('scan-confirm-all')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('quick-undo')));
      await tester.pumpAndSettle();
      expect(
        inventory.items.every((i) => i.status == ItemStatus.pendingConfirm),
        isTrue,
      );
      await closeList(tester);
      expect(buttonText(tester, 'scan-list-subtitle'), '2 da confermare');
    });

    testWidgets('Conferma tutte appena aperta la lista: usa l\'impostazione '
        'salvata anche se lo stream non è ancora arrivato', (tester) async {
      await pump(
        tester,
        settings: _SlowQuickConfirmSettings({
          'inventory.quickConfirmStatus': 'toKeep',
        }),
      );
      await emit(tester, DemoData.shock);
      await openList(tester);
      await tester.tap(find.byKey(const ValueKey('scan-confirm-all')));
      await tester.pumpAndSettle();
      expect(statusOf(DemoData.shock), ItemStatus.toKeep);
      expect(find.text('1 carta: Da tenere'), findsOneWidget);
    });

    testWidgets('Conferma tutte con Da tenere dalle impostazioni', (
      tester,
    ) async {
      await pump(
        tester,
        settings: FakeSettingsStore({'inventory.quickConfirmStatus': 'toKeep'}),
      );
      await emit(tester, DemoData.shock);
      await openList(tester);
      expect(find.text('Conferma tutte: Da tenere'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('scan-confirm-all')));
      await tester.pumpAndSettle();
      expect(statusOf(DemoData.shock), ItemStatus.toKeep);
    });

    testWidgets('swipe nella lista come nell\'Inventario, con Annulla', (
      tester,
    ) async {
      await pump(tester);
      await emit(tester, DemoData.rhysticStudy);
      await emit(tester, DemoData.solRing);
      await emit(tester, DemoData.solRing);
      await openList(tester);
      final rhystic = idOf(DemoData.rhysticStudy);
      final sol = idOf(DemoData.solRing);

      await tester.drag(swipe(rhystic), const Offset(300, 0));
      await tester.pumpAndSettle();
      expect(statusOf(DemoData.rhysticStudy), ItemStatus.toSell);
      expect(find.text('Rhystic Study: Da vendere'), findsOneWidget);
      // Confermata: niente più swipe a destra.
      expect(
        tester.widget<Dismissible>(swipe(rhystic)).direction,
        DismissDirection.endToStart,
      );

      await tester.drag(swipe(sol), const Offset(-300, 0));
      await tester.pumpAndSettle();
      expect(inventory.items.single.cardPrint, DemoData.rhysticStudy);
      expect(find.text('Sol Ring ×2 rimosse'), findsOneWidget);
      expect(
        tester
            .widget<Text>(find.byKey(const ValueKey('scan-sheet-summary')))
            .data,
        '1 carta',
      );
      await tester.tap(find.byKey(const ValueKey('quick-undo')));
      await tester.pumpAndSettle();
      expect(inventory.items, hasLength(2));
      expect(
        tester
            .widget<Text>(find.byKey(const ValueKey('scan-sheet-summary')))
            .data,
        '3 carte · 2 da confermare',
      );
      await closeList(tester);
      expect(buttonText(tester, 'scan-list-title'), 'Carte scansionate (3)');
    });

    testWidgets('swipe a sinistra su una riga con copie di prima: toglie '
        'solo quelle scansionate (etichetta e messaggio)', (tester) async {
      await inventory.addItem(
        InventoryItemDraft(
          cardPrint: DemoData.solRing,
          language: DemoData.solRing.lang,
          condition: Condition.defaultScanned,
          status: ItemStatus.pendingConfirm,
          quantity: 2,
        ),
      );
      await pump(tester);
      await emit(tester, DemoData.solRing);
      await openList(tester);
      final sol = idOf(DemoData.solRing);
      await tester.drag(swipe(sol), const Offset(-120, 0));
      await tester.pump();
      expect(find.text('Rimuovi 1 copia'), findsOneWidget);
      await tester.pumpAndSettle();
      await tester.drag(swipe(sol), const Offset(-300, 0));
      await tester.pumpAndSettle();
      expect(find.text('Sol Ring rimossa'), findsOneWidget);
      expect(inventory.items.single.quantity, 2);
      await tester.tap(find.byKey(const ValueKey('quick-undo')));
      await tester.pumpAndSettle();
      expect(inventory.items.single.quantity, 3);
      expect(row(sol), findsOneWidget);
    });

    testWidgets('la lista aperta segue l\'inventario dal vivo', (tester) async {
      await pump(tester);
      await emit(tester, DemoData.rhysticStudy);
      await emit(tester, DemoData.shock);
      await openList(tester);
      await inventory.deleteItem(idOf(DemoData.shock));
      await inventory.setStatus(idOf(DemoData.rhysticStudy), ItemStatus.toKeep);
      await tester.pumpAndSettle();
      expect(find.text('Shock'), findsNothing);
      expect(
        find.descendant(
          of: row(idOf(DemoData.rhysticStudy)),
          matching: find.text('Da tenere'),
        ),
        findsOneWidget,
      );
      expect(
        tester
            .widget<Text>(find.byKey(const ValueKey('scan-sheet-summary')))
            .data,
        '1 carta',
      );
    });

    testWidgets('vecchie opzioni salvate: ignorate e rimosse', (tester) async {
      final settings = FakeSettingsStore({
        'scanner.mode': 'lot',
        'scanner.confirmCards': 'false',
        'scanner.destination': 'bulk',
      });
      await pump(tester, settings: settings);
      await emit(tester, DemoData.shock);
      expect(statusOf(DemoData.shock), ItemStatus.pendingConfirm);
      for (final key in [
        'scanner.mode',
        'scanner.confirmCards',
        'scanner.destination',
      ]) {
        expect(await settings.getString(key), isNull, reason: key);
      }
    });
  });

  testWidgets('Home: "Da confermare" e contatori seguono scansione e '
      'Conferma tutte', (tester) async {
    usePhoneSurface(tester);
    await pumpTestApp(
      tester,
      initialLocation: AppRoutes.home,
      overrides: [
        recognizerOverride(recognizer),
        inventoryRepositoryProvider.overrideWithValue(inventory),
        settingsStoreProvider.overrideWithValue(
          FakeSettingsStore({'inventory.quickConfirmStatus': 'toKeep'}),
        ),
      ],
    );
    String stat(ItemStatus s) => tester
        .widget<Text>(
          find
              .descendant(
                of: find.byKey(ValueKey('home-stat-${s.name}')),
                matching: find.byType(Text),
              )
              .first,
        )
        .data!;
    expect(stat(ItemStatus.toKeep), '0');

    await tester.tap(find.byKey(const ValueKey('nav-scan')));
    await tester.pumpAndSettle();
    recognizer.emitAll([
      DemoData.rhysticStudy,
      DemoData.solRing,
      DemoData.shock,
    ]);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('scan-close')));
    await tester.pumpAndSettle();
    expect(find.text('3 carte da confermare'), findsOneWidget);

    // Nuova sessione: la lista è vuota, le carte restano da confermare in
    // inventario (e in Home).
    await tester.tap(find.byKey(const ValueKey('nav-scan')));
    await tester.pumpAndSettle();
    expect(buttonText(tester, 'scan-list-title'), 'Carte scansionate (0)');
    await emit(tester, DemoData.beastWithin);
    await openList(tester);
    await tester.tap(find.byKey(const ValueKey('scan-confirm-all')));
    await tester.pumpAndSettle();
    await closeList(tester);
    await tester.tap(find.byKey(const ValueKey('scan-close')));
    await tester.pumpAndSettle();
    expect(find.text('3 carte da confermare'), findsOneWidget);
    expect(stat(ItemStatus.toKeep), '1');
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

/// Impostazioni in cui lo stream della conferma rapida non emette (ancora).
class _SlowQuickConfirmSettings extends FakeSettingsStore {
  _SlowQuickConfirmSettings(super.initial);

  @override
  Stream<String?> watchString(String key) =>
      key == 'inventory.quickConfirmStatus'
      ? StreamController<String?>.broadcast().stream
      : super.watchString(key);
}
