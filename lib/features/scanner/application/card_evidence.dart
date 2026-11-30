import '../../../core/domain/domain.dart';
import '../../../core/utils/text.dart';
import 'card_clusterer.dart';
import 'ocr_frame.dart';
import 'ocr_parser.dart';

/// Quanto è sicuro che una lettura sia una carta Magic vera e non una
/// scritta qualunque (scatole, libri, schermi, cartellini).
enum CardEvidence {
  /// Nessuna prova: nessuna ricerca nel catalogo e nessun evento, nemmeno
  /// "non riconosciuta".
  none,

  /// Solo un titolo con la forma del titolo di una carta (una riga corta,
  /// la più grande, con lo spazio vuoto dell'illustrazione sotto e la riga
  /// del tipo più in basso, ma senza riga collezionista): vale solo se l'indice **locale** dei nomi
  /// lo riconosce con sicurezza (`CatalogRepository.localCardName`); mai
  /// una ricerca su Scryfall.
  title,

  /// Struttura della carta: titolo in alto, riga del tipo e riga
  /// collezionista in basso alle distanze del modello 63 × 88 mm, con
  /// scala e direzione coerenti.
  structure,

  /// Riga collezionista valida: un set che esiste nell'elenco dei set e un
  /// numero plausibile (con la lingua).
  collector;

  /// Prova forte: la carta si cerca nel catalogo (anche su Scryfall) e, se
  /// non si trova, è "non riconosciuta".
  bool get isStrong => this == structure || this == collector;
}

/// Decide, per ogni carta trovata da `CardClusterer`, se la lettura viene
/// davvero da una carta ([CardEvidence]). Gira prima di qualunque ricerca
/// nel catalogo e prima dello stabilizzatore: un testo qualunque non fa
/// partire niente.
///
/// Regole (coordinate della carta: mm dall'inizio del titolo per le carte
/// con titolo e riga collezionista, altezze di titolo per le altre):
///
/// 1. **riga del tipo di una pedina o di un emblema** (`Token Creature —
///    Goblin`, `Emblem — Chandra`, anche in italiano, tedesco, francese,
///    spagnolo, portoghese) → [CardEvidence.none]: non sono carte da
///    collezione e la loro riga collezionista porterebbe a un'altra carta
///    del set;
/// 2. **set + numero**: codice set esistente (anche con le confusioni OCR
///    `0`/`O`, `1`/`I`…) + numero `1`–`9999` (eventuale lettera) →
///    [CardEvidence.collector];
/// 3. **struttura**: carta con titolo e riga collezionista abbinati dal
///    clusterer (distanza ~78 mm, allineati, stessa direzione) + una riga
///    del tipo (parola di tipo in una lingua supportata, o `Tipo — Sottotipo`;
///    mai con cifre o con il punto finale) 9–28 altezze di titolo sotto il
///    titolo, alta 0,45–1,25 volte il titolo; titolo alto 1,5–6 mm; al più
///    una riga nella zona dell'illustrazione → [CardEvidence.structure];
/// 4. **forma del titolo**: riga corta (≤ 40 caratteri), la più alta della
///    carta, nessuna riga nella zona dell'illustrazione (fino a 9 altezze
///    di titolo sotto), testo più piccolo più in basso (9–30 altezze) e la
///    **riga del tipo** alla sua distanza (come per la struttura: una
///    pagina di rivista con un'intestazione e una foto sotto non ce l'ha)
///    → [CardEvidence.title];
/// 5. altrimenti [CardEvidence.none].
///
/// Le righe senza posizione (testo semplice, solo test e demo) seguono
/// l'ordine: titolo, poi la riga del tipo entro tre righe (+ numero per la
/// struttura).
///
/// Costo: lineare nelle righe della carta (poche decine), nessuna
/// allocazione grande; trascurabile rispetto all'OCR.
class CardEvidenceGate {
  const CardEvidenceGate();

  CardEvidence assess(
    CardCluster cluster,
    OcrReading reading, {
    required bool Function(String setCode) isKnownSet,
  }) {
    final lines = [
      for (final l in cluster.frame.lines)
        if (l.text.trim().isNotEmpty) l,
    ];
    if (lines.any((l) => isTokenTypeLine(l.text))) return CardEvidence.none;

    final set = reading.setCode;
    final number = reading.collectorNumber;
    if (set != null &&
        number != null &&
        isPlausibleNumber(number) &&
        isKnownSet(set)) {
      return CardEvidence.collector;
    }

    final title = reading.title;
    if (title == null) return CardEvidence.none;
    if (cluster.anchor == CardAnchor.wholeFrame || !lines.every(_hasBox)) {
      return _assessPlain(cluster.frame, reading, title);
    }
    final t = _titleLine(lines, title);
    if (t == null) return CardEvidence.none;
    final type = _typeLine(lines, t);
    if (cluster.anchor == CardAnchor.titleAndCollector &&
        type != null &&
        t.height! >= 1.5 &&
        t.height! <= 6 &&
        _artLines(lines, t) <= 1) {
      return CardEvidence.structure;
    }
    if (type != null && _looksLikeTitle(lines, t)) return CardEvidence.title;
    return CardEvidence.none;
  }

  static bool _hasBox(OcrLine l) =>
      l.top != null && l.left != null && l.height != null && l.width != null;

  // ------------------------------------------------------------ Testo semplice

  CardEvidence _assessPlain(OcrFrame frame, OcrReading reading, String title) {
    final texts = frame.orderedTexts().map(OcrParser.normalizeLine).toList();
    final titleIndex = texts.indexWhere(
      (t) => OcrParser.cleanTitle(t) == title,
    );
    if (titleIndex < 0) return CardEvidence.none;
    var typeIndex = -1;
    for (var i = titleIndex + 1; i < texts.length && i <= titleIndex + 3; i++) {
      if (isTypeLine(texts[i])) {
        typeIndex = i;
        break;
      }
    }
    if (typeIndex < 0) return CardEvidence.none;
    if (reading.collectorNumber != null) return CardEvidence.structure;
    return titleIndex <= 1 ? CardEvidence.title : CardEvidence.none;
  }

  // -------------------------------------------------------------- Geometria

  static double _cy(OcrLine l) => l.top! + l.height! / 2;

  /// La riga da cui il parser ha preso il titolo: la prima dall'alto con
  /// quel titolo (di solito la prima o la seconda: ci si ferma lì).
  static OcrLine? _titleLine(List<OcrLine> lines, String title) {
    final sorted = [...lines]..sort((a, b) => a.top!.compareTo(b.top!));
    for (final l in sorted) {
      if (OcrParser.cleanTitle(OcrParser.normalizeLine(l.text)) == title) {
        return l;
      }
    }
    return null;
  }

  /// Sulla stessa riga del titolo (costo di mana, simboli).
  static bool _sameRow(OcrLine l, OcrLine t) =>
      (_cy(l) - _cy(t)).abs() < 0.6 * t.height!;

  /// La riga è nella larghezza della carta che inizia con il titolo [t].
  static bool _withinCard(OcrLine l, OcrLine t) {
    final h = t.height!;
    final left = t.left! - 3 * h;
    final right = t.left! + 22 * h;
    return l.left! + l.width! > left && l.left! < right;
  }

  /// Riga del tipo alla distanza del modello sotto il titolo.
  static OcrLine? _typeLine(List<OcrLine> lines, OcrLine t) {
    final h = t.height!;
    for (final l in lines) {
      if (identical(l, t)) continue;
      final dy = _cy(l) - t.top!;
      if (dy < 9 * h || dy > 28 * h) continue;
      if (l.height! < 0.45 * h || l.height! > 1.25 * h) continue;
      if (l.left! < t.left! - 3 * h || l.left! > t.left! + 8 * h) continue;
      if (isTypeLine(l.text)) return l;
    }
    return null;
  }

  /// Righe nella zona dell'illustrazione, tra il titolo e 9 altezze di
  /// titolo più in basso: su una carta non c'è testo (al più una riga
  /// letta per sbaglio nell'illustrazione); un'intestazione di un libro, un
  /// cartellino o un messaggio hanno testo subito sotto.
  static int _artLines(List<OcrLine> lines, OcrLine t) {
    final h = t.height!;
    final bottom = t.top! + h;
    var n = 0;
    for (final l in lines) {
      if (identical(l, t) || _sameRow(l, t) || !_withinCard(l, t)) continue;
      final cy = _cy(l);
      if (cy > bottom + 0.3 * h && cy < t.top! + 9 * h) n++;
    }
    return n;
  }

  /// Forma del titolo di una carta: riga corta e la più alta, nessuna riga
  /// nella zona dell'illustrazione e testo più piccolo più in basso (riga
  /// del tipo, regole).
  static bool _looksLikeTitle(List<OcrLine> lines, OcrLine t) {
    if (t.text.trim().length > 40) return false;
    if (_artLines(lines, t) > 0) return false;
    final h = t.height!;
    var bodyBelow = false;
    for (final l in lines) {
      if (identical(l, t) || _sameRow(l, t)) continue;
      if (l.height! > 1.2 * h) return false;
      if (!_withinCard(l, t)) continue;
      final dy = _cy(l) - t.top!;
      if (dy >= 9 * h && dy <= 30 * h && l.height! <= 0.95 * h) {
        bodyBelow = true;
      }
    }
    return bodyBelow;
  }

  // ------------------------------------------------------------------ Testo

  static final RegExp _number = RegExp(r'^([0-9]{1,4})[a-z]?$');

  /// Numero di collezione plausibile (`1`–`9999`, eventuale lettera).
  static bool isPlausibleNumber(String number) {
    final m = _number.firstMatch(number);
    return m != null && int.parse(m[1]!) > 0;
  }

  static final RegExp _dash = RegExp(r'\s[—–-]\s|[—–]');
  static final RegExp _digitRe = RegExp('[0-9]');

  /// Una riga del tipo non finisce con un punto e non ha cifre (il testo
  /// delle regole sì: `3/3`, `{1}`, frasi).
  static List<String>? _typeLikeWords(String text) {
    final trimmed = text.trim();
    if (trimmed.length > 48 ||
        trimmed.endsWith('.') ||
        _digitRe.hasMatch(trimmed)) {
      return null;
    }
    final words = normalizeCardName(trimmed).split(' ');
    if (words.isEmpty || words.first.isEmpty || words.length > 7) return null;
    return words;
  }

  /// Riga del tipo: **inizia** con una parola di tipo (`Creature`,
  /// `Legendary`, `Istantaneo`, `Kreatur`, `Artefaktkreatur`…), oppure
  /// `Tipo — Sottotipo` (trattino lungo, o corto tra spazi) con al più tre
  /// parole prima del trattino, di cui una di tipo.
  ///
  /// Una parola di tipo in mezzo alla frase ("The best creature removal",
  /// "La Terra vista dal…") o un trattino qualunque ("Intervista — Mario
  /// Rossi") non bastano: è il testo di una rivista o di un libro, non la
  /// riga del tipo di una carta.
  static bool isTypeLine(String text) {
    final words = _typeLikeWords(text);
    if (words == null) return false;
    // Un carattere isolato all'inizio è il bordo o un simbolo letto male.
    final start = words.indexWhere((w) => w.length > 1);
    if (start < 0) return false;
    if (_isTypeWord(words[start])) return true;
    if (_artifactPrefixes.contains(words[start]) &&
        start + 1 < words.length &&
        _isTypeWord(words[start + 1])) {
      return true;
    }
    final dash = _dash.firstMatch(text);
    if (dash == null) return false;
    final before = normalizeCardName(text.substring(0, dash.start));
    if (before.isEmpty) return false;
    final beforeWords = before.split(' ');
    return beforeWords.length <= 3 && beforeWords.any(_isTypeWord);
  }

  /// Parola di tipo, anche composta alla tedesca (`artefaktkreatur`,
  /// `schneekreatur`: finisce con una parola di tipo lunga).
  static bool _isTypeWord(String word) =>
      _typeWords.contains(word) ||
      (word.length > 7 && _longTypeWords.any(word.endsWith));

  /// `Mono Artifact`, `Poly Artifact`, `Continuous Artifact` (Alpha–Quarta
  /// edizione): valgono solo seguite da una parola di tipo.
  static const Set<String> _artifactPrefixes = {'mono', 'poly', 'continuous'};

  static final List<String> _longTypeWords = [
    for (final w in _typeWords)
      if (w.length >= 6) w,
  ];

  /// Riga del tipo di una pedina o di un emblema (`Token Creature —
  /// Goblin`, `Pedina Creatura — Goblin`, `Ficha de criatura — Bestia`,
  /// `Emblem — Chandra`): la parola della pedina all'inizio, poi un tipo
  /// entro due parole o il trattino.
  static bool isTokenTypeLine(String text) {
    // Filtro veloce (gira su ogni riga di ogni carta): la prima parola.
    final head = text.trimLeft().toLowerCase();
    if (!_tokenWords.any(head.startsWith)) return false;
    final words = _typeLikeWords(text);
    if (words == null || !_tokenWords.contains(words.first)) return false;
    if (words.length == 1) return true;
    if (words.skip(1).take(2).any(_typeWords.contains)) return true;
    final dash = _dash.firstMatch(text);
    return dash != null &&
        normalizeCardName(text.substring(0, dash.start)).split(' ').length == 1;
  }

  /// Parole delle righe del tipo (minuscolo, senza accenti) nelle lingue
  /// supportate.
  static const Set<String> _typeWords = {
    // EN
    'artifact', 'creature', 'enchantment', 'instant', 'sorcery', 'land',
    'planeswalker', 'battle', 'legendary', 'basic', 'tribal', 'kindred',
    'snow', 'world',
    // Cornici di Alpha–Quarta edizione: `Summon Elves`, `Enchant
    // Creature`, `Interrupt` (`Mono Artifact`: vedi [_artifactPrefixes]).
    'summon', 'enchant', 'interrupt',
    // IT
    'artefatto', 'creatura', 'incantesimo', 'istantaneo', 'stregoneria',
    'terra', 'battaglia', 'leggendario', 'leggendaria', 'tribale',
    // DE
    'artefakt', 'kreatur', 'verzauberung', 'spontanzauber', 'hexerei',
    'schlacht', 'legendare', 'legendarer', 'legendares', 'standardland',
    // FR
    'artefact', 'enchantement', 'ephemere', 'rituel', 'terrain', 'bataille',
    'legendaire',
    // ES
    'artefacto', 'criatura', 'encantamiento', 'instantaneo', 'conjuro',
    'tierra', 'batalla', 'legendaria', 'legendario',
    // PT
    'artefato', 'encantamento', 'magica', 'instantanea', 'feitico',
    'terreno', 'batalha', 'lendaria', 'lendario',
  };

  /// Prima parola della riga del tipo di pedine ed emblemi.
  static const Set<String> _tokenWords = {
    'token',
    'emblem',
    'pedina',
    'emblema',
    'spielstein',
    'jeton',
    'embleme',
    'ficha',
  };
}
