import 'package:ilim_core/ilim_core.dart';
import 'package:test/test.dart';

void main() {
  RoundConfig config({
    int requested = 20,
    int available = 40,
    bool penalty = true,
    AgePreset preset = AgePreset.thirteenAndUp,
  }) => RoundConfig(
    topics: SelectedTopics(['ilmihal.namaz']),
    difficulty: Difficulty.medium,
    requestedCount: requested,
    availableCount: available,
    timeMode: QuizMode.classic,
    penalty: penalty,
    level: AgeLevel.yetiskin,
    agePreset: preset,
  );

  test('soru sayısı istenen ile bankadakinin küçüğü', () {
    expect(config().questionCount, 20);
    expect(config().hasFewQuestions, isFalse);
    expect(config(available: 12).questionCount, 12);
    expect(config(available: 12).hasFewQuestions, isTrue);
    expect(config(available: 20).hasFewQuestions, isFalse);
  });

  test('13 yaş altında eksi puan zorla kapalı', () {
    expect(config().penalty, isTrue);
    expect(config(preset: AgePreset.elevenToTwelve).penalty, isFalse);
    expect(config(preset: AgePreset.upToTen).penalty, isFalse);
    expect(config(penalty: false).penalty, isFalse);
  });

  test('geçersiz sayılar reddedilir', () {
    expect(() => config(requested: 12), throwsArgumentError);
    expect(() => config(requested: 55), throwsArgumentError);
    expect(() => config(available: -1), throwsRangeError);
  });

  test('varsayılan kaynak standart', () {
    expect(config().source, RoundSource.standard);
  });

  test('eşitlik', () {
    expect(config(), config());
    expect(config().hashCode, config().hashCode);
    expect(config(), isNot(config(available: 12)));
  });

  test('toString seviye ve ön ayar taşımaz', () {
    final text = config().toString();
    expect(text, isNot(contains('yetiskin')));
    expect(text, isNot(contains('thirteen')));
  });

  group('nearestValidCount', () {
    test('sınırlar', () {
      expect(nearestValidCount(-5), 10);
      expect(nearestValidCount(0), 10);
      expect(nearestValidCount(3), 10);
      expect(nearestValidCount(10), 10);
      expect(nearestValidCount(50), 50);
      expect(nearestValidCount(100), 50);
    });

    test('en yakın 5 katı', () {
      expect(nearestValidCount(11), 10);
      expect(nearestValidCount(12), 10);
      expect(nearestValidCount(13), 15);
      expect(nearestValidCount(14), 15);
      expect(nearestValidCount(23), 25);
      expect(nearestValidCount(47), 45);
      expect(nearestValidCount(48), 50);
    });

    test('her sonuç geçerli', () {
      for (var n = -3; n <= 120; n++) {
        expect(ProfileSettings.isValidCount(nearestValidCount(n)), isTrue);
      }
    });
  });
}
