import '../../../core/domain/domain.dart';
import '../../../core/utils/text.dart';
import 'ocr_frame.dart';

/// Estrae da un frame OCR le informazioni utili a identificare la stampa:
///
/// - il **titolo** (prima riga "da nome" dall'alto, senza costo di mana);
/// - la **riga collezionista** in basso a sinistra:
///   - M15–2022: `023/271 R` + `WOT • EN Artista`;
///   - da March of the Machine (2023): `R 0023` (o `0023 R`) + `WOT • EN`;
///   - carte premium (foil): `WOT ★ EN`;
///   - 8th Edition–M14: solo `123/350` accanto al copyright, senza set;
///   - cornici più vecchie: nessuna informazione (solo il titolo).
///
/// Tollera il rumore tipico dell'OCR: `O`/`0`, `l`/`I`/`1`, `S`/`5`,
/// `B`/`8`, `Z`/`2` nei numeri, punto o trattino al posto del pallino,
/// asterisco al posto della stella, righe fuse o separate.
///
/// Puro Dart: nessuna dipendenza da ML Kit o Flutter.
class OcrParser {
  const OcrParser();

  OcrReading parseText(String raw) => parse(OcrFrame.fromText(raw));

  OcrReading parse(OcrFrame frame) {
    final lines = frame.orderedTexts().map(normalizeLine).toList();
    final collector = _findCollector(lines);
    final title = _findTitle(lines, collector.lineIndexes);
    return OcrReading(
      title: title,
      setCode: collector.setCode?.toLowerCase(),
      collectorNumber: collector.number,
      language: collector.language,
      foilHint: collector.foil,
      rawText: lines.join('\n'),
    );
  }

  /// `true` se la riga sembra una riga collezionista (`SET • LINGUA`,
  /// frazione `023/271`, `R 0023`): ancora del bordo inferiore di una
  /// carta per `CardClusterer`.
  bool isCollectorLine(String line) {
    final tokens = normalizeLine(line).split(' ');
    return _matchSetLanguage(tokens) != null ||
        _fractionIn(tokens) != null ||
        _standaloneNumber(tokens) != null;
  }

  // ------------------------------------------------------------ Normalizza

  static final RegExp _bullets = RegExp('[•·●∙◦‧⋅]');
  static final RegExp _stars = RegExp('[★☆✩✪✫⭐*]');
  static final RegExp _slash = RegExp(r'(?<!/)\s*/\s*(?!/)');
  static final RegExp _spaces = RegExp(r'\s+');

  /// Pallini e stelle diventano token a sé (`WOT•EN` → `WOT • EN`), le
  /// barre perdono gli spazi (`023 / 271` → `023/271`), tranne `//` delle
  /// carte divise.
  static String normalizeLine(String line) => line
      .replaceAll(_bullets, ' • ')
      .replaceAll(_stars, ' ★ ')
      .replaceAll(_splitCard, ' // ')
      .replaceAll(_slash, '/')
      .replaceAllMapped(_dotSeparator, (m) => '${m[1]} . ${m[2]}')
      .replaceAll(_spaces, ' ')
      .trim();

  static final RegExp _splitCard = RegExp(r'\s*//\s*');
  static final RegExp _dotSeparator = RegExp(
    r'\b([A-Za-z0-9]{3,5})\.([A-Za-z]{2})\b',
  );

  // ------------------------------------------------------ Riga collezionista

  static const Map<String, CardLanguage> _languageCodes = {
    'EN': CardLanguage.en,
    'IT': CardLanguage.it,
    'DE': CardLanguage.de,
    'FR': CardLanguage.fr,
    'ES': CardLanguage.es,
    // Le carte spagnole stampano "SP".
    'SP': CardLanguage.es,
    'PT': CardLanguage.pt,
    'JP': CardLanguage.ja,
    'JA': CardLanguage.ja,
    'KO': CardLanguage.ko,
    'KR': CardLanguage.ko,
    'RU': CardLanguage.ru,
    'CS': CardLanguage.zhs,
    'CT': CardLanguage.zht,
  };

  /// Codice lingua stampato (`EN`, `IT`, `SP`…) con le confusioni OCR più
  /// comuni (`lT`/`1T` → `IT`, `K0` → `KO`, `5P` → `SP`).
  static CardLanguage? languageFromToken(String token) {
    if (token.length != 2) return null;
    final fixed = token
        .toUpperCase()
        .replaceAll(_oneLike, 'I')
        .replaceAll('0', 'O')
        .replaceAll('5', 'S');
    return _languageCodes[fixed];
  }

  // Espressioni compilate una volta sola: il parser gira su ogni carta di
  // ogni frame.
  static final RegExp _oneLike = RegExp('[1|L]');
  static final RegExp _digit = RegExp('[0-9]');
  static final RegExp _numberSuffix = RegExp(r'^([0-9]{1,4})([a-z])$');
  static final RegExp _wizards = RegExp('wizards', caseSensitive: false);
  static final RegExp _illus = RegExp(r'\billus\b', caseSensitive: false);
  static final RegExp _trailingPunctuation = RegExp(r'[,:\-]+$');
  static final RegExp _letterLikeDigit = RegExp('[015]');
  static final RegExp _setToken = RegExp(r'^[A-Za-z0-9]{3,5}$');
  static final RegExp _hasLetter = RegExp('[A-Za-z]');
  static final RegExp _upperOrDigit = RegExp(r'^[A-Z0-9]+$');
  static const Set<String> _separators = {'•', '★', '.', '-', '–', ','};

  /// Separatori che si trovano solo sulle righe collezionista (il pallino
  /// e la stella dei foil): con questi la riga vale anche in minuscolo.
  static const Set<String> _strongSeparators = {'•', '★'};

  /// Codice lingua in maiuscolo (`l` letta al posto di `I`: `lT`).
  static final RegExp _upperLang = RegExp(r'^[A-Z0-9l|]+$');
  static const Set<String> _rarities = {'C', 'U', 'R', 'M', 'S', 'L', 'T', 'P'};

  static bool _isSetToken(String t) =>
      _setToken.hasMatch(t) && _hasLetter.hasMatch(t);

  /// Collector number da un token (`023`, `0023`, `O23`, `l87`, `023/271`,
  /// `123a`). Restituisce il numero senza zeri iniziali, come Scryfall.
  static String? collectorNumberFromToken(String token) {
    var t = token;
    final slash = t.indexOf('/');
    if (slash >= 0) {
      final total = _digitsFromNoisy(t.substring(slash + 1));
      if (total == null) return null;
      t = t.substring(0, slash);
      // Forza/costituzione (`3/3`) e testo delle regole non sono numeri di
      // collezione. Con un totale piccolo la frazione vale solo se il numero
      // ha gli zeri iniziali della cornice M15 (`001/008` di Signature
      // Spellbook, `07/15` di From the Vault): F/C non li hanno mai.
      if (int.parse(total) < _minSetSize) {
        final numerator = _digitsFromNoisy(t);
        if (numerator == null ||
            numerator.length < 2 ||
            !numerator.startsWith('0')) {
          return null;
        }
      }
    }
    return _numberFromNoisy(t);
  }

  static const int _minSetSize = 20;

  static const Map<String, String> _digitConfusions = {
    'O': '0',
    'o': '0',
    'Q': '0',
    'D': '0',
    'I': '1',
    'l': '1',
    'i': '1',
    '|': '1',
    '!': '1',
    'S': '5',
    's': '5',
    'B': '8',
    'Z': '2',
    'z': '2',
    'G': '6',
  };

  /// Solo cifre (con correzione delle confusioni). Serve almeno una cifra
  /// vera: `SOS` non è un numero.
  static String? _digitsFromNoisy(String s) {
    if (s.isEmpty || s.length > 4 || !_digit.hasMatch(s)) {
      return null;
    }
    final buf = StringBuffer();
    for (final ch in s.split('')) {
      if (_digit.hasMatch(ch)) {
        buf.write(ch);
      } else if (_digitConfusions.containsKey(ch)) {
        buf.write(_digitConfusions[ch]);
      } else {
        return null;
      }
    }
    return buf.toString();
  }

  static String? _numberFromNoisy(String s) {
    // Suffisso minuscolo (`123a`, `45s`) solo se il resto sono cifre vere.
    final suffixMatch = _numberSuffix.firstMatch(s);
    if (suffixMatch != null) {
      return '${int.parse(suffixMatch[1]!)}${suffixMatch[2]}';
    }
    final digits = _digitsFromNoisy(s);
    if (digits == null) return null;
    return int.parse(digits).toString();
  }

  static bool _isCopyrightLine(String line) =>
      line.contains('©') || line.contains('™') || _wizards.hasMatch(line);

  _Collector _findCollector(List<String> lines) {
    // 1. Riga "SET • LINGUA", dal basso.
    for (var k = lines.length - 1; k >= 0; k--) {
      final tokens = lines[k].split(' ');
      final match = _matchSetLanguage(tokens);
      if (match == null) continue;
      final used = {k};
      // Numero sulla stessa riga (righe fuse), poi sopra (anche due righe:
      // la F/C del riquadro può finire in mezzo), poi sotto.
      var number = _numberIn(tokens.sublist(0, match.start), lenient: true);
      for (final (other, lenient) in [
        (k - 1, true),
        (k - 2, false),
        (k + 1, false),
      ]) {
        if (number != null) break;
        if (other < 0 || other >= lines.length) continue;
        // Il copyright (`© 2023`) accanto alla riga del set non è il numero.
        if (_isCopyrightLine(lines[other])) continue;
        number = _numberIn(lines[other].split(' '), lenient: lenient);
        if (number != null) used.add(other);
      }
      return _Collector(
        setCode: match.setCode,
        language: match.language,
        foil: match.foil,
        number: number,
        lineIndexes: used,
      );
    }
    // 2. Solo numero: `123/350` (8th–M14) o `R 0023` isolato.
    for (var k = lines.length - 1; k >= 0; k--) {
      final tokens = lines[k].split(' ');
      final number = _isCopyrightLine(lines[k])
          ? _fractionIn(tokens)
          : (_fractionIn(tokens) ?? _standaloneNumber(tokens));
      if (number != null) return _Collector(number: number, lineIndexes: {k});
    }
    return const _Collector(lineIndexes: {});
  }

  _SetLanguageMatch? _matchSetLanguage(List<String> tokens) {
    for (var i = 0; i < tokens.length; i++) {
      final set = tokens[i];
      if (!_isSetToken(set)) continue;
      var j = i + 1;
      String? sep;
      if (j < tokens.length && _separators.contains(tokens[j])) {
        sep = tokens[j];
        j++;
      }
      if (j >= tokens.length) continue;
      final langToken = tokens[j];
      final language = languageFromToken(langToken);
      if (language == null) continue;
      if ((sep == null || !_strongSeparators.contains(sep)) &&
          !(_upperOrDigit.hasMatch(set) && _upperLang.hasMatch(langToken))) {
        // Senza pallino o stella servono maiuscole, come sulle carte: evita
        // "and it" nel testo e gli indirizzi web e le frasi con un punto
        // senza spazio (`clb.it`, `war.It`).
        continue;
      }
      return _SetLanguageMatch(
        start: i,
        setCode: set.toUpperCase(),
        language: language,
        foil: sep == '★',
      );
    }
    return null;
  }

  /// Primo numero di collezione nei token: preferisce le frazioni, poi un
  /// numero accanto a una lettera di rarità, poi (se [lenient]) qualunque
  /// numero.
  String? _numberIn(List<String> tokens, {required bool lenient}) {
    final fraction = _fractionIn(tokens);
    if (fraction != null) return fraction;
    for (var i = 0; i < tokens.length; i++) {
      final n = collectorNumberFromToken(tokens[i]);
      if (n == null) continue;
      final nearRarity =
          (i > 0 && _rarities.contains(tokens[i - 1])) ||
          (i + 1 < tokens.length && _rarities.contains(tokens[i + 1]));
      if (lenient || nearRarity) return n;
    }
    return null;
  }

  String? _fractionIn(List<String> tokens) {
    for (final t in tokens) {
      if (!t.contains('/') || t.contains('//')) continue;
      final n = collectorNumberFromToken(t);
      if (n != null) return n;
    }
    return null;
  }

  /// Riga che contiene solo numero (+ rarità), con zeri iniziali
  /// (`0023`, `R 0023`): formato 2023+ quando la riga del set non è letta.
  String? _standaloneNumber(List<String> tokens) {
    if (tokens.isEmpty || tokens.length > 2) return null;
    String? number;
    for (final t in tokens) {
      if (_rarities.contains(t)) continue;
      final digits = _digitsFromNoisy(t);
      if (digits == null || digits.length < 3 || !digits.startsWith('0')) {
        return null;
      }
      number = int.parse(digits).toString();
    }
    return number;
  }

  // ----------------------------------------------------------------- Titolo

  static final RegExp _wordish = RegExp(r"^[A-Za-zÀ-ÖØ-öø-ÿ'’,\-!?&.:]+$");
  static final RegExp _letter = RegExp('[A-Za-zÀ-ÖØ-öø-ÿ]');
  static final RegExp _manaLike = RegExp(r'^[WUBRGXC{}()]{1,5}$');
  static final RegExp _upperStart = RegExp('^[A-ZÀ-ÖØ-Þ]');

  /// Parole che da sole formano una riga del tipo (in più lingue) o
  /// un'abilità chiave: non sono titoli.
  static final Set<String> _notTitleWords = {
    for (final w in const [
      // EN
      'instant', 'sorcery', 'enchantment', 'artifact', 'creature', 'land',
      'planeswalker', 'legendary', 'basic', 'tribal', 'kindred', 'battle',
      'snow', 'world', 'token', 'aura', 'equipment', 'saga', 'flying',
      'trample', 'haste', 'vigilance', 'deathtouch', 'lifelink', 'reach',
      'defender', 'flash', 'menace', 'hexproof', 'indestructible',
      // IT
      'istantaneo', 'stregoneria', 'incantesimo', 'artefatto', 'creatura',
      'terra', 'leggendario', 'leggendaria', 'base', 'battaglia', 'volare',
      'travolgere', 'rapidita', 'cautela',
      // DE
      'spontanzauber', 'hexerei', 'verzauberung', 'artefakt', 'kreatur',
      'legendare', 'legendarer', 'legendares', 'fliegend',
      // FR
      'ephemere', 'rituel', 'enchantement', 'artefact', 'creature',
      'terrain', 'legendaire', 'vol',
      // ES
      'instantaneo', 'conjuro', 'encantamiento', 'artefacto', 'criatura',
      'tierra', 'legendaria', 'legendario', 'vuela',
      // PT
      'magica', 'instantanea', 'feitico', 'encantamento', 'artefato',
      'terreno', 'lendaria', 'lendario', 'voar',
    ])
      w,
  };

  String? _findTitle(List<String> lines, Set<int> excluded) {
    final limit = lines.length <= 4 ? lines.length : (lines.length / 2).ceil();
    for (var i = 0; i < limit && i < lines.length; i++) {
      if (excluded.contains(i)) continue;
      final title = cleanTitle(lines[i]);
      if (title != null) return title;
    }
    return null;
  }

  /// Ripulisce una riga candidata titolo; `null` se non sembra un nome.
  static String? cleanTitle(String line) {
    if (_isCopyrightLine(line) || line.contains('®')) return null;
    if (_illus.hasMatch(line)) return null;
    final raw = line.split(' ').where((t) => t.isNotEmpty).toList();
    // Simboli iniziali (bordi, icone) da scartare.
    while (raw.isNotEmpty && !_letter.hasMatch(raw.first)) {
      raw.removeAt(0);
    }
    final words = <String>[];
    for (final token in raw) {
      final t = _fixLetterConfusions(token);
      final ok = t == '//' || (_wordish.hasMatch(t) && _letter.hasMatch(t));
      if (!ok) break;
      words.add(t);
    }
    // Costo di mana letto come lettere (`R`, `UU`, `GWUB`) in coda.
    while (words.isNotEmpty &&
        (words.last.length == 1 ||
            words.last == '//' ||
            (words.length > 1 && _manaLike.hasMatch(words.last)))) {
      words.removeLast();
    }
    if (words.isEmpty || words.length > 7) return null;
    var title = words.join(' ');
    title = title.replaceAll(_trailingPunctuation, '');
    if (title.endsWith('.')) return null;
    if (!_upperStart.hasMatch(title)) return null;
    if (_letter.allMatches(title).length < 3) return null;
    if (title.length > 50) return null;
    final normalized = normalizeCardName(title).split(' ');
    if (normalized.every(_notTitleWords.contains)) return null;
    return title;
  }

  /// `L1ghtning` → `Lightning`, `Bo1t` → `Bolt`, `Rhy5tic` → `Rhystic`,
  /// `0blivion` →
  /// `Oblivion`: solo nei token che sono già quasi tutti lettere.
  static String _fixLetterConfusions(String token) {
    final letters = _letter.allMatches(token).length;
    if (letters < 2 || !_letterLikeDigit.hasMatch(token)) return token;
    final buf = StringBuffer();
    for (var i = 0; i < token.length; i++) {
      final ch = token[i];
      buf.write(switch (ch) {
        '0' => i == 0 ? 'O' : 'o',
        // Dopo una vocale è quasi sempre una `l` (`Bo1t`), altrimenti una
        // `i` (`L1ghtning`); il resto lo corregge la ricerca fuzzy del nome.
        '1' => i == 0 ? 'I' : ('aeiouAEIOU'.contains(token[i - 1]) ? 'l' : 'i'),
        '5' => i == 0 ? 'S' : 's',
        _ => ch,
      });
    }
    return buf.toString();
  }
}

class _SetLanguageMatch {
  const _SetLanguageMatch({
    required this.start,
    required this.setCode,
    required this.language,
    required this.foil,
  });

  final int start;
  final String setCode;
  final CardLanguage language;
  final bool foil;
}

class _Collector {
  const _Collector({
    this.setCode,
    this.number,
    this.language,
    this.foil = false,
    required this.lineIndexes,
  });

  final String? setCode;
  final String? number;
  final CardLanguage? language;
  final bool foil;
  final Set<int> lineIndexes;
}
