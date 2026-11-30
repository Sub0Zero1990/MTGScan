@Tags(['golden'])
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:mtg_scanner/app.dart';
import 'package:mtg_scanner/core/router/routes.dart';

import '../fakes/fakes.dart';

void main() {
  testWidgets('Impostazioni con la conferma rapida', (tester) async {
    usePhoneSurface(tester);
    await pumpTestApp(tester, initialLocation: AppRoutes.settings);
    await expectLater(
      find.byType(MtgScannerApp),
      matchesGoldenFile('goldens/settings.png'),
    );
  });
}
