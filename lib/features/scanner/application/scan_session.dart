import 'package:flutter/foundation.dart';

import '../../../core/contracts/contracts.dart';
import '../../../core/domain/domain.dart';

/// Risultato della modalità Singola in attesa di Correggi / Conferma.
@immutable
class ScanResult {
  const ScanResult({
    required this.recognition,
    required this.cardPrint,
    required this.language,
    required this.foil,
    this.price,
  });

  final RecognizedCard recognition;
  final CardPrint cardPrint;

  /// Lingua fisica letta (riga collezionista) o quella della stampa.
  final CardLanguage language;
  final bool foil;

  /// Trend (NM) per il bottom sheet.
  final Money? price;

  Condition get condition => Condition.defaultScanned;
}

/// Carta aggiunta in Raffica o Lotto in questa sessione.
@immutable
class ScannedEntry {
  const ScannedEntry({
    required this.itemId,
    required this.cardPrint,
    this.price,
  });

  final int itemId;
  final CardPrint cardPrint;
  final Money? price;
}

/// Stato di una sessione dello scanner (una apertura della schermata),
/// secondo i flussi di docs/ARCHITECTURE.md §4.2:
///
/// - **Singola**: la carta riconosciuta resta in [pending] (le successive
///   sono ignorate) finché l'utente non fa Conferma (`addItem` `toSell`,
///   condizione stimata) o Correggi (`addItem` `pendingConfirm` → Conferma
///   carta).
/// - **Raffica**: ogni carta → `addItem(pendingConfirm)`; la coda e il
///   totale sono le righe aggiunte in questa sessione.
/// - **Lotto**: ogni carta → `addItem(bulk)` senza conferma; contatore e
///   totale locali.
///
/// Logica pura sopra i contratti: testabile senza widget.
class ScanSession extends ChangeNotifier {
  ScanSession({
    required this._inventory,
    required this._prices,
    required this._settings,
    this._mode = ScanMode.single,
  });

  final InventoryRepository _inventory;
  final PriceService _prices;
  final SettingsStore _settings;

  ScanMode _mode;
  ScanResult? _pending;
  final List<ScannedEntry> _queue = [];
  final List<ScannedEntry> _lot = [];
  CardPrint? _lastAdded;
  bool _lastUnrecognized = false;
  Future<void> _work = Future.value();
  bool _disposed = false;

  ScanMode get mode => _mode;

  /// Singola: carta in attesa di Conferma/Correggi.
  ScanResult? get pending => _pending;

  /// Raffica: carte aggiunte come `pendingConfirm` (in ordine di scansione).
  List<ScannedEntry> get queue => List.unmodifiable(_queue);

  /// Lotto: carte aggiunte come `bulk`.
  List<ScannedEntry> get lot => List.unmodifiable(_lot);

  Money get queueTotal => _sum(_queue);
  Money get lotTotal => _sum(_lot);

  /// Id distinti delle righe in coda, per `AppRoutes.confirm(itemIds:)`.
  List<int> get queueItemIds => [
    for (final id in {for (final e in _queue) e.itemId}) id,
  ];

  /// Ultima carta salvata (Conferma in Singola), per il messaggio di stato.
  CardPrint? get lastAdded => _lastAdded;

  /// L'ultima lettura non ha trovato nessuna stampa.
  bool get lastUnrecognized => _lastUnrecognized;

  static Money _sum(List<ScannedEntry> entries) =>
      Money.sum(entries.map((e) => e.price ?? Money.zero));

  void setMode(ScanMode mode) {
    if (mode == _mode) return;
    _mode = mode;
    _pending = null;
    _lastUnrecognized = false;
    _notify();
  }

  /// Gestisce una carta del recognizer. Le chiamate sono serializzate
  /// (l'ordine della coda segue quello delle scansioni). Un errore
  /// dell'inventario su una carta non blocca le successive: la carta viene
  /// persa e segnalata come non riconosciuta.
  Future<void> onRecognized(RecognizedCard card) => _work = _work
      .then((_) => _handle(card))
      .catchError((Object e, StackTrace st) {
        debugPrint('ScanSession: carta non salvata ($e)\n$st');
        _lastUnrecognized = true;
        _notify();
      });

  Future<void> _handle(RecognizedCard card) async {
    if (_disposed) return;
    final best = card.best;
    if (best == null) {
      if (_mode == ScanMode.single && _pending != null) return;
      _lastUnrecognized = true;
      _notify();
      return;
    }
    _lastUnrecognized = false;
    final language = card.reading.language ?? best.lang;
    final foil = card.reading.foilHint && best.hasFoil;
    switch (_mode) {
      case ScanMode.single:
        if (_pending != null) return;
        final price = await _price(best, foil);
        if (_mode != ScanMode.single || _pending != null) return;
        _pending = ScanResult(
          recognition: card,
          cardPrint: best,
          language: language,
          foil: foil,
          price: price,
        );
        _lastAdded = null;
      case ScanMode.burst:
        final item = await _add(
          best,
          language,
          foil,
          ItemStatus.pendingConfirm,
        );
        _queue.add(
          ScannedEntry(
            itemId: item.id,
            cardPrint: best,
            price: await _price(best, foil),
          ),
        );
      case ScanMode.lot:
        final item = await _add(best, language, foil, ItemStatus.bulk);
        _lot.add(
          ScannedEntry(
            itemId: item.id,
            cardPrint: best,
            price: await _price(best, foil),
          ),
        );
    }
    _notify();
  }

  /// Singola → Conferma: riga `toSell` con condizione stimata.
  Future<InventoryItem?> confirmPending() async {
    final p = _pending;
    if (p == null) return null;
    _pending = null;
    final InventoryItem item;
    try {
      item = await _add(p.cardPrint, p.language, p.foil, ItemStatus.toSell);
    } on Object {
      _restorePending(p);
      rethrow;
    }
    _lastAdded = p.cardPrint;
    _notify();
    return item;
  }

  /// Dopo un errore dell'inventario il risultato torna nel bottom sheet
  /// (la carta resta bloccata dallo stabilizzatore: senza questo andrebbe
  /// tolta e rimessa per riprovare).
  void _restorePending(ScanResult p) {
    if (_disposed || _mode != ScanMode.single || _pending != null) return;
    _pending = p;
    _notify();
  }

  /// Singola → Correggi: riga `pendingConfirm` da aprire in Conferma carta.
  Future<int?> fixPending() async {
    final p = _pending;
    if (p == null) return null;
    _pending = null;
    final InventoryItem item;
    try {
      item = await _add(
        p.cardPrint,
        p.language,
        p.foil,
        ItemStatus.pendingConfirm,
      );
    } on Object {
      _restorePending(p);
      rethrow;
    }
    _notify();
    return item.id;
  }

  /// Singola: scarta il risultato senza salvarlo.
  void dismissPending() {
    if (_pending == null) return;
    _pending = null;
    _notify();
  }

  /// Dopo "Rivedi N carte": toglie dalla coda le righe già confermate
  /// (non più `pendingConfirm`) o eliminate.
  Future<void> refreshQueue() async {
    final keep = <ScannedEntry>[];
    for (final e in _queue) {
      final item = await _inventory.getItem(e.itemId);
      if (item != null && item.status == ItemStatus.pendingConfirm) {
        keep.add(e);
      }
    }
    _queue
      ..clear()
      ..addAll(keep);
    _notify();
  }

  Future<InventoryItem> _add(
    CardPrint print,
    CardLanguage language,
    bool foil,
    ItemStatus status,
  ) async => _inventory.addItem(
    InventoryItemDraft(
      cardPrint: print,
      language: language,
      foil: foil,
      condition: Condition.defaultScanned,
      locationId: await defaultLocationId(_settings),
      status: status,
    ),
  );

  Future<Money?> _price(CardPrint print, bool foil) async {
    try {
      final s = await _prices.snapshot(
        print,
        foil: foil,
        condition: Condition.defaultScanned,
      );
      return s.trend ?? s.reference;
    } on Object {
      return print.scryfallPrice(foil: foil);
    }
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

/// Posizione di default per le nuove carte (`SettingsKeys.defaultLocationId`).
Future<int?> defaultLocationId(SettingsStore settings) async {
  try {
    return int.tryParse(
      await settings.getString(SettingsKeys.defaultLocationId) ?? '',
    );
  } on Object {
    return null;
  }
}
