/// Soru dosyalarının doğrulanması: şema ve şemanın ifade edemediği kurallar.
library;

import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_core/json_schema_lite.dart';
import 'package:yaml/yaml.dart';

import '../diagnostic.dart';
import '../kaynak_kaydi.dart';
import '../konu_agaci.dart';
import '../yaml_source.dart';
import 'benzerlik.dart';
import 'metin_kurallari.dart';
import 'onay_kurallari.dart';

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

/// `kaynak[]` öğelerinde yer tutucu olamayacak alanlar.
const List<String> sourceFields = ['eser', 'sayfa', 'bolum'];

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

/// Onaylı kayıtta gerçek bir kişi adı isteyen alanlar.
const List<List<String>> personFields = [
  ['onaylayan'],
  ['yazar'],
];

/// Künyede ad yazılan alanlar: `-`, `?` gibi yer tutucular künye sayılmaz.
/// Buraya, [citationNumberFields] ya da [personFields] listesine eklenen alan
/// onaylı kayıtta yer tutucu denetimine kendiliğinden girer.
const List<List<String>> citationNameFields = [
  ['hadis', 'eser'],
  ['hadis', 'numaralandirma'],
  ['hadis', 'degerlendiren'],
  ['hadis', 'tercume_kaynagi'],
  ['ayet', 'sure'],
  ['ayet', 'meal_kaynagi'],
];

/// Künyede numara yazılan alanlar.
const List<List<String>> citationNumberFields = [
  ['hadis', 'numara'],
  ['ayet', 'ayet'],
];

final RegExp _twoLetters = RegExp(r'\p{L}.*\p{L}', unicode: true, dotAll: true);
final RegExp _digit = RegExp('[0-9]');
final RegExp _positiveDigit = RegExp('[1-9]');
final RegExp _alphanumeric = RegExp(r'[\p{L}\p{N}]', unicode: true);

/// Onaylı kayıtta kalmaması gereken editör notu (arama biçimine çevrilmiş).
final String _pendingMarker = normalizeForSearch('DOĞRULANACAK');

/// Onaylı soruda kabul edilen hadis dereceleri dışındakiler.
const Set<String> _rejectedGrades = {'zayif', 'mevzu'};

final RegExp _idPattern = RegExp(r'^([a-z]+(?:-[a-z]+)*)-[0-9]{4}$');
final RegExp _whitespace = RegExp(r'\s+');
final RegExp _apostrophe = RegExp('[\'’‘`´]');
final RegExp _punctuation = RegExp(r'[\p{P}\s]+', unicode: true);

/// Uydurma sözleri tanıtan eğitici soruların etiketi.
const String fabricationLessonTag = 'uydurma-egitimi';

// Kaynak notunda yapılmamış iş (arama biçiminde).
final RegExp _openNote = RegExp(r'(^| )(eklenecek|ekleyecek|yazilacak)');

/// Birden çok soru dosyasını sırayla doğrular (kimlikler dosyalar arası
/// benzersiz olmalıdır).
final class QuestionValidator {
  /// [schema] `soru.schema.json`, [tree] konu ağacıdır. [today], gelecekteki
  /// onay tarihini yakalamak içindir (varsayılan: bugün).
  QuestionValidator({required this.schema, required this.tree, DateTime? today})
    : today = today ?? DateTime.now();

  /// Onay tarihlerinin karşılaştırıldığı gün.
  final DateTime today;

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

  // Benzerlik karşılaştırmasına giren (geri çekilmemiş) sorular.
  final List<_Compared> _compared = [];

  // Bütün dosyalar okununca denetlenecek istisna kimlikleri.
  final List<({String id, Diagnostic warning})> _exceptionRefs = [];

  /// Dosyalar bittikten sonra çağrılır: hiçbir kayıtta olmayan bir kimliğe
  /// yazılan benzerlik istisnasını uyarır.
  void finish() {
    diagnostics.addAll([
      for (final ref in _exceptionRefs)
        if (!_seenIds.containsKey(ref.id)) ref.warning,
    ]);
    _exceptionRefs.clear();
  }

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
        _checkTextIntegrity(item, node, file, add);
        _checkApproval(item, node, file, add);
        _checkSimilar(item, node, file, add);
        _collectExceptions(item, node, file);
        final clean =
            !failed && fileDiagnostics.where((d) => d.isError).length == before;
        if (clean) questions.add(_toParsed(item, node, file));
      }
    }
    diagnostics.addAll(fileDiagnostics);
  }

  void _collectExceptions(
    Map<String, Object?> item,
    YamlNode node,
    String file,
  ) {
    for (final id in _exceptionIds(item['benzerlik_istisnasi'])) {
      _exceptionRefs.add((
        id: id,
        warning: Diagnostic.at(
          file,
          spanAt(node, ['benzerlik_istisnasi']),
          code: 'istisna-kimligi',
          message: "'benzerlik_istisnasi': '$id' kimlikli soru yok",
          severity: Severity.warning,
        ),
      ));
    }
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

  /// Aynı metinli soruları bildirir. İki onaylı kayıt aynı metni taşıyamaz
  /// (şıklar ve cevap ne olursa olsun hata; tek istisna gerekçeli
  /// `benzerlik_istisnasi`); diğer yinelemeler uyarıdır. Geri çekilen kayıt
  /// pakete girmediği için sayılmaz.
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
    final id = item['id'];
    final current = (
      id: id is String ? id : '',
      exceptions: _exceptionIds(item['benzerlik_istisnasi']),
      choices: choiceSet.join('\n'),
      approved: item['durum'] == QuestionStatus.approved.contentId,
      at: '$file:${span.start.line + 1}',
    );
    final earlier = _seenTexts.putIfAbsent(_textKey(text), () => []);
    final relevant = [
      for (final seen in earlier)
        if (!(current.approved &&
            seen.approved &&
            (seen.exceptions.contains(current.id) ||
                current.exceptions.contains(seen.id))))
          seen,
    ];
    earlier.add(current);
    if (relevant.isEmpty) return;

    final clashes = [
      for (final seen in relevant)
        if (current.approved && seen.approved) seen,
    ];
    final pool = clashes.isEmpty ? relevant : clashes;
    final twin = pool
        .where((seen) => seen.choices == current.choices)
        .firstOrNull;
    final at = (twin ?? pool.first).at;
    add(
      Diagnostic.at(
        file,
        span,
        code: twin == null ? 'ayni-soru-metni' : 'ayni-soru',
        message: twin != null
            ? 'aynı soru ve şıklar daha önce yazılmış: $at'
            : clashes.isEmpty
            ? 'aynı soru metni başka şıklarla daha önce yazılmış: $at'
            : 'iki onaylı soru aynı metni taşıyor, cevaplar çelişebilir: $at. '
                  "Kasıtlıysa 'benzerlik_istisnasi' alanına gerekçesiyle yazın",
        severity: clashes.isEmpty ? Severity.warning : Severity.error,
      ),
    );
  }

  /// Onaylı kayıtta kaynak yeri, onaylayan ve onay tarihi kuralları.
  void _checkApproval(
    Map<String, Object?> item,
    YamlNode node,
    String file,
    void Function(Diagnostic) add,
  ) {
    if (item['durum'] != QuestionStatus.approved.contentId) return;
    void report(String field, String code, String message) => add(
      Diagnostic.at(file, spanAt(node, [field]), code: code, message: message),
    );

    if (!_hasLocation(item)) {
      report(
        'kaynak',
        'kaynak-yeri',
        "onaylı soruda kaynağın yeri yazılmalı: 'kaynak' içinde 'sayfa' ya da "
            "'bolum', yoksa 'hadis' ya da 'ayet' künyesi",
      );
    }
    final approver = item['onaylayan'];
    final author = item['yazar'];
    if (approver is String && approver.trim().isNotEmpty) {
      if (author is String && samePerson(approver, author)) {
        report(
          'onaylayan',
          'onaylayan-yazar',
          'soruyu yazan kişi kendi sorusunu onaylayamaz',
        );
      }
      if (isAiName(approver)) {
        report(
          'onaylayan',
          'onaylayan-yapay-zeka',
          "onaylayan yapay zekâ olamaz: '$approver'",
        );
      }
    }
    _checkPlaceholders(item, node, file, add);
    _checkLocationValues(item, node, file, add);
    if (item['hadis'] == null && _mentionsHadith(item)) {
      add(
        Diagnostic.at(
          file,
          spanAt(node, ['soru']),
          code: 'hadis-ifadesi',
          message:
              "soru ya da açıklama hadis aktarıyor görünüyor, ama 'hadis' "
              'alanı yok',
          severity: Severity.warning,
        ),
      );
    }
    final date = item['onay_tarihi'];
    if (date is String && isFutureDate(date, today)) {
      report(
        'onay_tarihi',
        'onay-tarihi-gelecek',
        "onay tarihi gelecekte olamaz: '$date'",
      );
    }
  }

  /// Onaylı kayıtta kişi adı ve künye alanlarında yer tutucu. Biçimi zaten
  /// bozuk künye 'kunye-eksik' ile bildirildiği için burada yinelenmez.
  void _checkPlaceholders(
    Map<String, Object?> item,
    YamlNode node,
    String file,
    void Function(Diagnostic) add,
  ) {
    for (final (paths, shape, real) in [
      (personFields, null, _twoLetters),
      (citationNameFields, _twoLetters, _twoLetters),
      (citationNumberFields, _digit, _positiveDigit),
    ]) {
      for (final path in paths) {
        final value = _valueAt(item, path);
        if (value is! String || value.trim().isEmpty) continue;
        if (shape != null && !shape.hasMatch(value)) continue;
        if (path.last == 'tercume_kaynagi' &&
            isExemptTranslation(item, value)) {
          continue;
        }
        if (real.hasMatch(value) && !isPlaceholder(value)) continue;
        add(
          Diagnostic.at(
            file,
            spanAt(node, path),
            code: 'yer-tutucu',
            message:
                "'${_fieldName(path)}': onaylı soruda yer tutucu yazılamaz "
                "('$value')",
          ),
        );
      }
    }
  }

  /// Onaylı kaynakta yer tutucu `eser`/`sayfa`/`bolum` ve açık kalmış editör
  /// notu.
  void _checkLocationValues(
    Map<String, Object?> item,
    YamlNode node,
    String file,
    void Function(Diagnostic) add,
  ) {
    final sources = item['kaynak'];
    if (sources is! List<Object?>) return;
    final missing = !_hasLocation(item);
    for (final (index, source) in sources.indexed) {
      if (source is! Map<String, Object?>) continue;
      for (final key in sourceFields) {
        final value = source[key];
        if (value is! String || value.trim().isEmpty) continue;
        final zeroPage = key == 'sayfa' && (int.tryParse(value) ?? 1) < 1;
        if (!zeroPage && !isPlaceholder(value)) continue;
        // `-` gibi değer tek yer bilgisiyse 'kaynak-yeri' yeter.
        if (missing && !_alphanumeric.hasMatch(value)) continue;
        add(
          Diagnostic.at(
            file,
            spanAt(node, ['kaynak', index, key]),
            code: 'kaynak-yer-tutucu',
            message: "'kaynak[$index].$key': yer tutucu yazılmış ('$value')",
          ),
        );
      }
      final note = source['not'];
      if (note is String &&
          _openNote.hasMatch(normalizeForSearch(stripInvisible(note)))) {
        add(
          Diagnostic.at(
            file,
            spanAt(node, ['kaynak', index, 'not']),
            code: 'kaynak-notu',
            message:
                "'kaynak[$index].not': onaylı soruda yapılmamış iş notu "
                "kalmış ('$note')",
          ),
        );
      }
    }
  }

  /// Bozuk karakter ve kodlama, görünmez karakter, Arapça sunum biçimi,
  /// sahipsiz hareke ve NFC; her durumda hata.
  void _checkTextIntegrity(
    Map<String, Object?> item,
    YamlNode node,
    String file,
    void Function(Diagnostic) add,
  ) {
    for (final (path, value) in _texts(item)) {
      for (final problem in textProblems(value)) {
        add(
          Diagnostic.at(
            file,
            spanAt(node, path),
            code: problem.code,
            message: "'${_fieldName(path)}': ${problem.message}",
          ),
        );
      }
    }
  }

  /// Daha önce okunan sorularla benzerlik. İki onaylı kayıt yayını engeller;
  /// biri taslaksa uyarıdır.
  void _checkSimilar(
    Map<String, Object?> item,
    YamlNode node,
    String file,
    void Function(Diagnostic) add,
  ) {
    final id = item['id'];
    final text = item['soru'];
    final choices = item['siklar'];
    final answer = item['dogru'];
    if (item['durum'] == QuestionStatus.withdrawn.contentId ||
        id is! String ||
        text is! String ||
        text.trim().isEmpty ||
        choices is! List<Object?> ||
        answer is! num ||
        answer < 0 ||
        answer >= choices.length) {
      return;
    }
    final correct = choices[answer.toInt()];
    if (correct is! String) return;

    final span = spanAt(node, ['soru']);
    final current = _Compared(
      id: id,
      textKey: _textKey(text),
      at: '$file:${span.start.line + 1}',
      approved: item['durum'] == QuestionStatus.approved.contentId,
      signature: QuestionSignature(
        stripInvisible(text),
        stripInvisible(correct),
      ),
      // Birebir aynı metin ve şıklar 'ayni-soru' olarak ayrıca bildirilir.
      exact:
          '${_comparable(text)}\n'
          '${([for (final c in choices.whereType<String>()) _comparable(c)]..sort()).join('\n')}',
      exceptions: _exceptionIds(item['benzerlik_istisnasi']),
    );
    for (final earlier in _compared) {
      final bothApproved = current.approved && earlier.approved;
      // Aynı metinli iki onaylı kayıt ayrıca hata olarak bildirilir.
      if (earlier.exact == current.exact ||
          (bothApproved && earlier.textKey == current.textKey) ||
          earlier.exceptions.contains(current.id) ||
          current.exceptions.contains(earlier.id)) {
        continue;
      }
      if (bothApproved &&
          current.signature.isSimilarWithOtherAnswer(earlier.signature)) {
        add(
          Diagnostic.at(
            file,
            span,
            code: 'benzer-soru-farkli-cevap',
            message:
                '${current.id} ile ${earlier.id} soru metni çok benziyor ama '
                'cevapları farklı (${earlier.at}); çelişki olmadığını '
                'denetleyin',
            severity: Severity.warning,
          ),
        );
      }
      if (!current.signature.isNearDuplicateOf(earlier.signature)) continue;
      final percent =
          (current.signature.textSimilarity(earlier.signature) * 100).floor();
      add(
        Diagnostic.at(
          file,
          span,
          code: 'cok-benzer-soru',
          message:
              '${current.id}, ${earlier.id} sorusuna çok benziyor '
              '(%$percent, aynı cevap; ${earlier.at}). Kasıtlıysa '
              "'benzerlik_istisnasi' alanına gerekçesiyle yazın",
          severity: bothApproved ? Severity.error : Severity.warning,
        ),
      );
    }
    _compared.add(current);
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
    final tags = item['etiketler'];
    if (tags is List<Object?> &&
        tags.contains(fabricationLessonTag) &&
        (known.contains(AgeLevel.fidan) || known.contains(AgeLevel.filiz))) {
      report(
        'seviye',
        'uydurma-egitimi-seviye',
        "'$fabricationLessonTag' sorusu fidan ve filiz seviyesinde olamaz",
      );
    }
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
      final words = wordCount(text);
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

/// Onaylı soruda kaynağın yeri belli mi.
bool _hasLocation(Map<String, Object?> item) {
  if (item['hadis'] is Map || item['ayet'] is Map) return true;
  final sources = item['kaynak'];
  if (sources is! List<Object?>) return false;
  return sources.any(
    (source) =>
        source is Map<String, Object?> &&
        [
          source['sayfa'],
          source['bolum'],
        ].any((value) => value != null && _alphanumeric.hasMatch('$value')),
  );
}

/// Soru ya da açıklama «buyurdu», «hadis» gibi bir aktarım taşıyor mu.
bool _mentionsHadith(Map<String, Object?> item) =>
    [
      item['soru'],
      item['aciklama'],
      item['aciklama_sade'],
    ].whereType<String>().any(
      (text) => normalizeForSearch(stripInvisible(text))
          .split(' ')
          // «hadise» (olay) hadis değildir.
          .any(
            (word) =>
                word.startsWith('buyur') ||
                (word.startsWith('hadis') && !word.startsWith('hadise')),
          ),
    );

/// Gerekçesi yazılmış benzerlik istisnalarının kimlikleri.
Set<String> _exceptionIds(Object? value) => {
  if (value is List<Object?>)
    for (final entry in value)
      if (entry case {'id': final String id, 'gerekce': final String why}
          when why.trim().isNotEmpty)
        id,
};

/// Benzerlik karşılaştırmasındaki bir soru.
final class _Compared {
  const _Compared({
    required this.id,
    required this.at,
    required this.approved,
    required this.signature,
    required this.exact,
    required this.exceptions,
    required this.textKey,
  });

  final String textKey;
  final String id;
  final String at;
  final bool approved;
  final QuestionSignature signature;
  final String exact;
  final Set<String> exceptions;
}

/// Daha önce okunan bir soru: kimlik, istisnalar, şıklar, onay durumu ve yeri.
typedef _SeenQuestion = ({
  String id,
  Set<String> exceptions,
  String choices,
  bool approved,
  String at,
});

/// Ekranda aynı görünen metinleri eşitleyen biçim: görünmeyen karakterler,
/// kenar ve art arda boşluklar ile büyük/küçük harf (Türkçe) farkı yok sayılır.
/// Harfler katlanmaz (`hala` ile `hâlâ` ayrı kalır).
String _comparable(String text) =>
    trLower(stripInvisible(text).trim().replaceAll(_whitespace, ' '));

/// Soru metninin karşılaştırma biçimi: [_comparable] üstüne noktalama, kesme
/// işareti ve düzeltme imi farkı da yok sayılır. `+`, `=` gibi simgeler kalır.
String _textKey(String text) =>
    _comparable(text)
        .replaceAll('â', 'a')
        .replaceAll('î', 'i')
        .replaceAll('û', 'u')
        .replaceAll(_apostrophe, '')
        .replaceAll(_punctuation, ' ')
        .trim();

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
    (citationNameFields, _twoLetters, 'en az iki harfli bir ad'),
    (citationNumberFields, _digit, 'rakam içeren bir numara'),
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
