import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/di/providers.dart';
import '../../../core/domain/domain.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/widgets.dart';
import '../../inventory/application/inventory_controllers.dart';
import '../application/home_controllers.dart';
import '../l10n/generated/home_l10n.dart';

/// Home (p. 1 del mockup): saluto, card gialla "Pronte da vendere" con
/// totale e "Rivedi e pubblica", barra segmentata con i contatori per stato
/// e la lista "Da fare" (da `todoItemsProvider`). L'icona in alto a destra
/// apre le Impostazioni.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = HomeL10n.of(context);
    final name = ref.watch(homeUserNameProvider).value;
    final plan = ref.watch(homeSellPlanProvider).value;
    final stats = ref.watch(inventoryStatsProvider).value;
    final todos = ref.watch(todoItemsProvider);

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.screen,
            AppSpacing.xxxl,
            AppSpacing.screen,
            AppSpacing.xxl,
          ),
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name == null
                            ? l10n.homeGreetingAnonymous
                            : l10n.homeGreeting(name),
                        style: AppTextStyles.label.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xxs),
                      Text(l10n.homeTitle, style: AppTextStyles.screenTitle),
                    ],
                  ),
                ),
                _RoundIconButton(
                  key: const ValueKey('home-settings'),
                  icon: Icons.tune,
                  tooltip: l10n.homeSettingsTooltip,
                  onPressed: () =>
                      unawaited(context.push<void>(AppRoutes.settings)),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xl),
            // Card gialla e contatore "Da vendere" contano la stessa cosa:
            // copie singole pronte da vendere (piano annunci, al netto della
            // protezione mazzi), senza il lotto bulk, mostrato a parte.
            _ReadyToSellCard(
              total: plan?.singlesTotal ?? Money.zero,
              count: plan?.singlesCount ?? 0,
              bulkCount: plan?.bulkCount ?? 0,
              onReview: () => context.go(AppRoutes.listings),
            ),
            const SizedBox(height: AppSpacing.xxl),
            _StatusSummary(
              stats: stats ?? const InventoryStats(),
              toSell: plan?.singlesCount,
            ),
            if (stats != null && stats.totalCards == 0) ...[
              const SizedBox(height: AppSpacing.l),
              Text(l10n.homeEmptyCollection, style: AppTextStyles.caption),
            ],
            const SizedBox(height: AppSpacing.xxl),
            Text(l10n.homeTodoTitle, style: AppTextStyles.sectionTitle),
            const SizedBox(height: AppSpacing.xs),
            switch (todos) {
              AsyncValue(:final value?) when value.isEmpty => Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.l),
                child: Text(l10n.homeTodoEmpty, style: AppTextStyles.caption),
              ),
              AsyncValue(:final value?) => Column(
                children: [
                  for (final t in value)
                    _TodoRow(todo: t, divider: t != value.last),
                ],
              ),
              _ => const SizedBox.shrink(),
            },
          ],
        ),
      ),
    );
  }
}

class _RoundIconButton extends StatelessWidget {
  const _RoundIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: tooltip,
    child: Material(
      color: AppColors.surfaceRaised,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onPressed,
        child: SizedBox.square(
          dimension: 46,
          child: Icon(icon, color: AppColors.textPrimary, size: 22),
        ),
      ),
    ),
  );
}

/// Card gialla "Pronte da vendere · 184,20 € · 47 carte con prezzo
/// suggerito · Rivedi e pubblica".
class _ReadyToSellCard extends StatelessWidget {
  const _ReadyToSellCard({
    required this.total,
    required this.count,
    required this.bulkCount,
    required this.onReview,
  });

  final Money total;
  final int count;
  final int bulkCount;
  final VoidCallback onReview;

  @override
  Widget build(BuildContext context) {
    final l10n = HomeL10n.of(context);
    const ink = AppColors.textOnAccent;
    return Container(
      key: const ValueKey('home-ready-card'),
      decoration: BoxDecoration(
        color: AppColors.accent,
        borderRadius: BorderRadius.circular(AppRadius.xl),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          const Positioned(top: -6, right: -14, child: _CardsArt()),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.homeReadyToSell,
                  style: AppTextStyles.label.copyWith(color: ink),
                ),
                const SizedBox(height: AppSpacing.xs),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    total.format(),
                    key: const ValueKey('home-ready-total'),
                    style: AppTextStyles.amountHero.copyWith(color: ink),
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  l10n.homeReadyToSellSubtitle(count),
                  key: const ValueKey('home-ready-count'),
                  style: AppTextStyles.label.copyWith(
                    color: ink.withValues(alpha: 0.8),
                    fontWeight: FontWeight.w400,
                  ),
                ),
                if (bulkCount > 0) ...[
                  const SizedBox(height: AppSpacing.xxs),
                  Text(
                    l10n.homeBulkLot(bulkCount),
                    key: const ValueKey('home-bulk-count'),
                    style: AppTextStyles.caption.copyWith(
                      color: ink.withValues(alpha: 0.8),
                    ),
                  ),
                ],
                const SizedBox(height: AppSpacing.xl),
                InkButton(
                  key: const ValueKey('home-review-publish'),
                  label: l10n.homeReviewAndPublish,
                  trailingIcon: Icons.chevron_right,
                  onPressed: onReview,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Illustrazione delle carte impilate nell'angolo della card gialla.
class _CardsArt extends StatelessWidget {
  const _CardsArt();

  @override
  Widget build(BuildContext context) {
    Widget card(Color color, {Color? border, Widget? child}) => Container(
      width: 68,
      height: 92,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(AppRadius.s),
        border: border == null ? null : Border.all(color: border, width: 4),
      ),
      child: child,
    );
    return IgnorePointer(
      child: SizedBox(
        width: 150,
        height: 112,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              left: 0,
              top: 18,
              child: Transform.rotate(
                angle: -0.2,
                child: card(AppColors.accentPressed.withValues(alpha: 0.55)),
              ),
            ),
            Positioned(
              left: 40,
              top: 8,
              child: Transform.rotate(
                angle: -0.1,
                child: card(AppColors.accentPressed),
              ),
            ),
            Positioned(
              left: 78,
              top: 12,
              child: Transform.rotate(
                angle: 0.22,
                child: card(
                  AppColors.accentInk,
                  border: AppColors.accentInk,
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.xs),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: AppColors.accentMuted,
                        borderRadius: BorderRadius.circular(AppRadius.xs),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Barra segmentata (giallo / bianco / blu) e contatori per stato.
///
/// "Da vendere" è [toSell] (copie singole pronte del piano annunci, come la
/// card gialla); finché il piano non è pronto si usa il conteggio delle
/// righe `toSell` dell'inventario.
class _StatusSummary extends StatelessWidget {
  const _StatusSummary({required this.stats, this.toSell});

  final InventoryStats stats;
  final int? toSell;

  @override
  Widget build(BuildContext context) {
    final l10n = HomeL10n.of(context);
    final entries = [
      (ItemStatus.toSell, l10n.homeStatToSell),
      (ItemStatus.toKeep, l10n.homeStatToKeep),
      (ItemStatus.inDeck, l10n.homeStatInDeck),
    ];
    int count(ItemStatus s) =>
        s == ItemStatus.toSell ? toSell ?? stats.count(s) : stats.count(s);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SegmentedProgressBar(
          segments: [
            for (final (s, _) in entries)
              ProgressSegment(
                value: count(s),
                color: AppColors.status(s).foreground,
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.m),
        Row(
          children: [
            for (final (s, label) in entries)
              Expanded(
                child: Column(
                  key: ValueKey('home-stat-${s.name}'),
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${count(s)}',
                      style: AppTextStyles.amount.copyWith(fontSize: 24),
                    ),
                    const SizedBox(height: AppSpacing.xxs),
                    Row(
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: AppColors.status(s).foreground,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.xs + AppSpacing.xxs),
                        Flexible(
                          child: Text(
                            label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.caption,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
          ],
        ),
      ],
    );
  }
}

/// Voce "Da fare": icona per tipo, titolo, sottotitolo, chevron.
class _TodoRow extends StatelessWidget {
  const _TodoRow({required this.todo, required this.divider});

  final TodoItem todo;
  final bool divider;

  static const _tabs = {
    AppRoutes.home,
    AppRoutes.inventory,
    AppRoutes.listings,
    AppRoutes.decks,
  };

  @override
  Widget build(BuildContext context) {
    final (icon, color, background) = switch (todo.kind) {
      TodoKind.confirmScans => (
        Icons.document_scanner_outlined,
        AppColors.accent,
        AppColors.accentSurface,
      ),
      TodoKind.removeListing => (
        Icons.sell_outlined,
        AppColors.accent,
        AppColors.accentSurface,
      ),
      TodoKind.deckMissing => (
        Icons.layers_outlined,
        AppColors.inDeck,
        AppColors.inDeckMuted,
      ),
      TodoKind.info => (
        Icons.info_outline,
        AppColors.keep,
        AppColors.keepMuted,
      ),
    };
    final route = todo.route;
    return AppListRow(
      key: ValueKey('todo-${todo.id}'),
      leading: IconTile(icon: icon, color: color, background: background),
      title: todo.title,
      subtitle: todo.subtitle,
      showChevron: route != null,
      divider: divider,
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.m),
      onTap: route == null
          ? null
          : () {
              // I tab si raggiungono con `go` (cambio ramo della shell), le
              // altre schermate si aprono sopra la Home.
              if (_tabs.contains(Uri.parse(route).path)) {
                context.go(route);
              } else {
                unawaited(context.push<void>(route));
              }
            },
    );
  }
}
