import 'package:flutter_test/flutter_test.dart';
import 'package:mtg_scanner/features/ai/data/openrouter_models.dart';

import 'ai_test_utils.dart';

void main() {
  final now = DateTime(2026, 11, 29);
  final models = parseOpenRouterModels(fixtureJson('models.json'));

  test('consigliato: primo candidato presente e adatto', () {
    expect(
      pickRecommendedModel(models, now: now)!.id,
      'anthropic/claude-haiku-5.5',
    );
  });

  test('se il primo manca si passa al candidato successivo', () {
    final without = models
        .where((m) => !m.id.startsWith('anthropic/'))
        .toList();
    expect(
      pickRecommendedModel(without, now: now)!.id,
      'google/gemini-3.1-flash-lite',
    );
  });

  test('nessun candidato: il più economico con structured outputs, '
      'escludendo gratuiti, batch, in scadenza e senza response_format', () {
    final pool = models
        .where((m) => !kRecommendedModelCandidates.contains(m.id))
        .toList();
    // Restano: haiku batch, llama (no rf), gemini 2.5 flash (scade il
    // 1/12/2026, ancora valido il 29/11), gemma free, mistral nemo.
    expect(pickRecommendedModel(pool, now: now)!.id, 'mistralai/mistral-nemo');
    final later = DateTime(2026, 12, 2);
    final onlyGemini = pool
        .where((m) => m.id == 'google/gemini-2.5-flash')
        .toList();
    expect(
      pickRecommendedModel(onlyGemini, now: now)!.id,
      'google/gemini-2.5-flash',
    );
    expect(pickRecommendedModel(onlyGemini, now: later), isNull);
    expect(pickRecommendedModel(const []), isNull);
  });

  test('lista per il selettore: consigliato primo, niente :batch', () {
    final list = modelsForPicker(models, now: now);
    expect(list.first.id, 'anthropic/claude-haiku-5.5');
    expect(list.first.recommended, isTrue);
    expect(list.where((m) => m.recommended), hasLength(1));
    expect(list.any((m) => m.id.endsWith(':batch')), isFalse);
    expect(
      list.map((m) => m.id),
      contains('meta-llama/llama-3.1-70b-instruct'),
    );
    final names = list.skip(1).map((m) => m.name.toLowerCase()).toList();
    expect(names, [...names]..sort());
  });
}
