import '../../../core/domain/domain.dart';

/// Un modello di `GET /api/v1/models` (solo i campi che servono all'app).
class OpenRouterModel {
  const OpenRouterModel({
    required this.id,
    required this.name,
    this.contextLength,
    this.promptPrice,
    this.completionPrice,
    this.supportedParameters = const {},
    this.outputModalities = const {'text'},
    this.expirationDate,
    this.maxCompletionTokens,
  });

  /// Parser tollerante: campi mancanti o di tipo inatteso non fanno fallire
  /// l'intera lista.
  factory OpenRouterModel.fromJson(Map<String, dynamic> json) {
    final pricing = json['pricing'];
    final architecture = json['architecture'];
    final params = json['supported_parameters'];
    final top = json['top_provider'];
    final outputs = architecture is Map
        ? architecture['output_modalities']
        : null;
    final name = json['name'];
    return OpenRouterModel(
      id: json['id'] as String,
      name: name is String && name.trim().isNotEmpty
          ? name.trim()
          : json['id'] as String,
      contextLength: (json['context_length'] as num?)?.toInt(),
      promptPrice: pricing is Map ? _price(pricing['prompt']) : null,
      completionPrice: pricing is Map ? _price(pricing['completion']) : null,
      supportedParameters: params is List
          ? params.whereType<String>().toSet()
          : const {},
      outputModalities: outputs is List
          ? outputs.whereType<String>().toSet()
          : const {'text'},
      expirationDate: json['expiration_date'] is String
          ? DateTime.tryParse(json['expiration_date'] as String)
          : null,
      maxCompletionTokens: top is Map
          ? (top['max_completion_tokens'] as num?)?.toInt()
          : null,
    );
  }

  final String id;
  final String name;
  final int? contextLength;

  /// Prezzo in dollari per token (stringa decimale di OpenRouter convertita
  /// in numero). Serve **solo** a ordinare i modelli per costo: non è un
  /// importo dell'app (gli importi in euro sono sempre [Money]).
  final num? promptPrice;
  final num? completionPrice;
  final Set<String> supportedParameters;
  final Set<String> outputModalities;
  final DateTime? expirationDate;

  /// Limite di token in uscita del provider principale (`top_provider`).
  final int? maxCompletionTokens;

  /// Supporta `response_format: {type: json_schema}` (structured outputs).
  bool get supportsJsonSchema =>
      supportedParameters.contains('structured_outputs');

  /// Supporta almeno `response_format` (JSON mode).
  bool get supportsResponseFormat =>
      supportsJsonSchema || supportedParameters.contains('response_format');

  bool get outputsText => outputModalities.contains('text');

  bool get isFree =>
      id.endsWith(':free') || (promptPrice == 0 && completionPrice == 0);

  AiModelInfo toInfo({bool recommended = false}) => AiModelInfo(
    id: id,
    name: name,
    contextLength: contextLength,
    recommended: recommended,
  );

  static num? _price(Object? value) => switch (value) {
    final num n => n,
    final String s => num.tryParse(s),
    _ => null,
  };
}

/// Modelli preferiti come "Consigliato", in ordine: economici, con
/// structured outputs, contesto ampio e buona conoscenza di Magic.
/// Il primo presente nella lista di OpenRouter (e adatto) vince; se nessuno
/// è disponibile si usa [pickRecommendedModel] con un'euristica.
const List<String> kRecommendedModelCandidates = [
  'anthropic/claude-haiku-5.5',
  'google/gemini-3.1-flash-lite',
  'openai/gpt-4.1-mini',
  'deepseek/deepseek-v4-flash',
  'google/gemini-2.5-flash-lite',
  'openai/gpt-4o-mini',
];

/// Contesto minimo per il riepilogo di una collezione grande.
const int kMinRecommendedContext = 64000;

/// Parsing della risposta di `/api/v1/models` (`{"data": [...]}`).
/// Le voci malformate vengono ignorate.
List<OpenRouterModel> parseOpenRouterModels(Object? body) {
  final data = body is Map ? body['data'] : null;
  if (data is! List) return const [];
  final out = <OpenRouterModel>[];
  for (final entry in data) {
    if (entry is! Map<String, dynamic> || entry['id'] is! String) continue;
    try {
      out.add(OpenRouterModel.fromJson(entry));
    } on Object {
      // voce non valida: ignorata
    }
  }
  return out;
}

bool _usable(OpenRouterModel m, DateTime now) =>
    m.outputsText &&
    m.supportsResponseFormat &&
    (m.contextLength ?? 0) >= kMinRecommendedContext &&
    (m.expirationDate == null || m.expirationDate!.isAfter(now));

/// Sceglie il modello "Consigliato": il primo di
/// [kRecommendedModelCandidates] presente e adatto, altrimenti il modello
/// adatto (structured outputs, testo, contesto ≥ 64k, non in scadenza,
/// non gratuito) più economico in output. `null` se la lista è vuota.
OpenRouterModel? pickRecommendedModel(
  List<OpenRouterModel> models, {
  DateTime? now,
}) {
  final today = now ?? DateTime.now();
  final byId = {for (final m in models) m.id: m};
  for (final id in kRecommendedModelCandidates) {
    final m = byId[id];
    if (m != null && _usable(m, today)) return m;
  }
  final usable =
      models
          .where(
            (m) =>
                _usable(m, today) &&
                m.supportsJsonSchema &&
                !m.isFree &&
                !m.id.endsWith(':batch'),
          )
          .toList()
        ..sort(
          (a, b) => (a.completionPrice ?? double.infinity).compareTo(
            b.completionPrice ?? double.infinity,
          ),
        );
  return usable.isEmpty ? null : usable.first;
}

/// Lista per la scelta del modello: il consigliato per primo (marcato
/// `recommended`), poi i modelli testuali in ordine di nome. Le varianti
/// `:batch` (API batch, non adatte a richieste interattive) sono escluse.
List<AiModelInfo> modelsForPicker(
  List<OpenRouterModel> models, {
  DateTime? now,
}) {
  final recommended = pickRecommendedModel(models, now: now);
  final others =
      models
          .where(
            (m) =>
                m.outputsText &&
                !m.id.endsWith(':batch') &&
                m.id != recommended?.id,
          )
          .toList()
        ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
  return [
    if (recommended != null) recommended.toInfo(recommended: true),
    for (final m in others) m.toInfo(),
  ];
}
