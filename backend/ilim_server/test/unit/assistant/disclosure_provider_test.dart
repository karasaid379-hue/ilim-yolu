import 'package:ilim_server/src/assistant/assistant_config.dart';
import 'package:ilim_server/src/assistant/llm/anthropic_provider.dart';
import 'package:ilim_server/src/assistant/llm/fake_llm_provider.dart';
import 'package:ilim_server/src/assistant/llm/gemini_provider.dart';
import 'package:ilim_server/src/assistant/llm/llm_provider.dart';
import 'package:ilim_server/src/assistant/llm/openai_compatible_provider.dart';
import 'package:test/test.dart';

import '../../support/assistant_fixture.dart';

/// Sağlayıcı ↔ bilgilendirme sürümü eşlemesi (ADR 0023 §2): sağlayıcı ya da
/// görünen adı değişirse bilgilendirme sürümü artar, eski onay
/// `disclosureOutdated` olur.
void main() {
  test('sürüm 1 sabittir (yayımlanmış satır değiştirilmez)', () {
    expect(kDisclosureProvidersByVersion[1], const {
      'gemini': 'Google Gemini',
      'fake': 'Sahte sağlayıcı (geliştirme)',
    });
  });

  test('sürüm 2 sabittir: kendi sunucumuzdaki açık model eklendi '
      '(ADR 0025)', () {
    expect(kDisclosureProvidersByVersion[2], const {
      'gemini': 'Google Gemini',
      'fake': 'Sahte sağlayıcı (geliştirme)',
      'selfhosted': 'İlim Yolu sunucusu (Qwen)',
    });
    // Sürüm 1 kendi sunucumuzu kapsamaz: o onayla Qwen'e metin gitmez.
    expect(kDisclosureProvidersByVersion[1], isNot(contains('selfhosted')));
  });

  test('sürüm 3 sabittir: Anthropic Claude eklendi (ADR 0026)', () {
    expect(kAssistantDisclosureVersion, 3);
    expect(kDisclosureProvidersByVersion[3], const {
      'gemini': 'Google Gemini',
      'fake': 'Sahte sağlayıcı (geliştirme)',
      'selfhosted': 'İlim Yolu sunucusu (Qwen)',
      'anthropic': 'Anthropic Claude',
    });
    // Eski sürümler Claude'u kapsamaz: o onaylarla Anthropic'e metin gitmez.
    for (final old in [1, 2]) {
      expect(kDisclosureProvidersByVersion[old], isNot(contains('anthropic')));
    }
  });

  test('her sürümün sağlayıcı kaydı var; güncel sürüm en büyüğü', () {
    for (var v = 1; v <= kAssistantDisclosureVersion; v++) {
      expect(kDisclosureProvidersByVersion, contains(v), reason: 'sürüm $v');
    }
    expect(
      kDisclosureProvidersByVersion.keys.reduce((a, b) => a > b ? a : b),
      kAssistantDisclosureVersion,
    );
  });

  test('sunucunun kurabildiği her sağlayıcı güncel sürümde kayıtlı', () {
    final providers = <LlmProvider>[
      FakeLlmProvider(),
      GeminiProvider(apiKey: 'sahte-anahtar', modelId: kGeminiModelId),
      OpenAiCompatibleProvider(
        baseUrl: Uri.parse('https://gpu.example.invalid'),
        modelId: kSelfHostedDefaultModelId,
      ),
      AnthropicProvider(apiKey: 'sahte-anahtar', modelId: kAnthropicModelId),
    ];
    for (final p in providers) {
      expect(
        isDisclosedProvider(id: p.id, displayName: p.displayName),
        isTrue,
        reason:
            '${p.id} ("${p.displayName}") kayıtlı değil: yeni bilgilendirme '
            'sürümü ekleyin ve kAssistantDisclosureVersion değerini artırın',
      );
    }
  });

  test('ad ya da kimlik uyuşmazsa kayıtlı sayılmaz', () {
    expect(isDisclosedProvider(id: 'gemini', displayName: 'Gemini'), isFalse);
    expect(
      isDisclosedProvider(id: 'baska', displayName: 'Google Gemini'),
      isFalse,
    );
  });

  test('kayıtsız sağlayıcıyla çalışma zamanı kurulmaz', () async {
    await expectLater(
      buildTestRuntime(provider: _Renamed()),
      throwsA(
        isA<AssistantConfigException>().having(
          (e) => e.code,
          'code',
          'provider_not_disclosed',
        ),
      ),
    );
  });
}

/// Görünen adı bilgilendirmedekinden farklı sahte sağlayıcı.
final class _Renamed implements LlmProvider {
  final FakeLlmProvider _inner = FakeLlmProvider();

  @override
  String get id => _inner.id;

  @override
  String get modelId => _inner.modelId;

  @override
  String get displayName => 'Yeni Sağlayıcı';

  @override
  String get requestSettings => _inner.requestSettings;

  @override
  Future<LlmCompletion> structuredCompletion({
    required String systemPrompt,
    required String userText,
    required Map<String, Object?> jsonSchema,
    required Duration timeout,
  }) => _inner.structuredCompletion(
    systemPrompt: systemPrompt,
    userText: userText,
    jsonSchema: jsonSchema,
    timeout: timeout,
  );
}
