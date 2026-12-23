/// Öneri ve sonuç türleri (B6-A6; plan §5.4).
///
/// Öneri **hiçbir zaman uydurulmaz**: her önerinin kaynağı yanında yazar.
/// Nedenler metin taşımaz; kullanıcıya görünen metin ARB'dedir.
library;

import 'avatar_spec.dart';

/// Önerinin kaynağı.
enum AvatarSuggestionSource {
  /// Yapay zekâ önerisi (sunucu taslağı doğrulandı ve birleştirildi).
  ai,

  /// Kullanıcının tercihlerinden kural tabanlı üretildi.
  ruleBased,

  /// Nötr yerel varsayılan.
  localDefault,
}

/// Tek bir avatar önerisi.
final class AvatarSuggestion {
  /// Öneri oluşturur.
  const AvatarSuggestion({required this.spec, required this.source});

  /// Cihazda uygulanabilir tam avatar.
  final AvatarSpec spec;

  /// Kaynağı.
  final AvatarSuggestionSource source;

  @override
  bool operator ==(Object other) =>
      other is AvatarSuggestion && other.spec == spec && other.source == source;

  @override
  int get hashCode => Object.hash(spec, source);
}

/// Sonucun durumu.
enum AvatarSuggestStatus {
  /// 3 farklı öneri.
  complete,

  /// 1–2 farklı öneri (ekranda "Elle oluştur" yönlendirmesi).
  partial,

  /// YZ kullanılamadı; yerel öneriler var.
  fallbackLocal,

  /// Metinsiz bir neden koduyla reddedildi.
  rejected,
}

/// Öneri istemenin sonucu ya da reddedilme nedeni (metin taşımaz).
enum AvatarSuggestReason {
  /// Kişisel bilgi bulundu.
  pii,

  /// Metin 200 karakterden uzun.
  tooLong,

  /// Hassas terim kaldı.
  sensitive,

  /// Çocuk işareti bulundu.
  childSignal,

  /// Gönderilecek anlamlı metin kalmadı.
  nothingToSend,

  /// Uygunsuz içerik.
  inappropriate,

  /// Konu dışı.
  offTopic,

  /// Hizmet kullanılamıyor.
  unavailable,

  /// Zaman aşımı.
  timeout,

  /// Model çıktısı geçersiz.
  invalidOutput,

  /// Özellik kapalı.
  disabled,

  /// Onay yetkisi gerekli.
  consentRequired,

  /// Onay yetkisi geçersiz.
  consentInvalid,

  /// Bilgilendirme sürümü eskidi.
  disclosureOutdated,

  /// Katalog sürümü desteklenmiyor.
  catalogUnsupported,

  /// Hız sınırı.
  rateLimited,

  /// Günlük bütçe doldu.
  budgetExhausted,

  /// Kişi türü seçilmemiş: karakter önerisi üretilemez.
  figureRequired,
}

/// Öneri sonucu.
final class AvatarSuggestionResult {
  /// Sonuç oluşturur.
  const AvatarSuggestionResult({
    required this.status,
    required this.suggestions,
    this.reason,
  });

  /// Metinsiz bir nedenle reddedilmiş sonuç; öneri yok.
  const AvatarSuggestionResult.rejected(AvatarSuggestReason reason)
    : this(
        status: AvatarSuggestStatus.rejected,
        suggestions: const [],
        reason: reason,
      );

  /// Durum.
  final AvatarSuggestStatus status;

  /// Birbirinden yeterince farklı öneriler (en çok 3).
  final List<AvatarSuggestion> suggestions;

  /// Neden (varsa; yerel yedeklerde YZ'nin kullanılamama nedeni).
  final AvatarSuggestReason? reason;
}
