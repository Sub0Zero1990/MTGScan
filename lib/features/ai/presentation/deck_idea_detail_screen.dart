import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/di/providers.dart';
import '../../../core/domain/domain.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/text.dart';
import '../../../core/widgets/widgets.dart';
import '../application/deck_ideas_controller.dart';
import '../data/deck_idea_validator.dart';
import '../l10n/generated/ai_l10n.dart';
import 'widgets/ai_widgets.dart';

/// Dettaglio di un'idea: completamento, costo per marketplace, carte
/// mancanti, lista completa e "Salva come mazzo".
class DeckIdeaDetailScreen extends ConsumerStatefulWidget {
  const DeckIdeaDetailScreen({super.key, required this.ideaId});

  final String ideaId;

  @override
  ConsumerState<DeckIdeaDetailScreen> createState() =>
      _DeckIdeaDetailScreenState();
}

class _DeckIdeaDetailScreenState extends ConsumerState<DeckIdeaDetailScreen> {
  bool _saving = false;

  Future<void> _save(DeckIdea idea) async {
    final l10n = AiL10n.of(context);
    setState(() => _saving = true);
    try {
      final deck = await ref
          .read(deckRepositoryProvider)
          .createDeck(
            DeckDraft(
              name: idea.title,
              format: idea.format,
              colors: idea.colors,
              commanderNames: [?idea.commanderName],
              source: DeckSource.ai,
            ),
            idea.cards,
          );
      if (!mounted) return;
      ScaffoldMessenger.maybeOf(context)
          ?.showSnackBar(SnackBar(content: Text(l10n.aiDetailSaved)));
      context.go(AppRoutes.deck(deck.id));
    } on Object {
      if (mounted) {
        ScaffoldMessenger.maybeOf(context)
            ?.showSnackBar(SnackBar(content: Text(l10n.aiDetailSaveError)));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AiL10n.of(context);
    final idea = ref.watch(deckIdeaProvider(widget.ideaId));
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screen),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const DetailBackRow(),
              Expanded(
                child: AsyncValueView<DeckIdea?>(
                  value: idea,
                  onRetry: () =>
                      ref.invalidate(deckIdeaProvider(widget.ideaId)),
                  data: (idea) => idea == null
                      ? AiMessageState(
                          icon: Icons.search_off,
                          title: l10n.aiDetailNotFound,
                        )
                      : _IdeaDetail(idea: idea),
                ),
              ),
              if (idea.value case final DeckIdea value
                  when value.cards.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.m),
                PrimaryButton(
                  label: l10n.aiDetailSave,
                  icon: Icons.add,
                  loading: _saving,
                  onPressed: () => unawaited(_save(value)),
                ),
                const SizedBox(height: AppSpacing.l),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _IdeaDetail extends StatelessWidget {
  const _IdeaDetail({required this.idea});

  final DeckIdea idea;

  @override
  Widget build(BuildContext context) {
    final l10n = AiL10n.of(context);
    final c = idea.completion;
    final missingByKey = {
      for (final m in c.missing) cardNameKey(m.cardName): m.quantity,
    };
    final cheapest = c.cheapestMarketplace;
    return ListView(
      padding: const EdgeInsets.only(bottom: AppSpacing.l),
      children: [
        Text(idea.title, style: AppTextStyles.screenTitle),
        const SizedBox(height: AppSpacing.s),
        Row(
          children: [
            if (idea.colors.isNotEmpty) ...[
              ColorDots(colors: idea.colors, size: 11),
              const SizedBox(width: AppSpacing.s),
            ],
            Expanded(
              child: Text(
                idea.theme,
                style: AppTextStyles.caption.copyWith(fontSize: 14),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.l),
        IdeaNoteText(idea: idea),
        const SizedBox(height: AppSpacing.l),
        AppProgressBar(value: c.progress),
        const SizedBox(height: AppSpacing.s),
        Text(
          l10n.aiOwnedOf(c.ownedCount, c.requiredCount),
          style: AppTextStyles.caption.copyWith(fontSize: 14),
        ),
        if (!c.ownsAll) ...[
          const SizedBox(height: AppSpacing.xxl),
          SectionHeader(title: l10n.aiDetailCostTitle),
          AppCard(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.l),
            child: Column(
              children: [
                for (final m in Marketplace.values)
                  AppListRow(
                    title: m.displayName,
                    divider: m != Marketplace.values.last,
                    trailing: Text(
                      c.costByMarketplace[m]?.format() ?? l10n.aiDetailNoPrice,
                      style: AppTextStyles.label.copyWith(
                        fontWeight: FontWeight.w600,
                        color: m == cheapest
                            ? AppColors.accent
                            : AppColors.textPrimary,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xxl),
          SectionHeader(title: l10n.aiDetailMissing(c.missingCount)),
          for (final m in c.missing)
            AppListRow(
              title: m.cardName,
              titleSuffix: m.quantity > 1 ? '×${m.quantity}' : null,
              trailing: Text(
                _unitPrice(m)?.format() ?? l10n.aiDetailNoPrice,
                style: AppTextStyles.label,
              ),
            ),
        ],
        const SizedBox(height: AppSpacing.xxl),
        if (idea.cards.isEmpty)
          Text(l10n.aiDetailNoList, style: AppTextStyles.caption)
        else ...[
          SectionHeader(
            title: l10n.aiDetailList(
              idea.cards.fold(0, (s, e) => s + e.quantity),
            ),
          ),
          for (final e in idea.cards)
            AppListRow(
              title: e.cardName,
              titleSuffix: e.quantity > 1 ? '×${e.quantity}' : null,
              subtitle: e.section == DeckSection.commander
                  ? l10n.aiDetailCommander
                  : null,
              dimmed:
                  (missingByKey[cardNameKey(e.cardName)] ?? 0) >= e.quantity,
              trailing:
                  (missingByKey[cardNameKey(e.cardName)] ?? 0) < e.quantity
                  ? const Icon(Icons.check, size: 18, color: AppColors.success)
                  : null,
            ),
        ],
      ],
    );
  }

  static Money? _unitPrice(MissingCard m) {
    if (m.unitPrice.isEmpty) return null;
    return m.unitPrice.values.reduce((a, b) => a <= b ? a : b);
  }
}
