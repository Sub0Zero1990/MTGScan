import 'package:collection/collection.dart';
import 'package:flutter/foundation.dart';

import '../../../core/contracts/contracts.dart';
import '../../../core/domain/domain.dart';
import 'scan_session.dart' show defaultLocationId;
import 'scanner_options.dart';

/// Scelte dell'utente per la carta corrente di Conferma carta.
@immutable
class ConfirmDraft {
  const ConfirmDraft({
    required this.cardPrint,
    required this.language,
    required this.foil,
    required this.condition,
    required this.outcome,
    this.location,
    this.page,
  });

  final CardPrint cardPrint;
  final CardLanguage language;
  final bool foil;
  final Condition condition;
  final StorageLocation? location;
  final int? page;

  /// Cosa ne fai: Vendi (`toSell`), Tieni (`toKeep`) o Lotto bulk
  /// (`bulk`).
  final ItemStatus outcome;

  /// Le scelte possibili per [outcome].
  static const outcomes = [
    ItemStatus.toSell,
    ItemStatus.toKeep,
    ItemStatus.bulk,
  ];

  ConfirmDraft copyWith({
    CardPrint? cardPrint,
    CardLanguage? language,
    bool? foil,
    Condition? condition,
    ItemStatus? outcome,
    StorageLocation? location,
    int? page,
    bool clearPage = false,
  }) => ConfirmDraft(
    cardPrint: cardPrint ?? this.cardPrint,
    language: language ?? this.language,
    foil: foil ?? this.foil,
    condition: condition ?? this.condition,
    outcome: outcome ?? this.outcome,
    location: location ?? this.location,
    page: clearPage ? null : (page ?? this.page),
  );
}

/// Logica di Conferma carta ("x di N"):
///
/// - righe = [itemIds] oppure, se `null`, tutte le `pendingConfirm` (dalla
///   più vecchia, cioè in ordine di scansione);
/// - **Conferma** → `updateItem(item.copyWith(..., status:
///   toSell|toKeep|bulk))` (il repository fa merge con un'eventuale riga
///   identica) e passa alla successiva; per le righe `pendingConfirm` la
///   scelta iniziale è la destinazione delle opzioni rapide dello scanner
///   (Da vendere o Lotto bulk);
/// - **Salta** → passa alla successiva lasciando la riga `pendingConfirm`;
/// - righe sparite nel frattempo vengono saltate.
class ConfirmSession extends ChangeNotifier {
  ConfirmSession({
    required this._inventory,
    required this._catalog,
    required this._prices,
    required this._settings,
    List<int>? itemIds,
    int initialIndex = 0,
  }) : _requestedIds = itemIds,
       _index = initialIndex < 0 ? 0 : initialIndex;

  final InventoryRepository _inventory;
  final CatalogRepository _catalog;
  final PriceService _prices;
  final SettingsStore _settings;
  final List<int>? _requestedIds;

  List<int> _ids = const [];
  int _index;
  bool _loading = true;
  bool _loadFailed = false;
  bool _saving = false;
  bool _disposed = false;
  InventoryItem? _item;
  ConfirmDraft? _draft;
  bool _conditionTouched = false;
  List<CardPrint> _prints = const [];
  Money? _price;
  int _confirmed = 0;
  int _skipped = 0;
  int _priceRequest = 0;

  /// Destinazione delle opzioni rapide (letta una volta).
  ScanDestination? _destination;

  bool get loading => _loading;
  bool get saving => _saving;

  /// L'ultimo caricamento (elenco o riga corrente) è fallito: [retry].
  bool get loadFailed => _loadFailed;

  /// Tutte le righe sono state confermate o saltate (o non ce n'erano).
  bool get finished => !_loading && !_loadFailed && _item == null;
  int get index => _index;
  int get total => _ids.length;

  /// Posizione 1-based per "x di N".
  int get position => _index + 1;
  InventoryItem? get item => _item;
  ConfirmDraft? get draft => _draft;
  List<CardPrint> get prints => _prints;
  Money? get price => _price;
  int get confirmedCount => _confirmed;
  int get skippedCount => _skipped;

  /// La condizione è ancora quella stimata dallo scanner.
  bool get conditionEstimated =>
      !_conditionTouched && _draft?.condition == Condition.defaultScanned;

  /// Errori dell'inventario: nessuna eccezione, [loadFailed] e [retry].
  Future<void> load() async {
    _loading = true;
    _loadFailed = false;
    _notify();
    try {
      final requested = _requestedIds;
      if (requested != null) {
        _ids = requested;
      } else {
        final pending = await _inventory.getItems(
          const InventoryFilter(statuses: {ItemStatus.pendingConfirm}),
        );
        pending.sort((a, b) {
          final byDate = a.addedAt.compareTo(b.addedAt);
          return byDate != 0 ? byDate : a.id.compareTo(b.id);
        });
        _ids = [for (final i in pending) i.id];
      }
    } on Object catch (e) {
      _failLoad(e);
      return;
    }
    if (_index >= _ids.length) _index = 0;
    _listLoaded = true;
    await _loadCurrent();
  }

  bool _listLoaded = false;

  /// Riprova dopo un errore di caricamento (dalla riga corrente).
  Future<void> retry() => _listLoaded ? _loadCurrent() : load();

  void _failLoad(Object error) {
    debugPrint('ConfirmSession: caricamento fallito ($error)');
    _item = null;
    _draft = null;
    _loading = false;
    _loadFailed = true;
    _notify();
  }

  Future<void> _loadCurrent() async {
    try {
      await _loadCurrentUnsafe();
    } on Object catch (e) {
      _failLoad(e);
    }
  }

  Future<void> _loadCurrentUnsafe() async {
    _loading = true;
    _loadFailed = false;
    _item = null;
    _draft = null;
    _notify();
    InventoryItem? item;
    while (_index < _ids.length) {
      item = await _inventory.getItem(_ids[_index]);
      if (item != null) break;
      _index++;
    }
    if (item == null) {
      _loading = false;
      _notify();
      return;
    }
    var location = item.location;
    if (location == null) {
      final id = await defaultLocationId(_settings);
      if (id != null) {
        final all = await _safe(_inventory.getLocations, <StorageLocation>[]);
        location = all.firstWhereOrNull((l) => l.id == id);
      }
    }
    final outcome = switch (item.status) {
      ItemStatus.toKeep || ItemStatus.bulk || ItemStatus.toSell => item.status,
      _ => (_destination ??= await _scannerDestination()).status,
    };
    _item = item;
    _conditionTouched = false;
    _draft = ConfirmDraft(
      cardPrint: item.cardPrint,
      language: item.language,
      foil: item.foil,
      condition: item.condition,
      outcome: outcome,
      location: location,
      page: item.location == null ? null : item.page,
    );
    final others = await _safe(
      () => _catalog.printsOfName(item!.cardPrint.oracleName),
      <CardPrint>[],
    );
    _prints = _withFirst(item.cardPrint, others);
    _loading = false;
    _notify();
    await _refreshPrice();
  }

  static List<CardPrint> _withFirst(CardPrint first, List<CardPrint> others) {
    final seen = {first.scryfallId};
    return [
      first,
      for (final p in others)
        if (seen.add(p.scryfallId)) p,
    ];
  }

  // ----------------------------------------------------------------- Modifiche

  void selectPrint(CardPrint print) {
    final d = _draft;
    if (d == null) return;
    if (!_prints.any((p) => p.scryfallId == print.scryfallId)) {
      _prints = [..._prints, print];
    }
    _draft = d.copyWith(cardPrint: print, foil: d.foil && print.hasFoil);
    _notify();
    _refreshPriceLater();
  }

  void setLanguage(CardLanguage language) =>
      _update((d) => d.copyWith(language: language));

  void setFoil({required bool foil}) {
    _update((d) => d.copyWith(foil: foil));
    _refreshPriceLater();
  }

  void setCondition(Condition condition) {
    _conditionTouched = true;
    _update((d) => d.copyWith(condition: condition));
    _refreshPriceLater();
  }

  void setLocation(StorageLocation location, {int? page}) => _update(
    (d) => d.copyWith(location: location, page: page, clearPage: page == null),
  );

  void setOutcome(ItemStatus outcome) {
    if (!ConfirmDraft.outcomes.contains(outcome)) return;
    _update((d) => d.copyWith(outcome: outcome));
  }

  Future<ScanDestination> _scannerDestination() async =>
      (await ScannerOptionsStore(_settings).load()).destination;

  void _update(ConfirmDraft Function(ConfirmDraft) change) {
    final d = _draft;
    if (d == null) return;
    _draft = change(d);
    _notify();
  }

  void _refreshPriceLater() {
    // Fire-and-forget: il prezzo si aggiorna quando arriva.
    _refreshPrice().ignore();
  }

  Future<void> _refreshPrice() async {
    final d = _draft;
    if (d == null) return;
    final request = ++_priceRequest;
    final price = await _safe<Money?>(() async {
      final s = await _prices.snapshot(
        d.cardPrint,
        foil: d.foil,
        condition: d.condition,
      );
      return s.trend ?? s.reference;
    }, d.cardPrint.scryfallPrice(foil: d.foil));
    if (request != _priceRequest) return;
    _price = price;
    _notify();
  }

  // ------------------------------------------------------------------- Azioni

  /// Salva la carta corrente (`toSell`/`toKeep`/`bulk`) e passa alla
  /// successiva.
  /// Restituisce la riga risultante (dopo un eventuale merge).
  Future<InventoryItem?> confirm() async {
    final item = _item;
    final d = _draft;
    if (item == null || d == null || _saving) return null;
    _saving = true;
    _notify();
    try {
      final saved = await _inventory.updateItem(
        item.copyWith(
          cardPrint: d.cardPrint,
          language: d.language,
          foil: d.foil,
          condition: d.condition,
          location: d.location,
          page: d.location == null ? null : d.page,
          status: d.outcome,
        ),
      );
      _confirmed++;
      _index++;
      _saving = false;
      await _loadCurrent();
      return saved;
    } on StateError {
      // Riga eliminata nel frattempo: si passa alla successiva.
      _index++;
      _saving = false;
      await _loadCurrent();
      return null;
    } finally {
      if (_saving) {
        _saving = false;
        _notify();
      }
    }
  }

  /// Passa alla successiva lasciando la riga `pendingConfirm`.
  Future<void> skip() async {
    if (_item == null || _saving) return;
    _skipped++;
    _index++;
    await _loadCurrent();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  static Future<T> _safe<T>(Future<T> Function() call, T fallback) async {
    try {
      return await call();
    } on Object {
      return fallback;
    }
  }
}
