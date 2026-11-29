import 'dart:convert';

import 'package:meta/meta.dart';

import '../../../core/contracts/contracts.dart';
import '../../../core/domain/domain.dart';
import '../application/pricing_rules.dart';

/// Chiavi `pricing.*` di `SettingsStore` (owner WP-D).
abstract final class PricingSettingsKeys {
  /// JSON di `ConditionMultipliers` (chiave condivisa in `SettingsKeys`).
  static const conditionMultipliers = SettingsKeys.conditionMultipliers;

  /// JSON di [PricingRules].
  static const rules = 'pricing.rules';

  /// JSON di [PriceGuideMeta].
  static const priceGuide = 'pricing.priceGuide';

  /// `true` se il price guide (~27 MB) può essere scaricato in automatico
  /// anche sulla rete mobile (default: solo Wi-Fi). Il pulsante
  /// "Aggiorna ora" delle Impostazioni scarica comunque.
  static const priceGuideOnMobileData = 'pricing.priceGuideOnMobileData';

  /// Versione dei default della tabella commissioni già applicata
  /// (vedi `DriftFeeCalculator`).
  static const feesDefaultsVersion = 'pricing.feesDefaultsVersion';
}

/// Stato dell'ultimo download del price guide.
@immutable
class PriceGuideMeta {
  const PriceGuideMeta({
    this.lastSuccess,
    this.lastAttempt,
    this.etag,
    this.createdAt,
    this.rows,
    this.lastError,
  });

  factory PriceGuideMeta.fromJson(Map<String, Object?> json) {
    DateTime? date(String key) {
      final v = json[key];
      return v is String ? DateTime.tryParse(v) : null;
    }

    final etag = json['etag'];
    final created = json['createdAt'];
    final rows = json['rows'];
    final error = json['lastError'];
    return PriceGuideMeta(
      lastSuccess: date('lastSuccess'),
      lastAttempt: date('lastAttempt'),
      etag: etag is String ? etag : null,
      createdAt: created is String ? created : null,
      rows: rows is int ? rows : null,
      lastError: error is String ? error : null,
    );
  }

  /// Ultimo aggiornamento riuscito (anche "non modificato", HTTP 304).
  final DateTime? lastSuccess;

  /// Ultimo tentativo (riuscito o no).
  final DateTime? lastAttempt;

  /// `ETag` dell'ultimo file importato (download condizionale).
  final String? etag;

  /// `createdAt` dichiarato dal file Cardmarket.
  final String? createdAt;

  /// Prodotti importati dall'ultimo file.
  final int? rows;
  final String? lastError;

  Map<String, Object?> toJson() => {
    'lastSuccess': lastSuccess?.toIso8601String(),
    'lastAttempt': lastAttempt?.toIso8601String(),
    'etag': etag,
    'createdAt': createdAt,
    'rows': rows,
    'lastError': lastError,
  };
}

/// Lettura/scrittura delle impostazioni di WP-D su [SettingsStore].
/// Valori mancanti o corrotti tornano ai default (mai eccezioni).
class PricingSettings {
  PricingSettings(this._store);

  final SettingsStore _store;

  // --- Moltiplicatori per condizione ---------------------------------------

  Future<ConditionMultipliers> multipliers() async => parseMultipliers(
    await _store.getString(PricingSettingsKeys.conditionMultipliers),
  );

  Stream<ConditionMultipliers> watchMultipliers() => _store
      .watchString(PricingSettingsKeys.conditionMultipliers)
      .map(parseMultipliers)
      .distinct();

  Future<void> saveMultipliers(ConditionMultipliers m) => _store.setString(
    PricingSettingsKeys.conditionMultipliers,
    jsonEncode(normalizeMultipliers(m).toJson()),
  );

  /// Completa i moltiplicatori mancanti con i default e limita i valori a
  /// 0–100% (una condizione peggiore non vale più di NM).
  static ConditionMultipliers normalizeMultipliers(ConditionMultipliers m) =>
      ConditionMultipliers(
        basisPoints: {
          for (final c in Condition.values)
            c: (m.basisPoints[c] ?? kDefaultConditionMultipliers[c] ?? 10000)
                .clamp(0, 10000),
        },
      );

  static ConditionMultipliers parseMultipliers(String? raw) {
    if (raw == null || raw.isEmpty) return const ConditionMultipliers();
    try {
      final json = jsonDecode(raw);
      if (json is! Map<String, Object?>) return const ConditionMultipliers();
      return normalizeMultipliers(ConditionMultipliers.fromJson(json));
    } on Object {
      return const ConditionMultipliers();
    }
  }

  // --- Regole strategie / arrotondamenti -----------------------------------

  Future<PricingRules> rules() async =>
      parseRules(await _store.getString(PricingSettingsKeys.rules));

  Stream<PricingRules> watchRules() =>
      _store.watchString(PricingSettingsKeys.rules).map(parseRules).distinct();

  Future<void> saveRules(PricingRules rules) =>
      _store.setString(PricingSettingsKeys.rules, jsonEncode(rules.toJson()));

  static PricingRules parseRules(String? raw) {
    if (raw == null || raw.isEmpty) return PricingRules.defaults;
    try {
      final json = jsonDecode(raw);
      return json is Map<String, Object?>
          ? PricingRules.fromJson(json)
          : PricingRules.defaults;
    } on FormatException {
      return PricingRules.defaults;
    }
  }

  // --- Price guide ---------------------------------------------------------

  Future<PriceGuideMeta> priceGuideMeta() async => _parsePriceGuideMeta(
    await _store.getString(PricingSettingsKeys.priceGuide),
  );

  Stream<PriceGuideMeta> watchPriceGuideMeta() => _store
      .watchString(PricingSettingsKeys.priceGuide)
      .map(_parsePriceGuideMeta);

  static PriceGuideMeta _parsePriceGuideMeta(String? raw) {
    if (raw == null || raw.isEmpty) return const PriceGuideMeta();
    try {
      final json = jsonDecode(raw);
      return json is Map<String, Object?>
          ? PriceGuideMeta.fromJson(json)
          : const PriceGuideMeta();
    } on FormatException {
      return const PriceGuideMeta();
    }
  }

  Future<void> savePriceGuideMeta(PriceGuideMeta meta) => _store.setString(
    PricingSettingsKeys.priceGuide,
    jsonEncode(meta.toJson()),
  );

  /// Download automatico del price guide anche su rete mobile (default no).
  Future<bool> priceGuideOnMobileData() async =>
      await _store.getString(PricingSettingsKeys.priceGuideOnMobileData) ==
      'true';

  Stream<bool> watchPriceGuideOnMobileData() => _store
      .watchString(PricingSettingsKeys.priceGuideOnMobileData)
      .map((v) => v == 'true')
      .distinct();

  Future<void> savePriceGuideOnMobileData({required bool allowed}) =>
      _store.setString(
        PricingSettingsKeys.priceGuideOnMobileData,
        allowed ? 'true' : 'false',
      );

  // --- Default commissioni -------------------------------------------------

  Future<int> feesDefaultsVersion() async =>
      int.tryParse(
        await _store.getString(PricingSettingsKeys.feesDefaultsVersion) ?? '',
      ) ??
      0;

  Future<void> saveFeesDefaultsVersion(int version) =>
      _store.setString(PricingSettingsKeys.feesDefaultsVersion, '$version');
}
