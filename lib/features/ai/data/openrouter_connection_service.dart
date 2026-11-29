import 'dart:math';

import '../../../core/contracts/contracts.dart';
import '../../../core/domain/domain.dart';
import '../../../core/utils/streams.dart';
import 'ai_exception.dart';
import 'openrouter_client.dart';
import 'openrouter_models.dart';
import 'openrouter_oauth.dart';
import 'pkce.dart';

/// Avvia il server loopback (iniettabile nei test).
typedef LoopbackServerFactory = Future<LoopbackCallbackServer> Function({
  required String expectedState,
});

/// [AiConnectionService] reale: OAuth PKCE con OpenRouter, chiave in
/// [SecureStore] (`SecureKeys.openRouterKey`), modello scelto in
/// [SettingsStore] (`SettingsKeys.aiModelId`, assente = "Consigliato").
class OpenRouterConnectionService implements AiConnectionService {
  OpenRouterConnectionService({
    required this._secureStore,
    required this._settings,
    required this._client,
    this._authenticator = flutterWebAuthenticator,
    this._callbackMode = OpenRouterCallbackMode.loopback,
    LoopbackServerFactory? loopbackServer,
    Random? random,
    this._clock = DateTime.now,
    this.callbackTimeout = const Duration(seconds: 10),
  }) : _loopback = loopbackServer ?? LoopbackCallbackServer.start,
       _random = random ?? Random.secure();

  final SecureStore _secureStore;
  final SettingsStore _settings;
  final OpenRouterClient _client;
  final WebAuthenticator _authenticator;
  final OpenRouterCallbackMode _callbackMode;
  final LoopbackServerFactory _loopback;
  final Random _random;
  final DateTime Function() _clock;

  /// Attesa massima del codice sul loopback dopo la chiusura del browser.
  final Duration callbackTimeout;

  final ValueStore<AiConnectionStatus> _status = ValueStore(
    const AiConnectionStatus(),
  );
  Future<void>? _loaded;
  List<OpenRouterModel>? _models;

  Future<void> _ensureLoaded() => _loaded ??= () async {
    final key = await _secureStore.read(SecureKeys.openRouterKey);
    final model = await _settings.getString(SettingsKeys.aiModelId);
    _status.value = AiConnectionStatus(
      connected: key != null && key.isNotEmpty,
      modelId: model,
    );
  }();

  @override
  Stream<AiConnectionStatus> watchStatus() async* {
    await _ensureLoaded();
    yield* _status.watch();
  }

  @override
  Future<AiConnectionStatus> status() async {
    await _ensureLoaded();
    return _status.value;
  }

  /// Chiave salvata (solo per il client di chat).
  Future<String?> apiKey() async {
    final key = await _secureStore.read(SecureKeys.openRouterKey);
    return key == null || key.isEmpty ? null : key;
  }

  @override
  Future<void> connect() async {
    await _ensureLoaded();
    final pkce = PkcePair.generate(random: _random);
    final state = generateOAuthState(random: _random);
    final code = switch (_callbackMode) {
      OpenRouterCallbackMode.loopback => await _codeViaLoopback(pkce, state),
      OpenRouterCallbackMode.customScheme => await _codeViaScheme(pkce, state),
    };
    final key = await _client.exchangeCode(
      code: code,
      codeVerifier: pkce.verifier,
    );
    await _secureStore.write(SecureKeys.openRouterKey, key);
    _status.update((s) => s.copyWith(connected: true));
  }

  Future<String> _codeViaLoopback(PkcePair pkce, String state) async {
    final server = await _loopback(expectedState: state);
    try {
      final url = buildOpenRouterAuthUrl(
        callbackUrl: server.callbackUrl,
        codeChallenge: pkce.challenge,
        state: state,
      );
      await _authenticator(
        url: url.toString(),
        callbackUrlScheme: kOAuthCallbackScheme,
      );
      // Il redirect verso lo schema arriva dopo che il server ha ricevuto
      // il codice: di norma il future è già completo.
      return await server.code.timeout(
        callbackTimeout,
        onTimeout: () => throw const AiException(
          AiErrorKind.authFailed,
          'codice non ricevuto',
        ),
      );
    } finally {
      await server.close();
    }
  }

  Future<String> _codeViaScheme(PkcePair pkce, String state) async {
    final url = buildOpenRouterAuthUrl(
      callbackUrl: kOAuthAppCallback,
      codeChallenge: pkce.challenge,
      state: state,
    );
    final result = await _authenticator(
      url: url.toString(),
      callbackUrlScheme: kOAuthCallbackScheme,
    );
    return codeFromCallback(Uri.parse(result), expectedState: state);
  }

  /// Cancella la chiave dal telefono. Il modello scelto resta.
  @override
  Future<void> disconnect() async {
    await _ensureLoaded();
    await _secureStore.delete(SecureKeys.openRouterKey);
    _status.update((s) => s.copyWith(connected: false));
  }

  /// Lista completa dei modelli (in cache per la sessione; ritentata dopo
  /// un errore).
  Future<List<OpenRouterModel>> openRouterModels() async =>
      _models ??= await _client.fetchModels();

  @override
  Future<List<AiModelInfo>> models() async =>
      modelsForPicker(await openRouterModels(), now: _clock());

  @override
  Future<void> selectModel(String? modelId) async {
    await _ensureLoaded();
    await _settings.setString(SettingsKeys.aiModelId, modelId);
    _status.update((s) => s.copyWith(modelId: modelId));
  }

  /// Modello da usare per la chat: quello scelto o il consigliato. Se la
  /// lista non è raggiungibile si usa l'id scelto (o il primo candidato)
  /// senza informazioni sulle capacità.
  Future<OpenRouterModel> resolveModel() async {
    final chosen = (await status()).modelId;
    List<OpenRouterModel> all;
    try {
      all = await openRouterModels();
    } on AiException {
      all = const [];
    }
    if (chosen != null) {
      for (final m in all) {
        if (m.id == chosen) return m;
      }
      return OpenRouterModel(id: chosen, name: chosen);
    }
    return pickRecommendedModel(all, now: _clock()) ??
        OpenRouterModel(
          id: kRecommendedModelCandidates.first,
          name: kRecommendedModelCandidates.first,
        );
  }
}
