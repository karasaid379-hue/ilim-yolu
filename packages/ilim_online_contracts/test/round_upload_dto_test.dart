import 'dart:convert';

import 'package:ilim_online_contracts/ilim_online_contracts.dart';
import 'package:test/test.dart';

import 'support/samples.dart';

/// Tur yüklemesi sözleşmesi: alan kümesi izin listesiyle birebir eşit olmalı,
/// puan ve kişisel veri alanları çıktıda hiç bulunmamalı (B0, ADR 0020/0021).
void main() {
  /// Serverpod'un her nesneye eklediği ayırt edici alan.
  const className = '__className__';

  const uploadKeys = <String>{
    'uploadSchemaVersion',
    'runId',
    'packVersion',
    'scoringVersion',
    'questionCount',
    'mode',
    'source',
    'difficulty',
    'topicIds',
    'penaltyEnabled',
    'wasPaused',
    'timeLimitMs',
    'guaranteePercent',
    'streakStep',
    'streakCap',
    'startedAtUtc',
    'finishedAtUtc',
    'answers',
  };
  const answerKeys = <String>{'idx', 'questionId', 'choice', 'answerMs'};

  /// Bilerek DTO'da olmayanlar (puan, yerel kimlik, okuma süresi).
  const forbiddenKeys = <String>{
    'profileId',
    'profile_id',
    'penaltyPoints',
    'penalty_points',
    'averageResponseMs',
    'average_response_ms',
    'totalScore',
    'total_score',
    'rawScore',
    'raw_score',
    'streakBonus',
    'streak_bonus',
    'correctCount',
    'correct_count',
    'isCorrect',
    'is_correct',
    'correct',
    'readingMs',
    'reading_ms',
    'name',
    'age',
  };

  void collectKeys(Object? node, Set<String> into) {
    if (node is Map<String, dynamic>) {
      for (final entry in node.entries) {
        into.add(entry.key);
        collectKeys(entry.value, into);
      }
    } else if (node is List<dynamic>) {
      for (final item in node) {
        collectKeys(item, into);
      }
    }
  }

  RoundUploadDto roundTrip(RoundUploadDto dto) => RoundUploadDto.fromJson(
    jsonDecode(jsonEncode(dto.toJson())) as Map<String, dynamic>,
  );

  group('RoundUploadDto', () {
    test('en üst düzey anahtar kümesi izin listesiyle birebir eşit', () {
      final json = sampleUpload().toJson();
      expect(json.keys.toSet(), {...uploadKeys, className});
    });

    test('cevap anahtar kümesi izin listesiyle birebir eşit', () {
      final json = sampleUpload().toJson();
      final answers = json['answers'] as List<dynamic>;
      expect(answers, hasLength(10));
      for (final answer in answers) {
        expect((answer as Map<String, dynamic>).keys.toSet(), {
          ...answerKeys,
          className,
        });
      }
    });

    test('yasaklı anahtarlar hiçbir derinlikte toJson çıktısında yok', () {
      final seen = <String>{};
      collectKeys(sampleUpload().toJson(), seen);
      expect(seen.intersection(forbiddenKeys), isEmpty);
      final protocolSeen = <String>{};
      collectKeys(sampleUpload().toJsonForProtocol(), protocolSeen);
      expect(protocolSeen.intersection(forbiddenKeys), isEmpty);
    });

    test('readingMs / reading_ms ne alan ne anahtar olarak vardır', () {
      final text = jsonEncode(sampleUpload().toJson());
      expect(text.contains('readingMs'), isFalse);
      expect(text.contains('reading_ms'), isFalse);
    });

    test('JSON gidiş-dönüş her alanı korur (tüm alanlar dolu)', () {
      final original = sampleUpload(
        mode: QuizModeDto.relaxed,
        source: RoundSourceDto.review,
        difficulty: DifficultyDto.hard,
        penaltyEnabled: true,
        wasPaused: true,
        timeLimitMs: 20000,
        guaranteePercent: 80,
      );
      final copy = roundTrip(original);
      expect(copy.toJson(), original.toJson());
      expect(copy.mode, QuizModeDto.relaxed);
      expect(copy.source, RoundSourceDto.review);
      expect(copy.difficulty, DifficultyDto.hard);
      expect(copy.topicIds, ['konu.a', 'konu.b']);
      expect(copy.startedAtUtc.isUtc, isTrue);
      expect(copy.finishedAtUtc, original.finishedAtUtc);
      expect(copy.answers.map((a) => a.idx), List.generate(10, (i) => i));
    });

    test('boş değerli alanlar (topicIds, timeLimitMs, choice, answerMs) '
        'gidiş-dönüşte null kalır', () {
      final original = sampleUpload(
        mode: QuizModeDto.untimed,
        topicIds: null,
        timeLimitMs: null,
        answers: [AnswerDto(idx: 0, questionId: 'kukla-0000')],
        questionCount: 1,
      );
      final copy = roundTrip(original);
      expect(copy.topicIds, isNull);
      expect(copy.timeLimitMs, isNull);
      expect(copy.answers.single.choice, isNull);
      expect(copy.answers.single.answerMs, isNull);
      expect(copy.toJson(), original.toJson());
    });

    test('enum değerleri ada göre serileşir', () {
      final json = sampleUpload(
        mode: QuizModeDto.untimed,
        timeLimitMs: null,
        source: RoundSourceDto.review,
        difficulty: DifficultyDto.mixed,
      ).toJson();
      expect(json['mode'], 'untimed');
      expect(json['source'], 'review');
      expect(json['difficulty'], 'mixed');
    });

    test('enum değer kümeleri Dal 1 ile aynı adlardır', () {
      expect(QuizModeDto.values.map((v) => v.name), [
        'classic',
        'relaxed',
        'untimed',
      ]);
      expect(RoundSourceDto.values.map((v) => v.name), ['standard', 'review']);
      expect(DifficultyDto.values.map((v) => v.name), [
        'easy',
        'medium',
        'hard',
        'mixed',
      ]);
    });

    test('tarihler UTC ISO-8601 metni olarak yazılır', () {
      final json = sampleUpload().toJson();
      expect(json['startedAtUtc'], '2026-12-18T10:00:00.000Z');
      expect(json['finishedAtUtc'], '2026-12-18T10:02:00.000Z');
    });
  });

  group('AnswerDto', () {
    test('gidiş-dönüş choice ve answerMs değerlerini korur', () {
      final copy = AnswerDto.fromJson(
        jsonDecode(
          jsonEncode(
            AnswerDto(
              idx: 3,
              questionId: 'kukla-0003',
              choice: 2,
              answerMs: 4200,
            ).toJson(),
          ),
        ) as Map<String, dynamic>,
      );
      expect(copy.idx, 3);
      expect(copy.questionId, 'kukla-0003');
      expect(copy.choice, 2);
      expect(copy.answerMs, 4200);
    });
  });
}
