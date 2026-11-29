import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/di/providers.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/widgets.dart';
import '../l10n/generated/settings_l10n.dart';

/// Hub Impostazioni (icona in alto a destra della Home). OWNER: WP-H.
/// Le sotto-pagine appartengono ai rispettivi package.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = SettingsL10n.of(context);
    final cardTrader = ref.watch(_cardTraderConnectedProvider).value ?? false;
    final ai = ref.watch(_aiConnectedProvider).value ?? false;
    String status(bool connected) =>
        connected ? l10n.settingsConnected : l10n.settingsNotConnected;

    Widget row(
      String title,
      IconData icon,
      String route, {
      String? subtitle,
      bool last = false,
    }) => AppListRow(
      leading: IconTile(icon: icon, size: 36),
      title: title,
      subtitle: subtitle,
      showChevron: true,
      divider: !last,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.l,
        vertical: AppSpacing.m,
      ),
      // Al ritorno da una sotto-pagina (es. Collega CardTrader) lo stato
      // "Collegato" va riletto: `isConnected()` non è uno stream.
      onTap: () => unawaited(
        context.push<Object?>(route).then((_) {
          if (context.mounted) ref.invalidate(_cardTraderConnectedProvider);
        }),
      ),
    );

    Widget group(String title, List<Widget> rows) => Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(title: title),
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(children: rows),
          ),
        ],
      ),
    );

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screen),
          children: [
            const DetailBackRow(),
            Text(l10n.settingsTitle, style: AppTextStyles.screenTitle),
            const SizedBox(height: AppSpacing.xxl),
            group(l10n.settingsSectionAccounts, [
              row(
                l10n.settingsCardTrader,
                Icons.storefront_outlined,
                AppRoutes.settingsCardTrader,
                subtitle: status(cardTrader),
              ),
              row(
                l10n.settingsOpenRouter,
                Icons.auto_awesome_outlined,
                AppRoutes.aiConnect,
                subtitle: status(ai),
                last: true,
              ),
            ]),
            group(l10n.settingsSectionCollection, [
              row(
                l10n.settingsLocations,
                Icons.inventory_2_outlined,
                AppRoutes.settingsLocations,
              ),
              row(
                l10n.settingsBackup,
                Icons.backup_outlined,
                AppRoutes.settingsBackup,
                last: true,
              ),
            ]),
            group(l10n.settingsSectionSelling, [
              row(
                l10n.settingsFees,
                Icons.percent,
                AppRoutes.settingsFees,
                last: true,
              ),
            ]),
          ],
        ),
      ),
    );
  }
}

final _cardTraderConnectedProvider = FutureProvider.autoDispose<bool>(
  (ref) => ref.watch(cardTraderClientProvider).isConnected(),
);

final _aiConnectedProvider = StreamProvider.autoDispose<bool>(
  (ref) => ref
      .watch(aiConnectionServiceProvider)
      .watchStatus()
      .map((s) => s.connected),
);
