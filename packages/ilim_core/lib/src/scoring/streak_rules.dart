/// Seri kuralları (puanlama v2): bonus adımı, tavan ve rozet seviyesi.
///
/// Bkz. `docs/03-puanlama-ve-siralama.md`. Bonus `3 × min(k − 1, 5)`;
/// rozet x2…x6, k > 6'da x6 kalır. Bu kurallar yaşa bağlı değildir.
library;

import 'dart:math' as math;

/// Seri sabitleri ve rozet seviyesi.
abstract final class StreakRules {
  /// Seri bonusunun adımı (puan): her art arda doğruda +3.
  static const int step = 3;

  /// Bonusun büyüdüğü en çok adım sayısı: bonus en çok `step × cap` = 15.
  static const int cap = 5;

  /// Rozetin göründüğü en küçük seri (x2).
  static const int minBadge = 2;

  /// En büyük rozet seviyesi (x6): bonus tavanına ulaşılan seri.
  static const int maxBadge = cap + 1;

  /// [streak] (bu cevap dahil art arda doğru sayısı) için bonus:
  /// `step × min(k − 1, cap)`; k ≤ 1 iken 0.
  static int bonusFor(int streak) =>
      step * math.min(math.max(0, streak - 1), cap);

  /// [streak] için rozet seviyesi: 0 (görünmez) ya da 2–6.
  static int badgeLevel(int streak) =>
      streak < minBadge ? 0 : math.min(streak, maxBadge);
}
