import 'dart:convert';

import 'package:collection/collection.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/contracts/contracts.dart';
import '../../../core/domain/domain.dart';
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
  const CardmarketExport({required this.file, required this.skipped});

  final ExportFile file;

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

  /// Pubblica su CardTrader e salva un [Listing] per ogni richiesta
  /// (`published` con l'id del product, oppure `failed` con l'errore).
  Future<List<ListingResult>> publish(List<ListingRequest> requests) async {
    final results = await client.publishListings(requests);
    for (final r in results) {
      await _save(
        r.request,
        Marketplace.cardtrader,
        status: r.success ? ListingStatus.published : ListingStatus.failed,
        externalId: r.externalId,
        errorMessage: r.success ? null : r.errorMessage,
      );
    }
    return results;
  }

  /// Genera il CSV per Cardmarket e registra le righe esportate come
  /// annunci Cardmarket (`externalId` = nome del file).
  Future<CardmarketExport> exportCardmarket(SellPlan plan) async {
    // Il file contiene sempre tutto lo stock in vendita su Cardmarket,
    // anche le righe già esportate in precedenza.
    final all = (await draft(
      plan,
      Marketplace.cardmarket,
      includePublished: true,
    )).requests;
    final file = exporter.exportStock(all);
    final exportable = all.where((r) => r.cardPrint.cardmarketId != null);
    for (final r in exportable) {
      await _save(
        r,
        Marketplace.cardmarket,
        status: ListingStatus.published,
        externalId: file.fileName,
      );
    }
    return CardmarketExport(file: file, skipped: all.length - file.rowCount);
  }

  /// Aggiorna l'annuncio esistente della riga su quel marketplace (non
  /// venduto né rimosso) oppure ne crea uno nuovo.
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
                  (marketplace == Marketplace.cardmarket &&
                      l.status == ListingStatus.published)),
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
