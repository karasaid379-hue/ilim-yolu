/// Puanlama v2'nin tek kaynağı (karar: puan yalnız `ilim_core`'da hesaplanır).
///
/// Bkz. `docs/03-puanlama-ve-siralama.md` ve
/// `test/fixtures/scoring_v2_vectors.json`. Bütün hesap tam sayıyladır; aynı
/// girdiyle uygulama ve Dal 2 sunucusu aynı puanı üretir.
///
/// - Doğru cevap: `P = (c×9000 + (100−c)×(9000−x) + 4500) ~/ 9000`,
///   `x = clamp(ms − 1000, 0, 9000)`. Hız ölçeği her modda 10 sn'dir; rahat
///   modda 10–20 sn arasındaki doğru cevap `c × 100` alır (bilinçli karar).
/// - Süresiz: her doğru cevap 100 ([UntimedRule.flatBase]).
/// - Seri bonusu: `3 × min(k − 1, 5)`.
/// - Ceza (eksi puan açıksa): 3 şıkta 50, 4 şıkta 33; 2 şıkta 0 (v2
///   düzeltmesi 2026-12-15). Süre dolması ceza almaz.
library;

import 'dart:math' as math;

import 'package:meta/meta.dart';

import '../user/age_rules.dart';
import '../user/models.dart';
import 'score_bar_geometry.dart';
import 'streak_rules.dart';

/// Süresiz modda doğru cevabın puan kuralı.
enum UntimedRule {
  /// Her doğru cevap taban puanı (100) alır; hız ölçeği yoktur.
  flatBase,
}

/// Bir turun puanlama ayarı. Kayıtta `scoring_version`,
/// `guarantee_percent`, `streak_step` ve `streak_cap` olarak saklanır; Dal 2
/// sunucusu politikayı yaş bandından değil bu alanlardan kurar
/// ([ScoringPolicy.fromPayload]).
@immutable
final class ScoringPolicy {
  /// Politika.
  ///
  /// [guaranteePercent] (`c`) 0–100 arası, [streakStep] 0–100 arası,
  /// [streakCap] 0–50 arası olmalıdır ([RangeError]). [scoringVersion]
  /// [supportedVersions] içinde değilse [UnsupportedError] atılır: bu kod
  /// başka bir sürümün formülünü bilmez.
  ScoringPolicy({
    required this.guaranteePercent,
    this.streakStep = StreakRules.step,
    this.streakCap = StreakRules.cap,
    this.scoringVersion = version,
  }) {
    if (!supportedVersions.contains(scoringVersion)) {
      throw UnsupportedError(
        'Puanlama sürümü $scoringVersion desteklenmiyor '
        '(desteklenen: ${supportedVersions.join(', ')})',
      );
    }
    RangeError.checkValueInInterval(
      guaranteePercent,
      0,
      basePoints,
      'guaranteePercent',
    );
    RangeError.checkValueInInterval(streakStep, 0, basePoints, 'streakStep');
    RangeError.checkValueInInterval(streakCap, 0, maxStreakCap, 'streakCap');
  }

  /// Ön ayarın garanti payıyla politika (seri adımı ve tavanı v2
  /// varsayılanları: 3 ve 5).
  factory ScoringPolicy.forPreset(AgePreset preset) =>
      ScoringPolicy(guaranteePercent: preset.guaranteePercent);

  /// Kayıttaki ya da giden kutusu yükündeki puanlama ayarından politika
  /// (`scoring_version`, `guarantee_percent`, `streak_step`, `streak_cap`;
  /// bkz. `encodeRoundPayload`).
  ///
  /// Alan eksikse ya da tam sayı değilse [FormatException]; değer aralık
  /// dışındaysa [RangeError]; sürüm desteklenmiyorsa [UnsupportedError].
  factory ScoringPolicy.fromPayload(Map<String, Object?> payload) {
    int field(String key) {
      final value = payload[key];
      if (value is int) return value;
      throw FormatException('Puanlama ayarında "$key" tam sayı olmalı', value);
    }

    return ScoringPolicy(
      scoringVersion: field('scoring_version'),
      guaranteePercent: field('guarantee_percent'),
      streakStep: field('streak_step'),
      streakCap: field('streak_cap'),
    );
  }

  /// Bu kodun yazdığı puanlama sürümü. İlk puanlanmış kayıttan sonraki her
  /// formül değişikliği sürümü artırır.
  static const int version = 2;

  /// Bu kodun yeniden hesaplayabildiği sürümler.
  static const Set<int> supportedVersions = {version};

  /// Seri tavanının üst sınırı (en uzun tur 50 soru).
  static const int maxStreakCap = 50;

  /// Süresiz modun kuralı.
  static const UntimedRule untimedRule = UntimedRule.flatBase;

  /// Doğru cevabın taban puanı (her zorlukta).
  static const int basePoints = 100;

  /// Tam puan toleransı (ms): bu süreye kadar doğru cevap 100 alır.
  static const int toleranceMs = 1000;

  /// Hız ölçeği (ms): bu süreden sonra doğru cevap `c × 100` alır.
  static const int speedScaleMs = 10000;

  static const int _span = speedScaleMs - toleranceMs; // 9000

  /// Puanlama sürümü (kayıtta `scoring_version`).
  final int scoringVersion;

  /// Garanti payı `c` (yüzde): en yavaş doğru cevabın puanı.
  final int guaranteePercent;

  /// Seri bonusunun adımı (v2: 3).
  final int streakStep;

  /// Seri bonusunun adım tavanı (v2: 5).
  final int streakCap;

  /// Cevap evresinin başından [answerMs] sonra verilen doğru cevabın puanı.
  ///
  /// Negatif süre toleransın içinde sayılır (100). [mode] süresizse hız
  /// ölçeği yoktur ve puan 100'dür.
  int correctPoints(int answerMs, {required QuizMode mode}) {
    if (mode == QuizMode.untimed) return basePoints;
    final c = guaranteePercent;
    final x = (answerMs - toleranceMs).clamp(0, _span);
    return (c * _span + (basePoints - c) * (_span - x) + _span ~/ 2) ~/ _span;
  }

  /// Bu cevap dahil art arda [streak] doğru için seri bonusu:
  /// `streakStep × min(k − 1, streakCap)`; k ≤ 1 iken 0.
  int streakBonus(int streak) =>
      streakStep * math.min(math.max(0, streak - 1), streakCap);

  /// [choiceCount] şıklı sorudaki yanlışın cezası (pozitif büyüklük):
  /// `(200 + (n − 1)) ~/ (2(n − 1))`, 2 ve daha az şıkta 0.
  int penaltyFor(int choiceCount) {
    if (choiceCount <= 2) return 0;
    final wrongChoices = choiceCount - 1;
    return (2 * basePoints + wrongChoices) ~/ (2 * wrongChoices);
  }

  /// [questionCount] soruluk turda ulaşılabilecek en yüksek toplam:
  /// `100n + Σ streakBonus(k)`. Yalnız test ve doğrulama içindir; ekranda
  /// gösterilmez. (`115n − 45` yalnız n ≥ 5'te doğrudur.)
  int maxTotal(int questionCount) {
    var total = 0;
    for (var k = 1; k <= questionCount; k++) {
      total += basePoints + streakBonus(k);
    }
    return total;
  }

  /// [questionCount] soruluk turun bar kapasitesi (soru sayısı × 100).
  static int capacityFor(int questionCount) =>
      ScoreBarGeometry.capacityForQuestions(questionCount);

  @override
  bool operator ==(Object other) =>
      other is ScoringPolicy &&
      other.scoringVersion == scoringVersion &&
      other.guaranteePercent == guaranteePercent &&
      other.streakStep == streakStep &&
      other.streakCap == streakCap;

  @override
  int get hashCode =>
      Object.hash(scoringVersion, guaranteePercent, streakStep, streakCap);

  @override
  // Garanti payı yazılmaz: 80, kullanıcının 10 yaş ve altında olduğunu ele
  // verir (çocuk gizliliği; loglara düşmesin).
  String toString() => 'ScoringPolicy(v$scoringVersion)';
}
