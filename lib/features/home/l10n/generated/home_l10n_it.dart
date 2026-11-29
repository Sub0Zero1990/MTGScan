// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'home_l10n.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class HomeL10nIt extends HomeL10n {
  HomeL10nIt([String locale = 'it']) : super(locale);

  @override
  String homeGreeting(String name) {
    return 'Ciao $name';
  }

  @override
  String get homeGreetingAnonymous => 'Ciao';

  @override
  String get homeTitle => 'La tua collezione';

  @override
  String get homeSettingsTooltip => 'Impostazioni';

  @override
  String get homeReadyToSell => 'Pronte da vendere';

  @override
  String homeReadyToSellSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count carte con prezzo suggerito',
      one: '1 carta con prezzo suggerito',
    );
    return '$_temp0';
  }

  @override
  String get homeReviewAndPublish => 'Rivedi e pubblica';

  @override
  String get homeStatToSell => 'Da vendere';

  @override
  String get homeStatToKeep => 'Da tenere';

  @override
  String get homeStatInDeck => 'In mazzo';

  @override
  String get homeTodoTitle => 'Da fare';

  @override
  String get homeTodoEmpty => 'Tutto in ordine: niente da fare.';

  @override
  String get homeEmptyCollection =>
      'La collezione è vuota. Tocca Scansiona per aggiungere le prime carte.';

  @override
  String homeBulkLot(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Lotto bulk: $count carte',
      one: 'Lotto bulk: 1 carta',
    );
    return '$_temp0';
  }
}
