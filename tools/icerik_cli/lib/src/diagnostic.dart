/// Doğrulama bulguları.
library;

import 'package:source_span/source_span.dart';

/// Bulgunun ağırlığı.
enum Severity {
  /// Paketlemeyi durdurur.
  error('HATA'),

  /// Bilgilendirir.
  warning('UYARI');

  const Severity(this.label);

  /// Çıktıdaki ad.
  final String label;
}

/// `dosya:satır:sütun: HATA|UYARI [kod] mesaj` biçiminde tek bulgu.
final class Diagnostic implements Comparable<Diagnostic> {
  /// Bir bulgu oluşturur. [line] ve [column] 1'den başlar.
  const Diagnostic({
    required this.file,
    required this.severity,
    required this.code,
    required this.message,
    this.line = 1,
    this.column = 1,
  });

  /// [span] konumundaki bir hata.
  Diagnostic.at(
    this.file,
    SourceSpan? span, {
    required this.code,
    required this.message,
    this.severity = Severity.error,
  }) : line = (span?.start.line ?? 0) + 1,
       column = (span?.start.column ?? 0) + 1;

  /// Depo köküne göre dosya yolu.
  final String file;

  /// Satır.
  final int line;

  /// Sütun.
  final int column;

  /// Ağırlık.
  final Severity severity;

  /// Kararlı hata kodu.
  final String code;

  /// Türkçe açıklama.
  final String message;

  /// Hata mı.
  bool get isError => severity == Severity.error;

  @override
  int compareTo(Diagnostic other) {
    var result = file.compareTo(other.file);
    if (result != 0) return result;
    result = line.compareTo(other.line);
    if (result != 0) return result;
    return column.compareTo(other.column);
  }

  @override
  String toString() =>
      '$file:$line:$column: ${severity.label} [$code] $message';
}
