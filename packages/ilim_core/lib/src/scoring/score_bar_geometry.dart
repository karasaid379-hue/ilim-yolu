/// Puan barının oranları (saf Dart; puan hesaplamaz).
///
/// Bkz. `docs/03-puanlama-ve-siralama.md` §3: bar kapasitesi = soru sayısı ×
/// 100; doluluk = (ham puan + seri bonusu) / kapasite; kapasitede bar uçtan
/// uca dolar, fazlası aynı barın sağ ucundan sola ilerleyen taşma tonunda
/// birikir;
/// yıldızlar toplamın kapasiteye oranı %30, %60, %80'e ulaşınca yanar.
library;

import 'dart:math' as math;

import 'package:meta/meta.dart';

/// Soru başına bar kapasitesi (tokens.json `shared.score.barCapacityPerQuestion`).
const int scoreBarCapacityPerQuestion = 100;

/// Yıldız eşikleri: toplamın bar kapasitesine oranı
/// (tokens.json `shared.score.starThresholds`).
const List<double> scoreStarThresholds = [0.3, 0.6, 0.8];

/// Verilen ham puan, seri bonusu ve kapasiteden barın katman oranlarını
/// çıkarır. Değerler 0–1 arasıdır ve barın tam boyuna göredir.
///
/// Bu sınıf puan hesaplamaz: [rawScore] ve [streakBonus] puanlama
/// motorundan gelir, burada yalnızca çizim oranlarına çevrilir.
@immutable
class ScoreBarGeometry {
  /// [capacity] pozitif olmalıdır.
  const ScoreBarGeometry({
    required this.rawScore,
    required this.streakBonus,
    required this.capacity,
  }) : assert(capacity > 0, 'capacity pozitif olmalı');

  /// Soru sayısından kapasiteyi kurar (soru sayısı × 100).
  factory ScoreBarGeometry.forQuestions({
    required int rawScore,
    required int streakBonus,
    required int questionCount,
  }) => ScoreBarGeometry(
    rawScore: rawScore,
    streakBonus: streakBonus,
    capacity: capacityForQuestions(questionCount),
  );

  /// Soru sayısı × 100 (en az bir soru).
  static int capacityForQuestions(int questionCount) =>
      math.max(1, questionCount) * scoreBarCapacityPerQuestion;

  /// Ham puan (cezalar varsa eksi olabilir).
  final int rawScore;

  /// Seri bonusu (eksi değer 0 sayılır).
  final int streakBonus;

  /// Bar kapasitesi; barın tam boyu.
  final int capacity;

  int get _bonus => math.max(0, streakBonus);

  /// Bara giren toplam: `max(0, ham puan + seri bonusu)`.
  int get total => math.max(0, rawScore + _bonus);

  /// Toplamın kapasiteye oranı (1'i aşabilir; yalnızca eşik ve yıldız için).
  double get ratio => total / capacity;

  /// Görünen ham puan: `min(max(0, ham), toplam)` (karar 11). Görünen ham +
  /// görünen bonus her zaman [total]'e eşittir; ham −20 + bonus 15 → 0/0,
  /// ham −40 + bonus 60 → 0/20.
  int get visibleRaw => math.min(math.max(0, rawScore), total);

  /// Görünen bonus: `toplam − görünen ham` (her zaman ≥ 0).
  int get visibleBonus => total - visibleRaw;

  /// Ham puan katmanının sağ ucu (0–1): görünen ham puanın kapasiteye oranı.
  double get rawFraction => (visibleRaw / capacity).clamp(0.0, 1.0);

  /// Taban katmanların (ham + bonus) sağ ucu. Toplam kapasitedeyse tam 1.0.
  double get fillFraction => total >= capacity ? 1.0 : total / capacity;

  /// Altın bonus katmanı: [rawFraction] ile [fillFraction] arasında.
  double get bonusFraction => math.max(0, fillFraction - rawFraction);

  /// Bar uçtan uca dolu mu (toplam ≥ kapasite).
  bool get isFull => total >= capacity;

  /// Kapasite aşıldı mı (taşma katmanı görünür).
  bool get isOverflowing => total > capacity;

  /// Taşma tonunun boyu: aşan puanın kapasiteye oranı (1105 / 1000 → 0.105),
  /// barın sağ ucundan sola doğru ölçülür. En çok 1.0.
  double get overflowFraction =>
      isOverflowing ? ((total - capacity) / capacity).clamp(0.0, 1.0) : 0.0;

  /// Yeni puanın ya da düşen yıldızın ineceği yer: taşmada barın sağ ucu
  /// (sol taraf değişmez), değilse taban katmanların ucu.
  double get frontFraction => isOverflowing ? 1.0 : fillFraction;

  /// Soru dilimi sayısı (kapasite / 100, en az 1).
  int get sliceCount =>
      math.max(1, (capacity / scoreBarCapacityPerQuestion).round());

  /// Dilim çizgilerinin konumları (iki uç hariç).
  List<double> get sliceBoundaries => [
    for (var i = 1; i < sliceCount; i++) i / sliceCount,
  ];

  /// Her eşiğin geçilip geçilmediği ([scoreStarThresholds] sırasıyla).
  List<bool> get starsReached => [
    for (final t in scoreStarThresholds) _reached(t),
  ];

  /// Kazanılan yıldız sayısı (0–3). 715 / 1000 → 2.
  int get stars => starsReached.where((r) => r).length;

  // Kayan nokta yuvarlamasını önlemek için tam sayıyla karşılaştırılır:
  // total / capacity >= t  ⇔  total * 1000 >= t * 1000 * capacity.
  bool _reached(double threshold) =>
      total * 1000 >= (threshold * 1000).round() * capacity;

  @override
  bool operator ==(Object other) =>
      other is ScoreBarGeometry &&
      other.rawScore == rawScore &&
      other.streakBonus == streakBonus &&
      other.capacity == capacity;

  @override
  int get hashCode => Object.hash(rawScore, streakBonus, capacity);

  @override
  String toString() =>
      'ScoreBarGeometry(raw: $rawScore, bonus: $streakBonus, '
      'capacity: $capacity)';
}
