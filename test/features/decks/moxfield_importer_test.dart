import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http_mock_adapter/http_mock_adapter.dart';
import 'package:mtg_scanner/core/contracts/contracts.dart';
import 'package:mtg_scanner/core/domain/domain.dart';
import 'package:mtg_scanner/features/decks/data/text_deck_importer.dart';
import 'package:mtg_scanner/features/decks/domain/moxfield.dart';

Map<String, dynamic> _fixture() => jsonDecode(
  File('test/features/decks/fixtures/moxfield_deck_v3.json').readAsStringSync(),
) as Map<String, dynamic>;

void main() {
  const id = 'AbCdEf123_-x';
  final api = Moxfield.apiUri(id).toString();

  group('Moxfield link', () {
    test('publicId da varie forme di link', () {
      for (final link in [
        'https://www.moxfield.com/decks/$id',
        'https://moxfield.com/decks/$id/primer',
        'http://www.moxfield.com/decks/$id?tab=stats',
        'moxfield.com/decks/$id#x',
        '  https://www.MOXFIELD.com/decks/$id  ',
      ]) {
        expect(Moxfield.publicIdOf(link), id, reason: link);
      }
      for (final bad in [
        'https://www.moxfield.com/users/abc',
        'https://archidekt.com/decks/123',
        '1 Sol Ring',
        'https://evil.com/moxfield.com/decks/abc',
      ]) {
        expect(Moxfield.publicIdOf(bad), isNull, reason: bad);
      }
    });

    test('formati Moxfield', () {
      expect(Moxfield.formatOf('commander'), DeckFormat.commander);
      expect(Moxfield.formatOf('historicBrawl'), DeckFormat.brawl);
      expect(Moxfield.formatOf('modern'), DeckFormat.modern);
      expect(Moxfield.formatOf('oathbreaker'), DeckFormat.other);
      expect(Moxfield.formatOf(null), isNull);
    });
  });

  group('Moxfield JSON v3 (fixture)', () {
    test('mappa boards, sezioni, finiture e stampe', () {
      final r = Moxfield.parseDeckJson(_fixture(), publicId: id);
      expect(r.name, 'Atraxa Superfriends');
      expect(r.format, DeckFormat.commander);
      expect(r.source, DeckSource.moxfield);
      expect(r.sourceUrl, 'https://www.moxfield.com/decks/$id');
      expect(
        r.entries.map((e) => (e.cardName, e.quantity, e.section, e.foil)),
        [
          ("Atraxa, Praetors' Voice", 1, DeckSection.commander, false),
          ('Cyclonic Rift', 1, DeckSection.mainboard, false),
          ('Liliana, Dreadhorde General', 2, DeckSection.mainboard, false),
          ('The Chain Veil', 1, DeckSection.mainboard, true), // etched
          ('Toxic Deluge', 1, DeckSection.mainboard, true),
          // Compagno nel sideboard, come MTGA.
          ('Lurrus of the Dream-Den', 1, DeckSection.sideboard, false),
          ('Sol Ring', 1, DeckSection.maybeboard, false),
        ],
      );
      final rift = r.entries.firstWhere((e) => e.cardName == 'Cyclonic Rift');
      expect(rift.scryfallId, 'demo-cyclonic-rift-cmm-81');
      expect(rift.setCode, 'cmm');
      expect(rift.collectorNumber, '81');
      // Set in maiuscolo normalizzato, token ignorati.
      expect(
        r.entries.firstWhere((e) => e.cardName == 'Toxic Deluge').setCode,
        'cmm',
      );
      expect(r.entries.any((e) => e.cardName == 'Zombie Army'), isFalse);
    });

    test('forma v2 (board al primo livello) tollerata', () {
      final r = Moxfield.parseDeckJson({
        'name': 'Vecchio',
        'format': 'modern',
        'mainboard': {
          'Lightning Bolt': {
            'quantity': 4,
            'isFoil': true,
            'card': {'name': 'Lightning Bolt', 'set': 'clb', 'cn': '187'},
          },
        },
        'sideboard': {
          'Shock': {'quantity': 2},
        },
      }, publicId: 'x');
      expect(
        r.entries.map((e) => (e.cardName, e.quantity, e.section, e.foil)),
        [
          ('Lightning Bolt', 4, DeckSection.mainboard, true),
          ('Shock', 2, DeckSection.sideboard, false),
        ],
      );
    });

    test('JSON senza carte → FormatException', () {
      expect(
        () => Moxfield.parseDeckJson({'name': 'x'}, publicId: 'x'),
        throwsFormatException,
      );
    });
  });

  group('TextDeckImporter.importFromUrl', () {
    late Dio dio;
    late DioAdapter adapter;
    late TextDeckImporter importer;

    setUp(() {
      dio = Dio();
      adapter = DioAdapter(dio: dio);
      importer = TextDeckImporter(dio: dio);
    });

    test('isSupportedUrl', () {
      expect(
        importer.isSupportedUrl('https://www.moxfield.com/decks/$id'),
        true,
      );
      expect(importer.isSupportedUrl('4 Lightning Bolt'), isFalse);
    });

    test('successo: chiama l\'endpoint v3 e mappa il mazzo', () async {
      adapter.onGet(api, (s) => s.reply(200, _fixture()));
      final r = await importer.importFromUrl(
        Uri.parse('https://www.moxfield.com/decks/$id'),
      );
      expect(r.source, DeckSource.moxfield);
      expect(r.cardCount, 8);
    });

    Future<DeckImportException> failure() async {
      try {
        await importer.importFromUrl(
          Uri.parse('https://www.moxfield.com/decks/$id'),
        );
      } on DeckImportException catch (e) {
        return e;
      }
      fail('nessuna eccezione');
    }

    test('Cloudflare 403 → "incolla la lista"', () async {
      adapter.onGet(
        api,
        (s) =>
            s.reply(403, '<!DOCTYPE html><title>Attention Required!</title>'),
      );
      final e = await failure();
      expect(e.suggestPaste, isTrue);
      expect(e.message, contains('incolla la lista'));
    });

    test('404 → mazzo non trovato o privato', () async {
      adapter.onGet(api, (s) => s.reply(404, {'error': 'not found'}));
      final e = await failure();
      expect(e.message, contains('non trovato'));
      expect(e.suggestPaste, isTrue);
    });

    test('200 con HTML (pagina di verifica) → incolla la lista', () async {
      adapter.onGet(api, (s) => s.reply(200, '<html>challenge</html>'));
      final e = await failure();
      expect(e.message, contains('incolla la lista'));
    });

    test('errore di rete → riprova o incolla', () async {
      adapter.onGet(
        api,
        (s) => s.throws(
          0,
          DioException.connectionError(
            requestOptions: RequestOptions(path: api),
            reason: 'offline',
          ),
        ),
      );
      final e = await failure();
      expect(e.message, contains('incolla la lista'));
    });

    test('link non Moxfield → eccezione', () async {
      expect(
        () => importer.importFromUrl(Uri.parse('https://archidekt.com/x')),
        throwsA(isA<DeckImportException>()),
      );
    });
  });
}
