import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/widgets.dart';
import '../application/marketplace_ui_providers.dart';
import '../data/cardtrader_api.dart';
import '../l10n/generated/marketplace_l10n.dart';

/// Pagina della documentazione API di CardTrader: da loggati mostra il
/// token personale ("with your API token already set").
final Uri kCardTraderTokenPage = Uri.parse(
  'https://www.cardtrader.com/docs/api/full/reference',
);

/// Apertura di un link esterno (override nei test).
final externalUrlLauncherProvider = Provider<Future<bool> Function(Uri)>(
  (ref) =>
      (uri) => launchUrl(uri, mode: LaunchMode.externalApplication),
);

/// Impostazioni → Collega CardTrader: inserimento del token (verificato con
/// `/info` prima di salvarlo in `SecureStore`), stato e scollegamento.
class CardTraderConnectScreen extends ConsumerStatefulWidget {
  const CardTraderConnectScreen({super.key});

  @override
  ConsumerState<CardTraderConnectScreen> createState() =>
      _CardTraderConnectScreenState();
}

class _CardTraderConnectScreenState
    extends ConsumerState<CardTraderConnectScreen> {
  final _token = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _token.dispose();
    super.dispose();
  }

  Future<void> _connect() async {
    final l10n = MarketplaceL10n.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final token = _token.text.trim();
    if (token.isEmpty) {
      setState(() => _error = l10n.cardTraderInvalidToken);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(cardTraderStatusProvider.notifier).connect(token);
      _token.clear();
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.cardTraderConnectedSnack)),
      );
    } on CardTraderException catch (e) {
      setState(
        () => _error = e.kind == CardTraderErrorKind.unauthorized
            ? l10n.cardTraderInvalidToken
            : l10n.cardTraderNetworkError,
      );
    } on Object {
      setState(() => _error = l10n.cardTraderNetworkError);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _disconnect() async {
    final l10n = MarketplaceL10n.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    try {
      await ref.read(cardTraderStatusProvider.notifier).disconnect();
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.cardTraderDisconnectedSnack)),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = MarketplaceL10n.of(context);
    final status = ref.watch(cardTraderStatusProvider);
    return Scaffold(
      body: SafeArea(
        child: AsyncValueView<CardTraderStatus>(
          value: status,
          onRetry: () => ref.invalidate(cardTraderStatusProvider),
          data: (s) => Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.screen,
                  ),
                  children: [
                    const Align(
                      alignment: Alignment.centerLeft,
                      child: DetailBackRow(),
                    ),
                    Text(
                      l10n.cardTraderConnectTitle,
                      style: AppTextStyles.screenTitle,
                    ),
                    const SizedBox(height: AppSpacing.m),
                    if (s.connected)
                      ..._connected(context, s)
                    else
                      ..._form(context),
                    const SizedBox(height: AppSpacing.xxl),
                    InfoBanner(text: l10n.cardTraderPrivacy),
                    const SizedBox(height: AppSpacing.l),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.screen,
                  AppSpacing.s,
                  AppSpacing.screen,
                  AppSpacing.l,
                ),
                child: s.connected
                    ? SecondaryButton(
                        label: l10n.cardTraderDisconnect,
                        onPressed: _busy
                            ? null
                            : () => unawaited(_disconnect()),
                      )
                    : PrimaryButton(
                        label: l10n.cardTraderVerify,
                        loading: _busy,
                        onPressed: () => unawaited(_connect()),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _form(BuildContext context) {
    final l10n = MarketplaceL10n.of(context);
    final steps = [
      l10n.cardTraderStep1,
      l10n.cardTraderStep2,
      l10n.cardTraderStep3,
    ];
    return [
      Text(
        l10n.cardTraderConnectBody,
        style: AppTextStyles.body.copyWith(color: AppColors.textSecondary),
      ),
      const SizedBox(height: AppSpacing.xl),
      for (var i = 0; i < steps.length; i++)
        Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.m),
          child: Row(
            children: [
              Container(
                width: 26,
                height: 26,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  color: AppColors.accentMuted,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  '${i + 1}',
                  style: AppTextStyles.badge.copyWith(color: AppColors.accent),
                ),
              ),
              const SizedBox(width: AppSpacing.m),
              Expanded(child: Text(steps[i], style: AppTextStyles.body)),
            ],
          ),
        ),
      Align(
        alignment: Alignment.centerLeft,
        child: AppTextButton(
          label: l10n.cardTraderOpenTokenPage,
          icon: Icons.open_in_new,
          onPressed: () => unawaited(
            ref.read(externalUrlLauncherProvider)(kCardTraderTokenPage),
          ),
        ),
      ),
      const SizedBox(height: AppSpacing.m),
      TextField(
        key: const ValueKey('cardtrader-token'),
        controller: _token,
        obscureText: true,
        autocorrect: false,
        enableSuggestions: false,
        enabled: !_busy,
        style: AppTextStyles.body,
        cursorColor: AppColors.accent,
        onSubmitted: (_) => unawaited(_connect()),
        decoration: InputDecoration(
          labelText: l10n.cardTraderTokenLabel,
          hintText: l10n.cardTraderTokenHint,
          errorText: _error,
          prefixIcon: const Icon(Icons.key_outlined),
        ),
      ),
    ];
  }

  List<Widget> _connected(BuildContext context, CardTraderStatus s) {
    final l10n = MarketplaceL10n.of(context);
    final username = s.account?.username;
    return [
      Text(
        l10n.cardTraderConnectedBody,
        style: AppTextStyles.body.copyWith(color: AppColors.textSecondary),
      ),
      const SizedBox(height: AppSpacing.xl),
      AppCard(
        child: Row(
          children: [
            const IconTile(
              icon: Icons.check,
              color: AppColors.success,
              background: AppColors.successMuted,
            ),
            const SizedBox(width: AppSpacing.m),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.cardTraderAccountLabel,
                    style: AppTextStyles.caption,
                  ),
                  const SizedBox(height: AppSpacing.xxs),
                  Text(
                    username == null || username.isEmpty
                        ? l10n.cardTraderConnectTitle
                        : l10n.cardTraderConnectedAs(username),
                    style: AppTextStyles.rowTitle,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ];
  }
}
