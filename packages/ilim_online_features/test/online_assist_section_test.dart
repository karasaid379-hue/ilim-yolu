/// "Çevrimiçi anlama" bölümü, onay diyaloğu ve 18 altı kapısı
/// (ADR 0023 §1–§3). Ağ yoktur: taşıma sahte, çağrılar sayılır.
library;

import 'dart:async';

import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_features/module_api.dart';
import 'package:ilim_online_data/ilim_online_data.dart';
import 'package:ilim_online_features/ilim_online_features.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:material_ui/material_ui.dart';

import 'support/catalog.dart';
import 'support/online_harness.dart';

const _disclosure =
    'Yazdığın metin, otomatik güvenlik kontrollerinden sonra yapay zekâ '
    'sağlayıcısına gönderilebilir. Kişisel veya hassas bilgilerini yazma.';

const _selfHostedDisclosure =
    "Yazdığın metin, otomatik güvenlik kontrollerinden sonra İlim Yolu'nun "
    'kiraladığı bir sunucuda çalışan yapay zekâ modeline gönderilebilir; bir '
    'yapay zekâ şirketine gönderilmez. Kişisel veya hassas bilgilerini yazma.';

void main() {
  late FakeTransport transport;
  late MemoryOnlineAssistStore store;

  setUp(() {
    transport = FakeTransport();
    store = MemoryOnlineAssistStore();
  });

  Future<OnlineHarness> open(
    WidgetTester tester, {
    ModuleProfile? profile = adult,
    bool developerPreview = false,
    bool? debugBuild,
  }) => pumpOnline(
    tester,
    module: testModule(
      transport: transport,
      store: store,
      developerPreview: developerPreview,
      debugBuild: debugBuild,
    ),
    profile: profile,
  );

  Future<void> tapSwitch(WidgetTester tester) async {
    await tester.tap(find.byKey(onlineAssistSwitchKey));
    await tester.pumpAndSettle();
  }

  bool switchOn(WidgetTester tester) =>
      tester.widget<IySwitch>(find.byKey(onlineAssistSwitchKey)).value;

  group('18 altı: bölüm yok, ağ çağrısı yok', () {
    for (final age in [17, 15, 14, 10, 6, 3, 1]) {
      testWidgets('yaş $age', (tester) async {
        final profile = ModuleProfile(key: 'p$age', age: age);
        await open(tester, profile: profile);
        expect(find.byKey(onlineAssistSectionKey), findsNothing);
        expect(find.text('Çevrimiçi anlama'), findsNothing);
        expect(transport.calls, 0);
      });
    }

    testWidgets('profil yoksa bölüm yok', (tester) async {
      await open(tester, profile: null);
      expect(find.byKey(onlineAssistSectionKey), findsNothing);
      expect(transport.calls, 0);
    });

    testWidgets('yaş 18\'in altına inince saklı onay silinir', (tester) async {
      const profile = ModuleProfile(key: 'p1-1', age: 17);
      await store.enable(
        profile.key,
        disclosureVersion: kClientDisclosureVersion,
        providerName: kGeminiProviderDisplayName,
      );
      await open(tester, profile: profile);
      expect(find.byKey(onlineAssistSectionKey), findsNothing);
      expect(await store.read(profile.key), OnlineAssistSettings.off);
      expect(transport.calls, 0);
    });

    testWidgets('akış: 17 yaşında, saklı onay olsa da Rehber komutu sunucuya '
        'gitmez; sonuç kural sonucudur', (tester) async {
      const profile = ModuleProfile(key: 'p1-1', age: 17);
      await store.enable(
        profile.key,
        disclosureVersion: kClientDisclosureVersion,
        providerName: kGeminiProviderDisplayName,
      );
      final app = await open(tester, profile: profile);
      final parser = app.container.read(intentParserProvider);
      expect(parser.id, LlmIntentParser.parserId);
      final catalog = testCatalog();
      const text = 'Bana namazdan 20 soru sor';
      final result = await tester.runAsync(
        () => parser.parse(text, testContext(catalog)),
      );
      expect(result, RuleBasedIntentParser().parseText(text, catalog));
      expect(transport.calls, 0);
      expect(await store.read(profile.key), OnlineAssistSettings.off);
    });

    testWidgets('profil 18\'den 17\'ye düzenlenince bölüm kaybolur, onay '
        'silinir, sonraki komut sunucuya gitmez', (tester) async {
      await store.enable(
        adult.key,
        disclosureVersion: kClientDisclosureVersion,
        providerName: kGeminiProviderDisplayName,
      );
      final app = await open(tester);
      expect(find.byKey(onlineAssistSectionKey), findsOneWidget);
      app.setProfile(ModuleProfile(key: adult.key, age: 17));
      await tester.pumpAndSettle();
      expect(find.byKey(onlineAssistSectionKey), findsNothing);
      expect(await store.read(adult.key), OnlineAssistSettings.off);
      await tester.runAsync(
        () => app.container
            .read(intentParserProvider)
            .parse('Bana namazdan 20 soru sor', testContext(testCatalog())),
      );
      expect(transport.calls, 0);
    });
  });

  group('yetişkin profil', () {
    testWidgets('varsayılan kapalı; görüntülerken ağ çağrısı yok', (
      tester,
    ) async {
      final app = await open(tester);
      expect(find.text('Çevrimiçi anlama'), findsOneWidget);
      expect(
        find.text('Kapalı. Akıllı Rehber komutlarını yalnız bu cihazda anlar.'),
        findsOneWidget,
      );
      expect(switchOn(tester), isFalse);
      expect(transport.calls, 0);
      // Onaysız yetişkinde komut sunucuya gitmez.
      await tester.runAsync(
        () => app.container
            .read(intentParserProvider)
            .parse('Bana namazdan 20 soru sor', testContext(testCatalog())),
      );
      expect(transport.calls, 0);
    });

    testWidgets('açmak: politika → onay diyaloğu (onaylı metin, sağlayıcı, '
        'sağlayıcı incelemesi); Vazgeç kapalı bırakır', (tester) async {
      await open(tester);
      await tapSwitch(tester);
      expect(transport.policyCalls, 1);
      expect(find.byType(OnlineAssistConsentDialog), findsOneWidget);
      expect(find.text('Çevrimiçi anlama açılsın mı?'), findsOneWidget);
      expect(find.text(_disclosure), findsOneWidget);
      expect(
        find.text('Yapay zekâ sağlayıcısı: Google Gemini.'),
        findsOneWidget,
      );
      expect(
        find.text(
          'Google Gemini, kötüye kullanımı önlemek için gönderilen metni bir '
          'süre saklayabilir; sağlayıcının yetkili çalışanları bu metni '
          'inceleyebilir.',
        ),
        findsOneWidget,
      );
      expect(
        find.text(
          'Bu ayarı istediğin zaman Profil ekranından tek dokunuşla '
          'kapatabilirsin.',
        ),
        findsOneWidget,
      );
      // Mutlak güvence veren ifade yok.
      expect(find.textContaining('gitmez'), findsNothing);
      await tester.tap(find.byKey(onlineAssistCancelKey));
      await tester.pumpAndSettle();
      expect(find.byType(OnlineAssistConsentDialog), findsNothing);
      expect(switchOn(tester), isFalse);
      expect(await store.read(adult.key), OnlineAssistSettings.off);
    });

    testWidgets('diyalog dışına dokunmak onay sayılmaz', (tester) async {
      await open(tester);
      await tapSwitch(tester);
      await tester.tapAt(const Offset(5, 5));
      await tester.pumpAndSettle();
      expect(find.byType(OnlineAssistConsentDialog), findsNothing);
      expect(await store.read(adult.key), OnlineAssistSettings.off);
    });

    testWidgets('onaylayınca sunucunun bilgilendirme sürümüyle açılır; '
        'kapatmak tek dokunuştur', (tester) async {
      await open(tester);
      await tapSwitch(tester);
      await tester.tap(find.byKey(onlineAssistAcceptKey));
      await tester.pumpAndSettle();
      expect(
        await store.read(adult.key),
        const OnlineAssistSettings(
          enabled: true,
          acceptedDisclosureVersion: kClientDisclosureVersion,
          acceptedProviderName: kGeminiProviderDisplayName,
        ),
      );
      expect(switchOn(tester), isTrue);
      expect(
        find.text(
          'Açık. Yazdığın komutlar, otomatik güvenlik kontrollerinden sonra '
          'yapay zekâ sağlayıcısına gönderilebilir. Kişisel veya hassas '
          'bilgilerini yazma.',
        ),
        findsOneWidget,
      );

      transport.policyCalls = 0;
      await tapSwitch(tester);
      expect(find.byType(OnlineAssistConsentDialog), findsNothing);
      expect(transport.policyCalls, 0);
      expect(switchOn(tester), isFalse);
      expect(await store.read(adult.key), OnlineAssistSettings.off);
      expect(store.disableCount, 1);
    });

    testWidgets('açıkken Rehber komutu sunucuya gider (kontrol)', (
      tester,
    ) async {
      await store.enable(
        adult.key,
        disclosureVersion: kClientDisclosureVersion,
        providerName: kGeminiProviderDisplayName,
      );
      final app = await open(tester);
      expect(switchOn(tester), isTrue);
      await tester.runAsync(
        () => app.container
            .read(intentParserProvider)
            .parse('Bana namazdan 20 soru sor', testContext(testCatalog())),
      );
      expect(transport.parseCalls, 1);
    });

    testWidgets('politika alınamazsa açılmaz, not görünür, diyalog yok', (
      tester,
    ) async {
      transport.policyError = StateError('ağ yok');
      await open(tester);
      await tapSwitch(tester);
      expect(find.byType(OnlineAssistConsentDialog), findsNothing);
      expect(find.byKey(onlineAssistUnavailableKey), findsOneWidget);
      expect(
        find.text(
          'Çevrimiçi anlama şu anda açılamıyor. Akıllı Rehber bu cihazda '
          'çalışmaya devam eder.',
        ),
        findsOneWidget,
      );
      expect(switchOn(tester), isFalse);
      expect(await store.read(adult.key), OnlineAssistSettings.off);
    });

    for (final (name, change) in [
      (
        'sunucu kapalı',
        (FakeTransport t) => t.policyValue.copyWith(enabled: false),
      ),
      (
        'tanınmayan kitle',
        (FakeTransport t) => t.policyValue.copyWith(audience: 'adults21'),
      ),
      (
        'bilgilendirme sürümü yok',
        (FakeTransport t) => t.policyValue.copyWith(disclosureVersion: 0),
      ),
      // İstemci yalnız gösterebildiği bilgilendirme metnine onay alır
      // (kClientDisclosureVersion, kClientDisclosedProviders; ADR 0023 §2).
      (
        'sunucunun bilgilendirme sürümü istemcininkinden yeni',
        (FakeTransport t) => t.policyValue.copyWith(
          disclosureVersion: kClientDisclosureVersion + 1,
        ),
      ),
      (
        'sağlayıcı istemcinin izin listesinde değil',
        (FakeTransport t) =>
            t.policyValue.copyWith(providerDisplayName: 'Örnek Sağlayıcı'),
      ),
    ]) {
      testWidgets('politika izin vermezse açılmaz: $name', (tester) async {
        transport.policyValue = change(transport);
        await open(tester);
        await tapSwitch(tester);
        expect(find.byType(OnlineAssistConsentDialog), findsNothing);
        expect(find.byKey(onlineAssistUnavailableKey), findsOneWidget);
        expect(await store.read(adult.key), OnlineAssistSettings.off);
      });
    }

    testWidgets('sağlayıcı adı inceleme cümlesine de sunucudan gelir '
        '(izin listesindeki ad)', (tester) async {
      expect(kClientDisclosedProviders, contains('Google Gemini'));
      transport.policyValue = transport.policyValue.copyWith(
        providerDisplayName: 'Google Gemini',
      );
      await open(tester);
      await tapSwitch(tester);
      expect(
        find.text('Yapay zekâ sağlayıcısı: Google Gemini.'),
        findsOneWidget,
      );
      expect(
        find.textContaining('Google Gemini, kötüye kullanımı'),
        findsOneWidget,
      );
    });

    testWidgets('Gemini: üçüncü taraf metni ve inceleme cümlesi; kendi '
        'sunucumuzun metni yok', (tester) async {
      transport.policyValue = transport.policyValue.copyWith(
        providerDisplayName: kGeminiProviderDisplayName,
      );
      await open(tester);
      await tapSwitch(tester);
      expect(find.text(_disclosure), findsOneWidget);
      expect(find.text(_selfHostedDisclosure), findsNothing);
      expect(
        find.text(
          'Google Gemini, kötüye kullanımı önlemek için gönderilen metni bir '
          'süre saklayabilir; sağlayıcının yetkili çalışanları bu metni '
          'inceleyebilir.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('kendi sunucumuzdaki model (ADR 0025): metin bir yapay zekâ '
        'şirketine gönderilmez; inceleme cümlesi yok; onay sürüm 3', (
      tester,
    ) async {
      expect(
        kClientDisclosedProviders,
        contains(kSelfHostedProviderDisplayName),
      );
      transport.policyValue = transport.policyValue.copyWith(
        providerDisplayName: kSelfHostedProviderDisplayName,
      );
      await open(tester, debugBuild: false);
      await tapSwitch(tester);
      expect(find.byType(OnlineAssistConsentDialog), findsOneWidget);
      expect(find.text(_selfHostedDisclosure), findsOneWidget);
      expect(find.text(_disclosure), findsNothing);
      expect(
        find.text('Yapay zekâ sağlayıcısı: İlim Yolu sunucusu (Qwen).'),
        findsOneWidget,
      );
      expect(find.textContaining('kötüye kullanımı'), findsNothing);
      expect(find.textContaining('Google'), findsNothing);
      await tester.tap(find.byKey(onlineAssistAcceptKey));
      await tester.pumpAndSettle();
      expect(
        await store.read(adult.key),
        const OnlineAssistSettings(
          enabled: true,
          acceptedDisclosureVersion: 3,
          acceptedProviderName: kSelfHostedProviderDisplayName,
        ),
      );
    });

    testWidgets('Anthropic Claude (ADR 0026), yayın yapısı: üçüncü taraf '
        'metni, ad ve inceleme cümlesi; onay sürüm 3', (tester) async {
      transport.policyValue = transport.policyValue.copyWith(
        providerDisplayName: kAnthropicProviderDisplayName,
      );
      await open(tester, debugBuild: false);
      await tapSwitch(tester);
      expect(find.text(_disclosure), findsOneWidget);
      expect(find.text(_selfHostedDisclosure), findsNothing);
      expect(
        find.text('Yapay zekâ sağlayıcısı: Anthropic Claude.'),
        findsOneWidget,
      );
      expect(
        find.text(
          'Anthropic Claude, kötüye kullanımı önlemek için gönderilen metni '
          'bir süre saklayabilir; sağlayıcının yetkili çalışanları bu metni '
          'inceleyebilir.',
        ),
        findsOneWidget,
      );
      expect(find.textContaining('Google'), findsNothing);
      await tester.tap(find.byKey(onlineAssistAcceptKey));
      await tester.pumpAndSettle();
      expect(
        await store.read(adult.key),
        const OnlineAssistSettings(
          enabled: true,
          acceptedDisclosureVersion: 3,
          acceptedProviderName: kAnthropicProviderDisplayName,
        ),
      );
    });

    testWidgets('sürüm 1 onayı: Rehber komutu sunucuya gitmez, ayar kapanır; '
        'yeniden açmak yeni onay ister', (tester) async {
      await store.enable(
        adult.key,
        disclosureVersion: 1,
        providerName: kSelfHostedProviderDisplayName,
      );
      transport.policyValue = transport.policyValue.copyWith(
        providerDisplayName: kSelfHostedProviderDisplayName,
      );
      final app = await open(tester);
      const text = 'Bana namazdan 20 soru sor';
      final result = await tester.runAsync(
        () => app.container
            .read(intentParserProvider)
            .parse(text, testContext(testCatalog())),
      );
      expect(result, RuleBasedIntentParser().parseText(text, testCatalog()));
      expect(transport.parseCalls, 0);
      expect(await store.read(adult.key), OnlineAssistSettings.off);
      // Yeniden açmak diyaloğu yeniden gösterir.
      app.setProfile(const ModuleProfile(key: 'p-diger', age: 30));
      await tester.pumpAndSettle();
      app.setProfile(adult);
      await tester.pumpAndSettle();
      expect(switchOn(tester), isFalse);
      await tapSwitch(tester);
      expect(find.byType(OnlineAssistConsentDialog), findsOneWidget);
      expect(find.text(_selfHostedDisclosure), findsOneWidget);
    });

    testWidgets('izin listesinde olmayan sağlayıcının adı hiçbir yerde '
        'gösterilmez', (tester) async {
      transport.policyValue = transport.policyValue.copyWith(
        providerDisplayName: 'Örnek Sağlayıcı',
      );
      await open(tester);
      await tapSwitch(tester);
      expect(find.textContaining('Örnek Sağlayıcı'), findsNothing);
      expect(find.byType(OnlineAssistConsentDialog), findsNothing);
    });

    testWidgets('onay ve Vazgeç eşit ağırlıkta (ikisi de ikincil)', (
      tester,
    ) async {
      await open(tester);
      await tapSwitch(tester);
      for (final key in [onlineAssistAcceptKey, onlineAssistCancelKey]) {
        expect(
          tester.widget<IyButton>(find.byKey(key)).variant,
          IyButtonVariant.secondary,
        );
      }
      expect(
        tester.getSize(find.byKey(onlineAssistAcceptKey)),
        tester.getSize(find.byKey(onlineAssistCancelKey)),
      );
    });

    testWidgets('ayar okunmadan "Kapalı" yazmaz; anahtar devre dışı', (
      tester,
    ) async {
      final slow = SlowReadStore(store);
      await pumpOnline(
        tester,
        module: testModule(transport: transport, store: slow),
      );
      expect(find.text('Ayar okunuyor…'), findsOneWidget);
      expect(find.textContaining('Kapalı'), findsNothing);
      expect(find.textContaining('Açık.'), findsNothing);
      expect(
        tester.widget<IySwitch>(find.byKey(onlineAssistSwitchKey)).onChanged,
        isNull,
      );
      slow.gate.complete();
      await tester.pumpAndSettle();
      expect(find.text('Ayar okunuyor…'), findsNothing);
      expect(find.textContaining('Kapalı.'), findsOneWidget);
    });

    testWidgets('politika beklenirken bekleme notu duyurulur', (tester) async {
      final handle = tester.ensureSemantics();
      final gate = Completer<void>();
      transport.policyGate = gate;
      await open(tester);
      await tester.tap(find.byKey(onlineAssistSwitchKey));
      await tester.pump();
      final note = find.byKey(onlineAssistNoteKey);
      expect(tester.widget<Text>(note).data, 'Sunucu bilgisi alınıyor…');
      expect(tester.getSemantics(note), isSemantics(isLiveRegion: true));
      expect(
        tester.widget<IySwitch>(find.byKey(onlineAssistSwitchKey)).onChanged,
        isNull,
      );
      gate.complete();
      await tester.pumpAndSettle();
      expect(find.byType(OnlineAssistConsentDialog), findsOneWidget);
      handle.dispose();
    });

    testWidgets('profil değişince o profilin ayarı okunur', (tester) async {
      const other = ModuleProfile(key: 'p2-2', age: 40);
      await store.enable(
        other.key,
        disclosureVersion: kClientDisclosureVersion,
        providerName: kGeminiProviderDisplayName,
      );
      final app = await open(tester);
      expect(switchOn(tester), isFalse);
      app.setProfile(other);
      await tester.pumpAndSettle();
      expect(switchOn(tester), isTrue);
    });
  });

  // Yönetici kararı 2026-12-20: onay, onaylanan sağlayıcının görünen adıyla
  // saklanır; sunucunun sağlayıcısı değişirse ya da eski kayıtta ad yoksa
  // ayar "bilgilendirme eskidi" gibi kapanır ve yeniden onay ister.
  group('onay sağlayıcıya bağlı', () {
    const text = 'Bana namazdan 20 soru sor';

    Future<void> command(WidgetTester tester, OnlineHarness app) async {
      final result = await tester.runAsync(
        () => app.container
            .read(intentParserProvider)
            .parse(text, testContext(testCatalog())),
      );
      expect(result, RuleBasedIntentParser().parseText(text, testCatalog()));
    }

    /// Profil değiştirip geri dönerek bölümün ayarı yeniden okumasını sağlar.
    Future<void> reselect(WidgetTester tester, OnlineHarness app) async {
      app.setProfile(const ModuleProfile(key: 'p-diger', age: 30));
      await tester.pumpAndSettle();
      app.setProfile(adult);
      await tester.pumpAndSettle();
    }

    for (final (accepted, current) in [
      (kGeminiProviderDisplayName, kSelfHostedProviderDisplayName),
      (kSelfHostedProviderDisplayName, kGeminiProviderDisplayName),
      (kGeminiProviderDisplayName, kAnthropicProviderDisplayName),
      (kSelfHostedProviderDisplayName, kAnthropicProviderDisplayName),
    ]) {
      testWidgets('$accepted onayı, sunucu $current: komut sunucuya gitmez, '
          'ayar kapanır; diyalog yeni sağlayıcının metniyle açılır', (
        tester,
      ) async {
        await store.enable(
          adult.key,
          disclosureVersion: kClientDisclosureVersion,
          providerName: accepted,
        );
        transport.policyValue = transport.policyValue.copyWith(
          providerDisplayName: current,
        );
        final app = await open(tester, debugBuild: false);
        expect(switchOn(tester), isTrue);
        await command(tester, app);
        expect(transport.policyCalls, 1);
        expect(transport.parseCalls, 0);
        expect(await store.read(adult.key), OnlineAssistSettings.off);

        await reselect(tester, app);
        expect(switchOn(tester), isFalse);
        await tapSwitch(tester);
        expect(find.byType(OnlineAssistConsentDialog), findsOneWidget);
        expect(find.text('Yapay zekâ sağlayıcısı: $current.'), findsOneWidget);
        final selfHosted = current == kSelfHostedProviderDisplayName;
        expect(
          find.text(_selfHostedDisclosure),
          selfHosted ? findsOneWidget : findsNothing,
        );
        expect(
          find.text(_disclosure),
          selfHosted ? findsNothing : findsOneWidget,
        );
        expect(
          find.textContaining('kötüye kullanımı'),
          selfHosted ? findsNothing : findsOneWidget,
        );
        expect(find.textContaining(accepted), findsNothing);
        await tester.tap(find.byKey(onlineAssistAcceptKey));
        await tester.pumpAndSettle();
        expect(
          await store.read(adult.key),
          OnlineAssistSettings(
            enabled: true,
            acceptedDisclosureVersion: kClientDisclosureVersion,
            acceptedProviderName: current,
          ),
        );
        await command(tester, app);
        expect(transport.parseCalls, 1);
      });
    }

    testWidgets('sağlayıcı adı saklanmamış eski kayıt: komut sunucuya gitmez, '
        'ayar kapanır; yeniden açmak onay ister', (tester) async {
      final legacy = _LegacyRecordStore(store, adult.key);
      transport.policyValue = transport.policyValue.copyWith(
        providerDisplayName: kSelfHostedProviderDisplayName,
      );
      final app = await pumpOnline(
        tester,
        module: testModule(
          transport: transport,
          store: legacy,
          debugBuild: false,
        ),
      );
      expect(switchOn(tester), isTrue);
      expect((await legacy.read(adult.key)).acceptedProviderName, isNull);
      await command(tester, app);
      expect(transport.policyCalls, 1);
      expect(transport.parseCalls, 0);
      expect(await legacy.read(adult.key), OnlineAssistSettings.off);

      await reselect(tester, app);
      expect(switchOn(tester), isFalse);
      await tapSwitch(tester);
      expect(find.byType(OnlineAssistConsentDialog), findsOneWidget);
      expect(find.text(_selfHostedDisclosure), findsOneWidget);
      await tester.tap(find.byKey(onlineAssistAcceptKey));
      await tester.pumpAndSettle();
      expect(
        (await legacy.read(adult.key)).acceptedProviderName,
        kSelfHostedProviderDisplayName,
      );
      await command(tester, app);
      expect(transport.parseCalls, 1);
    });
  });

  // Yönetici kararı 2026-12-19: sahte sağlayıcının görünen adı izin
  // listesine yalnız debug yapısında girer.
  group('sahte sağlayıcı (yapı türüne göre)', () {
    setUp(() {
      transport.policyValue = transport.policyValue.copyWith(
        providerDisplayName: kFakeProviderDisplayName,
      );
    });

    testWidgets('debug yapısı: açılır, onay saklanır, komut sunucuya gider', (
      tester,
    ) async {
      expect(kDebugMode, isTrue, reason: 'flutter test debug koşar');
      final app = await open(tester);
      await tapSwitch(tester);
      expect(find.byType(OnlineAssistConsentDialog), findsOneWidget);
      expect(
        find.text('Yapay zekâ sağlayıcısı: $kFakeProviderDisplayName.'),
        findsOneWidget,
      );
      await tester.tap(find.byKey(onlineAssistAcceptKey));
      await tester.pumpAndSettle();
      expect(
        await store.read(adult.key),
        const OnlineAssistSettings(
          enabled: true,
          acceptedDisclosureVersion: kClientDisclosureVersion,
          acceptedProviderName: kFakeProviderDisplayName,
        ),
      );
      await tester.runAsync(
        () => app.container
            .read(intentParserProvider)
            .parse('Bana namazdan 20 soru sor', testContext(testCatalog())),
      );
      expect(transport.parseCalls, 1);
    });

    testWidgets('yayın/profil yapısı (debugBuild: false): açılamaz, onay '
        'saklanmaz', (tester) async {
      await open(tester, debugBuild: false);
      await tapSwitch(tester);
      expect(find.byType(OnlineAssistConsentDialog), findsNothing);
      expect(find.byKey(onlineAssistUnavailableKey), findsOneWidget);
      expect(find.textContaining(kFakeProviderDisplayName), findsNothing);
      expect(await store.read(adult.key), OnlineAssistSettings.off);
    });

    testWidgets('yayın/profil yapısı: saklı onay olsa da anlama ucu '
        'çağrılmaz', (tester) async {
      // Onay sahte sağlayıcı içindir (debug yapısında verilmiş); yayın
      // yapısının izin listesi onu yine kabul etmez.
      await store.enable(
        adult.key,
        disclosureVersion: kClientDisclosureVersion,
        providerName: kFakeProviderDisplayName,
      );
      final app = await open(tester, debugBuild: false);
      const text = 'Bana namazdan 20 soru sor';
      final result = await tester.runAsync(
        () => app.container
            .read(intentParserProvider)
            .parse(text, testContext(testCatalog())),
      );
      expect(transport.parseCalls, 0);
      expect(result, RuleBasedIntentParser().parseText(text, testCatalog()));
    });
  });

  group('geliştirici önizlemesi', () {
    testWidgets('kapalıyken bağlantı ve rota yok', (tester) async {
      final app = await open(tester);
      expect(find.byKey(onlineAssistDevPreviewKey), findsNothing);
      expect(app.module.routes, isEmpty);
      expect(app.module.parser.trace, isFalse);
    });

    testWidgets('açıkken (debug) son çözümlemenin izi görünür', (tester) async {
      await store.enable(
        adult.key,
        disclosureVersion: kClientDisclosureVersion,
        providerName: kGeminiProviderDisplayName,
      );
      final app = await open(tester, developerPreview: true);
      expect(app.module.parser.trace, isTrue);
      await tester.runAsync(
        () => app.container
            .read(intentParserProvider)
            .parse('adım Ali, namazdan 20 soru', testContext(testCatalog())),
      );
      await tester.tap(find.byKey(onlineAssistDevPreviewKey));
      await tester.pumpAndSettle();
      expect(app.router.state.matchedLocation, assistantDevPreviewPath);
      expect(find.text('Geliştirici önizlemesi'), findsOneWidget);
      expect(find.text('status:disabled'), findsOneWidget);
      // Temizleyici adı ve "adım" kalıbını sildi.
      expect(find.text('namazdan 20 soru'), findsOneWidget);
      expect(find.textContaining('Ali'), findsNothing);
      await tester.tap(find.text('Geri'));
      await tester.pumpAndSettle();
      expect(app.router.state.matchedLocation, '/');
    });

    testWidgets('iz yokken boş bilgi', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: buildIyThemeForPalette(IyPalette.modern),
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          supportedLocales: const [Locale('tr')],
          locale: const Locale('tr'),
          home: const AssistantDevPreviewScreen(trace: null),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('Henüz çözümleme yok'), findsOneWidget);
    });
  });

  group('erişilebilirlik', () {
    testWidgets('başlık başlıktır; not anahtarın ipucudur; toggled duyurulur', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await open(tester);
      expect(
        tester.getSemantics(find.text('Çevrimiçi anlama')),
        isSemantics(isHeader: true),
      );
      const offNote =
          'Kapalı. Akıllı Rehber komutlarını yalnız bu cihazda anlar.';
      expect(
        tester.getSemantics(find.byKey(onlineAssistSwitchKey)),
        isSemantics(
          label: 'Çevrimiçi anlama',
          hint: offNote,
          hasToggledState: true,
          isToggled: false,
          hasTapAction: true,
        ),
      );
      // Not ayrıca okunmaz (ipucu olarak bir kez okunur).
      expect(find.bySemanticsLabel(offNote), findsNothing);
      await tapSwitch(tester);
      await tester.tap(find.byKey(onlineAssistAcceptKey));
      await tester.pumpAndSettle();
      expect(
        tester.getSemantics(find.byKey(onlineAssistSwitchKey)),
        isSemantics(hasToggledState: true, isToggled: true),
      );
      handle.dispose();
    });

    testWidgets('onay diyaloğu rotayı adlandırır ve kapsar', (tester) async {
      final handle = tester.ensureSemantics();
      await open(tester);
      await tapSwitch(tester);
      expect(
        tester.getSemantics(find.byType(OnlineAssistConsentDialog)),
        isSemantics(
          label: 'Çevrimiçi anlama açılsın mı?',
          namesRoute: true,
          scopesRoute: true,
        ),
      );
      handle.dispose();
    });

    testWidgets('dokunma hedefleri en az 48 dp; etiketli', (tester) async {
      await open(tester, developerPreview: true);
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await tapSwitch(tester);
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    });
  });
}

/// Sağlayıcı adı saklanmamış eski kaydı taklit eden depo: [key] için ilk
/// okumalar ad içermeyen açık onay döndürür; açma ya da kapatma olunca
/// kayıt asıl depoya geçer.
final class _LegacyRecordStore implements OnlineAssistSettingsStore {
  _LegacyRecordStore(this.inner, this.key);

  final MemoryOnlineAssistStore inner;
  final String key;
  bool _legacy = true;

  @override
  Future<OnlineAssistSettings> read(String profileKey) async =>
      _legacy && profileKey == key
      ? const OnlineAssistSettings(
          enabled: true,
          acceptedDisclosureVersion: kClientDisclosureVersion,
        )
      : inner.read(profileKey);

  @override
  Future<void> enable(
    String profileKey, {
    required int disclosureVersion,
    required String providerName,
  }) {
    if (profileKey == key) _legacy = false;
    return inner.enable(
      profileKey,
      disclosureVersion: disclosureVersion,
      providerName: providerName,
    );
  }

  @override
  Future<void> disable(String profileKey) {
    if (profileKey == key) _legacy = false;
    return inner.disable(profileKey);
  }

  @override
  Future<String> installId() => inner.installId();
}
