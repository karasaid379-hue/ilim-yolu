/// Kendini tanıtma metninin cihazdaki ilk denetimi (B6-E1; plan §2.2, §4.2,
/// §4.3).
///
/// Sunucudan **önce** çalışır ve sunucununkiyle aynı `ilim_core` kurallarını
/// kullanır (kural kopyası yoktur). Sıra: normalleştirme → satır sonlarının
/// ". " yapılması → uzunluk → çocuk işareti → kişisel bilgi → hassas sözcüklerin çıkarılıp cihazda
/// uygulanacak tercihlere çevrilmesi → boş metin. Sunucu aynı denetimleri
/// bağımsız olarak yineler.
///
/// Hiçbir sonuç metni ya da eşleşen parçayı `toString` ile yazmaz; bu dosya
/// hiçbir şey loglamaz.
library;

import 'package:ilim_core/ilim_core.dart';

/// Denetim sonucu.
sealed class AvatarInputVerdict {
  const AvatarInputVerdict();
}

/// Metin gönderilebilir.
final class AvatarInputReady extends AvatarInputVerdict {
  /// Sonuç.
  const AvatarInputReady({
    required this.cleanText,
    required this.cues,
    required this.strippedAnything,
  });

  /// Sunucuya gidebilecek metin: normalleştirilmiş ve hassas sözcükleri
  /// çıkarılmış.
  final String cleanText;

  /// Metinden yakalanan, **yalnız cihazda** uygulanacak tercihler.
  final AvatarLocalFields cues;

  /// Metinden bir sözcük çıkarıldı mı.
  final bool strippedAnything;

  @override
  String toString() => 'AvatarInputReady';
}

/// Metin gönderilmez.
final class AvatarInputBlocked extends AvatarInputVerdict {
  /// Sonuç.
  const AvatarInputBlocked(
    this.reason, {
    this.cues = const AvatarLocalFields(),
    this.categories = const {},
    this.strippedAnything = false,
  });

  /// Neden: `tooLong`, `childSignal`, `pii`, `sensitive` ya da
  /// `nothingToSend`.
  final AvatarSuggestReason reason;

  /// Cihazda yine de uygulanabilecek tercihler (yalnız `nothingToSend`).
  final AvatarLocalFields cues;

  /// Kişisel bilgi sınıfları (yalnız `pii`); eşleşen parça taşınmaz.
  final Set<AvatarPiiCategory> categories;

  /// Metinden bir sözcük çıkarıldı mı.
  final bool strippedAnything;

  @override
  String toString() => 'AvatarInputBlocked(${reason.name})';
}

/// Cihazdaki girdi koruması.
final class AvatarInputGuard {
  /// Koruma.
  const AvatarInputGuard();

  /// [raw] metnini denetler.
  AvatarInputVerdict check(String raw) {
    final text = joinAvatarLines(normalizeAvatarText(raw).trim());
    if (isAvatarTextTooLong(text)) {
      return const AvatarInputBlocked(AvatarSuggestReason.tooLong);
    }
    if (hasAvatarChildSignal(text)) {
      return const AvatarInputBlocked(AvatarSuggestReason.childSignal);
    }
    final categories = AvatarPiiRules.findCategories(text);
    if (categories.isNotEmpty) {
      return AvatarInputBlocked(
        AvatarSuggestReason.pii,
        categories: Set.unmodifiable(categories),
      );
    }
    final stripped = stripSensitive(text);
    final clean = stripped.text.trim();
    if (!isMeaningful(clean)) {
      return AvatarInputBlocked(
        AvatarSuggestReason.nothingToSend,
        cues: stripped.cues,
        strippedAnything: stripped.removedAnything,
      );
    }
    // Sunucunun göreceği metin yeniden denetlenir: sözcük çıkarmak cümle
    // yapısını değiştirebilir.
    final after = AvatarPiiRules.findCategories(clean);
    if (after.isNotEmpty) {
      return AvatarInputBlocked(
        AvatarSuggestReason.pii,
        categories: Set.unmodifiable(after),
      );
    }
    if (findSensitiveCategories(clean).isNotEmpty) {
      return const AvatarInputBlocked(AvatarSuggestReason.sensitive);
    }
    return AvatarInputReady(
      cleanText: clean,
      cues: stripped.cues,
      strippedAnything: stripped.removedAnything,
    );
  }
}
