/// Betiklenebilir sahte sağlayıcı (B5 görev 17).
///
/// Geliştirme ve testte kullanılır; staging ve production'da yapılandırma
/// kilidiyle yasaktır (ADR 0024). Ağa çıkmaz. Her çağrıyı kaydeder; testler
/// sağlayıcıya ne gittiğini buradan denetler. Betik boş ve [fallback]
/// verilmemişse avatar şemasına (B6) şemadaki kimliklerden üç öneri döner.
library;

import 'dart:async';
import 'dart:collection';
import 'dart:convert';

import '../limits/retry_policy.dart';
import '../spend/pricing.dart';
import 'llm_provider.dart';

/// Kaydedilmiş sağlayıcı çağrısı.
final class FakeLlmCall {
  /// Bir kayıt oluşturur.
  const FakeLlmCall({
    required this.systemPrompt,
    required this.userText,
    required this.jsonSchema,
    required this.timeout,
  });

  /// Sistem istemi.
  final String systemPrompt;

  /// Ayraçlı kullanıcı metni.
  final String userText;

  /// Yanıt şeması.
  final Map<String, Object?> jsonSchema;

  /// Deneme süre sınırı.
  final Duration timeout;
}

/// Betik adımı.
sealed class FakeStep {
  const FakeStep();

  /// Geçerli JSON niyet (altı anahtar).
  factory FakeStep.intent(Map<String, Object?> intent, {TokenUsage? usage}) =>
      FakeRaw(jsonEncode(intent), usage: usage);

  /// Ret niyeti.
  factory FakeStep.refuse(String reason) => FakeStep.intent({
    'intent': 'refuse',
    'topics': null,
    'question_count': null,
    'difficulty': null,
    'time_mode': null,
    'refusal_reason': reason,
  });

  /// Bozuk metin (geçerli JSON değil).
  factory FakeStep.malformed([String text = '{"intent": "create_round",']) =>
      FakeRaw(text);

  /// Zaman aşımı: deneme süresi kadar bekler, sonra zaman aşımı hatası.
  factory FakeStep.timeout() => const FakeFailure(ProviderFailureKind.timeout);

  /// Günlük kota hatası.
  factory FakeStep.quota() =>
      const FakeFailure(ProviderFailureKind.dailyQuota, statusCode: 429);
}

/// Ham metin yanıtı.
final class FakeRaw extends FakeStep {
  /// Bir adım oluşturur.
  const FakeRaw(
    this.text, {
    this.finishReason = 'STOP',
    this.usage,
    this.delay = Duration.zero,
  });

  /// Metin.
  final String text;

  /// Bitiş nedeni.
  final String? finishReason;

  /// Kullanım; yoksa sabit küçük bir değer.
  final TokenUsage? usage;

  /// Yanıttan önceki gecikme. Deneme süresini aşarsa zaman aşımı olur.
  final Duration delay;
}

/// Sağlayıcı hatası.
final class FakeFailure extends FakeStep {
  /// Bir adım oluşturur.
  const FakeFailure(this.kind, {this.statusCode});

  /// Tür.
  final ProviderFailureKind kind;

  /// HTTP durum kodu.
  final int? statusCode;
}

/// Sahte sağlayıcı.
final class FakeLlmProvider implements LlmProvider {
  /// Bir sağlayıcı oluşturur. Betik boşken [fallback] kullanılır; varsayılan
  /// "anlaşılamadı" niyetidir (istemci kural sonucunu kullanır).
  FakeLlmProvider({Iterable<FakeStep> script = const [], FakeStep? fallback})
    : _script = Queue.of(script),
      _defaultFallback = fallback == null,
      fallback = fallback ?? FakeStep.intent(_unclear);

  static const Map<String, Object?> _unclear = {
    'intent': 'unclear',
    'topics': null,
    'question_count': null,
    'difficulty': null,
    'time_mode': null,
    'refusal_reason': null,
  };

  /// Sabit küçük kullanım (sayaç testleri için).
  static final TokenUsage defaultUsage = TokenUsage(
    promptTokens: 1200,
    candidatesTokens: 40,
    thoughtsTokens: 60,
  );

  final Queue<FakeStep> _script;
  final bool _defaultFallback;

  /// Betik boşken kullanılan adım.
  final FakeStep fallback;

  /// Kaydedilen çağrılar.
  final List<FakeLlmCall> calls = [];

  @override
  String get id => 'fake';

  @override
  String get modelId => 'fake-model';

  @override
  String get displayName => 'Sahte sağlayıcı (geliştirme)';

  @override
  String get requestSettings => RequestSettings.fake;

  /// Betiğe adım ekler.
  void enqueue(Iterable<FakeStep> steps) => _script.addAll(steps);

  /// Kalan betik adımı.
  int get remaining => _script.length;

  /// Avatar yanıt şeması mı (B6).
  static bool _isAvatarSchema(Map<String, Object?> schema) =>
      schema['properties'] is Map &&
      (schema['properties']! as Map).containsKey('relevant');

  /// Şemadaki kimliklerden birbirinden farklı üç öneri (geliştirme ve duman
  /// testi): her tekil alanda sıradaki değer, diziler boş.
  static Map<String, Object?> _avatarSuggestions(Map<String, Object?> schema) {
    final suggestions =
        (schema['properties']! as Map)['suggestions']! as Map<Object?, Object?>;
    final fields =
        (suggestions['items']! as Map)['properties']! as Map<Object?, Object?>;
    Object value(Map<Object?, Object?> field, int index) {
      if (field['type'] == 'array') return const <String>[];
      final ids = field['enum']! as List<Object?>;
      return ids[index % ids.length]!;
    }

    return {
      'relevant': true,
      'suggestions': [
        for (var i = 0; i < 3; i++)
          {
            for (final MapEntry(:key, value: field) in fields.entries)
              key! as String: value(field! as Map<Object?, Object?>, i),
          },
      ],
    };
  }

  @override
  Future<LlmCompletion> structuredCompletion({
    required String systemPrompt,
    required String userText,
    required Map<String, Object?> jsonSchema,
    required Duration timeout,
  }) async {
    calls.add(
      FakeLlmCall(
        systemPrompt: systemPrompt,
        userText: userText,
        jsonSchema: jsonSchema,
        timeout: timeout,
      ),
    );
    final step = _script.isNotEmpty
        ? _script.removeFirst()
        : _defaultFallback && _isAvatarSchema(jsonSchema)
        ? FakeRaw(jsonEncode(_avatarSuggestions(jsonSchema)))
        : fallback;
    switch (step) {
      case FakeFailure(:final kind, :final statusCode):
        if (kind == ProviderFailureKind.timeout) {
          await Future<void>.delayed(timeout);
        }
        throw LlmProviderException(kind, statusCode: statusCode);
      case FakeRaw(
        :final text,
        :final finishReason,
        :final usage,
        :final delay,
      ):
        if (delay > Duration.zero) {
          if (delay >= timeout) {
            await Future<void>.delayed(timeout);
            throw const LlmProviderException(ProviderFailureKind.timeout);
          }
          await Future<void>.delayed(delay);
        }
        return LlmCompletion(
          text: text,
          finishReason: finishReason,
          usage: usage ?? defaultUsage,
        );
    }
  }
}
