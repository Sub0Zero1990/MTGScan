import 'package:flutter_test/flutter_test.dart';
import 'package:mtg_scanner/core/domain/domain.dart';
import 'package:mtg_scanner/features/catalog/data/name_index.dart';

import 'support/scryfall_fakes.dart';

void main() {
  // ~3000 nomi reali da catalog/card-names (uno ogni 12 + quelli dei test).
  late CardNameIndex index;

  setUpAll(() {
    final names = (fixture('card_names_trimmed.json')['data']! as List)
        .cast<String>();
    index = CardNameIndex(names.map(NameIndexEntry.oracle))
      ..add(
        const NameIndexEntry(
          name: 'Studio Ristico',
          oracleName: 'Rhystic Study',
          lang: CardLanguage.it,
        ),
      )
      ..add(
        const NameIndexEntry(
          name: 'Scopritore di Segreti // Insetto Aberrante',
          oracleName: 'Delver of Secrets // Insectile Aberration',
          lang: CardLanguage.it,
        ),
      )
      ..add(
        const NameIndexEntry(
          name: 'Étude rhystique',
          oracleName: 'Rhystic Study',
          lang: CardLanguage.fr,
        ),
      );
  });

  group('fuzzy: il primo risultato è la carta giusta', () {
    const cases = {
      // Refusi e rumore OCR.
      'Rhystic Studv': 'Rhystic Study',
      'RHYSTIC STUDY': 'Rhystic Study',
      'Rhyst1c 5tudy': 'Rhystic Study',
      'Rhystc Study': 'Rhystic Study',
      'Rhystic Stu': 'Rhystic Study',
      'Rhystic  Study ™': 'Rhystic Study',
      'RhysticStudy': 'Rhystic Study',
      'Lightnin Bolt': 'Lightning Bolt',
      'Lightning Bo1t': 'Lightning Bolt',
      'Ligthning Bolt': 'Lightning Bolt',
      'Smothering Tlthe': 'Smothering Tithe',
      'Cyc1onic Rift': 'Cyclonic Rift',
      'Beast Withn': 'Beast Within',
      'Toxic Deiuge': 'Toxic Deluge',
      'Swords t0 P1owshares': 'Swords to Plowshares',
      'Llanowar Eives': 'Llanowar Elves',
      'Demonic Tutr': 'Demonic Tutor',
      'Counterspel': 'Counterspell',
      'Jace, the Mlnd Scu1ptor': 'Jace, the Mind Sculptor',
      'Liliana Dreadhorde': 'Liliana, Dreadhorde General',
      // Punteggiatura, accenti, apostrofi.
      'Thassas Oracle': "Thassa's Oracle",
      'Urza’s Saga': "Urza's Saga",
      "Lim-Dul's Vault": "Lim-Dûl's Vault",
      'Atraxa Praetors Voice': "Atraxa, Praetors' Voice",
      // Carte a più facce: basta la prima faccia.
      'Delver of Secrets': 'Delver of Secrets // Insectile Aberration',
      'Delver of Secrcts': 'Delver of Secrets // Insectile Aberration',
      'Fire': 'Fire // Ice',
      'Fire // Ice': 'Fire // Ice',
      // Nomi stampati in altre lingue latine → nome oracle.
      'Studio Ristico': 'Rhystic Study',
      'Studio Rist1co': 'Rhystic Study',
      'studio ristico': 'Rhystic Study',
      'Scopritore di Segreti': 'Delver of Secrets // Insectile Aberration',
      'Etude rhystique': 'Rhystic Study',
    };
    for (final MapEntry(key: query, value: expected) in cases.entries) {
      test('"$query" → $expected', () {
        final results = index.search(query, limit: 5);
        expect(results, isNotEmpty);
        expect(results.first.oracleName, expected, reason: '$results');
      });
    }
  });

  test('match sicuri sopra soglia, distinti dai secondi classificati', () {
    final best = index.best('Rhystic Studv')!;
    expect(best.oracleName, 'Rhystic Study');
    expect(best.score, greaterThan(CardNameIndex.confidentThreshold));
    final second = index.search('Rhystic Studv', limit: 2)[1];
    expect(second.score, lessThan(CardNameIndex.confidentThreshold));
  });

  group('best: un match sbagliato è peggio di nessun match', () {
    // Nomi reali che condividono prefissi o parole.
    final small = CardNameIndex(
      [
        'Sol Ring',
        'Soliton',
        'Solarion',
        'Lightning Bolt',
        'Lightning Axe',
        'Lightning Blow',
        'Boltfire',
        'Bolt Bend',
        'Jace Beleren',
        "Jace's Ruse",
        "Teferi's Imp",
        'Teferi, Hero of Dominaria',
        'Study',
        'Study Hall',
        'Rhystic Study',
        'Rhystic Tutor',
        'Elvish Bard',
        'Elvish Mystic',
        "There // They're // Their",
        'The End',
        'Swords to Plowshares',
        'Llanowar Elves',
        'Llanowar Elite',
        'Mountain',
        'Mountain // Mountain',
        'Mountain Goat',
        "Atraxa's Fall",
        'Atraxa, Grand Unifier',
      ].map(NameIndexEntry.oracle),
    );

    const ambiguousOrPartial = [
      'Sol',
      'Lightning',
      'Bolt',
      'Jace',
      'Teferi',
      'Elvish',
      'the',
      'Atraxa',
      'Rhystic',
      'Llanowar Elf',
    ];
    for (final q in ambiguousOrPartial) {
      test('"$q" → nessun match sicuro', () {
        expect(small.best(q), isNull, reason: '${small.search(q, limit: 3)}');
      });
    }

    const confident = {
      'Rhystic Studv': 'Rhystic Study',
      'Lightning Bo1t': 'Lightning Bolt',
      'Mountian': 'Mountain',
      'Swords to Plow': 'Swords to Plowshares',
      'Study': 'Study',
      'Atraxa Grand Unifer': 'Atraxa, Grand Unifier',
    };
    for (final MapEntry(key: q, value: expected) in confident.entries) {
      test('"$q" → $expected (sicuro)', () {
        expect(small.best(q)?.oracleName, expected);
      });
    }
  });

  test('autocompletamento: prefisso → nomi che iniziano così', () {
    final results = index.search('rhys', limit: 5);
    expect(results.map((r) => r.oracleName), contains('Rhystic Study'));
    expect(
      results.every((r) => r.oracleName.toLowerCase().startsWith('rhys')),
      isTrue,
    );
    final lightning = index.search('lightning', limit: 5);
    expect(lightning, hasLength(5));
    expect(
      lightning.every((r) => r.oracleName.startsWith('Lightning')),
      isTrue,
    );
    expect(lightning.map((r) => r.oracleName), contains('Lightning Bolt'));
  });

  test('un risultato per nome oracle (anche con più nomi stampati)', () {
    final results = index.search('Rhystic Study', limit: 10);
    final names = results.map((r) => r.oracleName).toList();
    expect(names.toSet(), hasLength(names.length));
    expect(results.first.score, 1);
    expect(results.first.matchedName, 'Rhystic Study');
  });

  test('query vuote o senza senso → nessun risultato', () {
    expect(index.search(''), isEmpty);
    expect(index.search('   ...  '), isEmpty);
    expect(index.search('xyzzy qwerty'), isEmpty);
    expect(index.best('Rhyzzz Bolt Tutor'), isNull);
  });

  test('exactOracleName', () {
    expect(index.exactOracleName('rhystic study'), 'Rhystic Study');
    expect(index.exactOracleName('Studio Ristico'), 'Rhystic Study');
    expect(index.exactOracleName('Studio Ristico', oracleOnly: true), isNull);
    expect(
      index.exactOracleName('Delver of Secrets'),
      'Delver of Secrets // Insectile Aberration',
    );
    expect(index.exactOracleName('Rhystic Studv'), isNull);
  });

  test('add ignora i duplicati (nome, lingua)', () {
    final small = CardNameIndex([
      const NameIndexEntry.oracle('Sol Ring'),
      const NameIndexEntry.oracle('Sol Ring'),
    ]);
    expect(small.length, 1);
    expect(small.oracleCount, 1);
  });

  group('weightedEditDistance', () {
    test('identità, inserimenti e trasposizioni', () {
      expect(CardNameIndex.weightedEditDistance('abc', 'abc'), 0);
      expect(CardNameIndex.weightedEditDistance('', 'abc'), 3);
      expect(CardNameIndex.weightedEditDistance('abc', 'abxc'), 1);
      expect(CardNameIndex.weightedEditDistance('abcd', 'abdc'), 1);
      expect(CardNameIndex.weightedEditDistance('kitten', 'sitting'), 3);
    });

    test('le confusioni tipiche dell\'OCR costano meno', () {
      expect(
        CardNameIndex.weightedEditDistance('study', 'studv'),
        CardNameIndex.confusableCost,
      );
      expect(
        CardNameIndex.weightedEditDistance('bolt', 'bo1t'),
        CardNameIndex.confusableCost,
      );
      expect(CardNameIndex.weightedEditDistance('bolt', 'boxt'), 1);
    });
  });
}
