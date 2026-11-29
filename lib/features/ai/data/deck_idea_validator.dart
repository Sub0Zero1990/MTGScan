import 'dart:math';

import '../../../core/contracts/contracts.dart';
import '../../../core/domain/domain.dart';
import '../../../core/utils/text.dart';
import '../l10n/generated/ai_l10n.dart';
import 'deck_idea_parser.dart';

/// Terre base (aggiunte senza limite di copie e usate per completare la
/// lista se l'IA ne ha proposte troppo poche).
const Map<MtgColor, String> kBasicLandByColor = {
  MtgColor.white: 'Plains',
  MtgColor.blue: 'Island',
  MtgColor.black: 'Swamp',
  MtgColor.red: 'Mountain',
  MtgColor.green: 'Forest',
};
const String kColorlessBasic = 'Wastes';

final Set<String> _basicKeys = {
  for (final n in [...kBasicLandByColor.values, kColorlessBasic]) ...[
    cardNameKey(n),
    cardNameKey('Snow-Covered $n'),
  ],
};

bool isBasicLand(String name, {String? typeLine}) {
  if (_basicKeys.contains(cardNameKey(name))) return true;
  final type = typeLine ?? '';
  return type.contains('Basic') && type.contains('Land');
}

/// Toglie i suffissi delle liste testuali (`(M21) 123`, `*F*`, `1x`).
String cleanAiCardName(String raw) {
  var s = raw.trim();
  s = s.replaceFirst(RegExp(r'^\d{1,3}\s*[xX]?\s+'), '');
  s = s.replaceAll(RegExp(r'\s*\*[A-Za-z]+\*\s*$'), '');
  s = s.replaceFirst(RegExp(r'\s*\([A-Za-z0-9]{2,6}\)(\s+[\w★-]+)?\s*$'), '');
  return s.replaceAll(RegExp(r'\s+'), ' ').trim();
}

/// Distanza di Levenshtein.
int levenshtein(String a, String b) {
  if (a == b) return 0;
  if (a.isEmpty) return b.length;
  if (b.isEmpty) return a.length;
  var prev = List<int>.generate(b.length + 1, (i) => i);
  for (var i = 1; i <= a.length; i++) {
    final cur = List<int>.filled(b.length + 1, 0)..[0] = i;
    for (var j = 1; j <= b.length; j++) {
      cur[j] = min(
        min(cur[j - 1] + 1, prev[j] + 1),
        prev[j - 1] + (a.codeUnitAt(i - 1) == b.codeUnitAt(j - 1) ? 0 : 1),
      );
    }
    prev = cur;
  }
  return prev[b.length];
}

/// `true` se [candidate] è lo stesso nome di [asked] a meno di refusi:
/// stessa [cardNameKey] (anche solo prima faccia), stessa forma
/// normalizzata (punteggiatura/accenti) o pochi caratteri di differenza
/// (0 sotto i 6 caratteri, 1 sotto i 14, poi 2).
bool isNearMissName(String asked, String candidate) {
  if (cardNameKey(asked) == cardNameKey(candidate)) return true;
  final a = normalizeCardName(cardNameKey(asked));
  final b = normalizeCardName(cardNameKey(candidate));
  if (a == b) return true;
  final allowed = a.length < 6 ? 0 : (a.length < 14 ? 1 : 2);
  return levenshtein(a, b) <= allowed;
}

/// Valida le idee dell'IA contro il catalogo e calcola **in locale**
/// possesso, carte negli annunci, progresso e costo per completare.
class DeckIdeaValidator {
  DeckIdeaValidator({
    required this.catalog,
    required this.completion,
    required this.l10n,
  });

  final CatalogRepository catalog;
  final DeckCompletionService completion;
  final AiL10n l10n;

  /// Idee valide (id vuoto: lo assegna la cache), filtrate per budget,
  /// ordinate per carte già possedute (decrescente), al massimo
  /// `request.count`.
  Future<List<DeckIdea>> validate(
    List<RawDeckIdea> raw,
    DeckIdeaRequest request,
  ) async {
    final prints = await _resolveAll(raw);
    final ideas = <DeckIdea>[];
    for (final r in raw) {
      final idea = await _build(r, request, prints);
      if (idea == null) continue;
      final max = request.maxCostToComplete;
      final cost = idea.completion.cheapestCost;
      if (max != null &&
          !idea.completion.ownsAll &&
          (cost == null || cost > max)) {
        continue;
      }
      ideas.add(idea);
    }
    ideas.sort(
      (a, b) => b.completion.ownedCount.compareTo(a.completion.ownedCount),
    );
    return ideas.take(request.count).toList();
  }

  /// Nome richiesto (ripulito) → stampa del catalogo. I nomi inventati
  /// restano fuori; i refusi vengono ricondotti al nome vero.
  Future<Map<String, CardPrint>> _resolveAll(List<RawDeckIdea> raw) async {
    final names = <String>{
      for (final r in raw) ...[
        if (r.commander != null) cleanAiCardName(r.commander!),
        for (final c in r.cards) cleanAiCardName(c.name),
      ],
    }..removeWhere((n) => n.isEmpty);
    final out = <String, CardPrint>{};
    final exact = await catalog.resolveNames(names);
    for (final MapEntry(key: name, value: print) in exact.entries) {
      // Il catalogo può fare un match fuzzy troppo largo: lo si accetta
      // solo se il nome restituito è davvero quello chiesto (o un refuso).
      if (isNearMissName(name, print.oracleName)) out[name] = print;
    }
    final missing = names.where((n) => !out.containsKey(n)).toList();
    final corrected = <String, String>{};
    for (final name in missing) {
      final suggestions = await catalog.suggestNames(name, limit: 3);
      for (final s in suggestions) {
        if (isNearMissName(name, s)) {
          corrected[name] = s;
          break;
        }
      }
    }
    if (corrected.isNotEmpty) {
      final fixed = await catalog.resolveNames(corrected.values.toSet());
      for (final MapEntry(key: asked, value: real) in corrected.entries) {
        final p = fixed[real];
        if (p != null) out[asked] = p;
      }
    }
    return out;
  }

  Future<DeckIdea?> _build(
    RawDeckIdea r,
    DeckIdeaRequest request,
    Map<String, CardPrint> prints,
  ) async {
    final format = request.format;
    final hasCommander =
        format == DeckFormat.commander || format == DeckFormat.brawl;
    CardPrint? commander;
    if (hasCommander) {
      final name = r.commander == null ? null : cleanAiCardName(r.commander!);
      commander = name == null ? null : prints[name];
      if (commander == null || !_legal(commander, format)) return null;
      final type = commander.typeLine;
      if (type != null && type.isNotEmpty && !type.contains('Legendary')) {
        return null;
      }
    }
    final identity = commander?.colorIdentity.toSet();
    final maxCopies = hasCommander ? 1 : 4;

    // Carte valide, unite per nome oracle, nell'ordine proposto.
    final quantities = <String, int>{};
    final byKey = <String, CardPrint>{};
    for (final c in r.cards) {
      final p = prints[cleanAiCardName(c.name)];
      if (p == null || !_legal(p, format)) continue;
      final key = cardNameKey(p.oracleName);
      if (commander != null && key == cardNameKey(commander.oracleName)) {
        continue;
      }
      if (identity != null && !identity.containsAll(p.colorIdentity)) continue;
      byKey[key] = p;
      quantities[key] = (quantities[key] ?? 0) + c.quantity;
    }
    for (final key in quantities.keys) {
      final p = byKey[key]!;
      if (!isBasicLand(p.oracleName, typeLine: p.typeLine)) {
        quantities[key] = min(quantities[key]!, maxCopies);
      }
    }

    final colors =
        identity?.toList() ??
        {for (final p in byKey.values) ...p.colorIdentity}.toList();
    colors.sort((a, b) => a.index.compareTo(b.index));

    // Dimensione del mazzo: si taglia l'eccesso dal fondo; se mancano poche
    // carte si completano con terre base dei colori del mazzo.
    final target = format.typicalSize - (commander == null ? 0 : 1);
    var total = quantities.values.fold(0, (s, q) => s + q);
    if (total < (format.typicalSize / 2).ceil()) return null;
    final keys = quantities.keys.toList();
    for (var i = keys.length - 1; i >= 0 && total > target; i--) {
      final cut = min(quantities[keys[i]]!, total - target);
      quantities[keys[i]] = quantities[keys[i]]! - cut;
      total -= cut;
    }
    final names = {for (final k in keys) k: byKey[k]!.oracleName};
    if (total < target) {
      final basics = colors.isEmpty
          ? [kColorlessBasic]
          : [for (final c in colors) kBasicLandByColor[c]!];
      var i = 0;
      while (total < target) {
        final basic = basics[i++ % basics.length];
        final key = cardNameKey(basic);
        names.putIfAbsent(key, () => basic);
        quantities[key] = (quantities[key] ?? 0) + 1;
        total++;
      }
    }

    final entries = <DeckEntryDraft>[
      if (commander != null)
        DeckEntryDraft(
          cardName: commander.oracleName,
          section: DeckSection.commander,
          scryfallId: commander.scryfallId,
        ),
      for (final MapEntry(key: k, value: q) in quantities.entries)
        if (q > 0)
          DeckEntryDraft(
            cardName: names[k]!,
            quantity: q,
            scryfallId: byKey[k]?.scryfallId,
          ),
    ];
    final done = await completion.completionFor(entries);
    return DeckIdea(
      id: '',
      title: commander?.oracleName ?? r.title,
      commanderName: commander?.oracleName,
      format: format,
      colors: colors,
      theme: r.theme,
      note: composeIdeaNote(l10n, done, tip: r.tip),
      cards: entries,
      completion: done,
    );
  }

  static bool _legal(CardPrint p, DeckFormat format) {
    final status = p.legalities[format.scryfallKey];
    return status != 'not_legal' && status != 'banned';
  }
}

/// Nota della card, calcolata in locale: "Hai già 68 carte." più "9 sono
/// negli annunci: conviene tenerle." se ci sono copie in vendita, altrimenti
/// il suggerimento dell'IA.
String composeIdeaNote(AiL10n l10n, DeckCompletion c, {String? tip}) {
  final parts = <String>[l10n.aiNoteOwned(c.ownedCount)];
  if (c.ownedButListed > 0) {
    parts
      ..add(l10n.aiNoteListedHighlight(c.ownedButListed))
      ..add(l10n.aiNoteListedAdvice(c.ownedButListed));
  } else if (tip != null && tip.trim().isNotEmpty) {
    final t = tip.trim();
    parts.add(RegExp(r'[.!?…]$').hasMatch(t) ? t : '$t.');
  }
  return parts.join(' ');
}

/// Idea salvata con il completamento ricalcolato (l'inventario può essere
/// cambiato): aggiorna anche la nota, conservando il suggerimento dell'IA.
/// Se la nota non è nel formato di [composeIdeaNote] resta invariata.
DeckIdea withFreshCompletion(AiL10n l10n, DeckIdea idea, DeckCompletion fresh) {
  final old = idea.completion;
  final note = idea.note;
  final prefix = l10n.aiNoteOwned(old.ownedCount);
  if (note == null || !note.startsWith(prefix)) {
    return idea.copyWith(completion: fresh);
  }
  String? tip;
  if (old.ownedButListed == 0) tip = note.substring(prefix.length).trim();
  return idea.copyWith(
    completion: fresh,
    note: composeIdeaNote(l10n, fresh, tip: tip),
  );
}

extension DeckCompletionOwnership on DeckCompletion {
  /// Tutte le copie richieste sono già possedute (vale anche per
  /// completamenti senza la lista dei mancanti, come quelli dei fake).
  bool get ownsAll => ownedCount >= requiredCount;
}
