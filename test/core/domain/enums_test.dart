import 'package:flutter_test/flutter_test.dart';
import 'package:mtg_scanner/core/domain/domain.dart';

void main() {
  group('Condition', () {
    test('scala MT..PO in ordine', () {
      expect(Condition.values.map((c) => c.code).toList(), [
        'MT',
        'NM',
        'EX',
        'GD',
        'LP',
        'PL',
        'PO',
      ]);
      expect(Condition.defaultScanned, Condition.nearMint);
    });

    test('codici e parsing', () {
      for (final c in Condition.values) {
        expect(Condition.fromCode(c.code), c);
        expect(Condition.fromCode(' ${c.code.toLowerCase()} '), c);
        expect(Condition.fromCardmarketId(c.cardmarketId), c);
        expect(Condition.fromCardTrader(c.cardTraderName), c);
      }
      expect(Condition.tryFromCode('XX'), isNull);
      expect(Condition.tryFromCode(null), isNull);
      expect(() => Condition.fromCode('XX'), throwsArgumentError);
    });

    test('mappatura Cardmarket 1..7 e CardTrader', () {
      expect(Condition.values.map((c) => c.cardmarketId), [
        1,
        2,
        3,
        4,
        5,
        6,
        7,
      ]);
      expect(Condition.nearMint.cardTraderName, 'Near Mint');
      expect(Condition.excellent.cardTraderName, 'Slightly Played');
      expect(Condition.poor.cardTraderName, 'Poor');
      // Mappatura iniettiva.
      expect(
        Condition.values.map((c) => c.cardTraderName).toSet(),
        hasLength(Condition.values.length),
      );
    });

    test('confronto', () {
      expect(Condition.mint.isAtLeast(Condition.nearMint), isTrue);
      expect(Condition.played.isAtLeast(Condition.excellent), isFalse);
    });
  });

  group('CardLanguage', () {
    test('codici Scryfall e lingue latine', () {
      expect(CardLanguage.fromCode('it'), CardLanguage.it);
      expect(CardLanguage.tryFromCode('EN'), CardLanguage.en);
      expect(CardLanguage.tryFromCode('JP'), CardLanguage.ja);
      expect(CardLanguage.tryFromCode('xx'), isNull);
      expect(
        CardLanguage.values.where((l) => l.latin).map((l) => l.code).toSet(),
        {'en', 'it', 'fr', 'de', 'es', 'pt'},
      );
      expect(
        CardLanguage.values.map((l) => l.cardmarketId).toSet(),
        hasLength(CardLanguage.values.length),
      );
    });
  });

  group('MtgColor', () {
    test('parse e serializzazione WUBRG', () {
      expect(MtgColor.parseSymbols('gwub'), [
        MtgColor.white,
        MtgColor.blue,
        MtgColor.black,
        MtgColor.green,
      ]);
      expect(MtgColor.toSymbols([MtgColor.green, MtgColor.white]), 'WG');
      expect(MtgColor.parseSymbols('C{}'), isEmpty);
    });
  });

  group('altri enum', () {
    test('ItemStatus.owned esclude le vendute', () {
      expect(ItemStatus.owned, isNot(contains(ItemStatus.sold)));
      expect(ItemStatus.owned, hasLength(ItemStatus.values.length - 1));
    });

    test('ScanMode.fromName', () {
      expect(ScanMode.fromName('burst'), ScanMode.burst);
      expect(ScanMode.fromName(null), ScanMode.single);
      expect(ScanMode.fromName('boh'), ScanMode.single);
    });

    test('Rarity.fromScryfall', () {
      expect(Rarity.fromScryfall('mythic'), Rarity.mythic);
      expect(Rarity.fromScryfall('special'), Rarity.special);
      expect(Rarity.fromScryfall(null), Rarity.special);
    });
  });
}
