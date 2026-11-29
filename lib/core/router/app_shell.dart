import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';
import '../theme/app_theme.dart';
import 'routes.dart';

/// Indici dei rami della shell (il pulsante Scan non è un ramo).
enum ShellTab { home, inventory, listings, decks }

/// Shell collegata a go_router.
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) => AppShellScaffold(
    currentTab: ShellTab.values[navigationShell.currentIndex],
    onTabSelected: (tab) => navigationShell.goBranch(
      tab.index,
      initialLocation: tab.index == navigationShell.currentIndex,
    ),
    onScanPressed: () => context.push(AppRoutes.scan()),
    body: navigationShell,
  );
}

/// Scaffold della shell, indipendente dal router (usato nei golden).
class AppShellScaffold extends StatelessWidget {
  const AppShellScaffold({
    super.key,
    required this.currentTab,
    required this.onTabSelected,
    required this.onScanPressed,
    required this.body,
  });

  final ShellTab currentTab;
  final ValueChanged<ShellTab> onTabSelected;
  final VoidCallback onScanPressed;
  final Widget body;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: body,
    bottomNavigationBar: AppBottomNav(
      currentTab: currentTab,
      onTabSelected: onTabSelected,
      onScanPressed: onScanPressed,
    ),
  );
}

/// Barra inferiore: Home, Inventario, [Scan], Annunci, Mazzi.
class AppBottomNav extends StatelessWidget {
  const AppBottomNav({
    super.key,
    required this.currentTab,
    required this.onTabSelected,
    required this.onScanPressed,
  });

  final ShellTab currentTab;
  final ValueChanged<ShellTab> onTabSelected;
  final VoidCallback onScanPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    Widget item(
      ShellTab tab,
      IconData icon,
      IconData selectedIcon,
      String label,
    ) => Expanded(
      child: _NavItem(
        key: ValueKey('nav-${tab.name}'),
        icon: currentTab == tab ? selectedIcon : icon,
        label: label,
        selected: currentTab == tab,
        onTap: () => onTabSelected(tab),
      ),
    );
    return Material(
      color: AppColors.background,
      shape: const Border(top: BorderSide(color: AppColors.divider)),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: AppSizes.bottomNavHeight,
          child: Row(
            children: [
              item(
                ShellTab.home,
                Icons.home_outlined,
                Icons.home_outlined,
                l10n.navHome,
              ),
              item(
                ShellTab.inventory,
                Icons.copy_outlined,
                Icons.copy_outlined,
                l10n.navInventory,
              ),
              Expanded(
                child: Center(
                  child: _ScanButton(
                    tooltip: l10n.navScan,
                    onPressed: onScanPressed,
                  ),
                ),
              ),
              item(
                ShellTab.listings,
                Icons.sell_outlined,
                Icons.sell_outlined,
                l10n.navListings,
              ),
              item(
                ShellTab.decks,
                Icons.layers_outlined,
                Icons.layers_outlined,
                l10n.navDecks,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    super.key,
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.textPrimary : AppColors.textSecondary;
    return Semantics(
      selected: selected,
      button: true,
      label: label,
      excludeSemantics: true,
      child: InkResponse(
        onTap: onTap,
        radius: 36,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: AppSpacing.xs),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.visible,
              softWrap: false,
              style: AppTextStyles.navLabel.copyWith(
                color: color,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ScanButton extends StatelessWidget {
  const _ScanButton({required this.tooltip, required this.onPressed});

  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: tooltip,
    child: Material(
      key: const ValueKey('nav-scan'),
      color: AppColors.accent,
      shape: const CircleBorder(),
      elevation: 0,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onPressed,
        child: const SizedBox.square(
          dimension: AppSizes.scanButton,
          child: Icon(
            Icons.document_scanner_outlined,
            color: AppColors.textOnAccent,
            size: 28,
          ),
        ),
      ),
    ),
  );
}
