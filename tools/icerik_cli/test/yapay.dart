// Yayın eşiklerini tam karşılayan yapay, dinî olmayan soru kümesi.
// Konu kimlikleri yalnız sayım içindir; metinler toplama işlemidir.
import 'dart:convert';

import 'package:icerik_cli/icerik_cli.dart';
import 'package:ilim_core/ilim_core.dart';

/// Ana grup başına bir konu ve kimlik öneki.
const List<(String, String)> syntheticTopics = [
  ('ilmihal.namaz', 'namaz'),
  ('iman.esaslar', 'esaslar'),
  ('kuran_hadis.kuran', 'kuran'),
  ('risale.sozler', 'soz'),
  ('siyer_ahlak.siyer', 'siyer'),
];

/// Onaylayan adı; pakete girmediği denetlenir.
const String syntheticApprover = 'Yapay Onaylayıcı Kişi';

/// 300 kayıt: grup başına 60, grup × zorluk hücresi 20; 40 fidan, 80 filiz.
List<Map<String, Object?>> syntheticRecords() => [
  for (var i = 0; i < 300; i++) syntheticRecord(i),
];

/// [i] sıradaki kayıt (0–299 ve ötesi).
Map<String, Object?> syntheticRecord(int i) {
  final (topic, prefix) = syntheticTopics[(i ~/ 60) % 5];
  final sum = 2 * i + 1;
  return {
    'id': '$prefix-${(i + 1).toString().padLeft(4, '0')}',
    'konu': topic,
    'seviye': [if (i < 40) 'fidan' else if (i < 120) 'filiz' else 'genc'],
    'zorluk': const ['kolay', 'orta', 'zor'][i % 3],
    'soru': '$i + ${i + 1} kaç eder?',
    'siklar': ['$sum', '${sum + 1}'],
    'dogru': 0,
    'aciklama': 'Toplama işleminin sonucu $sum olur.',
    'kaynak': [
      {'eser': 'Kukla Eser', 'sayfa': i + 1},
    ],
    'durum': 'onayli',
    'yazar': 'yapay-yazar',
    'onaylayan': syntheticApprover,
    'onay_tarihi': '2026-01-15',
    'surum': 1,
  };
}

/// Yaml (JSON) kaynağı.
String syntheticSource([List<Map<String, Object?>>? records]) =>
    jsonEncode(records ?? syntheticRecords());

/// Kayıtların doğrulanmadan modele hazır hâli (eşik testleri için).
ParsedQuestion parsedRecord(Map<String, Object?> record) => ParsedQuestion(
  file: 'yapay.yaml',
  line: 1,
  id: record['id']! as String,
  topicId: record['konu']! as String,
  levels: {
    for (final level in record['seviye']! as List<Object?>)
      AgeLevel.values.byName(level! as String),
  },
  difficulty: Difficulty.fromContentId(record['zorluk']! as String)!,
  status: QuestionStatus.fromContentId(record['durum']! as String)!,
  data: record,
);
