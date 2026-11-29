import '../../../core/domain/domain.dart';

/// Parser tollerante delle liste mazzo testuali.
///
/// Formati riconosciuti (vedi `docs/decks.md`):
/// - quantità `1 Sol Ring`, `1x Sol Ring`, `1 x Sol Ring`, `x1 Sol Ring`,
///   `Sol Ring x1`, oppure nessuna quantità (= 1);
/// - stampa `Sol Ring (CMM) 410` (MTGA/Moxfield, anche `410a`, `2XM-127`,
///   `23★`), set senza numero `Sol Ring (CMM)`;
/// - marcatori `*F*` (foil), `*E*` (etched, salvato come foil), `*CMDR*`
///   (comandante), altri `*…*` ignorati;
/// - categorie Archidekt tra quadre `[Commander{top}]`, `[Sideboard]`,
///   `[Maybeboard{noDeck}]`, altre categorie ignorate;
/// - prefisso MTGO `SB: 2 Pyroblast`;
/// - intestazioni di sezione MTGA/Moxfield (`Commander`, `Deck`,
///   `Sideboard`, `Companion`, `Maybeboard`, `SIDEBOARD:`, `// Sideboard`,
///   `Commander (1)`), anche in italiano (`Comandante`, `Mazzo`, `Riserva`,
///   `Forse`); intestazioni per tipo (`Creature (30)`, `Terre`) ignorate;
/// - sezione MTGA `About` con `Name …` e righe `Name: …` / `Nome: …`;
/// - commenti `#` e `//`, righe vuote, CRLF, BOM, spazi non separabili;
/// - carte a più facce `Fire // Ice` (anche `Fire / Ice` → `Fire // Ice`).
///
/// Senza intestazioni, un secondo blocco separato da una riga vuota è il
/// sideboard (MTGO), oppure il comandante se ha 1–2 carte e il totale è 100.
class DeckTextParser {
  const DeckTextParser();

  static final RegExp _leadingQty = RegExp(r'^(\d{1,3})\s*[xX×]?\s+(.+)$');
  static final RegExp _leadingXQty = RegExp(r'^[xX×](\d{1,3})\s+(.+)$');
  static final RegExp _trailingQty = RegExp(r'^(.+?)\s+[xX×](\d{1,3})$');
  static final RegExp _marker = RegExp(r'\*([A-Za-z\-]+)\*');
  static final RegExp _category = RegExp(r'\[([^\]]*)\]');

  /// Etichette colore di Archidekt: `^Have,#37d67a^`.
  static final RegExp _archidektLabel = RegExp(r'\^[^^]*\^');
  static final RegExp _setNumber = RegExp(
    r'\s*\(([A-Za-z0-9]{2,6})\)(?:\s+([A-Za-z0-9\-★†]+))?\s*$',
  );
  static final RegExp _headerCount = RegExp(r'\s*[\(\[]?\d+[\)\]]?\s*$');
  static final RegExp _nameLine = RegExp(
    r'^(?:deck\s*name|name|nome(?:\s+del\s+mazzo)?)\s*[:=]\s*(.+)$',
    caseSensitive: false,
  );
  static final RegExp _letter = RegExp(r'[A-Za-zÀ-ÿ]');

  static const Map<String, _Section> _headers = {
    'commander': _Section.commander,
    'commanders': _Section.commander,
    'comandante': _Section.commander,
    'comandanti': _Section.commander,
    'deck': _Section.mainboard,
    'main': _Section.mainboard,
    'mainboard': _Section.mainboard,
    'main deck': _Section.mainboard,
    'maindeck': _Section.mainboard,
    'mazzo': _Section.mainboard,
    'mazzo principale': _Section.mainboard,
    'sideboard': _Section.sideboard,
    'side': _Section.sideboard,
    'sb': _Section.sideboard,
    'riserva': _Section.sideboard,
    'panchina': _Section.sideboard,
    'companion': _Section.companion,
    'companions': _Section.companion,
    'compagno': _Section.companion,
    'maybeboard': _Section.maybeboard,
    'maybe': _Section.maybeboard,
    'considering': _Section.maybeboard,
    'forse': _Section.maybeboard,
    'da valutare': _Section.maybeboard,
    'tokens': _Section.ignored,
    'token': _Section.ignored,
    'pedine': _Section.ignored,
    'attractions': _Section.ignored,
    'stickers': _Section.ignored,
    'about': _Section.about,
  };

  /// Intestazioni per tipo (esportazioni "per tipo"): non cambiano sezione.
  static const Set<String> _typeHeaders = {
    'creature',
    'creatures',
    'creatura',
    'instant',
    'instants',
    'istantaneo',
    'istantanei',
    'sorcery',
    'sorceries',
    'stregoneria',
    'stregonerie',
    'artifact',
    'artifacts',
    'artefatto',
    'artefatti',
    'enchantment',
    'enchantments',
    'incantesimo',
    'incantesimi',
    'planeswalker',
    'planeswalkers',
    'land',
    'lands',
    'terra',
    'terre',
    'battle',
    'battles',
    'battaglia',
    'battaglie',
    'other',
    'altro',
    'spells',
    'magie',
  };

  DeckImportResult parse(String text) {
    final lines = text
        .replaceAll('﻿', '')
        .replaceAll(' ', ' ')
        .replaceAll('\r\n', '\n')
        .replaceAll('\r', '\n')
        .split('\n');

    String? name;
    var section = _Section.mainboard;
    var sawHeader = false;
    var block = 0;
    var pendingBreak = false;
    final parsed = <_Line>[];
    final unparsed = <String>[];

    for (final raw in lines) {
      final line = raw.trim();
      if (line.isEmpty) {
        pendingBreak = true;
        continue;
      }

      // Commenti, che possono anche essere intestazioni (`// Sideboard`).
      if (line.startsWith('#') || line.startsWith('//')) {
        final body = line.replaceFirst(RegExp(r'^(#+|//+)\s*'), '');
        final h = _header(body);
        if (h != null) {
          sawHeader = true;
          section = h;
        }
        continue;
      }

      final nameMatch = _nameLine.firstMatch(line);
      if (nameMatch != null) {
        name ??= nameMatch.group(1)!.trim();
        continue;
      }
      if (section == _Section.about) {
        // MTGA: `About` / `Name Atraxa Superfriends`.
        final lower = line.toLowerCase();
        if (lower.startsWith('name ')) {
          name ??= line.substring(5).trim();
          continue;
        }
      }

      final h = _header(line);
      if (h != null) {
        sawHeader = true;
        section = h;
        continue;
      }
      if (_isTypeHeader(line)) continue;

      if (pendingBreak && parsed.isNotEmpty) block++;
      pendingBreak = false;

      if (section == _Section.about) section = _Section.mainboard;
      final entry = _parseCard(line, section);
      if (entry == null) {
        unparsed.add(line);
        continue;
      }
      if (entry.section == _Section.ignored) continue;
      parsed.add(entry.copyWithBlock(block));
    }

    final resolved = sawHeader ? parsed : _applyBlockHeuristic(parsed);
    final entries = _merge(resolved);
    return DeckImportResult(
      name: name,
      format: _guessFormat(entries),
      entries: entries,
      unparsedLines: unparsed,
    );
  }

  _Section? _header(String line) {
    var s = line.trim();
    // `SIDEBOARD:`, `**Commander**`, `== Deck ==`, `Commander (1)`.
    s = s.replaceAll(RegExp(r'^[\*=\-\s]+|[\*=\-\s:]+$'), '');
    s = s.replaceAll(_headerCount, '').replaceAll(RegExp(r'[:\s]+$'), '');
    return _headers[s.toLowerCase()];
  }

  bool _isTypeHeader(String line) {
    final s = line
        .replaceAll(RegExp(r'^[\*=\-\s]+|[\*=\-\s:]+$'), '')
        .replaceAll(_headerCount, '')
        .replaceAll(RegExp(r'[:\s]+$'), '')
        .toLowerCase();
    return _typeHeaders.contains(s);
  }

  _Line? _parseCard(String input, _Section current) {
    var line = input;
    var section = current;

    // MTGO: `SB: 2 Pyroblast`.
    final sb = RegExp(r'^SB:\s*', caseSensitive: false).firstMatch(line);
    if (sb != null) {
      section = _Section.sideboard;
      line = line.substring(sb.end);
    }

    var foil = false;
    line = line.replaceAllMapped(_marker, (m) {
      switch (m.group(1)!.toUpperCase()) {
        case 'F':
        case 'FOIL':
        case 'E':
        case 'ETCHED':
        case 'F-ETCH':
          foil = true;
        case 'CMDR':
        case 'COMMANDER':
          section = _Section.commander;
      }
      return ' ';
    });
    line = line.replaceAllMapped(_category, (m) {
      for (final raw in m.group(1)!.split(',')) {
        final cat = raw.replaceAll(RegExp(r'\{[^}]*\}'), '').trim();
        final h = _headers[cat.toLowerCase()];
        if (h == _Section.commander ||
            h == _Section.sideboard ||
            h == _Section.maybeboard ||
            h == _Section.companion) {
          section = h!;
        }
      }
      return ' ';
    });
    line = line.replaceAll(_archidektLabel, ' ');
    line = line.replaceAll(RegExp(r'\s+'), ' ').trim();

    int quantity;
    String rest;
    final lead = _leadingQty.firstMatch(line);
    final leadX = lead == null ? _leadingXQty.firstMatch(line) : null;
    if (lead != null) {
      quantity = int.parse(lead.group(1)!);
      rest = lead.group(2)!;
    } else if (leadX != null) {
      quantity = int.parse(leadX.group(1)!);
      rest = leadX.group(2)!;
    } else {
      final trail = _trailingQty.firstMatch(line);
      if (trail != null) {
        quantity = int.parse(trail.group(2)!);
        rest = trail.group(1)!;
      } else {
        quantity = 1;
        rest = line;
      }
    }

    String? setCode;
    String? number;
    final sn = _setNumber.firstMatch(rest);
    if (sn != null && _looksLikeSetCode(sn.group(1)!)) {
      setCode = sn.group(1)!.toLowerCase();
      number = sn.group(2);
      rest = rest.substring(0, sn.start);
    }

    final name = _normalizeName(rest);
    if (quantity <= 0 || name.isEmpty || !_letter.hasMatch(name)) return null;
    // Una riga senza quantità che contiene ':' è quasi certamente testo
    // libero (es. "Creato con: Moxfield").
    if (lead == null && leadX == null && name.contains(':')) return null;
    return _Line(
      name: name,
      quantity: quantity,
      section: section,
      setCode: setCode,
      collectorNumber: number,
      foil: foil,
    );
  }

  /// I codici set nelle esportazioni sono tutti maiuscoli (MTGA, Moxfield)
  /// o tutti minuscoli (Archidekt): `Hazmat Suit (Used)` è un nome.
  static bool _looksLikeSetCode(String code) =>
      code == code.toUpperCase() || code == code.toLowerCase();

  static String _normalizeName(String raw) {
    var n = raw.replaceAll(RegExp(r'\s+'), ' ').trim();
    // `Fire/Ice`, `Fire / Ice` → `Fire // Ice` (Scryfall/MTGA).
    n = n.replaceAllMapped(RegExp(r'\s*(?<!/)/(?!/)\s*'), (_) => ' // ');
    n = n.replaceAll(RegExp(r'\s*//\s*'), ' // ');
    return n;
  }

  /// Liste senza intestazioni: un secondo blocco dopo una riga vuota.
  List<_Line> _applyBlockHeuristic(List<_Line> lines) {
    final blocks = lines.map((l) => l.block).toSet();
    if (blocks.length != 2) return lines;
    final last = blocks.reduce((a, b) => a > b ? a : b);
    final first = lines.where((l) => l.block != last).toList();
    final second = lines.where((l) => l.block == last).toList();
    int count(List<_Line> ls) => ls.fold(0, (s, l) => s + l.quantity);
    final firstCount = count(first);
    final secondCount = count(second);
    final _Section target;
    if (secondCount <= 2 && firstCount + secondCount == 100) {
      // MTGO / Moxfield: il comandante in fondo, separato.
      target = _Section.commander;
    } else if (secondCount <= 15 && firstCount >= 40) {
      target = _Section.sideboard;
    } else {
      return lines;
    }
    return [
      for (final l in lines)
        l.block == last && l.section == _Section.mainboard
            ? l.copyWithSection(target)
            : l,
    ];
  }

  List<DeckEntryDraft> _merge(List<_Line> lines) {
    final out = <String, DeckEntryDraft>{};
    for (final l in lines) {
      final section = switch (l.section) {
        _Section.commander => DeckSection.commander,
        _Section.sideboard || _Section.companion => DeckSection.sideboard,
        _Section.maybeboard => DeckSection.maybeboard,
        _ => DeckSection.mainboard,
      };
      final key =
          '${l.name.toLowerCase()}|${section.name}|${l.setCode ?? ''}|'
          '${l.collectorNumber ?? ''}|${l.foil}';
      final prev = out[key];
      out[key] = prev == null
          ? DeckEntryDraft(
              cardName: l.name,
              quantity: l.quantity,
              section: section,
              setCode: l.setCode,
              collectorNumber: l.collectorNumber,
              foil: l.foil,
            )
          : prev.copyWith(quantity: prev.quantity + l.quantity);
    }
    return out.values.toList();
  }

  static DeckFormat? _guessFormat(List<DeckEntryDraft> entries) {
    if (entries.any((e) => e.section == DeckSection.commander)) {
      return DeckFormat.commander;
    }
    final main = entries.where((e) => e.section == DeckSection.mainboard);
    final total = main.fold(0, (s, e) => s + e.quantity);
    final singleton = main.every(
      (e) => e.quantity == 1 || _basicLandNames.contains(e.cardName),
    );
    if ((total == 100 || total == 99) && singleton) return DeckFormat.commander;
    return null;
  }

  static const Set<String> _basicLandNames = {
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
  };
}

enum _Section {
  commander,
  mainboard,
  sideboard,
  companion,
  maybeboard,
  ignored,
  about,
}

class _Line {
  const _Line({
    required this.name,
    required this.quantity,
    required this.section,
    this.setCode,
    this.collectorNumber,
    this.foil = false,
    this.block = 0,
  });

  final String name;
  final int quantity;
  final _Section section;
  final String? setCode;
  final String? collectorNumber;
  final bool foil;
  final int block;

  _Line copyWithBlock(int block) => _Line(
    name: name,
    quantity: quantity,
    section: section,
    setCode: setCode,
    collectorNumber: collectorNumber,
    foil: foil,
    block: block,
  );

  _Line copyWithSection(_Section section) => _Line(
    name: name,
    quantity: quantity,
    section: section,
    setCode: setCode,
    collectorNumber: collectorNumber,
    foil: foil,
    block: block,
  );
}
