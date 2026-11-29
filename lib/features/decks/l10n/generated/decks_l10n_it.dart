// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'decks_l10n.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class DecksL10nIt extends DecksL10n {
  DecksL10nIt([String locale = 'it']) : super(locale);

  @override
  String get decksTitle => 'Mazzi';

  @override
  String decksFromSource(int count, String source) {
    return '$count da $source';
  }

  @override
  String get decksImportHint => 'Incolla link o lista Moxfield';

  @override
  String get decksImport => 'Importa';

  @override
  String get decksIdeasBanner => 'Idee di mazzo';

  @override
  String decksIdeasBannerSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mazzi che puoi quasi costruire',
      one: '1 mazzo che puoi quasi costruire',
    );
    return '$_temp0';
  }

  @override
  String decksProtectedInfo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count carte dei tuoi mazzi restano fuori dagli annunci.',
      one: '1 carta dei tuoi mazzi resta fuori dagli annunci.',
    );
    return '$_temp0';
  }

  @override
  String decksBracket(int bracket) {
    return 'Bracket $bracket';
  }

  @override
  String decksBracketEstimated(int bracket) {
    return 'Bracket $bracket (stimato)';
  }

  @override
  String get decksLegal => 'Legale';

  @override
  String get decksNotLegal => 'Non legale';

  @override
  String decksOwnedOf(int owned, int total) {
    return '$owned di $total in collezione';
  }

  @override
  String decksMissingCost(int count, String cost) {
    return '$count mancanti · $cost';
  }

  @override
  String get decksComplete => 'Completo';

  @override
  String get decksEmpty => 'Nessun mazzo: incolla una lista per iniziare.';

  @override
  String deckTabMissing(int count) {
    return 'Mancanti $count';
  }

  @override
  String deckTabProtected(int count) {
    return 'Protette $count';
  }

  @override
  String get deckTabUpgrade => 'Upgrade';

  @override
  String get deckCompletionCost => 'Completarlo costa';

  @override
  String get deckCheaper => 'conviene';

  @override
  String get deckExportWantlist => 'Esporta wantlist';

  @override
  String get deckImportTitle => 'Importa mazzo';

  @override
  String get deckImportPasteFallback =>
      'Non riesco a leggere il link: incolla la lista.';

  @override
  String deckImportUnparsed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count righe non riconosciute',
      one: '1 riga non riconosciuta',
    );
    return '$_temp0';
  }

  @override
  String get deckImportSave => 'Salva mazzo';
}
