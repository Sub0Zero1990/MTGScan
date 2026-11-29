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
  String decksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mazzi',
      one: '1 mazzo',
      zero: 'Nessun mazzo',
    );
    return '$_temp0';
  }

  @override
  String get decksImportHint => 'Incolla link o lista Moxfield';

  @override
  String get decksImport => 'Importa';

  @override
  String get decksPasteSheetTitle => 'Incolla la lista';

  @override
  String get decksPasteSheetHint =>
      '1 Atraxa, Praetors\' Voice\n1 Sol Ring (CMM) 410\n…';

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
  String get decksIdeasBannerSubtitleEmpty =>
      'Scopri cosa costruire con le tue carte';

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
  String decksMissingCount(int count) {
    return '$count mancanti';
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
  String deckWantlistSubject(String deck) {
    return 'Wantlist – $deck';
  }

  @override
  String get deckWantlistNothing =>
      'Non manca nessuna carta: niente da esportare.';

  @override
  String get deckNotFound => 'Mazzo non trovato.';

  @override
  String get deckMissingEmpty => 'Hai tutte le carte del mazzo.';

  @override
  String get deckNoPrice => 'n.d.';

  @override
  String get deckProtectedEmpty => 'Nessuna carta del mazzo in collezione.';

  @override
  String get deckProtectedHeld => 'Da vendere · trattenuta';

  @override
  String get deckProtectedOtherDeck => 'In un altro mazzo';

  @override
  String get deckProtectedOff =>
      'Protezione disattivata: le copie Da vendere possono andare negli annunci.';

  @override
  String get deckUpgradeIntro =>
      'Carte che hai già e non sono nel mazzo, nei suoi colori.';

  @override
  String get deckUpgradeEmpty => 'Nessun upgrade tra le tue carte.';

  @override
  String get deckUpgradeGameChanger => 'Game Changer';

  @override
  String deckUpgradeGameChangerBracket(int bracket) {
    return 'Game Changer · bracket $bracket';
  }

  @override
  String get deckUpgradeStaple => 'Staple Commander';

  @override
  String get deckUpgradeValue => 'Di valore';

  @override
  String get deckMenuTooltip => 'Opzioni del mazzo';

  @override
  String get deckMenuProtect => 'Tieni le carte fuori dagli annunci';

  @override
  String get deckMenuDelete => 'Elimina mazzo';

  @override
  String deckDeleteTitle(String name) {
    return 'Eliminare $name?';
  }

  @override
  String get deckDeleteBody => 'Le carte assegnate al mazzo tornano Da tenere.';

  @override
  String deckBracketTitle(int bracket) {
    return 'Bracket $bracket (stimato)';
  }

  @override
  String deckBracketGameChangers(int count, String cards) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Game Changer',
      one: '1 Game Changer',
    );
    return '$_temp0: $cards';
  }

  @override
  String deckBracketTooManyGameChangers(int count, String cards) {
    return 'Più di 3 Game Changer ($count): $cards';
  }

  @override
  String deckBracketMassLandDenial(String cards) {
    return 'Mass land denial: $cards';
  }

  @override
  String deckBracketExtraTurns(String cards) {
    return 'Turni extra (pochi): $cards';
  }

  @override
  String deckBracketManyExtraTurns(String cards) {
    return 'Molti turni extra, concatenabili: $cards';
  }

  @override
  String get deckBracketNone =>
      'Nessun Game Changer, mass land denial o turno extra.';

  @override
  String get deckBracketIntent =>
      'Stima automatica dalla lista: i bracket 1 e 5 dipendono dall\'intento del mazzo e le combo a 2 carte non sono controllate.';

  @override
  String deckLegalityTitle(String format) {
    return 'Legalità · $format';
  }

  @override
  String get deckLegalityOk => 'Nessun problema trovato.';

  @override
  String deckLegalityBanned(String card) {
    return '$card: bandita';
  }

  @override
  String deckLegalityNotLegal(String card) {
    return '$card: non legale nel formato';
  }

  @override
  String deckLegalityTooManyCopies(String card, int count) {
    return '$card: $count copie';
  }

  @override
  String deckLegalityDeckSize(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Il mazzo ha $count carte',
      one: 'Il mazzo ha 1 carta',
    );
    return '$_temp0';
  }

  @override
  String deckLegalitySideboardSize(int count) {
    return 'Sideboard di $count carte (massimo 15)';
  }

  @override
  String deckLegalityColorIdentity(String card) {
    return '$card: fuori dall\'identità di colore';
  }

  @override
  String get deckLegalityNoCommander => 'Manca il comandante';

  @override
  String deckLegalityUnresolved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count carte non verificate',
      one: '1 carta non verificata',
    );
    return '$_temp0';
  }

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

  @override
  String get deckImportLoading => 'Leggo il mazzo…';

  @override
  String get deckImportListHint =>
      'Incolla un link Moxfield o la lista del mazzo';

  @override
  String get deckImportRead => 'Leggi';

  @override
  String get deckImportNameLabel => 'Nome del mazzo';

  @override
  String get deckImportDefaultName => 'Mazzo importato';

  @override
  String get deckImportFormatLabel => 'Formato';

  @override
  String deckImportCards(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count carte',
      one: '1 carta',
    );
    return '$_temp0';
  }

  @override
  String deckImportCommanders(String names) {
    return 'Comandante: $names';
  }

  @override
  String deckImportUnresolved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count carte non trovate nel catalogo (escluse)',
      one: '1 carta non trovata nel catalogo (esclusa)',
    );
    return '$_temp0';
  }

  @override
  String get deckImportEmpty =>
      'Nessuna carta riconosciuta: controlla la lista.';

  @override
  String get deckImportUnsupportedLink =>
      'Link non supportato: incolla la lista.';

  @override
  String get deckImportNotFound =>
      'Mazzo Moxfield non trovato o privato: incolla la lista.';

  @override
  String get deckImportBlocked =>
      'Moxfield non risponde all\'app (protezione anti-bot o formato cambiato): incolla la lista.';

  @override
  String get deckImportNetworkError =>
      'Connessione non riuscita: riprova o incolla la lista.';

  @override
  String get deckImportFailed => 'Lettura della lista non riuscita: riprova.';

  @override
  String get deckSaveFailed => 'Salvataggio del mazzo non riuscito: riprova.';

  @override
  String get deckSectionCommander => 'Comandante';

  @override
  String get deckSectionMainboard => 'Mazzo';

  @override
  String get deckSectionSideboard => 'Sideboard';

  @override
  String get deckSectionMaybeboard => 'Forse';
}
