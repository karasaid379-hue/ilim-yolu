/// İçerik şemalarının kullandığı kadarıyla JSON Schema (2020-12) doğrulayıcı.
///
/// Ağ erişimi ve dış şema yoktur. Desteklenmeyen bir anahtar sözcük sessizce
/// geçilmez; [JsonSchema.unsupported] listesinde görünür.
/// Yalnızca saf Dart kullanır. İçerik aracı (`tools/icerik_cli`), uygulama
/// testleri ve Dal 2 sunucusu aynı kodu kullanır (ADR 0012, ADR 0015).
library;

import 'package:collection/collection.dart';

/// Tek bir doğrulama hatası.
final class SchemaError {
  /// Bir hata oluşturur.
  const SchemaError({
    required this.path,
    required this.keyword,
    required this.message,
    this.value,
  });

  /// Hatalı değere giden yol: nesne alanı için `String`, dizi öğesi için `int`.
  ///
  /// Eksik alanda yol o alanı da içerir.
  final List<Object> path;

  /// Hatayı üreten anahtar sözcük.
  final String keyword;

  /// Türkçe açıklama.
  final String message;

  /// Hatalı değer (eksik alanda null).
  final Object? value;

  /// `hadis.derece`, `siklar[1]` biçiminde yol.
  String get field {
    final buffer = StringBuffer();
    for (final part in path) {
      if (part is int) {
        buffer.write('[$part]');
      } else {
        if (buffer.isNotEmpty) buffer.write('.');
        buffer.write(part);
      }
    }
    return buffer.toString();
  }

  @override
  String toString() => path.isEmpty ? message : "'$field': $message";
}

const Set<String> _annotations = {
  r'$schema',
  r'$id',
  r'$comment',
  r'$defs',
  'title',
  'description',
  'default',
};

const Set<String> _assertions = {
  r'$ref',
  'type',
  'enum',
  'const',
  'properties',
  'required',
  'additionalProperties',
  'items',
  'minItems',
  'maxItems',
  'uniqueItems',
  'contains',
  'minLength',
  'maxLength',
  'pattern',
  'format',
  'minimum',
  'maximum',
  'multipleOf',
  'allOf',
  'if',
  'then',
  'else',
  'not',
};

const Map<String, String> _typeNames = {
  'string': 'metin',
  'integer': 'tam sayı',
  'number': 'sayı',
  'boolean': 'evet/hayır',
  'array': 'liste',
  'object': 'alan: değer eşlemesi',
  'null': 'boş',
};

const Set<String> _formats = {'date', 'uri'};

const String _refPrefix = r'#/$defs/';

const DeepCollectionEquality _equality = DeepCollectionEquality();

final RegExp _datePattern = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$');

/// Çözümlenmiş bir JSON şeması.
final class JsonSchema {
  /// [root] `jsonDecode` çıktısı olan şema nesnesidir.
  JsonSchema(this.root) {
    _scan(root, '#');
  }

  /// Şemanın kökü.
  final Map<String, Object?> root;

  final List<String> _unsupported = [];

  /// Desteklenmeyen anahtar sözcükler ve biçimler (`yol: ad`).
  List<String> get unsupported => List.unmodifiable(_unsupported);

  Map<String, Object?> get _defs => switch (root[r'$defs']) {
    final Map<String, Object?> defs => defs,
    _ => const {},
  };

  void _scan(Object? schema, String at) {
    if (schema is bool) return;
    if (schema is! Map<String, Object?>) {
      _unsupported.add('$at: şema nesnesi değil');
      return;
    }
    for (final MapEntry(:key, :value) in schema.entries) {
      if (!_annotations.contains(key) && !_assertions.contains(key)) {
        _unsupported.add('$at: $key');
        continue;
      }
      // Yanlış türde değer, doğrulamada kuralın sessizce atlanmasına yol açar.
      if (!_hasValidType(key, value)) {
        _unsupported.add('$at: $key değeri');
        continue;
      }
      switch (key) {
        case r'$defs' || 'properties':
          for (final entry in (value! as Map<String, Object?>).entries) {
            _scan(entry.value, '$at/$key/${entry.key}');
          }
        case 'additionalProperties' ||
            'items' ||
            'contains' ||
            'if' ||
            'then' ||
            'else' ||
            'not':
          _scan(value, '$at/$key');
        case 'allOf':
          for (final (index, sub) in (value! as List<Object?>).indexed) {
            _scan(sub, '$at/$key/$index');
          }
        case r'$ref':
          if (value is! String ||
              !value.startsWith(_refPrefix) ||
              !_defs.containsKey(value.substring(_refPrefix.length))) {
            _unsupported.add('$at: \$ref $value');
          }
        case 'type':
          for (final type in value is List<Object?> ? value : [value]) {
            if (!_typeNames.containsKey(type)) {
              _unsupported.add('$at: type $type');
            }
          }
        case 'format':
          if (!_formats.contains(value)) {
            _unsupported.add('$at: format $value');
          }
      }
    }
  }

  /// [instance] değerini doğrular; hata yoksa boş liste döner.
  List<SchemaError> validate(Object? instance) {
    final errors = <SchemaError>[];
    _validate(root, instance, const [], errors);
    return errors;
  }

  bool _isValid(Object? schema, Object? value) {
    final errors = <SchemaError>[];
    _validate(schema, value, const [], errors);
    return errors.isEmpty;
  }

  void _validate(
    Object? schema,
    Object? value,
    List<Object> path,
    List<SchemaError> errors,
  ) {
    void fail(String keyword, String message) => errors.add(
      SchemaError(path: path, keyword: keyword, message: message, value: value),
    );

    if (schema == false) fail('false', 'burada değer olamaz');
    if (schema is! Map<String, Object?>) return;

    if (schema[r'$ref'] case final String ref) {
      _validate(_defs[ref.substring(_refPrefix.length)], value, path, errors);
    }

    if (schema['type'] case final Object type) {
      final types = type is List<Object?> ? type : [type];
      if (!types.any((t) => _matchesType(t, value))) {
        fail(
          'type',
          'tür uyumsuz: beklenen ${types.map((t) => _typeNames[t]).join(' veya ')}, '
              'gelen ${_describeType(value)}',
        );
        // Tür yanlışken diğer denetimler yalnızca gürültü üretir.
        return;
      }
    }

    if (schema['enum'] case final List<Object?> allowed) {
      if (!allowed.any((item) => _equality.equals(item, value))) {
        fail(
          'enum',
          'geçersiz değer ${_show(value)}; izin verilenler: '
              '${allowed.map(_show).join(', ')}',
        );
      }
    }
    if (schema.containsKey('const') &&
        !_equality.equals(schema['const'], value)) {
      fail('const', 'değer ${_show(schema['const'])} olmalı');
    }

    switch (value) {
      case final Map<String, Object?> map:
        _validateObject(schema, map, path, errors);
      case final List<Object?> list:
        _validateArray(schema, list, path, errors);
      case final String text:
        _validateString(schema, text, fail);
      case final num number:
        _validateNumber(schema, number, fail);
      default:
        break;
    }

    if (schema['allOf'] case final List<Object?> all) {
      for (final sub in all) {
        _validate(sub, value, path, errors);
      }
    }
    if (schema.containsKey('if')) {
      final branch = _isValid(schema['if'], value) ? 'then' : 'else';
      if (schema.containsKey(branch)) {
        _validate(schema[branch], value, path, errors);
      }
    }
    if (schema.containsKey('not') && _isValid(schema['not'], value)) {
      fail('not', 'değer yasaklanan bir biçime uyuyor');
    }
  }

  void _validateObject(
    Map<String, Object?> schema,
    Map<String, Object?> value,
    List<Object> path,
    List<SchemaError> errors,
  ) {
    if (schema['required'] case final List<Object?> required) {
      for (final name in required.cast<String>()) {
        if (!value.containsKey(name)) {
          errors.add(
            SchemaError(
              path: [...path, name],
              keyword: 'required',
              message: 'zorunlu alan eksik',
            ),
          );
        }
      }
    }
    final properties =
        (schema['properties'] as Map<String, Object?>?) ?? const {};
    final additional = schema['additionalProperties'];
    for (final MapEntry(:key, value: item) in value.entries) {
      if (properties.containsKey(key)) {
        _validate(properties[key], item, [...path, key], errors);
      } else if (additional == false) {
        errors.add(
          SchemaError(
            path: [...path, key],
            keyword: 'additionalProperties',
            message: 'tanımlanmayan alan',
            value: item,
          ),
        );
      } else if (additional != null) {
        _validate(additional, item, [...path, key], errors);
      }
    }
  }

  void _validateArray(
    Map<String, Object?> schema,
    List<Object?> value,
    List<Object> path,
    List<SchemaError> errors,
  ) {
    void fail(String keyword, String message, [List<Object>? at]) => errors.add(
      SchemaError(
        path: at ?? path,
        keyword: keyword,
        message: message,
        value: value,
      ),
    );

    if (schema['minItems'] case final int min when value.length < min) {
      fail('minItems', 'en az $min öğe olmalı (şu an ${value.length})');
    }
    if (schema['maxItems'] case final int max when value.length > max) {
      fail('maxItems', 'en fazla $max öğe olmalı (şu an ${value.length})');
    }
    if (schema['uniqueItems'] == true) {
      for (var i = 1; i < value.length; i++) {
        final repeated = value
            .take(i)
            .any((earlier) => _equality.equals(earlier, value[i]));
        if (repeated) {
          fail('uniqueItems', 'yinelenen öğe ${_show(value[i])}', [...path, i]);
        }
      }
    }
    if (schema.containsKey('items')) {
      for (final (index, item) in value.indexed) {
        _validate(schema['items'], item, [...path, index], errors);
      }
    }
    if (schema.containsKey('contains') &&
        !value.any((item) => _isValid(schema['contains'], item))) {
      fail('contains', 'beklenen öğe listede yok');
    }
  }

  void _validateString(
    Map<String, Object?> schema,
    String value,
    void Function(String keyword, String message) fail,
  ) {
    // Uzunluk kod noktasıyla ölçülür (UTF-16 birimiyle değil).
    final length = value.runes.length;
    if (schema['minLength'] case final int min when length < min) {
      fail('minLength', 'en az $min karakter olmalı (şu an $length)');
    }
    if (schema['maxLength'] case final int max when length > max) {
      fail('maxLength', 'en fazla $max karakter olmalı (şu an $length)');
    }
    if (schema['pattern'] case final String pattern) {
      if (!RegExp(pattern, unicode: true).hasMatch(value)) {
        fail('pattern', '${_show(value)} beklenen biçimde değil ($pattern)');
      }
    }
    if (schema['format'] == 'date' && !_isDate(value)) {
      fail('format', 'geçerli bir tarih değil ${_show(value)} (YYYY-AA-GG)');
    }
    if (schema['format'] == 'uri' &&
        !(Uri.tryParse(value)?.hasScheme ?? false)) {
      fail('format', 'geçerli bir adres değil ${_show(value)}');
    }
  }

  void _validateNumber(
    Map<String, Object?> schema,
    num value,
    void Function(String keyword, String message) fail,
  ) {
    if (schema['minimum'] case final num min when value < min) {
      fail('minimum', 'en az $min olmalı (şu an $value)');
    }
    if (schema['maximum'] case final num max when value > max) {
      fail('maximum', 'en fazla $max olmalı (şu an $value)');
    }
    if (schema['multipleOf'] case final num step when value % step != 0) {
      fail('multipleOf', '$step sayısının katı olmalı (şu an $value)');
    }
  }
}

/// [keyword] değerinin, doğrulayıcının okuduğu türde olup olmadığı. Alt şema
/// alanları, `$ref` ve `format` [JsonSchema] taramasında ayrıca denetlenir.
bool _hasValidType(String keyword, Object? value) => switch (keyword) {
  'minItems' ||
  'maxItems' ||
  'minLength' ||
  'maxLength' => value is int && value >= 0,
  'minimum' || 'maximum' => value is num,
  'multipleOf' => value is num && value > 0,
  'uniqueItems' => value is bool,
  'pattern' => value is String && _isRegExp(value),
  'required' => value is List<Object?> && value.every((item) => item is String),
  'enum' || 'allOf' => value is List<Object?>,
  'properties' || r'$defs' => value is Map<String, Object?>,
  'type' => value is String || value is List<Object?> && value.isNotEmpty,
  _ => true,
};

bool _isRegExp(String pattern) {
  try {
    RegExp(pattern, unicode: true);
    return true;
  } on FormatException {
    return false;
  }
}

bool _matchesType(Object? type, Object? value) => switch (type) {
  'string' => value is String,
  'integer' =>
    value is int ||
        (value is double && value.isFinite && value == value.truncate()),
  'number' => value is num,
  'boolean' => value is bool,
  'array' => value is List<Object?>,
  'object' => value is Map<String, Object?>,
  'null' => value == null,
  _ => false,
};

String _describeType(Object? value) => switch (value) {
  null => 'boş',
  String() => 'metin',
  int() => 'tam sayı',
  double() => 'ondalık sayı',
  bool() => 'evet/hayır',
  List() => 'liste',
  _ => 'alan: değer eşlemesi',
};

String _show(Object? value) => switch (value) {
  null => 'boş',
  String() => "'$value'",
  _ => '$value',
};

bool _isDate(String value) {
  final match = _datePattern.firstMatch(value);
  if (match == null) return false;
  final year = int.parse(match[1]!);
  final month = int.parse(match[2]!);
  final day = int.parse(match[3]!);
  // DateTime taşan günü bir sonraki aya aktarır; aynen dönmüyorsa geçersizdir.
  final date = DateTime.utc(year, month, day);
  return date.year == year && date.month == month && date.day == day;
}
