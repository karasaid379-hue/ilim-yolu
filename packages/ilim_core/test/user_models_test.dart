import 'dart:convert';

import 'package:ilim_core/ilim_core.dart';
import 'package:test/test.dart';

import 'support/finished_round_support.dart';

Profile _profile({int age = 9, String name = 'Kukla'}) => Profile(
  id: 1,
  name: name,
  age: age,
  avatarId: 'avatar-1',
  createdAt: DateTime.utc(2026, 1, 1),
  lastUsedAt: DateTime.utc(2026, 1, 2),
);

const _answer = RoundAnswerRecord(
  index: 0,
  questionId: 'kukla-0001',
  choice: 1,
  correct: true,
  readingMs: 2500,
  answerMs: 3000,
  points: 91,
  bonus: 0,
);

const _lateAnswer = RoundAnswerRecord(
  index: 1,
  questionId: 'kukla-0002',
  choice: null,
  correct: false,
  readingMs: 0,
  answerMs: 10000,
  points: 0,
  bonus: 0,
);

FinishedRound _round({String runId = 'run-1'}) => FinishedRound(
  runId: runId,
  profileId: 7,
  topicIds: ['b.konu', 'a.konu'],
  difficulty: Difficulty.mixed,
  questionCount: 2,
  penaltyEnabled: false,
  mode: QuizMode.relaxed,
  source: RoundSource.review,
  packVersion: '1.0.0',
  startedAt: DateTime.utc(2026, 1, 1, 10),
  finishedAt: DateTime.utc(2026, 1, 1, 10, 1),
  paused: true,
  rawScore: 91,
  streakBonus: 0,
  totalScore: 91,
  barCapacity: 200,
  correctCount: 1,
  wrongCount: 0,
  lateCount: 1,
  bestStreak: 1,
  medianCorrectMs: 3000,
  scoringVersion: 2,
  penaltyPoints: 0,
  averageResponseMs: 3000,
  guaranteePercent: 80,
  streakStep: 3,
  streakCap: 5,
  answers: [_answer, _lateAnswer],
);

/// JSON'daki bütün anahtarları toplar.
Iterable<String> _keys(Object? json) sync* {
  if (json is Map<String, Object?>) {
    for (final entry in json.entries) {
      yield entry.key;
      yield* _keys(entry.value);
    }
  } else if (json is List<Object?>) {
    for (final item in json) {
      yield* _keys(item);
    }
  }
}

void main() {
  group('Profile', () {
    test('seviye yaştan gelir', () {
      expect(_profile(age: 5).level, AgeLevel.fidan);
      expect(_profile(age: 40).level, AgeLevel.yetiskin);
    });

    test('değer eşitliği ve copyWith', () {
      expect(_profile(), _profile());
      expect(_profile().hashCode, _profile().hashCode);
      expect(_profile().copyWith(), _profile());
      final changed = _profile().copyWith(
        name: 'Başka',
        age: 12,
        avatarId: 'avatar-2',
        lastUsedAt: DateTime.utc(2026, 2, 1),
        themeChoice: ThemeChoice.cam,
      );
      expect(changed, isNot(_profile()));
      expect(changed.id, 1);
      expect(changed.createdAt, _profile().createdAt);
      expect(changed.name, 'Başka');
      expect(changed.themeChoice, ThemeChoice.cam);
      expect(_profile().appearance, const AppearancePrefs());
      const big = AppearancePrefs(textScale: 2);
      final withAppearance = _profile().copyWith(appearance: big);
      expect(withAppearance, isNot(_profile()));
      expect(withAppearance.appearance, big);
      expect(withAppearance.copyWith(name: 'X').appearance, big);
    });

    test('toString ad ve yaş sızdırmaz', () {
      expect(_profile(name: 'Gizli', age: 33).toString(), 'Profile(1)');
    });
  });

  group('ProfileSettings', () {
    test('varsayılanlar', () {
      final settings = ProfileSettings();
      expect(settings.topics, const MixedTopics());
      expect(settings.topics.ids, isEmpty);
      expect(settings.difficulty, Difficulty.medium);
      expect(settings.count, 10);
      expect(settings.mode, QuizMode.classic);
      expect(settings.penalty, isFalse);
      expect(settings.remember, isTrue);
    });

    test('değer eşitliği ve değişmezlik', () {
      expect(
        ProfileSettings(topics: SelectedTopics(['a', 'b'])),
        ProfileSettings(topics: SelectedTopics(['b', 'a'])),
      );
      expect(
        ProfileSettings(topics: SelectedTopics(['a'])).hashCode,
        ProfileSettings(topics: SelectedTopics(['a'])).hashCode,
      );
      expect(ProfileSettings(), isNot(ProfileSettings(count: 15)));
      expect(
        ProfileSettings(),
        isNot(ProfileSettings(topics: SelectedTopics(['a']))),
      );
      expect(
        () =>
            ProfileSettings(topics: SelectedTopics(['a'])).topics.ids.add('x'),
        throwsUnsupportedError,
      );
    });

    test('copyWith yalnızca verilen alanı değiştirir', () {
      final base = ProfileSettings(
        topics: SelectedTopics(['ilmihal.namaz']),
        difficulty: Difficulty.hard,
        count: 20,
        mode: QuizMode.relaxed,
        penalty: true,
        remember: false,
      );
      expect(base.copyWith(), base);
      expect(base.copyWith(count: 30).count, 30);
      expect(base.copyWith(count: 30).topics, base.topics);
      expect(
        base.copyWith(topics: TopicSelection.mixed).topics,
        isA<MixedTopics>(),
      );
      expect(base.copyWith(remember: true).remember, isTrue);
      expect(() => base.copyWith(count: 12), throwsArgumentError);
    });

    test('toString yarışma ayarlarını yazar, kişisel veri taşımaz', () {
      expect(
        ProfileSettings().toString(),
        'ProfileSettings(MixedTopics, medium, 10, classic, penalty: false, '
        'remember: true)',
      );
    });

    test('soru sayısı 10–50 ve 5 adımlı', () {
      for (var count = 10; count <= 50; count += 5) {
        expect(ProfileSettings(count: count).count, count);
      }
      for (final count in [0, 5, 12, 55]) {
        expect(() => ProfileSettings(count: count), throwsArgumentError);
        expect(ProfileSettings.isValidCount(count), isFalse);
      }
      expect(ProfileSettings.isValidCount(25), isTrue);
    });
  });

  test('mod süreleri', () {
    expect(QuizMode.classic.answerSeconds, 10);
    expect(QuizMode.relaxed.answerSeconds, 20);
    expect(QuizMode.untimed.answerSeconds, isNull);
  });

  group('tur kayıtları', () {
    test('cevap kaydı değer sınıfıdır', () {
      expect(_answer, isNot(_lateAnswer));
      expect(_answer.hashCode, isNot(_lateAnswer.hashCode));
    });

    test('tur değer sınıfıdır ve cevaplar değiştirilemez', () {
      expect(_round(), _round());
      expect(_round().hashCode, _round().hashCode);
      expect(_round(), isNot(_round(runId: 'run-2')));
      expect(() => _round().answers.clear(), throwsUnsupportedError);
      expect(() => _round().topicIds.clear(), throwsUnsupportedError);
      expect(_round().toString(), 'FinishedRound(run-1)');
    });
  });

  group('outbox yükü v2', () {
    Map<String, Object?> encode(FinishedRound round) =>
        jsonDecode(encodeRoundPayload(round)) as Map<String, Object?>;

    final payload = encode(_round());

    test('yük sürümü 2', () {
      expect(outboxPayloadVersion, 2);
      expect(payload['v'], 2);
    });

    test('sürüm, tur bilgisi, puanlama ayarı ve süreler', () {
      expect(payload, {
        'v': 2,
        'run_id': 'run-1',
        'profile_id': 7,
        'config': {
          'topics': ['a.konu', 'b.konu'],
          'difficulty': 'mixed',
          'question_count': 2,
          'penalty': false,
        },
        'mode': 'relaxed',
        'source': 'review',
        'pack_version': '1.0.0',
        'started_at': '2026-01-01T10:00:00.000Z',
        'finished_at': '2026-01-01T10:01:00.000Z',
        'paused': true,
        // Puanlama ayarı (karar 15): sunucu puanı bu alanlardan yeniden
        // hesaplar; yaş ve seviye yazılmaz, yalnız c değeri yazılır.
        'scoring_version': 2,
        'guarantee_percent': 80,
        'penalty_enabled': false,
        'streak_step': 3,
        'streak_cap': 5,
        'penalty_points': 0,
        'average_response_ms': 3000,
        'answers': [
          {
            'idx': 0,
            'question_id': 'kukla-0001',
            'choice': 1,
            'reading_ms': 2500,
            'answer_ms': 3000,
          },
          {
            'idx': 1,
            'question_id': 'kukla-0002',
            'choice': null,
            'reading_ms': 0,
            'answer_ms': 10000,
          },
        ],
      });
      expect(roundFinishedOutboxKind, 'round_finished');
    });

    test('ad, yaş, seviye ve puan alanı yok', () {
      final keys = _keys(payload).toSet();
      for (final forbidden in [
        'name',
        'ad',
        'age',
        'yas',
        'level',
        'seviye',
        'avatar',
        'points',
        'bonus',
        'score',
        'raw_score',
        // Puanı sunucu yeniden hesaplar; istemcinin sonucu gönderilmez.
        'total_score',
        'streak_bonus',
        'bar_capacity',
        'overflow',
        'stars',
      ]) {
        expect(keys, isNot(contains(forbidden)), reason: forbidden);
      }
    });

    // Çocuk gizliliği: yük, anahtar beyaz listesinin dışına çıkamaz. Yeni bir
    // alan (örn. profil adı, yaş, cihaz kimliği) eklenirse bu test düşer ve
    // eklenti bilinçli olarak gözden geçirilmek zorunda kalır.
    test('anahtar beyaz listesi: bilinmeyen alan yok', () {
      const allowed = {
        'v',
        'run_id',
        'profile_id',
        'config',
        'topics',
        'difficulty',
        'question_count',
        'penalty',
        'mode',
        'source',
        'pack_version',
        'started_at',
        'finished_at',
        'paused',
        'scoring_version',
        'guarantee_percent',
        'penalty_enabled',
        'streak_step',
        'streak_cap',
        'penalty_points',
        'average_response_ms',
        'answers',
        'idx',
        'question_id',
        'choice',
        'reading_ms',
        'answer_ms',
      };
      final rounds = [
        _round(),
        directRound(),
        directRound(
          penaltyEnabled: false,
          averageResponseMs: null,
          guaranteePercent: null,
        ),
        directRound(
          topicIds: const <String>[],
          answers: const <RoundAnswerRecord>[],
        ),
      ];
      for (final round in rounds) {
        final keys = _keys(encode(round)).toSet();
        expect(keys.difference(allowed), isEmpty);
      }
      // Yedi yeni alanın hepsi gerçekten yazılır (beyaz liste boş kalmasın).
      expect(
        encode(directRound()).keys,
        containsAll([
          'scoring_version',
          'guarantee_percent',
          'penalty_enabled',
          'streak_step',
          'streak_cap',
          'penalty_points',
          'average_response_ms',
        ]),
      );
    });

    test('eksi puan açık tur: ceza ve ayar alanları değerini taşır', () {
      final p = encode(
        directRound(
          penaltyEnabled: true,
          penaltyPoints: 66,
          averageResponseMs: 4321,
          guaranteePercent: 60,
        ),
      );

      expect(p['penalty_enabled'], isTrue);
      expect(p['penalty_points'], 66);
      expect(p['average_response_ms'], 4321);
      expect(p['guarantee_percent'], 60);
      expect(p['scoring_version'], 2);
      expect(p['streak_step'], 3);
      expect(p['streak_cap'], 5);
      // Ceza bilgi amaçlıdır; toplam ya da ham puan olarak yazılmaz.
      expect(p.containsKey('raw_score'), isFalse);
    });

    test('alanlar sabit değil, kayıttan okunur', () {
      final p = encode(
        directRound(
          scoringVersion: 3,
          guaranteePercent: 70,
          streakStep: 4,
          streakCap: 7,
          penaltyEnabled: false,
          penaltyPoints: 0,
        ),
      );

      expect(p['scoring_version'], 3);
      expect(p['guarantee_percent'], 70);
      expect(p['streak_step'], 4);
      expect(p['streak_cap'], 7);
      expect(p['penalty_enabled'], isFalse);
      expect(p['penalty_points'], 0);
    });

    test('cevap yoksa ortalama süre null olarak yazılır (anahtar durur)', () {
      final p = encode(directRound(averageResponseMs: null));

      expect(p.containsKey('average_response_ms'), isTrue);
      expect(p['average_response_ms'], isNull);
    });
  });

  test('SystemClock UTC döner', () {
    const Clock clock = SystemClock();
    expect(clock.now().isUtc, isTrue);
  });

  group('cevabın konu ve zorluğu', () {
    const tagged = RoundAnswerRecord(
      index: 0,
      questionId: 'kukla-0001',
      choice: 1,
      correct: true,
      readingMs: 2500,
      answerMs: 3000,
      points: 91,
      bonus: 0,
      topicId: 'kukla.konu',
      difficulty: Difficulty.hard,
    );

    test('eşitliğe girer; metin okuma süresi taşımaz', () {
      expect(tagged, isNot(_answer));
      expect(tagged.hashCode, isNot(_answer.hashCode));
      expect(_answer.topicId, isNull);
      expect(_answer.difficulty, isNull);
      expect(tagged.toString(), 'RoundAnswerRecord(0, kukla-0001)');
    });

    test('giden kutusu yükü v2 değişmez: konu ve zorluk yazılmaz', () {
      final payload = jsonDecode(
        encodeRoundPayload(directRound(answers: const [tagged])),
      ) as Map<String, Object?>;
      expect(payload['v'], 2);
      final answer =
          (payload['answers']! as List<Object?>).single!
              as Map<String, Object?>;
      expect(answer.keys, [
        'idx',
        'question_id',
        'choice',
        'reading_ms',
        'answer_ms',
      ]);
    });
  });
}
