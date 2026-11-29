import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/domain/domain.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/widgets.dart';
import '../application/decks_providers.dart';
import '../l10n/generated/decks_l10n.dart';
import 'deck_widgets.dart';

/// Pagina Mazzi (mockup p. 8). OWNER: WP-F.
class DecksScreen extends ConsumerWidget {
  const DecksScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = DecksL10n.of(context);
    final overviews = ref.watch(deckOverviewsProvider);
    final decks = overviews.value;
    final fromMoxfield =
        decks?.where((o) => o.deck.source == DeckSource.moxfield).length ?? 0;
    final protectedCount = ref.watch(protectedOutOfListingsProvider).value;
    final ideas = ref.watch(deckIdeasCountProvider).value ?? 0;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.screen,
            AppSpacing.xxl,
            AppSpacing.screen,
            AppSpacing.xxl,
          ),
          children: [
            ScreenTitle(
              title: l10n.decksTitle,
              trailing: decks == null
                  ? null
                  : fromMoxfield > 0
                  ? l10n.decksFromSource(fromMoxfield, _moxfieldLabel)
                  : l10n.decksCount(decks.length),
            ),
            const SizedBox(height: AppSpacing.xl),
            const _ImportField(),
            const SizedBox(height: AppSpacing.l),
            _IdeasBanner(count: ideas),
            if (protectedCount != null && protectedCount > 0) ...[
              const SizedBox(height: AppSpacing.m),
              InfoBanner(
                key: const ValueKey('decks-protected-info'),
                text: l10n.decksProtectedInfo(protectedCount),
                iconInTile: true,
              ),
            ],
            const SizedBox(height: AppSpacing.l),
            AsyncValueView(
              value: overviews,
              onRetry: () => ref.invalidate(deckOverviewsProvider),
              data: (list) => list.isEmpty
                  ? AppCard(
                      child: Text(
                        l10n.decksEmpty,
                        style: AppTextStyles.body.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    )
                  : Column(
                      children: [
                        for (final o in list) ...[
                          DeckCard(overview: o),
                          const SizedBox(height: AppSpacing.m),
                        ],
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Nome proprio della fonte (non tradotto).
const String _moxfieldLabel = 'Moxfield';

/// Campo "Incolla link o lista Moxfield" + Importa.
class _ImportField extends StatefulWidget {
  const _ImportField();

  @override
  State<_ImportField> createState() => _ImportFieldState();
}

class _ImportFieldState extends State<_ImportField> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _import() async {
    var text = _controller.text.trim();
    if (text.isEmpty) {
      text = (await showPasteListSheet(context))?.trim() ?? '';
    }
    if (text.isEmpty || !mounted) return;
    _controller.clear();
    FocusScope.of(context).unfocus();
    unawaited(context.push<void>(AppRoutes.deckImport(text)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = DecksL10n.of(context);
    return Container(
      height: 56,
      padding: const EdgeInsets.only(left: AppSpacing.l, right: AppSpacing.xs),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.card,
      ),
      child: Row(
        children: [
          const Icon(Icons.link, color: AppColors.textSecondary, size: 22),
          const SizedBox(width: AppSpacing.m),
          Expanded(
            child: TextField(
              key: const ValueKey('decks-import-field'),
              controller: _controller,
              style: AppTextStyles.body,
              cursorColor: AppColors.accent,
              textInputAction: TextInputAction.go,
              onSubmitted: (_) => unawaited(_import()),
              decoration: InputDecoration(
                hintText: l10n.decksImportHint,
                filled: false,
                isDense: true,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
          Material(
            color: AppColors.surfaceHighlight,
            borderRadius: AppRadius.button,
            child: InkWell(
              key: const ValueKey('decks-import-button'),
              borderRadius: AppRadius.button,
              onTap: () => unawaited(_import()),
              child: Container(
                height: 46,
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.l),
                alignment: Alignment.center,
                child: Text(
                  l10n.decksImport,
                  style: AppTextStyles.label.copyWith(
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Foglio per incollare una lista su più righe. Restituisce il testo.
Future<String?> showPasteListSheet(BuildContext context) =>
    showModalBottomSheet<String>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      builder: (_) => const _PasteListSheet(),
    );

class _PasteListSheet extends StatefulWidget {
  const _PasteListSheet();

  @override
  State<_PasteListSheet> createState() => _PasteListSheetState();
}

class _PasteListSheetState extends State<_PasteListSheet> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = DecksL10n.of(context);
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.screen),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l10n.decksPasteSheetTitle, style: AppTextStyles.titleLarge),
              const SizedBox(height: AppSpacing.l),
              TextField(
                key: const ValueKey('decks-paste-field'),
                controller: _controller,
                autofocus: true,
                minLines: 6,
                maxLines: 12,
                keyboardType: TextInputType.multiline,
                style: AppTextStyles.body,
                cursorColor: AppColors.accent,
                decoration: InputDecoration(hintText: l10n.decksPasteSheetHint),
              ),
              const SizedBox(height: AppSpacing.l),
              ValueListenableBuilder(
                valueListenable: _controller,
                builder: (context, value, _) => PrimaryButton(
                  key: const ValueKey('decks-paste-confirm'),
                  label: l10n.decksImport,
                  onPressed: value.text.trim().isEmpty
                      ? null
                      : () => Navigator.of(context).pop(value.text),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Banner giallo "Idee di mazzo" → pagina IA.
class _IdeasBanner extends StatelessWidget {
  const _IdeasBanner({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final l10n = DecksL10n.of(context);
    return AppCard(
      key: const ValueKey('decks-ideas-banner'),
      color: AppColors.accentSurface,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.m,
        vertical: AppSpacing.m,
      ),
      onTap: () => unawaited(context.push<void>(AppRoutes.aiIdeas)),
      child: Row(
        children: [
          const IconTile(
            icon: Icons.lightbulb_outline,
            color: AppColors.textOnAccent,
            background: AppColors.accent,
            size: 42,
          ),
          const SizedBox(width: AppSpacing.m),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.decksIdeasBanner, style: AppTextStyles.sectionTitle),
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  count > 0
                      ? l10n.decksIdeasBannerSubtitle(count)
                      : l10n.decksIdeasBannerSubtitleEmpty,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.accent,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, color: AppColors.accent),
        ],
      ),
    );
  }
}

/// Card di un mazzo: nome, colori, formato · bracket/legalità, progresso,
/// "X di Y in collezione", "N mancanti · costo" oppure "Completo".
class DeckCard extends ConsumerWidget {
  const DeckCard({super.key, required this.overview});

  final DeckOverview overview;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = DecksL10n.of(context);
    final deck = overview.deck;
    final c = overview.completion;
    final analysis = ref.watch(deckAnalysisProvider(deck.id)).value;
    final colors = deck.colors.isNotEmpty
        ? deck.colors
        : (analysis?.colors ?? const <MtgColor>[]);
    final cost = c.cheapestCost;
    return AppCard(
      key: ValueKey('deck-card-${deck.id}'),
      onTap: () => unawaited(context.push<void>(AppRoutes.deck(deck.id))),
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.l,
        AppSpacing.l,
        AppSpacing.l,
        AppSpacing.l,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  deck.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.titleLarge.copyWith(fontSize: 18),
                ),
              ),
              const Icon(
                Icons.chevron_right,
                color: AppColors.textSecondary,
                size: 22,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Row(
            children: [
              if (colors.isNotEmpty) ...[
                ColorDots(colors: colors, size: 10),
                const SizedBox(width: AppSpacing.s),
              ],
              Expanded(
                child: Text(
                  deckMetaLine(context, deck, analysis: analysis),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.caption.copyWith(fontSize: 14),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.l),
          AppProgressBar(
            value: c.progress,
            color: c.isComplete ? AppColors.success : AppColors.textPrimary,
          ),
          const SizedBox(height: AppSpacing.m),
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.decksOwnedOf(c.ownedCount, c.requiredCount),
                  style: AppTextStyles.caption.copyWith(fontSize: 14),
                ),
              ),
              if (c.isComplete)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.check, color: AppColors.success, size: 16),
                    const SizedBox(width: AppSpacing.xs),
                    Text(
                      l10n.decksComplete,
                      style: AppTextStyles.label.copyWith(
                        color: AppColors.success,
                      ),
                    ),
                  ],
                )
              else
                Text(
                  cost == null
                      ? l10n.decksMissingCount(c.missingCount)
                      : l10n.decksMissingCost(c.missingCount, cost.format()),
                  style: AppTextStyles.label.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
