import 'package:material_ui/material_ui.dart';

import '../../../core/domain/domain.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/widgets.dart';
import '../domain/deck_analysis.dart';
import '../l10n/generated/decks_l10n.dart';

/// "Commander · Bracket 3 · Legale" (con [withLegality]) / "Modern · Legale".
///
/// Nella lista dei mazzi i Commander mostrano il bracket e gli altri la
/// legalità (mockup p. 8); nel dettaglio entrambi (p. 9).
String deckMetaLine(
  BuildContext context,
  Deck deck, {
  DeckAnalysis? analysis,
  bool detail = false,
}) {
  final l10n = DecksL10n.of(context);
  final parts = <String>[context.l10n.deckFormat(deck.format)];
  final bracket = deck.format == DeckFormat.commander
      ? (analysis?.bracket?.bracket ?? deck.bracket)
      : null;
  if (bracket != null) parts.add(l10n.decksBracket(bracket));
  if (detail || bracket == null) {
    final legality = switch (analysis?.legality.status) {
      LegalityStatus.legal => l10n.decksLegal,
      LegalityStatus.notLegal => l10n.decksNotLegal,
      _ => null,
    };
    if (legality != null) parts.add(legality);
  }
  return parts.join(' · ');
}

/// Riquadro costo per marketplace ("Cardmarket · conviene 46,30 €").
class CostTile extends StatelessWidget {
  const CostTile({
    super.key,
    required this.marketplace,
    required this.cost,
    required this.cheapest,
  });

  final Marketplace marketplace;
  final Money cost;
  final bool cheapest;

  @override
  Widget build(BuildContext context) {
    final l10n = DecksL10n.of(context);
    return AppCard(
      key: ValueKey('cost-${marketplace.name}'),
      color: cheapest ? AppColors.accentSurface : AppColors.surface,
      borderColor: cheapest ? AppColors.accent : null,
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.l,
        AppSpacing.m,
        AppSpacing.l,
        AppSpacing.m,
      ),
      borderRadius: AppRadius.tile,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            cheapest
                ? '${marketplace.displayName} · ${l10n.deckCheaper}'
                : marketplace.displayName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.caption.copyWith(
              color: cheapest ? AppColors.accent : AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(cost.format(), style: AppTextStyles.amount),
          ),
        ],
      ),
    );
  }
}

/// Foglio con i motivi del bracket stimato e i problemi di legalità.
Future<void> showDeckAnalysisSheet(
  BuildContext context,
  Deck deck,
  DeckAnalysis analysis,
) => showModalBottomSheet<void>(
  context: context,
  useRootNavigator: true,
  isScrollControlled: true,
  builder: (context) => DeckAnalysisSheet(deck: deck, analysis: analysis),
);

class DeckAnalysisSheet extends StatelessWidget {
  const DeckAnalysisSheet({
    super.key,
    required this.deck,
    required this.analysis,
  });

  final Deck deck;
  final DeckAnalysis analysis;

  @override
  Widget build(BuildContext context) {
    final l10n = DecksL10n.of(context);
    final bracket = analysis.bracket;
    String names(List<String> cards) => cards.join(', ');
    String reason(BracketReason r) => switch (r.kind) {
      BracketReasonKind.gameChangers => l10n.deckBracketGameChangers(
        r.cards.length,
        names(r.cards),
      ),
      BracketReasonKind.tooManyGameChangers =>
        l10n.deckBracketTooManyGameChangers(r.cards.length, names(r.cards)),
      BracketReasonKind.massLandDenial => l10n.deckBracketMassLandDenial(
        names(r.cards),
      ),
      BracketReasonKind.extraTurns => l10n.deckBracketExtraTurns(
        names(r.cards),
      ),
      BracketReasonKind.manyExtraTurns => l10n.deckBracketManyExtraTurns(
        names(r.cards),
      ),
      BracketReasonKind.noRestrictedCards => l10n.deckBracketNone,
      BracketReasonKind.intentNotEstimated => l10n.deckBracketIntent,
    };
    String issue(LegalityIssue i) => switch (i.kind) {
      LegalityIssueKind.banned => l10n.deckLegalityBanned(i.card ?? ''),
      LegalityIssueKind.notLegal => l10n.deckLegalityNotLegal(i.card ?? ''),
      LegalityIssueKind.tooManyCopies => l10n.deckLegalityTooManyCopies(
        i.card ?? '',
        i.count ?? 0,
      ),
      LegalityIssueKind.deckSize => l10n.deckLegalityDeckSize(i.count ?? 0),
      LegalityIssueKind.sideboardSize => l10n.deckLegalitySideboardSize(
        i.count ?? 0,
      ),
      LegalityIssueKind.colorIdentity => l10n.deckLegalityColorIdentity(
        i.card ?? '',
      ),
      LegalityIssueKind.noCommander => l10n.deckLegalityNoCommander,
    };
    final legality = analysis.legality;
    final legalityLines = [
      ...legality.issues.map(issue),
      if (legality.unresolved.isNotEmpty)
        l10n.deckLegalityUnresolved(legality.unresolved.length),
      if (legality.issues.isEmpty && legality.unresolved.isEmpty)
        l10n.deckLegalityOk,
    ];

    Widget bullet(String text) => Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.s),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 7, right: AppSpacing.s),
            child: Icon(Icons.circle, size: 5, color: AppColors.textSecondary),
          ),
          Expanded(child: Text(text, style: AppTextStyles.body)),
        ],
      ),
    );

    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.8,
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.screen),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (bracket != null) ...[
                Text(
                  l10n.deckBracketTitle(bracket.bracket),
                  style: AppTextStyles.titleLarge,
                ),
                const SizedBox(height: AppSpacing.m),
                ...bracket.reasons.map((r) => bullet(reason(r))),
                const SizedBox(height: AppSpacing.l),
              ],
              if (deck.format != DeckFormat.other) ...[
                Text(
                  l10n.deckLegalityTitle(context.l10n.deckFormat(deck.format)),
                  style: AppTextStyles.sectionTitle,
                ),
                const SizedBox(height: AppSpacing.m),
                ...legalityLines.map(bullet),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
