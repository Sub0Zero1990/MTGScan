import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/di/providers.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/widgets.dart';
import '../application/ai_providers.dart';
import '../data/ai_exception.dart';
import '../data/openrouter_oauth.dart';
import '../l10n/generated/ai_l10n.dart';
import 'widgets/ai_widgets.dart';
import 'widgets/model_picker_sheet.dart';

/// Collega OpenRouter (pagina 11 del mockup). Se già collegato mostra la
/// gestione (modello, scollega, revoca della chiave).
class OpenRouterConnectScreen extends ConsumerStatefulWidget {
  const OpenRouterConnectScreen({super.key});

  @override
  ConsumerState<OpenRouterConnectScreen> createState() =>
      _OpenRouterConnectScreenState();
}

class _OpenRouterConnectScreenState
    extends ConsumerState<OpenRouterConnectScreen> {
  bool _busy = false;

  void _snack(String text) =>
      ScaffoldMessenger.maybeOf(context)
          ?.showSnackBar(SnackBar(content: Text(text)));

  void _leave() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.aiIdeas);
    }
  }

  Future<void> _connect() async {
    final l10n = AiL10n.of(context);
    setState(() => _busy = true);
    try {
      await ref.read(aiConnectionServiceProvider).connect();
      if (mounted) _leave();
    } on AiException catch (e) {
      if (mounted && e.kind != AiErrorKind.cancelled) {
        _snack(aiErrorText(l10n, e));
      }
    } on Object catch (e) {
      if (mounted) _snack(aiErrorText(l10n, e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _disconnect() async {
    final l10n = AiL10n.of(context);
    await ref.read(aiConnectionServiceProvider).disconnect();
    if (mounted) _snack(l10n.aiDisconnected);
  }

  Future<void> _pickModel() async {
    final current = ref.read(aiStatusProvider).value?.modelId;
    final picked = await showModelPickerSheet(context, selectedId: current);
    if (picked == null) return;
    await ref
        .read(aiConnectionServiceProvider)
        .selectModel(picked.recommended ? null : picked.id);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AiL10n.of(context);
    final connected = ref.watch(aiStatusProvider).value?.connected ?? false;
    final modelName = ref.watch(aiSelectedModelNameProvider).value;
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screen),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const DetailBackRow(),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.aiConnectTitle,
                        style: AppTextStyles.screenTitle,
                      ),
                      const SizedBox(height: AppSpacing.m),
                      Text(
                        connected ? l10n.aiConnectedIntro : l10n.aiConnectIntro,
                        style: AppTextStyles.body.copyWith(
                          color: AppColors.textPrimary.withValues(alpha: 0.85),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      if (connected)
                        const AiConnectionPill(connected: true)
                      else
                        for (final (i, text) in [
                          l10n.aiConnectStep1,
                          l10n.aiConnectStep2,
                          l10n.aiConnectStep3,
                        ].indexed)
                          _Step(number: i + 1, text: text),
                      const SizedBox(height: AppSpacing.l),
                      _ModelRow(
                        label: modelName ?? l10n.aiModelRecommended,
                        onTap: () => unawaited(_pickModel()),
                      ),
                      const SizedBox(height: AppSpacing.xxl),
                      InfoBanner(text: l10n.aiPrivacy),
                      if (connected) ...[
                        const SizedBox(height: AppSpacing.s),
                        AppTextButton(
                          label: l10n.aiManageKeys,
                          icon: Icons.open_in_new,
                          onPressed: () => unawaited(
                            launchUrl(
                              kOpenRouterKeysPage,
                              mode: LaunchMode.externalApplication,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.l),
              if (connected) ...[
                PrimaryButton(
                  label: l10n.aiGoToIdeas,
                  onPressed: () => context.go(AppRoutes.aiIdeas),
                ),
                const SizedBox(height: AppSpacing.s),
                Center(
                  child: AppTextButton(
                    label: l10n.aiDisconnect,
                    onPressed: () => unawaited(_disconnect()),
                  ),
                ),
              ] else ...[
                PrimaryButton(
                  label: l10n.aiConnectButton,
                  loading: _busy,
                  onPressed: () => unawaited(_connect()),
                ),
                const SizedBox(height: AppSpacing.s),
                Center(
                  child: AppTextButton(
                    label: l10n.aiNotNow,
                    onPressed: _busy ? null : _leaveWithoutConnecting,
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.l),
            ],
          ),
        ),
      ),
    );
  }

  void _leaveWithoutConnecting() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.home);
    }
  }
}

class _Step extends StatelessWidget {
  const _Step({required this.number, required this.text});

  final int number;
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.m + AppSpacing.xxs),
    child: Row(
      children: [
        Container(
          width: 28,
          height: 28,
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            color: AppColors.accentMuted,
            shape: BoxShape.circle,
          ),
          child: Text(
            '$number',
            style: AppTextStyles.badge.copyWith(
              color: AppColors.accent,
              fontSize: 13,
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.l),
        Expanded(
          child: Text(text, style: AppTextStyles.body.copyWith(fontSize: 15.5)),
        ),
      ],
    ),
  );
}

class _ModelRow extends StatelessWidget {
  const _ModelRow({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AiL10n.of(context);
    return AppCard(
      key: const Key('ai-model-row'),
      onTap: onTap,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.l,
        vertical: AppSpacing.l + AppSpacing.xxs,
      ),
      child: Row(
        children: [
          Text(
            l10n.aiModel,
            style: AppTextStyles.body.copyWith(color: AppColors.textSecondary),
          ),
          const SizedBox(width: AppSpacing.l),
          Expanded(
            child: Text(
              label,
              textAlign: TextAlign.right,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w600),
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          const Icon(
            Icons.chevron_right,
            color: AppColors.textSecondary,
            size: 20,
          ),
        ],
      ),
    );
  }
}
