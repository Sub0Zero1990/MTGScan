import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mtg_scanner/core/contracts/contracts.dart';
import 'package:mtg_scanner/core/di/providers.dart';
import 'package:mtg_scanner/core/domain/domain.dart';
import 'package:mtg_scanner/core/l10n/delegates.dart';
import 'package:mtg_scanner/core/router/routes.dart';
import 'package:mtg_scanner/core/theme/app_theme.dart';
import 'package:mtg_scanner/features/scanner/application/camera_card_recognizer.dart';
import 'package:mtg_scanner/features/scanner/application/camera_permission.dart';
import 'package:mtg_scanner/features/scanner/presentation/confirm_card_screen.dart';
import 'package:mtg_scanner/features/scanner/presentation/scanner_screen.dart';

import '../../fakes/fakes.dart';

/// Recognizer finto che si dichiara "a fotocamera vera" (per i test del
/// permesso): anteprima finta, nessun plugin.
class FakeCameraRecognizer extends FakeCardRecognizer
    implements CameraCardRecognizer {
  int starts = 0;

  @override
  Future<void> start() async {
    starts++;
    await super.start();
  }

  @override
  Widget buildPreview(BuildContext context) =>
      const ColoredBox(key: ValueKey('camera-preview'), color: Colors.black);
}

class FakeCameraPermission implements CameraPermissionService {
  FakeCameraPermission(this.current, {this.afterRequest});

  CameraPermissionStatus current;
  CameraPermissionStatus? afterRequest;
  int requests = 0;
  int settingsOpened = 0;

  @override
  Future<CameraPermissionStatus> status() async => current;

  @override
  Future<CameraPermissionStatus> request() async {
    requests++;
    return current = afterRequest ?? current;
  }

  @override
  Future<bool> openSettings() async {
    settingsOpened++;
    return true;
  }
}

/// Selettori finti di altri package (WP-A ricerca carte, WP-C posizioni):
/// restituiscono un valore al tocco, come le schermate vere in modalità
/// selettore.
class FakePicker<T> extends StatelessWidget {
  const FakePicker({super.key, required this.value, required this.label});

  final T? value;
  final String label;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(
      child: TextButton(
        key: ValueKey('fake-picker-$label'),
        onPressed: () => context.pop(value),
        child: Text(label),
      ),
    ),
  );
}

/// App minima con il router dello scanner (scanner, conferma, selettori
/// finti), tema e localizzazioni. Restituisce il router.
Future<GoRouter> pumpScannerApp(
  WidgetTester tester, {
  required String initialLocation,
  List<Override> overrides = const [],
  StorageLocation? pickedLocation = DemoData.binder2,
  CardPrint? pickedPrint,
}) async {
  final router = GoRouter(
    initialLocation: initialLocation,
    routes: [
      GoRoute(path: '/', builder: (_, _) => const Scaffold()),
      GoRoute(
        path: AppRoutes.scanPath,
        builder: (_, s) => ScannerScreen(
          initialMode: ScanMode.fromName(s.uri.queryParameters['mode']),
        ),
      ),
      GoRoute(
        path: AppRoutes.confirmPath,
        builder: (_, s) => ConfirmCardScreen(
          itemIds: s.uri.queryParameters['ids']
              ?.split(',')
              .map(int.tryParse)
              .whereType<int>()
              .toList(),
          initialIndex: int.tryParse(s.uri.queryParameters['index'] ?? '') ?? 0,
        ),
      ),
      GoRoute(
        path: AppRoutes.settingsLocations,
        builder: (_, _) =>
            FakePicker<StorageLocation>(value: pickedLocation, label: 'loc'),
      ),
      GoRoute(
        path: AppRoutes.catalogSearchPath,
        builder: (_, s) => FakePicker<CardPrint>(
          value: pickedPrint,
          label: 'print:${s.uri.queryParameters['q']}',
        ),
      ),
      GoRoute(path: AppRoutes.home, builder: (_, _) => const Scaffold()),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    ProviderScope(
      overrides: mergeOverrides([
        ...baseTestOverrides(),
        ...fakeServiceOverrides(),
        ...overrides,
      ]),
      child: MaterialApp.router(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.dark(),
        locale: kAppLocale,
        supportedLocales: kSupportedLocales,
        localizationsDelegates: kLocalizationsDelegates,
        routerConfig: router,
      ),
    ),
  );
  await tester.pumpAndSettle();
  return router;
}

/// Override del recognizer con un'istanza controllata dal test.
Override recognizerOverride(CardRecognizer recognizer) =>
    cardRecognizerProvider.overrideWith((ref) => recognizer);

/// Inventario vuoto con le posizioni demo e orologio fisso.
FakeInventoryRepository emptyInventory() => FakeInventoryRepository(
  items: const [],
  locations: DemoData.locations,
  clock: () => DemoData.now,
);
