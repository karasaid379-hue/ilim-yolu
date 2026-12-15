import 'dart:math';

import 'package:ilim_core/ilim_core.dart';
import 'package:test/test.dart';

final class _Settings implements DeviceSettingsRepository {
  ParentGateRecord gate = ParentGateRecord.initial;
  int writes = 0;

  @override
  Future<ParentGateRecord> parentGate() async => gate;

  @override
  Future<void> saveParentGate(ParentGateRecord record) async {
    writes++;
    gate = record;
  }

  @override
  Future<VisualQualityPreference> visualQualityPreference() async =>
      VisualQualityPreference.auto;

  @override
  Future<void> saveVisualQualityPreference(
    VisualQualityPreference value,
  ) async {}

  @override
  Future<VisualQuality?> autoVisualQuality() async => null;

  @override
  Future<void> saveAutoVisualQuality(VisualQuality quality) async {}

  @override
  Future<AutoQualityCeiling?> autoQualityCeiling() async => null;

  @override
  Future<void> saveAutoQualityCeiling(AutoQualityCeiling ceiling) async {}
}

/// Elle ilerletilen monotonik süre.
final class _Ticker {
  Duration now = Duration.zero;
  Duration call() => now;
}

ParentGateLogic _logic(_Settings settings, _Ticker ticker, {int seed = 1}) =>
    ParentGateLogic(
      settings: settings,
      random: Random(seed),
      elapsed: ticker.call,
    );

String _wrong(ParentGateLogic logic) => '${logic.question!.answer + 1}';

void main() {
  group('ParentGateQuestion', () {
    test('rastgele sorular iki basamaklı × tek basamaklı (2–9)', () {
      final random = Random(7);
      final seen = <ParentGateQuestion>{};
      for (var i = 0; i < 2000; i++) {
        final q = ParentGateQuestion.random(random);
        expect(q.left, inInclusiveRange(10, 99));
        expect(q.right, inInclusiveRange(2, 9));
        seen.add(q);
      }
      // Her açılışta farklı soru gelebilmesi için dağılım geniş.
      expect(seen.length, greaterThan(500));
    });

    test('aynı tohum aynı soruyu verir (deterministik testler)', () {
      expect(
        ParentGateQuestion.random(Random(42)),
        ParentGateQuestion.random(Random(42)),
      );
    });

    test('aralık dışı çarpanlar reddedilir', () {
      expect(() => ParentGateQuestion(9, 5), throwsArgumentError);
      expect(() => ParentGateQuestion(100, 5), throwsArgumentError);
      expect(() => ParentGateQuestion(17, 1), throwsArgumentError);
      expect(() => ParentGateQuestion(17, 10), throwsArgumentError);
    });

    test('cevap boşluklar atılarak rakamla karşılaştırılır', () {
      final q = ParentGateQuestion(17, 4);
      expect(q.answer, 68);
      expect(q.accepts('68'), isTrue);
      expect(q.accepts(' 68 '), isTrue);
      expect(q.accepts('67'), isFalse);
      expect(q.accepts(''), isFalse);
      expect(q.accepts('altmış sekiz'), isFalse);
    });
  });

  group('ParentGateLogic', () {
    test('doğru cevap kapıyı açar ve sayacı sıfırlar', () async {
      final settings = _Settings()..gate = const ParentGateRecord(failures: 2);
      final logic = _logic(settings, _Ticker());
      final q = await logic.begin();
      expect(logic.failures, 2);

      final outcome = await logic.submit('${q.answer}');

      expect(outcome, isA<ParentGateOpened>());
      expect(settings.gate, ParentGateRecord.initial);
      expect(logic.question, isNull);
    });

    test('yanlış cevap sayılır, yeni soru gelir', () async {
      final settings = _Settings();
      final logic = _logic(settings, _Ticker());
      await logic.begin();

      final first = await logic.submit(_wrong(logic));
      expect(first, isA<ParentGateWrong>());
      expect((first as ParentGateWrong).attemptsLeft, 2);
      expect(settings.gate, const ParentGateRecord(failures: 1));
      expect(logic.question, isNotNull);

      final second = await logic.submit('');
      expect((second as ParentGateWrong).attemptsLeft, 1);
      expect(settings.gate.failures, 2);
    });

    test('3 yanlışta 30 sn bekleme; beklerken cevap sayılmaz', () async {
      final settings = _Settings();
      final ticker = _Ticker();
      final logic = _logic(settings, ticker);
      await logic.begin();
      await logic.submit(_wrong(logic));
      await logic.submit(_wrong(logic));

      final locked = await logic.submit(_wrong(logic));
      expect(locked, isA<ParentGateLocked>());
      expect(
        (locked as ParentGateLocked).remaining,
        ParentGateLogic.lockDuration,
      );
      expect(
        settings.gate,
        const ParentGateRecord(failures: 3, lockedOut: true),
      );
      expect(logic.isLocked, isTrue);

      ticker.now = const Duration(seconds: 10);
      expect(logic.remaining, const Duration(seconds: 20));
      // Doğru cevap bile bekleme sırasında kabul edilmez.
      final during = await logic.submit('${logic.question!.answer}');
      expect(during, isA<ParentGateLocked>());
      expect(
        (during as ParentGateLocked).remaining,
        const Duration(seconds: 20),
      );
      expect(await logic.refresh(), isNull);
    });

    test('bekleme bitince kilit kalkar, sayaç sıfırlanır', () async {
      final settings = _Settings();
      final ticker = _Ticker();
      final logic = _logic(settings, ticker);
      await logic.begin();
      for (var i = 0; i < 3; i++) {
        await logic.submit(_wrong(logic));
      }

      ticker.now = const Duration(seconds: 30);
      expect(logic.isLocked, isFalse);
      final fresh = await logic.refresh();
      expect(fresh, isNotNull);
      expect(settings.gate, ParentGateRecord.initial);
      expect(logic.failures, 0);

      final again = await logic.submit(_wrong(logic));
      expect((again as ParentGateWrong).attemptsLeft, 2);
    });

    test('kapı yeniden açılınca (aynı örnek) bekleme sıfırlanmaz', () async {
      final settings = _Settings();
      final ticker = _Ticker();
      final logic = _logic(settings, ticker);
      await logic.begin();
      for (var i = 0; i < 3; i++) {
        await logic.submit(_wrong(logic));
      }
      ticker.now = const Duration(seconds: 25);

      await logic.begin();

      expect(logic.remaining, const Duration(seconds: 5));
    });

    test('uygulama yeniden açılınca bekleme tam baştan başlar', () async {
      final settings = _Settings();
      final first = _logic(settings, _Ticker());
      await first.begin();
      for (var i = 0; i < 3; i++) {
        await first.submit(_wrong(first));
      }

      // Yeni süreç: monotonik saat sıfırdan başlar, kayıt "bekleme var" der.
      final ticker = _Ticker()..now = const Duration(seconds: 3);
      final second = _logic(settings, ticker, seed: 9);
      await second.begin();

      expect(second.isLocked, isTrue);
      expect(second.remaining, ParentGateLogic.lockDuration);
      ticker.now = const Duration(seconds: 32);
      expect(second.remaining, const Duration(seconds: 1));
      ticker.now = const Duration(seconds: 33);
      expect(second.isLocked, isFalse);
    });

    test('yanlış sayacı yeniden açılışta korunur', () async {
      final settings = _Settings();
      final first = _logic(settings, _Ticker());
      await first.begin();
      await first.submit(_wrong(first));
      await first.submit(_wrong(first));

      final second = _logic(settings, _Ticker(), seed: 3);
      await second.begin();
      expect(second.failures, 2);
      expect(await second.submit(_wrong(second)), isA<ParentGateLocked>());
    });

    test('her açılışta yeni soru seçilir', () async {
      final logic = _logic(_Settings(), _Ticker(), seed: 5);
      final questions = <ParentGateQuestion>{};
      for (var i = 0; i < 10; i++) {
        questions.add(await logic.begin());
      }
      expect(questions.length, greaterThan(1));
    });

    test('begin çağrılmadan gelen cevap için önce soru seçilir', () async {
      final settings = _Settings();
      final logic = _logic(settings, _Ticker());
      final outcome = await logic.submit('0');
      expect(outcome, isA<ParentGateWrong>());
      expect(logic.question, isNotNull);
    });

    test('kayıt dışında kişisel veri yok: toString çarpanları yazar', () {
      expect('${ParentGateQuestion(12, 3)}', 'ParentGateQuestion(12 × 3)');
    });
  });
}
