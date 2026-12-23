/// Yanıt şemasının Anthropic yapılandırılmış çıktısına indirgenmesi
/// (ADR 0026).
///
/// `output_config.format.schema` JSON şemasının bir alt kümesini kabul eder:
/// sayı sınırları (`minimum`, `maximum`) ve dizi kısıtları (`minItems`,
/// `maxItems`) desteklenmez, her nesnede `additionalProperties: false`
/// zorunludur, `null` olabilen `enum` için `anyOf` önerilir. Bu yüzden
/// `buildIntentResponseSchema` çıktısı burada dönüştürülür:
///
/// - Desteklenmeyen sınırlar çıkarılır ve `description` alanına Türkçe kısa
///   not olarak taşınır.
/// - `null` içeren `enum`, `anyOf: [{enum}, {type: null}]` olur.
/// - İzin listesi ([kAnthropicSchemaKeywords]) dışındaki anahtar atılır.
///
/// Şema yalnız üretimi daraltır; çıkarılan sınırlar dahil bütün kurallar
/// çıktı kapısında (`IntentOutputGate` → `IntentValidator`) aynen denetlenir.
library;

/// Dönüştürülmüş şemada kalabilen anahtarlar (test bunu denetler).
const Set<String> kAnthropicSchemaKeywords = {
  'type',
  'properties',
  'required',
  'additionalProperties',
  'enum',
  'items',
  'anyOf',
  'description',
};

/// [schema]'yı Anthropic'in kabul ettiği alt kümeye çevirir. Girdi
/// değiştirilmez; aynı girdi her zaman aynı çıktıyı (ve anahtar sırasını)
/// verir, böylece istem önbelleği bozulmaz.
Map<String, Object?> toAnthropicSchema(Map<String, Object?> schema) {
  final values = schema['enum'];
  if (values is List && values.contains(null)) {
    return {
      'anyOf': [
        {
          'type': 'string',
          'enum': [
            for (final value in values) ?value,
          ],
        },
        {'type': 'null'},
      ],
      'description': ?_description(schema),
    };
  }
  final type = schema['type'];
  final isObject =
      type == 'object' || (type is List && type.contains('object'));
  return {
    for (final MapEntry(:key, :value) in schema.entries)
      if (kAnthropicSchemaKeywords.contains(key) &&
          key != 'description' &&
          key != 'additionalProperties')
        key: switch ((key, value)) {
          ('properties', final Map<String, Object?> properties) => {
            for (final MapEntry(key: name, value: child) in properties.entries)
              name: _child(child),
          },
          ('anyOf', final List<Object?> options) => [
            for (final option in options) _child(option),
          ],
          ('items', _) => _child(value),
          _ => value,
        },
    if (isObject) 'additionalProperties': false,
    'description': ?_description(schema),
  };
}

Object? _child(Object? value) =>
    value is Map<String, Object?> ? toAnthropicSchema(value) : value;

/// Var olan açıklama ve şemadan çıkarılan sınırlar; ikisi de yoksa null.
String? _description(Map<String, Object?> schema) {
  final parts = [
    if (schema['description'] case final String text) text,
    if (schema['minimum'] case final num min) 'en az $min',
    if (schema['maximum'] case final num max) 'en çok $max',
    if (schema['minItems'] case final int min) 'en az $min öğe',
    if (schema['maxItems'] case final int max) 'en çok $max öğe',
  ];
  return parts.isEmpty ? null : parts.join(', ');
}
