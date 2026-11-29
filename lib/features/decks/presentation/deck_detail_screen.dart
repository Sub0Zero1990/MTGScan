import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/domain/domain.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/widgets.dart';
import '../application/deck_actions.dart';
import '../application/decks_providers.dart';
import '../domain/deck_analysis.dart';
import '../domain/deck_holdings.dart';
import '../domain/deck_upgrades.dart';
import '../l10n/generated/decks_l10n.dart';
import 'deck_widgets.dart';

enum _DeckTab { missing, held, upgrade }

/// Dettaglio mazzo (mockup p. 9). OWNER: WP-F.
class DeckDetailScreen extends ConsumerStatefulWidget {
  const DeckDetailScreen({super.key, required this.deckId});

  final int deckId;

  @override
  ConsumerState<DeckDetailScreen> createState() => _DeckDetailScreenState();
}

class _DeckDetailScreenState extends ConsumerState<DeckDetailScreen> {
  var _tab = _DeckTab.missing;

  @override
  void initState() {
    super.initState();
    // Allinea lo stato `inDeck` dell'inventario alla lista (le copie "Da
    // tenere" acquisite dopo l'import entrano nel mazzo).
    // Best-effort: un errore dell'inventario non deve diventare un'eccezione
    // non gestita (si riprova alla prossima apertura).
    unawaited(
      Future.microtask(
        () => ref.read(deckActionsProvider).syncDeck(widget.deckId),
      ).then<void>((_) {}, onError: (Object _) {}),
    );
  }

  @override
  Widget build(BuildContext context) {
    final id = widget.deckId;
    // Bracket e colori salvati seguono l'analisi corrente.
    ref.listen(deckAnalysisProvider(id), (_, next) {
      final deck = ref.read(deckProvider(id)).value;
      final analysis = next.value;
      if (deck != null && analysis != null) {
        unawaited(
          ref.read(deckActionsProvider).refreshStoredAnalysis(deck, analysis),
        );
      }
    });
    final deckValue = ref.watch(deckProvider(id));
    return Scaffold(
      body: SafeArea(
        child: AsyncValueView(
          value: deckValue,
          data: (deck) => deck == null
              ? Column(
                  children: [
                    const DetailHeader(),
                    Expanded(
                      child: Center(
                        child: Text(
                          DecksL10n.of(context).deckNotFound,
                          style: AppTextStyles.body,
                        ),
                      ),
                    ),
                  ],
                )
              : _body(deck),
        ),
      ),
    );
  }

  Widget _body(Deck deck) {
    final l10n = DecksL10n.of(context);
    final analysis = ref.watch(deckAnalysisProvider(deck.id)).value;
    final completion = ref.watch(deckCompletionProvider(deck.id)).value;
    final colors = deck.colors.isNotEmpty
        ? deck.colors
        : (analysis?.colors ?? const <MtgColor>[]);

    final content = switch (_tab) {
      _DeckTab.missing => _MissingTab(completion: completion),
      _DeckTab.held => _HeldTab(deck: deck),
      _DeckTab.upgrade => _UpgradeTab(deckId: deck.id),
    };

    return Column(
      children: [
        _Header(
          title: deckMetaLine(context, deck, analysis: analysis, detail: true),
          trailing: _DeckMenu(deck: deck),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screen,
              AppSpacing.s,
              AppSpacing.screen,
              AppSpacing.xxl,
            ),
            children: [
              Text(
                deck.name,
                style: AppTextStyles.screenTitle.copyWith(fontSize: 28),
              ),
              const SizedBox(height: AppSpacing.s),
              Row(
                children: [
                  ColorDots(colors: colors, size: 12),
                  const Spacer(),
                  if (analysis != null)
                    _AnalysisLink(deck: deck, analysis: analysis),
                ],
              ),
              const SizedBox(height: AppSpacing.l),
              AppSegmentedControl<_DeckTab>(
                key: const ValueKey('deck-tabs'),
                height: 54,
                selected: _tab,
                onChanged: (t) => setState(() => _tab = t),
                segments: [
                  AppSegment(
                    value: _DeckTab.missing,
                    label: l10n.deckTabMissing(completion?.missingCount ?? 0),
                  ),
                  AppSegment(
                    value: _DeckTab.held,
                    label: l10n.deckTabProtected(completion?.ownedCount ?? 0),
                  ),
                  AppSegment(
                    value: _DeckTab.upgrade,
                    label: l10n.deckTabUpgrade,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xl),
              content,
            ],
          ),
        ),
        Container(
          decoration: const BoxDecoration(
            border: Border(top: BorderSide(color: AppColors.divider)),
          ),
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.screen,
            AppSpacing.m,
            AppSpacing.screen,
            AppSpacing.m,
          ),
          child: PrimaryButton(
            key: const ValueKey('deck-export-wantlist'),
            label: l10n.deckExportWantlist,
            icon: Icons.ios_share,
            onPressed: completion == null
                ? null
                : () => unawaited(_exportWantlist(deck, completion)),
          ),
        ),
      ],
    );
  }

  Future<void> _exportWantlist(Deck deck, DeckCompletion completion) async {
    final l10n = DecksL10n.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final shared = await ref
        .read(deckActionsProvider)
        .exportWantlist(
          deck,
          completion,
          subject: l10n.deckWantlistSubject(deck.name),
        );
    if (!shared) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.deckWantlistNothing)));
    }
  }
}

/// Barra superiore del mockup p. 9: indietro, "Commander · Bracket 3 ·
/// Legale" centrato in grigio, menu a destra.
class _Header extends StatelessWidget {
  const _Header({required this.title, required this.trailing});

  final String title;
  final Widget trailing;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 56,
    child: Row(
      children: [
        IconButton(
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          icon: const Icon(Icons.arrow_back_ios_new, size: 20),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        Expanded(
          child: Text(
            title,
            key: const ValueKey('deck-meta'),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.caption.copyWith(fontSize: 14),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(right: AppSpacing.xs),
          child: trailing,
        ),
      ],
    ),
  );
}

/// Menu: protezione delle carte ed eliminazione.
class _DeckMenu extends ConsumerWidget {
  const _DeckMenu({required this.deck});

  final Deck deck;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = DecksL10n.of(context);
    return PopupMenuButton<String>(
      key: const ValueKey('deck-menu'),
      tooltip: l10n.deckMenuTooltip,
      icon: const Icon(Icons.more_horiz, color: AppColors.textSecondary),
      onSelected: (value) async {
        final actions = ref.read(deckActionsProvider);
        if (value == 'protect') {
          await actions.setProtectCards(deck, protect: !deck.protectCards);
          return;
        }
        final confirmed = await showDialog<bool>(
          context: context,
          useRootNavigator: true,
          builder: (dialogContext) => AlertDialog(
            title: Text(l10n.deckDeleteTitle(deck.name)),
            content: Text(l10n.deckDeleteBody),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(false),
                child: Text(dialogContext.l10n.actionCancel),
              ),
              TextButton(
                key: const ValueKey('deck-delete-confirm'),
                onPressed: () => Navigator.of(dialogContext).pop(true),
                child: Text(dialogContext.l10n.actionDelete),
              ),
            ],
          ),
        );
        if (confirmed != true) return;
        await actions.deleteDeck(deck.id);
        if (context.mounted) context.go(AppRoutes.decks);
      },
      itemBuilder: (_) => [
        CheckedPopupMenuItem(
          key: const ValueKey('deck-menu-protect'),
          value: 'protect',
          checked: deck.protectCards,
          child: Text(l10n.deckMenuProtect),
        ),
        PopupMenuItem(
          key: const ValueKey('deck-menu-delete'),
          value: 'delete',
          child: Text(l10n.deckMenuDelete),
        ),
      ],
    );
  }
}

/// "Bracket 3 (stimato) ⓘ": apre motivi del bracket e legalità.
class _AnalysisLink extends StatelessWidget {
  const _AnalysisLink({required this.deck, required this.analysis});

  final Deck deck;
  final DeckAnalysis analysis;

  @override
  Widget build(BuildContext context) {
    final bracket = analysis.bracket;
    if (bracket == null && deck.format == DeckFormat.other) {
      return const SizedBox.shrink();
    }
    return InkWell(
      key: const ValueKey('deck-analysis'),
      borderRadius: AppRadius.pillAll,
      onTap: () => unawaited(showDeckAnalysisSheet(context, deck, analysis)),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.xs,
          vertical: AppSpacing.xs,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (bracket != null) ...[
              Text(
                DecksL10n.of(context).decksBracketEstimated(bracket.bracket),
                style: AppTextStyles.caption,
              ),
              const SizedBox(width: AppSpacing.xs),
            ],
            const Icon(
              Icons.info_outline,
              size: 16,
              color: AppColors.textSecondary,
            ),
          ],
        ),
      ),
    );
  }
}

class _MissingTab extends StatelessWidget {
  const _MissingTab({required this.completion});

  final DeckCompletion? completion;

  @override
  Widget build(BuildContext context) {
    final l10n = DecksL10n.of(context);
    final c = completion;
    if (c == null) {
      return const Padding(
        padding: EdgeInsets.all(AppSpacing.xxl),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (c.isComplete) return _EmptyNote(text: l10n.deckMissingEmpty);
    final cheapest = c.cheapestMarketplace;
    // Ordine del mockup: Cardmarket, poi CardTrader.
    const order = [Marketplace.cardmarket, Marketplace.cardtrader];
    final tiles = [
      for (final m in order)
        if (c.costByMarketplace[m] case final cost?)
          Expanded(
            child: CostTile(
              marketplace: m,
              cost: cost,
              cheapest: m == cheapest && c.costByMarketplace.length > 1,
            ),
          ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (tiles.isNotEmpty) ...[
          Text(
            l10n.deckCompletionCost,
            style: AppTextStyles.caption.copyWith(fontSize: 14),
          ),
          const SizedBox(height: AppSpacing.s),
          Row(
            children: [
              for (var i = 0; i < tiles.length; i++) ...[
                if (i > 0) const SizedBox(width: AppSpacing.s),
                tiles[i],
              ],
            ],
          ),
          const SizedBox(height: AppSpacing.m),
        ],
        for (var i = 0; i < c.missing.length; i++)
          _MissingRow(
            card: c.missing[i],
            marketplace: cheapest,
            last: i == c.missing.length - 1,
          ),
      ],
    );
  }
}

class _MissingRow extends StatelessWidget {
  const _MissingRow({
    required this.card,
    required this.marketplace,
    required this.last,
  });

  final MissingCard card;
  final Marketplace? marketplace;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final unit = marketplace == null
        ? (card.unitPrice.values.isEmpty ? null : card.unitPrice.values.first)
        : card.unitPrice[marketplace] ?? card.unitPrice.values.firstOrNull;
    return AppListRow(
      key: ValueKey('missing-${card.cardName}'),
      leading: CardThumbnail(cardPrint: card.cardPrint, width: 30),
      title: card.cardName,
      titleSuffix: card.quantity > 1 ? '×${card.quantity}' : null,
      subtitle: card.cardPrint?.setName,
      divider: !last,
      trailing: Text(
        unit == null
            ? DecksL10n.of(context).deckNoPrice
            : (unit * card.quantity).format(),
        style: AppTextStyles.rowTitle,
      ),
    );
  }
}

class _HeldTab extends ConsumerWidget {
  const _HeldTab({required this.deck});

  final Deck deck;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = DecksL10n.of(context);
    final held = ref.watch(deckHeldCardsProvider(deck.id));
    return AsyncValueView(
      value: held,
      data: (list) {
        if (list.isEmpty) return _EmptyNote(text: l10n.deckProtectedEmpty);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!deck.protectCards) ...[
              InfoBanner(text: l10n.deckProtectedOff),
              const SizedBox(height: AppSpacing.m),
            ],
            for (var i = 0; i < list.length; i++)
              _HeldRow(held: list[i], last: i == list.length - 1),
          ],
        );
      },
    );
  }
}

class _HeldRow extends StatelessWidget {
  const _HeldRow({required this.held, required this.last});

  final HeldCard held;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final l10n = DecksL10n.of(context);
    final p = held.cardPrint;
    final status = held.otherDeck
        ? l10n.deckProtectedOtherDeck
        : held.status == ItemStatus.toSell
        ? l10n.deckProtectedHeld
        : context.l10n.itemStatus(held.status);
    return AppListRow(
      leading: CardThumbnail(cardPrint: p, width: 30),
      title: p.oracleName,
      titleSuffix: held.quantity > 1 ? '×${held.quantity}' : null,
      subtitle: '${p.setName} · $status',
      divider: !last,
      trailing: StatusBadge(status: held.status),
    );
  }
}

class _UpgradeTab extends ConsumerWidget {
  const _UpgradeTab({required this.deckId});

  final int deckId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = DecksL10n.of(context);
    return AsyncValueView(
      value: ref.watch(deckUpgradesProvider(deckId)),
      data: (list) {
        if (list.isEmpty) return _EmptyNote(text: l10n.deckUpgradeEmpty);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.deckUpgradeIntro,
              style: AppTextStyles.caption.copyWith(fontSize: 14),
            ),
            const SizedBox(height: AppSpacing.s),
            for (var i = 0; i < list.length; i++)
              _UpgradeRow(suggestion: list[i], last: i == list.length - 1),
          ],
        );
      },
    );
  }
}

class _UpgradeRow extends StatelessWidget {
  const _UpgradeRow({required this.suggestion, required this.last});

  final UpgradeSuggestion suggestion;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final l10n = DecksL10n.of(context);
    final p = suggestion.cardPrint;
    final reason = switch (suggestion.reason) {
      UpgradeReason.gameChanger =>
        suggestion.bracketAfter == null
            ? l10n.deckUpgradeGameChanger
            : l10n.deckUpgradeGameChangerBracket(suggestion.bracketAfter!),
      UpgradeReason.staple => l10n.deckUpgradeStaple,
      UpgradeReason.value => l10n.deckUpgradeValue,
    };
    return AppListRow(
      key: ValueKey('upgrade-${p.oracleName}'),
      leading: CardThumbnail(cardPrint: p, width: 30),
      title: p.oracleName,
      subtitle: '$reason · ${context.l10n.itemStatus(suggestion.status)}',
      divider: !last,
      trailing: p.priceEur == null
          ? null
          : Text(p.priceEur!.format(), style: AppTextStyles.rowTitle),
    );
  }
}

class _EmptyNote extends StatelessWidget {
  const _EmptyNote({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxl),
    child: Center(
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: AppTextStyles.body.copyWith(color: AppColors.textSecondary),
      ),
    ),
  );
}
