// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'core_l10n.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class CoreL10nIt extends CoreL10n {
  CoreL10nIt([String locale = 'it']) : super(locale);

  @override
  String get appTitle => 'MTG Scanner';

  @override
  String get navHome => 'Home';

  @override
  String get navInventory => 'Inventario';

  @override
  String get navScan => 'Scansiona';

  @override
  String get navListings => 'Annunci';

  @override
  String get navDecks => 'Mazzi';

  @override
  String get statusToSell => 'Da vendere';

  @override
  String get statusToKeep => 'Da tenere';

  @override
  String get statusInDeck => 'In mazzo';

  @override
  String get statusPendingConfirm => 'Da confermare';

  @override
  String get statusBulk => 'Lotto bulk';

  @override
  String get statusSold => 'Venduta';

  @override
  String get conditionMint => 'Mint';

  @override
  String get conditionNearMint => 'Near Mint';

  @override
  String get conditionExcellent => 'Excellent';

  @override
  String get conditionGood => 'Good';

  @override
  String get conditionLightPlayed => 'Light Played';

  @override
  String get conditionPlayed => 'Played';

  @override
  String get conditionPoor => 'Poor';

  @override
  String get languageEn => 'Inglese';

  @override
  String get languageIt => 'Italiano';

  @override
  String get languageFr => 'Francese';

  @override
  String get languageDe => 'Tedesco';

  @override
  String get languageEs => 'Spagnolo';

  @override
  String get languagePt => 'Portoghese';

  @override
  String get languageJa => 'Giapponese';

  @override
  String get languageKo => 'Coreano';

  @override
  String get languageRu => 'Russo';

  @override
  String get languageZhs => 'Cinese semplificato';

  @override
  String get languageZht => 'Cinese tradizionale';

  @override
  String get strategyQuick => 'Rapida';

  @override
  String get strategyMarket => 'Mercato';

  @override
  String get strategyMax => 'Massimo';

  @override
  String get formatCommander => 'Commander';

  @override
  String get formatModern => 'Modern';

  @override
  String get formatStandard => 'Standard';

  @override
  String get formatPioneer => 'Pioneer';

  @override
  String get formatLegacy => 'Legacy';

  @override
  String get formatVintage => 'Vintage';

  @override
  String get formatPauper => 'Pauper';

  @override
  String get formatBrawl => 'Brawl';

  @override
  String get formatOther => 'Altro';

  @override
  String get foil => 'Foil';

  @override
  String get nonFoil => 'Non foil';

  @override
  String get trend => 'trend';

  @override
  String get estimated => 'stimato';

  @override
  String cardCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count carte',
      one: '1 carta',
      zero: 'Nessuna carta',
    );
    return '$_temp0';
  }

  @override
  String quantityTimes(int count) {
    return '×$count';
  }

  @override
  String collectorNumber(String number) {
    return 'n. $number';
  }

  @override
  String locationWithPageShort(String location, int page) {
    return '$location, p. $page';
  }

  @override
  String locationWithPageLong(String location, int page) {
    return '$location, pagina $page';
  }

  @override
  String positionOf(int current, int total) {
    return '$current di $total';
  }

  @override
  String get actionConfirm => 'Conferma';

  @override
  String get actionCancel => 'Annulla';

  @override
  String get actionSave => 'Salva';

  @override
  String get actionSkip => 'Salta';

  @override
  String get actionEdit => 'Modifica';

  @override
  String get actionDelete => 'Elimina';

  @override
  String get actionRetry => 'Riprova';

  @override
  String get actionClose => 'Chiudi';

  @override
  String get actionBack => 'Indietro';

  @override
  String get actionNotNow => 'Non ora';

  @override
  String get actionImport => 'Importa';

  @override
  String get actionExport => 'Esporta';

  @override
  String get actionShare => 'Condividi';

  @override
  String get actionSearch => 'Cerca';

  @override
  String get actionOther => 'Altre';

  @override
  String get loading => 'Caricamento…';

  @override
  String get errorGeneric => 'Qualcosa è andato storto. Riprova.';

  @override
  String get errorNetwork => 'Connessione non disponibile.';

  @override
  String get emptyList => 'Niente da mostrare';

  @override
  String get placeholderTitle => 'In costruzione';

  @override
  String placeholderBody(String owner) {
    return 'Questa schermata arriva con $owner.';
  }

  @override
  String todoPendingConfirmTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count carte da confermare',
      one: '1 carta da confermare',
    );
    return '$_temp0';
  }

  @override
  String get todoPendingConfirmSubtitle => 'Dall\'ultima scansione a raffica';

  @override
  String todoSaleTitle(String card, String marketplace) {
    return '$card venduta su $marketplace';
  }

  @override
  String todoSaleSubtitle(String marketplace) {
    return 'Rimuovila da $marketplace';
  }

  @override
  String todoDeckMissingSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count carte mancanti',
      one: '1 carta mancante',
    );
    return '$_temp0';
  }
}
