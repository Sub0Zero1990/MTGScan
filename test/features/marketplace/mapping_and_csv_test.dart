import 'package:flutter_test/flutter_test.dart';
import 'package:mtg_scanner/core/domain/domain.dart';
import 'package:mtg_scanner/features/marketplace/data/cardmarket_csv_exporter.dart';
import 'package:mtg_scanner/features/marketplace/data/cardtrader_mapping.dart';
import 'package:mtg_scanner/features/marketplace/data/cardtrader_models.dart';

import 'cardtrader_test_utils.dart';

void main() {
  group('mappatura CardTrader', () {
    test('condizioni MT..PO ↔ scala CardTrader, uno a uno e in ordine', () {
      expect(
        Condition.values.map(CardTraderMapping.condition).toList(),
        CardTraderMapping.conditions,
      );
      expect(
        CardTraderMapping.condition(Condition.excellent),
        'Slightly Played',
      );
      expect(CardTraderMapping.condition(Condition.lightPlayed), 'Played');
      for (final c in Condition.values) {
        expect(
          CardTraderMapping.conditionFrom(CardTraderMapping.condition(c)),
          c,
        );
      }
      expect(CardTraderMapping.conditionFrom('near mint'), Condition.nearMint);
      expect(CardTraderMapping.conditionFrom('Very Poor'), isNull);
      expect(CardTraderMapping.conditionFrom(null), isNull);
    });

    test('condizione non ammessa dal blueprint: la prima peggiore', () {
      const allowed = ['Near Mint', 'Slightly Played', 'Played', 'Poor'];
      expect(
        CardTraderMapping.conditionFor(Condition.mint, allowed),
        'Near Mint',
      );
      expect(CardTraderMapping.conditionFor(Condition.good, allowed), 'Played');
      expect(CardTraderMapping.conditionFor(Condition.played, allowed), 'Poor');
      expect(
        CardTraderMapping.conditionFor(Condition.poor, ['Near Mint']),
        isNull,
      );
      expect(
        CardTraderMapping.conditionFor(Condition.good, null),
        'Moderately Played',
      );
    });

    test('lingue: codici CardTrader e inversi (anche ISO)', () {
      expect(
        {for (final l in CardLanguage.values) l: CardTraderMapping.language(l)},
        {
          CardLanguage.en: 'en',
          CardLanguage.it: 'it',
          CardLanguage.fr: 'fr',
          CardLanguage.de: 'de',
          CardLanguage.es: 'es',
          CardLanguage.pt: 'pt',
          CardLanguage.ja: 'jp',
          CardLanguage.ko: 'kr',
          CardLanguage.ru: 'ru',
          CardLanguage.zhs: 'zh-CN',
          CardLanguage.zht: 'zh-TW',
        },
      );
      for (final l in CardLanguage.values) {
        expect(
          CardTraderMapping.languageFrom(CardTraderMapping.language(l)),
          l,
        );
      }
      expect(CardTraderMapping.languageFrom('ja'), CardLanguage.ja);
      expect(CardTraderMapping.languageFrom('ko'), CardLanguage.ko);
      expect(CardTraderMapping.languageFrom('xx'), isNull);
    });

    test('user_data_field e prezzo nel payload', () {
      expect(CardTraderMapping.userDataFor(42), 'mtgscanner:item:42');
      expect(CardTraderMapping.inventoryItemIdFrom('mtgscanner:item:42'), 42);
      expect(CardTraderMapping.inventoryItemIdFrom('warehouse B'), isNull);
      expect(CardTraderMapping.priceForPayload(const Money(3850)), 38.5);
      expect(CardTraderMapping.priceForPayload(const Money(1999)), 19.99);
      expect(CardTraderMapping.priceForPayload(const Money(4000)), 40);
      expect(CardTraderMapping.priceForPayload(const Money(5)), 0.05);
    });

    test('DTO tolleranti: prezzi in cents o price_cents, campi mancanti', () {
      final a = CtMarketplaceProduct.tryParse({
        'id': 1,
        'blueprint_id': 2,
        'price': {'cents': 150, 'currency': 'EUR'},
        'properties_hash': {'condition': 'Near Mint', 'mtg_foil': 'true'},
      });
      expect(a?.priceCents, 150);
      expect(a?.foil, isTrue);
      expect(a?.language, isNull);
      expect(CtMarketplaceProduct.tryParse({'id': 1}), isNull);
      final p = CtProduct.fromJson({
        'id': '7',
        'blueprint_id': 2,
        'price_cents': 99,
        'quantity': 3,
        'user_data_field': 'mtgscanner:item:5',
      });
      expect((p.id, p.priceCents, p.quantity), (7, 99, 3));
      final info = CtInfo.fromJson({
        'id': 1,
        'name': 'App',
        'user': {'id': 9, 'username': 'davide'},
      });
      expect((info.userId, info.username), (9, 'davide'));
      // Richiesta di annullamento ancora aperta: la copia è impegnata.
      // Escluderla farebbe perdere la vendita se la richiesta viene
      // respinta (la finestra del polling nel frattempo è andata avanti).
      expect(
        CtOrder.fromJson({'id': 1, 'state': 'request_for_cancel'}).isSale,
        isTrue,
      );
      expect(CtOrder.fromJson({'id': 1, 'state': 'canceled'}).isSale, isFalse);
    });
  });

  group('CSV Cardmarket', () {
    final exporter = CardmarketCsvExporter(
      clock: () => DateTime(2026, 11, 29, 9, 5),
    );

    test('intestazione, separatore e righe nel formato Manage Stock', () {
      final file = exporter.exportStock([
        ctRequest(ctRhystic, itemId: 1),
        ctRequest(
          ctBoltIt,
          itemId: 4,
          quantity: 3,
          price: const Money(120),
          condition: Condition.excellent,
          foil: true,
        ),
      ]);
      expect(file.fileName, 'cardmarket-stock-20261129-0905.csv');
      expect(file.mimeType, 'text/csv');
      expect(file.rowCount, 2);
      expect(
        file.content,
        'idProduct;groupCount;price;idLanguage;condition;isFoil;isSigned;'
        'isAltered;isPlayset;isReverseHolo;isFirstEd;isFullArt;isUberRare;'
        'isWithDie\n'
        '727001;1;38.50;1;2;;;;;;;;;\n'
        '650187;3;1.20;5;3;1;;;;;;;;\n',
      );
      for (final line in file.content.trim().split('\n')) {
        expect(line.split(';'), hasLength(14));
      }
    });

    test('codici lingua (1..11) e condizione (1..7) di Cardmarket', () {
      for (final l in CardLanguage.values) {
        final row = CardmarketCsvExporter.row(
          ctRequest(ctRhystic, itemId: 1, language: l),
        )!;
        expect(row.split(';')[3], '${l.cardmarketId}');
      }
      expect(
        [for (final l in CardLanguage.values) l.cardmarketId]..sort(),
        List.generate(11, (i) => i + 1),
      );
      for (final c in Condition.values) {
        final row = CardmarketCsvExporter.row(
          ctRequest(ctRhystic, itemId: 1, condition: c),
        )!;
        expect(row.split(';')[4], '${c.index + 1}');
      }
    });

    test('prezzi con il punto, sempre due decimali, senza double', () {
      expect(CardmarketCsvExporter.formatPrice(const Money(5)), '0.05');
      expect(CardmarketCsvExporter.formatPrice(const Money(10)), '0.10');
      expect(CardmarketCsvExporter.formatPrice(const Money(123456)), '1234.56');
      expect(CardmarketCsvExporter.formatPrice(const Money(-1)), '0.00');
    });

    test('righe senza idProduct o quantità saltate', () {
      final file = exporter.exportStock([
        ctRequest(ctTithe, itemId: 3),
        ctRequest(ctRhystic, itemId: 1, quantity: 0),
        ctRequest(ctRhystic, itemId: 2),
      ]);
      expect(file.rowCount, 1);
      expect(file.content.trim().split('\n'), hasLength(2));
    });
  });
}
