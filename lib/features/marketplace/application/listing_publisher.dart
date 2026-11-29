import 'dart:convert';

import 'package:collection/collection.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/contracts/contracts.dart';
import '../../../core/domain/domain.dart';
import '../data/cardtrader_mapping.dart';
import 'stream_first.dart';

/// Carte di un piano pronte per un marketplace, con il conteggio di quelle
/// lasciate fuori e perché.
class PublishDraft {
  const PublishDraft({
    required this.marketplace,
    required this.requests,
    this.alreadyPublished = 0,
    this.bulkCopies = 0,
    this.notOnMarketplace = 0,
  });

  final Marketplace marketplace;
  final List<ListingRequest> requests;

  /// Righe già pubblicate su [marketplace] (non ripubblicate).
  final int alreadyPublished;

  /// Copie del lotto bulk (non pubblicate carta per carta).
  final int bulkCopies;

  /// Righe con il marketplace disattivato ("Dove la vendi").
  final int notOnMarketplace;

  int get copies => requests.fold(0, (s, r) => s + r.quantity);

  Money get total => Money.sum(requests.map((r) => r.price * r.quantity));
}

/// File per Cardmarket pronto da condividere.
class CardmarketExport {
  const CardmarketExport({
    required this.file,
    required this.skipped,
    this.exported = const [],
  });

  final ExportFile file;

  /// Richieste scritte nel file (da registrare dopo la condivisione).
  final List<ListingRequest> exported;

  /// Richieste senza `idProduct` (non esportabili).
  final int skipped;
}

/// Condivisione di un file generato (share sheet di sistema).
abstract interface class FileSharer {
  Future<void> share(ExportFile file, {String? subject});
}

/// [FileSharer] con `share_plus`.
class SharePlusFileSharer implements FileSharer {
  const SharePlusFileSharer();

  @override
  Future<void> share(ExportFile file, {String? subject}) async {
    await SharePlus.instance.share(
      ShareParams(
        subject: subject,
        files: [
          XFile.fromData(
            utf8.encode(file.content),
            mimeType: file.mimeType,
            name: file.fileName,
          ),
        ],
        fileNameOverrides: [file.fileName],
      ),
    );
  }
}

/// Dal piano annunci alle pubblicazioni: richieste per CardTrader
/// (anteprima + pubblicazione, con salvataggio degli annunci) ed export del
/// file per Cardmarket.
class ListingPublisher {
  ListingPublisher({
    required this.client,
    required this.exporter,
    required this.listings,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final CardTraderClient client;
  final CardmarketExporter exporter;
  final ListingRepository listings;
  final DateTime Function() _clock;

  /// Coda delle pubblicazioni: una alla volta, così un doppio tocco o una
  /// seconda schermata non creano due volte la stessa carta (la seconda
  /// trova i product della prima e li collega soltanto).
  Future<void> _publishQueue = Future<void>.value();

  /// Richieste del piano per [marketplace]: righe non escluse, non bulk,
  /// con il marketplace attivo e (salvo [includePublished]) non già
  /// pubblicate lì.
  Future<PublishDraft> draft(
    SellPlan plan,
    Marketplace marketplace, {
    bool includePublished = false,
  }) async {
    final published = {
      for (final l in await firstValue(
        listings.watchListings(status: ListingStatus.published),
      ))
        if (l.marketplace == marketplace) l.inventoryItemId,
    };
    final requests = <ListingRequest>[];
    var already = 0;
    var notOn = 0;
    for (final line in plan.lines) {
      if (line.excluded) continue;
      final item = line.item;
      if (item.sellOn.isNotEmpty && !item.sellOn.contains(marketplace)) {
        notOn++;
        continue;
      }
      if (!includePublished && published.contains(item.id)) {
        already++;
        continue;
      }
      requests.add(
        ListingRequest(
          inventoryItemId: item.id,
          cardPrint: item.cardPrint,
          language: item.language,
          foil: item.foil,
          condition: item.condition,
          quantity: line.sellableQuantity,
          price: line.unitPrice,
        ),
      );
    }
    return PublishDraft(
      marketplace: marketplace,
      requests: requests,
      alreadyPublished: already,
      bulkCopies: plan.bulkCount,
      notOnMarketplace: notOn,
    );
  }

  Future<ListingPreview> preview(List<ListingRequest> requests) =>
      client.previewListings(requests);

  /// Pubblica su CardTrader e salva un [Listing] per ogni richiesta:
  /// `published` con l'id del product, `draft` (da verificare, con
  /// `pending:<uuid>`) se l'esito è incerto, `failed` con l'errore.
  /// Le chiamate concorrenti vengono eseguite una dopo l'altra.
  Future<List<ListingResult>> publish(List<ListingRequest> requests) {
    final run = _publishQueue.then((_) => _publish(requests));
    _publishQueue = run.then((_) {}, onError: (_) {});
    return run;
  }

  Future<List<ListingResult>> _publish(List<ListingRequest> requests) async {
    final results = await client.publishListings(requests);
    for (final r in results) {
      await _save(
        r.request,
        Marketplace.cardtrader,
        status: statusFor(r),
        externalId: r.externalId,
        errorMessage: r.success ? null : r.errorMessage,
      );
    }
    return results;
  }

  /// Stato dell'annuncio per un esito di pubblicazione.
  static ListingStatus statusFor(ListingResult r) => r.success
      ? ListingStatus.published
      : CardTraderMapping.isPending(r.externalId)
      ? ListingStatus.draft
      : ListingStatus.failed;

  /// Genera il CSV per Cardmarket. Le righe esportate si registrano come
  /// annunci con [recordCardmarketExport], dopo la condivisione del file.
  Future<CardmarketExport> exportCardmarket(SellPlan plan) async {
    // Il file contiene sempre tutto lo stock in vendita su Cardmarket,
    // anche le righe già esportate in precedenza.
    final all = (await draft(
      plan,
      Marketplace.cardmarket,
      includePublished: true,
    )).requests;
    final file = exporter.exportStock(all);
    return CardmarketExport(
      file: file,
      skipped: all.length - file.rowCount,
      exported: [
        for (final r in all)
          if (r.cardPrint.cardmarketId != null && r.quantity > 0) r,
      ],
    );
  }

  /// Registra le righe di [export] come annunci Cardmarket `published`
  /// (`externalId` = nome del file). Da chiamare solo dopo aver condiviso il
  /// file: altrimenti una vendita su CardTrader chiederebbe di rimuovere da
  /// Cardmarket carte mai caricate.
  Future<void> recordCardmarketExport(CardmarketExport export) async {
    for (final r in export.exported) {
      await _save(
        r,
        Marketplace.cardmarket,
        status: ListingStatus.published,
        externalId: export.file.fileName,
      );
    }
  }

  /// Aggiorna l'annuncio esistente della riga su quel marketplace (fallito,
  /// da verificare, o già pubblicato con lo stesso product) oppure ne crea
  /// uno nuovo.
  Future<Listing> _save(
    ListingRequest r,
    Marketplace marketplace, {
    required ListingStatus status,
    String? externalId,
    String? errorMessage,
  }) async {
    final now = _clock();
    final existing = (await listings.listingsForItem(r.inventoryItemId))
        .where(
          (l) =>
              l.marketplace == marketplace &&
              (l.status == ListingStatus.failed ||
                  l.status == ListingStatus.draft ||
                  (l.status == ListingStatus.published &&
                      (marketplace == Marketplace.cardmarket ||
                          (externalId != null && l.externalId == externalId)))),
        )
        .sortedBy<num>((l) => l.id)
        .lastOrNull;
    final listing =
        (existing ??
                Listing(
                  id: 0,
                  inventoryItemId: r.inventoryItemId,
                  marketplace: marketplace,
                  price: r.price,
                  createdAt: now,
                  updatedAt: now,
                ))
            .copyWith(
              price: r.price,
              quantity: r.quantity,
              status: status,
              externalId: externalId,
              errorMessage: errorMessage,
              updatedAt: now,
            );
    return listings.saveListing(listing);
  }
}
