import 'package:ilim_server/src/avatar/avatar_config.dart';
import 'package:test/test.dart';

import '../../support/assistant_fixture.dart';
import '../../support/avatar_fixture.dart';

Matcher _fails(String code) => throwsA(
  isA<AvatarConfigException>().having((e) => e.code, 'code', code),
);

void main() {
  const keyed = {AvatarPasswords.consentSigningKey: kTestSigningKey};

  AvatarConfig parse({
    String runMode = 'test',
    Map<String, String> env = const {},
    Map<String, String> passwords = keyed,
    bool withToken = false,
  }) => testAvatarConfig(
    runMode: runMode,
    env: env,
    passwords: passwords,
    withToken: withToken,
  );

  test('gerçek trafik kilidi ve sürümler sabittir', () {
    expect(kAvatarRealTrafficCleared, isFalse);
    expect(kAvatarDisclosureVersion, 1);
    expect(kAvatarProcessingPolicyVersion, 1);
  });

  test('bilgilendirmede adı geçen sağlayıcılar', () {
    expect(kAvatarDisclosureProvidersByVersion[1], {
      'anthropic': 'Anthropic Claude',
      'fake': 'Sahte sağlayıcı (geliştirme)',
    });
    expect(
      isAvatarDisclosedProvider(id: 'gemini', displayName: 'Google Gemini'),
      isFalse,
    );
    expect(
      isAvatarDisclosedProvider(id: 'anthropic', displayName: 'Başka ad'),
      isFalse,
    );
  });

  test('operasyon sınırları (plan §8.5)', () {
    expect(AvatarLimits.perInstall.perMinute, 3);
    expect(AvatarLimits.perInstall.perDay, 20);
    expect(AvatarLimits.perIp.perMinute, 15);
    expect(AvatarLimits.perIp.perDay, 200);
    expect(AvatarLimits.concurrency, 2);
    expect(AvatarLimits.serverDeadline, const Duration(milliseconds: 8500));
    expect(AvatarLimits.connectTimeout, const Duration(milliseconds: 1500));
    expect(AvatarLimits.readTimeout, const Duration(seconds: 7));
    final config = parse();
    expect(config.dailyProviderCallLimit, 1000);
    expect(config.dailyTokenLimit, 1000000);
  });

  test('geliştirme ve testte varsayılan açık, uzakta kapalı', () {
    for (final mode in ['development', 'test']) {
      expect(parse(runMode: mode).enabled, isTrue);
    }
    for (final mode in ['staging', 'production', 'bilinmeyen']) {
      expect(parse(runMode: mode).enabled, isFalse);
    }
    expect(parse(env: {AvatarEnv.enabled: 'false'}).enabled, isFalse);
    expect(
      () => parse(env: {AvatarEnv.enabled: 'evet'}),
      _fails('enabled_invalid'),
    );
  });

  test('günlük sınırlar ortamdan; bozuk değer başlatmaz', () {
    final config = parse(
      env: {
        AvatarEnv.dailyProviderCallLimit: '5',
        AvatarEnv.dailyTokenLimit: '0',
      },
    );
    expect(config.dailyProviderCallLimit, 5);
    expect(config.dailyTokenLimit, 0);
    expect(
      () => parse(env: {AvatarEnv.dailyTokenLimit: '-1'}),
      _fails('daily_limit_invalid'),
    );
  });

  group('uzak kip kilitleri', () {
    for (final mode in ['staging', 'production', 'bilinmeyen']) {
      test('$mode: AVATAR_ENABLED=true sunucuyu başlatmaz', () {
        expect(
          () => parse(runMode: mode, env: {AvatarEnv.enabled: 'true'}),
          _fails('avatar_real_traffic_blocked'),
        );
        expect(
          () => parse(
            runMode: mode,
            env: {AvatarEnv.enabled: 'true'},
            passwords: const {},
          ),
          _fails('consent_key_missing'),
        );
      });
    }

    test('kısa anahtar uzakta başlatmaz (özellik kapalı olsa da)', () {
      expect(
        () => parse(
          runMode: 'production',
          passwords: const {AvatarPasswords.consentSigningKey: 'kisa'},
        ),
        _fails('consent_key_weak'),
      );
      expect(
        () => parse(
          runMode: 'production',
          passwords: const {
            AvatarPasswords.consentSigningKey: kTestSigningKey,
            AvatarPasswords.consentSigningKeyPrevious: 'kisa',
          },
        ),
        _fails('consent_key_weak'),
      );
    });

    test('avatar kapalı ve anahtarsız uzak sunucu başlar', () {
      final config = parse(runMode: 'production', passwords: const {});
      expect(config.enabled, isFalse);
      expect(config.signingKeys, isNull);
    });

    test('geliştirici belirteci uzakta başlatmaz', () {
      expect(
        () => parse(runMode: 'staging', withToken: true),
        _fails('dev_token_remote'),
      );
    });
  });

  group('imza anahtarı', () {
    test('en az 32 bayt: 31 kısa, 32 yeterli', () {
      AvatarConfig withKey(String key) =>
          parse(passwords: {AvatarPasswords.consentSigningKey: key});
      expect(withKey('a' * 31).signingKeys, isNull);
      expect(withKey('a' * 32).signingKeys, isNotNull);
      // Uzunluk bayt olarak sayılır ("ş" iki bayt).
      expect(withKey('ş' * 16).signingKeys, isNotNull);
    });

    test('yoksa ya da kısaysa geliştirmede anahtarsız (uç disabled)', () {
      expect(parse(passwords: const {}).signingKeys, isNull);
      expect(
        parse(
          passwords: const {
            AvatarPasswords.consentSigningKey: kTestSigningKey,
            AvatarPasswords.consentSigningKeyPrevious: 'kisa',
          },
        ).signingKeys,
        isNull,
      );
    });

    test('önceki anahtar okunur', () {
      final keys = parse(
        passwords: const {
          AvatarPasswords.consentSigningKey: kTestSigningKey2,
          AvatarPasswords.consentSigningKeyPrevious: kTestSigningKey,
        },
      ).signingKeys!;
      expect(keys.active, kTestSigningKey2);
      expect(keys.previous, kTestSigningKey);
    });

    test('başka parolayla paylaşılamaz', () {
      for (final other in [
        'serviceSecret',
        'database',
        'anthropicApiKey',
        'geminiApiKey',
        'selfhostedApiKey',
        'assistantDevAccessToken',
      ]) {
        expect(
          () => parse(passwords: {...keyed, other: kTestSigningKey}),
          _fails('consent_key_reused'),
          reason: other,
        );
      }
      expect(
        () => parse(
          withToken: true,
          passwords: const {
            AvatarPasswords.consentSigningKey: kTestDevToken,
          },
        ),
        _fails('consent_key_reused'),
      );
    });

    test('önceki anahtar etkinle aynı olamaz', () {
      expect(
        () => parse(
          passwords: const {
            AvatarPasswords.consentSigningKey: kTestSigningKey,
            AvatarPasswords.consentSigningKeyPrevious: kTestSigningKey,
          },
        ),
        _fails('consent_key_previous_same'),
      );
    });
  });

  test('kısa geliştirici belirteci başlatmaz', () {
    expect(
      () => parse(env: {'ASSISTANT_DEV_ACCESS_TOKEN': 'kisa'}),
      _fails('dev_token_weak'),
    );
  });

  test('toString ve hata iletisi gizli değer taşımaz', () {
    final config = parse(withToken: true);
    for (final text in ['$config', '${config.signingKeys}']) {
      expect(text, isNot(contains(kTestSigningKey)));
      expect(text, isNot(contains(kTestDevToken)));
    }
    expect(
      '${const AvatarConfigException('consent_key_weak')}',
      'AvatarConfigException(consent_key_weak)',
    );
  });
}
