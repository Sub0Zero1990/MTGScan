import 'package:collection/collection.dart';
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
/// - **Singola**: la carta riconosciuta resta in [pending] finché l'utente
///   non fa Conferma (`addItem` `toSell`, condizione stimata) o Correggi
///   (`addItem` `pendingConfirm` → Conferma carta). Le carte riconosciute
///   mentre c'è un risultato in attesa (più carte inquadrate insieme) si
///   aggiungono al gruppo [pendingGroup]: con 2 o più carte "Rivedi N
///   carte" le salva tutte `pendingConfirm` e apre Conferma carta "1 di N"
///   ([reviewPendingGroup]).
/// - **Raffica**: ogni carta → `addItem(pendingConfirm)`; la coda e il
///   totale sono le righe aggiunte in questa sessione.
/// - **Lotto**: ogni carta → `addItem(bulk)` senza conferma; contatore e
///   totale locali.
///
/// Le scritture nell'inventario sono in ordine di scansione; il prezzo
/// arriva dopo e non ritarda la carta successiva.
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
  final List<ScanResult> _pending = [];

  /// Id già salvati da un "Rivedi N carte" interrotto da un errore.
  List<int> _groupSaved = const [];
  final List<ScannedEntry> _queue = [];
  final List<ScannedEntry> _lot = [];
  CardPrint? _lastAdded;
  bool _lastUnrecognized = false;
  Future<void> _work = Future.value();
  bool _disposed = false;

  ScanMode get mode => _mode;

  /// Singola: (prima) carta in attesa di Conferma/Correggi.
  ScanResult? get pending => _pending.firstOrNull;

  /// Singola: carte riconosciute insieme, in attesa (in ordine di
  /// scansione).
  List<ScanResult> get pendingGroup => List.unmodifiable(_pending);

  /// Raffica: carte aggiunte come `pendingConfirm` (in ordine di scansione).
  List<ScannedEntry> get queue => List.unmodifiable(_queue);

  /// Lotto: carte aggiunte come `bulk`.
  List<ScannedEntry> get lot => List.unmodifiable(_lot);

  Money get queueTotal => _sum(_queue);
  Money get lotTotal => _sum(_lot);

  /// Singola: totale delle carte in attesa.
  Money get pendingTotal =>
      Money.sum(_pending.map((p) => p.price ?? Money.zero));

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
    _pending.clear();
    _lastUnrecognized = false;
    _notify();
  }

  /// Gestisce una carta del recognizer. Le scritture sono serializzate
  /// (l'ordine della coda segue quello delle scansioni); il prezzo si
  /// cerca dopo, in parallelo, e il future restituito finisce quando anche
  /// il prezzo è arrivato. Un errore dell'inventario su una carta non
  /// blocca le successive: la carta viene persa e segnalata come non
  /// riconosciuta.
  Future<void> onRecognized(RecognizedCard card) {
    final step = _work.then((_) => _handle(card));
    _work = step.then<void>(
      (_) {},
      onError: (Object e, StackTrace st) {
        debugPrint('ScanSession: carta non salvata ($e)\n$st');
        _lastUnrecognized = true;
        _notify();
      },
    );
    return step.then<void>((pricing) => pricing.$1, onError: (Object _) {});
  }

  /// Restituisce la ricerca del prezzo (già avviata), in un record perché
  /// non venga attesa dalla coda delle scritture.
  Future<(Future<void>,)> _handle(RecognizedCard card) async {
    final none = (Future<void>.value(),);
    if (_disposed) return none;
    final best = card.best;
    if (best == null) {
      if (_mode == ScanMode.single && _pending.isNotEmpty) return none;
      _lastUnrecognized = true;
      _notify();
      return none;
    }
    _lastUnrecognized = false;
    final language = card.reading.language ?? best.lang;
    final foil = card.reading.foilHint && best.hasFoil;
    final Future<void> pricing;
    switch (_mode) {
      case ScanMode.single:
        final result = ScanResult(
          recognition: card,
          cardPrint: best,
          language: language,
          foil: foil,
        );
        _pending.add(result);
        _lastAdded = null;
        pricing = _price(best, foil).then((price) {
          final i = _pending.indexWhere((p) => identical(p, result));
          if (i < 0) return;
          _pending[i] = ScanResult(
            recognition: card,
            cardPrint: best,
            language: language,
            foil: foil,
            price: price,
          );
          _notify();
        });
      case ScanMode.burst:
        final item = await _add(
          best,
          language,
          foil,
          ItemStatus.pendingConfirm,
        );
        pricing = _addEntry(_queue, item.id, best, foil);
      case ScanMode.lot:
        final item = await _add(best, language, foil, ItemStatus.bulk);
        pricing = _addEntry(_lot, item.id, best, foil);
    }
    _notify();
    return (pricing,);
  }

  /// Aggiunge la riga subito (senza prezzo) e restituisce la ricerca del
  /// prezzo, che la completa quando arriva.
  Future<void> _addEntry(
    List<ScannedEntry> list,
    int itemId,
    CardPrint print,
    bool foil,
  ) {
    final entry = ScannedEntry(itemId: itemId, cardPrint: print);
    list.add(entry);
    return _price(print, foil).then((price) {
      final i = list.indexWhere((e) => identical(e, entry));
      if (i < 0) return;
      list[i] = ScannedEntry(itemId: itemId, cardPrint: print, price: price);
      _notify();
    });
  }

  /// Singola → Conferma: riga `toSell` con condizione stimata (prima carta
  /// in attesa).
  Future<InventoryItem?> confirmPending() async {
    final p = pending;
    if (p == null) return null;
    _pending.remove(p);
    final InventoryItem item;
    try {
      item = await _add(p.cardPrint, p.language, p.foil, ItemStatus.toSell);
    } on Object {
      _restorePending([p]);
      rethrow;
    }
    _lastAdded = p.cardPrint;
    _notify();
    return item;
  }

  /// Dopo un errore dell'inventario il risultato torna nel bottom sheet
  /// (la carta resta bloccata dallo stabilizzatore: senza questo andrebbe
  /// tolta e rimessa per riprovare).
  void _restorePending(List<ScanResult> results) {
    if (_disposed || _mode != ScanMode.single) return;
    _pending.insertAll(0, results);
    _notify();
  }

  /// Singola → Correggi: riga `pendingConfirm` da aprire in Conferma carta.
  Future<int?> fixPending() async {
    final p = pending;
    if (p == null) return null;
    _pending.remove(p);
    final InventoryItem item;
    try {
      item = await _add(
        p.cardPrint,
        p.language,
        p.foil,
        ItemStatus.pendingConfirm,
      );
    } on Object {
      _restorePending([p]);
      rethrow;
    }
    _notify();
    return item.id;
  }

  /// Singola, più carte riconosciute insieme → "Rivedi N carte": tutte
  /// `pendingConfirm`, gli id (in ordine di scansione) per Conferma carta
  /// "1 di N". Se una scrittura fallisce, le carte non ancora salvate
  /// tornano in attesa.
  Future<List<int>> reviewPendingGroup() async {
    final group = [..._pending];
    if (group.isEmpty) return const [];
    _pending.clear();
    _notify();
    // Le carte già salvate da un tentativo fallito restano nel gruppo da
    // rivedere (sono già `pendingConfirm` nell'inventario).
    final ids = [..._groupSaved];
    _groupSaved = const [];
    for (var i = 0; i < group.length; i++) {
      final p = group[i];
      try {
        final item = await _add(
          p.cardPrint,
          p.language,
          p.foil,
          ItemStatus.pendingConfirm,
        );
        ids.add(item.id);
      } on Object {
        _groupSaved = ids;
        _restorePending(group.sublist(i));
        rethrow;
      }
    }
    return [
      for (final id in {...ids}) id,
    ];
  }

  /// Singola: scarta i risultati in attesa senza salvarli.
  void dismissPending() {
    _groupSaved = const [];
    if (_pending.isEmpty) return;
    _pending.clear();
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
