import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/contracts/contracts.dart';
import '../../../core/di/providers.dart';
import '../../../core/domain/domain.dart';
import '../../../core/utils/text.dart';
import '../data/deck_inventory_sync.dart';
import '../domain/deck_analysis.dart';
import '../domain/wantlist.dart';
import 'deck_print_resolver.dart';
import 'decks_providers.dart';

/// Anteprima di un import: lista con nomi risolti sul catalogo.
class DeckImportPreview {
  const DeckImportPreview({
    required this.result,
    required this.entries,
    required this.unresolved,
    required this.format,
    required this.analysis,
    required this.completion,
  });

  /// Esito grezzo del parser / di Moxfield.
  final DeckImportResult result;

  /// Voci risolte (nome oracle canonico); le non risolte sono escluse.
  final List<DeckEntryDraft> entries;

  /// Nomi non trovati nel catalogo (mostrati, esclusi dal mazzo).
  final List<String> unresolved;
  final DeckFormat format;
  final DeckAnalysis analysis;
  final DeckCompletion completion;

  int get cardCount => entries.fold(0, (s, e) => s + e.quantity);

  List<String> get commanderNames => [
    for (final e in entries)
      if (e.section == DeckSection.commander) e.cardName,
  ];
}

/// Azioni sui mazzi usate dalle schermate di WP-F: import, eliminazione,
/// protezione, sincronizzazione `inDeck`, wantlist.
class DeckActions {
  DeckActions({
    required this.importer,
    required this.decks,
    required this.completion,
    required this.resolver,
    required this.sync,
    required this.share,
  });

  final DeckImporter importer;
  final DeckRepository decks;
  final DeckCompletionService completion;
  final DeckPrintResolver resolver;
  final DeckInventorySync sync;
  final TextSharer share;

  /// Legge un link (Moxfield) o una lista e risolve i nomi sul catalogo.
  /// Lancia [DeckImportException] se il link non è leggibile.
  Future<DeckImportPreview> prepareImport(String input) async {
    final text = input.trim();
    final result = importer.isSupportedUrl(text)
        ? await importer.importFromUrl(Uri.parse(_withScheme(text)))
        : importer.parseText(text);
    final prints = await resolver.resolve(result.entries);
    final unresolved = <String>[];
    final entries = <DeckEntryDraft>[];
    for (final e in result.entries) {
      final p = prints[cardNameKey(e.cardName)];
      if (p == null) {
        if (!unresolved.contains(e.cardName)) unresolved.add(e.cardName);
        continue;
      }
      entries.add(e.copyWith(cardName: p.oracleName));
    }
    final format = result.format ?? DeckFormat.other;
    final analysis = DeckAnalyzer.analyze(
      format: format,
      entries: entries,
      printsByKey: prints,
    );
    return DeckImportPreview(
      result: result,
      entries: entries,
      unresolved: unresolved,
      format: format,
      analysis: analysis,
      completion: await completion.completionFor(entries),
    );
  }

  /// Salva il mazzo e porta in `inDeck` le copie "Da tenere" richieste.
  Future<Deck> saveImport(
    DeckImportPreview preview, {
    required String name,
    DeckFormat? format,
  }) async {
    final f = format ?? preview.format;
    final analysis = f == preview.format
        ? preview.analysis
        : DeckAnalyzer.analyze(
            format: f,
            entries: preview.entries,
            printsByKey: await resolver.resolve(preview.entries),
          );
    final deck = await decks.createDeck(
      DeckDraft(
        name: name.trim(),
        format: f,
        colors: analysis.colors,
        commanderNames: preview.commanderNames,
        source: preview.result.source,
        sourceUrl: preview.result.sourceUrl,
        bracket: analysis.bracket?.bracket,
      ),
      preview.entries,
    );
    await sync.syncDeck(deck.id);
    return deck;
  }

  /// Libera le copie assegnate e elimina il mazzo.
  Future<void> deleteDeck(int deckId) async {
    await sync.release(deckId);
    await decks.deleteDeck(deckId);
  }

  Future<void> setProtectCards(Deck deck, {required bool protect}) =>
      decks.updateDeck(deck.copyWith(protectCards: protect));

  Future<DeckSyncResult> syncDeck(int deckId) => sync.syncDeck(deckId);

  /// Aggiorna bracket e colori salvati se l'analisi corrente è diversa.
  Future<void> refreshStoredAnalysis(Deck deck, DeckAnalysis analysis) async {
    final bracket = analysis.bracket?.bracket ?? deck.bracket;
    final colors = analysis.colors.isEmpty ? deck.colors : analysis.colors;
    if (bracket == deck.bracket && _sameColors(colors, deck.colors)) return;
    await decks.updateDeck(deck.copyWith(bracket: bracket, colors: colors));
  }

  /// Condivide la wantlist testuale. `false` se non manca nulla.
  Future<bool> exportWantlist(
    Deck deck,
    DeckCompletion completion, {
    required String subject,
  }) async {
    final text = Wantlist.format(completion.missing);
    if (text.isEmpty) return false;
    await share(text, subject: subject);
    return true;
  }

  static String _withScheme(String text) =>
      text.startsWith('http') ? text : 'https://$text';

  static bool _sameColors(List<MtgColor> a, List<MtgColor> b) =>
      MtgColor.toSymbols(a) == MtgColor.toSymbols(b);
}

final deckActionsProvider = Provider<DeckActions>(
  (ref) => DeckActions(
    importer: ref.watch(deckImporterProvider),
    decks: ref.watch(deckRepositoryProvider),
    completion: ref.watch(deckCompletionServiceProvider),
    resolver: ref.watch(deckPrintResolverProvider),
    sync: ref.watch(deckInventorySyncProvider),
    share: ref.watch(textSharerProvider),
  ),
);
