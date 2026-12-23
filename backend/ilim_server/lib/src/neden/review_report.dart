/// Editör için yan yana inceleme raporu (B5 görev 47).
///
/// Tek dosyalık HTML: solda onaylı açıklama (silinen sözcükler `<del>`),
/// sağda sade taslak (eklenen sözcükler `<ins>`). Raporda soru kimliği,
/// kaynak, model, istem sürümü, otomatik denetim bulguları ve "otomatik
/// denetim güvence değildir" uyarısı bulunur. Bütün metinler HTML
/// kaçışından geçer; betik ve dış kaynak yoktur (içerik güvenlik politikası
/// `default-src 'none'`).
library;

import 'dart:convert';

import 'sade_checks.dart';
import 'word_diff.dart';

/// Rapor girdisi.
final class ReviewInput {
  /// Bir girdi oluşturur.
  const ReviewInput({
    required this.questionId,
    required this.questionText,
    required this.sources,
    required this.providerId,
    required this.modelId,
    required this.promptVersion,
    required this.original,
    required this.sade,
    required this.checks,
    required this.sensitive,
    required this.createdAt,
  });

  /// Soru kimliği.
  final String questionId;

  /// Soru metni.
  final String questionText;

  /// Kaynak satırları (eser, bölüm, sayfa …).
  final List<String> sources;

  /// Sağlayıcı kimliği.
  final String providerId;

  /// Model kimliği.
  final String modelId;

  /// İstem sürümü.
  final String promptVersion;

  /// Onaylı açıklama.
  final String original;

  /// Sade taslak.
  final String sade;

  /// Denetim sonucu.
  final SadeCheckReport checks;

  /// Hadis/ayet/fıkıh sınıfı (ikinci onay gerekir).
  final bool sensitive;

  /// Taslak anı (UTC).
  final DateTime createdAt;
}

const HtmlEscape _escape = HtmlEscape();

/// HTML kaçışı (`&`, `<`, `>`, `"`, `'`, `/`).
String escapeHtml(String text) => _escape.convert(text);

/// Raporu üretir.
String renderReviewReport(ReviewInput input) {
  final diff = wordDiff(input.original, input.sade);
  final left = StringBuffer();
  final right = StringBuffer();
  for (final part in diff) {
    final text = escapeHtml(part.text);
    switch (part.kind) {
      case DiffKind.equal:
        left.write(text);
        right.write(text);
      case DiffKind.delete:
        left.write('<del>$text</del>');
      case DiffKind.insert:
        right.write('<ins>$text</ins>');
    }
  }

  final b = StringBuffer()
    ..writeln('<!DOCTYPE html>')
    ..writeln('<html lang="tr">')
    ..writeln('<head>')
    ..writeln('<meta charset="utf-8">')
    ..writeln(
      '<meta http-equiv="Content-Security-Policy" '
      'content="default-src \'none\'; style-src \'unsafe-inline\'">',
    )
    ..writeln(
      '<title>"Neden?" inceleme: ${escapeHtml(input.questionId)}</title>',
    )
    ..writeln('<style>')
    ..writeln(
      'body{font-family:system-ui,sans-serif;margin:24px;line-height:1.5}'
      'table{border-collapse:collapse;width:100%}'
      'td,th{border:1px solid #888;padding:8px;vertical-align:top;'
      'width:50%;text-align:left}'
      'del{background:#ffd7d5;color:#5a0000}'
      'ins{background:#d4f5d4;color:#003300;text-decoration:none}'
      '.uyari{border:2px solid #8a5a00;background:#fff4d6;padding:12px}'
      '.hata{color:#8b0000}',
    )
    ..writeln('</style>')
    ..writeln('</head>')
    ..writeln('<body>')
    ..writeln('<h1>"Neden?" sade açıklama incelemesi</h1>')
    ..writeln(
      '<p class="uyari"><strong>Uyarı:</strong> '
      '${escapeHtml(kAutomaticCheckDisclaimer)} Bu taslak model '
      'çıktısıdır; editör onayı olmadan içeriğe girmez.</p>',
    )
    ..writeln('<dl>')
    ..writeln('<dt>Soru kimliği</dt><dd>${escapeHtml(input.questionId)}</dd>')
    ..writeln('<dt>Soru</dt><dd>${escapeHtml(input.questionText)}</dd>')
    ..writeln('<dt>Kaynak</dt><dd>');
  if (input.sources.isEmpty) {
    b.writeln('—');
  } else {
    b.writeln('<ul>');
    for (final source in input.sources) {
      b.writeln('<li>${escapeHtml(source)}</li>');
    }
    b.writeln('</ul>');
  }
  b
    ..writeln('</dd>')
    ..writeln(
      '<dt>Model</dt><dd>${escapeHtml(input.providerId)} / '
      '${escapeHtml(input.modelId)}</dd>',
    )
    ..writeln(
      '<dt>İstem sürümü</dt><dd>${escapeHtml(input.promptVersion)}</dd>',
    )
    ..writeln(
      '<dt>Taslak anı (UTC)</dt>'
      '<dd>${escapeHtml(input.createdAt.toUtc().toIso8601String())}</dd>',
    )
    ..writeln(
      '<dt>Hassas (hadis/ayet/fıkıh)</dt>'
      '<dd>${input.sensitive ? 'evet: ikinci onay gerekir' : 'hayır'}</dd>',
    )
    ..writeln('</dl>')
    ..writeln('<table>')
    ..writeln('<tr><th>Onaylı açıklama</th><th>Sade taslak</th></tr>')
    ..writeln('<tr><td>$left</td><td>$right</td></tr>')
    ..writeln('</table>')
    ..writeln('<h2>Otomatik denetim bulguları</h2>');
  if (input.checks.findings.isEmpty) {
    b.writeln('<p>Bulgu yok. (Bulgu olmaması doğruluk anlamına gelmez.)</p>');
  } else {
    b.writeln('<ul>');
    for (final f in input.checks.findings) {
      final label = f.severity == FindingSeverity.error ? 'HATA' : 'uyarı';
      b.writeln(
        '<li class="${f.severity == FindingSeverity.error ? 'hata' : ''}">'
        '$label: ${escapeHtml(f.code)}: ${escapeHtml(f.detail)}</li>',
      );
    }
    b.writeln('</ul>');
  }
  b
    ..writeln('</body>')
    ..writeln('</html>');
  return b.toString();
}
