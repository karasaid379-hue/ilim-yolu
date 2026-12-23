/// Çevrimiçi anlama ekranlarının golden testleri: dört palet (Oyun, Cam
/// gece, Cam gündüz, Modern) × metin ölçeği 1.0 ve 1.6, 390 × 844.
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_online_data/ilim_online_data.dart';
import 'package:ilim_online_features/ilim_online_features.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:material_ui/material_ui.dart';

import 'support/online_harness.dart';

const _scales = <double>[1.0, 1.6];

void main() {
  void goldens(
    String name,
    Future<void> Function(WidgetTester tester, IyPalette palette, double scale)
    build,
  ) {
    for (final palette in IyPalette.values) {
      for (final scale in _scales) {
        final scaleName = scale.toStringAsFixed(1);
        testWidgets('$name · ${palette.name} · ×$scaleName', tags: ['golden'], (
          tester,
        ) async {
          await build(tester, palette, scale);
          await expectLater(
            find.byType(MaterialApp),
            matchesGoldenFile('goldens/$name/${palette.name}_$scaleName.png'),
          );
        });
      }
    }
  }

  Future<OnlineHarness> section(
    WidgetTester tester,
    IyPalette palette,
    double scale, {
    bool enabled = false,
    bool reduceTransparency = false,
    FakeTransport? transport,
  }) async {
    final store = MemoryOnlineAssistStore();
    if (enabled) {
      await store.enable(
        adult.key,
        disclosureVersion: kClientDisclosureVersion,
        providerName: kGeminiProviderDisplayName,
      );
    }
    return pumpOnline(
      tester,
      module: testModule(transport: transport ?? FakeTransport(), store: store),
      palette: palette,
      textScale: scale,
      reduceTransparency: reduceTransparency,
    );
  }

  goldens('cevrimici_anlama_kapali', section);
  goldens(
    'cevrimici_anlama_acik',
    (tester, palette, scale) => section(tester, palette, scale, enabled: true),
  );
  goldens('cevrimici_anlama_kullanilamiyor', (tester, palette, scale) async {
    await section(
      tester,
      palette,
      scale,
      transport: FakeTransport()..policyError = StateError('ağ yok'),
    );
    await tester.tap(find.byKey(onlineAssistSwitchKey));
    await tester.pumpAndSettle();
  });
  goldens('cevrimici_anlama_onay', (tester, palette, scale) async {
    await section(tester, palette, scale);
    await tester.tap(find.byKey(onlineAssistSwitchKey));
    await tester.pumpAndSettle();
  });
  // Diyalog 1.6'da kayar: düğmeler de görünsün diye sona kaydırılır.
  goldens('cevrimici_anlama_onay_alt', (tester, palette, scale) async {
    await section(tester, palette, scale);
    await tester.tap(find.byKey(onlineAssistSwitchKey));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(onlineAssistCancelKey));
    await tester.pumpAndSettle();
    expect(find.byKey(onlineAssistAcceptKey).hitTestable(), findsOneWidget);
    expect(find.byKey(onlineAssistCancelKey).hitTestable(), findsOneWidget);
  });
  // Kendi sunucumuzdaki açık model (ADR 0025): sağlayıcıya göre metin.
  FakeTransport selfHosted() => FakeTransport()
    ..policyValue = FakeTransport().policyValue.copyWith(
      providerDisplayName: kSelfHostedProviderDisplayName,
    );
  goldens('cevrimici_anlama_onay_qwen', (tester, palette, scale) async {
    await section(tester, palette, scale, transport: selfHosted());
    await tester.tap(find.byKey(onlineAssistSwitchKey));
    await tester.pumpAndSettle();
    expect(find.byType(OnlineAssistConsentDialog), findsOneWidget);
    expect(tester.takeException(), isNull, reason: 'taşma yok');
  });
  goldens('cevrimici_anlama_onay_qwen_alt', (tester, palette, scale) async {
    await section(tester, palette, scale, transport: selfHosted());
    await tester.tap(find.byKey(onlineAssistSwitchKey));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(onlineAssistCancelKey));
    await tester.pumpAndSettle();
    expect(find.byKey(onlineAssistAcceptKey).hitTestable(), findsOneWidget);
    expect(find.byKey(onlineAssistCancelKey).hitTestable(), findsOneWidget);
    expect(tester.takeException(), isNull, reason: 'taşma yok');
  });
  // "Şeffaflığı azalt" açıkken bölüm (Cam'da opak yüzey).
  goldens(
    'cevrimici_anlama_seffafligi_azalt',
    (tester, palette, scale) => section(
      tester,
      palette,
      scale,
      enabled: true,
      reduceTransparency: true,
    ),
  );
  goldens('gelistirici_onizleme', (tester, palette, scale) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: buildIyThemeForPalette(palette),
        locale: const Locale('tr'),
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        supportedLocales: const [Locale('tr')],
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(scale),
            disableAnimations: true,
          ),
          child: child!,
        ),
        home: const AssistantDevPreviewScreen(
          trace: LlmParseTrace(
            outcome: 'status:ok',
            cleanText: 'ilmihalden 20 kolay soru',
            modelIntentJson:
                '{"intent":"create_round","topics":["ilmihal"],'
                '"question_count":20,"difficulty":"easy",'
                '"time_mode":null,"refusal_reason":null}',
            validation: 'accepted',
            sources: {
              IntentField.intent: FieldSource.rules,
              IntentField.topics: FieldSource.rules,
              IntentField.difficulty: FieldSource.rules,
              IntentField.questionCount: FieldSource.rules,
              IntentField.timeMode: FieldSource.unset,
            },
            usedModel: false,
            resultJson:
                '{"intent":"create_round","topics":["ilmihal"],'
                '"question_count":20,"difficulty":"easy",'
                '"time_mode":null,"refusal_reason":null}',
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  });
}
