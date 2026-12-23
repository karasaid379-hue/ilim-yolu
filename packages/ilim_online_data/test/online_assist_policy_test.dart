import 'dart:io';

import 'package:ilim_online_contracts/ilim_online_contracts.dart';
import 'package:ilim_online_data/ilim_online_data.dart';
import 'package:test/test.dart';

/// 18+ politikası; sunucu politikasıyla dar olan (ADR 0023 §1, §2, §4).
void main() {
  const on = OnlineAssistSettings(
    enabled: true,
    acceptedDisclosureVersion: kClientDisclosureVersion,
    acceptedProviderName: kGeminiProviderDisplayName,
  );

  /// [provider] için onaylanmış, açık ayar.
  OnlineAssistSettings consented(
    String provider, {
    int version = kClientDisclosureVersion,
  }) => OnlineAssistSettings(
    enabled: true,
    acceptedDisclosureVersion: version,
    acceptedProviderName: provider,
  );

  AssistantPolicy server({
    bool enabled = true,
    String audience = kAssistantAudienceAdults18,
    int disclosure = kClientDisclosureVersion,
    String provider = 'Google Gemini',
  }) => AssistantPolicy(
    enabled: enabled,
    audience: audience,
    disclosureVersion: disclosure,
    providerDisplayName: provider,
    catalogVersion: 'a' * 64,
  );

  OnlineAssistDenial? decide(
    int? age, {
    OnlineAssistSettings settings = on,
    AssistantPolicy? policy,
    bool noServer = false,
    int clientVersion = kClientDisclosureVersion,
  }) => OnlineAssistPolicy.decide(
    age: age,
    settings: settings,
    server: noServer ? null : (policy ?? server()),
    clientVersion: clientVersion,
  ).denial;

  test('18 ve üstü, açık ve onaylı: izin', () {
    expect(decide(18), isNull);
    expect(decide(64), isNull);
  });

  test('18 altı kalıcı kapalı (1-3, fidan, filiz, genç, 15-17)', () {
    for (final age in [1, 3, 4, 6, 7, 10, 11, 14, 15, 17]) {
      expect(decide(age), OnlineAssistDenial.underAge, reason: '$age');
    }
  });

  test('yaşı bilinmeyen kapalı', () {
    expect(decide(null), OnlineAssistDenial.ageUnknown);
  });

  test('yetişkinde varsayılan kapalı; onaysız açılmaz', () {
    expect(
      decide(30, settings: OnlineAssistSettings.off),
      OnlineAssistDenial.notEnabled,
    );
    expect(
      decide(
        30,
        settings: const OnlineAssistSettings(
          enabled: true,
          acceptedDisclosureVersion: 0,
        ),
      ),
      OnlineAssistDenial.notEnabled,
    );
  });

  test('yerel karar sunucusuz verilir; 18 altında sunucu gerekmez', () {
    expect(
      OnlineAssistPolicy.localDecision(age: 12, settings: on).denial,
      OnlineAssistDenial.underAge,
    );
    expect(
      OnlineAssistPolicy.localDecision(age: 40, settings: on).isAllowed,
      isTrue,
    );
  });

  group('sunucu politikasıyla dar olan', () {
    test('sunucu yok ya da kapalı', () {
      expect(decide(30, noServer: true), OnlineAssistDenial.serverUnavailable);
      expect(
        decide(30, policy: server(enabled: false)),
        OnlineAssistDenial.serverDisabled,
      );
    });

    test('tanınmayan kitle kapalı', () {
      expect(
        decide(30, policy: server(audience: 'everyone')),
        OnlineAssistDenial.audienceUnsupported,
      );
      expect(
        decide(30, policy: server(audience: '')),
        OnlineAssistDenial.audienceUnsupported,
      );
    });

    test('sunucu daha geniş olsa da yerel 18+ uygulanır', () {
      // Sunucu bir gün daha geniş kitle bildirse de tanınmadıkça kapalıdır;
      // tanınan tek kitle adults18'dir.
      expect(OnlineAssistPolicy.audienceMinimumAge('adults18'), 18);
      expect(OnlineAssistPolicy.audienceMinimumAge('adults13'), isNull);
      expect(decide(17), OnlineAssistDenial.underAge);
    });

    test('bilgilendirme sürümü eski: yeniden onay', () {
      // Sürüm 1 ve 2 onayları sürüm 3'te eskidir (ADR 0025, ADR 0026):
      // sağlayıcı hangisi olursa olsun yeniden onay gerekir.
      for (final provider in [
        kGeminiProviderDisplayName,
        kSelfHostedProviderDisplayName,
        kAnthropicProviderDisplayName,
      ]) {
        for (final old in [1, 2]) {
          expect(
            decide(
              30,
              settings: consented(provider, version: old),
              policy: server(provider: provider),
            ),
            OnlineAssistDenial.disclosureOutdated,
            reason: '$provider, sürüm $old',
          );
        }
        expect(
          decide(
            30,
            settings: consented(provider),
            policy: server(provider: provider),
          ),
          isNull,
          reason: provider,
        );
      }
      // İstemci gelecekteki bir sürümü gösterebiliyorsa güncel onay da
      // eskir.
      const next = kClientDisclosureVersion + 1;
      expect(
        decide(
          30,
          policy: server(disclosure: next),
          clientVersion: next,
        ),
        OnlineAssistDenial.disclosureOutdated,
      );
      expect(
        decide(
          30,
          settings: const OnlineAssistSettings(
            enabled: true,
            acceptedDisclosureVersion: next,
            acceptedProviderName: kGeminiProviderDisplayName,
          ),
          policy: server(disclosure: next),
          clientVersion: next,
        ),
        isNull,
      );
    });

    test('istemcinin gösteremediği bilgilendirme: çağrı yok', () {
      expect(kClientDisclosureVersion, 3);
      expect(kClientDisclosedProviders, {
        'Google Gemini',
        'İlim Yolu sunucusu (Qwen)',
        'Anthropic Claude',
      });
      // Sunucu daha yeni bir sürüm bildiriyor: bu istemci o metni
      // gösteremez (onay hangi sürüm olursa olsun).
      const next = kClientDisclosureVersion + 1;
      expect(
        decide(30, policy: server(disclosure: next)),
        OnlineAssistDenial.disclosureUnsupported,
      );
      expect(
        decide(
          30,
          settings: const OnlineAssistSettings(
            enabled: true,
            acceptedDisclosureVersion: next,
            acceptedProviderName: kGeminiProviderDisplayName,
          ),
          policy: server(disclosure: next),
        ),
        OnlineAssistDenial.disclosureUnsupported,
      );
      // Eski sunucu (sürüm 1): bu istemcinin metni sürüm 3'tür, uyuşmaz.
      expect(
        decide(
          30,
          settings: const OnlineAssistSettings(
            enabled: true,
            acceptedDisclosureVersion: 1,
            acceptedProviderName: kGeminiProviderDisplayName,
          ),
          policy: server(disclosure: 1),
        ),
        OnlineAssistDenial.disclosureUnsupported,
      );
      // Sağlayıcının görünen adı istemcinin izin listesinde değil.
      expect(
        decide(30, policy: server(provider: 'Başka Sağlayıcı')),
        OnlineAssistDenial.disclosureUnsupported,
      );
      expect(
        decide(30, policy: server(provider: 'Qwen')),
        OnlineAssistDenial.disclosureUnsupported,
      );
      expect(
        decide(30, policy: server(provider: 'Sahte sağlayıcı (geliştirme)')),
        OnlineAssistDenial.disclosureUnsupported,
      );
      expect(clientSupportsDisclosure(server()), isTrue);
      expect(
        clientSupportsDisclosure(
          server(provider: kSelfHostedProviderDisplayName),
        ),
        isTrue,
      );
      expect(
        clientSupportsDisclosure(
          server(provider: kAnthropicProviderDisplayName),
        ),
        isTrue,
      );
    });

    test('bilgilendirme türü sağlayıcıya göre', () {
      expect(
        disclosureKindFor(kSelfHostedProviderDisplayName),
        DisclosureKind.selfHosted,
      );
      expect(
        disclosureKindFor(kGeminiProviderDisplayName),
        DisclosureKind.thirdPartyProvider,
      );
      expect(
        disclosureKindFor(kAnthropicProviderDisplayName),
        DisclosureKind.thirdPartyProvider,
      );
      expect(
        disclosureKindFor(kFakeProviderDisplayName),
        DisclosureKind.thirdPartyProvider,
      );
      // Benzer ama farklı ad kendi sunucumuz sayılmaz.
      expect(
        disclosureKindFor('İlim Yolu sunucusu'),
        DisclosureKind.thirdPartyProvider,
      );
    });

    test('sahte sağlayıcı yalnız debug listesinde', () {
      final fake = server(provider: kFakeProviderDisplayName);
      final debug = clientDisclosedProviders(debug: true);
      final release = clientDisclosedProviders(debug: false);
      expect(release, kClientDisclosedProviders);
      expect(release, {
        'Google Gemini',
        kSelfHostedProviderDisplayName,
        kAnthropicProviderDisplayName,
      });
      expect(debug, {
        'Google Gemini',
        kSelfHostedProviderDisplayName,
        kAnthropicProviderDisplayName,
        kFakeProviderDisplayName,
      });
      expect(clientSupportsDisclosure(fake, providers: release), isFalse);
      expect(clientSupportsDisclosure(fake, providers: debug), isTrue);
      final fakeConsent = consented(kFakeProviderDisplayName);
      expect(
        OnlineAssistPolicy.decide(
          age: 30,
          settings: fakeConsent,
          server: fake,
          providers: debug,
        ).isAllowed,
        isTrue,
      );
      expect(
        OnlineAssistPolicy.decide(
          age: 30,
          settings: fakeConsent,
          server: fake,
          providers: release,
        ).denial,
        OnlineAssistDenial.disclosureUnsupported,
      );
    });

    test('sahte sağlayıcının adı sunucudaki görünen adla aynı', () {
      // `dart test` paket klasöründen koşar.
      final config = File(
        '${Directory.current.parent.parent.path}/backend/ilim_server/lib/'
        'src/assistant/assistant_config.dart',
      ).readAsStringSync();
      expect(config, contains("'fake': '$kFakeProviderDisplayName'"));
    });

    test('sunucuyla uyuşma: bilgilendirme sürümü ve sağlayıcı adları', () {
      final config = File(
        '${Directory.current.parent.parent.path}/backend/ilim_server/lib/'
        'src/assistant/assistant_config.dart',
      ).readAsStringSync();
      expect(
        config,
        contains(
          'const int kAssistantDisclosureVersion = '
          '$kClientDisclosureVersion;',
        ),
      );
      expect(
        config,
        contains("'selfhosted': '$kSelfHostedProviderDisplayName'"),
      );
      expect(config, contains("'gemini': '$kGeminiProviderDisplayName'"));
      expect(config, contains("'anthropic': '$kAnthropicProviderDisplayName'"));
    });
  });

  // Yönetici kararı 2026-12-20: onay, onaylanan sağlayıcının görünen adıyla
  // saklanır; sunucunun sağlayıcısı değişirse onay eskir.
  group('onay sağlayıcıya bağlı', () {
    const providers = [
      kGeminiProviderDisplayName,
      kSelfHostedProviderDisplayName,
      kAnthropicProviderDisplayName,
    ];

    test('onaylanan sağlayıcı sunucununkiyle aynı: izin', () {
      for (final provider in providers) {
        expect(
          decide(
            30,
            settings: consented(provider),
            policy: server(provider: provider),
          ),
          isNull,
          reason: provider,
        );
        expect(
          OnlineAssistPolicy.consentMatches(
            consented(provider),
            server(provider: provider),
          ),
          isTrue,
          reason: provider,
        );
      }
    });

    test(
      'sunucunun sağlayıcısı değişti (aynı sürüm): bilgilendirme eskidi',
      () {
        for (final accepted in providers) {
          for (final current in providers.where((p) => p != accepted)) {
            expect(
              decide(
                30,
                settings: consented(accepted),
                policy: server(provider: current),
              ),
              OnlineAssistDenial.disclosureOutdated,
              reason: '$accepted → $current',
            );
            expect(
              OnlineAssistPolicy.consentMatches(
                consented(accepted),
                server(provider: current),
              ),
              isFalse,
            );
          }
        }
        // Ad birebir karşılaştırılır.
        expect(
          decide(
            30,
            settings: consented('İlim Yolu sunucusu'),
            policy: server(provider: kSelfHostedProviderDisplayName),
          ),
          OnlineAssistDenial.disclosureOutdated,
        );
      },
    );

    test('sağlayıcı adı saklanmamış eski kayıt hiçbir sağlayıcıyla eşleşmez '
        '(yeniden onay)', () {
      const legacy = OnlineAssistSettings(
        enabled: true,
        acceptedDisclosureVersion: kClientDisclosureVersion,
      );
      expect(legacy.acceptedProviderName, isNull);
      expect(legacy.hasConsent, isTrue);
      for (final provider in providers) {
        expect(
          decide(
            30,
            settings: legacy,
            policy: server(provider: provider),
          ),
          OnlineAssistDenial.disclosureOutdated,
          reason: provider,
        );
        expect(
          OnlineAssistPolicy.consentMatches(legacy, server(provider: provider)),
          isFalse,
        );
      }
    });

    test('sürüm eskiyse ad aynı olsa da eşleşmez', () {
      expect(
        OnlineAssistPolicy.consentMatches(
          consented(kGeminiProviderDisplayName, version: 1),
          server(),
        ),
        isFalse,
      );
    });

    test('yerel karar sağlayıcıya bakmaz (sunucu bilinmeden çağrı yok)', () {
      // Sağlayıcı yalnız sunucu politikasıyla karşılaştırılabilir; yerel
      // karar izin verse de çağrıdan önce `decide` sunucuyla denetler.
      expect(
        OnlineAssistPolicy.localDecision(
          age: 30,
          settings: const OnlineAssistSettings(
            enabled: true,
            acceptedDisclosureVersion: kClientDisclosureVersion,
          ),
        ).isAllowed,
        isTrue,
      );
    });
  });

  test('yaş 18 altına düşerse onay silinmeli', () {
    expect(OnlineAssistPolicy.mustRevoke(age: 17, settings: on), isTrue);
    expect(OnlineAssistPolicy.mustRevoke(age: null, settings: on), isTrue);
    expect(OnlineAssistPolicy.mustRevoke(age: 18, settings: on), isFalse);
    expect(
      OnlineAssistPolicy.mustRevoke(
        age: 12,
        settings: OnlineAssistSettings.off,
      ),
      isFalse,
    );
  });

  group('onay okunurken yaş yeniden denetlenir', () {
    test('readChecked: 18 altı ya da bilinmeyen yaşta onay silinir', () async {
      final store = MemoryOnlineAssistStore();
      await store.enable(
        'a',
        disclosureVersion: kClientDisclosureVersion,
        providerName: kGeminiProviderDisplayName,
      );
      expect(
        await OnlineAssistPolicy.readChecked(store, profileKey: 'a', age: 30),
        on,
      );
      expect(
        await OnlineAssistPolicy.readChecked(store, profileKey: 'a', age: 17),
        OnlineAssistSettings.off,
      );
      expect(await store.read('a'), OnlineAssistSettings.off);
      await store.enable(
        'b',
        disclosureVersion: kClientDisclosureVersion,
        providerName: kGeminiProviderDisplayName,
      );
      expect(
        await OnlineAssistPolicy.readChecked(store, profileKey: 'b', age: null),
        OnlineAssistSettings.off,
      );
      expect(await store.read('b'), OnlineAssistSettings.off);
    });

    test('revokeIneligible: etkin olmayan profiller dahil yalnız 18 altı ve '
        'yaşı bilinmeyenler silinir', () async {
      final store = MemoryOnlineAssistStore();
      for (final key in ['yetiskin', 'genc', 'bilinmiyor']) {
        await store.enable(
          key,
          disclosureVersion: kClientDisclosureVersion,
          providerName: kGeminiProviderDisplayName,
        );
      }
      final revoked = await OnlineAssistPolicy.revokeIneligible(store, [
        (profileKey: 'yetiskin', age: 40),
        (profileKey: 'genc', age: 16),
        (profileKey: 'bilinmiyor', age: null),
        (profileKey: 'hic-acmamis', age: 9),
      ]);
      expect(revoked, 2);
      expect(await store.read('yetiskin'), on);
      expect(await store.read('genc'), OnlineAssistSettings.off);
      expect(await store.read('bilinmiyor'), OnlineAssistSettings.off);
      // Ayarı olmayan profil için silme yazılmaz.
      expect(store.disableCount, 2);
    });
  });

  test('ageAllows', () {
    expect(OnlineAssistPolicy.ageAllows(null), isFalse);
    expect(OnlineAssistPolicy.ageAllows(17), isFalse);
    expect(OnlineAssistPolicy.ageAllows(18), isTrue);
  });
}
