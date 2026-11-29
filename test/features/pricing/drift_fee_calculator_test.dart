import 'package:flutter_test/flutter_test.dart';
import 'package:mtg_scanner/core/db/app_database.dart';
import 'package:mtg_scanner/core/di/providers.dart';
import 'package:mtg_scanner/core/domain/domain.dart';
import 'package:mtg_scanner/core/fakes/fakes.dart';
import 'package:mtg_scanner/features/pricing/application/fee_math.dart';
import 'package:mtg_scanner/features/pricing/data/drift_fee_calculator.dart';
import 'package:mtg_scanner/features/pricing/data/pricing_dao.dart';
import 'package:mtg_scanner/features/pricing/data/pricing_settings.dart';

import '../../helpers/test_app.dart';

const custom = FeeTable(
  fees: {
    Marketplace.cardtrader: MarketplaceFee(
      marketplace: Marketplace.cardtrader,
      percentBp: 800,
      fixed: Money(25),
      minFee: Money(5),
    ),
    Marketplace.cardmarket: MarketplaceFee(
      marketplace: Marketplace.cardmarket,
      percentBp: 300,
    ),
  },
);

void main() {
  late AppDatabase db;
  late PricingDao dao;
  late FakeSettingsStore store;

  DriftFeeCalculator calculator() => DriftFeeCalculator(
    dao: dao,
    settings: PricingSettings(store),
    clock: () => DemoData.now,
  );

  setUp(() {
    db = createTestDatabase();
    dao = PricingDao(db);
    store = FakeSettingsStore();
  });

  tearDown(() => db.close());

  test('il seed segnaposto di WP0 diventa la tabella pubblica', () async {
    // Lo schema v1 crea la tabella con FeeTable.defaults.
    expect(
      DriftFeeCalculator.tableFromRows(
        await dao.fees(),
        fallback: kPublicFeeTable,
      ),
      FeeTable.defaults,
    );
    final fees = calculator();
    expect(await fees.currentTable(), kPublicFeeTable);
    expect(await store.getString(PricingSettingsKeys.feesDefaultsVersion), '1');
  });

  test('una tabella già personalizzata non viene sovrascritta', () async {
    await dao.replaceFees(custom, DemoData.now);
    expect(await calculator().currentTable(), custom);
  });

  test('i default si applicano una volta sola', () async {
    await calculator().currentTable();
    // L'utente rimette a mano i valori del mockup: restano.
    await calculator().saveTable(FeeTable.defaults);
    expect(await calculator().currentTable(), FeeTable.defaults);
  });

  test('saveTable aggiorna watchTable (stream che non termina)', () async {
    final fees = calculator();
    final values = <FeeTable>[];
    final sub = fees.watchTable().listen(values.add);
    await pumpEventQueue();
    expect(values, [kPublicFeeTable]);
    await fees.saveTable(custom);
    await pumpEventQueue();
    expect(values.last, custom);
    await sub.cancel();
  });

  test('marketplace senza riga: valori pubblici', () async {
    await dao.replaceFees(
      const FeeTable(
        fees: {
          Marketplace.cardmarket: MarketplaceFee(
            marketplace: Marketplace.cardmarket,
            percentBp: 400,
          ),
        },
      ),
      DemoData.now,
    );
    final table = await calculator().currentTable();
    expect(table.of(Marketplace.cardmarket).percentBp, 400);
    expect(
      table.of(Marketplace.cardtrader),
      kPublicFeeTable.of(Marketplace.cardtrader),
    );
  });

  test('estimate = contratto (arrotonda la commissione, poi sottrae)', () {
    final fees = calculator();
    expect(
      fees
          .estimate(
            FeeTable.defaults,
            Marketplace.cardtrader,
            const Money(3850),
          )
          .net,
      const Money(3540),
    );
    expect(
      fees
          .estimate(
            FeeTable.defaults,
            Marketplace.cardmarket,
            const Money(3850),
          )
          .net,
      const Money(3605),
    );
  });

  test('provider reale collegato in pricing_providers.dart', () async {
    final c = createTestContainer(
      fakeServices: false,
      overrides: [settingsStoreProvider.overrideWithValue(store)],
    );
    final fees = c.read(feeCalculatorProvider);
    expect(fees, isA<DriftFeeCalculator>());
    expect(await fees.currentTable(), kPublicFeeTable);
  });
}
