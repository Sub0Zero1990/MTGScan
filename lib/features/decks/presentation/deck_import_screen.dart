import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/contracts/contracts.dart';
import '../../../core/domain/domain.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/widgets.dart';
import '../application/deck_actions.dart';
import '../l10n/generated/decks_l10n.dart';

/// Import di un mazzo da link Moxfield o lista incollata. OWNER: WP-F.
///
/// Legge il testo, risolve i nomi sul catalogo, mostra un'anteprima (nome,
/// formato, carte, comandante, bracket stimato, già in collezione, righe
/// non riconosciute e nomi non trovati) e salva con "Salva mazzo".
class DeckImportScreen extends ConsumerStatefulWidget {
  const DeckImportScreen({super.key, this.initialText});

  /// Link o lista incollata nella pagina Mazzi.
  final String? initialText;

  @override
  ConsumerState<DeckImportScreen> createState() => _DeckImportScreenState();
}

class _DeckImportScreenState extends ConsumerState<DeckImportScreen> {
  late final TextEditingController _input = TextEditingController(
    text: widget.initialText ?? '',
  );
  final TextEditingController _name = TextEditingController();
  final FocusNode _inputFocus = FocusNode();

  DeckImportPreview? _preview;
  DeckFormat _format = DeckFormat.commander;
  String? _error;
  bool _loading = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    if ((widget.initialText ?? '').trim().isNotEmpty) {
      unawaited(Future.microtask(_read));
    }
  }

  @override
  void dispose() {
    _input.dispose();
    _name.dispose();
    _inputFocus.dispose();
    super.dispose();
  }

  Future<void> _read() async {
    final text = _input.text.trim();
    if (text.isEmpty) return;
    final l10n = DecksL10n.of(context);
    setState(() {
      _loading = true;
      _error = null;
      _preview = null;
    });
    try {
      final preview = await ref.read(deckActionsProvider).prepareImport(text);
      if (!mounted) return;
      setState(() {
        _preview = preview;
        _format = preview.format;
        _name.text = preview.result.name ?? l10n.deckImportDefaultName;
        if (preview.entries.isEmpty) _error = l10n.deckImportEmpty;
      });
    } on DeckImportException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        if (e.suggestPaste) _input.clear();
      });
      if (e.suggestPaste) _inputFocus.requestFocus();
    } on Exception {
      // Catalogo o prezzi non raggiungibili: messaggio invece di un errore
      // non gestito.
      if (mounted) setState(() => _error = l10n.deckImportFailed);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _save() async {
    final preview = _preview;
    if (preview == null || preview.entries.isEmpty) return;
    final l10n = DecksL10n.of(context);
    setState(() => _saving = true);
    try {
      final name = _name.text.trim().isEmpty
          ? l10n.deckImportDefaultName
          : _name.text.trim();
      final deck = await ref
          .read(deckActionsProvider)
          .saveImport(preview, name: name, format: _format);
      if (!mounted) return;
      context.pushReplacement(AppRoutes.deck(deck.id));
    } on Exception {
      if (mounted) setState(() => _error = l10n.deckSaveFailed);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = DecksL10n.of(context);
    final preview = _preview;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.screen,
                ),
                children: [
                  const DetailBackRow(),
                  Text(l10n.deckImportTitle, style: AppTextStyles.screenTitle),
                  const SizedBox(height: AppSpacing.xl),
                  TextField(
                    key: const ValueKey('deck-import-input'),
                    controller: _input,
                    focusNode: _inputFocus,
                    minLines: 3,
                    maxLines: 8,
                    keyboardType: TextInputType.multiline,
                    style: AppTextStyles.body,
                    cursorColor: AppColors.accent,
                    decoration: InputDecoration(
                      hintText: l10n.deckImportListHint,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.m),
                  SecondaryButton(
                    key: const ValueKey('deck-import-read'),
                    label: l10n.deckImportRead,
                    icon: Icons.download_outlined,
                    onPressed: _loading ? null : () => unawaited(_read()),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  if (_loading)
                    Row(
                      children: [
                        const SizedBox.square(
                          dimension: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                        const SizedBox(width: AppSpacing.m),
                        Text(l10n.deckImportLoading, style: AppTextStyles.body),
                      ],
                    ),
                  if (_error != null)
                    Container(
                      key: const ValueKey('deck-import-error'),
                      padding: const EdgeInsets.all(AppSpacing.l),
                      decoration: const BoxDecoration(
                        color: AppColors.errorMuted,
                        borderRadius: AppRadius.card,
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.error_outline,
                            color: AppColors.error,
                            size: 20,
                          ),
                          const SizedBox(width: AppSpacing.m),
                          Expanded(
                            child: Text(_error!, style: AppTextStyles.body),
                          ),
                        ],
                      ),
                    ),
                  if (preview != null && preview.entries.isNotEmpty)
                    _PreviewCard(
                      preview: preview,
                      name: _name,
                      format: _format,
                      onFormat: (f) => setState(() => _format = f),
                    ),
                  const SizedBox(height: AppSpacing.xxl),
                ],
              ),
            ),
            if (preview != null && preview.entries.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.screen,
                  AppSpacing.m,
                  AppSpacing.screen,
                  AppSpacing.m,
                ),
                child: PrimaryButton(
                  key: const ValueKey('deck-import-save'),
                  label: l10n.deckImportSave,
                  loading: _saving,
                  onPressed: () => unawaited(_save()),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _PreviewCard extends StatelessWidget {
  const _PreviewCard({
    required this.preview,
    required this.name,
    required this.format,
    required this.onFormat,
  });

  final DeckImportPreview preview;
  final TextEditingController name;
  final DeckFormat format;
  final ValueChanged<DeckFormat> onFormat;

  static const _formats = [
    DeckFormat.commander,
    DeckFormat.modern,
    DeckFormat.standard,
    DeckFormat.pioneer,
    DeckFormat.legacy,
    DeckFormat.vintage,
    DeckFormat.pauper,
    DeckFormat.brawl,
    DeckFormat.other,
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = DecksL10n.of(context);
    final c = preview.completion;
    final bracket = format == preview.format
        ? preview.analysis.bracket?.bracket
        : null;
    final commanders = preview.commanderNames;
    final unparsed = preview.result.unparsedLines;
    Widget warning(String title, List<String> lines, Key key) => Padding(
      padding: const EdgeInsets.only(top: AppSpacing.l),
      child: Column(
        key: key,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: AppTextStyles.label.copyWith(color: AppColors.warning),
          ),
          const SizedBox(height: AppSpacing.xs),
          for (final l in lines.take(8))
            Text(
              l,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.caption,
            ),
          if (lines.length > 8) const Text('…', style: AppTextStyles.caption),
        ],
      ),
    );

    return AppCard(
      key: const ValueKey('deck-import-preview'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            key: const ValueKey('deck-import-name'),
            controller: name,
            style: AppTextStyles.titleLarge.copyWith(fontSize: 20),
            cursorColor: AppColors.accent,
            decoration: InputDecoration(
              labelText: l10n.deckImportNameLabel,
              fillColor: AppColors.surfaceRaised,
            ),
          ),
          const SizedBox(height: AppSpacing.l),
          Text(l10n.deckImportFormatLabel, style: AppTextStyles.caption),
          const SizedBox(height: AppSpacing.s),
          Wrap(
            spacing: AppSpacing.s,
            runSpacing: AppSpacing.s,
            children: [
              for (final f in _formats)
                AppChip(
                  key: ValueKey('deck-import-format-${f.name}'),
                  label: context.l10n.deckFormat(f),
                  selected: f == format,
                  onTap: () => onFormat(f),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.l),
          Row(
            children: [
              if (preview.analysis.colors.isNotEmpty) ...[
                ColorDots(colors: preview.analysis.colors, size: 12),
                const SizedBox(width: AppSpacing.s),
              ],
              Expanded(
                child: Text(
                  [
                    l10n.deckImportCards(preview.cardCount),
                    if (bracket != null) l10n.decksBracketEstimated(bracket),
                  ].join(' · '),
                  style: AppTextStyles.body,
                ),
              ),
            ],
          ),
          if (commanders.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              l10n.deckImportCommanders(commanders.join(', ')),
              style: AppTextStyles.caption,
            ),
          ],
          const SizedBox(height: AppSpacing.m),
          AppProgressBar(
            value: c.progress,
            color: c.isComplete ? AppColors.success : AppColors.textPrimary,
          ),
          const SizedBox(height: AppSpacing.s),
          Text(
            l10n.decksOwnedOf(c.ownedCount, c.requiredCount),
            style: AppTextStyles.caption,
          ),
          if (preview.unresolved.isNotEmpty)
            warning(
              l10n.deckImportUnresolved(preview.unresolved.length),
              preview.unresolved,
              const ValueKey('deck-import-unresolved'),
            ),
          if (unparsed.isNotEmpty)
            warning(
              l10n.deckImportUnparsed(unparsed.length),
              unparsed,
              const ValueKey('deck-import-unparsed'),
            ),
        ],
      ),
    );
  }
}
