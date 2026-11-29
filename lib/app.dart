import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'core/l10n/delegates.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';

/// Radice dell'app.
class MtgScannerApp extends ConsumerWidget {
  const MtgScannerApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => MaterialApp.router(
    onGenerateTitle: (context) => 'MTG Scanner',
    debugShowCheckedModeBanner: false,
    theme: AppTheme.dark(),
    darkTheme: AppTheme.dark(),
    themeMode: ThemeMode.dark,
    locale: kAppLocale,
    supportedLocales: kSupportedLocales,
    localizationsDelegates: kLocalizationsDelegates,
    routerConfig: ref.watch(appRouterProvider),
  );
}
