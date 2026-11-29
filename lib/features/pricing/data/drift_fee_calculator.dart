import 'dart:async';

import '../../../core/contracts/contracts.dart';
import '../../../core/db/app_database.dart';
import '../../../core/domain/domain.dart';
import '../application/fee_math.dart';
import 'pricing_dao.dart';
import 'pricing_settings.dart';

/// [FeeCalculator] reale sulla tabella `marketplace_fees`.
///
/// **Default.** Lo schema v1 (WP0) crea la tabella con `FeeTable.defaults`,
/// valori segnaposto scelti per riprodurre il mockup. Al primo accesso, se la
/// tabella è ancora esattamente quel seed (l'utente non l'ha mai toccata),
/// viene sostituita con [defaults] (di norma [kPublicFeeTable], le tariffe
/// pubbliche ricercate). L'operazione avviene una sola volta
/// (`pricing.feesDefaultsVersion`); una tabella già personalizzata non viene
/// mai sovrascritta.
class DriftFeeCalculator implements FeeCalculator {
  DriftFeeCalculator({
    required this._dao,
    required this._settings,
    required this._clock,
    this.defaults = kPublicFeeTable,
  });

  /// Versione dei default applicati (aumentarla per proporre nuove tariffe
  /// a chi non ha mai modificato la tabella).
  static const int defaultsVersion = 1;

  final PricingDao _dao;
  final PricingSettings _settings;
  final DateTime Function() _clock;
  final FeeTable defaults;

  Future<void>? _ready;

  Future<void> _ensureDefaults() =>
      _ready ??= _applyDefaults().catchError((Object e) {
        _ready = null;
        throw e;
      });

  Future<void> _applyDefaults() async {
    if (await _settings.feesDefaultsVersion() >= defaultsVersion) return;
    final rows = await _dao.fees();
    final current = tableFromRows(rows, fallback: defaults);
    if (rows.isEmpty || current == FeeTable.defaults) {
      await _dao.replaceFees(defaults, _clock());
    }
    await _settings.saveFeesDefaultsVersion(defaultsVersion);
  }

  /// Tabella dalle righe DB; i marketplace senza riga prendono [fallback].
  static FeeTable tableFromRows(
    List<MarketplaceFeeRow> rows, {
    required FeeTable fallback,
  }) {
    final fees = <Marketplace, MarketplaceFee>{
      for (final r in rows)
        r.marketplace: MarketplaceFee(
          marketplace: r.marketplace,
          percentBp: r.percentBp,
          fixed: r.fixedFee,
          minFee: r.minFee,
        ),
    };
    for (final m in Marketplace.values) {
      fees.putIfAbsent(m, () => fallback.of(m));
    }
    return FeeTable(fees: fees);
  }

  @override
  Stream<FeeTable> watchTable() async* {
    await _ensureDefaults();
    yield* _dao
        .watchFees()
        .map((rows) => tableFromRows(rows, fallback: defaults))
        .distinct();
  }

  @override
  Future<FeeTable> currentTable() async {
    await _ensureDefaults();
    return tableFromRows(await _dao.fees(), fallback: defaults);
  }

  @override
  Future<void> saveTable(FeeTable table) async {
    await _ensureDefaults();
    await _dao.replaceFees(table, _clock());
  }

  @override
  FeeEstimate estimate(FeeTable table, Marketplace marketplace, Money gross) =>
      estimateFee(table, marketplace, gross);
}
