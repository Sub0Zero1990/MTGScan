import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mtg_scanner/core/contracts/contracts.dart';
import 'package:mtg_scanner/core/di/providers.dart';
import 'package:mtg_scanner/features/marketplace/presentation/cardtrader_connect_screen.dart';

import '../../fakes/fakes.dart';
import 'cardtrader_test_utils.dart';

void main() {
  Future<CardTraderHarness> open(
    WidgetTester tester, {
    String? token,
    List<Override> overrides = const [],
  }) async {
    final h = CardTraderHarness(token: token);
    addTearDown(h.close);
    usePhoneSurface(tester);
    await pumpLocalized(
      tester,
      const CardTraderConnectScreen(),
      overrides: [
        cardTraderClientProvider.overrideWithValue(h.client),
        secureStoreProvider.overrideWithValue(h.secure),
        ...overrides,
      ],
    );
    return h;
  }

  testWidgets('token valido: verificato con /info e salvato in SecureStore', (
    tester,
  ) async {
    final settings = FakeSettingsStore();
    final h = await open(
      tester,
      overrides: [settingsStoreProvider.overrideWithValue(settings)],
    );
    h.adapter.onGet(
      '/info',
      (s) => s.reply(200, ctFixture('info')),
      headers: {'Authorization': 'Bearer abc123'},
    );
    expect(find.text('Collega CardTrader'), findsOneWidget);
    expect(find.text('Verifica e collega'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'abc123');
    await tester.tap(find.text('Verifica e collega'));
    await tester.pumpAndSettle();

    expect(await h.secure.read(SecureKeys.cardTraderToken), 'abc123');
    expect(find.text('Collegato come MTG Scanner'), findsOneWidget);
    expect(find.text('Scollega'), findsOneWidget);
    expect(find.byType(TextField), findsNothing);
    // Le vendite si leggono da ora in avanti.
    expect(await settings.getString(SettingsKeys.lastOrdersPoll), isNotNull);
  });

  testWidgets('token non valido: errore, niente salvato', (tester) async {
    final h = await open(tester);
    h.adapter.onGet(
      '/info',
      (s) => s.reply(401, ctFixture('error_unauthorized')),
    );
    await tester.enterText(find.byType(TextField), 'sbagliato');
    await tester.tap(find.text('Verifica e collega'));
    await tester.pumpAndSettle();
    expect(find.text('Token non valido'), findsOneWidget);
    expect(await h.secure.read(SecureKeys.cardTraderToken), isNull);
  });

  testWidgets('rete assente: messaggio dedicato', (tester) async {
    final h = await open(tester);
    h.adapter.onGet('/info', (s) => s.reply(503, {'error': 'down'}));
    await tester.enterText(find.byType(TextField), 'abc');
    await tester.tap(find.text('Verifica e collega'));
    await tester.pumpAndSettle();
    expect(
      find.text('Impossibile verificare il token: controlla la connessione.'),
      findsOneWidget,
    );
  });

  testWidgets('campo vuoto: nessuna chiamata', (tester) async {
    final h = await open(tester);
    await tester.tap(find.text('Verifica e collega'));
    await tester.pumpAndSettle();
    expect(find.text('Token non valido'), findsOneWidget);
    expect(h.requests, isEmpty);
  });

  testWidgets('già collegato: account e scollegamento', (tester) async {
    final h = CardTraderHarness();
    addTearDown(h.close);
    h.adapter.onGet('/info', (s) => s.reply(200, ctFixture('info')));
    usePhoneSurface(tester);
    await pumpLocalized(
      tester,
      const CardTraderConnectScreen(),
      overrides: [cardTraderClientProvider.overrideWithValue(h.client)],
    );
    expect(find.text('Collegato come MTG Scanner'), findsOneWidget);
    await tester.tap(find.text('Scollega'));
    await tester.pumpAndSettle();
    expect(await h.secure.read(SecureKeys.cardTraderToken), isNull);
    expect(find.text('Verifica e collega'), findsOneWidget);
    expect(find.text('CardTrader scollegato'), findsOneWidget);
  });

  testWidgets('apre la pagina del token', (tester) async {
    final opened = <Uri>[];
    await open(
      tester,
      overrides: [
        externalUrlLauncherProvider.overrideWithValue((uri) async {
          opened.add(uri);
          return true;
        }),
      ],
    );
    await tester.tap(find.text('Apri la pagina del token'));
    await tester.pump();
    expect(opened, [kCardTraderTokenPage]);
  });
}
