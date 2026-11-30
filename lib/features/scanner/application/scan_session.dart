import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../core/contracts/contracts.dart';
import '../../../core/domain/domain.dart';
import '../../inventory/application/inventory_quick_actions.dart';

/// Copia aggiunta all'inventario in questa sessione dello scanner.
@immutable
class ScannedEntry {
  const ScannedEntry({
    required this.id,
    required this.itemId,
    required this.cardPrint,
    this.price,
  });

  /// Progressivo nella sessione (due copie della stessa carta finiscono
  /// nella stessa riga [itemId] ma sono due voci).
  final int id;

  /// Riga dell'inventario che contiene la copia (cambia se la riga viene
  /// assorbita da un'altra o rimessa dopo un Annulla).
  final int itemId;
  final CardPrint cardPrint;

  /// Trend (NM), quando arriva.
  final Money? price;

  ScannedEntry copyWith({int? itemId, Money? price}) => ScannedEntry(
    id: id,
    itemId: itemId ?? this.itemId,
    cardPrint: cardPrint,
    price: price ?? this.price,
  );
}

/// Una riga della lista "Carte scansionate": la riga dell'inventario,
/// aggiornata dal vivo (stato, quantità), e le copie di questa sessione.
@immutable
class ScannedRow {
  const ScannedRow({required this.item, required this.copies, this.unitPrice});

  final InventoryItem item;

  /// Copie scansionate in questa sessione ancora nella riga (la riga può
  /// contenerne altre, già presenti prima).
  final int copies;

  /// Trend (NM) della carta, quando arriva.
  final Money? unitPrice;

  bool get pending => item.status == ItemStatus.pendingConfirm;
}

/// Copie tolte dalla lista con lo swipe a sinistra, per l'Annulla: la
/// riga intera ([removal], se conteneva solo copie di questa sessione)
/// oppure solo le copie della sessione ([part]).
class ScanRemoval {
  ScanRemoval._(this.entries, {this.removal, this.part});

  final QuickRemoval? removal;

  /// Le copie della sessione tolte da una riga che ne aveva altre.
  final InventoryItemDraft? part;
  final List<ScannedEntry> entries;

  /// Copie rimosse.
  int get copies => part?.quantity ?? removal?.copies ?? 0;

  bool _restored = false;
}

/// Stato di una sessione dello scanner (una apertura della schermata),
/// secondo i flussi di docs/ARCHITECTURE.md §4.2. Una sola modalità e
/// nessuna opzione: ogni carta riconosciuta (anche più insieme) entra
/// nell'inventario **"Da confermare"** (`addItem(pendingConfirm)`, una per
/// evento) e diventa il [feedback] (breve, con Annulla: [undo] toglie
/// quella copia).
///
/// Le carte della sessione ([rows], [count], [total]) seguono l'inventario
/// dal vivo (`watchItem` per riga): una riga confermata cambia stato, una
/// rimossa sparisce, una assorbita da un'altra riga della sessione (merge)
/// passa a quella. Dalla lista si conferma ([confirm], [confirmAll]: solo
/// le righe ancora da confermare, con lo stato della conferma rapida
/// scelto dall'interfaccia) o si rimuove ([remove]), con Annulla.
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
    required this._actions,
  }) {
    unawaited(removeLegacySettings(_settings));
  }

  final InventoryRepository _inventory;
  final PriceService _prices;
  final SettingsStore _settings;
  final InventoryQuickActions _actions;

  /// Chiavi delle vecchie opzioni dello scanner (modalità Singola/Raffica/
  /// Lotto, poi "Conferma le carte" e destinazione), non più usate.
  static const legacySettingsKeys = [
    'scanner.mode',
    'scanner.confirmCards',
    'scanner.destination',
  ];

  /// Cancella le [legacySettingsKeys] rimaste (migrazione innocua: senza
  /// opzioni non servono; un errore delle impostazioni viene ignorato).
  static Future<void> removeLegacySettings(SettingsStore settings) async {
    for (final key in legacySettingsKeys) {
      try {
        if (await settings.getString(key) != null) {
          await settings.setString(key, null);
        }
      } on Object catch (e) {
        debugPrint('ScanSession: impostazione $key non rimossa ($e)');
      }
    }
  }

  final List<ScannedEntry> _entries = [];

  /// Ultimo stato noto delle righe della sessione.
  final Map<int, InventoryItem> _live = {};
  final Map<int, StreamSubscription<InventoryItem?>> _watching = {};
  ScannedEntry? _feedback;
  int _nextEntryId = 0;

  /// Voci con un Annulla in corso.
  final Set<int> _undoing = {};
  bool _lastUnrecognized = false;
  Future<void> _work = Future.value();
  bool _disposed = false;

  /// Copie scansionate ancora nell'inventario, in ordine di scansione.
  List<ScannedEntry> get entries => List.unmodifiable(_entries);

  /// Righe della sessione, in ordine di scansione (prima copia).
  List<ScannedRow> get rows {
    final copies = <int, int>{};
    final prices = <int, Money>{};
    for (final e in _entries) {
      copies[e.itemId] = (copies[e.itemId] ?? 0) + 1;
      final price = e.price;
      if (price != null) prices.putIfAbsent(e.itemId, () => price);
    }
    return [
      for (final MapEntry(key: id, value: n) in copies.entries)
        if (_live[id] case final item?)
          ScannedRow(
            item: item,
            copies: n < item.quantity ? n : item.quantity,
            unitPrice: prices[id],
          ),
    ];
  }

  /// Copie scansionate ancora nell'inventario ("Carte scansionate (N)").
  int get count => rows.fold(0, (s, r) => s + r.copies);

  /// Copie ancora da confermare.
  int get pendingCount =>
      rows.where((r) => r.pending).fold(0, (s, r) => s + r.copies);

  /// Totale (trend) delle copie scansionate.
  Money get total => Money.sum([
    for (final r in rows)
      if (r.unitPrice case final p?) p * r.copies,
  ]);

  /// Id delle righe, per `AppRoutes.confirm(itemIds:)` ("1 di N").
  List<int> get itemIds => [for (final r in rows) r.item.id];

  /// Id delle righe ancora da confermare.
  List<int> get pendingItemIds => [
    for (final r in rows)
      if (r.pending) r.item.id,
  ];

  /// Ultima carta aggiunta (messaggio breve con Annulla), `null` dopo
  /// [dismissFeedback] o [undo].
  ScannedEntry? get feedback => _feedback;

  /// L'ultima carta (con una prova forte di essere una carta) non ha
  /// trovato nessuna stampa.
  bool get lastUnrecognized => _lastUnrecognized;

  /// Gestisce una carta del recognizer. Le scritture sono serializzate
  /// (l'ordine segue quello delle scansioni); il prezzo si cerca dopo, in
  /// parallelo, e il future restituito finisce quando anche il prezzo è
  /// arrivato. Un errore dell'inventario su una carta non blocca le
  /// successive: la carta viene persa e segnalata come non riconosciuta.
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
      _lastUnrecognized = true;
      _notify();
      return none;
    }
    final language = card.reading.language ?? best.lang;
    final foil = card.reading.foilHint && best.hasFoil;
    final item = await _inventory.addItem(
      InventoryItemDraft(
        cardPrint: best,
        language: language,
        foil: foil,
        condition: Condition.defaultScanned,
        locationId: await defaultLocationId(_settings),
        status: ItemStatus.pendingConfirm,
      ),
    );
    if (_disposed) return none;
    _lastUnrecognized = false;
    final entry = ScannedEntry(
      id: _nextEntryId++,
      itemId: item.id,
      cardPrint: best,
    );
    _entries.add(entry);
    _track(item);
    _feedback = entry;
    _notify();
    return (_price(entry, foil),);
  }

  /// Completa la voce con il prezzo quando arriva.
  Future<void> _price(ScannedEntry entry, bool foil) async {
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
    final i = _entries.indexWhere((e) => e.id == entry.id);
    if (i < 0 || price == null) return;
    final priced = _entries[i].copyWith(price: price);
    _entries[i] = priced;
    if (_feedback?.id == entry.id) _feedback = priced;
    _notify();
  }

  // ------------------------------------------------------------ Dal vivo

  /// Segue la riga [item] nell'inventario.
  void _track(InventoryItem item) {
    _live[item.id] = item;
    if (_watching.containsKey(item.id) || _disposed) return;
    _watching[item.id] = _inventory
        .watchItem(item.id)
        .listen(
          (current) => unawaited(_onItem(item.id, current)),
          onError: (Object e) => debugPrint('ScanSession: riga $e'),
        );
  }

  Future<void> _onItem(int id, InventoryItem? current) async {
    if (_disposed) return;
    if (current != null) {
      _live[id] = current;
      _notify();
      return;
    }
    if (!_watching.containsKey(id)) return;
    await _forget(id);
  }

  /// La riga [id] non c'è più: se un'altra riga della sessione ha la sua
  /// stessa chiave di merge l'ha assorbita (es. "Conferma tutte" porta una
  /// copia da confermare su una già confermata identica) e le copie passano
  /// a quella; altrimenti escono dalla sessione.
  Future<void> _forget(int id) async {
    final last = _live.remove(id);
    unawaited(_watching.remove(id)?.cancel());
    int? survivor;
    if (last != null && _entries.any((e) => e.itemId == id)) {
      for (final other in [..._live.keys]) {
        final fresh = await _inventory.getItem(other);
        if (fresh != null && fresh.mergeKey == last.mergeKey) {
          survivor = other;
          _live[other] = fresh;
          break;
        }
      }
    }
    if (_disposed) return;
    _moveEntries(id, survivor);
    _notify();
  }

  /// Sposta le voci della riga [from] su [to] (`null`: le toglie); con
  /// [only] solo quelle voci.
  void _moveEntries(int from, int? to, {Set<int>? only}) {
    for (var i = _entries.length - 1; i >= 0; i--) {
      final e = _entries[i];
      if (e.itemId != from || (only != null && !only.contains(e.id))) {
        continue;
      }
      if (to == null) {
        _entries.removeAt(i);
        if (_feedback?.id == e.id) _feedback = null;
      } else {
        _entries[i] = e.copyWith(itemId: to);
        if (_feedback?.id == e.id) _feedback = _entries[i];
      }
    }
  }

  /// Rilegge le righe della sessione (ritorno da Conferma carta: lo stream
  /// basta, questo è il controllo esplicito).
  Future<void> refresh() async {
    for (final id in [..._live.keys]) {
      final item = await _inventory.getItem(id);
      if (item == null) {
        if (_live.containsKey(id)) await _forget(id);
      } else {
        _live[id] = item;
      }
    }
    _notify();
  }

  // --------------------------------------------------------------- Azioni

  /// Annulla l'aggiunta di [entry]: toglie quella copia dall'inventario
  /// (`adjustQuantity(-1)`: la riga sparisce se era l'unica, una riga
  /// identica già presente perde solo la copia aggiunta).
  ///
  /// Una volta sola per voce (doppio tocco su Annulla) e solo finché la
  /// riga è ancora da confermare: una carta già confermata non si tocca.
  /// Se l'inventario dà errore la voce resta.
  Future<void> undo(ScannedEntry entry) async {
    final current = _entries.where((e) => e.id == entry.id).firstOrNull;
    if (current == null) return;
    final item = _live[current.itemId];
    if (item == null || item.status != ItemStatus.pendingConfirm) {
      dismissFeedback(entry);
      return;
    }
    if (!_undoing.add(entry.id)) return;
    try {
      await _inventory.adjustQuantity(current.itemId, -1);
    } finally {
      _undoing.remove(entry.id);
    }
    _entries.removeWhere((e) => e.id == entry.id);
    if (_feedback?.id == entry.id) _feedback = null;
    _notify();
  }

  /// Nasconde il messaggio breve di [entry] (se è ancora quello mostrato).
  void dismissFeedback(ScannedEntry entry) {
    if (_feedback?.id != entry.id) return;
    _feedback = null;
    _notify();
  }

  /// Conferma rapida delle righe [itemIds] ancora da confermare con
  /// [status] (`toSell`/`toKeep`).
  Future<QuickStatusResult> confirm(
    Iterable<int> itemIds,
    ItemStatus status,
  ) async {
    final ids = {...itemIds};
    // Le copie della sessione in ogni riga prima della conferma: con
    // l'Annulla tornano indietro solo quelle (una riga della sessione già
    // confermata e assorbita dal merge tiene le sue).
    final owned = {
      for (final id in ids)
        id: {
          for (final e in _entries)
            if (e.itemId == id) e.id,
        },
    };
    final result = await _actions.setStatus(ids, status, onlyPending: true);
    _confirmedEntries[result] = owned;
    await refresh();
    return result;
  }

  /// Copie della sessione per riga al momento di ogni conferma rapida.
  final _confirmedEntries = Expando<Map<int, Set<int>>>('confirmedEntries');

  /// "Conferma tutte": tutte le righe della sessione ancora da confermare.
  Future<QuickStatusResult> confirmAll(ItemStatus status) =>
      confirm(pendingItemIds, status);

  /// Annulla una conferma rapida (le copie tornano da confermare; se una
  /// riga aveva assorbito altre copie, le copie confermate della sessione
  /// seguono la riga in cui tornano, quelle assorbite restano).
  Future<void> undoConfirm(QuickStatusResult result) async {
    final owned = _confirmedEntries[result];
    final moved = await _actions.undoStatus(result);
    for (final MapEntry(key: from, value: to) in moved.entries) {
      final item = await _inventory.getItem(to);
      if (item != null) _track(item);
      _moveEntries(from, to, only: owned?[from]);
    }
    await refresh();
  }

  /// Swipe a sinistra: toglie dall'inventario le copie di questa sessione
  /// nella riga [itemId] e le toglie dalla lista. Le altre copie della riga
  /// (già presenti prima, o di una riga identica in cui una conferma le ha
  /// portate) restano: la lista riguarda solo le carte scansionate. `null`
  /// se la riga non c'era più.
  Future<ScanRemoval?> remove(int itemId) async {
    final taken = [
      for (final e in _entries)
        if (e.itemId == itemId) e,
    ];
    // La rimozione è nostra: lo stream della riga non deve trattarla come
    // una riga sparita (toglierebbe le voci prima di poterle ridare con
    // l'Annulla).
    unawaited(_watching.remove(itemId)?.cancel());
    final ScanRemoval removal;
    try {
      final item = await _inventory.getItem(itemId);
      if (item == null || taken.isEmpty) {
        await _retrack(itemId);
        return null;
      }
      if (taken.length < item.quantity) {
        await _inventory.adjustQuantity(itemId, -taken.length);
        removal = ScanRemoval._(
          taken,
          part: InventoryQuickActions.draftOf(item)
              .copyWith(quantity: taken.length),
        );
        // La riga resta, ma senza copie della sessione esce dalla lista.
        _live.remove(itemId);
        _moveEntries(itemId, null);
        _notify();
        return removal;
      }
      final whole = await _actions.remove([itemId]);
      if (whole.isEmpty) {
        await _retrack(itemId);
        return null;
      }
      removal = ScanRemoval._(taken, removal: whole);
    } on Object {
      await _retrack(itemId);
      rethrow;
    }
    _live.remove(itemId);
    _moveEntries(itemId, null);
    _notify();
    return removal;
  }

  /// Dopo una rimozione non riuscita: torna a seguire la riga, o la toglie
  /// se non c'è più.
  Future<void> _retrack(int itemId) async {
    final item = await _inventory.getItem(itemId);
    if (_disposed) return;
    if (item == null) {
      _live.remove(itemId);
      _moveEntries(itemId, null);
    } else {
      _track(item);
    }
    _notify();
  }

  /// Annulla di [remove] (una volta sola): le copie tornano nella riga da
  /// cui erano uscite, o la riga torna (nuovo id) se era stata tolta.
  Future<void> undoRemove(ScanRemoval removal) async {
    if (removal._restored) return;
    removal._restored = true;
    final InventoryItem item;
    if (removal.part case final part?) {
      item = await _inventory.addItem(part);
    } else {
      final restored = await _actions.restore(removal.removal!);
      if (restored.isEmpty) return;
      item = restored.single;
    }
    if (_disposed) return;
    _entries
      ..addAll([for (final e in removal.entries) e.copyWith(itemId: item.id)])
      ..sort((a, b) => a.id.compareTo(b.id));
    _track(item);
    _notify();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    for (final s in _watching.values) {
      unawaited(s.cancel());
    }
    _watching.clear();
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
