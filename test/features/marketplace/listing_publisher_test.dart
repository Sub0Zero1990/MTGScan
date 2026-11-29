import 'package:flutter_test/flutter_test.dart';
import 'package:mtg_scanner/core/domain/domain.dart';
import 'package:mtg_scanner/features/marketplace/application/listing_publisher.dart';
import 'package:mtg_scanner/features/marketplace/application/stream_first.dart';
import 'package:mtg_scanner/features/marketplace/data/cardmarket_csv_exporter.dart';

import '../../fakes/fakes.dart';

void main() {
  final now = DemoData.now;

  InventoryItem item(
    int id,
    CardPrint p, {
    int quantity = 1,
    Set<Marketplace> sellOn = kDefaultSellOn,
  }) => InventoryItem(
    id: id,
    cardPrint: p,
    language: p.lang,
    quantity: quantity,
    status: ItemStatus.toSell,
    sellOn: sellOn,
    addedAt: now,
  );

  SellPlanLine line(
    InventoryItem i, {
    Money price = const Money(3850),
    int? sellable,
    String? excludedFor,
  }) => SellPlanLine(
    item: i,
    unitPrice: price,
    sellableQuantity: excludedFor != null ? 0 : sellable ?? i.quantity,
    reservedQuantity: excludedFor != null ? i.quantity : 0,
    excludedForDeck: excludedFor,
  );

  final noCardmarketId = DemoData.rhysticStudy.copyWith(cardmarketId: null);
  final plan = SellPlan(
    strategy: PricingStrategy.market,
    lines: [
      line(item(1, DemoData.rhysticStudy)),
      line(
        item(2, DemoData.lightningBoltIt, quantity: 3),
        price: const Money(120),
        sellable: 2,
      ),
      line(item(3, DemoData.cyclonicRift), excludedFor: 'Atraxa Superfriends'),
      line(
        item(
          4,
          DemoData.smotheringTithe,
          sellOn: const {Marketplace.cardmarket},
        ),
      ),
      line(item(5, noCardmarketId, sellOn: const {Marketplace.cardtrader})),
      line(item(6, DemoData.solRing), price: const Money(150)),
    ],
    bulkLines: [
      line(item(7, DemoData.shock, quantity: 8), price: const Money(8)),
    ],
    total: Money.zero,
    estimatedNet: Money.zero,
  );

  late FakeListingRepository listings;
  late ListingPublisher publisher;

  setUp(() {
    listings = FakeListingRepository(
      listings: [
        Listing(
          id: 1,
          inventoryItemId: 6,
          marketplace: Marketplace.cardtrader,
          price: const Money(150),
          status: ListingStatus.published,
          externalId: 'old',
          createdAt: now,
          updatedAt: now,
        ),
      ],
    );
    publisher = ListingPublisher(
      client: FakeCardTraderClient(),
      exporter: CardmarketCsvExporter(clock: () => now),
      listings: listings,
      clock: () => now,
    );
  });

  test('bozza CardTrader: escluse, bulk, marketplace spento e già '
      'pubblicate restano fuori', () async {
    final draft = await publisher.draft(plan, Marketplace.cardtrader);
    expect(draft.requests.map((r) => r.inventoryItemId), [1, 2, 5]);
    expect(draft.requests[1].quantity, 2);
    expect(draft.requests[1].price, const Money(120));
    expect(draft.requests[1].language, CardLanguage.it);
    expect(draft.alreadyPublished, 1);
    expect(draft.notOnMarketplace, 1);
    expect(draft.bulkCopies, 8);
    expect(draft.copies, 4);
    expect(draft.total, const Money(3850 + 240 + 3850));
  });

  test('pubblica: un annuncio per richiesta con l\'id del product', () async {
    final draft = await publisher.draft(plan, Marketplace.cardtrader);
    final results = await publisher.publish(draft.requests);
    expect(results.every((r) => r.success), isTrue);
    final published = await firstValue(
      listings.watchListings(status: ListingStatus.published),
    );
    final cardtrader = published
        .where((l) => l.marketplace == Marketplace.cardtrader)
        .toList();
    expect(cardtrader.map((l) => l.inventoryItemId), [6, 1, 2, 5]);
    final bolt = cardtrader.singleWhere((l) => l.inventoryItemId == 2);
    expect(bolt.quantity, 2);
    expect(bolt.externalId, startsWith('demo-product-'));
    // Una seconda bozza non ripropone le carte appena pubblicate.
    final again = await publisher.draft(plan, Marketplace.cardtrader);
    expect(again.requests, isEmpty);
    expect(again.alreadyPublished, 4);
  });

  test(
    'pubblicazione fallita: annuncio failed riusato al tentativo dopo',
    () async {
      final failing = ListingPublisher(
        client: _FailingClient(),
        exporter: CardmarketCsvExporter(),
        listings: listings,
        clock: () => now,
      );
      final request = (await failing.draft(
        plan,
        Marketplace.cardtrader,
      )).requests.first;
      await failing.publish([request]);
      await failing.publish([request]);
      final rows = await listings.listingsForItem(1);
      expect(rows, hasLength(1));
      expect(rows.single.status, ListingStatus.failed);
      expect(rows.single.errorMessage, 'no');
    },
  );

  test('esito incerto (pending): annuncio draft da verificare, riusato '
      'dopo e incluso nella bozza successiva', () async {
    final uncertain = ListingPublisher(
      client: _UncertainClient(),
      exporter: CardmarketCsvExporter(),
      listings: listings,
      clock: () => now,
    );
    final request = (await uncertain.draft(
      plan,
      Marketplace.cardtrader,
    )).requests.first;
    await uncertain.publish([request]);
    await uncertain.publish([request]);
    final rows = await listings.listingsForItem(1);
    expect(rows, hasLength(1));
    expect(rows.single.status, ListingStatus.draft);
    expect(rows.single.externalId, 'pending:job-1');
    final again = await uncertain.draft(plan, Marketplace.cardtrader);
    expect(again.requests.map((r) => r.inventoryItemId), contains(1));
  });

  test('pubblicazioni concorrenti: eseguite una dopo l\'altra', () async {
    final client = _SlowClient();
    final serial = ListingPublisher(
      client: client,
      exporter: CardmarketCsvExporter(),
      listings: listings,
      clock: () => now,
    );
    final request = (await serial.draft(
      plan,
      Marketplace.cardtrader,
    )).requests.first;
    await Future.wait([
      serial.publish([request]),
      serial.publish([request]),
    ]);
    expect(client.maxConcurrent, 1);
    expect(client.calls, 2);
  });

  test('export Cardmarket: file con tutte le carte in vendita lì', () async {
    final export = await publisher.exportCardmarket(plan);
    // 1 Rhystic, 2 Bolt, 4 Tithe, 6 Sol Ring (5 è solo CardTrader).
    expect(export.file.rowCount, 4);
    expect(export.skipped, 0);
    expect(export.file.content, contains('900006;2;1.20;5;2;'));
    // Nessun annuncio registrato prima della condivisione del file.
    expect(
      (await firstValue(listings.watchListings()))
          .where((l) => l.marketplace == Marketplace.cardmarket),
      isEmpty,
    );
    await publisher.recordCardmarketExport(export);
    final cm = (await firstValue(listings.watchListings()))
        .where((l) => l.marketplace == Marketplace.cardmarket)
        .toList();
    expect(cm.map((l) => l.inventoryItemId), [1, 2, 4, 6]);
    expect(cm.first.externalId, export.file.fileName);

    // Riesportare aggiorna gli stessi annunci.
    await publisher.recordCardmarketExport(
      await publisher.exportCardmarket(plan),
    );
    expect(
      (await firstValue(listings.watchListings()))
          .where((l) => l.marketplace == Marketplace.cardmarket),
      hasLength(4),
    );
  });

  test('export: carte senza idProduct contate come saltate', () async {
    final onlyMissing = plan.copyWith(
      lines: [line(item(9, noCardmarketId))],
      bulkLines: const [],
    );
    final export = await publisher.exportCardmarket(onlyMissing);
    expect(export.file.rowCount, 0);
    expect(export.skipped, 1);
    await publisher.recordCardmarketExport(export);
    expect(await listings.listingsForItem(9), isEmpty);
  });
}

class _FailingClient extends FakeCardTraderClient {
  @override
  Future<List<ListingResult>> publishListings(
    List<ListingRequest> requests,
  ) async => [
    for (final r in requests)
      ListingResult(request: r, success: false, errorMessage: 'no'),
  ];
}

class _UncertainClient extends FakeCardTraderClient {
  @override
  Future<List<ListingResult>> publishListings(
    List<ListingRequest> requests,
  ) async => [
    for (final r in requests)
      ListingResult(
        request: r,
        success: false,
        externalId: 'pending:job-1',
        errorMessage: 'da verificare',
      ),
  ];
}

class _SlowClient extends FakeCardTraderClient {
  int _running = 0;
  int maxConcurrent = 0;
  int calls = 0;

  @override
  Future<List<ListingResult>> publishListings(
    List<ListingRequest> requests,
  ) async {
    calls++;
    _running++;
    if (_running > maxConcurrent) maxConcurrent = _running;
    await Future<void>.delayed(const Duration(milliseconds: 5));
    _running--;
    return super.publishListings(requests);
  }
}
