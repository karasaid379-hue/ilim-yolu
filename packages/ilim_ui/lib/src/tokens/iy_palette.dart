/// Dört renk paleti: Oyun, Cam gece, Cam gündüz, Modern.
enum IyPalette {
  /// "Çini macerası".
  oyun,

  /// "Nur camı", gece.
  camNight,

  /// "Nur camı", gündüz.
  camDay,

  /// "Sade ışık".
  modern;

  /// Cam ailesinden mi.
  bool get isCam => this == camNight || this == camDay;

  /// Koyu zeminli mi (açık renkli metin).
  bool get isDark => this == camNight || this == oyun;
}
