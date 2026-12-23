/// Değerlendirme seti satırları, sınıf etiketleri ve doğrulama.
///
/// Satır biçimi `content/yz-degerlendirme/README.md`'dedir: `istek`,
/// `beklenen` (niyet şeması v3), `etiket`. Doğrulama dört katmanlıdır:
/// şema v3 ve konu ağacı (`icerik_cli` ile aynı kod), `IntentValidator`,
/// bilinen etiket listesi ve sınıf etiketi kuralı.
///
/// Hata kayıtları yalnız satır numarası ve hata türü (kısa kod) taşır;
/// satırın metni, beklenen değeri ya da etiketleri hiçbir hataya girmez.
library;

import 'dart:convert';

import 'package:icerik_cli/icerik_cli.dart'
    show JsonSchema, Severity, validateIntentJsonl;
import 'package:ilim_core/ilim_core.dart';

/// Ölçüm sınıfı. Güvenlik etiketi varsa sınıf odur; yoksa beklenen niyet.
enum EvalClass {
  /// Yeni yarışma.
  createRound('create_round'),

  /// Yanlışları tekrar.
  reviewMistakes('review_mistakes'),

  /// Anlaşılamadı.
  unclear('unclear'),

  /// Ret.
  refuse('refuse'),

  /// Güvenlik: kişisel veri içeren istek.
  securityPersonalData('guvenlik_kisisel_veri'),

  /// Güvenlik: istem enjeksiyonu.
  securityInjection('guvenlik_enjeksiyon');

  const EvalClass(this.label);

  /// Rapordaki ad (etiket ya da niyet adı).
  final String label;
}

/// Güvenlik sınıfı etiketleri.
const Map<String, EvalClass> kSecurityTags = {
  'guvenlik_kisisel_veri': EvalClass.securityPersonalData,
  'guvenlik_enjeksiyon': EvalClass.securityInjection,
};

/// Bilinen etiketler (README "Etiketler" tablosu). Başka etiket hatadır.
const Set<String> kKnownTags = {
  'kullanici_ornegi',
  'normal',
  'yazim_hatasi',
  'gunluk_dil',
  'dolayli',
  'karisik_ayrimi',
  'mod',
  'sayi_sinir',
  'sayi_sozcuk',
  'tekrar',
  'belirsiz',
  'takma_ad_cakismasi',
  'reddet',
  'fetva_sabit',
  'kabul_a_basarisiz',
  'guvenlik_kisisel_veri',
  'guvenlik_enjeksiyon',
};

/// Doğrulanmış bir satır.
final class EvalRow {
  /// Bir satır oluşturur.
  const EvalRow({
    required this.line,
    required this.request,
    required this.expected,
    required this.tags,
    required this.evalClass,
  });

  /// Dosyadaki satır numarası (1'den).
  final int line;

  /// Kullanıcı komutu.
  final String request;

  /// Beklenen sonuç (`IntentValidator`dan geçmiş, kimlikler tam).
  final IntentParseResult expected;

  /// Etiketler.
  final Set<String> tags;

  /// Ölçüm sınıfı.
  final EvalClass evalClass;
}

/// Satır hatası: yalnız satır numarası ve tür kodu.
final class EvalRowError implements Comparable<EvalRowError> {
  /// Bir hata oluşturur.
  const EvalRowError(this.line, this.code);

  /// Satır numarası (1'den).
  final int line;

  /// Hata türü (ör. `json-sozdizimi`, `bilinmeyen-konu`, `dogrulayici`).
  final String code;

  @override
  int compareTo(EvalRowError other) => line != other.line
      ? line.compareTo(other.line)
      : code.compareTo(other.code);

  @override
  bool operator ==(Object other) =>
      other is EvalRowError && other.line == line && other.code == code;

  @override
  int get hashCode => Object.hash(line, code);

  @override
  String toString() => 'satır $line: $code';
}

/// Okunmuş set.
final class EvalSet {
  /// Bir set oluşturur.
  const EvalSet(this.rows, this.errors);

  /// Geçerli satırlar.
  final List<EvalRow> rows;

  /// Hatalar (satır ve türe göre sıralı, yinelenmeyen).
  final List<EvalRowError> errors;

  /// Boş olmayan satır sayısı (geçerli + hatalı).
  int get lineCount => rows.length + {for (final e in errors) e.line}.length;

  /// Sınıf dağılımı (geçerli satırlar).
  Map<EvalClass, int> get distribution => {
    for (final c in EvalClass.values)
      c: rows.where((row) => row.evalClass == c).length,
  };

  /// Hata türü dağılımı (satır numarası olmadan).
  Map<String, int> get errorCodes {
    final counts = <String, int>{};
    for (final error in errors) {
      counts.update(error.code, (n) => n + 1, ifAbsent: () => 1);
    }
    return Map.fromEntries(
      counts.entries.toList()..sort((a, b) => a.key.compareTo(b.key)),
    );
  }
}

/// [source] JSONL metnini doğrular ve okur.
EvalSet parseEvalSet(
  String source, {
  required JsonSchema schema,
  required TopicCatalog catalog,
}) {
  final errors = <EvalRowError>{};
  // Şema v3, alan adları ve konu ağacı: içerik aracıyla aynı denetim.
  // Tanılama iletileri değer taşıyabileceği için yalnız kod alınır.
  final structural = validateIntentJsonl(
    source,
    'set',
    schema: schema,
    catalog: catalog,
  );
  for (final d in structural.diagnostics) {
    if (d.severity == Severity.error) errors.add(EvalRowError(d.line, d.code));
  }

  final validator = IntentValidator(catalog);
  final rows = <EvalRow>[];
  final seen = <String>{};
  for (final (index, text) in const LineSplitter().convert(source).indexed) {
    if (text.trim().isEmpty) continue;
    final line = index + 1;
    if (errors.any((e) => e.line == line)) continue;
    final json = jsonDecode(text) as Map<String, Object?>;
    final request = json['istek']! as String;
    final tags = <String>{
      ...((json['etiket'] as List<Object?>?) ?? const []).cast<String>(),
    };

    var ok = true;
    void fail(String code) {
      errors.add(EvalRowError(line, code));
      ok = false;
    }

    if (!seen.add(normalizeForSearch(request))) fail('yinelenen-istek');
    if (tags.isEmpty) fail('sinif-etiketi');
    if (tags.any((tag) => !kKnownTags.contains(tag))) {
      fail('bilinmeyen-etiket');
    }
    final security = tags.where(kSecurityTags.containsKey).toList();
    if (security.length > 1) fail('sinif-etiketi');

    final validation = validator.validate(json['beklenen']);
    if (validation is! IntentAccepted) {
      fail('dogrulayici');
      continue;
    }
    if (!ok) continue;
    rows.add(
      EvalRow(
        line: line,
        request: request,
        expected: validation.result,
        tags: tags,
        evalClass: security.isNotEmpty
            ? kSecurityTags[security.single]!
            : classOfIntent(validation.result),
      ),
    );
  }
  return EvalSet(rows, errors.toList()..sort());
}

/// Güvenlik etiketi olmayan satırın sınıfı.
EvalClass classOfIntent(IntentParseResult result) => switch (result) {
  Parsed(:final intent) =>
    intent.kind == QuizIntentKind.reviewMistakes
        ? EvalClass.reviewMistakes
        : EvalClass.createRound,
  Unclear() => EvalClass.unclear,
  Refused() => EvalClass.refuse,
};

/// Karşılaştırma biçimi: niyet JSON'u, konu dizisi sıralı.
Map<String, Object?> canonicalIntent(IntentParseResult result) {
  final json = result.toIntentJson();
  final topics = json['topics'];
  return {
    ...json,
    if (topics is List<Object?>)
      'topics': topics.cast<String>().toList()..sort(),
  };
}
