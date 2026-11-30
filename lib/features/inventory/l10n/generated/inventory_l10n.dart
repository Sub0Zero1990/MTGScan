import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'inventory_l10n_it.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of InventoryL10n
/// returned by `InventoryL10n.of(context)`.
///
/// Applications need to include `InventoryL10n.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/inventory_l10n.dart';
///
/// return MaterialApp(
///   localizationsDelegates: InventoryL10n.localizationsDelegates,
///   supportedLocales: InventoryL10n.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the InventoryL10n.supportedLocales
/// property.
abstract class InventoryL10n {
  InventoryL10n(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static InventoryL10n of(BuildContext context) {
    return Localizations.of<InventoryL10n>(context, InventoryL10n)!;
  }

  static const LocalizationsDelegate<InventoryL10n> delegate =
      _InventoryL10nDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('it')];

  /// No description provided for @inventoryTitle.
  ///
  /// In it, this message translates to:
  /// **'Inventario'**
  String get inventoryTitle;

  /// No description provided for @inventoryCount.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{1 carta} other{{count} carte}}'**
  String inventoryCount(int count);

  /// No description provided for @inventorySearchHint.
  ///
  /// In it, this message translates to:
  /// **'Cerca una carta'**
  String get inventorySearchHint;

  /// No description provided for @inventoryFilterAll.
  ///
  /// In it, this message translates to:
  /// **'Tutte'**
  String get inventoryFilterAll;

  /// No description provided for @inventoryFilterToSell.
  ///
  /// In it, this message translates to:
  /// **'Da vendere'**
  String get inventoryFilterToSell;

  /// No description provided for @inventoryFilterToKeep.
  ///
  /// In it, this message translates to:
  /// **'Da tenere'**
  String get inventoryFilterToKeep;

  /// No description provided for @inventoryFilterInDeck.
  ///
  /// In it, this message translates to:
  /// **'In mazzo'**
  String get inventoryFilterInDeck;

  /// No description provided for @inventoryEmpty.
  ///
  /// In it, this message translates to:
  /// **'Nessuna carta trovata'**
  String get inventoryEmpty;

  /// No description provided for @inventoryEmptyCollection.
  ///
  /// In it, this message translates to:
  /// **'L\'inventario è vuoto. Tocca Scansiona per aggiungere le prime carte.'**
  String get inventoryEmptyCollection;

  /// No description provided for @inventoryItemTitle.
  ///
  /// In it, this message translates to:
  /// **'Dettaglio carta'**
  String get inventoryItemTitle;

  /// No description provided for @inventoryItemQuantity.
  ///
  /// In it, this message translates to:
  /// **'Quantità'**
  String get inventoryItemQuantity;

  /// No description provided for @inventoryItemCondition.
  ///
  /// In it, this message translates to:
  /// **'Condizione'**
  String get inventoryItemCondition;

  /// No description provided for @inventoryItemLanguage.
  ///
  /// In it, this message translates to:
  /// **'Lingua'**
  String get inventoryItemLanguage;

  /// No description provided for @inventoryItemLocation.
  ///
  /// In it, this message translates to:
  /// **'Posizione'**
  String get inventoryItemLocation;

  /// No description provided for @inventoryItemStatus.
  ///
  /// In it, this message translates to:
  /// **'Stato'**
  String get inventoryItemStatus;

  /// No description provided for @inventoryItemPrice.
  ///
  /// In it, this message translates to:
  /// **'Prezzo'**
  String get inventoryItemPrice;

  /// No description provided for @inventoryItemNoLocation.
  ///
  /// In it, this message translates to:
  /// **'Nessuna posizione'**
  String get inventoryItemNoLocation;

  /// No description provided for @inventoryItemDeleteConfirm.
  ///
  /// In it, this message translates to:
  /// **'Eliminare questa carta dall\'inventario?'**
  String get inventoryItemDeleteConfirm;

  /// No description provided for @inventoryItemNotFound.
  ///
  /// In it, this message translates to:
  /// **'Questa carta non è più nell\'inventario.'**
  String get inventoryItemNotFound;

  /// No description provided for @inventoryItemPage.
  ///
  /// In it, this message translates to:
  /// **'Pagina'**
  String get inventoryItemPage;

  /// No description provided for @inventoryItemPageHint.
  ///
  /// In it, this message translates to:
  /// **'Nessuna'**
  String get inventoryItemPageHint;

  /// No description provided for @inventoryItemDeck.
  ///
  /// In it, this message translates to:
  /// **'Mazzo'**
  String get inventoryItemDeck;

  /// No description provided for @inventoryItemChooseDeck.
  ///
  /// In it, this message translates to:
  /// **'In quale mazzo?'**
  String get inventoryItemChooseDeck;

  /// No description provided for @inventoryItemNoDecks.
  ///
  /// In it, this message translates to:
  /// **'Nessun mazzo: importane uno dalla sezione Mazzi.'**
  String get inventoryItemNoDecks;

  /// No description provided for @inventoryItemNotes.
  ///
  /// In it, this message translates to:
  /// **'Note'**
  String get inventoryItemNotes;

  /// No description provided for @inventoryItemNotesHint.
  ///
  /// In it, this message translates to:
  /// **'Es. angolo rovinato'**
  String get inventoryItemNotesHint;

  /// No description provided for @inventoryItemPriceCustom.
  ///
  /// In it, this message translates to:
  /// **'Prezzo personalizzato'**
  String get inventoryItemPriceCustom;

  /// No description provided for @inventoryItemPriceTrend.
  ///
  /// In it, this message translates to:
  /// **'Trend di mercato'**
  String get inventoryItemPriceTrend;

  /// No description provided for @inventoryItemPriceNone.
  ///
  /// In it, this message translates to:
  /// **'Prezzo non disponibile'**
  String get inventoryItemPriceNone;

  /// No description provided for @inventoryItemPrintLine.
  ///
  /// In it, this message translates to:
  /// **'{set} · {setName} · n. {number}'**
  String inventoryItemPrintLine(String set, String setName, String number);

  /// No description provided for @inventoryItemSaved.
  ///
  /// In it, this message translates to:
  /// **'Modifiche salvate'**
  String get inventoryItemSaved;

  /// No description provided for @inventoryItemDeleted.
  ///
  /// In it, this message translates to:
  /// **'Carta eliminata'**
  String get inventoryItemDeleted;

  /// No description provided for @inventoryItemDecrease.
  ///
  /// In it, this message translates to:
  /// **'Diminuisci'**
  String get inventoryItemDecrease;

  /// No description provided for @inventoryItemIncrease.
  ///
  /// In it, this message translates to:
  /// **'Aumenta'**
  String get inventoryItemIncrease;

  /// No description provided for @locationsTitle.
  ///
  /// In it, this message translates to:
  /// **'Posizioni'**
  String get locationsTitle;

  /// No description provided for @locationsSelectTitle.
  ///
  /// In it, this message translates to:
  /// **'Scegli la posizione'**
  String get locationsSelectTitle;

  /// No description provided for @locationsAdd.
  ///
  /// In it, this message translates to:
  /// **'Aggiungi posizione'**
  String get locationsAdd;

  /// No description provided for @locationsEdit.
  ///
  /// In it, this message translates to:
  /// **'Modifica posizione'**
  String get locationsEdit;

  /// No description provided for @locationsEmpty.
  ///
  /// In it, this message translates to:
  /// **'Nessuna posizione. Aggiungi un binder o una scatola per ritrovare le tue carte.'**
  String get locationsEmpty;

  /// No description provided for @locationsName.
  ///
  /// In it, this message translates to:
  /// **'Nome'**
  String get locationsName;

  /// No description provided for @locationsNameHint.
  ///
  /// In it, this message translates to:
  /// **'Es. Binder 3'**
  String get locationsNameHint;

  /// No description provided for @locationsKind.
  ///
  /// In it, this message translates to:
  /// **'Tipo'**
  String get locationsKind;

  /// No description provided for @locationsKindBinder.
  ///
  /// In it, this message translates to:
  /// **'Binder'**
  String get locationsKindBinder;

  /// No description provided for @locationsKindBox.
  ///
  /// In it, this message translates to:
  /// **'Scatola'**
  String get locationsKindBox;

  /// No description provided for @locationsKindDeck.
  ///
  /// In it, this message translates to:
  /// **'Mazzo'**
  String get locationsKindDeck;

  /// No description provided for @locationsKindOther.
  ///
  /// In it, this message translates to:
  /// **'Altro'**
  String get locationsKindOther;

  /// No description provided for @locationsDeleteConfirm.
  ///
  /// In it, this message translates to:
  /// **'Eliminare «{name}»? Le carte che contiene resteranno senza posizione.'**
  String locationsDeleteConfirm(String name);

  /// No description provided for @locationsSubtitle.
  ///
  /// In it, this message translates to:
  /// **'{kind} · {cards}'**
  String locationsSubtitle(String kind, String cards);

  /// No description provided for @backupTitle.
  ///
  /// In it, this message translates to:
  /// **'Backup'**
  String get backupTitle;

  /// No description provided for @backupDescription.
  ///
  /// In it, this message translates to:
  /// **'Il backup è un file JSON con inventario, posizioni, mazzi, annunci, vendite e impostazioni. Catalogo e prezzi non sono inclusi: si riscaricano da soli. I token di CardTrader e OpenRouter non vengono mai esportati.'**
  String get backupDescription;

  /// No description provided for @backupExport.
  ///
  /// In it, this message translates to:
  /// **'Esporta backup'**
  String get backupExport;

  /// No description provided for @backupExportSubtitle.
  ///
  /// In it, this message translates to:
  /// **'Condividi o salva il file JSON'**
  String get backupExportSubtitle;

  /// No description provided for @backupImport.
  ///
  /// In it, this message translates to:
  /// **'Importa backup'**
  String get backupImport;

  /// No description provided for @backupImportSubtitle.
  ///
  /// In it, this message translates to:
  /// **'Sostituisce i dati attuali'**
  String get backupImportSubtitle;

  /// No description provided for @backupImportConfirm.
  ///
  /// In it, this message translates to:
  /// **'L\'import sostituisce tutti i dati attuali. Continuare?'**
  String get backupImportConfirm;

  /// No description provided for @backupExportDone.
  ///
  /// In it, this message translates to:
  /// **'Backup esportato'**
  String get backupExportDone;

  /// No description provided for @backupImportDone.
  ///
  /// In it, this message translates to:
  /// **'Backup importato'**
  String get backupImportDone;

  /// No description provided for @backupInvalidFile.
  ///
  /// In it, this message translates to:
  /// **'Il file non è un backup valido'**
  String get backupInvalidFile;

  /// No description provided for @backupFailed.
  ///
  /// In it, this message translates to:
  /// **'Operazione non riuscita. Riprova.'**
  String get backupFailed;

  /// No description provided for @backupShareSubject.
  ///
  /// In it, this message translates to:
  /// **'Backup MTG Scanner'**
  String get backupShareSubject;

  /// No description provided for @inventorySelect.
  ///
  /// In it, this message translates to:
  /// **'Seleziona più carte'**
  String get inventorySelect;

  /// No description provided for @inventorySelectionCount.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =0{Nessuna selezionata} =1{1 selezionata} other{{count} selezionate}}'**
  String inventorySelectionCount(int count);

  /// No description provided for @inventorySelectAll.
  ///
  /// In it, this message translates to:
  /// **'Seleziona tutte'**
  String get inventorySelectAll;

  /// No description provided for @inventoryDeselectAll.
  ///
  /// In it, this message translates to:
  /// **'Deseleziona'**
  String get inventoryDeselectAll;

  /// No description provided for @inventoryExitSelection.
  ///
  /// In it, this message translates to:
  /// **'Esci dalla selezione'**
  String get inventoryExitSelection;

  /// No description provided for @inventoryActionRemove.
  ///
  /// In it, this message translates to:
  /// **'Rimuovi'**
  String get inventoryActionRemove;

  /// No description provided for @inventoryRemoveConfirm.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{Rimuovere 1 carta dall\'inventario?} other{Rimuovere {count} carte dall\'inventario?}}'**
  String inventoryRemoveConfirm(int count);

  /// No description provided for @inventoryRemoveConfirmBody.
  ///
  /// In it, this message translates to:
  /// **'Potrai annullare subito dopo.'**
  String get inventoryRemoveConfirmBody;

  /// No description provided for @inventoryRemovedCount.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{1 carta rimossa} other{{count} carte rimosse}}'**
  String inventoryRemovedCount(int count);

  /// No description provided for @inventoryRemovedCard.
  ///
  /// In it, this message translates to:
  /// **'{name} rimossa'**
  String inventoryRemovedCard(String name);

  /// No description provided for @inventoryRemovedCards.
  ///
  /// In it, this message translates to:
  /// **'{name} ×{count} rimosse'**
  String inventoryRemovedCards(String name, int count);

  /// No description provided for @inventoryStatusChanged.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{1 carta: {status}} other{{count} carte: {status}}}'**
  String inventoryStatusChanged(int count, String status);

  /// No description provided for @inventoryCardStatusChanged.
  ///
  /// In it, this message translates to:
  /// **'{name}: {status}'**
  String inventoryCardStatusChanged(String name, String status);

  /// No description provided for @inventorySkippedInDeck.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{1 carta in mazzo non modificata (si gestisce dal mazzo)} other{{count} carte in mazzo non modificate (si gestiscono dal mazzo)}}'**
  String inventorySkippedInDeck(int count);

  /// No description provided for @inventoryNothingChanged.
  ///
  /// In it, this message translates to:
  /// **'Nessuna carta modificata'**
  String get inventoryNothingChanged;

  /// No description provided for @inventoryUndo.
  ///
  /// In it, this message translates to:
  /// **'Annulla'**
  String get inventoryUndo;

  /// No description provided for @inventorySwipeRemove.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{Rimuovi} other{Rimuovi tutte ({count})}}'**
  String inventorySwipeRemove(int count);

  /// No description provided for @inventorySwipeRemoveCopies.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{Rimuovi 1 copia} other{Rimuovi {count} copie}}'**
  String inventorySwipeRemoveCopies(int count);

  /// No description provided for @inventoryPendingBanner.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{1 carta da confermare} other{{count} carte da confermare}}'**
  String inventoryPendingBanner(int count);

  /// No description provided for @inventoryPendingShow.
  ///
  /// In it, this message translates to:
  /// **'Mostra'**
  String get inventoryPendingShow;

  /// No description provided for @inventoryPendingActive.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =0{Nessuna carta da confermare} other{Da confermare: {count}}}'**
  String inventoryPendingActive(int count);

  /// No description provided for @inventoryPendingReview.
  ///
  /// In it, this message translates to:
  /// **'Rivedi'**
  String get inventoryPendingReview;

  /// No description provided for @inventoryPendingShowAll.
  ///
  /// In it, this message translates to:
  /// **'Mostra tutte le carte'**
  String get inventoryPendingShowAll;

  /// No description provided for @inventoryA11yConfirm.
  ///
  /// In it, this message translates to:
  /// **'Conferma come {status}'**
  String inventoryA11yConfirm(String status);
}

class _InventoryL10nDelegate extends LocalizationsDelegate<InventoryL10n> {
  const _InventoryL10nDelegate();

  @override
  Future<InventoryL10n> load(Locale locale) {
    return SynchronousFuture<InventoryL10n>(lookupInventoryL10n(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['it'].contains(locale.languageCode);

  @override
  bool shouldReload(_InventoryL10nDelegate old) => false;
}

InventoryL10n lookupInventoryL10n(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'it':
      return InventoryL10nIt();
  }

  throw FlutterError(
    'InventoryL10n.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
