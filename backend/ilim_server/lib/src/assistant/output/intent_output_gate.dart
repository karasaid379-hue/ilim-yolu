/// Model çıktısı kapısı (B5 görev 11; ADR 0024 §8).
///
/// Sıra: bitiş nedeni → boyut → sıkı JSON (tek nesne, sonda artık metin
/// yok, yinelenen anahtar yok) → değiştirilmemiş `IntentValidator`
/// (ilim_core, istemcinin katalog sürümüyle). Geçemeyen her çıktı
/// `invalidOutput` olur; ret nedeni yalnız kod taşır, model metni taşımaz.
library;

import 'package:ilim_core/ilim_core.dart';

import '../catalog/catalog_snapshot.dart';
import 'strict_json.dart';

/// Ret nedeni (log ve sayaç için; metin içermez).
enum OutputRejection {
  /// Bitiş nedeni `STOP` değil (ör. `MAX_TOKENS`, `SAFETY`).
  finishReason,

  /// Çıktı boş ya da üst sınırdan uzun.
  size,

  /// Geçerli JSON değil ya da sonda artık metin var.
  notJson,

  /// Kök değer nesne değil (dizi, metin, sayı, null).
  notObject,

  /// Aynı anahtar birden çok kez yazılmış.
  duplicateKey,

  /// Şema v3 ya da katalog doğrulaması geçmedi.
  schema,
}

/// Kapı sonucu.
sealed class OutputGateResult {
  const OutputGateResult();
}

/// Çıktı geçerli.
final class OutputAccepted extends OutputGateResult {
  /// Bir sonuç oluşturur.
  const OutputAccepted(this.result);

  /// Doğrulanmış sonuç (kaynak: `IntentSource.llm`).
  final IntentParseResult result;

  /// Kanonik niyet JSON'u (konu kimlikleri tam kimliğe çevrilmiş).
  Map<String, Object?> get intentJson => result.toIntentJson();
}

/// Çıktı geçersiz.
final class OutputRejected extends OutputGateResult {
  /// Bir sonuç oluşturur.
  const OutputRejected(this.reason, [this.errors = const []]);

  /// Neden.
  final OutputRejection reason;

  /// Şema hataları (yalnız kod ve alan adı).
  final List<IntentError> errors;

  @override
  String toString() => 'OutputRejected(${reason.name})';
}

/// Model çıktısı kapısı.
final class IntentOutputGate {
  /// Bir kapı oluşturur.
  const IntentOutputGate();

  /// Kabul edilen çıktının en büyük uzunluğu (karakter). Altı alanlı
  /// geçerli bir niyet bunun çok altındadır.
  static const int maxOutputChars = 4096;

  /// Başarılı bitiş nedeni.
  static const String finishStop = 'STOP';

  /// [text] model çıktısını [catalog] ile doğrular. [finishReason] yoksa
  /// (`null`) sağlayıcı bitiş nedeni bildirmemiştir ve kabul edilmez.
  OutputGateResult check({
    required String text,
    required String? finishReason,
    required CatalogSnapshot catalog,
  }) {
    if (finishReason != finishStop) {
      return const OutputRejected(OutputRejection.finishReason);
    }
    if (text.trim().isEmpty || text.length > maxOutputChars) {
      return const OutputRejected(OutputRejection.size);
    }
    final Map<String, Object?> decoded;
    switch (decodeStrictJsonObject(
      text,
      hasDuplicateKey: hasFlatDuplicateKey,
    )) {
      case StrictJsonFailure(:final error):
        return OutputRejected(switch (error) {
          StrictJsonError.notJson => OutputRejection.notJson,
          StrictJsonError.notObject => OutputRejection.notObject,
          StrictJsonError.duplicateKey => OutputRejection.duplicateKey,
        });
      case StrictJsonObject(:final value):
        decoded = value;
    }
    final validation = IntentValidator(
      catalog.toTopicCatalog(),
    ).validate(decoded, source: IntentSource.llm);
    return switch (validation) {
      IntentAccepted(:final result) => OutputAccepted(result),
      IntentRejected(:final errors) => OutputRejected(
        OutputRejection.schema,
        errors,
      ),
    };
  }
}
