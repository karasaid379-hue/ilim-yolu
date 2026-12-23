/// Deneme paketi (A7): yayın hattını ve cihaz akışını sınayan yapay içerik.
///
/// Sorular basit toplama işlemleridir; dini içerik taşımaz ve `content/`
/// altındaki hiçbir kayıttan gelmez. Yalnız konu ağacı `content/`'ten okunur.
/// Paket `trial` işaretlidir: uygulama onu yalnız deneme derlemesinde kabul
/// eder ve `verify-pack` yayın kipinde reddeder.
library;

import 'dart:io';

import 'package:ilim_core/ilim_core.dart';

import '../validate/soru_kurallari.dart';
import 'pack_builder.dart';

/// Deneme sorusu kimliklerinin öneki.
const String trialIdPrefix = 'deneme.';

/// Her ana grup × zorluk hücresine konan soru sayısı (5 × 3 × 21 = 315).
const int trialQuestionsPerCell = 21;

/// Manifestteki üretim anı varsayılanı (aynı girdi aynı dosyayı versin).
final DateTime trialCreatedAt = DateTime.utc(2000);

/// [catalog] üzerindeki her grubu ve zorluğu dolduran yapay sorular.
///
/// Sorular grubun alt konularına sırayla dağıtılır. Üç şıklı ve kısadır
/// (Fidan sınırına uyar), bütün seviyelerde görünür.
List<ParsedQuestion> trialQuestions(TopicCatalog catalog) {
  final questions = <ParsedQuestion>[];
  const difficulties = [Difficulty.easy, Difficulty.medium, Difficulty.hard];
  var number = 0;
  for (final group in catalog.groups) {
    final topics = [
      for (final topic in catalog.topics)
        if (topic.groupId == group.id) topic.id,
    ];
    if (topics.isEmpty) continue;
    var inGroup = 0;
    for (final difficulty in difficulties) {
      for (var i = 0; i < trialQuestionsPerCell; i++) {
        number++;
        // Her soruda farklı işlem: metinler yinelenmez.
        final a = number % 19 + 1;
        final b = number ~/ 19 + 1;
        final sum = a + b;
        final answer = number % 3;
        final choices = [for (var c = 0; c < 3; c++) '${sum + c - answer}'];
        questions.add(
          ParsedQuestion(
            file: 'deneme',
            line: number,
            id: '$trialIdPrefix${'$number'.padLeft(4, '0')}',
            topicId: topics[inGroup++ % topics.length],
            levels: AgeLevel.values.toSet(),
            difficulty: difficulty,
            status: QuestionStatus.approved,
            data: {
              'soru': 'Deneme sorusu: $a + $b kaç eder?',
              'siklar': choices,
              'dogru': answer,
              'aciklama': '$a + $b = $sum.',
              'kaynak': [
                {'eser': 'Yapay deneme verisi'},
              ],
              'surum': 1,
            },
          ),
        );
      }
    }
  }
  return questions;
}

/// Deneme paketini [out] klasörüne yazar.
Future<ContentPackManifest> buildTrialPack({
  required TopicCatalog catalog,
  required Directory out,
  String packVersion = defaultPackVersion,
  DateTime? createdAt,
}) => buildPack(
  catalog: catalog,
  questions: trialQuestions(catalog),
  out: out,
  includeDrafts: false,
  packVersion: packVersion,
  createdAt: createdAt ?? trialCreatedAt,
  trial: true,
);
