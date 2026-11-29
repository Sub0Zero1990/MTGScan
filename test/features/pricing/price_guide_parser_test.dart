import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mtg_scanner/core/domain/domain.dart';
import 'package:mtg_scanner/features/pricing/data/price_guide_entry.dart';
import 'package:mtg_scanner/features/pricing/data/price_guide_parser.dart';

import 'support.dart';

Future<List<PriceGuideEntry>> parseChunked(
  PriceGuideStreamParser parser,
  String text,
  int size,
) async {
  final chunks = [
    for (var i = 0; i < text.length; i += size)
      text.substring(i, i + size > text.length ? text.length : i + size),
  ];
  final batches = await parser.parse(Stream.fromIterable(chunks)).toList();
  return batches.expand((b) => b).toList();
}

void main() {
  final fixture = readPriceGuideFixture();

  group('guideMoney: euro JSON → centesimi con (x * 100).round()', () {
    test('double e int', () {
      expect(guideMoney(0.07), const Money(7)); // 7.000000000000001
      expect(guideMoney(37.22), const Money(3722));
      expect(guideMoney(1059.89), const Money(105989)); // 105988.99999…
      expect(guideMoney(28), const Money(2800));
      expect(guideMoney(71800), const Money(7180000));
    });

    test('0, negativi, null e non numeri = nessun dato', () {
      expect(guideMoney(0), isNull);
      expect(guideMoney(-1.5), isNull);
      expect(guideMoney(null), isNull);
      expect(guideMoney('3.50'), isNull);
      expect(guideMoney(double.nan), isNull);
    });
  });

  group('PriceGuideStreamParser sulla fixture reale', () {
    test('intestazione e tutti i prodotti', () {
      final parser = PriceGuideStreamParser();
      final entries = parser.parseString(fixture);
      expect(parser.version, 1);
      expect(parser.createdAtRaw, '2026-11-29T02:46:32+0100');
      expect(parser.createdAt, DateTime.utc(2026, 11, 29, 1, 46, 32));
      expect(entries, hasLength(16));
      expect(parser.entriesSeen, 16);
    });

    test('Rhystic Study (Prophecy, idProduct 3939)', () {
      final e = PriceGuideStreamParser()
          .parseString(fixture)
          .singleWhere((e) => e.idProduct == 3939);
      expect(e.idCategory, 1);
      expect(e.low, const Money(2800));
      expect(e.trend, const Money(3722));
      expect(e.avg, const Money(3761));
      expect(e.avg1, const Money(4164));
      expect(e.avg7, const Money(3734));
      expect(e.avg30, const Money(3788));
      expect(e.lowFoil, const Money(14500));
      expect(e.trendFoil, const Money(26500));
      expect(e.avg7Foil, const Money(27057));
      expect(e.isMagicSingle, isTrue);
    });

    test('trend 0 (stampa solo foil) e chiavi foil assenti', () {
      final entries = PriceGuideStreamParser().parseString(fixture);
      final foilOnly = entries.singleWhere((e) => e.idProduct == 728563);
      expect(foilOnly.trend, isNull);
      expect(foilOnly.trendFoil, const Money(105989));
      final noFoilKeys = entries.singleWhere((e) => e.idProduct == 16644);
      expect(noFoilKeys.trendFoil, isNull);
      expect(noFoilKeys.trend, const Money(2));
      final empty = entries.singleWhere((e) => e.idProduct == 16648);
      expect(empty.isEmpty, isTrue);
      final sealed = entries.singleWhere((e) => e.idCategory == 19);
      expect(sealed.isMagicSingle, isFalse);
    });

    test('stesso risultato con qualunque taglio dei chunk', () async {
      final whole = PriceGuideStreamParser().parseString(fixture);
      for (final size in [1, 2, 7, 64, 1000]) {
        final parser = PriceGuideStreamParser();
        final chunked = await parseChunked(parser, fixture, size);
        expect(chunked.map((e) => e.idProduct), whole.map((e) => e.idProduct));
        expect(chunked.map((e) => e.trendFoil), whole.map((e) => e.trendFoil));
        expect(parser.createdAtRaw, '2026-11-29T02:46:32+0100');
      }
    });

    test('byte UTF-8 in streaming', () async {
      final response = chunkedBody(fixture, chunkSize: 13);
      final parser = PriceGuideStreamParser();
      final batches = await parser.parseBytes(response.stream).toList();
      expect(batches.expand((b) => b), hasLength(16));
    });
  });

  group('robustezza', () {
    test('file troncato → FormatException', () async {
      final truncated = fixture.substring(0, fixture.length ~/ 2);
      expect(
        () => PriceGuideStreamParser().parseString(truncated),
        throwsFormatException,
      );
      await expectLater(
        parseChunked(PriceGuideStreamParser(), truncated, 50),
        throwsFormatException,
      );
    });

    test('chiavi sconosciute, oggetti annidati, stringhe con parentesi', () {
      const json = '''
{
  "note": "testo con } e ] e \\" e {",
  "meta": {"a": [1, 2, {"b": "}"}]},
  "priceGuides": [
    {"idProduct": 5, "idCategory": 1, "trend": 1.5, "extra": {"x": "]"}},
    {"idProduct": "non intero", "trend": 2},
    {"idProduct": 6, "trend": 0.1}
  ],
  "version": 2,
  "createdAt": "2027-01-01T03:00:00+0100"
}''';
      final parser = PriceGuideStreamParser();
      final entries = parser.parseString(json);
      expect(entries.map((e) => e.idProduct), [5, 6]);
      expect(entries.first.trend, const Money(150));
      expect(entries.last.idCategory, isNull);
      expect(entries.last.isMagicSingle, isTrue);
      expect(parser.version, 2);
      expect(parser.createdAt, DateTime.utc(2027, 1, 1, 2));
      expect(parser.entriesSeen, 3);
    });

    test('documento non oggetto o con dati dopo la fine', () {
      expect(
        () => PriceGuideStreamParser().parseString('[1,2]'),
        throwsFormatException,
      );
      expect(
        () => PriceGuideStreamParser().parseString('{"priceGuides":[]} {}'),
        throwsFormatException,
      );
    });

    test('price guide vuoto è valido per il parser', () {
      expect(
        PriceGuideStreamParser().parseString('{"priceGuides":[]}'),
        isEmpty,
      );
    });
  });
}
