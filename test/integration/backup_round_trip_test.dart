import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:mtg_scanner/core/contracts/contracts.dart';
import 'package:mtg_scanner/core/di/providers.dart';
import 'package:mtg_scanner/core/domain/domain.dart';
import 'package:mtg_scanner/core/fakes/fakes.dart';
import 'package:mtg_scanner/features/decks/data/deck_inventory_sync.dart';
import 'package:mtg_scanner/features/marketplace/application/stream_first.dart';
import 'package:mtg_scanner/features/pricing/data/pricing_settings.dart';

import '../helpers/integration.dart';

/// Flusso 4 (WP-H): backup JSON esportato dal grafo reale e reimportato in
/// un database nuovo; il secondo export è identico al primo. I segreti
/// (token CardTrader nel SecureStore) non finiscono nel file.
void main() {
  test('backup: export → import in un DB vuoto → stesso contenuto', () async {
    const token = 'ct-fixture-not-a-real-token';
    final source = IntegrationEnv(cardTraderToken: token);
    final a = source.container();

    // Dati in tutte le aree: posizione, inventario, mazzo protetto con
    // copia in mazzo, annuncio, vendita, commissioni, impostazioni.
    final inventory = a.read(inventoryRepositoryProvider);
    final binder = await inventory.addLocation('Binder 1');
    final rhystic = await inventory.addItem(
      draftOf(DemoData.rhysticStudy).copyWith(locationId: binder.id, page: 3),
    );
    await inventory.addItem(
      draftOf(DemoData.solRing, status: ItemStatus.toKeep, quantity: 2),
    );
    await inventory.addItem(draftOf(DemoData.shock, status: ItemStatus.bulk));
    final deck = await a.read(deckRepositoryProvider).createDeck(
      const DeckDraft(name: 'Control'),
      const [
        DeckEntryDraft(cardName: 'Sol Ring'),
        DeckEntryDraft(cardName: 'Counterspell'),
      ],
    );
    await DeckInventorySync(
      inventory: inventory,
      decks: a.read(deckRepositoryProvider),
    ).syncDeck(deck.id);
    await a
        .read(listingRepositoryProvider)
        .saveListing(
          Listing(
            id: 0,
            inventoryItemId: rhystic.id,
            marketplace: Marketplace.cardtrader,
            price: const Money(3850),
            status: ListingStatus.published,
            externalId: '555001',
            createdAt: DemoData.now,
            updatedAt: DemoData.now,
          ),
        );
    await a
        .read(salesRepositoryProvider)
        .recordSale(
          SaleEvent(
            id: 0,
            marketplace: Marketplace.cardtrader,
            externalOrderId: '733001',
            cardName: 'Lightning Bolt',
            unitPrice: const Money(120),
            soldAt: DemoData.now,
          ),
        );
    final fees = a.read(feeCalculatorProvider);
    final table = await fees.currentTable();
    await fees.saveTable(
      table.copyWith(
        fees: {
          ...table.fees,
          Marketplace.cardmarket: table.fees[Marketplace.cardmarket]!.copyWith(
            percentBp: 600,
          ),
        },
      ),
    );
    final settings = a.read(settingsStoreProvider);
    await settings.setString(SettingsKeys.userName, 'Giulia');
    await a
        .read(pricingSettingsProvider)
        .savePriceGuideOnMobileData(allowed: true);

    final exported = await a.read(backupServiceProvider).exportJson();
    expect(exported, isNot(contains(token)));
    final tables =
        (jsonDecode(exported) as Map<String, Object?>)['tables']!
            as Map<String, Object?>;
    expect(tables['inventory_items']! as List, hasLength(4));

    // Import in un database nuovo (un altro telefono).
    final target = IntegrationEnv();
    final b = target.container();
    await b.read(backupServiceProvider).importJson(exported);

    final items = await b.read(inventoryRepositoryProvider).getItems();
    expect(
      {
        for (final i in items)
          '${i.cardPrint.oracleName}|${i.status.name}|${i.quantity}',
      },
      {
        'Rhystic Study|toSell|1',
        'Sol Ring|inDeck|1',
        'Sol Ring|toKeep|1',
        'Shock|bulk|1',
      },
    );
    final restored = items.singleWhere(
      (i) => i.cardPrint.oracleName == 'Rhystic Study',
    );
    expect(restored.location?.name, 'Binder 1');
    expect(restored.page, 3);
    final decks = await b.read(deckRepositoryProvider).getDecks();
    expect(decks.single.name, 'Control');
    expect(
      (await b.read(deckRepositoryProvider).getEntries(decks.single.id))
          .map((e) => e.cardName),
      containsAll(<String>['Sol Ring', 'Counterspell']),
    );
    expect(
      await b.read(listingRepositoryProvider).listingsForItem(restored.id),
      hasLength(1),
    );
    final sales = await firstValue(
      b.read(salesRepositoryProvider).watchSales(unresolvedOnly: true),
    );
    expect(sales.single.cardName, 'Lightning Bolt');
    expect(
      (await b.read(feeCalculatorProvider).currentTable())
          .fees[Marketplace.cardmarket]!
          .percentBp,
      600,
    );
    expect(
      await b.read(settingsStoreProvider).getString(SettingsKeys.userName),
      'Giulia',
    );
    expect(
      await PricingSettings(b.read(settingsStoreProvider))
          .priceGuideOnMobileData(),
      isTrue,
    );
    // Il token resta solo nel SecureStore del primo telefono.
    expect(await target.secure.read(SecureKeys.cardTraderToken), isNull);

    // Secondo export: stesso contenuto (a parte la data dell'export).
    final again = await b.read(backupServiceProvider).exportJson();
    Map<String, Object?> body(String json) =>
        (jsonDecode(json) as Map<String, Object?>)..remove('exportedAt');
    expect(body(again), body(exported));
  });

  test('backup non valido: nessuna modifica al database', () async {
    final env = IntegrationEnv();
    final c = env.container();
    await c
        .read(inventoryRepositoryProvider)
        .addItem(draftOf(DemoData.rhysticStudy));
    await expectLater(
      c.read(backupServiceProvider).importJson('{"schemaVersion": 99}'),
      throwsFormatException,
    );
    expect(await c.read(inventoryRepositoryProvider).getItems(), hasLength(1));
  });
}
