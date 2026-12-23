import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_online_data/ilim_online_data.dart';
import 'package:test/test.dart';

/// Sunucuya gidilmeyen yolların kararları (ADR 0024 §8.2, §8.9, §8.10).
void main() {
  final parsed = Parsed(
    intent: QuizIntent(kind: QuizIntentKind.createRound, questionCount: 10),
    source: IntentSource.rules,
  );

  test('fetva, kişisel veri ve uygunsuz ret kesindir; bilgi sorusu ve konu '
      'dışı reddinde model de sorulur (§8.10)', () {
    expect(
      {
        for (final reason in RefusalReason.values)
          if (isRuleResultFinal(Refused(reason: reason))) reason,
      },
      {
        RefusalReason.fetva,
        RefusalReason.personalData,
        RefusalReason.inappropriate,
      },
    );
    expect(isRuleResultFinal(parsed), isFalse);
    expect(isRuleResultFinal(Unclear()), isFalse);
  });

  group('resultWhenBlocked', () {
    test('kişisel veri + unclear: personal_data reddi', () {
      expect(
        resultWhenBlocked(Unclear(), ScrubBlockReason.personalData),
        Refused(reason: RefusalReason.personalData),
      );
    });

    test('kişisel veri + başka kural sonucu: aynen', () {
      for (final rule in [
        parsed,
        for (final reason in RefusalReason.values) Refused(reason: reason),
      ]) {
        expect(
          resultWhenBlocked(rule, ScrubBlockReason.personalData),
          same(rule),
        );
      }
    });

    test('öteki engeller (çocuk işareti dahil): kural sonucu birebir', () {
      for (final reason in ScrubBlockReason.values) {
        if (reason == ScrubBlockReason.personalData) continue;
        for (final rule in [parsed, Unclear()]) {
          expect(resultWhenBlocked(rule, reason), same(rule));
        }
      }
    });
  });
}
