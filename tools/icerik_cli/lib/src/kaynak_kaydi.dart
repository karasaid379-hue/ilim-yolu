/// Kaynak kaydı: `content/kaynaklar.yaml` (ADR 0028).
library;

import 'package:ilim_core/ilim_core.dart';

import 'diagnostic.dart';
import 'validate/metin_kurallari.dart';
import 'validate/soru_kurallari.dart';
import 'yaml_source.dart';

/// Doğrulanmamış bilgiyi işaretleyen sözcük.
const String pendingValue = 'DOĞRULANACAK';

const Set<String> _required = {
  'eser',
  'yayinevi',
  'baski_ceviri',
  'lisans',
  'atif',
};
const Set<String> _optional = {'diger_adlar', 'not'};

/// Kayıttaki bir eser.
final class SourceEntry {
  /// Bir kayıt oluşturur.
  const SourceEntry({
    required this.title,
    required this.publisher,
    required this.edition,
    required this.license,
    required this.attribution,
    this.aliases = const [],
  });

  /// Eser adı.
  final String title;

  /// Yayınevi.
  final String publisher;

  /// Baskı ya da çeviri.
  final String edition;

  /// Lisans ya da kullanım koşulu.
  final String license;

  /// Atıf metni.
  final String attribution;

  /// Soru kayıtlarında geçen öteki yazımlar.
  final List<String> aliases;

  /// Henüz doğrulanmamış alanların YAML adları.
  List<String> get pendingFields => [
    for (final (name, value) in [
      ('yayinevi', publisher),
      ('baski_ceviri', edition),
      ('lisans', license),
      ('atif', attribution),
    ])
      if (_value(value) == null) name,
  ];

  /// Pakete yazılacak künye; doğrulanmamış alan null olur.
  PackSourceCredit get credit => PackSourceCredit(
    title: title,
    publisher: _value(publisher),
    edition: _value(edition),
    license: _value(license),
    attribution: _value(attribution),
  );

  static String? _value(String value) {
    final text = value.trim();
    final pending = normalizeForSearch(text)
        .contains(normalizeForSearch(pendingValue));
    return pending || isPlaceholder(text) ? null : text;
  }
}

/// Okunan kaynak kaydı.
final class SourceRegistry {
  /// [entries] ile bir kayıt oluşturur.
  SourceRegistry([this.entries = const []])
    : _byName = {
        for (final entry in entries)
          for (final name in [entry.title, ...entry.aliases])
            name.trim(): entry,
      };

  /// Eserler.
  final List<SourceEntry> entries;

  final Map<String, SourceEntry> _byName;

  /// [name] adıyla (ya da öteki yazımıyla) kayıtlı eser.
  SourceEntry? find(String name) => _byName[name.trim()];

  /// [questions] içinde kullanılan eserlerin künyeleri, ada göre sıralı.
  /// Kayıtsız eser yalnız adıyla yazılır.
  List<PackSourceCredit> creditsFor(Iterable<ParsedQuestion> questions) {
    final credits = <String, PackSourceCredit>{};
    for (final question in questions) {
      for (final name in usedWorks(question)) {
        final credit = find(name)?.credit ?? PackSourceCredit(title: name);
        credits[credit.title] = credit;
      }
    }
    return [for (final key in credits.keys.toList()..sort()) credits[key]!];
  }
}

// Uydurma eğitimi sorusunda «Yok (…)» yazılan tercüme kaynağı bir eser
// değildir; kayıt açtırılmaz. Gerçek bir eser adı yazıldıysa muafiyet yoktur.
/// [title] bir eser adı değil, uydurma eğitimi sorusunun muaf «Yok (…)»
/// yazısı mı.
bool isExemptTranslation(Map<String, Object?> data, String title) =>
    switch ((data['etiketler'], data['hadis'])) {
      (final List<Object?> tags, {'derece': 'mevzu' || 'zayif'})
          when tags.contains(fabricationLessonTag) =>
        normalizeForSearch(title).split(' ').first == 'yok',
      _ => false,
    };

/// Bir sorunun metin aldığı eserler: kaynaklar, hadis tercümesi ve ayet meali.
List<String> usedWorks(ParsedQuestion question) {
  final data = question.data;
  return [
    for (final source in data['kaynak'] as List<Object?>? ?? const [])
      if (source case {'eser': final String title}) title.trim(),
    if (data['hadis'] case {'tercume_kaynagi': final String title}
        when !isExemptTranslation(data, title))
      title.trim(),
    if (data['ayet'] case {'meal_kaynagi': final String title}) title.trim(),
  ];
}

/// [source] metnini okur.
({SourceRegistry registry, List<Diagnostic> diagnostics}) parseSourceRegistry(
  String source,
  String file,
) {
  final diagnostics = <Diagnostic>[];
  void report(String message) => diagnostics.add(
    Diagnostic(
      file: file,
      severity: Severity.error,
      code: 'kaynak-kaydi',
      message: message,
    ),
  );

  final parsed = parseYaml(source, file);
  if (parsed.error case final error?) {
    return (registry: SourceRegistry(), diagnostics: [error]);
  }
  final plain = yamlToPlain(parsed.node!);
  if (plain case {'surum': 1, 'kaynaklar': final List<Object?> items}) {
    final entries = <SourceEntry>[];
    final names = <String>{};
    for (final (index, item) in items.indexed) {
      final where = 'kaynaklar[$index]';
      if (item is! Map<String, Object?>) {
        report('$where: nesne olmalı');
        continue;
      }
      final missing = _required.where((key) => item[key] is! String);
      final unknown = item.keys.where(
        (key) => !_required.contains(key) && !_optional.contains(key),
      );
      final aliases = item['diger_adlar'] ?? const <Object?>[];
      if (missing.isNotEmpty ||
          unknown.isNotEmpty ||
          aliases is! List<Object?> ||
          aliases.any((alias) => alias is! String)) {
        report(
          '$where: alanlar hatalı (zorunlu metin: ${_required.join(', ')}; '
          'isteğe bağlı: ${_optional.join(', ')})',
        );
        continue;
      }
      for (final MapEntry(:key, :value) in item.entries) {
        for (final text in value is List<Object?> ? value : [value]) {
          if (text is! String) continue;
          for (final problem in textProblems(text)) {
            diagnostics.add(
              Diagnostic(
                file: file,
                severity: Severity.error,
                code: problem.code,
                message: "'$where.$key': ${problem.message}",
              ),
            );
          }
        }
      }
      final entry = SourceEntry(
        title: (item['eser']! as String).trim(),
        publisher: item['yayinevi']! as String,
        edition: item['baski_ceviri']! as String,
        license: item['lisans']! as String,
        attribution: item['atif']! as String,
        aliases: aliases.cast<String>(),
      );
      if (entry.title.isEmpty) {
        report('$where: eser boş olamaz');
        continue;
      }
      for (final name in [entry.title, ...entry.aliases]) {
        if (!names.add(name.trim())) report("'$name' iki kez kayıtlı");
      }
      entries.add(entry);
    }
    return (registry: SourceRegistry(entries), diagnostics: diagnostics);
  }
  report("kök 'surum: 1' ve 'kaynaklar' listesi taşımalı");
  return (registry: SourceRegistry(), diagnostics: diagnostics);
}

/// Onaylı soruların kullandığı her eserin kayıtlı ve doğrulanmış olduğunu,
/// soruda yazılan yayınevi ve baskının kayıtla çelişmediğini denetler. Taslak ve
/// inceleme kayıtları etkilenmez.
List<Diagnostic> checkApprovedSources(
  Iterable<ParsedQuestion> questions,
  SourceRegistry registry,
) {
  final diagnostics = <Diagnostic>[];
  for (final question in questions) {
    if (question.status != QuestionStatus.approved) continue;
    void report(String code, String message) => diagnostics.add(
      Diagnostic(
        file: question.file,
        line: question.line,
        severity: Severity.error,
        code: code,
        message: '${question.id}: $message',
      ),
    );
    for (final name in {...usedWorks(question)}) {
      final entry = registry.find(name);
      if (entry == null) {
        report(
          'kaynak-kayitsiz',
          "'$name' kaynak kaydında (content/kaynaklar.yaml) yok",
        );
      } else if (entry.pendingFields.isNotEmpty) {
        report(
          'kaynak-dogrulanmamis',
          "'$name' kaynağının doğrulanmamış alanları var: "
              '${entry.pendingFields.join(', ')}',
        );
      }
    }
    for (final source
        in question.data['kaynak'] as List<Object?>? ?? const []) {
      if (source is! Map<String, Object?>) continue;
      final entry = registry.find('${source['eser']}');
      if (entry == null) continue;
      for (final (field, registered) in [
        ('yayinevi', entry.credit.publisher),
        ('baski', entry.credit.edition),
      ]) {
        final written = source[field];
        // Doğrulanmamış kayıt alanı yukarıda bildirildi.
        if (written is! String || registered == null) continue;
        if (_compact(written) == _compact(registered)) continue;
        report(
          'kunye-celiskisi',
          "'${entry.title}' için yazılan $field ('$written') kaynak "
              "kaydındaki değerle ('$registered') çelişiyor",
        );
      }
    }
  }
  return diagnostics;
}

String _compact(String value) => normalizeForSearch(value).replaceAll(' ', '');
