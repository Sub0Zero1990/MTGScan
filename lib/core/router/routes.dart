import '../domain/domain.dart';

/// Percorsi di tutte le schermate. Usare sempre questi helper invece di
/// stringhe letterali: `context.push(AppRoutes.price(item.id))`.
///
/// Owner: WP0 (completo per v1). Vedi la tabella in docs/ARCHITECTURE.md.
abstract final class AppRoutes {
  // Tab della shell
  static const home = '/home';
  static const inventory = '/inventory';
  static const listings = '/listings';
  static const decks = '/decks';

  // Scanner (WP-B) – a tutto schermo
  static const scanPath = '/scan';
  static String scan([ScanMode mode = ScanMode.single]) =>
      '$scanPath?mode=${mode.name}';
  static const confirmPath = '/confirm';
  static String confirm({List<int>? itemIds, int index = 0}) {
    final params = <String>[
      if (itemIds != null && itemIds.isNotEmpty) 'ids=${itemIds.join(',')}',
      if (index > 0) 'index=$index',
    ];
    return params.isEmpty ? confirmPath : '$confirmPath?${params.join('&')}';
  }

  // Catalogo (WP-A). Con `select: true` la schermata fa
  // `context.pop(cardPrint)`: `await context.push<CardPrint>(...)`.
  static const catalogSearchPath = '/catalog/search';
  static String catalogSearch({String? query, bool select = false}) {
    final params = <String>[
      if (query != null && query.isNotEmpty)
        'q=${Uri.encodeQueryComponent(query)}',
      if (select) 'select=1',
    ];
    return params.isEmpty
        ? catalogSearchPath
        : '$catalogSearchPath?${params.join('&')}';
  }

  // Inventario (WP-C)
  static String inventoryItem(int id) => '$inventory/item/$id';

  // Prezzo (WP-D)
  static String price(int itemId) => '/price/$itemId';

  // Annunci (WP-E)
  static const listingsBulk = '$listings/bulk';
  static String listingsPublish([
    PricingStrategy strategy = PricingStrategy.market,
  ]) => '$listings/publish?strategy=${strategy.name}';

  // Mazzi (WP-F)
  static String deck(int deckId) => '$decks/$deckId';
  static const deckImportPath = '$decks/import';
  static String deckImport([String? text]) => text == null || text.isEmpty
      ? deckImportPath
      : '$deckImportPath?text=${Uri.encodeQueryComponent(text)}';

  // IA (WP-G)
  static const aiIdeas = '/ai/ideas';
  static String aiIdea(String ideaId) =>
      '$aiIdeas/${Uri.encodeComponent(ideaId)}';
  static const aiConnect = '/ai/connect';

  // Impostazioni (hub WP-H, sotto-pagine dei rispettivi owner)
  static const settings = '/settings';
  static const settingsCardTrader = '$settings/cardtrader';
  static const settingsFees = '$settings/fees';
  static const settingsLocations = '$settings/locations';

  /// Posizioni come selettore (la schermata fa `context.pop(location)`):
  /// `await context.push<StorageLocation>(AppRoutes.settingsLocationsPicker)`.
  static const settingsLocationsPicker = '$settingsLocations?select=1';
  static const settingsBackup = '$settings/backup';
}
