import 'dart:convert';

import 'package:ilim_core/ilim_core.dart';
import 'package:test/test.dart';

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
  penalty: false,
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

  group('outbox yükü v1', () {
    final payload =
        jsonDecode(encodeRoundPayload(_round())) as Map<String, Object?>;

    test('sürüm, tur bilgisi ve süreler', () {
      expect(payload, {
        'v': 1,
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
      ]) {
        expect(keys, isNot(contains(forbidden)));
      }
    });
  });

  test('SystemClock UTC döner', () {
    const Clock clock = SystemClock();
    expect(clock.now().isUtc, isTrue);
  });
}
