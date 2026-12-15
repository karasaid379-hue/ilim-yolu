/// "Otomatik" görsel kalite: kare sürelerinden kademe seçimi (saf Dart).
///
/// Ölçüm uygulamada yapılır (Flutter `FrameTiming`: build ve raster
/// süreleri); burada yalnızca karar verilir. Bkz.
/// `docs/06-tasarim-sistemi.md` §5.
library;

import 'dart:math' as math;

import 'package:meta/meta.dart';

import 'theme.dart';

/// Bir karenin süreleri.
@immutable
final class FrameSample {
  /// Örnek.
  const FrameSample({required this.buildMicros, required this.rasterMicros});

  /// UI iş parçacığı (build, layout, paint) süresi, mikrosaniye.
  final int buildMicros;

  /// Raster iş parçacığı süresi, mikrosaniye. Bulanıklık burada ödenir.
  final int rasterMicros;

  /// Karenin maliyeti: iki iş parçacığı ardışık değil koşut çalışır; kare
  /// ikisinden yavaş olanı kadar sürer.
  int get costMicros => math.max(buildMicros, rasterMicros);

  @override
  bool operator ==(Object other) =>
      other is FrameSample &&
      other.buildMicros == buildMicros &&
      other.rasterMicros == rasterMicros;

  @override
  int get hashCode => Object.hash(buildMicros, rasterMicros);
}

/// Bir örnek penceresinin özeti.
@immutable
final class FrameStats {
  /// Özet.
  const FrameStats({
    required this.count,
    required this.p90CostMicros,
    required this.p90RasterMicros,
    required this.jankRatio,
  });

  /// [samples] için özet; takılma [budgetMicros]'u aşan karelerin oranıdır.
  factory FrameStats.of(Iterable<FrameSample> samples, int budgetMicros) {
    final list = samples.toList();
    if (list.isEmpty) {
      return const FrameStats(
        count: 0,
        p90CostMicros: 0,
        p90RasterMicros: 0,
        jankRatio: 0,
      );
    }
    final costs = [for (final s in list) s.costMicros]..sort();
    final rasters = [for (final s in list) s.rasterMicros]..sort();
    final janky = costs.where((c) => c > budgetMicros).length;
    return FrameStats(
      count: list.length,
      p90CostMicros: _percentile(costs, 0.9),
      p90RasterMicros: _percentile(rasters, 0.9),
      jankRatio: janky / list.length,
    );
  }

  /// Örnek sayısı.
  final int count;

  /// Kare maliyetinin 90. yüzdeliği (mikrosaniye).
  final int p90CostMicros;

  /// Raster süresinin 90. yüzdeliği (mikrosaniye).
  final int p90RasterMicros;

  /// Bütçeyi aşan karelerin oranı (0–1).
  final double jankRatio;

  /// En yakın sıra yöntemi; [sorted] artan sıralıdır.
  static int _percentile(List<int> sorted, double p) {
    final rank = (p * sorted.length).ceil() - 1;
    return sorted[rank.clamp(0, sorted.length - 1)];
  }
}

/// "Otomatik"in kalıcı tavanı: bir kademeden inilince o kademenin altı
/// ([tier]) [since] anından başlayarak [AutoQualityPolicy.ceilingRetry]
/// boyunca tavandır; sonraki açılışlar da o kademeye ve üstüne çıkmaz.
@immutable
final class AutoQualityCeiling {
  /// Tavan.
  const AutoQualityCeiling({required this.tier, required this.since});

  /// Çıkılabilecek en yüksek kademe.
  final VisualQuality tier;

  /// İnişin anı (cihaz saati; yalnızca bekleme süresi içindir, puana
  /// girmez).
  final DateTime since;

  @override
  bool operator ==(Object other) =>
      other is AutoQualityCeiling &&
      other.tier == tier &&
      other.since.isAtSameMomentAs(since);

  @override
  int get hashCode => Object.hash(tier, since.microsecondsSinceEpoch);

  @override
  String toString() => 'AutoQualityCeiling(${tier.name}, $since)';
}

/// Otomatik kalitenin eşikleri.
///
/// Oranlar kare bütçesine göredir (bütçe = 1 / ekran tazeleme hızı).
@immutable
final class AutoQualityPolicy {
  /// Eşikler.
  const AutoQualityPolicy({
    this.warmup = const Duration(seconds: 3),
    this.settle = const Duration(seconds: 2),
    this.windowSize = 240,
    this.minSamples = 180,
    this.evaluateEvery = 120,
    this.upgradeCostP90 = 0.5,
    this.upgradeRasterP90 = 0.4,
    this.upgradeJank = 0.01,
    this.downgradeJank = 0.05,
    this.downgradeRasterP90 = 0.85,
    this.ceilingRetry = const Duration(days: 7),
  });

  /// Açılıştan sonra sayılmayan süre (gölgelendirici derleme takılması).
  final Duration warmup;

  /// Kademe değiştikten sonra sayılmayan süre (yeni çizim yolunun ilk
  /// kareleri).
  final Duration settle;

  /// Halka tamponun boyu (en yeni örnekler).
  final int windowSize;

  /// Karar için gereken en az örnek.
  final int minSamples;

  /// Kararın kaç yeni örnekte bir verileceği (seyrek karar).
  final int evaluateEvery;

  /// Yukarı çıkmak için kare maliyeti p90 ≤ bütçe × bu.
  final double upgradeCostP90;

  /// Yukarı çıkmak için raster p90 ≤ bütçe × bu. Yüksek'te gerçek
  /// bulanıklık raster maliyetini artırır; pay bunun içindir.
  final double upgradeRasterP90;

  /// Yukarı çıkmak için takılma oranı ≤ bu.
  final double upgradeJank;

  /// Aşağı inmek için takılma oranı > bu ...
  final double downgradeJank;

  /// ... ya da raster p90 > bütçe × bu.
  final double downgradeRasterP90;

  /// İnilen kademenin yeniden denenmesi için geçmesi gereken süre: bu süre
  /// dolana kadar kalıcı tavan ([AutoQualityCeiling]) geçerlidir. Her açılışta
  /// yükselip inmeyi (takılma, ısınma maliyeti) önler.
  final Duration ceilingRetry;

  /// [now] anında geçerli tavan: kayıt yoksa ya da [ceilingRetry] dolduysa
  /// [VisualQuality.high] (sınır yok). Kayıt gelecekteyse (cihaz saati geri
  /// alındı) süre ölçülemez; tavan düşer, gerekirse yeniden iner.
  VisualQuality activeCeiling(AutoQualityCeiling? stored, DateTime now) {
    if (stored == null) return VisualQuality.high;
    final age = now.difference(stored.since);
    if (age.isNegative || age >= ceilingRetry) return VisualQuality.high;
    return stored.tier;
  }

  /// [quality], [ceiling]'den yüksekse [ceiling] (enum sırası: high,
  /// balanced, batterySaver).
  static VisualQuality capped(VisualQuality quality, VisualQuality ceiling) =>
      quality.index < ceiling.index ? ceiling : quality;

  /// Bilinmeyen ya da geçersiz tazeleme hızında varsayılan (Hz).
  static const double defaultRefreshRate = 60;

  /// Hesaba katılan en düşük ve en yüksek tazeleme hızı (Hz).
  static const double minRefreshRate = 30, maxRefreshRate = 240;

  /// Tazeleme hızından kare bütçesi (mikrosaniye): 60 Hz → 16 667,
  /// 120 Hz → 8 333. Geçersiz değerde 60 Hz.
  static int frameBudgetMicros(double refreshRate) {
    final hz = refreshRate.isFinite && refreshRate > 0
        ? refreshRate.clamp(minRefreshRate, maxRefreshRate)
        : defaultRefreshRate;
    return (Duration.microsecondsPerSecond / hz).round();
  }

  /// Hareketin bütçesi: en az 60 Hz'in bütçesi. Dengeli'den Pil dostu'na
  /// (hareketsiz zemin) inmek için cihazın 60 kare/sn'yi de tutturamaması
  /// gerekir; 120 Hz ekranda 90 kare/sn veren cihaz hareketini kaybetmez.
  static int motionBudgetMicros(int budgetMicros) =>
      math.max(budgetMicros, frameBudgetMicros(defaultRefreshRate));

  /// [current] kademede [samples] penceresine göre yeni kademe; değişiklik
  /// yoksa `null`. [ceiling] çıkılabilecek en yüksek kademedir (kalıcı
  /// tavan ya da bu oturumdaki bir iniş; inilen kademeye dönülmez).
  VisualQuality? decide({
    required List<FrameSample> samples,
    required double refreshRate,
    required VisualQuality current,
    VisualQuality ceiling = VisualQuality.high,
  }) {
    if (samples.length < minSamples) return null;
    final budget = frameBudgetMicros(refreshRate);
    final stats = FrameStats.of(samples, budget);

    bool heavy(int budgetMicros, FrameStats s) =>
        s.jankRatio > downgradeJank ||
        s.p90RasterMicros > budgetMicros * downgradeRasterP90;

    switch (current) {
      case VisualQuality.high:
        if (heavy(budget, stats)) return VisualQuality.balanced;
      case VisualQuality.balanced:
        final motion = motionBudgetMicros(budget);
        final motionStats = motion == budget
            ? stats
            : FrameStats.of(samples, motion);
        if (heavy(motion, motionStats)) return VisualQuality.batterySaver;
      case VisualQuality.batterySaver:
        break;
    }

    final up = _above(current);
    if (up == null || up.index < ceiling.index) return null;
    final light =
        stats.jankRatio <= upgradeJank &&
        stats.p90CostMicros <= budget * upgradeCostP90 &&
        stats.p90RasterMicros <= budget * upgradeRasterP90;
    return light ? up : null;
  }

  /// Bir üst kademe (enum sırası: high, balanced, batterySaver).
  static VisualQuality? _above(VisualQuality q) =>
      q.index == 0 ? null : VisualQuality.values[q.index - 1];
}

/// Bir oturum boyunca "Otomatik" kademeyi izler.
///
/// - Açılıştaki ilk [AutoQualityPolicy.warmup] ve her kademe değişikliğinden
///   sonraki [AutoQualityPolicy.settle] sayılmaz.
/// - Örnekler halka tamponda tutulur; karar her
///   [AutoQualityPolicy.evaluateEvery] örnekte bir verilir.
/// - Histerezis: bir kademeden inildiyse o kademeye ya da üstüne çıkılmaz.
///   Tavan [ceiling] ile dışarıdan (kalıcı kayıttan) da verilir; iniş
///   tavanı düşürür, çağıran yeni tavanı kaydeder ([AutoQualityCeiling]).
/// - Ölçüm durup yeniden başlarsa ([resume]) tampon boşaltılır ve ilk
///   [AutoQualityPolicy.settle] sayılmaz.
/// - Kademe değişince tampon boşaltılır: eski çizim yolunun örnekleri yeni
///   kademeyi temsil etmez.
final class AutoQualityTracker {
  /// İzleyici; [start] öğrenilmiş kademe ya da (yoksa) Dengeli, [ceiling]
  /// geçerli kalıcı tavan. [start] tavandan yüksekse tavandan başlanır (ör.
  /// kapanırken Yüksek kaydedilmiş ama sonra inilmiş).
  AutoQualityTracker({
    VisualQuality start = VisualQuality.balanced,
    VisualQuality ceiling = VisualQuality.high,
    this.policy = const AutoQualityPolicy(),
  }) : _current = AutoQualityPolicy.capped(start, ceiling),
       _ceiling = ceiling,
       _ring = List<FrameSample?>.filled(policy.windowSize, null);

  /// Eşikler.
  final AutoQualityPolicy policy;

  VisualQuality _current;
  VisualQuality _ceiling;
  final List<FrameSample?> _ring;
  int _next = 0;
  int _filled = 0;
  int _sinceDecision = 0;
  Duration _ignoreUntil = Duration.zero;
  bool _started = false;
  bool _resumed = false;

  /// Şu anki kademe.
  VisualQuality get current => _current;

  /// Çıkılabilecek en yüksek kademe (kalıcı tavan ve bu oturumdaki inişler).
  VisualQuality get ceiling => _ceiling;

  /// Tampondaki örnek sayısı.
  int get sampleCount => _filled;

  /// Ölçüm durdu ve yeniden başlıyor (ör. el ile seçimden Otomatik'e
  /// dönüş, Cam'a geçiş). Eski örnekler atılır; sonraki ilk karenin anından
  /// başlayarak [AutoQualityPolicy.settle] sayılmaz. Hiç kare gelmediyse
  /// açılış ısınması zaten geçerlidir.
  void resume() {
    if (!_started) return;
    _clear();
    _resumed = true;
  }

  /// Bir kare ekler. [elapsed] karenin monotonik anıdır (her kare kendi
  /// anıyla; aynı saat), [refreshRate] ekranın tazeleme hızıdır (Hz).
  /// Kademe değiştiyse yeni kademeyi, yoksa `null` döner.
  VisualQuality? add(
    FrameSample sample, {
    required Duration elapsed,
    required double refreshRate,
  }) {
    if (!_started) {
      _started = true;
      _ignoreUntil = elapsed + policy.warmup;
    } else if (_resumed) {
      _resumed = false;
      _ignoreUntil = elapsed + policy.settle;
    }
    if (elapsed < _ignoreUntil) return null;

    _ring[_next] = sample;
    _next = (_next + 1) % _ring.length;
    if (_filled < _ring.length) _filled++;
    _sinceDecision++;
    if (_filled < policy.minSamples || _sinceDecision < policy.evaluateEvery) {
      return null;
    }
    _sinceDecision = 0;

    final decided = policy.decide(
      samples: [for (final s in _ring) ?s],
      refreshRate: refreshRate,
      current: _current,
      ceiling: _ceiling,
    );
    if (decided == null || decided == _current) return null;
    if (decided.index > _current.index) {
      // İnildi: eski kademeye dönülmez (çağıran tavanı kalıcı kaydeder).
      _ceiling = decided;
    }
    _current = decided;
    _clear();
    _ignoreUntil = elapsed + policy.settle;
    return decided;
  }

  void _clear() {
    _ring.fillRange(0, _ring.length, null);
    _next = 0;
    _filled = 0;
    _sinceDecision = 0;
  }
}
