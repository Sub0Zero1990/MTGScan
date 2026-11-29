import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mtg_scanner/app.dart';
import 'package:mtg_scanner/core/db/app_database.dart';
import 'package:mtg_scanner/core/di/providers.dart';
import 'package:mtg_scanner/core/fakes/fakes.dart';
import 'package:mtg_scanner/core/l10n/delegates.dart';
import 'package:mtg_scanner/core/router/app_router.dart';
import 'package:mtg_scanner/core/theme/app_theme.dart';

export 'package:flutter_riverpod/misc.dart' show Override;

/// Database Drift in memoria (richiede libsqlite3 sulla macchina di test).
AppDatabase createTestDatabase() => AppDatabase(NativeDatabase.memory());

/// Override di base per i test: DB in memoria, orologio fisso e recognizer
/// senza timer. I provider non elencati usano i fake di default.
List<Override> baseTestOverrides({AppDatabase? database, DateTime? now}) => [
  appDatabaseProvider.overrideWith((ref) {
    final db = database ?? createTestDatabase();
    ref.onDispose(db.close);
    return db;
  }),
  clockProvider.overrideWithValue(() => now ?? DemoData.now),
  cardRecognizerProvider.overrideWith((ref) {
    final r = FakeCardRecognizer();
    ref.onDispose(r.dispose);
    return r;
  }),
];

/// Avvia l'app completa (router, shell, tema) sui fake.
Future<void> pumpTestApp(
  WidgetTester tester, {
  List<Override> overrides = const [],
  String? initialLocation,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        ...baseTestOverrides(),
        if (initialLocation != null)
          initialLocationProvider.overrideWithValue(initialLocation),
        ...overrides,
      ],
      child: const MtgScannerApp(),
    ),
  );
  await tester.pumpAndSettle();
}

/// Monta un singolo widget con tema, localizzazioni e provider (senza
/// router). Per i widget che usano `context.push` usare [pumpTestApp].
Future<void> pumpLocalized(
  WidgetTester tester,
  Widget child, {
  List<Override> overrides = const [],
  Size? surfaceSize,
}) async {
  if (surfaceSize != null) {
    await tester.binding.setSurfaceSize(surfaceSize);
    addTearDown(() => tester.binding.setSurfaceSize(null));
  }
  await tester.pumpWidget(
    ProviderScope(
      overrides: [...baseTestOverrides(), ...overrides],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.dark(),
        locale: kAppLocale,
        supportedLocales: kSupportedLocales,
        localizationsDelegates: kLocalizationsDelegates,
        home: child,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

/// Dimensione telefono del mockup (punti logici) per i golden.
const Size kPhoneSize = Size(407, 880);

/// Imposta la superficie a [kPhoneSize] con DPR 1 (golden leggeri).
void usePhoneSurface(WidgetTester tester, {Size size = kPhoneSize}) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}
