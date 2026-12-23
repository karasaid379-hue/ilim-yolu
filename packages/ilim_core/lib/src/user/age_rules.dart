/// Yaşa bağlı bütün kurallar: yaş bandı, içerik seviyesi, tema, ön ayar.
///
/// Davranış tablosu: `docs/02-oyun-akisi.md` §1. Bu dosya kuralların tek
/// kaynağıdır; ekranlar ve çözümleyiciler yaşı kendileri yorumlamaz.
library;

import 'package:meta/meta.dart';

import '../content/levels.dart';
import 'models.dart';
import 'theme.dart';

/// Profilin yaş bandı. Arayüz davranışını belirler.
///
/// [AgeLevel] içerik seviyesidir ve dört değerlidir (content.db sözleşmesi,
/// ADR 0013); yaş bandı ondan ayrıdır. 1–3 yaş [guided] bandındadır ve Fidan
/// içeriğini kullanır.
enum AgeBand {
  /// Ebeveyn Eşliğinde: 1–3 yaş.
  guided(AgeLevel.fidan),

  /// Fidan: 4–6 yaş.
  fidan(AgeLevel.fidan),

  /// Filiz: 7–10 yaş.
  filiz(AgeLevel.filiz),

  /// Genç: 11–14 yaş.
  genc(AgeLevel.genc),

  /// Yetişkin: 15 yaş ve üstü.
  yetiskin(AgeLevel.yetiskin);

  const AgeBand(this.contentLevel);

  /// Bu bandın soru seviyesi.
  final AgeLevel contentLevel;
}

/// Puan ön ayarı (`docs/03-puanlama-ve-siralama.md` §2).
///
/// Burada yalnızca yaş eşikleri ve görünürlük kuralları vardır; puan
/// sabitleri (garanti payı) A4'te puanlamayla birlikte eklenir.
enum AgePreset {
  /// 10 yaş ve altı: okuma evresi var, eksi puan seçeneği gizli.
  upToTen,

  /// 11–12 yaş: okuma evresi yok, eksi puan seçeneği gizli.
  elevenToTwelve,

  /// 13 yaş ve üstü: eksi puan seçeneği var (varsayılan kapalı).
  thirteenAndUp;

  /// [age] yaşının ön ayarı. Yaş [AgeRules.minAge]–[AgeRules.maxAge]
  /// dışındaysa [RangeError].
  static AgePreset forAge(int age) {
    AgeRules.checkAge(age);
    if (age <= 10) return upToTen;
    if (age <= 12) return elevenToTwelve;
    return thirteenAndUp;
  }

  /// Soru gösterilince şıklar okuma süresince kilitli mi. Süre sorunun
  /// uzunluğundan hesaplanır (`ReadingTimePolicy`: karakter × 100 ms, 3–20
  /// sn). 11 yaş ve üstünde okuma evresi yalnız sesli okuma açıkken olur.
  bool get hasReadingPhase => this == upToTen;

  /// "Yanlışa eksi puan" seçeneği görünür mü.
  bool get penaltyAvailable => this == thirteenAndUp;

  /// Doğru cevabın garanti payı `c` (yüzde): 10 yaş ve altında 80, üstünde
  /// 60. Puan formülü `ScoringPolicy` içindedir; burada yalnız ön ayarın
  /// değeri durur.
  int get guaranteePercent => this == upToTen ? 80 : 60;
}

/// Ad doğrulama sonucu.
enum NameIssue {
  /// Boş veya yalnızca boşluk.
  empty,

  /// [AgeRules.maxNameLength] karakterden uzun.
  tooLong,
}

/// Bir yaşın bütün kuralları.
///
/// Yaşı içermez ve [toString] bandı da yazmaz: nesne loglansa da yaşa dair
/// bilgi düşmez.
@immutable
final class AgeRules {
  const AgeRules._({
    required this.band,
    required this.preset,
    required this.theme,
  });

  /// [age] yaşının kuralları. Yaş 1–99 dışındaysa [RangeError].
  factory AgeRules.forAge(int age) {
    checkAge(age);
    return AgeRules._(
      band: _bandFor(age),
      preset: AgePreset.forAge(age),
      theme: AppTheme.forAge(age),
    );
  }

  /// En küçük yaş.
  static const int minAge = 1;

  /// En büyük yaş.
  static const int maxAge = 99;

  /// Adın en az uzunluğu (karakter).
  static const int minNameLength = 1;

  /// Adın en çok uzunluğu (karakter).
  static const int maxNameLength = 24;

  /// Yaş geçerli mi (1–99).
  static bool isValidAge(int age) => age >= minAge && age <= maxAge;

  /// Yaş geçersizse [RangeError]. Hata metninde yaş yer almaz.
  static void checkAge(int age) {
    if (!isValidAge(age)) {
      throw RangeError('Yaş $minAge–$maxAge arasında olmalı');
    }
  }

  /// [name] adının sorunu; geçerliyse null.
  ///
  /// Baştaki ve sondaki boşluklar sayılmaz; uzunluk Unicode kod noktasıyla
  /// ölçülür.
  static NameIssue? checkName(String name) {
    final length = name.trim().runes.length;
    if (length < minNameLength) return NameIssue.empty;
    if (length > maxNameLength) return NameIssue.tooLong;
    return null;
  }

  static AgeBand _bandFor(int age) {
    if (age <= 3) return AgeBand.guided;
    if (age <= 6) return AgeBand.fidan;
    if (age <= 10) return AgeBand.filiz;
    if (age <= 14) return AgeBand.genc;
    return AgeBand.yetiskin;
  }

  /// Yaş bandı.
  final AgeBand band;

  /// Puan ön ayarı.
  final AgePreset preset;

  /// Otomatik tema.
  final AppTheme theme;

  /// Soru seviyesi.
  AgeLevel get contentLevel => band.contentLevel;

  /// Okuma evresi açık mı (10 yaş ve altı).
  bool get readingPhase => preset.hasReadingPhase;

  /// Otomatik sesli okuma varsayılanı: 1–6 yaşta (Ebeveyn Eşliğinde ve Fidan)
  /// açık, daha büyüklerde kapalı. Kullanıcı değiştirince seçimi kalıcıdır
  /// (`SoundPrefs.readAloud`; `null` bu varsayılan demektir). Elle okuma
  /// düğmesi bu tercihten bağımsızdır.
  bool get readAloudDefault => band == AgeBand.guided || band == AgeBand.fidan;

  /// "Yanlışa eksi puan" seçeneği görünür mü (13 yaş ve üstü). Görünmüyorsa
  /// eksi puan her zaman kapalıdır.
  bool get penaltyVisible => preset.penaltyAvailable;

  /// Yeni ayarlardaki süre kipi: Ebeveyn Eşliğinde bandında süresiz,
  /// ötekilerde klasik. Kullanıcı değiştirebilir.
  QuizMode get defaultTimeMode =>
      band == AgeBand.guided ? QuizMode.untimed : QuizMode.classic;

  /// "Bir büyükle birlikte kullanılır" notu gösterilir mi.
  bool get showsGuidedNote => band == AgeBand.guided;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AgeRules &&
          other.band == band &&
          other.preset == preset &&
          other.theme == theme;

  @override
  int get hashCode => Object.hash(band, preset, theme);

  @override
  String toString() => 'AgeRules';
}
