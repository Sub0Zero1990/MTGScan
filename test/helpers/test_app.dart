import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mtg_scanner/app.dart';
import 'package:mtg_scanner/core/contracts/contracts.dart';
import 'package:mtg_scanner/core/db/app_database.dart';
import 'package:mtg_scanner/core/di/providers.dart';
import 'package:mtg_scanner/core/fakes/fakes.dart';
import 'package:mtg_scanner/core/l10n/delegates.dart';
import 'package:mtg_scanner/core/platform/network_status.dart';
import 'package:mtg_scanner/core/router/app_router.dart';
import 'package:mtg_scanner/core/theme/app_theme.dart';

export 'package:flutter_riverpod/misc.dart' show Override;

/// Database Drift in memoria (richiede libsqlite3 sulla macchina di test).
AppDatabase createTestDatabase() => AppDatabase(NativeDatabase.memory());

/// Override di base per i test: DB in memoria, orologio fisso, recognizer
/// senza timer, rete Wi-Fi finta e nessun servizio in background (polling
/// ordini, price guide). I servizi dei contratti sono decisi da
/// [fakeServiceOverrides] (default) o dal grafo reale (`fakeServices: false`).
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
  networkStatusProvider.overrideWithValue(FixedNetworkStatus()),
  backgroundServicesProvider.overrideWith((ref) {}),
];

/// Override che forzano **tutti** i servizi dei contratti sui fake di WP0
/// (stesso grafo di `lib/core/di/` all'avvio di WP0), indipendentemente da
/// quali implementazioni reali i package abbiano già collegato nei propri
/// `*_providers.dart`.
///
/// È il default di [pumpTestApp], [pumpLocalized] e [createTestContainer]
/// (`fakeServices: true`): così i test di un package non cambiano
/// comportamento quando un altro package collega il proprio reale. Per
/// testare un'implementazione reale basta passarne l'override in
/// `overrides` (vince sull'override fake dello stesso provider).
List<Override> fakeServiceOverrides() => [
  catalogRepositoryProvider.overrideWith((ref) => FakeCatalogRepository()),
  inventoryRepositoryProvider.overrideWith(
    (ref) => FakeInventoryRepository(clock: ref.watch(clockProvider)),
  ),
  backupServiceProvider.overrideWith(
    (ref) => FakeBackupService(ref.watch(inventoryRepositoryProvider)),
  ),
  priceServiceProvider.overrideWith(
    (ref) => FakePriceService(clock: ref.watch(clockProvider)),
  ),
  feeCalculatorProvider.overrideWith((ref) => FakeFeeCalculator()),
  cardTraderClientProvider.overrideWith((ref) => FakeCardTraderClient()),
  cardmarketExporterProvider.overrideWith((ref) => FakeCardmarketExporter()),
  listingPlannerProvider.overrideWith(
    (ref) => FakeListingPlanner(
      inventory: ref.watch(inventoryRepositoryProvider),
      prices: ref.watch(priceServiceProvider),
      decks: ref.watch(deckRepositoryProvider),
      fees: ref.watch(feeCalculatorProvider),
    ),
  ),
  listingRepositoryProvider.overrideWith((ref) => FakeListingRepository()),
  salesRepositoryProvider.overrideWith((ref) => FakeSalesRepository()),
  deckRepositoryProvider.overrideWith(
    (ref) => FakeDeckRepository(clock: ref.watch(clockProvider)),
  ),
  deckCompletionServiceProvider.overrideWith(
    (ref) => FakeDeckCompletionService(
      decks: ref.watch(deckRepositoryProvider),
      inventory: ref.watch(inventoryRepositoryProvider),
      catalog: ref.watch(catalogRepositoryProvider),
      prices: ref.watch(priceServiceProvider),
    ),
  ),
  deckImporterProvider.overrideWith((ref) => FakeDeckImporter()),
  aiConnectionServiceProvider.overrideWith((ref) => FakeAiConnectionService()),
  aiDeckAdvisorProvider.overrideWith((ref) => FakeAiDeckAdvisor()),
  secureStoreProvider.overrideWith((ref) => FakeSecureStore()),
  settingsStoreProvider.overrideWith(
    (ref) => FakeSettingsStore({SettingsKeys.userName: DemoData.userName}),
  ),
];

/// Unisce liste di override: se lo stesso provider compare più volte vince
/// l'**ultimo** (Riverpod altrimenti lancia "override a provider twice").
List<Override> mergeOverrides(Iterable<Override> overrides) {
  final byOrigin = <Object, Override>{};
  for (final o in overrides) {
    // ignore: invalid_use_of_visible_for_testing_member
    byOrigin.remove(o.origin);
    // ignore: invalid_use_of_visible_for_testing_member
    byOrigin[o.origin] = o;
  }
  return byOrigin.values.toList();
}

List<Override> _testOverrides({
  required bool fakeServices,
  String? initialLocation,
  List<Override> overrides = const [],
}) => mergeOverrides([
  ...baseTestOverrides(),
  if (fakeServices) ...fakeServiceOverrides(),
  if (initialLocation != null)
    initialLocationProvider.overrideWithValue(initialLocation),
  ...overrides,
]);

/// `ProviderContainer` per unit test di servizi/provider (dispose
/// automatico a fine test). Stessi default di [pumpTestApp].
ProviderContainer createTestContainer({
  List<Override> overrides = const [],
  bool fakeServices = true,
}) {
  final c = ProviderContainer(
    overrides: _testOverrides(fakeServices: fakeServices, overrides: overrides),
  );
  addTearDown(c.dispose);
  return c;
}

/// Avvia l'app completa (router, shell, tema). Con [fakeServices] (default)
/// tutti i servizi sono i fake di WP0; i test di integrazione (WP-H)
/// passano `fakeServices: false` per usare il grafo reale.
Future<void> pumpTestApp(
  WidgetTester tester, {
  List<Override> overrides = const [],
  String? initialLocation,
  bool fakeServices = true,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: _testOverrides(
        fakeServices: fakeServices,
        initialLocation: initialLocation,
        overrides: overrides,
      ),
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
  bool fakeServices = true,
}) async {
  if (surfaceSize != null) {
    await tester.binding.setSurfaceSize(surfaceSize);
    addTearDown(() => tester.binding.setSurfaceSize(null));
  }
  await tester.pumpWidget(
    ProviderScope(
      overrides: _testOverrides(
        fakeServices: fakeServices,
        overrides: overrides,
      ),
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
