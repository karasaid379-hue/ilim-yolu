/// Soru dosyalarının doğrulanması: şema ve şemanın ifade edemediği kurallar.
library;

import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_core/json_schema_lite.dart';
import 'package:yaml/yaml.dart';

import '../diagnostic.dart';
import '../konu_agaci.dart';
import '../yaml_source.dart';

/// Hatasız okunmuş bir soru kaydı.
final class ParsedQuestion {
  /// Bir kayıt oluşturur.
  const ParsedQuestion({
    required this.file,
    required this.line,
    required this.id,
    required this.topicId,
    required this.levels,
    required this.difficulty,
    required this.status,
    required this.data,
  });

  /// Kaynak dosya.
  final String file;

  /// Kaydın ilk satırı.
  final int line;

  /// Soru kimliği.
  final String id;

  /// Alt konu kimliği.
  final String topicId;

  /// Uygun seviyeler.
  final Set<AgeLevel> levels;

  /// Zorluk.
  final Difficulty difficulty;

  /// Onay durumu.
  final QuestionStatus status;

  /// Kaydın ham alanları (şemadan geçmiş).
  final Map<String, Object?> data;
}

/// Fidan sorularında en çok sözcük sayısı.
const int fidanMaxWords = 12;

/// Filiz sorularında en çok sözcük sayısı.
const int filizMaxWords = 20;

/// Verilmişse boş (yalnız boşluk) olamayacak metin alanları. Liste öğeleri
/// (`siklar`, `kaynak`) ve yalnız onaylıda zorunlu `onaylayan` ayrıca eklenir.
const List<List<String>> _textFields = [
  ['soru'],
  ['aciklama'],
  ['aciklama_sade'],
  ['yazar'],
  ['hadis', 'eser'],
  ['hadis', 'numara'],
  ['hadis', 'numaralandirma'],
  ['hadis', 'degerlendiren'],
  ['hadis', 'tercume_kaynagi'],
  ['ayet', 'sure'],
  ['ayet', 'ayet'],
  ['ayet', 'meal_kaynagi'],
];

/// Künyede ad yazılan alanlar: `-`, `?` gibi yer tutucular künye sayılmaz.
const List<List<String>> _citationNames = [
  ['hadis', 'eser'],
  ['hadis', 'numaralandirma'],
  ['hadis', 'degerlendiren'],
  ['hadis', 'tercume_kaynagi'],
  ['ayet', 'sure'],
  ['ayet', 'meal_kaynagi'],
];

/// Künyede numara yazılan alanlar.
const List<List<String>> _citationNumbers = [
  ['hadis', 'numara'],
  ['ayet', 'ayet'],
];

final RegExp _twoLetters = RegExp(r'\p{L}.*\p{L}', unicode: true, dotAll: true);
final RegExp _digit = RegExp('[0-9]');

/// Onaylı kayıtta kalmaması gereken editör notu (arama biçimine çevrilmiş).
final String _pendingMarker = normalizeForSearch('DOĞRULANACAK');

/// Onaylı soruda kabul edilen hadis dereceleri dışındakiler.
const Set<String> _rejectedGrades = {'zayif', 'mevzu'};

final RegExp _idPattern = RegExp(r'^([a-z]+(?:-[a-z]+)*)-[0-9]{4}$');
final RegExp _whitespace = RegExp(r'\s+');

/// Birden çok soru dosyasını sırayla doğrular (kimlikler dosyalar arası
/// benzersiz olmalıdır).
final class QuestionValidator {
  /// [schema] `soru.schema.json`, [tree] konu ağacıdır.
  QuestionValidator({required this.schema, required this.tree});

  /// Soru dosyası şeması.
  final JsonSchema schema;

  /// Konu ağacı.
  final TopicTree tree;

  /// Bulgular.
  final List<Diagnostic> diagnostics = [];

  /// Hatasız kayıtlar.
  final List<ParsedQuestion> questions = [];

  // Kimlik → ilk geçtiği `dosya:satır`.
  final Map<String, String> _seenIds = {};

  // Karşılaştırma biçimindeki soru metni → o metinle geçen kayıtlar.
  final Map<String, List<_SeenQuestion>> _seenTexts = {};

  /// [source] metnini [file] adıyla doğrular.
  void addFile(String source, String file) {
    final parsed = parseYaml(source, file);
    if (parsed.error case final error?) {
      diagnostics.add(error);
      return;
    }
    final root = parsed.node!;
    final plain = yamlToPlain(root);
    if (plain == null) {
      diagnostics.add(
        Diagnostic(
          file: file,
          severity: Severity.warning,
          code: 'bos-dosya',
          message: 'dosyada soru yok',
        ),
      );
      return;
    }

    final schemaErrors = schema.validate(plain);
    final found = <String>{};
    final fileDiagnostics = <Diagnostic>[];
    void add(Diagnostic diagnostic) {
      // Şemanın koşullu kuralları aynı hatayı iki kez üretebilir.
      if (found.add(diagnostic.toString())) fileDiagnostics.add(diagnostic);
    }

    for (final error in schemaErrors) {
      add(_fromSchema(error, root, plain, file));
    }

    if (plain is List<Object?> && root is YamlList) {
      for (final (index, item) in plain.indexed) {
        if (item is! Map<String, Object?>) continue;
        final node = root.nodes[index];
        final errorFields = {
          for (final error in schemaErrors)
            if (error.path.length > 1 && error.path.first == index)
              error.path[1],
        };
        final failed = schemaErrors.any(
          (error) => error.path.isNotEmpty && error.path.first == index,
        );
        final before = fileDiagnostics.where((d) => d.isError).length;
        final schemaFields = {
          for (final error in schemaErrors)
            if (error.path.isNotEmpty && error.path.first == index)
              _fieldName(error.path.sublist(1)),
        };
        _checkRecord(item, node, file, errorFields, add);
        _checkBlankTexts(item, node, file, schemaFields, add);
        _checkCitations(item, node, file, add);
        final clean =
            !failed && fileDiagnostics.where((d) => d.isError).length == before;
        if (clean) questions.add(_toParsed(item, node, file));
      }
    }
    diagnostics.addAll(fileDiagnostics);
  }

  ParsedQuestion _toParsed(
    Map<String, Object?> item,
    YamlNode node,
    String file,
  ) => ParsedQuestion(
    file: file,
    line: node.span.start.line + 1,
    id: item['id']! as String,
    topicId: item['konu']! as String,
    levels: Set.unmodifiable([
      for (final level in item['seviye']! as List<Object?>)
        AgeLevel.values.byName(level! as String),
    ]),
    difficulty: Difficulty.fromContentId(item['zorluk']! as String)!,
    status: QuestionStatus.fromContentId(item['durum']! as String)!,
    data: item,
  );

  Diagnostic _fromSchema(
    SchemaError error,
    YamlNode root,
    Object plain,
    String file,
  ) {
    final path = error.path;
    final record = plain is List<Object?> && path.isNotEmpty
        ? plain[path.first as int]
        : null;
    final question = record is Map<String, Object?> ? record : null;
    final approved = question?['durum'] == QuestionStatus.approved.contentId;
    // Kayıt içindeki alan yolu (dizideki sıra olmadan).
    final inner = path.length > 1 ? path.sublist(1) : const <Object>[];
    final field = SchemaError(
      path: inner,
      keyword: error.keyword,
      message: error.message,
    ).field;

    var code = switch (error.keyword) {
      'required' => 'zorunlu-alan',
      'additionalProperties' => 'fazla-alan',
      'type' => 'tur',
      'enum' || 'const' => 'gecersiz-deger',
      'pattern' => 'bicim',
      'format' => 'tarih',
      'minLength' || 'maxLength' => 'uzunluk',
      'minItems' || 'maxItems' => 'oge-sayisi',
      'uniqueItems' => 'yinelenen-oge',
      'minimum' || 'maximum' || 'multipleOf' => 'aralik',
      _ => 'sema',
    };
    var message = field.isEmpty ? error.message : "'$field': ${error.message}";

    if (error.keyword == 'format' && field.endsWith('url')) code = 'adres';
    if (approved &&
        (field == 'onaylayan' || field == 'onay_tarihi') &&
        (error.keyword == 'required' || error.keyword == 'type')) {
      code = 'onay-eksik';
      message = "onaylı soruda '$field' dolu olmalı";
    }
    if (approved &&
        field == 'hadis.derece' &&
        error.keyword == 'enum' &&
        _rejectedGrades.contains(error.value)) {
      code = 'onayli-hadis-derecesi';
      message =
          'onaylı soruda hadis derecesi yalnızca sahih veya hasen olabilir '
          "(yazılan: '${error.value}')";
    }
    if (field == 'hadis' && error.keyword == 'required') {
      code = 'hadis-alani';
      message = "hadis konusundaki soruda 'hadis' alanı zorunlu";
    }

    return Diagnostic.at(
      file,
      spanAt(root, path, atKey: error.keyword == 'additionalProperties'),
      code: code,
      message: message,
    );
  }

  /// Aynı metinli soruları bildirir. İki onaylı kayıt aynı metin ve şıklarla
  /// yayın paketine giremez (hata); diğer yinelemeler uyarıdır. Geri çekilen
  /// kayıt pakete girmediği için sayılmaz.
  void _checkRepeatedQuestion(
    Map<String, Object?> item,
    List<Object?> choices,
    YamlNode node,
    String file,
    void Function(Diagnostic) add,
  ) {
    final text = item['soru'];
    if (text is! String || text.trim().isEmpty) return;
    if (item['durum'] == QuestionStatus.withdrawn.contentId) return;

    final span = spanAt(node, ['soru']);
    final choiceSet = [
      for (final choice in choices.whereType<String>()) _comparable(choice),
    ]..sort();
    final current = (
      choices: choiceSet.join('\n'),
      approved: item['durum'] == QuestionStatus.approved.contentId,
      at: '$file:${span.start.line + 1}',
    );
    final earlier = _seenTexts.putIfAbsent(_comparable(text), () => []);
    final same = [
      for (final seen in earlier)
        if (seen.choices == current.choices) seen,
    ];
    final approvedTwin = current.approved
        ? same.where((seen) => seen.approved).firstOrNull
        : null;

    if (earlier.isNotEmpty) {
      final twin = approvedTwin ?? same.firstOrNull;
      add(
        Diagnostic.at(
          file,
          span,
          code: twin == null ? 'ayni-soru-metni' : 'ayni-soru',
          message: twin == null
              ? 'aynı soru metni başka şıklarla daha önce yazılmış: '
                    '${earlier.first.at}'
              : 'aynı soru ve şıklar daha önce yazılmış: ${twin.at}',
          severity: approvedTwin == null ? Severity.warning : Severity.error,
        ),
      );
    }
    earlier.add(current);
  }

  void _checkRecord(
    Map<String, Object?> item,
    YamlNode node,
    String file,
    Set<Object> errorFields,
    void Function(Diagnostic) add,
  ) {
    void report(
      String? fieldName,
      String code,
      String message, {
      Severity severity = Severity.error,
    }) => add(
      Diagnostic.at(
        file,
        spanAt(node, [?fieldName]),
        code: code,
        message: message,
        severity: severity,
      ),
    );

    final id = item['id'];
    final topicId = item['konu'];
    final topic = topicId is String ? tree.catalog.topicById(topicId) : null;

    if (id is String) {
      final line = spanAt(node, ['id']).start.line + 1;
      final first = _seenIds[id];
      if (first != null) {
        report('id', 'ayni-id', "'$id' kimliği daha önce kullanılmış: $first");
      } else {
        _seenIds[id] = '$file:$line';
      }
    }

    if (topicId is String && !errorFields.contains('konu') && topic == null) {
      report(
        'konu',
        'bilinmeyen-konu',
        "'$topicId' konu ağacında (konu-agaci.yaml) yok",
      );
    }

    // Onaylı kayıtta doğrulanmamış bilgi pakete giremez (bütün alanlar).
    if (item['durum'] == QuestionStatus.approved.contentId) {
      for (final (path, value) in _texts(item)) {
        if (!normalizeForSearch(value).contains(_pendingMarker)) continue;
        final field = _fieldName(path);
        add(
          Diagnostic.at(
            file,
            spanAt(node, path),
            code: 'dogrulanacak-notu',
            message:
                "'$field': onaylı soruda 'DOĞRULANACAK' notu kalmış; "
                'bilgiyi doğrulayıp notu kaldırın ya da durumu inceleme yapın',
          ),
        );
      }
    }

    if (id is String && topic != null) {
      final match = _idPattern.firstMatch(id);
      final prefix = tree.prefixes[topic.id]!;
      if (match != null && match[1] != prefix) {
        report(
          'id',
          'id-onek',
          "'$id' kimliğinin öneki konuyla uyuşmuyor; "
              "${topic.id} için '$prefix-0001' biçiminde olmalı",
        );
      }
    }

    final choices = item['siklar'];
    final answer = item['dogru'];
    if (choices is List<Object?> &&
        answer is num &&
        !errorFields.contains('dogru') &&
        answer >= choices.length) {
      report(
        'dogru',
        'dogru-aralik',
        "'dogru' değeri $answer, ama ${choices.length} şık var "
            '(sıra 0\'dan başlar)',
      );
    }

    final levels = item['seviye'];
    final levelNames = AgeLevel.values.asNameMap();
    final known = <AgeLevel>{
      if (levels is List<Object?>)
        for (final level in levels) ?levelNames[level],
    };
    if (topic != null) {
      for (final level in known) {
        if (!topic.isAvailableFor(level)) {
          report(
            'seviye',
            'min-seviye',
            "'${level.name}' seviyesi ${topic.id} konusu için erken "
                '(en küçük: ${topic.minLevel.name})',
          );
        }
      }
    }

    final text = item['soru'];
    if (text is String) {
      final words = text.trim().split(_whitespace).length;
      for (final (level, limit) in const [
        (AgeLevel.fidan, fidanMaxWords),
        (AgeLevel.filiz, filizMaxWords),
      ]) {
        if (known.contains(level) && words > limit) {
          report(
            'soru',
            '${level.name}-uzun-soru',
            '${level.name} sorusu en çok $limit sözcük olmalı (şu an $words)',
            severity: Severity.warning,
          );
        }
      }
    }
    if (known.contains(AgeLevel.fidan) &&
        choices is List<Object?> &&
        choices.length == 4) {
      report(
        'siklar',
        'fidan-sik-sayisi',
        'fidan seviyesinde 2–3 şık önerilir (şu an 4)',
        severity: Severity.warning,
      );
    }

    if (choices is List<Object?>) {
      _checkLookalikeChoices(choices, node, file, add);
      _checkRepeatedQuestion(item, choices, node, file, add);
      for (final choice in choices.whereType<String>()) {
        final tokens = normalizeForSearch(choice).split(' ');
        if (tokens.any(
          (t) => t.startsWith('hepsi') || t.startsWith('hicbiri'),
        )) {
          report(
            'siklar',
            'hepsi-hicbiri',
            "'hepsi' / 'hiçbiri' şıkları kullanılmaz: '$choice'",
            severity: Severity.warning,
          );
        }
      }
    }
  }
}

/// Daha önce okunan bir soru: şık kümesi, onay durumu ve yeri.
typedef _SeenQuestion = ({String choices, bool approved, String at});

/// Ekranda aynı görünen metinleri eşitleyen biçim: kenar ve art arda
/// boşluklar ile büyük/küçük harf (Türkçe) farkı yok sayılır. Harfler
/// katlanmaz (`hala` ile `hâlâ` ayrı kalır).
String _comparable(String text) =>
    trLower(text.trim().replaceAll(_whitespace, ' '));

/// `['kaynak', 0, 'eser']` → `kaynak[0].eser`.
String _fieldName(List<Object> path) =>
    SchemaError(path: path, keyword: '', message: '').field;

/// [path] yolundaki değer; yol yoksa null.
Object? _valueAt(Object? value, List<Object> path) {
  var current = value;
  for (final part in path) {
    current = switch ((current, part)) {
      (final Map<String, Object?> map, final String key) => map[key],
      (final List<Object?> list, final int index) => list[index],
      _ => null,
    };
  }
  return current;
}

/// Zorunlu metinlerde boşluktan ibaret değerleri bildirir. [schemaFields],
/// şemanın zaten hata verdiği alanlardır.
void _checkBlankTexts(
  Map<String, Object?> item,
  YamlNode node,
  String file,
  Set<String> schemaFields,
  void Function(Diagnostic) add,
) {
  final choices = item['siklar'];
  final sources = item['kaynak'];
  final paths = <List<Object>>[
    ..._textFields,
    if (item['durum'] == QuestionStatus.approved.contentId) ['onaylayan'],
    if (choices is List<Object?>)
      for (var i = 0; i < choices.length; i++) ['siklar', i],
    if (sources is List<Object?>)
      for (var i = 0; i < sources.length; i++) ['kaynak', i, 'eser'],
  ];
  for (final path in paths) {
    final value = _valueAt(item, path);
    if (value is! String || value.trim().isNotEmpty) continue;
    final field = _fieldName(path);
    if (schemaFields.contains(field)) continue;
    add(
      Diagnostic.at(
        file,
        spanAt(node, path),
        code: 'bos-alan',
        message: "'$field': boş olamaz",
      ),
    );
  }
}

/// Dolu ama künye olmayan hadis ve ayet alanlarını bildirir. Boş değerler
/// [_checkBlankTexts] işidir.
void _checkCitations(
  Map<String, Object?> item,
  YamlNode node,
  String file,
  void Function(Diagnostic) add,
) {
  for (final (paths, pattern, expected) in [
    (_citationNames, _twoLetters, 'en az iki harfli bir ad'),
    (_citationNumbers, _digit, 'rakam içeren bir numara'),
  ]) {
    for (final path in paths) {
      final value = _valueAt(item, path);
      if (value is! String || value.trim().isEmpty) continue;
      if (pattern.hasMatch(value)) continue;
      add(
        Diagnostic.at(
          file,
          spanAt(node, path),
          code: 'kunye-eksik',
          message: "'${_fieldName(path)}': $expected yazılmalı ('$value')",
        ),
      );
    }
  }
}

/// Yalnız boşluk veya harf büyüklüğüyle ayrılan şıkları bildirir. Birebir
/// aynı şıkları şema (`uniqueItems`) bildirir.
void _checkLookalikeChoices(
  List<Object?> choices,
  YamlNode node,
  String file,
  void Function(Diagnostic) add,
) {
  final seen = <String, String>{};
  for (final (index, choice) in choices.indexed) {
    if (choice is! String || choice.trim().isEmpty) continue;
    final first = seen.putIfAbsent(_comparable(choice), () => choice);
    if (first == choice) continue;
    add(
      Diagnostic.at(
        file,
        spanAt(node, ['siklar', index]),
        code: 'yinelenen-oge',
        message:
            "'siklar[$index]': yinelenen öğe '$choice' "
            "('$first' ile aynı görünüyor)",
      ),
    );
  }
}

/// [value] içindeki bütün metin değerleri, kayıt içindeki yollarıyla.
Iterable<(List<Object>, String)> _texts(
  Object? value, [
  List<Object> path = const [],
]) sync* {
  switch (value) {
    case final String text:
      yield (path, text);
    case final Map<String, Object?> map:
      for (final MapEntry(:key, value: child) in map.entries) {
        yield* _texts(child, [...path, key]);
      }
    case final List<Object?> list:
      for (final (index, child) in list.indexed) {
        yield* _texts(child, [...path, index]);
      }
  }
}
