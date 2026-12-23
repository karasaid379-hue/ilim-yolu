/// Sağlayıcıya gönderilen yanıt şeması (B5 görev 10; ADR 0022 §3).
///
/// `content/schema/niyet.schema.json` (şema v3) için Gemini
/// `responseJsonSchema` alt kümesi. Yalnız belgede desteklenen anahtarlar
/// kullanılır: `type` (null içeren tür dizisi), `properties`, `required`,
/// `additionalProperties`, `enum`, `minimum`/`maximum`, `items`,
/// `minItems`/`maxItems`, `anyOf` (yanında `type` olmadan), `description`.
/// `allOf`, `if/then`, `multipleOf`, `pattern`, `uniqueItems` gönderilmez:
/// sağlayıcı bunları yok sayar. Tutarlılık kuralları ve 5'in katı denetimi
/// çıktı kapısında (`IntentValidator`) yapılır; şema yalnız üretimi daraltır.
///
/// Aynı şema kendi sunucumuzdaki OpenAI uyumlu uca da
/// `response_format.json_schema.schema` olarak gider (ADR 0025; vLLM ya da
/// llama.cpp kısıtlı çözümleme). Çalışma zamanının bu anahtarların hepsini
/// desteklediği kiralık GPU ölçümünde doğrulanır; çıktı kapısı her durumda
/// ayrıca doğrular.
library;

import 'package:ilim_core/ilim_core.dart';

import '../catalog/catalog_snapshot.dart';

/// Şemada izin verilen anahtarlar (test bunu denetler).
const Set<String> kProviderSchemaKeywords = {
  'type',
  'properties',
  'required',
  'additionalProperties',
  'enum',
  'minimum',
  'maximum',
  'items',
  'minItems',
  'maxItems',
  'anyOf',
  'description',
};

/// [catalog] sürümü için yanıt şeması. Konu dizisi yalnız katalogdaki tam
/// kimlikleri (grup ve alt konu) kabul eder.
Map<String, Object?> buildIntentResponseSchema(CatalogSnapshot catalog) {
  final ids = [...catalog.allIds]..sort();
  return {
    'type': 'object',
    'additionalProperties': false,
    'required': [...IntentJsonKeys.all],
    'properties': {
      IntentJsonKeys.intent: {
        'type': 'string',
        'enum': [
          'create_round',
          'review_mistakes',
          IntentJsonKeys.unclear,
          IntentJsonKeys.refuse,
        ],
      },
      IntentJsonKeys.topics: {
        'anyOf': [
          {'type': 'null'},
          {
            'type': 'string',
            'enum': [IntentJsonKeys.mixedTopics],
          },
          {
            'type': 'array',
            'minItems': 1,
            'maxItems': IntentValidator.maxTopics,
            'items': {'type': 'string', 'enum': ids},
          },
        ],
      },
      IntentJsonKeys.questionCount: {
        'type': ['integer', 'null'],
        'minimum': ProfileSettings.minCount,
        'maximum': ProfileSettings.maxCount,
        'description': '${ProfileSettings.countStep} adımlı',
      },
      IntentJsonKeys.difficulty: _nullableEnum([
        'easy',
        'medium',
        'hard',
        'mixed',
      ]),
      IntentJsonKeys.timeMode: _nullableEnum([
        'classic',
        'relaxed',
        'untimed',
      ]),
      IntentJsonKeys.refusalReason: _nullableEnum([
        for (final reason in RefusalReason.values) reason.jsonValue,
      ]),
    },
  };
}

Map<String, Object?> _nullableEnum(List<String> values) => {
  'type': ['string', 'null'],
  'enum': [...values, null],
};
