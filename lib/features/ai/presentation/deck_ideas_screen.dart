import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/domain/domain.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/widgets.dart';
import '../application/ai_providers.dart';
import '../application/deck_ideas_controller.dart';
import '../l10n/generated/ai_l10n.dart';
import 'widgets/ai_widgets.dart';

/// Idee di mazzo (pagina 10 del mockup). Se OpenRouter non è collegato
/// apre una volta "Collega OpenRouter" e mostra l'invito a collegarsi.
class DeckIdeasScreen extends ConsumerStatefulWidget {
  const DeckIdeasScreen({super.key});

  @override
  ConsumerState<DeckIdeasScreen> createState() => _DeckIdeasScreenState();
}

class _DeckIdeasScreenState extends ConsumerState<DeckIdeasScreen> {
  final _ask = TextEditingController();
  bool _redirected = false;
  bool? _connected;

  @override
  void initState() {
    super.initState();
    ref.listenManual(aiStatusProvider, (_, next) {
      if (next case AsyncData(:final value)) _onStatus(value);
    }, fireImmediately: true);
  }

  @override
  void dispose() {
    _ask.dispose();
    super.dispose();
  }

  void _onStatus(AiConnectionStatus status) {
    final wasConnected = _connected;
    _connected = status.connected;
    if (status.connected) {
      if (wasConnected == true) return;
      // Fuori dalla build: il controller cambia stato subito.
      unawaited(
        Future.microtask(() {
          if (!mounted) return;
          final controller = ref.read(deckIdeasControllerProvider.notifier);
          // Ricollegato dopo una chiave revocata: si ricarica.
          unawaited(
            wasConnected == false
                ? controller.refresh(force: false)
                : controller.start(),
          );
        }),
      );
    } else if (!_redirected) {
      _redirected = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) unawaited(_openConnect());
      });
    }
  }

  Future<void> _openConnect() => context.push<void>(AppRoutes.aiConnect);

  void _submit(String text) {
    if (text.trim().isEmpty) return;
    FocusScope.of(context).unfocus();
    _ask.clear();
    unawaited(ref.read(deckIdeasControllerProvider.notifier).ask(text));
  }

  @override
  Widget build(BuildContext context) {
    final status = ref.watch(aiStatusProvider);
    final connected = status.value?.connected ?? false;
    final count = ref.watch(aiOwnedCardCountProvider).value;
    final state = ref.watch(deckIdeasControllerProvider);
    final controller = ref.read(deckIdeasControllerProvider.notifier);

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screen,
                AppSpacing.s,
                AppSpacing.screen,
                0,
              ),
              child: Row(
                children: [
                  const DetailBackRow(),
                  const Spacer(),
                  if (status.hasValue)
                    AiConnectionPill(
                      connected: connected,
                      onTap: () => unawaited(_openConnect()),
                    ),
                ],
              ),
            ),
            Expanded(
              child: switch (status) {
                AsyncData(value: AiConnectionStatus(connected: false)) =>
                  _NotConnected(onConnect: _openConnect),
                AsyncData() => _IdeasBody(
                  state: state,
                  cardCount: count,
                  controller: controller,
                ),
                AsyncError() => _NotConnected(onConnect: _openConnect),
                _ => const Center(child: CircularProgressIndicator()),
              },
            ),
            if (connected)
              AskBar(
                controller: _ask,
                onSubmit: _submit,
                enabled: !state.ideas.isLoading,
              ),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.cardCount});

  final int? cardCount;

  @override
  Widget build(BuildContext context) {
    final l10n = AiL10n.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.aiIdeasTitle, style: AppTextStyles.screenTitle),
        const SizedBox(height: AppSpacing.s),
        Text(
          l10n.aiIdeasSubtitle(cardCount ?? 0),
          style: AppTextStyles.caption.copyWith(fontSize: 14),
        ),
      ],
    );
  }
}

class _IdeasBody extends StatelessWidget {
  const _IdeasBody({
    required this.state,
    required this.cardCount,
    required this.controller,
  });

  final DeckIdeasState state;
  final int? cardCount;
  final DeckIdeasController controller;

  @override
  Widget build(BuildContext context) {
    final l10n = AiL10n.of(context);
    final ideas = state.ideas;
    final question = state.question;
    return RefreshIndicator(
      color: AppColors.accent,
      onRefresh: controller.refresh,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screen,
          AppSpacing.s,
          AppSpacing.screen,
          AppSpacing.xxl,
        ),
        children: [
          _Header(cardCount: cardCount),
          const SizedBox(height: AppSpacing.l + AppSpacing.xxs),
          _Filters(state: state, controller: controller),
          if (question != null) ...[
            const SizedBox(height: AppSpacing.m),
            _QuestionRow(
              question: question,
              onClear: () => unawaited(controller.clearQuestion()),
            ),
          ],
          const SizedBox(height: AppSpacing.m),
          ...switch (ideas) {
            AsyncData(:final value) when value.isEmpty => [
              AiMessageState(
                icon: Icons.style_outlined,
                title: l10n.aiEmptyTitle,
                body: l10n.aiEmptyBody,
              ),
            ],
            AsyncData(:final value) => [
              for (final idea in value) ...[
                DeckIdeaCard(
                  idea: idea,
                  onTap: () =>
                      unawaited(context.push<void>(AppRoutes.aiIdea(idea.id))),
                ),
                const SizedBox(height: AppSpacing.m + AppSpacing.xxs),
              ],
              Center(
                child: AppTextButton(
                  label: l10n.aiNewIdeas,
                  icon: Icons.refresh,
                  onPressed: () => unawaited(controller.refresh()),
                ),
              ),
            ],
            AsyncError(:final error) => [
              AiMessageState(
                icon: Icons.error_outline,
                iconColor: AppColors.error,
                iconBackground: AppColors.errorMuted,
                title: aiErrorText(l10n, error),
                actionLabel: l10n.aiRetry,
                onAction: () => unawaited(controller.refresh(force: false)),
              ),
            ],
            _ => [_Loading(text: l10n.aiGenerating)],
          },
        ],
      ),
    );
  }
}

class _Filters extends StatelessWidget {
  const _Filters({required this.state, required this.controller});

  final DeckIdeasState state;
  final DeckIdeasController controller;

  @override
  Widget build(BuildContext context) {
    final l10n = AiL10n.of(context);
    final busy = state.ideas.isLoading;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      clipBehavior: Clip.none,
      child: Row(
        children: [
          AppChip(
            label: l10n.aiFilterCommander,
            selected: state.format == DeckFormat.commander,
            onTap: busy
                ? null
                : () => unawaited(controller.setFormat(DeckFormat.commander)),
          ),
          const SizedBox(width: AppSpacing.s),
          AppChip(
            label: l10n.aiFilterModern,
            selected: state.format == DeckFormat.modern,
            onTap: busy
                ? null
                : () => unawaited(controller.setFormat(DeckFormat.modern)),
          ),
          const SizedBox(width: AppSpacing.s),
          AppChip(
            label: l10n.aiFilterBudget(compactEuro(kAiBudgetFilter)),
            selected: state.budget,
            onTap: busy ? null : () => unawaited(controller.toggleBudget()),
          ),
        ],
      ),
    );
  }
}

class _QuestionRow extends StatelessWidget {
  const _QuestionRow({required this.question, required this.onClear});

  final String question;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final l10n = AiL10n.of(context);
    return Row(
      children: [
        const Icon(Icons.auto_awesome, size: 16, color: AppColors.accent),
        const SizedBox(width: AppSpacing.s),
        Expanded(
          child: Text(
            l10n.aiQuestionResults(question),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.caption.copyWith(color: AppColors.textPrimary),
          ),
        ),
        IconButton(
          tooltip: l10n.aiClearQuestion,
          onPressed: onClear,
          icon: const Icon(Icons.close, size: 18),
          color: AppColors.textSecondary,
        ),
      ],
    );
  }
}

class _Loading extends StatelessWidget {
  const _Loading({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxxl * 2),
    child: Column(
      children: [
        const SizedBox.square(
          dimension: 28,
          child: CircularProgressIndicator(
            strokeWidth: 2.5,
            color: AppColors.accent,
          ),
        ),
        const SizedBox(height: AppSpacing.l),
        Text(text, style: AppTextStyles.caption.copyWith(fontSize: 14)),
      ],
    ),
  );
}

class _NotConnected extends StatelessWidget {
  const _NotConnected({required this.onConnect});

  final Future<void> Function() onConnect;

  @override
  Widget build(BuildContext context) {
    final l10n = AiL10n.of(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screen),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: AppSpacing.s),
          Text(l10n.aiIdeasTitle, style: AppTextStyles.screenTitle),
          const SizedBox(height: AppSpacing.xxl),
          AiMessageState(
            icon: Icons.auto_awesome,
            iconColor: AppColors.accent,
            iconBackground: AppColors.accentSurface,
            title: l10n.aiNotConnectedTitle,
            body: l10n.aiNotConnectedBody,
            actionLabel: l10n.aiConnectButton,
            onAction: () => unawaited(onConnect()),
          ),
        ],
      ),
    );
  }
}
