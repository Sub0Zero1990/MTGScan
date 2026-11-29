import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:mtg_scanner/core/domain/domain.dart';
import 'package:mtg_scanner/core/fakes/demo_data.dart';

void main() {
  test(
    'CardPrint JSON round-trip (Money come centesimi, enum come codici)',
    () {
      final json = jsonDecode(
        jsonEncode(DemoData.lightningBoltIt.toJson()),
      ) as Map<String, dynamic>;
      expect(json['priceEur'], 120);
      expect(json['lang'], 'it');
      expect(json['colors'], ['R']);
      expect(CardPrint.fromJson(json), DemoData.lightningBoltIt);
      expect(DemoData.lightningBoltIt.displayName, 'Fulmine');
      expect(DemoData.lightningBoltIt.setLabel, 'CLB');
    },
  );

  test('InventoryItem JSON round-trip e mergeKey', () {
    final item = DemoData.inventory.first;
    final json = jsonDecode(jsonEncode(item.toJson())) as Map<String, dynamic>;
    expect(json['condition'], 'NM');
    expect(InventoryItem.fromJson(json), item);

    final draft = InventoryItemDraft(
      cardPrint: item.cardPrint,
      language: item.language,
      condition: item.condition,
      locationId: item.location?.id,
      page: item.page,
      status: item.status,
    );
    expect(draft.mergeKey, item.mergeKey);
    expect(draft.copyWith(foil: true).mergeKey, isNot(item.mergeKey));
    expect(
      draft.copyWith(condition: Condition.excellent).mergeKey,
      isNot(item.mergeKey),
    );
  });

  test('DeckCompletion: progresso, mancanti e marketplace più economico', () {
    const c = DeckCompletion(
      requiredCount: 100,
      ownedCount: 92,
      missing: [
        MissingCard(cardName: 'A', quantity: 3),
        MissingCard(cardName: 'B', quantity: 5),
      ],
      costByMarketplace: {
        Marketplace.cardmarket: Money(4630),
        Marketplace.cardtrader: Money(4810),
      },
    );
    expect(c.missingCount, 8);
    expect(c.isComplete, isFalse);
    expect(c.progress, closeTo(0.92, 1e-9));
    expect(c.cheapestMarketplace, Marketplace.cardmarket);
    expect(c.cheapestCost, const Money(4630));
    final back = DeckCompletion.fromJson(
      jsonDecode(jsonEncode(c.toJson())) as Map<String, dynamic>,
    );
    expect(back, c);
    expect(const DeckCompletion(requiredCount: 0, ownedCount: 0).progress, 1);
  });

  test('FeeTable di default riproduce i netti del mockup', () {
    // Calcolo inline: fee = gross × bp + fisso.
    Money net(Marketplace m) {
      final f = FeeTable.defaults.of(m);
      const gross = Money(3850);
      return gross - (gross.applyBasisPoints(f.percentBp) + f.fixed);
    }

    expect(net(Marketplace.cardtrader), const Money(3540));
    expect(net(Marketplace.cardmarket), const Money(3605));
    final back = FeeTable.fromJson(
      jsonDecode(jsonEncode(FeeTable.defaults.toJson()))
          as Map<String, dynamic>,
    );
    expect(back, FeeTable.defaults);
  });

  test('ConditionMultipliers', () {
    const m = ConditionMultipliers();
    expect(m.apply(const Money(1000), Condition.nearMint), const Money(1000));
    expect(m.apply(const Money(1000), Condition.lightPlayed), const Money(700));
    expect(
      ConditionMultipliers.fromJson(
        jsonDecode(jsonEncode(m.toJson())) as Map<String, dynamic>,
      ),
      m,
    );
  });

  test('SellPlanLine e SellPlan', () {
    final item = DemoData.inventory[3]; // Lightning Bolt ×3
    final line = SellPlanLine(
      item: item,
      unitPrice: const Money(120),
      sellableQuantity: 3,
    );
    expect(line.total, const Money(360));
    expect(line.excluded, isFalse);
    final excluded = line.copyWith(excludedForDeck: 'Atraxa Superfriends');
    expect(excluded.excluded, isTrue);
    expect(excluded.total, Money.zero);
    final plan = SellPlan(
      strategy: PricingStrategy.market,
      lines: [line, excluded],
      total: const Money(360),
      estimatedNet: const Money(300),
    );
    expect(plan.readyCount, 3);
  });

  test('InventoryStats', () {
    const s = InventoryStats(
      quantityByStatus: {
        ItemStatus.toSell: 47,
        ItemStatus.toKeep: 212,
        ItemStatus.inDeck: 96,
        ItemStatus.sold: 5,
      },
    );
    expect(s.totalCards, 355);
    expect(s.count(ItemStatus.bulk), 0);
  });
}
