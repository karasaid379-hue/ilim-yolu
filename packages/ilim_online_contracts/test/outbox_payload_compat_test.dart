import 'dart:convert';
import 'dart:math';

import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_online_contracts/ilim_online_contracts.dart';
import 'package:test/test.dart';

import 'support/samples.dart';

/// Dal 1 giden kutusu yükü (v2) ile `RoundUploadDto` uyumu.
///
/// `ilim_core` yalnız bu testin dev bağımlılığıdır; sözleşme paketinin
/// çalışma zamanına girmez (dependency_rules_test). Test iki yönü denetler:
/// yükteki her alan ya DTO'ya eşlenir ya da bilinçle "gönderilmez" listesindedir;
/// DTO'daki her alanın yükte (ya da türetme kuralında) karşılığı vardır.
void main() {
  /// DTO alanı -> yükteki yol. `timeLimitMs` yükte yoktur: moddan türetilir.
  const dtoToPayload = <String, String>{
    'uploadSchemaVersion': 'v',
    'runId': 'run_id',
    'packVersion': 'pack_version',
    'scoringVersion': 'scoring_version',
    'questionCount': 'config.question_count',
    'mode': 'mode',
    'source': 'source',
    'difficulty': 'config.difficulty',
    'topicIds': 'config.topics',
    'penaltyEnabled': 'penalty_enabled',
    'wasPaused': 'paused',
    'guaranteePercent': 'guarantee_percent',
    'streakStep': 'streak_step',
    'streakCap': 'streak_cap',
    'startedAtUtc': 'started_at',
    'finishedAtUtc': 'finished_at',
    'answers': 'answers',
  };
  const answerDtoToPayload = <String, String>{
    'idx': 'answers[].idx',
    'questionId': 'answers[].question_id',
    'choice': 'answers[].choice',
    'answerMs': 'answers[].answer_ms',
  };

  /// Yükte bulunup bilerek gönderilmeyenler ve nedenleri.
  const intentionallyNotSent = <String, String>{
    'profile_id': 'yerel profil kimliği cihazdan çıkmaz (çocuk gizliliği)',
    'penalty_points': 'türev: sunucu cevaplardan yeniden hesaplar',
    'average_response_ms': 'türev: sunucu cevaplardan yeniden hesaplar',
    'answers[].reading_ms':
        'yaşı ve ekran okuyucu kullanımını dolaylı ele verir; puanda yok',
    'config.penalty': 'v1 uyumu için kalan yinelenen alan (penalty_enabled)',
  };

  Set<String> flatKeys(Map<String, dynamic> payload) {
    final keys = <String>{};
    for (final entry in payload.entries) {
      final value = entry.value;
      if (value is Map<String, dynamic>) {
        for (final inner in value.keys) {
          keys.add('${entry.key}.$inner');
        }
      } else if (entry.key == 'answers') {
        keys.add('answers');
        for (final answer in value as List<dynamic>) {
          for (final inner in (answer as Map<String, dynamic>).keys) {
            keys.add('answers[].$inner');
          }
        }
      } else {
        keys.add(entry.key);
      }
    }
    return keys;
  }

  FinishedRound finishedRound({
    QuizMode mode = QuizMode.classic,
    RoundSource source = RoundSource.standard,
    Difficulty difficulty = Difficulty.hard,
    Set<String> topicIds = const {'b.konu', 'a.konu'},
    bool penalty = true,
    bool paused = false,
    int guarantee = 80,
    List<RoundAnswerRecord>? answers,
  }) {
    final records =
        answers ??
        [
          const RoundAnswerRecord(
            index: 0,
            questionId: 'kukla-0000',
            choice: 2,
            correct: true,
            readingMs: 4321,
            answerMs: 2500,
            points: 90,
            bonus: 0,
          ),
          // Süre dolduğunda Dal 1: choice null, answerMs sınırın kendisi.
          RoundAnswerRecord(
            index: 1,
            questionId: 'kukla-0001',
            choice: null,
            correct: false,
            readingMs: 100,
            answerMs: (mode.answerSeconds ?? 0) * 1000,
            points: 0,
            bonus: 0,
          ),
          const RoundAnswerRecord(
            index: 2,
            questionId: 'kukla-0002',
            choice: 0,
            correct: false,
            readingMs: 0,
            answerMs: 1800,
            points: -30,
            bonus: 0,
          ),
        ];
    return FinishedRound(
      runId: '3f2b8c1e-9a4d-4e7b-8c5a-1d2e3f4a5b6c',
      profileId: 7,
      topicIds: topicIds,
      difficulty: difficulty,
      questionCount: records.length,
      penaltyEnabled: penalty,
      mode: mode,
      source: source,
      packVersion: 'test-paket-1',
      startedAt: DateTime.utc(2026, 12, 18, 10),
      finishedAt: DateTime.utc(2026, 12, 18, 10, 1, 30),
      paused: paused,
      rawScore: 60,
      streakBonus: 0,
      totalScore: 60,
      barCapacity: records.length * 100,
      correctCount: 1,
      wrongCount: 1,
      lateCount: 1,
      bestStreak: 1,
      medianCorrectMs: 2500,
      scoringVersion: ScoringPolicy.version,
      penaltyPoints: 30,
      averageResponseMs: 2100,
      guaranteePercent: guarantee,
      streakStep: StreakRules.step,
      streakCap: StreakRules.cap,
      answers: records,
    );
  }

  Map<String, dynamic> payloadOf(FinishedRound round) =>
      jsonDecode(encodeRoundPayload(round)) as Map<String, dynamic>;

  /// B2'de çevrimiçi istemcinin yapacağı eşlemenin test içi kopyası.
  /// `config.topics` boşsa (Karışık) `topicIds` null olur; `timeLimitMs`
  /// moddan türetilir.
  RoundUploadDto dtoFromPayload(Map<String, dynamic> payload) {
    final config = payload['config'] as Map<String, dynamic>;
    final mode = QuizMode.values.byName(payload['mode'] as String);
    final topics = (config['topics'] as List<dynamic>).cast<String>();
    final seconds = mode.answerSeconds;
    return RoundUploadDto(
      uploadSchemaVersion: payload['v'] as int,
      runId: payload['run_id'] as String,
      packVersion: payload['pack_version'] as String,
      scoringVersion: payload['scoring_version'] as int,
      questionCount: config['question_count'] as int,
      mode: QuizModeDto.values.byName(mode.name),
      source: RoundSourceDto.values.byName(payload['source'] as String),
      difficulty: DifficultyDto.values.byName(config['difficulty'] as String),
      topicIds: topics.isEmpty ? null : topics,
      penaltyEnabled: payload['penalty_enabled'] as bool,
      wasPaused: payload['paused'] as bool,
      timeLimitMs: seconds == null ? null : seconds * 1000,
      guaranteePercent: payload['guarantee_percent'] as int,
      streakStep: payload['streak_step'] as int,
      streakCap: payload['streak_cap'] as int,
      startedAtUtc: DateTime.parse(payload['started_at'] as String),
      finishedAtUtc: DateTime.parse(payload['finished_at'] as String),
      answers: [
        for (final a in payload['answers'] as List<dynamic>)
          AnswerDto(
            idx: (a as Map<String, dynamic>)['idx'] as int,
            questionId: a['question_id'] as String,
            choice: a['choice'] as int?,
            answerMs: a['answer_ms'] as int?,
          ),
      ],
    );
  }

  group('yük v2 ile alan eşlemesi', () {
    test('yük sürümü desteklenen yükleme şemasıdır', () {
      expect(outboxPayloadVersion, 2);
      expect(kSupportedUploadSchemaVersions, contains(outboxPayloadVersion));
      expect(payloadOf(finishedRound())['v'], outboxPayloadVersion);
    });

    test(
      'yükteki her anahtar ya eşlenir ya da bilinçle gönderilmeyenlerdedir',
      () {
        final keys = flatKeys(payloadOf(finishedRound()));
        final mapped = {...dtoToPayload.values, ...answerDtoToPayload.values};
        final notSent = intentionallyNotSent.keys.toSet();
        expect(
          keys.difference({...mapped, ...notSent}),
          isEmpty,
          reason: 'sınıflandırılmamış yük alanı var',
        );
        expect(mapped.intersection(notSent), isEmpty);
        // Eşlenen ve gönderilmeyen listelerdeki her yol gerçekten yükte var.
        expect(
          {...mapped, ...notSent}.difference(keys),
          isEmpty,
          reason: 'listede olup yükte bulunmayan yol var',
        );
      },
    );

    test('bilinçle gönderilmeyenler: reading_ms, profile_id, penalty_points, '
        'average_response_ms', () {
      expect(
        intentionallyNotSent.keys,
        containsAll([
          'answers[].reading_ms',
          'profile_id',
          'penalty_points',
          'average_response_ms',
        ]),
      );
    });

    test('DTO alan kümesi eşleme tablosuyla birebir aynı (+timeLimitMs)', () {
      final json = dtoFromPayload(payloadOf(finishedRound())).toJson();
      final keys = json.keys.toSet()..remove('__className__');
      expect(keys, {...dtoToPayload.keys, 'timeLimitMs'});
      final answer =
          (json['answers'] as List<dynamic>).first as Map<String, dynamic>;
      expect(
        answer.keys.toSet()..remove('__className__'),
        answerDtoToPayload.keys.toSet(),
      );
    });

    test('DTO çıktısında gönderilmeyen alanların hiçbir adı geçmez', () {
      final text = jsonEncode(
        dtoFromPayload(payloadOf(finishedRound())).toJson(),
      );
      for (final key in [
        'profile_id',
        'profileId',
        'penalty_points',
        'penaltyPoints',
        'average_response_ms',
        'averageResponseMs',
        'reading_ms',
        'readingMs',
        'totalScore',
        'rawScore',
        'streakBonus',
      ]) {
        expect(text.contains(key), isFalse, reason: key);
      }
    });

    test('değerler yükten DTO\'ya aynen taşınır', () {
      final round = finishedRound(
        mode: QuizMode.relaxed,
        source: RoundSource.review,
        difficulty: Difficulty.medium,
        paused: true,
      );
      final dto = dtoFromPayload(payloadOf(round));
      expect(dto.uploadSchemaVersion, outboxPayloadVersion);
      expect(dto.runId, round.runId);
      expect(dto.packVersion, round.packVersion);
      expect(dto.scoringVersion, round.scoringVersion);
      expect(dto.questionCount, round.questionCount);
      expect(dto.mode, QuizModeDto.relaxed);
      expect(dto.source, RoundSourceDto.review);
      expect(dto.difficulty, DifficultyDto.medium);
      expect(dto.topicIds, ['a.konu', 'b.konu']);
      expect(dto.penaltyEnabled, round.penaltyEnabled);
      expect(dto.wasPaused, isTrue);
      expect(dto.timeLimitMs, 20000);
      expect(dto.guaranteePercent, 80);
      expect(dto.streakStep, round.streakStep);
      expect(dto.streakCap, round.streakCap);
      expect(dto.startedAtUtc, round.startedAt);
      expect(dto.finishedAtUtc, round.finishedAt);
      expect(dto.answers, hasLength(3));
      expect(dto.answers[0].choice, 2);
      expect(dto.answers[0].answerMs, 2500);
      expect(dto.answers[1].choice, isNull);
      expect(dto.answers[2].questionId, 'kukla-0002');
    });

    test('Karışık konu (boş config.topics) DTO\'da null olur', () {
      final payload = payloadOf(finishedRound(topicIds: const {}));
      expect((payload['config'] as Map<String, dynamic>)['topics'], isEmpty);
      expect(dtoFromPayload(payload).topicIds, isNull);
    });

    for (final mode in QuizMode.values) {
      test('${mode.name}: yükten üretilen DTO yapısal olarak geçerlidir', () {
        final dto = dtoFromPayload(payloadOf(finishedRound(mode: mode)));
        expect(validateRoundUpload(dto), isEmpty);
        // JSON gidiş-dönüşten sonra da geçerli.
        final copy = RoundUploadDto.fromJson(
          jsonDecode(jsonEncode(dto.toJson())) as Map<String, dynamic>,
        );
        expect(validateRoundUpload(copy), isEmpty);
      });
    }
  });

  group('ilim_core ile sabit uyumu', () {
    test('QuizMode değerleri ve süre sınırları', () {
      expect(
        QuizModeDto.values.map((v) => v.name),
        QuizMode.values.map((v) => v.name),
      );
      for (final mode in QuizMode.values) {
        final seconds = mode.answerSeconds;
        expect(
          answerLimitMsFor(QuizModeDto.values.byName(mode.name)),
          seconds == null ? null : seconds * 1000,
          reason: mode.name,
        );
      }
    });

    test('RoundSource ve Difficulty değerleri birebir aynı', () {
      expect(
        RoundSourceDto.values.map((v) => v.name),
        RoundSource.values.map((v) => v.name),
      );
      expect(
        DifficultyDto.values.map((v) => v.name),
        Difficulty.values.map((v) => v.name),
      );
    });

    test('puanlama ayarı üst sınırları ScoringPolicy ile aynı', () {
      expect(kMaxGuaranteePercent, ScoringPolicy.basePoints);
      expect(kMaxStreakStep, ScoringPolicy.basePoints);
      expect(kMaxStreakCap, ScoringPolicy.maxStreakCap);
      // Sınırdaki değerler politika tarafından kabul edilir, bir üstü edilmez.
      expect(
        () => ScoringPolicy(
          guaranteePercent: kMaxGuaranteePercent,
          streakStep: kMaxStreakStep,
          streakCap: kMaxStreakCap,
        ),
        returnsNormally,
      );
      expect(
        () => ScoringPolicy(guaranteePercent: kMaxGuaranteePercent + 1),
        throwsRangeError,
      );
      expect(
        () =>
            ScoringPolicy(guaranteePercent: 60, streakStep: kMaxStreakStep + 1),
        throwsRangeError,
      );
      expect(
        () => ScoringPolicy(guaranteePercent: 60, streakCap: kMaxStreakCap + 1),
        throwsRangeError,
      );
    });

    test(
      'yükteki puanlama ayarı ScoringPolicy.fromPayload ile kurulabilir',
      () {
        final payload = payloadOf(finishedRound(guarantee: 80));
        final policy = ScoringPolicy.fromPayload(payload);
        final dto = dtoFromPayload(payload);
        expect(policy.scoringVersion, dto.scoringVersion);
        expect(policy.guaranteePercent, dto.guaranteePercent);
        expect(policy.streakStep, dto.streakStep);
        expect(policy.streakCap, dto.streakCap);
      },
    );

    test('süre dolunca (choice null, answerMs sınır) kabul edilir', () {
      final dto = dtoFromPayload(payloadOf(finishedRound()));
      final timedOut = dto.answers[1];
      expect(timedOut.choice, isNull);
      expect(timedOut.answerMs, 10000);
      expect(validateRoundUpload(dto), isEmpty);
    });

    test('ilim_core generateRunId() çıktısı runId kuralından geçer', () {
      // Hem Random.secure (varsayılan) hem de sabit tohumlu örnekler.
      final ids = <String>{
        for (var i = 0; i < 25; i++) generateRunId(),
        for (final seed in [0, 1, 42, 1234567]) ...[
          generateRunId(random: Random(seed)),
          generateRunId(random: Random(seed + 1)),
        ],
      };
      expect(
        ids.length,
        greaterThanOrEqualTo(30),
        reason: 'kimlikler benzersiz',
      );
      for (final id in ids) {
        final issues = validateRoundUpload(sampleUpload(runId: id));
        expect(
          issues.map((i) => i.code),
          isNot(contains(RoundUploadErrorCode.invalidRunId)),
          reason: 'Dal 1 kimliği geçersiz sayıldı: $id',
        );
        expect(issues, isEmpty, reason: id);
      }
    });

    test(
      'generateRunId büyük harf ya da bozuk kimlik reddedilir (karşı örnek)',
      () {
        final id = generateRunId();
        for (final bad in [id.toUpperCase(), id.replaceFirst('4', '1', 14)]) {
          expect(
            validateRoundUpload(sampleUpload(runId: bad)).map((i) => i.code),
            contains(RoundUploadErrorCode.invalidRunId),
            reason: bad,
          );
        }
      },
    );

    test('sınır değerlerde geçerli örnek DTO ile tutarlı', () {
      // sampleUpload varsayılanları Dal 1 varsayılan seri ayarlarıdır.
      final dto = sampleUpload();
      expect(dto.streakStep, StreakRules.step);
      expect(dto.streakCap, StreakRules.cap);
    });
  });
}
