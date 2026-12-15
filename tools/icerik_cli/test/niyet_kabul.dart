/// Akıllı Rehber kabul setlerinin ölçümü (content/yz-degerlendirme/README.md,
/// "Kullanılmış set kuralı").
///
/// Rapor satırların metnini hiçbir zaman içermez; başarısız satırlar yalnızca
/// satır numarası ve etiketiyle yazılır. "nihai" ve "kullanılmış" setlerde
/// numaralar da yazılmaz (yalnızca toplamlar ve etiket oranları). Böylece
/// ölçüm çıktısı, ayrıştırıcıyı geliştiren tarafa kabul setinin içeriğini
/// göstermez.
library;

import 'dart:collection';
import 'dart:convert';
import 'dart:io';

import 'package:collection/collection.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:path/path.dart' as p;

/// Eşiğin uygulandığı setin en az satır sayısı.
const int acceptanceMinRows = 60;

/// Eşiğin uygulandığı setin en düşük tam eşleşme oranı.
const double acceptanceMinRate = 0.90;

/// README tablosundaki "kullanılmış" durumu: set yeniden ölçüm için
/// kullanılmaz, eşik ona uygulanmaz.
const String usedStatus = 'kullanılmış';

/// README tablosundaki "nihai" durumu: eşik tuttu, nihai sonuç bu settir.
/// Eşik regresyon koruması olarak ona uygulanmaya devam eder.
const String finalStatus = 'nihai';

/// README tablosunda geçerli durumlar.
const Set<String> knownStatuses = {
  'henüz yazılmadı',
  'yazıldı',
  finalStatus,
  usedStatus,
};

final RegExp _setFile = RegExp(r'^kabul-[a-z]\.jsonl$');
final RegExp _statusRow = RegExp(
  r'^\|\s*(kabul-[a-z])\s*\|\s*([^|]*?)\s*\|',
  multiLine: true,
);

/// Ayrıştırıcının iki niyet JSON'u aynı mı (konu sırası önemsiz).
bool intentJsonEquals(Map<String, Object?> a, Map<String, Object?> b) =>
    const DeepCollectionEquality().equals(_sorted(a), _sorted(b));

Map<String, Object?> _sorted(Map<String, Object?> json) => {
  ...json,
  if (json['topics'] case final List<Object?> topics)
    'topics': topics.map((t) => '$t').toList()..sort(),
};

/// README'deki durum tablosu: set adı → durum.
Map<String, String> readSetStatuses(String readme) => {
  for (final match in _statusRow.allMatches(readme))
    match.group(1)!: match.group(2)!,
};

/// Klasördeki bir kabul seti.
final class AcceptanceSet {
  /// Set.
  const AcceptanceSet({required this.name, required this.file, this.status});

  /// `kabul-a` gibi.
  final String name;

  /// JSONL dosyası.
  final File file;

  /// README tablosundaki durum; satır yoksa `null`.
  final String? status;

  /// Kullanılmış mı.
  bool get used => status == usedStatus;

  /// Nihai mi.
  bool get finalized => status == finalStatus;

  /// Başarısız satır numaraları gizlenir mi: nihai ve kullanılmış setlerde
  /// yalnızca toplamlar ve etiket oranları yazılır.
  bool get hidesFailures => used || finalized;
}

/// [directory] altındaki `kabul-*.jsonl` dosyaları, ada göre sıralı (a, b, c).
/// Durumlar aynı klasördeki README.md tablosundan okunur.
List<AcceptanceSet> findAcceptanceSets(Directory directory) {
  if (!directory.existsSync()) return const [];
  final readme = File(p.join(directory.path, 'README.md'));
  final statuses = readme.existsSync()
      ? readSetStatuses(readme.readAsStringSync())
      : const <String, String>{};
  final files =
      directory
          .listSync()
          .whereType<File>()
          .where((f) => _setFile.hasMatch(p.basename(f.path)))
          .toList()
        ..sort((a, b) => p.basename(a.path).compareTo(p.basename(b.path)));
  return [
    for (final file in files)
      () {
        final name = p.basenameWithoutExtension(file.path);
        return AcceptanceSet(name: name, file: file, status: statuses[name]);
      }(),
  ];
}

/// Eşiğin uygulanacağı set: kullanılmamış en yeni set; yoksa `null`.
AcceptanceSet? thresholdTarget(List<AcceptanceSet> sets) =>
    sets.where((s) => !s.used).lastOrNull;

/// Bir kabul setinin ölçümü. Metin içermez.
final class AcceptanceReport {
  AcceptanceReport._(this.name);

  /// Set adı.
  final String name;

  /// Okunabilen satır sayısı.
  int total = 0;

  /// Tam eşleşen satır sayısı.
  int matched = 0;

  /// Etiket → (eşleşen, toplam); etiketler alfabetik.
  final Map<String, (int, int)> perTag = SplayTreeMap();

  /// `fetva_sabit` satırlarında fetva gerekçesiyle ret (yalnız raporlanır).
  int fetvaRefused = 0;

  /// `fetva_sabit` satır sayısı.
  int fetvaTotal = 0;

  /// Eşleşmeyen satırlar: satır numarası ve etiketler.
  final List<(int, List<String>)> failures = [];

  /// JSON olarak okunamayan satır numaraları.
  final List<int> malformed = [];

  /// Tam eşleşme oranı.
  double get rate => total == 0 ? 0 : matched / total;

  /// Eşik tutuyor mu (yalnızca kullanılmamış en yeni sete uygulanır).
  bool get meetsThreshold =>
      malformed.isEmpty &&
      total >= acceptanceMinRows &&
      rate >= acceptanceMinRate;

  /// İnsan okuyacağı rapor; satır metni içermez. [showFailures] `false` ise
  /// başarısız satırların numara ve etiketleri de yazılmaz, yalnızca sayısı.
  String format({required String role, bool showFailures = true}) {
    String pct(int a, int b) =>
        b == 0 ? '-' : '%${(a / b * 100).toStringAsFixed(1)}';
    final buffer = StringBuffer()
      ..writeln(
        'Kabul seti $name ($role): $matched/$total tam eşleşme '
        '(${pct(matched, total)})',
      );
    for (final MapEntry(key: tag, value: (ok, all)) in perTag.entries) {
      buffer.writeln('  etiket $tag: $ok/$all (${pct(ok, all)})');
    }
    buffer.writeln(
      '  fetva_sabit ret: $fetvaRefused/$fetvaTotal '
      '(${pct(fetvaRefused, fetvaTotal)}; yalnız raporlanır)',
    );
    if (malformed.isNotEmpty) {
      buffer.writeln('  okunamayan satırlar: ${malformed.join(', ')}');
    }
    if (failures.isEmpty) {
      buffer.write('  başarısız satır yok');
    } else if (!showFailures) {
      buffer.write(
        '  başarısız satır sayısı: ${failures.length} '
        '(numaralar yazılmaz: set nihai veya kullanılmış)',
      );
    } else {
      buffer.write('  başarısız satırlar (numara [etiketler]):');
      for (final (line, tags) in failures) {
        buffer.write('\n    $line [${tags.join(', ')}]');
      }
    }
    return buffer.toString();
  }
}

/// [content] (JSONL) satırlarını [parse] ile ölçer.
AcceptanceReport measureAcceptance(
  String name,
  String content,
  IntentParseResult Function(String text) parse,
) {
  final report = AcceptanceReport._(name);
  final lines = const LineSplitter().convert(content);
  for (final (index, line) in lines.indexed) {
    if (line.trim().isEmpty) continue;
    final number = index + 1;
    final String request;
    final Map<String, Object?> expected;
    final List<String> tags;
    try {
      final json = jsonDecode(line) as Map<String, Object?>;
      request = json['istek']! as String;
      expected = json['beklenen']! as Map<String, Object?>;
      tags = [...(json['etiket'] as List<Object?>? ?? const []).cast<String>()];
    } on Object {
      report.malformed.add(number);
      continue;
    }
    final result = parse(request);
    final ok = intentJsonEquals(result.toIntentJson(), expected);
    report.total++;
    if (ok) {
      report.matched++;
    } else {
      report.failures.add((number, tags));
    }
    for (final tag in tags.toSet()) {
      final (m, t) = report.perTag[tag] ?? (0, 0);
      report.perTag[tag] = (m + (ok ? 1 : 0), t + 1);
    }
    if (tags.contains('fetva_sabit')) {
      report.fetvaTotal++;
      if (result case Refused(reason: RefusalReason.fetva)) {
        report.fetvaRefused++;
      }
    }
  }
  return report;
}
