import 'package:flutter/foundation.dart';

import '../../../core/contracts/contracts.dart';
import '../../../core/domain/domain.dart';
import 'scanner_options.dart';

/// Carta aggiunta all'inventario in questa sessione dello scanner.
@immutable
class ScannedEntry {
  const ScannedEntry({
    required this.id,
    required this.itemId,
    required this.cardPrint,
    required this.status,
    this.price,
  });

  /// Progressivo nella sessione (due copie della stessa carta finiscono
  /// nella stessa riga [itemId] ma sono due voci).
  final int id;
  final int itemId;
  final CardPrint cardPrint;

  /// `pendingConfirm` (con la conferma) o la destinazione (`toSell`/`bulk`).
  final ItemStatus status;

  /// Trend (NM), quando arriva.
  final Money? price;

  ScannedEntry withPrice(Money? price) => ScannedEntry(
    id: id,
    itemId: itemId,
    cardPrint: cardPrint,
    status: status,
    price: price,
  );
}

/// Stato di una sessione dello scanner (una apertura della schermata),
/// secondo i flussi di docs/ARCHITECTURE.md §4.2. Una sola modalità: le
/// carte riconosciute (anche più insieme) vengono aggiunte una per evento,
/// secondo le [options] rapide:
///
/// - **Conferma le carte** on: `addItem(pendingConfirm)`; la [queue] (con
///   totale) si rivede in Conferma carta ("1 di N", [queueItemIds]);
/// - off: `addItem` con la destinazione (`toSell` o `bulk`) senza conferma;
///   [added] fa da contatore e totale.
///
/// Ogni carta aggiunta diventa il [feedback] (breve, con Annulla: [undo]
/// toglie quella copia). Le opzioni si leggono dalle impostazioni
/// all'avvio e si salvano a ogni cambio ([ScannerOptionsStore]).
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
  }) : _store = ScannerOptionsStore(_settings) {
    _ready = _store.load().then((loaded) {
      // Un cambio fatto dall'utente prima della lettura vince.
      if (!_optionsChanged) {
        _options = loaded;
        _notify();
      }
    });
  }

  final InventoryRepository _inventory;
  final PriceService _prices;
  final SettingsStore _settings;
  final ScannerOptionsStore _store;

  late final Future<void> _ready;
  ScannerOptions _options = ScannerOptions.defaults;
  bool _optionsChanged = false;

  final List<ScannedEntry> _queue = [];
  final List<ScannedEntry> _added = [];
  ScannedEntry? _feedback;
  int _nextEntryId = 0;

  /// Voci con un Annulla in corso.
  final Set<int> _undoing = {};
  bool _lastUnrecognized = false;
  Future<void> _work = Future.value();
  bool _disposed = false;

  /// Opzioni lette dalle impostazioni (le carte riconosciute prima
  /// aspettano).
  Future<void> get ready => _ready;

  ScannerOptions get options => _options;

  /// Carte da confermare (`pendingConfirm`), in ordine di scansione.
  List<ScannedEntry> get queue => List.unmodifiable(_queue);

  /// Carte aggiunte senza conferma, in ordine di scansione.
  List<ScannedEntry> get added => List.unmodifiable(_added);

  Money get queueTotal => _sum(_queue);
  Money get addedTotal => _sum(_added);

  /// Id distinti delle righe in coda, per `AppRoutes.confirm(itemIds:)`.
  List<int> get queueItemIds => [
    for (final id in {for (final e in _queue) e.itemId}) id,
  ];

  /// Ultima carta aggiunta (messaggio breve con Annulla), `null` dopo
  /// [dismissFeedback] o [undo].
  ScannedEntry? get feedback => _feedback;

  /// L'ultima carta (con una prova forte di essere una carta) non ha
  /// trovato nessuna stampa.
  bool get lastUnrecognized => _lastUnrecognized;

  static Money _sum(List<ScannedEntry> entries) =>
      Money.sum(entries.map((e) => e.price ?? Money.zero));

  /// Cambia le opzioni rapide e le salva (un errore delle impostazioni non
  /// blocca lo scanner: l'opzione vale comunque per questa sessione).
  Future<void> setOptions(ScannerOptions options) async {
    _optionsChanged = true;
    if (options == _options) return;
    _options = options;
    _notify();
    try {
      await _store.save(options);
    } on Object catch (e) {
      debugPrint('ScanSession: opzioni non salvate ($e)');
    }
  }

  Future<void> setConfirmCards({required bool confirm}) =>
      setOptions(_options.copyWith(confirmCards: confirm));

  Future<void> setDestination(ScanDestination destination) =>
      setOptions(_options.copyWith(destination: destination));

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
    await _ready;
    if (_disposed) return none;
    final best = card.best;
    if (best == null) {
      _lastUnrecognized = true;
      _notify();
      return none;
    }
    final language = card.reading.language ?? best.lang;
    final foil = card.reading.foilHint && best.hasFoil;
    final status = _options.confirmCards
        ? ItemStatus.pendingConfirm
        : _options.destination.status;
    final item = await _inventory.addItem(
      InventoryItemDraft(
        cardPrint: best,
        language: language,
        foil: foil,
        condition: Condition.defaultScanned,
        locationId: await defaultLocationId(_settings),
        status: status,
      ),
    );
    _lastUnrecognized = false;
    final list = status == ItemStatus.pendingConfirm ? _queue : _added;
    final entry = ScannedEntry(
      id: _nextEntryId++,
      itemId: item.id,
      cardPrint: best,
      status: status,
    );
    list.add(entry);
    _feedback = entry;
    _notify();
    return (_price(list, entry, foil),);
  }

  /// Completa la riga con il prezzo quando arriva.
  Future<void> _price(
    List<ScannedEntry> list,
    ScannedEntry entry,
    bool foil,
  ) async {
    Money? price;
    try {
      final s = await _prices.snapshot(
        entry.cardPrint,
        foil: foil,
        condition: Condition.defaultScanned,
      );
      price = s.trend ?? s.reference;
    } on Object {
      price = entry.cardPrint.scryfallPrice(foil: foil);
    }
    _setPrice(list, entry, price);
  }

  void _setPrice(List<ScannedEntry> list, ScannedEntry entry, Money? price) {
    final i = list.indexWhere((e) => e.id == entry.id);
    if (i < 0) return;
    final priced = entry.withPrice(price);
    list[i] = priced;
    if (_feedback?.id == entry.id) _feedback = priced;
    _notify();
  }

  /// Annulla l'aggiunta di [entry]: toglie quella copia dall'inventario
  /// (`adjustQuantity(-1)`: la riga sparisce se era l'unica, una riga
  /// identica già presente perde solo la copia aggiunta).
  ///
  /// Una volta sola per voce (doppio tocco su Annulla) e solo per le voci
  /// ancora della sessione: una carta già confermata (uscita dalla coda)
  /// non si tocca. Se l'inventario dà errore la voce resta.
  Future<void> undo(ScannedEntry entry) async {
    final present =
        _queue.any((e) => e.id == entry.id) ||
        _added.any((e) => e.id == entry.id);
    if (!present || !_undoing.add(entry.id)) return;
    try {
      await _inventory.adjustQuantity(entry.itemId, -1);
    } finally {
      _undoing.remove(entry.id);
    }
    _queue.removeWhere((e) => e.id == entry.id);
    _added.removeWhere((e) => e.id == entry.id);
    if (_feedback?.id == entry.id) _feedback = null;
    _notify();
  }

  /// Nasconde il messaggio breve di [entry] (se è ancora quello mostrato).
  void dismissFeedback(ScannedEntry entry) {
    if (_feedback?.id != entry.id) return;
    _feedback = null;
    _notify();
  }

  /// Dopo Conferma carta: toglie dalla coda le righe già confermate (non
  /// più `pendingConfirm`) o eliminate.
  ///
  /// Le carte aggiunte alla coda mentre controlla (la fotocamera è già
  /// ripartita) restano.
  Future<void> refreshQueue() async {
    final gone = <int>{};
    for (final e in [..._queue]) {
      final item = await _inventory.getItem(e.itemId);
      if (item == null || item.status != ItemStatus.pendingConfirm) {
        gone.add(e.id);
      }
    }
    _queue.removeWhere((e) => gone.contains(e.id));
    final feedback = _feedback;
    if (feedback != null &&
        feedback.status == ItemStatus.pendingConfirm &&
        !_queue.any((e) => e.id == feedback.id)) {
      _feedback = null;
    }
    _notify();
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
