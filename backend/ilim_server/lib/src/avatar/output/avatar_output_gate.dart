/// Avatar model çıktısı kapısı (B6-D5; plan §8.3).
///
/// Sıra: bitiş nedeni → boyut → sıkı JSON → zarf → öneriler tek tek.
///
/// - **Zarf** geçersizse (bozuk JSON, yinelenen anahtar, fazla ya da eksik
///   anahtar, `relevant` yanlış türde, `relevant:false` iken öğe,
///   `relevant:true` iken 3 dışında öğe) sonuç `invalidOutput` olur ve hiçbir
///   öğe kullanılmaz.
/// - Zarf geçerliyse her öneri **ayrı ayrı** `ilim_core` codec'i ve
///   doğrulayıcısından geçer (bilinmeyen ya da kaldırılmış kimlik, fazla
///   alan, hassas anahtar, kombinasyon hatası → o öğe atılır) ve kabul
///   edilenlerden yeterince farklı olmayanlar da atılır (§5.4).
/// - Hiç geçerli öneri kalmazsa `invalidOutput`.
///
/// Eksik öneriler burada tamamlanmaz: istemci yerel adaylarla tamamlar.
/// Sonuçlar model metni taşımaz.
library;

import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_online_contracts/ilim_online_contracts.dart';

import '../../assistant/output/intent_output_gate.dart';
import '../../assistant/output/strict_json.dart';
import 'avatar_schema.dart';

/// Ret nedeni.
enum AvatarOutputRejection {
  /// Bitiş nedeni `STOP` değil.
  finishReason,

  /// Çıktı boş ya da üst sınırdan uzun.
  size,

  /// Geçerli JSON değil.
  notJson,

  /// Kök değer nesne değil.
  notObject,

  /// Bir nesnede aynı anahtar iki kez.
  duplicateKey,

  /// Zarf kuralı bozuk.
  envelope,

  /// Model metni avatarla ilgisiz buldu (`relevant:false`).
  offTopic,

  /// Hiç geçerli öneri yok.
  noValidDraft,
}

/// Kapı sonucu.
sealed class AvatarGateResult {
  const AvatarGateResult();
}

/// En az bir geçerli taslak.
final class AvatarDraftsAccepted extends AvatarGateResult {
  /// Bir sonuç oluşturur.
  const AvatarDraftsAccepted(this.drafts, {required this.dropped});

  /// Geçerli ve birbirinden farklı taslaklar (1–3).
  final List<AvatarDraft> drafts;

  /// Atılan öneri sayısı.
  final int dropped;

  @override
  String toString() => 'AvatarDraftsAccepted(${drafts.length})';
}

/// Kullanılamayan çıktı.
final class AvatarOutputRejected extends AvatarGateResult {
  /// Bir sonuç oluşturur.
  const AvatarOutputRejected(this.reason);

  /// Neden.
  final AvatarOutputRejection reason;

  /// İstemciye giden durum.
  AvatarApiStatus get status => reason == AvatarOutputRejection.offTopic
      ? AvatarApiStatus.rejectedOffTopic
      : AvatarApiStatus.invalidOutput;

  @override
  String toString() => 'AvatarOutputRejected(${reason.name})';
}

/// Avatar çıktı kapısı.
final class AvatarOutputGate {
  /// Bir kapı oluşturur.
  const AvatarOutputGate();

  /// Kabul edilen çıktının en büyük uzunluğu (karakter).
  static const int maxOutputChars = 4096;

  /// [text] model çıktısını [kind] türü ve [catalog] sürümüyle doğrular.
  AvatarGateResult check({
    required String text,
    required String? finishReason,
    required AvatarKind kind,
    required AvatarCatalog catalog,
  }) {
    AvatarOutputRejected no(AvatarOutputRejection reason) =>
        AvatarOutputRejected(reason);

    if (finishReason != IntentOutputGate.finishStop) {
      return no(AvatarOutputRejection.finishReason);
    }
    if (text.trim().isEmpty || text.length > maxOutputChars) {
      return no(AvatarOutputRejection.size);
    }
    final Map<String, Object?> envelope;
    switch (decodeStrictJsonObject(
      text,
      hasDuplicateKey: hasNestedDuplicateKey,
    )) {
      case StrictJsonFailure(:final error):
        return no(switch (error) {
          StrictJsonError.notJson => AvatarOutputRejection.notJson,
          StrictJsonError.notObject => AvatarOutputRejection.notObject,
          StrictJsonError.duplicateKey => AvatarOutputRejection.duplicateKey,
        });
      case StrictJsonObject(:final value):
        envelope = value;
    }

    final relevant = envelope[kAvatarRelevantKey];
    final items = envelope[kAvatarSuggestionsKey];
    if (envelope.length != 2 || relevant is! bool || items is! List<Object?>) {
      return no(AvatarOutputRejection.envelope);
    }
    if (!relevant) {
      return no(
        items.isEmpty
            ? AvatarOutputRejection.offTopic
            : AvatarOutputRejection.envelope,
      );
    }
    if (items.length != kAvatarApiMaxDrafts) {
      return no(AvatarOutputRejection.envelope);
    }

    final validator = AvatarSpecValidator(catalog);
    final accepted = <AvatarDraft>[];
    for (final item in items) {
      final draft = AvatarCodec.decodeDraft(kind, item).value;
      if (draft == null || !validator.validateDraft(draft).isValid) continue;
      if (!AvatarDistinctness.isDistinctFromAll(draft.scored, [
        for (final other in accepted) other.scored,
      ])) {
        continue;
      }
      accepted.add(draft);
    }
    if (accepted.isEmpty) return no(AvatarOutputRejection.noValidDraft);
    return AvatarDraftsAccepted(
      List.unmodifiable(accepted),
      dropped: items.length - accepted.length,
    );
  }
}
