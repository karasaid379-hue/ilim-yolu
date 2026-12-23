/// Konu × seviye × zorluk dağılım tablosu.
library;

import 'package:ilim_core/ilim_core.dart';

import 'validate/soru_kurallari.dart';

const Map<AgeLevel, String> _levelLabels = {
  AgeLevel.fidan: 'fidan',
  AgeLevel.filiz: 'filiz',
  AgeLevel.genc: 'genç',
  AgeLevel.yetiskin: 'yetişkin',
};

/// Bir zorluk sütununun genişliği.
const int _cellWidth = 4;

/// Dağılım tablosunu üretir. Geri çekilen sorular tabloya girmez.
///
/// Hücreler: sayı; `.` eksik (soru yok); `-` konu bu seviyeye sorulmaz.
String formatStats(TopicCatalog catalog, List<ParsedQuestion> questions) {
  final active = [
    for (final q in questions)
      if (q.status != QuestionStatus.withdrawn) q,
  ];
  final nameWidth = catalog.topics.fold(
    'konu'.length,
    (width, topic) => topic.id.length > width ? topic.id.length : width,
  );
  final levelWidth = _cellWidth * Difficulty.concrete.length;

  final buffer = StringBuffer()
    ..write('konu'.padRight(nameWidth))
    ..writeAll([
      for (final level in AgeLevel.values)
        ' |${_levelLabels[level]!.padLeft(levelWidth)}',
    ])
    ..writeln(' | toplam')
    ..write(''.padRight(nameWidth))
    ..writeAll([
      for (final _ in AgeLevel.values)
        ' |${['K', 'O', 'Z'].map((s) => s.padLeft(_cellWidth)).join()}',
    ])
    ..writeln(' |');

  var empty = 0;
  for (final topic in catalog.topics) {
    final own = active.where((q) => q.topicId == topic.id).toList();
    buffer.write(topic.id.padRight(nameWidth));
    for (final level in AgeLevel.values) {
      buffer.write(' |');
      for (final difficulty in Difficulty.concrete) {
        var cell = '-';
        if (topic.isAvailableFor(level)) {
          final count = own
              .where(
                (q) => q.levels.contains(level) && q.difficulty == difficulty,
              )
              .length;
          if (count == 0) empty++;
          cell = count == 0 ? '.' : '$count';
        }
        buffer.write(cell.padLeft(_cellWidth));
      }
    }
    buffer.writeln(' | ${'${own.length}'.padLeft(6)}');
  }

  final statuses = [
    for (final status in QuestionStatus.values)
      '${status.contentId} ${questions.where((q) => q.status == status).length}',
  ];
  buffer
    ..writeln()
    ..writeln('Toplam ${active.length} soru; boş hücre: $empty')
    ..writeln('Durum: ${statuses.join(', ')}');
  return buffer.toString();
}
