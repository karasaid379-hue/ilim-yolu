import 'package:ilim_server/src/assistant/assistant_config.dart';
import 'package:ilim_server/src/assistant/llm/openai_compatible_provider.dart'
    show ResponseFormatMode, ThinkingStyle;
import 'package:test/test.dart';

/// B5 görev 5: yapılandırma ve başlangıç kilitleri (ADR 0022 §2, §6;
/// ADR 0023 §5; ADR 0024 §6, §10).
void main() {
  const token = 'gelistirici-belirteci-0123456789abcdef';

  AssistantConfig parse(
    String mode, [
    Map<String, String> env = const {},
    Map<String, String> passwords = const {},
  ]) => AssistantConfig.parse(
    runMode: mode,
    environment: env,
    password: (key) => passwords[key],
  );

  Matcher failsWith(String code) => throwsA(
    isA<AssistantConfigException>().having((e) => e.code, 'code', code),
  );

  const geminiKey = {AssistantPasswords.geminiApiKey: 'sahte-anahtar'};

  test('yayın engeli sabiti kapalı (ADR 0022 §6)', () {
    expect(kGeminiProductionCleared, isFalse);
    expect(kGeminiModelId, 'gemini-4-hydrogen');
  });

  group('geliştirme sağlayıcı bekleme süresi', () {
    test('geliştirmede kabul edilir, varsayılan null', () {
      expect(parse('development').devProviderTimeout, isNull);
      expect(
        parse('development', {
          AssistantEnv.devProviderTimeoutMs: '45000',
        }).devProviderTimeout,
        const Duration(seconds: 45),
      );
    });

    test('staging ve production\'da sunucuyu başlatmaz', () {
      for (final mode in ['staging', 'production', 'bilinmeyen']) {
        expect(
          () => parse(mode, {AssistantEnv.devProviderTimeoutMs: '45000'}),
          failsWith('dev_timeout_remote'),
          reason: mode,
        );
      }
    });

    test('geçersiz değerler reddedilir', () {
      for (final bad in ['abc', '999', '120001', '-5', '1e4', '0']) {
        expect(
          () => parse('development', {AssistantEnv.devProviderTimeoutMs: bad}),
          failsWith('dev_timeout_invalid'),
          reason: bad,
        );
      }
    });
  });

  group('selfhosted düşünme biçimi', () {
    const base = {
      AssistantEnv.provider: 'selfhosted',
      AssistantEnv.selfHostedBaseUrl: 'https://api.groq.com/openai',
      AssistantEnv.selfHostedModel: 'qwen/qwen3.8-27b',
    };
    test('varsayılan chat_template; reasoning_effort kabul edilir', () {
      expect(
        parse('development', base).selfHostedThinkingStyle,
        ThinkingStyle.chatTemplate,
      );
      expect(
        parse('development', {
          ...base,
          AssistantEnv.selfHostedThinkingStyle: 'reasoning_effort',
        }).selfHostedThinkingStyle,
        ThinkingStyle.reasoningEffort,
      );
    });
    test('strict şema ayarı: varsayılan true, false kabul, geçersiz hata', () {
      expect(parse('development', base).selfHostedStrictSchema, isTrue);
      expect(
        parse('development', {
          ...base,
          AssistantEnv.selfHostedStrictSchema: 'false',
        }).selfHostedStrictSchema,
        isFalse,
      );
      expect(
        () => parse('development', {
          ...base,
          AssistantEnv.selfHostedStrictSchema: 'x',
        }),
        failsWith('selfhosted_strict_schema_invalid'),
      );
    });
    test('response_format: varsayılan json_schema, json_object kabul, geçersiz hata', () {
      expect(
        parse('development', base).selfHostedResponseFormat,
        ResponseFormatMode.jsonSchema,
      );
      expect(
        parse('development', {
          ...base,
          AssistantEnv.selfHostedResponseFormat: 'json_object',
        }).selfHostedResponseFormat,
        ResponseFormatMode.jsonObject,
      );
      expect(
        () => parse('development', {
          ...base,
          AssistantEnv.selfHostedResponseFormat: 'x',
        }),
        failsWith('selfhosted_response_format_invalid'),
      );
    });
    test('bilinmeyen biçim sunucuyu başlatmaz', () {
      expect(
        () => parse('development', {
          ...base,
          AssistantEnv.selfHostedThinkingStyle: 'x',
        }),
        failsWith('selfhosted_thinking_style_invalid'),
      );
    });
  });

  group('caseTolerantPassword (Windows ortam adı büyük harf)', () {
    test('önce tam anahtar, yoksa büyük harfli anahtar', () {
      final lookup = caseTolerantPassword(
        (key) => const {'GEMINIAPIKEY': 'ortam', 'other': 'dosya'}[key],
      );
      expect(lookup(AssistantPasswords.geminiApiKey), 'ortam');
      expect(lookup('other'), 'dosya');
      expect(lookup('missing'), isNull);
    });

    test('tam anahtar varsa o kazanır', () {
      final lookup = caseTolerantPassword(
        (key) => const {'geminiApiKey': 'tam', 'GEMINIAPIKEY': 'buyuk'}[key],
      );
      expect(lookup(AssistantPasswords.geminiApiKey), 'tam');
    });

    test('gemini yapılandırması büyük harfli ortam anahtarıyla başlar', () {
      final config = AssistantConfig.parse(
        runMode: 'development',
        environment: const {
          'ASSISTANT_PROVIDER': 'gemini',
          'GEMINI_TIER': 'free',
        },
        password: caseTolerantPassword(
          (key) => const {'GEMINIAPIKEY': 'sahte-anahtar'}[key],
        ),
      );
      expect(config.provider, AssistantProviderId.gemini);
    });
  });

  group('varsayılanlar', () {
    test('geliştirme ve test: açık, sahte sağlayıcı, harcama 0', () {
      for (final mode in ['development', 'test']) {
        final config = parse(mode);
        expect(config.enabled, isTrue, reason: mode);
        expect(config.provider, AssistantProviderId.fake, reason: mode);
        expect(config.effectiveSpendLimitNanoUsd, 0);
        expect(config.devAccessToken, isNull);
        expect(config.isRemote, isFalse);
      }
    });

    test('staging ve production: varsayılan kapalı, sağlayıcı yok', () {
      for (final mode in ['staging', 'production']) {
        final config = parse(mode);
        expect(config.enabled, isFalse, reason: mode);
        expect(config.provider, AssistantProviderId.none, reason: mode);
        expect(config.isRemote, isTrue);
      }
    });

    test('B5_DAILY_SPEND_LIMIT_USD varsayılanı 0', () {
      expect(parse('staging').dailySpendLimitNanoUsd, 0);
      expect(parse('staging').effectiveSpendLimitNanoUsd, 0);
    });

    test('tanınmayan kip uzak sayılır (sıkı taraf)', () {
      expect(AssistantConfig.isRemoteMode('qa'), isTrue);
      expect(
        () => parse('qa', {AssistantEnv.provider: 'fake'}),
        failsWith('fake_provider_remote'),
      );
    });
  });

  group('başlangıç kilitleri: sunucu başlamaz', () {
    test('sahte sağlayıcı staging ve production\'da yasak', () {
      for (final mode in ['staging', 'production']) {
        expect(
          () => parse(mode, {AssistantEnv.provider: 'fake'}),
          failsWith('fake_provider_remote'),
          reason: mode,
        );
      }
    });

    test('GEMINI_TIER=free staging ve production\'da yasak', () {
      expect(
        () => parse(
          'staging',
          {AssistantEnv.provider: 'gemini', AssistantEnv.geminiTier: 'free'},
          geminiKey,
        ),
        failsWith('gemini_free_tier_remote'),
      );
      expect(
        () => parse(
          'production',
          {AssistantEnv.provider: 'gemini', AssistantEnv.geminiTier: 'free'},
          geminiKey,
        ),
        failsWith('gemini_free_tier_remote'),
      );
      // Sağlayıcı Gemini olmasa da ücretsiz katman bildirimi uzakta kabul edilmez.
      expect(
        () => parse('staging', {AssistantEnv.geminiTier: 'free'}),
        failsWith('gemini_free_tier_remote'),
      );
    });

    test('production + gemini (ücretli) yayın engeli nedeniyle başlamaz', () {
      expect(
        () => parse(
          'production',
          {AssistantEnv.provider: 'gemini', AssistantEnv.geminiTier: 'paid'},
          geminiKey,
        ),
        failsWith('gemini_production_blocked'),
      );
    });

    test('tanınmayan uzak kip + gemini de kilitli; staging kilit dışı', () {
      for (final mode in ['prod', 'canli', 'production-eu']) {
        expect(
          () => parse(
            mode,
            {AssistantEnv.provider: 'gemini', AssistantEnv.geminiTier: 'paid'},
            geminiKey,
          ),
          failsWith('gemini_production_blocked'),
          reason: mode,
        );
      }
      final staging = parse(
        'staging',
        {AssistantEnv.provider: 'gemini', AssistantEnv.geminiTier: 'paid'},
        geminiKey,
      );
      expect(staging.provider, AssistantProviderId.gemini);
    });

    test('staging + gemini ücretli katman kabul edilir', () {
      final config = parse(
        'staging',
        {
          AssistantEnv.enabled: 'true',
          AssistantEnv.provider: 'gemini',
          AssistantEnv.geminiTier: 'paid',
        },
        geminiKey,
      );
      expect(config.provider, AssistantProviderId.gemini);
      expect(config.geminiTier, GeminiTier.paid);
    });

    test(
      'geliştirici belirteci staging ya da production\'da tanımlıysa başlamaz',
      () {
        for (final mode in ['staging', 'production']) {
          expect(
            () => parse(mode, {AssistantEnv.devAccessToken: token}),
            failsWith('dev_token_remote'),
            reason: '$mode (ortam)',
          );
          expect(
            () => parse(mode, const {}, {
              AssistantPasswords.devAccessToken: token,
            }),
            failsWith('dev_token_remote'),
            reason: '$mode (passwords.yaml)',
          );
        }
      },
    );

    test('geliştirmede belirteç kabul edilir; kısa belirteç reddedilir', () {
      expect(
        parse('development', {
          AssistantEnv.devAccessToken: token,
        }).devAccessToken,
        token,
      );
      expect(
        parse('development', const {}, {
          AssistantPasswords.devAccessToken: token,
        }).devAccessToken,
        token,
      );
      expect(
        () => parse('development', {AssistantEnv.devAccessToken: 'kisa'}),
        failsWith('dev_token_weak'),
      );
    });

    test('Gemini için katman zorunlu ve geçerli olmalı', () {
      expect(
        () =>
            parse('development', {AssistantEnv.provider: 'gemini'}, geminiKey),
        failsWith('gemini_tier_invalid'),
      );
      expect(
        () => parse(
          'development',
          {AssistantEnv.provider: 'gemini', AssistantEnv.geminiTier: 'gold'},
          geminiKey,
        ),
        failsWith('gemini_tier_invalid'),
      );
    });

    test('Gemini anahtarı yoksa başlamaz', () {
      expect(
        () => parse('development', {
          AssistantEnv.provider: 'gemini',
          AssistantEnv.geminiTier: 'free',
        }),
        failsWith('gemini_key_missing'),
      );
    });

    test('bozuk değerler', () {
      expect(
        () => parse('development', {AssistantEnv.enabled: 'evet'}),
        failsWith('enabled_invalid'),
      );
      expect(
        () => parse('development', {AssistantEnv.provider: 'openai'}),
        failsWith('provider_invalid'),
      );
      expect(
        () => parse('development', {AssistantEnv.provider: 'Selfhosted'}),
        failsWith('provider_invalid'),
      );
      expect(
        () => parse('development', {AssistantEnv.dailySpendLimitUsd: '-1'}),
        failsWith('spend_limit_invalid'),
      );
      expect(
        () => parse('development', {AssistantEnv.devSpendLimitUsd: '1,5'}),
        failsWith('spend_limit_invalid'),
      );
    });

    test('hata kodu ve toString değer içermez', () {
      try {
        parse('production', {AssistantEnv.devAccessToken: token});
        fail('beklenen hata yok');
      } on AssistantConfigException catch (e) {
        expect(e.toString(), isNot(contains(token)));
      }
      final config = parse('development', {AssistantEnv.devAccessToken: token});
      expect(config.toString(), isNot(contains(token)));
    });
  });

  group('ücretsiz katman sayaç sınırları (ADR 0024 §6)', () {
    test('varsayılan 300 çağrı ve 1.000.000 token', () {
      final config = parse('development');
      expect(config.freeDailyRequestLimit, 300);
      expect(config.freeDailyTokenLimit, 1000000);
    });

    test('ortam değişkeniyle değişir', () {
      final config = parse('development', {
        AssistantEnv.freeDailyRequestLimit: '50',
        AssistantEnv.freeDailyTokenLimit: '20000',
      });
      expect(config.freeDailyRequestLimit, 50);
      expect(config.freeDailyTokenLimit, 20000);
    });

    test('bozuk değer sunucuyu başlatmaz', () {
      for (final bad in ['-1', '1.5', 'çok', '1e6']) {
        expect(
          () => parse('development', {AssistantEnv.freeDailyRequestLimit: bad}),
          failsWith('free_limit_invalid'),
          reason: bad,
        );
        expect(
          () => parse('development', {AssistantEnv.freeDailyTokenLimit: bad}),
          failsWith('free_limit_invalid'),
          reason: bad,
        );
      }
    });
  });

  group('harcama tavanı', () {
    test(
      'geliştirmede B5_DEV_SPEND_LIMIT_USD, uzakta B5_DAILY_SPEND_LIMIT_USD',
      () {
        final dev = parse('development', {
          AssistantEnv.devSpendLimitUsd: '0.25',
          AssistantEnv.dailySpendLimitUsd: '9',
        });
        expect(dev.effectiveSpendLimitNanoUsd, 250000000);
        final staging = parse('staging', {
          AssistantEnv.devSpendLimitUsd: '0.25',
          AssistantEnv.dailySpendLimitUsd: '9',
        });
        expect(staging.effectiveSpendLimitNanoUsd, 9000000000);
      },
    );

    test('parseUsdToNano kayan nokta kullanmadan çevirir', () {
      expect(parseUsdToNano('0'), 0);
      expect(parseUsdToNano('1.5'), 1500000000);
      expect(parseUsdToNano('0.000000001'), 1);
      expect(parseUsdToNano('12.345'), 12345000000);
      expect(parseUsdToNano('-1'), isNull);
      expect(parseUsdToNano('1e3'), isNull);
      expect(parseUsdToNano('0.0000000001'), isNull);
    });
  });

  group('kendi sunucumuzdaki açık model (ADR 0025)', () {
    Map<String, String> selfhosted([Map<String, String> extra = const {}]) => {
      AssistantEnv.provider: 'selfhosted',
      ...extra,
    };
    const local = {AssistantEnv.selfHostedBaseUrl: 'http://localhost:8000'};
    const remoteUrl = {
      AssistantEnv.selfHostedBaseUrl: 'https://gpu.example.invalid',
    };

    test('production kilidi sabiti kapalı; varsayılan model', () {
      expect(kSelfHostedProductionCleared, isFalse);
      expect(kSelfHostedDefaultModelId, 'Qwen/Qwen3.8-27B');
      expect(AssistantEnv.selfHostedBaseUrl, 'SELFHOSTED_BASE_URL');
      expect(AssistantEnv.selfHostedModel, 'SELFHOSTED_MODEL');
      expect(
        AssistantEnv.selfHostedDisableThinking,
        'SELFHOSTED_DISABLE_THINKING',
      );
      expect(AssistantPasswords.selfHostedApiKey, 'selfhostedApiKey');
    });

    test('varsayılanlar: model Qwen3.8-27B, düşünme kapalı, katman yok', () {
      final config = parse('development', selfhosted(local));
      expect(config.provider, AssistantProviderId.selfhosted);
      expect(config.selfHostedBaseUrl, Uri.parse('http://localhost:8000'));
      expect(config.selfHostedModel, 'Qwen/Qwen3.8-27B');
      expect(config.selfHostedDisableThinking, isTrue);
      expect(config.geminiTier, isNull);
      expect(config.toString(), contains('Qwen/Qwen3.8-27B'));
    });

    test('model ve düşünme ayarı ortamdan', () {
      final config = parse(
        'test',
        selfhosted({
          ...local,
          AssistantEnv.selfHostedModel: 'qwen3.8-27b-awq',
          AssistantEnv.selfHostedDisableThinking: 'false',
        }),
      );
      expect(config.selfHostedModel, 'qwen3.8-27b-awq');
      expect(config.selfHostedDisableThinking, isFalse);
    });

    test('anahtar isteğe bağlı: yokken de başlar', () {
      expect(
        parse('development', selfhosted(local)).provider,
        AssistantProviderId.selfhosted,
      );
    });

    test('adres zorunlu', () {
      expect(
        () => parse('development', selfhosted()),
        failsWith('selfhosted_base_url_missing'),
      );
      expect(
        () => parse(
          'staging',
          selfhosted({AssistantEnv.selfHostedBaseUrl: '  '}),
        ),
        failsWith('selfhosted_base_url_missing'),
      );
    });

    test('bozuk adres', () {
      for (final bad in [
        'gpu.example.invalid',
        '/v1/chat/completions',
        'ftp://gpu.example.invalid',
        'https://',
        'https://kullanici:parola@gpu.example.invalid',
        'https://gpu.example.invalid?anahtar=1',
        'https://gpu.example.invalid#parca',
        'https://gpu.example.invalid/v1',
        'https://gpu.example.invalid/v1/',
        'https://gpu.example.invalid/qwen/v1',
      ]) {
        expect(
          () => parse(
            'development',
            selfhosted({AssistantEnv.selfHostedBaseUrl: bad}),
          ),
          failsWith('selfhosted_base_url_invalid'),
          reason: bad,
        );
      }
    });

    test('geliştirme ve testte http yalnız localhost ve 127.0.0.1', () {
      for (final mode in ['development', 'test']) {
        for (final url in [
          'http://localhost:8000',
          'http://127.0.0.1:8080/',
          'http://LOCALHOST:8000',
          'https://gpu.example.invalid',
          'https://gpu.example.invalid:8443/qwen',
        ]) {
          expect(
            parse(
              mode,
              selfhosted({AssistantEnv.selfHostedBaseUrl: url}),
            ).selfHostedBaseUrl,
            Uri.parse(url),
            reason: '$mode $url',
          );
        }
        for (final url in [
          'http://gpu.example.invalid',
          'http://203.0.113.5:8000',
          'http://10.0.0.2',
          'http://[::1]:8000',
        ]) {
          expect(
            () =>
                parse(mode, selfhosted({AssistantEnv.selfHostedBaseUrl: url})),
            failsWith('selfhosted_base_url_insecure'),
            reason: '$mode $url',
          );
        }
      }
    });

    test('staging: yalnız https', () {
      final config = parse(
        'staging',
        selfhosted({AssistantEnv.enabled: 'true', ...remoteUrl}),
      );
      expect(config.provider, AssistantProviderId.selfhosted);
      expect(config.enabled, isTrue);
      for (final url in [
        'http://localhost:8000',
        'http://127.0.0.1:8000',
        'http://gpu.example.invalid',
      ]) {
        expect(
          () => parse(
            'staging',
            selfhosted({AssistantEnv.selfHostedBaseUrl: url}),
          ),
          failsWith('selfhosted_base_url_insecure'),
          reason: url,
        );
      }
    });

    test('production ve tanınmayan uzak kipte başlamaz (kilit adres '
        'denetiminden önce)', () {
      for (final mode in ['production', 'prod', 'canli']) {
        expect(
          () => parse(mode, selfhosted(remoteUrl)),
          failsWith('selfhosted_production_blocked'),
          reason: mode,
        );
        expect(
          () => parse(mode, selfhosted()),
          failsWith('selfhosted_production_blocked'),
          reason: '$mode (adres yok)',
        );
        expect(
          () => parse(
            mode,
            selfhosted({AssistantEnv.selfHostedBaseUrl: 'http://localhost'}),
          ),
          failsWith('selfhosted_production_blocked'),
          reason: '$mode (http)',
        );
      }
    });

    test('uzak kipte geliştirici belirteci yine yasak', () {
      expect(
        () => parse(
          'staging',
          selfhosted({...remoteUrl, AssistantEnv.devAccessToken: token}),
        ),
        failsWith('dev_token_remote'),
      );
    });

    test('model kimliği biçimi ve bilgilendirmedeki model ailesi', () {
      for (final bad in ['Qwen 3.8', 'qwen\\n', 'qwen;rm', 'q' * 129]) {
        expect(
          () => parse(
            'development',
            selfhosted({...local, AssistantEnv.selfHostedModel: bad}),
          ),
          failsWith('selfhosted_model_invalid'),
          reason: bad,
        );
      }
      // Boş değer: varsayılan model.
      expect(
        parse(
          'development',
          selfhosted({...local, AssistantEnv.selfHostedModel: '  '}),
        ).selfHostedModel,
        kSelfHostedDefaultModelId,
      );
      // Bilgilendirme "İlim Yolu sunucusu (Qwen)" der: başka model ailesi
      // yeni bilgilendirme sürümü ister.
      for (final other in ['meta-llama/Llama-4-8B', 'ilim-model']) {
        expect(
          () => parse(
            'development',
            selfhosted({...local, AssistantEnv.selfHostedModel: other}),
          ),
          failsWith('selfhosted_model_not_disclosed'),
          reason: other,
        );
      }
    });

    test('düşünme ayarı yalnız true/false', () {
      expect(
        () => parse(
          'development',
          selfhosted({
            ...local,
            AssistantEnv.selfHostedDisableThinking: 'hayır',
          }),
        ),
        failsWith('selfhosted_thinking_invalid'),
      );
    });

    test('sağlayıcı selfhosted değilse SELFHOSTED_* yok sayılır', () {
      final config = parse('development', {
        AssistantEnv.selfHostedBaseUrl: 'http://gpu.example.invalid',
        AssistantEnv.selfHostedModel: 'baska model',
      });
      expect(config.provider, AssistantProviderId.fake);
      expect(config.selfHostedBaseUrl, isNull);
      expect(config.selfHostedModel, isNull);
    });

    test('hata kodu adres ya da anahtar içermez', () {
      try {
        parse(
          'production',
          selfhosted({
            AssistantEnv.selfHostedBaseUrl: 'https://gizli-host.invalid',
          }),
          {AssistantPasswords.selfHostedApiKey: 'gizli-anahtar'},
        );
        fail('beklenen hata yok');
      } on AssistantConfigException catch (e) {
        expect(e.toString(), isNot(contains('gizli')));
      }
      final config = parse(
        'development',
        selfhosted(local),
        {AssistantPasswords.selfHostedApiKey: 'gizli-anahtar'},
      );
      expect(config.toString(), isNot(contains('gizli-anahtar')));
      expect(config.toString(), isNot(contains('localhost')));
    });
  });

  test('güvenilir vekiller virgülle ayrılır', () {
    final config = parse('development', {
      AssistantEnv.trustedProxies: ' 10.0.0.1, 10.0.0.2 ,,',
    });
    expect(config.trustedProxies, {'10.0.0.1', '10.0.0.2'});
  });

  group('Claude (ADR 0026)', () {
    const key = {AssistantPasswords.anthropicApiKey: 'sahte-anahtar'};
    const claude = {AssistantEnv.provider: 'anthropic'};

    test('kilit sabiti kapalı; model sabit; adlar', () {
      expect(kAnthropicProductionCleared, isFalse);
      expect(kAnthropicModelId, 'claude-haiku-5-5');
      expect(AssistantPasswords.anthropicApiKey, 'anthropicApiKey');
      expect(
        AssistantEnv.anthropicDisableThinking,
        'ANTHROPIC_DISABLE_THINKING',
      );
    });

    test('geliştirme ve testte başlar; düşünme açık, harcama 0', () {
      for (final mode in ['development', 'test']) {
        final config = parse(mode, claude, key);
        expect(config.provider, AssistantProviderId.anthropic, reason: mode);
        expect(config.anthropicDisableThinking, isFalse);
        expect(config.effectiveSpendLimitNanoUsd, 0);
        expect(config.geminiTier, isNull);
      }
    });

    test('staging, production ve tanınmayan kipte başlamaz', () {
      for (final mode in ['staging', 'production', 'bilinmeyen']) {
        for (final passwords in [key, const <String, String>{}]) {
          expect(
            () => parse(mode, claude, passwords),
            failsWith('anthropic_production_blocked'),
            reason: mode,
          );
        }
      }
    });

    test('anahtar zorunlu', () {
      expect(
        () => parse('development', claude),
        failsWith('anthropic_key_missing'),
      );
      expect(
        () => parse('development', claude, const {
          AssistantPasswords.anthropicApiKey: '  ',
        }),
        failsWith('anthropic_key_missing'),
      );
    });

    test('ANTHROPIC_DISABLE_THINKING: true, false; geçersiz hata', () {
      AssistantConfig withThinking(String value) => parse('development', {
        ...claude,
        AssistantEnv.anthropicDisableThinking: value,
      }, key);
      expect(withThinking('true').anthropicDisableThinking, isTrue);
      expect(withThinking('false').anthropicDisableThinking, isFalse);
      expect(
        () => withThinking('evet'),
        failsWith('anthropic_thinking_invalid'),
      );
    });

    test('geliştirme harcama tavanı ve bekleme süresi ortamdan', () {
      final config = parse('development', {
        ...claude,
        AssistantEnv.devSpendLimitUsd: '1',
        AssistantEnv.devProviderTimeoutMs: '30000',
      }, key);
      expect(config.effectiveSpendLimitNanoUsd, 1000000000);
      expect(config.devProviderTimeout, const Duration(seconds: 30));
    });
  });
}
