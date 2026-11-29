import 'package:material_ui/material_ui.dart';

import '../domain/domain.dart';
import 'generated/core_l10n.dart';

export 'generated/core_l10n.dart';

/// Accesso rapido alle stringhe core: `context.l10n.navHome`.
extension CoreL10nContext on BuildContext {
  CoreL10n get l10n => CoreL10n.of(this);
}

/// Stringhe core senza `BuildContext` (fonti "Da fare", servizi).
CoreL10n get coreL10nIt => lookupCoreL10n(const Locale('it'));

/// Etichette localizzate degli enum di dominio.
extension CoreL10nLabels on CoreL10n {
  String itemStatus(ItemStatus s) => switch (s) {
    ItemStatus.toSell => statusToSell,
    ItemStatus.toKeep => statusToKeep,
    ItemStatus.inDeck => statusInDeck,
    ItemStatus.pendingConfirm => statusPendingConfirm,
    ItemStatus.bulk => statusBulk,
    ItemStatus.sold => statusSold,
  };

  /// Nome esteso della condizione (`Near Mint`). Per il codice breve usare
  /// `Condition.code`.
  String condition(Condition c) => switch (c) {
    Condition.mint => conditionMint,
    Condition.nearMint => conditionNearMint,
    Condition.excellent => conditionExcellent,
    Condition.good => conditionGood,
    Condition.lightPlayed => conditionLightPlayed,
    Condition.played => conditionPlayed,
    Condition.poor => conditionPoor,
  };

  String language(CardLanguage l) => switch (l) {
    CardLanguage.en => languageEn,
    CardLanguage.it => languageIt,
    CardLanguage.fr => languageFr,
    CardLanguage.de => languageDe,
    CardLanguage.es => languageEs,
    CardLanguage.pt => languagePt,
    CardLanguage.ja => languageJa,
    CardLanguage.ko => languageKo,
    CardLanguage.ru => languageRu,
    CardLanguage.zhs => languageZhs,
    CardLanguage.zht => languageZht,
  };

  String pricingStrategy(PricingStrategy s) => switch (s) {
    PricingStrategy.quick => strategyQuick,
    PricingStrategy.market => strategyMarket,
    PricingStrategy.max => strategyMax,
  };

  String deckFormat(DeckFormat f) => switch (f) {
    DeckFormat.commander => formatCommander,
    DeckFormat.modern => formatModern,
    DeckFormat.standard => formatStandard,
    DeckFormat.pioneer => formatPioneer,
    DeckFormat.legacy => formatLegacy,
    DeckFormat.vintage => formatVintage,
    DeckFormat.pauper => formatPauper,
    DeckFormat.brawl => formatBrawl,
    DeckFormat.other => formatOther,
  };

  /// `Binder 2, p. 14` / `Scatola blu`.
  String locationShort(StorageLocation? location, int? page) {
    if (location == null) return '';
    return page == null
        ? location.name
        : locationWithPageShort(location.name, page);
  }

  /// `Binder 2, pagina 14`.
  String locationLong(StorageLocation? location, int? page) {
    if (location == null) return '';
    return page == null
        ? location.name
        : locationWithPageLong(location.name, page);
  }
}
