/// Yapılandırılmış yerel tercihler (B6-A6; karar K5).
///
/// Yerel öneri **seçicilerle** (metin yok) ve kural tabanlı çalışır; her yaşta
/// ve çevrimdışı kullanılabilir. Bu tür serbest metin (`String`) taşımaz.
library;

/// Günlük uğraşlar.
enum AvatarHobby {
  /// Kitap okumak.
  books,

  /// Bahçe.
  garden,

  /// Spor.
  sports,

  /// Müzik.
  music,

  /// Teknoloji.
  technology,

  /// Sanat.
  art,

  /// Mutfak.
  cooking,

  /// Zanaat.
  craft,

  /// Doğa.
  nature,

  /// Hayvanlar.
  animals,
}

/// Renk tercihleri (palet kimliklerine eşlenir).
enum AvatarColor {
  /// Turkuaz.
  turquoise,

  /// Lacivert.
  navy,

  /// Yeşil.
  green,

  /// Bordo.
  burgundy,

  /// Mor.
  purple,

  /// Turuncu.
  orange,

  /// Sarı.
  yellow,

  /// Gri.
  gray,
}

/// Kıyafet tarzı.
enum AvatarStyle {
  /// Günlük.
  casual,

  /// Şık.
  formal,

  /// Sportif.
  sporty,

  /// Rahat ve sıcak.
  cozy,

  /// İş ve atölye.
  workwear,
}

/// Kullanıcının seçicilerle verdiği tercihler. Listelerdeki sıra öncelik
/// sırasıdır (ilk seçilen önce).
final class AvatarPreferences {
  /// Tercihler; hiçbiri verilmezse nötr öneri üretilir.
  const AvatarPreferences({
    this.hobbies = const [],
    this.colors = const [],
    this.style,
  });

  /// Uğraşlar (öncelik sırasıyla).
  final List<AvatarHobby> hobbies;

  /// Renkler (öncelik sırasıyla).
  final List<AvatarColor> colors;

  /// Kıyafet tarzı.
  final AvatarStyle? style;

  /// Hiç tercih verilmemiş mi.
  bool get isEmpty => hobbies.isEmpty && colors.isEmpty && style == null;

  @override
  bool operator ==(Object other) =>
      other is AvatarPreferences &&
      other.style == style &&
      _same(other.hobbies, hobbies) &&
      _same(other.colors, colors);

  @override
  int get hashCode =>
      Object.hash(style, Object.hashAll(hobbies), Object.hashAll(colors));

  static bool _same<T>(List<T> a, List<T> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}
