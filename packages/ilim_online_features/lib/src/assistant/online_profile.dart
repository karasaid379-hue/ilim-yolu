/// Çevrimiçi anlamanın cihazdaki profil bilgisi (yalnız cihazda kalır).
library;

/// Etkin profilin cihazdaki bilgisi. Hiçbir alanı sunucuya gönderilmez:
/// yaş politikada, adlar temizleyicide, anahtar ayar deposunda kullanılır.
final class OnlineProfile {
  /// Bir profil bilgisi oluşturur.
  const OnlineProfile({
    required this.profileKey,
    required this.age,
    this.deviceProfileNames = const [],
    this.deviceProfiles = const [],
  });

  /// Profilin cihazdaki anahtarı (ayar deposu anahtarı).
  final String profileKey;

  /// Beyan edilen yaş; bilinmiyorsa null (kapalı).
  final int? age;

  /// Cihazdaki bütün profil adları (temizleyici siler).
  final List<String> deviceProfileNames;

  /// Cihazdaki bütün profillerin anahtarı ve yaşı: yaşı 18'in altına düşen
  /// (etkin olmayan) profillerin saklı onayı silinir (ADR 0023 §2).
  final List<({String profileKey, int? age})> deviceProfiles;

  @override
  String toString() => 'OnlineProfile';
}

/// Etkin profili okur; profil yoksa null (kapalı).
typedef OnlineProfileReader = Future<OnlineProfile?> Function();
