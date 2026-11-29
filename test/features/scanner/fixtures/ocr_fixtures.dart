import 'package:mtg_scanner/core/domain/domain.dart';

/// Testo OCR realistico (righe come le restituisce ML Kit dall'alto in
/// basso, con il rumore tipico) e lettura attesa.
class OcrFixture {
  const OcrFixture(
    this.description,
    this.text, {
    this.title,
    this.setCode,
    this.number,
    this.language,
    this.foil = false,
  });

  final String description;
  final String text;
  final String? title;
  final String? setCode;
  final String? number;
  final CardLanguage? language;
  final bool foil;
}

const List<OcrFixture> kOcrFixtures = [
  // ------------------------------------------------- Cornice M15 (2014–2022)
  OcrFixture(
    'M15: frazione + rarità, pallino, artista e copyright',
    'Rhystic Study 2U\n'
        'Enchantment\n'
        'Whenever an opponent casts a spell, you may draw a\n'
        'card unless that player pays {1}.\n'
        '023/271 R\n'
        'WOT • EN Paul Scott Canavan\n'
        '™ & © 2023 Wizards of the Coast',
    title: 'Rhystic Study',
    setCode: 'wot',
    number: '23',
    language: CardLanguage.en,
  ),
  OcrFixture(
    'M15 foil: stella al posto del pallino',
    'Smothering Tithe 3W\n'
        'Enchantment\n'
        'Whenever an opponent draws a card, that player may pay {2}.\n'
        '022/259 R\n'
        'RNA ★ EN Mark Behm',
    title: 'Smothering Tithe',
    setCode: 'rna',
    number: '22',
    language: CardLanguage.en,
    foil: true,
  ),
  OcrFixture(
    'foil con asterisco letto al posto della stella',
    'Smothering Tithe\n'
        '022/259 R\n'
        'RNA * EN Mark Behm',
    title: 'Smothering Tithe',
    setCode: 'rna',
    number: '22',
    language: CardLanguage.en,
    foil: true,
  ),
  // --------------------------------------------- Formato 2023+ (MOM in poi)
  OcrFixture(
    '2023+: rarità prima del numero a 4 cifre',
    'Beast Within 2G\n'
        'Instant\n'
        'Destroy target permanent. Its controller creates a 3/3 green\n'
        'Beast creature token.\n'
        'U 0280\n'
        'CMM • EN Dave Allsop',
    title: 'Beast Within',
    setCode: 'cmm',
    number: '280',
    language: CardLanguage.en,
  ),
  OcrFixture(
    '2023+: numero a 4 cifre senza totale, rarità dopo',
    'Cyclonic Rift 1U\n'
        'Instant\n'
        '0081 M\n'
        'CMM • EN Chris Rahn',
    title: 'Cyclonic Rift',
    setCode: 'cmm',
    number: '81',
    language: CardLanguage.en,
  ),
  OcrFixture(
    'solo "0023" sopra la riga del set',
    'Rhystic Study\n'
        '0023\n'
        'WOT • EN',
    title: 'Rhystic Study',
    setCode: 'wot',
    number: '23',
    language: CardLanguage.en,
  ),
  // -------------------------------------------------------- Lingue latine
  OcrFixture(
    'italiano: nome stampato e IT',
    'Fulmine R\n'
        'Istantaneo\n'
        'Fulmine infligge 3 danni a un qualsiasi bersaglio.\n'
        '187/361 C\n'
        'CLB • IT Christopher Moeller',
    title: 'Fulmine',
    setCode: 'clb',
    number: '187',
    language: CardLanguage.it,
  ),
  OcrFixture(
    'tedesco',
    'Wirbelnder Riss 1U\n'
        'Spontanzauber\n'
        'Überladung {6}{U}\n'
        '081/436 M\n'
        'CMM • DE Chris Rahn',
    title: 'Wirbelnder Riss',
    setCode: 'cmm',
    number: '81',
    language: CardLanguage.de,
  ),
  OcrFixture(
    'francese con accenti',
    'Dîme étouffante 3W\n'
        'Enchantement\n'
        '022/259 R\n'
        'RNA • FR Mark Behm',
    title: 'Dîme étouffante',
    setCode: 'rna',
    number: '22',
    language: CardLanguage.fr,
  ),
  OcrFixture(
    'spagnolo: le carte stampano SP',
    'Diezmo asfixiante\n'
        'Encantamiento\n'
        '022/259 R\n'
        'RNA • SP Mark Behm',
    title: 'Diezmo asfixiante',
    setCode: 'rna',
    number: '22',
    language: CardLanguage.es,
  ),
  OcrFixture(
    'portoghese',
    'Besta Interior 2G\n'
        'Mágica Instantânea\n'
        '280/436 U\n'
        'CMM • PT Dave Allsop',
    title: 'Besta Interior',
    setCode: 'cmm',
    number: '280',
    language: CardLanguage.pt,
  ),
  OcrFixture(
    'giapponese: niente titolo latino, lingua sì',
    '稲妻\n'
        'インスタント\n'
        '187/361 C\n'
        'CLB • JP Christopher Moeller',
    setCode: 'clb',
    number: '187',
    language: CardLanguage.ja,
  ),
  // -------------------------------------------------------- Rumore OCR
  OcrFixture(
    'O al posto di 0 nel numero',
    'Rhystic Study\n'
        'O23/27l R\n'
        'WOT • EN Paul Scott Canavan',
    title: 'Rhystic Study',
    setCode: 'wot',
    number: '23',
    language: CardLanguage.en,
  ),
  OcrFixture(
    'l al posto di 1 nel numero e nella lingua (lT)',
    'Fulmine\n'
        'l87/36l C\n'
        'CLB • lT Christopher Moeller',
    title: 'Fulmine',
    setCode: 'clb',
    number: '187',
    language: CardLanguage.it,
  ),
  OcrFixture(
    'S al posto di 5 e I al posto di 1',
    'Sol Ring 1\n'
        'Artifact\n'
        '4I0/436 U\n'
        'CMM • EN Mike Bierek',
    title: 'Sol Ring',
    setCode: 'cmm',
    number: '410',
    language: CardLanguage.en,
  ),
  OcrFixture(
    'S letto al posto di 5 (numero 25)',
    'Counterspell UU\n'
        '02S/281 C\n'
        'DMR • EN',
    title: 'Counterspell',
    setCode: 'dmr',
    number: '25',
    language: CardLanguage.en,
  ),
  OcrFixture(
    'cifre nel titolo (L1ghtning) e costo tra parentesi',
    'L1ghtning Bolt {R}\n'
        'Instant\n'
        '0187 C\n'
        'CLB • EN',
    title: 'Lightning Bolt',
    setCode: 'clb',
    number: '187',
    language: CardLanguage.en,
  ),
  OcrFixture(
    'pallino letto come punto attaccato',
    'Toxic Deluge\n'
        '189/436 R\n'
        'CMM.EN Svetlin Velinov',
    title: 'Toxic Deluge',
    setCode: 'cmm',
    number: '189',
    language: CardLanguage.en,
  ),
  OcrFixture(
    'pallino perso: SET LINGUA in maiuscolo',
    'Arcane Signet\n'
        '297/436 C\n'
        'CMM EN Dan Frazier',
    title: 'Arcane Signet',
    setCode: 'cmm',
    number: '297',
    language: CardLanguage.en,
  ),
  OcrFixture(
    'righe del collezionista fuse in una',
    'Rhystic Study\n'
        'Enchantment\n'
        '023/271 R WOT • EN Paul Scott Canavan',
    title: 'Rhystic Study',
    setCode: 'wot',
    number: '23',
    language: CardLanguage.en,
  ),
  OcrFixture(
    'spazi attorno alla barra e minuscole nella riga del set',
    'Grizzly Bears 1G\n'
        '231 / 281 C\n'
        'dmr • en',
    title: 'Grizzly Bears',
    setCode: 'dmr',
    number: '231',
    language: CardLanguage.en,
  ),
  OcrFixture(
    'set code letto con 0 al posto di O (corretto dal resolver)',
    'Rhystic Study\n'
        '023/271 R\n'
        'W0T • EN',
    title: 'Rhystic Study',
    setCode: 'w0t',
    number: '23',
    language: CardLanguage.en,
  ),
  // ------------------------------------------------- Set code 3–5 caratteri
  OcrFixture(
    'set code con cifre (2X2)',
    'Toxic Deluge\n'
        '085/331 R\n'
        '2X2 • EN',
    title: 'Toxic Deluge',
    setCode: '2x2',
    number: '85',
    language: CardLanguage.en,
  ),
  OcrFixture(
    'set code di 4 caratteri (PLST) e numero con suffisso',
    'Lightning Bolt\n'
        '123a\n'
        'PLST • EN',
    title: 'Lightning Bolt',
    setCode: 'plst',
    number: '123a',
    language: CardLanguage.en,
  ),
  OcrFixture(
    'set code di 5 caratteri con cifre (PAL00), foil',
    'Sol Ring\n'
        'R 0001\n'
        'PAL00 ★ EN',
    title: 'Sol Ring',
    setCode: 'pal00',
    number: '1',
    language: CardLanguage.en,
    foil: true,
  ),
  // ------------------------------------------------------ Cornici vecchie
  OcrFixture(
    'cornice anni 90: nessuna riga collezionista',
    'Lightning Bolt\n'
        'Instant\n'
        'Lightning Bolt deals 3 damage to target creature or player.\n'
        'Illus. Christopher Rush\n'
        '© 1993 Wizards of the Coast, Inc.',
    title: 'Lightning Bolt',
  ),
  OcrFixture(
    '8th Edition–M14: numero accanto al copyright, nessun set',
    'Rhystic Study\n'
        'Enchantment\n'
        'Whenever an opponent casts a spell, you may draw a card\n'
        'unless that player pays {1}.\n'
        'Illus. Paul Scott Canavan\n'
        '™ & © 2000 Wizards of the Coast, Inc. 45/143',
    title: 'Rhystic Study',
    number: '45',
  ),
  OcrFixture(
    'anno del copyright non scambiato per numero',
    'Counterspell\n'
        'Instant\n'
        '© 1995 Wizards of the Coast',
    title: 'Counterspell',
  ),
  OcrFixture(
    'forza/costituzione letta tra regole e riga collezionista',
    'Grizzly Bears 1G\n'
        'Creature — Bear\n'
        '2/2\n'
        '231/281 C\n'
        'DMR • EN Jeff Laubenstein',
    title: 'Grizzly Bears',
    setCode: 'dmr',
    number: '231',
    language: CardLanguage.en,
  ),
  OcrFixture(
    'cornice vecchia con forza/costituzione: non è un numero',
    'Grizzly Bears\n'
        'Summon Bears\n'
        'Illus. Jeff A. Menges\n'
        '2/2\n'
        '© 1993 Wizards of the Coast, Inc.',
    title: 'Grizzly Bears',
  ),
  // ------------------------------------------------------- Nomi speciali
  OcrFixture(
    'nome con virgola e apostrofo, costo di mana in lettere',
    "Atraxa, Praetors' Voice GWUB\n"
        'Legendary Creature — Phyrexian Angel Horror\n'
        'Flying, vigilance, deathtouch, lifelink\n'
        '001/436 M\n'
        'CMM • EN Victor Adame Minguez',
    title: "Atraxa, Praetors' Voice",
    setCode: 'cmm',
    number: '1',
    language: CardLanguage.en,
  ),
  OcrFixture(
    'simboli di bordo prima del titolo',
    '| ) Grizzly Bears\n'
        'Creature — Bear\n'
        '231/281 C\n'
        'DMR • EN',
    title: 'Grizzly Bears',
    setCode: 'dmr',
    number: '231',
    language: CardLanguage.en,
  ),
  // ----------------------------------------------------------- Frame vuoti
  OcrFixture('frame vuoto', ''),
  OcrFixture('solo rumore', '|||\n.-,\n~'),
  OcrFixture(
    'solo testo delle regole (carta tagliata fuori)',
    'Whenever an opponent casts a spell, you may draw a card unless\n'
        'that player pays {1}.',
  ),
];
