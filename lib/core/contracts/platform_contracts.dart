/// Archivio cifrato per token e chiavi (flutter_secure_storage).
/// Owner: **WP0 / WP-H**.
abstract interface class SecureStore {
  Future<String?> read(String key);

  Future<void> write(String key, String value);

  Future<void> delete(String key);
}

/// Chiavi note di [SecureStore] (già complete per v1: non serve modificarle).
abstract final class SecureKeys {
  /// Token personale CardTrader (WP-E).
  static const cardTraderToken = 'cardtrader.token';

  /// Chiave API OpenRouter ottenuta via PKCE (WP-G).
  static const openRouterKey = 'openrouter.key';
}

/// Impostazioni chiave/valore persistenti (tabella `app_settings`).
/// I valori sono stringhe (JSON per i tipi complessi). Owner: **WP0 / WP-H**.
abstract interface class SettingsStore {
  Future<String?> getString(String key);

  Stream<String?> watchString(String key);

  /// `null` rimuove la chiave.
  Future<void> setString(String key, String? value);
}

/// Chiavi note di [SettingsStore], raggruppate per package proprietario.
/// Ogni package usa **solo** il proprio prefisso; le nuove chiavi si
/// dichiarano nel codice del package (es. `'pricing.rounding'`) senza
/// modificare questo file.
abstract final class SettingsKeys {
  /// Nome mostrato nel saluto della Home (WP-C).
  static const userName = 'home.userName';

  /// Strategia annunci di default (WP-E), valore = `PricingStrategy.name`.
  static const defaultPricingStrategy = 'listings.defaultStrategy';

  /// JSON di `ConditionMultipliers` (WP-D).
  static const conditionMultipliers = 'pricing.conditionMultipliers';

  /// Ultimo polling ordini CardTrader, ISO-8601 (WP-E).
  static const lastOrdersPoll = 'marketplace.lastOrdersPoll';

  /// Modello OpenRouter scelto (WP-G).
  static const aiModelId = 'ai.modelId';

  /// Posizione di default per le nuove carte (WP-B/WP-C).
  static const defaultLocationId = 'inventory.defaultLocationId';
}
