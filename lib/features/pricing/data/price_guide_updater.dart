import 'dart:async';

import '../../../core/db/app_database.dart';
import '../application/refresh_policy.dart';
import 'cardmarket_price_guide_client.dart';
import 'price_guide_entry.dart';
import 'price_guide_parser.dart';
import 'pricing_dao.dart';
import 'pricing_settings.dart';

/// Esito di [PriceGuideUpdater.refresh].
enum PriceGuideRefreshOutcome {
  /// Non era il momento (politica di aggiornamento).
  skipped,

  /// File invariato (HTTP 304 sull'`ETag`).
  notModified,

  /// Price guide scaricato e importato.
  updated,

  /// Aggiornamento automatico rimandato: la rete attuale non lo consente
  /// (rete mobile senza il permesso dell'utente, oppure nessuna rete).
  deferred,
}

/// Scarica il price guide Cardmarket e lo importa in
/// `cardmarket_price_guide` in streaming, a blocchi, senza tenere il file in
/// memoria. Solo i singoli Magic (`idCategory` 1) con almeno un prezzo.
/// Le righe dei prodotti spariti dal file vengono eliminate a fine import.
class PriceGuideUpdater {
  PriceGuideUpdater({
    required this._dao,
    required this._settings,
    required this._client,
    required this._clock,
    this.policy = const PriceGuideRefreshPolicy(),
    this.automaticDownloadAllowed,
    this.batchSize = 2000,
    this.shrinkGuardMinRows = 1000,
  });

  final PricingDao _dao;
  final PricingSettings _settings;
  final CardmarketPriceGuideClient _client;
  final DateTime Function() _clock;
  final PriceGuideRefreshPolicy policy;
  final int batchSize;

  /// Controllo della rete per gli aggiornamenti **automatici** (non
  /// `force`): il file pesa ~27 MB, quindi di default solo su Wi-Fi (vedi
  /// `priceGuideDownloadAllowed` in `lib/core/di/pricing_providers.dart`).
  /// `null` = sempre consentito.
  final Future<bool> Function()? automaticDownloadAllowed;

  /// Sotto questo numero di righe in tabella il controllo "file troppo
  /// piccolo" di [ingest] non si applica.
  final int shrinkGuardMinRows;

  Future<PriceGuideRefreshOutcome>? _running;
  bool _runningForced = false;

  /// Aggiorna se la [policy] lo consente (o se [force]). Chiamate
  /// concorrenti condividono lo stesso download. Gli errori (rete, file
  /// troncato) vengono registrati e rilanciati.
  ///
  /// Un [force] ("Aggiorna ora") arrivato durante un controllo automatico
  /// ne attende la fine e, se quello non ha scaricato (saltato, rimandato
  /// per la rete o fallito), scarica comunque: il download manuale non
  /// dipende mai dalla politica né dal tipo di rete.
  Future<PriceGuideRefreshOutcome> refresh({bool force = false}) {
    final running = _running;
    if (running != null && (_runningForced || !force)) return running;
    if (running == null) return _track(_refresh(force: force), forced: force);
    return _track(_forceAfter(running), forced: true);
  }

  Future<PriceGuideRefreshOutcome> _forceAfter(
    Future<PriceGuideRefreshOutcome> automatic,
  ) async {
    try {
      final outcome = await automatic;
      if (outcome == PriceGuideRefreshOutcome.updated ||
          outcome == PriceGuideRefreshOutcome.notModified) {
        return outcome;
      }
    } on Object {
      // Errore già registrato dal controllo automatico: si riprova.
    }
    return _refresh(force: true);
  }

  Future<PriceGuideRefreshOutcome> _track(
    Future<PriceGuideRefreshOutcome> run, {
    required bool forced,
  }) {
    late final Future<PriceGuideRefreshOutcome> tracked;
    tracked = run.whenComplete(() {
      if (identical(_running, tracked)) {
        _running = null;
        _runningForced = false;
      }
    });
    _running = tracked;
    _runningForced = forced;
    return tracked;
  }

  Future<PriceGuideRefreshOutcome> _refresh({required bool force}) async {
    final meta = await _settings.priceGuideMeta();
    final now = _clock();
    if (!policy.shouldRefresh(
      now: now,
      lastSuccess: meta.lastSuccess,
      lastAttempt: meta.lastAttempt,
      force: force,
    )) {
      return PriceGuideRefreshOutcome.skipped;
    }
    final allowed = automaticDownloadAllowed;
    if (!force && allowed != null) {
      var ok = false;
      try {
        ok = await allowed();
      } on Object {
        ok = false;
      }
      // Nessun tentativo registrato: appena c'è il Wi-Fi si riprova.
      if (!ok) return PriceGuideRefreshOutcome.deferred;
    }
    try {
      // Richiesta condizionale solo se la tabella contiene davvero il file.
      final hasRows = await _dao.guideRowCount() > 0;
      final download = await _client.download(
        etag: hasRows && !force ? meta.etag : null,
      );
      if (download == null) {
        await _settings.savePriceGuideMeta(
          PriceGuideMeta(
            lastSuccess: now,
            lastAttempt: now,
            etag: meta.etag,
            createdAt: meta.createdAt,
            rows: meta.rows,
          ),
        );
        return PriceGuideRefreshOutcome.notModified;
      }
      final parser = PriceGuideStreamParser();
      final rows = await ingest(parser.parseBytes(download.bytes), now);
      await _settings.savePriceGuideMeta(
        PriceGuideMeta(
          lastSuccess: now,
          lastAttempt: now,
          etag: download.etag,
          createdAt: parser.createdAtRaw,
          rows: rows,
        ),
      );
      return PriceGuideRefreshOutcome.updated;
    } on Object catch (e) {
      await _settings.savePriceGuideMeta(
        PriceGuideMeta(
          lastSuccess: meta.lastSuccess,
          lastAttempt: now,
          etag: meta.etag,
          createdAt: meta.createdAt,
          rows: meta.rows,
          lastError: e.toString(),
        ),
      );
      rethrow;
    }
  }

  /// Importa i blocchi di prodotti con `updatedAt = now`; a fine stream
  /// elimina le righe più vecchie, ma solo se il nuovo file ha almeno metà
  /// dei prodotti già in tabella (con almeno [shrinkGuardMinRows] righe): un
  /// file valido ma molto più piccolo (risposta parziale o errata) aggiorna
  /// i prezzi presenti senza cancellare gli altri. Se lo stream fallisce (file troncato) le
  /// righe vecchie restano: i dati sono comunque prezzi validi del giorno
  /// prima. Restituisce le righe importate.
  Future<int> ingest(
    Stream<List<PriceGuideEntry>> entries,
    DateTime now,
  ) async {
    final previous = await _dao.guideRowCount();
    var pending = <CardmarketPriceGuideCompanion>[];
    var total = 0;
    await for (final chunk in entries) {
      for (final e in chunk) {
        if (!e.isMagicSingle || e.isEmpty) continue;
        pending.add(e.toCompanion(now));
        if (pending.length >= batchSize) {
          await _dao.upsertGuideRows(pending);
          total += pending.length;
          pending = <CardmarketPriceGuideCompanion>[];
        }
      }
    }
    if (pending.isNotEmpty) {
      await _dao.upsertGuideRows(pending);
      total += pending.length;
    }
    // Un file senza prodotti è sicuramente sbagliato: non svuotare la tabella.
    if (total == 0) {
      throw const FormatException('Price guide senza prodotti Magic');
    }
    final suspicious = previous >= shrinkGuardMinRows && total * 2 < previous;
    if (!suspicious) await _dao.deleteGuideRowsOlderThan(now);
    return total;
  }
}
