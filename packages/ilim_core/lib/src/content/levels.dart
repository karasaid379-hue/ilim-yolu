/// Seviye, zorluk ve hadis derecesi.
library;

/// Yaş seviyesi. Adlar içerik dosyalarındaki kimliklerle aynıdır.
///
/// Sıralama küçükten büyüğedir; `index` seviye karşılaştırmasında kullanılır.
enum AgeLevel {
  /// 4–6 yaş.
  fidan,

  /// 7–10 yaş.
  filiz,

  /// 11–14 yaş.
  genc,

  /// 15 yaş ve üstü.
  yetiskin;

  /// Yaşa karşılık gelen seviye. 4 yaşından küçükler de fidan sayılır.
  static AgeLevel fromAge(int age) {
    if (age <= 6) return fidan;
    if (age <= 10) return filiz;
    if (age <= 14) return genc;
    return yetiskin;
  }
}

/// Soru zorluğu. [mixed] yalnızca yarışma ayarıdır, bir sorunun zorluğu olamaz.
enum Difficulty {
  /// Kolay.
  easy('kolay'),

  /// Orta.
  medium('orta'),

  /// Zor.
  hard('zor'),

  /// Karışık.
  mixed('karisik');

  const Difficulty(this.contentId);

  /// İçerik dosyalarındaki Türkçe kimlik.
  final String contentId;

  /// Bir sorunun alabileceği zorluklar, kolaydan zora.
  static const List<Difficulty> concrete = [easy, medium, hard];

  /// İçerik kimliğinden soru zorluğu; tanınmıyorsa (ve karışık için) null.
  static Difficulty? fromContentId(String id) {
    for (final difficulty in concrete) {
      if (difficulty.contentId == id) return difficulty;
    }
    return null;
  }
}

/// Hadis sıhhat derecesi. Adlar içerik dosyalarındaki kimliklerle aynıdır.
enum HadithGrade {
  /// Sahih.
  sahih,

  /// Hasen.
  hasen,

  /// Zayıf.
  zayif,

  /// Mevzû (uydurma).
  mevzu,
}
