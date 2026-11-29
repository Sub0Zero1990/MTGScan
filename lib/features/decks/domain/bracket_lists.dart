// Liste curate per la stima del bracket Commander. NON sono esaustive:
// vedi `docs/decks.md` (sezione "Bracket") per fonti e criteri.
//
// Le chiavi sono nomi oracle inglesi; il confronto avviene sempre con
// `cardNameKey` (prima faccia, minuscolo, senza accenti).

/// Mass land denial: carte che distruggono, esiliano, fanno rimbalzare,
/// tengono TAPpate o cambiano il mana prodotto da 4+ terre per giocatore
/// senza rimpiazzarle (definizione WotC, Commander Brackets beta, feb 2025).
/// Esempi ufficiali: Armageddon, Ruination, Sunder, Winter Orb, Blood Moon.
const List<String> kMassLandDenialCards = [
  // Esempi citati da WotC.
  'Armageddon',
  'Ruination',
  'Sunder',
  'Winter Orb',
  'Blood Moon',
  // Distruzione / esilio / rimbalzo di massa delle terre.
  'Ravages of War',
  'Catastrophe',
  'Cataclysm',
  'Decree of Annihilation',
  'Jokulhaups',
  'Obliterate',
  'Wildfire',
  'Global Ruin',
  'Boom // Bust',
  'Impending Disaster',
  'Destructive Force',
  'Devastation',
  'Fall of the Thran',
  'Keldon Firebombers',
  'Epicenter',
  'Bend or Break',
  'Burning of Xinye',
  'Desolation Angel',
  'Thoughts of Ruin',
  'Tectonic Break',
  'Myojin of Infinite Rage',
  // Terre tenute TAPpate / mana cambiato.
  'Static Orb',
  'Rising Waters',
  'Hokori, Dust Drinker',
  'Magus of the Moon',
  'Back to Basics',
  'Contamination',
  'Infernal Darkness',
  'Stasis',
];

/// Carte che danno turni extra (ricerca Scryfall `o:"extra turn"`, ristretta
/// alle carte che fanno prendere turni extra al proprio controllore e sono
/// giocate in Commander).
const List<String> kExtraTurnCards = [
  'Time Warp',
  'Temporal Manipulation',
  'Capture of Jingzhou',
  'Time Walk',
  'Walk the Aeons',
  'Temporal Mastery',
  'Time Stretch',
  'Expropriate',
  'Nexus of Fate',
  'Temporal Trespass',
  "Karn's Temporal Sundering",
  'Part the Waterveil',
  'Beacon of Tomorrows',
  'Savor the Moment',
  'Final Fortune',
  'Last Chance',
  "Warrior's Oath",
  "Alrund's Epiphany",
  'Time Sieve',
  'Medomai the Ageless',
  "Magistrate's Scepter",
  'Sage of Hours',
  'Temporal Extortion',
  'Lighthouse Chronologist',
  'Notorious Throng',
  'Chance for Glory',
  'Stitch in Time',
  'Rise of the Eldrazi',
  'Plea for Power',
  'Ichormoon Gauntlet',
  'Seedtime',
  'Second Chance',
  'Timestream Navigator',
];

/// Carte di cui un mazzo può contenere un numero qualsiasi di copie (o un
/// limite diverso), oltre alle terre base. Valore = massimo, `null` = senza
/// limite.
const Map<String, int?> kAnyNumberCards = {
  'Relentless Rats': null,
  'Shadowborn Apostle': null,
  'Persistent Petitioners': null,
  'Rat Colony': null,
  "Dragon's Approach": null,
  'Slime Against Humanity': null,
  'Hare Apparent': null,
  'Templar Knight': null,
  'Tempest Hawk': null,
  'Cid, Timeless Artificer': null,
  'Seven Dwarves': 7,
  'Nazgûl': 9,
};

/// Terre base (copie illimitate in ogni formato).
const Set<String> kBasicLandNames = {
  'Plains',
  'Island',
  'Swamp',
  'Mountain',
  'Forest',
  'Wastes',
  'Snow-Covered Plains',
  'Snow-Covered Island',
  'Snow-Covered Swamp',
  'Snow-Covered Mountain',
  'Snow-Covered Forest',
  'Snow-Covered Wastes',
};
