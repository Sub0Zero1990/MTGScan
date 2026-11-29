import 'package:material_ui/material_ui.dart';

import '../../../../core/domain/domain.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../data/ai_exception.dart';
import '../../data/deck_idea_validator.dart';
import '../../l10n/generated/ai_l10n.dart';

/// Messaggio italiano per un errore dell'IA.
String aiErrorText(AiL10n l10n, Object error) {
  if (error is! AiException) return l10n.aiError;
  return switch (error.kind) {
    AiErrorKind.notConnected => l10n.aiErrorNotConnected,
    AiErrorKind.unauthorized => l10n.aiErrorUnauthorized,
    AiErrorKind.noCredit => l10n.aiErrorNoCredit,
    AiErrorKind.rateLimited => l10n.aiErrorRateLimited,
    AiErrorKind.timeout => l10n.aiErrorTimeout,
    AiErrorKind.network => l10n.aiErrorNetwork,
    AiErrorKind.authFailed || AiErrorKind.cancelled => l10n.aiErrorAuthFailed,
    AiErrorKind.modelUnavailable => l10n.aiErrorModelUnavailable,
    AiErrorKind.invalidResponse => l10n.aiErrorInvalidResponse,
    AiErrorKind.server => l10n.aiErrorServer,
    AiErrorKind.forbidden => l10n.aiErrorForbidden,
    AiErrorKind.badRequest => l10n.aiError,
  };
}

/// Importo compatto per le etichette: `30 €` se intero, altrimenti `24,60 €`.
String compactEuro(Money m) => m.cents % 100 == 0
    ? '${m.format(symbol: false).split(',').first} €'
    : m.format();

/// Pillola di stato "● OpenRouter collegato".
class AiConnectionPill extends StatelessWidget {
  const AiConnectionPill({super.key, required this.connected, this.onTap});

  final bool connected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AiL10n.of(context);
    return Material(
      color: AppColors.surface,
      borderRadius: AppRadius.pillAll,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.pillAll,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.m + AppSpacing.xxs,
            vertical: AppSpacing.m - AppSpacing.xxs,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: connected ? AppColors.success : AppColors.textTertiary,
                ),
              ),
              const SizedBox(width: AppSpacing.s),
              Text(
                connected ? l10n.aiConnected : l10n.aiNotConnected,
                style: AppTextStyles.label.copyWith(fontSize: 13.5),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Nota dell'idea con la parte "9 sono negli annunci:" evidenziata in giallo.
class IdeaNoteText extends StatelessWidget {
  const IdeaNoteText({super.key, required this.idea, this.style});

  final DeckIdea idea;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final note = idea.note;
    if (note == null || note.isEmpty) return const SizedBox.shrink();
    final base = style ?? AppTextStyles.body.copyWith(fontSize: 14.5);
    final listed = idea.completion.ownedButListed;
    final highlight = listed > 0
        ? AiL10n.of(context).aiNoteListedHighlight(listed)
        : null;
    final at = highlight == null ? -1 : note.indexOf(highlight);
    if (at < 0) return Text(note, style: base);
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(text: note.substring(0, at)),
          TextSpan(
            text: highlight,
            style: const TextStyle(color: AppColors.accent),
          ),
          TextSpan(text: note.substring(at + highlight!.length)),
        ],
      ),
      style: base,
    );
  }
}

/// Card di un'idea (pagina 10 del mockup).
class DeckIdeaCard extends StatelessWidget {
  const DeckIdeaCard({super.key, required this.idea, this.onTap});

  final DeckIdea idea;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AiL10n.of(context);
    final c = idea.completion;
    final cost = c.cheapestCost;
    final costLabel = c.ownsAll
        ? l10n.aiAlreadyComplete
        : (cost == null
              ? l10n.aiCompleteCostUnknown
              : l10n.aiCompleteCost(cost.format()));
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.l,
        AppSpacing.l,
        AppSpacing.l,
        AppSpacing.l + AppSpacing.xxs,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      idea.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.titleLarge.copyWith(fontSize: 19),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Row(
                      children: [
                        if (idea.colors.isNotEmpty) ...[
                          ColorDots(colors: idea.colors, size: 11),
                          const SizedBox(width: AppSpacing.s),
                        ],
                        Expanded(
                          child: Text(
                            idea.theme,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.caption.copyWith(fontSize: 14),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.s),
              const Icon(
                Icons.chevron_right,
                color: AppColors.textSecondary,
                size: 24,
              ),
            ],
          ),
          if (idea.note != null && idea.note!.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.m + AppSpacing.xxs),
            IdeaNoteText(idea: idea),
          ],
          const SizedBox(height: AppSpacing.m),
          AppProgressBar(value: c.progress),
          const SizedBox(height: AppSpacing.m),
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.aiOwnedOf(c.ownedCount, c.requiredCount),
                  style: AppTextStyles.caption.copyWith(fontSize: 14),
                ),
              ),
              Text(
                costLabel,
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

/// Barra in basso "Chiedi: …" con il pulsante giallo di invio.
class AskBar extends StatelessWidget {
  const AskBar({
    super.key,
    required this.controller,
    required this.onSubmit,
    this.enabled = true,
  });

  final TextEditingController controller;
  final ValueChanged<String> onSubmit;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final l10n = AiL10n.of(context);
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.background,
        border: Border(top: BorderSide(color: AppColors.divider)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.screen,
            AppSpacing.l,
            AppSpacing.screen,
            AppSpacing.l,
          ),
          child: Container(
            padding: const EdgeInsets.only(left: AppSpacing.l, right: 6),
            height: 58,
            decoration: const BoxDecoration(
              color: AppColors.surface,
              borderRadius: AppRadius.card,
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: controller,
                    enabled: enabled,
                    textInputAction: TextInputAction.send,
                    onSubmitted: onSubmit,
                    style: AppTextStyles.body.copyWith(fontSize: 16),
                    cursorColor: AppColors.accent,
                    decoration: InputDecoration(
                      hintText: l10n.aiAskHint,
                      filled: false,
                      isCollapsed: true,
                      contentPadding: EdgeInsets.zero,
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      disabledBorder: InputBorder.none,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.s),
                Semantics(
                  button: true,
                  label: l10n.aiAskSend,
                  child: Material(
                    color: enabled
                        ? AppColors.accent
                        : AppColors.accent.withValues(alpha: 0.4),
                    borderRadius: AppRadius.button,
                    child: InkWell(
                      key: const Key('ai-ask-send'),
                      borderRadius: AppRadius.button,
                      onTap: enabled ? () => onSubmit(controller.text) : null,
                      child: const SizedBox.square(
                        dimension: 46,
                        child: Icon(
                          Icons.arrow_upward,
                          color: AppColors.textOnAccent,
                          size: 24,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Stato centrale (vuoto / errore / non collegato) con azione opzionale.
class AiMessageState extends StatelessWidget {
  const AiMessageState({
    super.key,
    required this.icon,
    required this.title,
    this.body,
    this.actionLabel,
    this.onAction,
    this.iconColor = AppColors.textSecondary,
    this.iconBackground = AppColors.surfaceRaised,
  });

  final IconData icon;
  final String title;
  final String? body;
  final String? actionLabel;
  final VoidCallback? onAction;
  final Color iconColor;
  final Color iconBackground;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.l,
      vertical: AppSpacing.xxxl,
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconTile(
          icon: icon,
          color: iconColor,
          background: iconBackground,
          size: 52,
        ),
        const SizedBox(height: AppSpacing.l),
        Text(
          title,
          textAlign: TextAlign.center,
          style: AppTextStyles.sectionTitle.copyWith(fontSize: 17),
        ),
        if (body != null) ...[
          const SizedBox(height: AppSpacing.s),
          Text(
            body!,
            textAlign: TextAlign.center,
            style: AppTextStyles.caption.copyWith(fontSize: 14, height: 1.4),
          ),
        ],
        if (actionLabel != null) ...[
          const SizedBox(height: AppSpacing.xl),
          PrimaryButton(label: actionLabel!, onPressed: onAction),
        ],
      ],
    ),
  );
}
