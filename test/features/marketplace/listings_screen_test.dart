import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mtg_scanner/core/contracts/contracts.dart';
import 'package:mtg_scanner/core/di/providers.dart';
import 'package:mtg_scanner/core/domain/domain.dart';
import 'package:mtg_scanner/core/router/routes.dart';
import 'package:mtg_scanner/features/marketplace/application/listing_publisher.dart';
import 'package:mtg_scanner/features/marketplace/presentation/bulk_lot_screen.dart';
import 'package:mtg_scanner/features/marketplace/presentation/cardtrader_connect_screen.dart';
import 'package:mtg_scanner/features/marketplace/presentation/publish_preview_screen.dart';
import 'package:mtg_scanner/features/pricing/presentation/price_screen.dart';

import '../../fakes/fakes.dart';
import 'marketplace_test_app.dart';

void main() {
  Future<void> open(
    WidgetTester tester, {
    List<Override> overrides = const [],
  }) async {
    usePhoneSurface(tester);
    await pumpTestApp(
      tester,
      initialLocation: AppRoutes.listings,
      overrides: [...marketplaceOverrides(), ...overrides],
    );
  }

  testWidgets('mockup: titolo, carte pronte, righe, esclusa, bulk e totali', (
    tester,
  ) async {
    await open(tester);
    expect(find.text('Annunci'), findsWidgets);
    // 1 + 1 + 3 copie singole; il lotto bulk (18) è a parte (decisione del
    // product owner: stesso numero della card "Pronte da vendere" in Home).
    expect(find.text('5 carte pronte'), findsOneWidget);
    expect(find.text('Mercato'), findsOneWidget);
    expect(
      find.text(
        'Prezzi pari al trend di mercato. Tocca una carta per cambiarne uno.',
      ),
      findsOneWidget,
    );
    expect(find.text('Rhystic Study'), findsOneWidget);
    expect(find.text('WOT · EN · NM'), findsOneWidget);
    expect(find.text('38,50 €'), findsOneWidget);
    expect(find.text('24,90 €'), findsOneWidget);
    expect(find.text('CLB · IT · NM'), findsOneWidget);
    expect(find.text('Lightning Bolt ×3'), findsOneWidget);
    expect(find.text('1,20 €'), findsOneWidget);
    expect(find.text('Serve ad Atraxa Superfriends'), findsOneWidget);
    expect(find.text('Esclusa'), findsOneWidget);
    expect(find.byIcon(Icons.lock_outline), findsOneWidget);
    expect(find.text('Lotto bulk'), findsOneWidget);
    expect(find.text('18 carte sotto 0,10 €'), findsOneWidget);
    expect(find.text('Totale annunci'), findsOneWidget);
    expect(find.text('Netto stimato'), findsOneWidget);
    // 38,50 + 24,90 + 3×1,20 + 10×0,05 + 8×0,08 = 68,14 €.
    expect(find.text('68,14 €'), findsOneWidget);
    expect(find.text('Pubblica su CardTrader'), findsOneWidget);
    expect(find.text('Esporta file per Cardmarket'), findsOneWidget);
  });

  testWidgets('cambio strategia: spiegazione e prezzi aggiornati, salvata', (
    tester,
  ) async {
    await open(tester);
    await tester.tap(find.text('Massimo'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Prezzi sopra il trend'), findsOneWidget);
    // Massimo nel fake prezzi = trend +10%: 38,50 → 42,35.
    expect(find.text('42,35 €'), findsOneWidget);
    // Il prezzo personalizzato non cambia.
    expect(find.text('24,90 €'), findsOneWidget);

    await tester.tap(find.text('Rapida'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Prezzi sotto il più basso'), findsOneWidget);
    expect(find.text('38,50 €'), findsNothing);
  });

  testWidgets('tocco su una carta → Prezzo; su "Lotto bulk" → lotto', (
    tester,
  ) async {
    await open(tester);
    await tester.tap(find.text('Rhystic Study'));
    await tester.pumpAndSettle();
    expect(find.byType(PriceScreen), findsOneWidget);
    expect(tester.widget<PriceScreen>(find.byType(PriceScreen)).itemId, 1);

    await tester.tap(find.byIcon(Icons.arrow_back_ios_new));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lotto bulk'));
    await tester.pumpAndSettle();
    expect(find.byType(BulkLotScreen), findsOneWidget);
    expect(find.text('Grizzly Bears ×10'), findsOneWidget);
    expect(find.text('Shock ×8'), findsOneWidget);
    expect(find.text('Valore del lotto'), findsOneWidget);
    // 10 × 0,05 + 8 × 0,08.
    expect(find.text('1,14 €'), findsOneWidget);
  });

  testWidgets('pubblica senza CardTrader collegato: invito a collegarlo', (
    tester,
  ) async {
    await open(
      tester,
      overrides: [
        cardTraderClientProvider.overrideWith(
          (ref) => FakeCardTraderClient(connected: false, orders: const []),
        ),
      ],
    );
    await tester.tap(find.text('Pubblica su CardTrader'));
    await tester.pumpAndSettle();
    expect(find.text('Collega CardTrader per pubblicare'), findsOneWidget);
    await tester.tap(find.text('Collega'));
    await tester.pumpAndSettle();
    expect(find.byType(CardTraderConnectScreen), findsOneWidget);
  });

  testWidgets('pubblica: anteprima con payload, poi esito per carta', (
    tester,
  ) async {
    final listings = FakeListingRepository();
    await open(
      tester,
      overrides: [listingRepositoryProvider.overrideWith((ref) => listings)],
    );
    await tester.tap(find.text('Pubblica su CardTrader'));
    await tester.pumpAndSettle();
    expect(find.byType(PublishPreviewScreen), findsOneWidget);
    expect(find.text('Anteprima pubblicazione'), findsOneWidget);
    expect(find.text('3 annunci · 67,00 €'), findsOneWidget);
    expect(
      find.text(
        'Il lotto bulk (18 carte) non viene pubblicato carta per carta',
      ),
      findsOneWidget,
    );
    await tester.tap(find.text('Dati inviati a CardTrader'));
    await tester.pumpAndSettle();
    expect(find.textContaining('"mtg_language": "it"'), findsOneWidget);

    await tester.tap(find.text('Pubblica'));
    await tester.pumpAndSettle();
    expect(find.text('3 annunci pubblicati'), findsOneWidget);
    expect(find.text('Pubblicata'), findsNWidgets(3));
    expect(
      listings.watchListings(status: ListingStatus.published),
      emits(hasLength(3)),
    );
    await tester.tap(find.text('Fine'));
    await tester.pumpAndSettle();
    expect(find.text('5 carte pronte'), findsOneWidget);
  });

  testWidgets('esporta per Cardmarket: file condiviso', (tester) async {
    final sharer = RecordingFileSharer();
    await open(
      tester,
      overrides: [fileSharerProvider.overrideWithValue(sharer)],
    );
    await tester.tap(find.text('Esporta file per Cardmarket'));
    await tester.pumpAndSettle();
    expect(sharer.shared, hasLength(1));
    final file = sharer.shared.single;
    expect(file.rowCount, 3);
    expect(file.content, startsWith('idProduct;groupCount;price;'));
    expect(find.text('File per Cardmarket pronto.'), findsOneWidget);
  });

  testWidgets('vendita da sistemare: "Fatto" chiude il to-do', (tester) async {
    final sales = FakeSalesRepository();
    await open(
      tester,
      overrides: [salesRepositoryProvider.overrideWith((ref) => sales)],
    );
    expect(find.text('Vendite da sistemare'), findsOneWidget);
    expect(find.text('Sol Ring venduta su CardTrader'), findsOneWidget);
    expect(find.text('Rimuovila da Cardmarket'), findsOneWidget);
    await tester.tap(find.text('Fatto'));
    await tester.pumpAndSettle();
    expect(find.text('Vendite da sistemare'), findsNothing);
  });

  testWidgets('all\'apertura legge gli ordini: nuova vendita registrata', (
    tester,
  ) async {
    final sales = FakeSalesRepository(sales: const []);
    await open(
      tester,
      overrides: [
        salesRepositoryProvider.overrideWith((ref) => sales),
        cardTraderClientProvider.overrideWith(
          (ref) => FakeCardTraderClient(
            orders: [
              MarketplaceOrder(
                externalId: 'o-1',
                marketplace: Marketplace.cardtrader,
                createdAt: DemoData.now.subtract(const Duration(hours: 1)),
                lines: const [OrderLine(cardName: 'Rhystic Study')],
              ),
            ],
          ),
        ),
      ],
    );
    expect(find.text('1 nuova vendita da CardTrader'), findsOneWidget);
    expect(find.text('Rhystic Study venduta su CardTrader'), findsOneWidget);
    // La riga venduta esce dal piano.
    expect(find.text('38,50 €'), findsNothing);
    expect(find.text('4 carte pronte'), findsOneWidget);
  });

  testWidgets('piano vuoto: messaggio e pulsanti disattivati', (tester) async {
    await open(
      tester,
      overrides: [
        inventoryRepositoryProvider.overrideWith(
          (ref) => FakeInventoryRepository.empty(),
        ),
      ],
    );
    expect(find.text('Nessuna carta da vendere'), findsOneWidget);
    expect(find.text('0 carte pronte'), findsOneWidget);
    await tester.tap(find.text('Pubblica su CardTrader'));
    await tester.pumpAndSettle();
    expect(find.byType(PublishPreviewScreen), findsNothing);
  });

  testWidgets('strategia ricordata da SettingsStore', (tester) async {
    await open(
      tester,
      overrides: [
        settingsStoreProvider.overrideWith(
          (ref) => FakeSettingsStore({
            SettingsKeys.defaultPricingStrategy: PricingStrategy.max.name,
          }),
        ),
      ],
    );
    expect(find.textContaining('Prezzi sopra il trend'), findsOneWidget);
  });

  testWidgets('anteprima: doppio tocco su Pubblica → una sola pubblicazione', (
    tester,
  ) async {
    final client = _CountingClient();
    await open(
      tester,
      overrides: [cardTraderClientProvider.overrideWith((ref) => client)],
    );
    await tester.tap(find.text('Pubblica su CardTrader'));
    await tester.pumpAndSettle();
    // Nessuna creazione prima della conferma esplicita.
    expect(client.publishCalls, 0);
    final button = find.text('Pubblica');
    await tester.tap(button);
    await tester.tap(button, warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(client.publishCalls, 1);
  });

  testWidgets('esito incerto: carte "da verificare", non fallite', (
    tester,
  ) async {
    final listings = FakeListingRepository();
    await open(
      tester,
      overrides: [
        listingRepositoryProvider.overrideWith((ref) => listings),
        cardTraderClientProvider.overrideWith((ref) => _UncertainClient()),
      ],
    );
    await tester.tap(find.text('Pubblica su CardTrader'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pubblica'));
    await tester.pumpAndSettle();
    expect(find.text('3 carte da verificare'), findsOneWidget);
    expect(find.textContaining('annunci non pubblicati'), findsNothing);
    expect(find.byIcon(Icons.help_outline), findsNWidgets(3));
    expect(
      listings.watchListings(status: ListingStatus.draft),
      emits(hasLength(3)),
    );
  });

  testWidgets('export Cardmarket: condivisione fallita → nessun annuncio '
      'registrato', (tester) async {
    final listings = FakeListingRepository();
    await open(
      tester,
      overrides: [
        listingRepositoryProvider.overrideWith((ref) => listings),
        fileSharerProvider.overrideWithValue(_FailingSharer()),
      ],
    );
    await tester.tap(find.text('Esporta file per Cardmarket'));
    await tester.pumpAndSettle();
    expect(find.text('Impossibile condividere il file'), findsOneWidget);
    expect(await listings.listingsForItem(1), isEmpty);
  });
}

class _CountingClient extends FakeCardTraderClient {
  _CountingClient() : super(orders: const []);

  int publishCalls = 0;

  @override
  Future<List<ListingResult>> publishListings(
    List<ListingRequest> requests,
  ) async {
    publishCalls++;
    await Future<void>.delayed(const Duration(milliseconds: 50));
    return super.publishListings(requests);
  }
}

class _UncertainClient extends FakeCardTraderClient {
  _UncertainClient() : super(orders: const []);

  @override
  Future<List<ListingResult>> publishListings(
    List<ListingRequest> requests,
  ) async => [
    for (final r in requests)
      ListingResult(
        request: r,
        success: false,
        externalId: 'pending:job-1',
        errorMessage: 'Da verificare',
      ),
  ];
}

class _FailingSharer implements FileSharer {
  @override
  Future<void> share(ExportFile file, {String? subject}) async =>
      throw StateError('share');
}
