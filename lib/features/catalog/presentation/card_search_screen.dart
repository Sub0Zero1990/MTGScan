import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/di/providers.dart';
import '../../../core/domain/domain.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/widgets.dart';
import '../application/card_search_providers.dart';
import '../data/scryfall/scryfall_client.dart';
import '../l10n/generated/catalog_l10n.dart';

/// Ricerca di una carta nel catalogo: nomi suggeriti (fuzzy, anche in
/// italiano o con errori OCR) e, scelto un nome, l'elenco delle stampe.
/// OWNER: WP-A.
///
/// In [selectMode] il tocco su una stampa chiude la schermata restituendo la
/// [CardPrint] (`context.pop(print)`), usato da "Correggi" nello scanner.
class CardSearchScreen extends ConsumerStatefulWidget {
  const CardSearchScreen({
    super.key,
    this.initialQuery,
    this.selectMode = false,
  });

  /// Testo iniziale della ricerca (es. il titolo letto dall'OCR).
  final String? initialQuery;

  /// Se `true` la schermata restituisce la `CardPrint` scelta con
  /// `context.pop(print)` (usato da "Correggi" nello scanner).
  final bool selectMode;

  @override
  ConsumerState<CardSearchScreen> createState() => _CardSearchScreenState();
}

class _CardSearchScreenState extends ConsumerState<CardSearchScreen> {
  static const _debounce = Duration(milliseconds: 300);

  late final TextEditingController _controller;
  Timer? _timer;
  String _query = '';
  String? _selectedName;
  bool _indexing = true;

  @override
  void initState() {
    super.initState();
    _query = widget.initialQuery?.trim() ?? '';
    _controller = TextEditingController(text: _query);
    unawaited(_refreshIndex());
  }

  Future<void> _refreshIndex() async {
    try {
      await ref.read(catalogRepositoryProvider).refreshNameIndex();
    } on Object {
      // Offline o Scryfall non raggiungibile: si usa l'indice in cache.
    }
    if (mounted) setState(() => _indexing = false);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onChanged(String text) {
    _timer?.cancel();
    if (_selectedName != null) setState(() => _selectedName = null);
    _timer = Timer(_debounce, () {
      if (mounted) setState(() => _query = text.trim());
    });
  }

  void _onSubmitted(String text) {
    _timer?.cancel();
    setState(() => _query = text.trim());
  }

  void _selectName(String name) {
    _timer?.cancel();
    FocusScope.of(context).unfocus();
    _controller.value = TextEditingValue(
      text: name,
      selection: TextSelection.collapsed(offset: name.length),
    );
    setState(() {
      _query = name;
      _selectedName = name;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = CatalogL10n.of(context);
    final selected = _selectedName;
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screen),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Align(
                alignment: Alignment.centerLeft,
                child: DetailBackRow(),
              ),
              Text(l10n.catalogSearchTitle, style: AppTextStyles.screenTitle),
              const SizedBox(height: AppSpacing.l),
              AppSearchField(
                hint: l10n.catalogSearchHint,
                controller: _controller,
                autofocus: widget.initialQuery == null,
                onChanged: _onChanged,
                onSubmitted: _onSubmitted,
              ),
              if (_indexing) ...[
                const SizedBox(height: AppSpacing.m),
                InfoBanner(text: l10n.catalogIndexUpdating, icon: Icons.sync),
              ],
              const SizedBox(height: AppSpacing.l),
              Expanded(
                child: selected != null
                    ? _PrintsList(name: selected, selectMode: widget.selectMode)
                    : _Suggestions(query: _query, onSelect: _selectName),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Suggestions extends ConsumerWidget {
  const _Suggestions({required this.query, required this.onSelect});

  final String query;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = CatalogL10n.of(context);
    if (query.isEmpty) {
      return _Message(text: l10n.catalogSearchEmpty);
    }
    final value = ref.watch(catalogNameSuggestionsProvider(query));
    return _CatalogAsyncView(
      value: value,
      onRetry: () => ref.invalidate(catalogNameSuggestionsProvider(query)),
      data: (names) {
        if (names.isEmpty) return _Message(text: l10n.catalogNoResults);
        return ListView(
          padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
          children: [
            SectionHeader(title: l10n.catalogSuggestions),
            for (final (i, name) in names.indexed)
              AppListRow(
                key: ValueKey('catalog-name-$name'),
                title: name,
                showChevron: true,
                divider: i < names.length - 1,
                onTap: () => onSelect(name),
              ),
          ],
        );
      },
    );
  }
}

class _PrintsList extends ConsumerWidget {
  const _PrintsList({required this.name, required this.selectMode});

  final String name;
  final bool selectMode;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = CatalogL10n.of(context);
    final value = ref.watch(catalogPrintsOfNameProvider(name));
    return _CatalogAsyncView(
      value: value,
      onRetry: () => ref.invalidate(catalogPrintsOfNameProvider(name)),
      data: (prints) {
        if (prints.isEmpty) return _Message(text: l10n.catalogNoResults);
        return ListView(
          padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
          children: [
            SectionHeader(
              title: selectMode ? l10n.catalogSelectPrint : l10n.catalogPrints,
              trailing: l10n.catalogPrintsCount(prints.length),
            ),
            for (final (i, p) in prints.indexed)
              _PrintRow(
                cardPrint: p,
                divider: i < prints.length - 1,
                onTap: selectMode ? () => Navigator.of(context).pop(p) : null,
              ),
          ],
        );
      },
    );
  }
}

class _PrintRow extends StatelessWidget {
  const _PrintRow({required this.cardPrint, required this.divider, this.onTap});

  final CardPrint cardPrint;
  final bool divider;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = CatalogL10n.of(context);
    final price = cardPrint.priceEur ?? cardPrint.priceEurFoil;
    return AppListRow(
      key: ValueKey('catalog-print-${cardPrint.scryfallId}'),
      leading: CardThumbnail(cardPrint: cardPrint),
      title: cardPrint.displayName,
      subtitle: l10n.catalogPrintSubtitle(
        cardPrint.setLabel,
        cardPrint.collectorNumber,
        cardPrint.lang.shortLabel,
      ),
      trailing: price == null
          ? null
          : Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(price.format(), style: AppTextStyles.rowTitle),
                Text(l10n.catalogPriceTrend, style: AppTextStyles.caption),
              ],
            ),
      showChevron: onTap != null,
      divider: divider,
      onTap: onTap,
    );
  }
}

/// Come [AsyncValueView], ma con il messaggio "offline" per gli errori di
/// rete verso Scryfall.
class _CatalogAsyncView<T> extends StatelessWidget {
  const _CatalogAsyncView({
    required this.value,
    required this.data,
    required this.onRetry,
  });

  final AsyncValue<T> value;
  final Widget Function(T data) data;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    if (value case AsyncError(:final error)
        when error is ScryfallException && error.isTransient) {
      return Align(
        alignment: Alignment.topCenter,
        child: InfoBanner(
          text: CatalogL10n.of(context).catalogOffline,
          icon: Icons.cloud_off_outlined,
        ),
      );
    }
    return AsyncValueView<T>(value: value, data: data, onRetry: onRetry);
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: AppSpacing.xl),
    child: Text(
      text,
      textAlign: TextAlign.center,
      style: AppTextStyles.body.copyWith(color: AppColors.textSecondary),
    ),
  );
}
