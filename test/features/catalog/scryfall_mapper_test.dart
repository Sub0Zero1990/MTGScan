import 'package:flutter_test/flutter_test.dart';
import 'package:mtg_scanner/core/domain/domain.dart';
import 'package:mtg_scanner/features/catalog/data/scryfall/scryfall_mapper.dart';

import 'support/scryfall_fakes.dart';

void main() {
  group('cardPrint', () {
    test('Rhystic Study WOT 25 (EN): id, prezzi, game changer, immagini', () {
      final p = ScryfallMapper.cardPrint(fixture('card_wot_25.json'))!;

      expect(p.scryfallId, '043b2d30-a40f-4d47-933b-80544512f9c2');
      expect(p.oracleId, '53236dd7-845a-444c-96d5-f41ed7325d8f');
      expect(p.oracleName, 'Rhystic Study');
      expect(p.printedName, isNull);
      expect(p.setCode, 'wot');
      expect(p.setLabel, 'WOT');
      expect(p.setName, 'Wilds of Eldraine: Enchanting Tales');
      expect(p.collectorNumber, '25');
      expect(p.lang, CardLanguage.en);
      expect(p.rarity, Rarity.mythic);
      expect(p.colors, [MtgColor.blue]);
      expect(p.colorIdentity, [MtgColor.blue]);
      expect(p.manaCost, '{2}{U}');
      expect(p.cmc, 3);
      expect(p.typeLine, 'Enchantment');
      expect(p.cardmarketId, 728403);
      expect(p.gameChanger, isTrue);
      expect(p.priceEur, const Money(5949));
      expect(p.priceEurFoil, const Money(10947));
      expect(p.hasNonFoil, isTrue);
      expect(p.hasFoil, isTrue);
      expect(
        p.imageSmall,
        startsWith('https://cards.scryfall.io/small/front/'),
      );
      expect(
        p.imageNormal,
        startsWith('https://cards.scryfall.io/normal/front/'),
      );
      expect(p.imageArtCrop, contains('/art_crop/'));
      expect(p.legalities['commander'], 'legal');
      expect(p.releasedAt, DateTime.utc(2023, 9, 8));
    });

    test('stampa italiana: printed_name, niente prezzi né cardmarket_id', () {
      final p = ScryfallMapper.cardPrint(fixture('card_wot_25_it.json'))!;
      expect(p.lang, CardLanguage.it);
      expect(p.oracleName, 'Rhystic Study');
      expect(p.printedName, 'Studio Ristico');
      expect(p.displayName, 'Studio Ristico');
      expect(p.cardmarketId, isNull);
      expect(p.priceEur, isNull);
      expect(p.priceEurFoil, isNull);
      expect(p.gameChanger, isTrue);
    });

    test('carta a due facce (transform): dati dalle card_faces', () {
      final p = ScryfallMapper.cardPrint(fixture('card_isd_51_dfc.json'))!;
      expect(p.oracleName, 'Delver of Secrets // Insectile Aberration');
      expect(p.imageSmall, contains('/small/front/'));
      expect(p.imageNormal, contains('/normal/front/'));
      expect(p.colors, [MtgColor.blue]);
      expect(p.manaCost, '{U}');
      expect(p.typeLine, 'Creature — Human Wizard // Creature — Human Insect');
      expect(p.cardmarketId, 250620);
      expect(p.priceEur, const Money(53));
      expect(p.priceEurFoil, const Money(332));
      expect(p.printedName, isNull);
    });

    test('DFC italiana: nome stampato composto dalle facce', () {
      final p = ScryfallMapper.cardPrint(fixture('card_isd_51_it_dfc.json'))!;
      expect(p.lang, CardLanguage.it);
      expect(p.printedName, 'Scopritore di Segreti // Insetto Aberrante');
      expect(p.imageNormal, contains('/normal/front/'));
    });

    test('carta split: immagini al livello principale, costo per faccia', () {
      final p = ScryfallMapper.cardPrint(fixture('card_fire_ice_split.json'))!;
      expect(p.oracleName, 'Fire // Ice');
      expect(p.imageNormal, isNotNull);
      expect(p.manaCost, '{1}{R} // {1}{U}');
      expect(p.colors, [MtgColor.blue, MtgColor.red]);
    });

    test('pagina di ricerca: tutte le stampe mappate', () {
      final data = (fixture('search_rhystic_study.json')['data']! as List)
          .cast<Map<String, Object?>>();
      final prints = data.map(ScryfallMapper.cardPrint).toList();
      expect(prints, everyElement(isNotNull));
      expect(prints.first!.setCode, 'fca');
      expect(prints.map((p) => p!.oracleName).toSet(), {'Rhystic Study'});
    });

    test('lingue non gestite e oggetti non card → null', () {
      final ph = {...fixture('card_wot_25.json'), 'lang': 'ph'};
      expect(ScryfallMapper.cardPrint(ph), isNull);
      expect(ScryfallMapper.cardPrint(fixture('error_not_found.json')), isNull);
    });
  });

  test('set: codice, nome, data, icona, numero di carte', () {
    final data = (fixture('sets_trimmed.json')['data']! as List)
        .cast<Map<String, Object?>>();
    final wot = ScryfallMapper.set(data.firstWhere((s) => s['code'] == 'wot'))!;
    expect(wot.name, 'Wilds of Eldraine: Enchanting Tales');
    expect(wot.releasedAt, DateTime.utc(2023, 9, 8));
    expect(wot.iconSvgUri, startsWith('https://svgs.scryfall.io/sets/'));
    expect(wot.cardCount, greaterThan(0));
  });

  test('parseEur: stringhe Scryfall in centesimi, senza double', () {
    expect(ScryfallMapper.parseEur('4.34'), const Money(434));
    expect(ScryfallMapper.parseEur('38.5'), const Money(3850));
    expect(ScryfallMapper.parseEur('650.00'), const Money(65000));
    expect(ScryfallMapper.parseEur('0.05'), const Money(5));
    expect(ScryfallMapper.parseEur('12'), const Money(1200));
    expect(ScryfallMapper.parseEur('1.239'), const Money(123));
    expect(ScryfallMapper.parseEur(null), isNull);
    expect(ScryfallMapper.parseEur(''), isNull);
    expect(ScryfallMapper.parseEur('n/a'), isNull);
  });
}
