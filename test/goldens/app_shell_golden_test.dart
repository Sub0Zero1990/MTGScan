@Tags(['golden'])
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mtg_scanner/core/router/app_shell.dart';
import 'package:mtg_scanner/core/theme/app_theme.dart';

import '../fakes/fakes.dart';

void main() {
  testWidgets('shell: barra inferiore con Scan centrale', (tester) async {
    usePhoneSurface(tester);
    await pumpLocalized(
      tester,
      AppShellScaffold(
        currentTab: ShellTab.home,
        onTabSelected: (_) {},
        onScanPressed: () {},
        body: const SafeArea(
          child: Padding(
            padding: EdgeInsets.all(AppSpacing.screen),
            child: Text('MTG Scanner', style: AppTextStyles.screenTitle),
          ),
        ),
      ),
    );
    await expectLater(
      find.byType(AppShellScaffold),
      matchesGoldenFile('goldens/app_shell.png'),
    );
  });

  testWidgets('shell: tab Inventario selezionato', (tester) async {
    usePhoneSurface(tester, size: const Size(407, 120));
    await pumpLocalized(
      tester,
      Align(
        alignment: Alignment.bottomCenter,
        child: AppBottomNav(
          currentTab: ShellTab.inventory,
          onTabSelected: (_) {},
          onScanPressed: () {},
        ),
      ),
    );
    await expectLater(
      find.byType(AppBottomNav),
      matchesGoldenFile('goldens/bottom_nav_inventory.png'),
    );
  });
}
