import 'package:ilim_core/ilim_core.dart';
import 'package:test/test.dart';

void main() {
  final adult = AgeRules.forAge(35);
  final child = AgeRules.forAge(9);
  final guided = AgeRules.forAge(2);

  final custom = ProfileSettings(
    topics: SelectedTopics(const ['ilmihal.namaz']),
    difficulty: Difficulty.hard,
    count: 30,
    mode: QuizMode.relaxed,
    penalty: true,
  );

  group('varsayılanlar', () {
    test('Karışık, Orta, 10, Klasik, eksi kapalı, hatırla açık', () {
      expect(
        SettingsPolicy.defaultsFor(adult),
        ProfileSettings(
          topics: TopicSelection.mixed,
          difficulty: Difficulty.medium,
          count: 10,
          mode: QuizMode.classic,
          penalty: false,
          remember: true,
        ),
      );
    });

    test('1–3 yaşta süre kipi süresiz', () {
      final defaults = SettingsPolicy.defaultsFor(guided);
      expect(defaults.mode, QuizMode.untimed);
      expect(defaults.copyWith(mode: QuizMode.classic), ProfileSettings());
    });
  });

  group('hatırla tablosu (K3)', () {
    test('ilk kullanım: kayıt yoksa varsayılanlar, hatırla açık', () {
      final initial = SettingsPolicy.initialFor(rules: adult);
      expect(initial, SettingsPolicy.defaultsFor(adult));
      expect(initial.remember, isTrue);
      expect(SettingsPolicy.initialFor(rules: guided).mode, QuizMode.untimed);
    });

    test('hatırla açık: son kayıtlı ayarlar (konu dahil)', () {
      expect(SettingsPolicy.initialFor(rules: adult, stored: custom), custom);
    });

    test('hatırla kapalı: her oturumda varsayılanlar, tercih korunur', () {
      final stored = custom.copyWith(remember: false);
      final initial = SettingsPolicy.initialFor(rules: adult, stored: stored);
      expect(
        initial,
        SettingsPolicy.defaultsFor(adult).copyWith(remember: false),
      );
      expect(initial.topics, TopicSelection.mixed);
      expect(initial.remember, isFalse);
    });

    test('"bu tur için": tur ayarı kayda gitmez, kayıtlı ayar değişmez', () {
      final session = SettingsPolicy.initialFor(rules: adult, stored: custom);
      // Rehber kartındaki [Değiştir] yalnızca bu tur için bir kopya üretir.
      final roundOnly = session.copyWith(
        count: 50,
        difficulty: Difficulty.easy,
      );
      expect(roundOnly, isNot(session));
      // Kayıt yalnızca oturum ayarı üzerinden yapılır; tur kopyası verilmez.
      final persisted = SettingsPolicy.toPersist(
        current: session,
        rules: adult,
        stored: custom,
      );
      expect(persisted, custom);
      expect(
        SettingsPolicy.initialFor(rules: adult, stored: persisted),
        custom,
      );
    });
  });

  group('kayıt (toPersist)', () {
    test('hatırla açıkken ayarlar yazılır', () {
      final changed = custom.copyWith(count: 40);
      expect(
        SettingsPolicy.toPersist(
          current: changed,
          rules: adult,
          stored: custom,
        ),
        changed,
      );
    });

    test('hatırla kapalıyken yalnızca tercih yazılır, ayarlar dokunulmaz', () {
      final current = SettingsPolicy.defaultsFor(adult)
          .copyWith(count: 45, remember: false);
      final persisted = SettingsPolicy.toPersist(
        current: current,
        rules: adult,
        stored: custom,
      );
      expect(persisted, custom.copyWith(remember: false));
      expect(persisted.count, 30);
    });

    test('hatırla kapalıyken kayıt yoksa varsayılanlar ve kapalı tercih', () {
      final persisted = SettingsPolicy.toPersist(
        current: custom.copyWith(remember: false),
        rules: guided,
      );
      expect(
        persisted,
        SettingsPolicy.defaultsFor(guided).copyWith(remember: false),
      );
    });

    test('kapalı tercih kalıcıdır: yeniden açılışta da kapalı', () {
      final persisted = SettingsPolicy.toPersist(
        current: custom.copyWith(remember: false),
        rules: adult,
        stored: custom,
      );
      final reopened = SettingsPolicy.initialFor(
        rules: adult,
        stored: persisted,
      );
      expect(reopened.remember, isFalse);
      expect(
        reopened,
        SettingsPolicy.defaultsFor(adult).copyWith(remember: false),
      );
    });

    test('yeniden açınca son hatırlanan ayarlar döner', () {
      final off = SettingsPolicy.toPersist(
        current: custom.copyWith(remember: false),
        rules: adult,
        stored: custom,
      );
      final session = SettingsPolicy.initialFor(rules: adult, stored: off);
      final on = SettingsPolicy.toPersist(
        current: session.copyWith(remember: true),
        rules: adult,
        stored: off,
      );
      expect(on.remember, isTrue);
      expect(
        SettingsPolicy.initialFor(rules: adult, stored: on).remember,
        isTrue,
      );
    });
  });

  group('yaş kuralları', () {
    test('13 yaş altında eksi puan zorla kapalı', () {
      expect(SettingsPolicy.enforce(custom, child).penalty, isFalse);
      expect(SettingsPolicy.enforce(custom, adult).penalty, isTrue);
      expect(
        SettingsPolicy.initialFor(rules: child, stored: custom).penalty,
        isFalse,
      );
      expect(
        SettingsPolicy.toPersist(current: custom, rules: child).penalty,
        isFalse,
      );
      expect(
        SettingsPolicy.toPersist(
          current: custom.copyWith(remember: false),
          rules: child,
          stored: custom,
        ).penalty,
        isFalse,
      );
    });

    test('eksi puan kapalıysa ayar aynen döner', () {
      final settings = custom.copyWith(penalty: false);
      expect(
        identical(SettingsPolicy.enforce(settings, child), settings),
        isTrue,
      );
    });
  });
}
