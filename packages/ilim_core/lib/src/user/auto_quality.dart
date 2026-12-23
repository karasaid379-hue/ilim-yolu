/// "Otomatik" görsel kalite: kare sürelerinden kademe seçimi (saf Dart).
///
/// Ölçüm uygulamada yapılır (Flutter `FrameTiming`: build ve raster
/// süreleri); burada yalnızca karar verilir. Bkz.
/// `docs/06-tasarim-sistemi.md` §5.
library;

import 'dart:collection';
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
    this.window = const Duration(seconds: 4),
    this.decisionInterval = const Duration(seconds: 2),
    this.minWindowFill = 0.75,
    this.upgradeCostP90 = 0.5,
    this.upgradeRasterP90 = 0.4,
    this.upgradeJank = 0.005,
    this.sustainedJank = 0.01,
    this.sustainedDecisions = 3,
    this.downgradeJank = 0.05,
    this.downgradeRasterP90 = 0.85,
    this.ceilingRetry = const Duration(days: 7),
  });

  /// Açılıştan sonra sayılmayan süre (gölgelendirici derleme takılması).
  final Duration warmup;

  /// Kademe değiştikten sonra sayılmayan süre (yeni çizim yolunun ilk
  /// kareleri).
  final Duration settle;

  /// Pencerenin süresi: kesintisiz çizimde bu kadarlık kare
  /// ([windowFrames]). Süre sabittir; tepki süresi ekran hızına bağlı
  /// değişmez.
  final Duration window;

  /// Kararın sıklığı: bu kadarlık yeni karede bir ([decisionFrames]).
  final Duration decisionInterval;

  /// Karar için pencerenin en az bu oranı dolu olmalıdır ([minSamples]).
  final double minWindowFill;

  /// Yukarı çıkmak için kare maliyeti p90 ≤ bütçe × bu.
  final double upgradeCostP90;

  /// Yukarı çıkmak için raster p90 ≤ bütçe × bu. Yüksek'te gerçek
  /// bulanıklık raster maliyetini artırır; pay bunun içindir.
  final double upgradeRasterP90;

  /// Yukarı çıkmak için takılma oranı ≤ bu. [sustainedJank] ile arasında
  /// kademe değişmez.
  final double upgradeJank;

  /// Sürekli iniş: takılma oranı art arda [sustainedDecisions] kararda > bu.
  final double sustainedJank;

  /// Sürekli iniş için gereken art arda karar sayısı.
  final int sustainedDecisions;

  /// Hızlı iniş (tek kararda): takılma oranı > bu ...
  final double downgradeJank;

  /// ... ya da raster p90 > bütçe × bu. Build süresinin ayrı bir kuralı
  /// yoktur: takılma oranına zaten girer ([FrameSample.costMicros]); camı
  /// kapatmak raster'ı ucuzlatır, yavaş build'i düzeltmez.
  final double downgradeRasterP90;

  /// İnilen kademenin yeniden denenmesi için geçmesi gereken süre: bu süre
  /// dolana kadar kalıcı tavan ([AutoQualityCeiling]) geçerlidir. Her açılışta
  /// yükselip inmeyi (takılma, ısınma maliyeti) önler.
  final Duration ceilingRetry;

  /// [now] anında geçerli tavan kaydı; yoksa ya da [ceilingRetry] dolduysa
  /// `null`. Kayıt gelecekteyse (cihaz saati geri alındı) geçen süre
  /// bilinemez: tavan kalır, süresi [now]'dan yeniden başlar. Çağıran
  /// değişen kaydı yazar; böylece tavan ne erken düşer ne de saat farkı
  /// kadar uzar.
  AutoQualityCeiling? currentCeiling(AutoQualityCeiling? stored, DateTime now) {
    if (stored == null) return null;
    final age = now.difference(stored.since);
    if (age >= ceilingRetry) return null;
    return age.isNegative
        ? AutoQualityCeiling(tier: stored.tier, since: now.toUtc())
        : stored;
  }

  /// [quality], [ceiling]'den yüksekse [ceiling] (enum sırası: high,
  /// balanced, batterySaver).
  static VisualQuality capped(VisualQuality quality, VisualQuality ceiling) =>
      quality.index < ceiling.index ? ceiling : quality;

  /// Bilinmeyen ya da geçersiz tazeleme hızında varsayılan (Hz).
  static const double defaultRefreshRate = 60;

  /// Hesaba katılan en düşük ve en yüksek tazeleme hızı (Hz).
  static const double minRefreshRate = 30, maxRefreshRate = 240;

  static double _validRate(double refreshRate) =>
      refreshRate.isFinite && refreshRate > 0
      ? refreshRate.clamp(minRefreshRate, maxRefreshRate)
      : defaultRefreshRate;

  /// Tazeleme hızından kare bütçesi (mikrosaniye): 60 Hz → 16 667,
  /// 90 Hz → 11 111, 120 Hz → 8 333, 144 Hz → 6 944. Geçersiz değerde 60 Hz.
  static int frameBudgetMicros(double refreshRate) =>
      (Duration.microsecondsPerSecond / _validRate(refreshRate)).round();

  static int _framesIn(Duration time, double refreshRate) =>
      (time.inMicroseconds *
              _validRate(refreshRate) /
              Duration.microsecondsPerSecond)
          .round();

  /// Penceredeki kare: 60 Hz'de 240, 120 Hz'de 480, 144 Hz'de 576.
  int windowFrames(double refreshRate) => _framesIn(window, refreshRate);

  /// İki karar arasındaki kare: 60 Hz'de 120, 120 Hz'de 240.
  int decisionFrames(double refreshRate) =>
      _framesIn(decisionInterval, refreshRate);

  /// Karar için gereken en az örnek: 60 Hz'de 180, 120 Hz'de 360.
  int minSamples(double refreshRate) =>
      (windowFrames(refreshRate) * minWindowFill).ceil();

  /// Hareketin bütçesi: en az 60 Hz'in bütçesi. Dengeli'den Pil dostu'na
  /// (hareketsiz zemin) inmek için cihazın 60 kare/sn'yi de tutturamaması
  /// gerekir; 120 Hz ekranda 90 kare/sn veren cihaz hareketini kaybetmez.
  static int motionBudgetMicros(int budgetMicros) =>
      math.max(budgetMicros, frameBudgetMicros(defaultRefreshRate));

  /// [current] kademeden inişin bütçesi: Yüksek'te ekranınki, Dengeli'de
  /// [motionBudgetMicros].
  static int _downgradeBudget(VisualQuality current, double refreshRate) {
    final budget = frameBudgetMicros(refreshRate);
    return current == VisualQuality.high ? budget : motionBudgetMicros(budget);
  }

  /// Bu karar sürekli inişe sayılır mı: takılma > [sustainedJank]. İzleyici
  /// art arda kaç kararda sayıldığını [decide]'a verir.
  bool overruns({
    required List<FrameSample> samples,
    required double refreshRate,
    required VisualQuality current,
  }) =>
      FrameStats.of(samples, _downgradeBudget(current, refreshRate)).jankRatio >
      sustainedJank;

  /// [current] kademede [samples] penceresine göre yeni kademe; değişiklik
  /// yoksa `null`. [ceiling] çıkılabilecek en yüksek kademedir (kalıcı
  /// tavan ya da bu oturumdaki bir iniş; inilen kademeye dönülmez).
  /// [overrunStreak] bu karar dahil art arda [overruns] sayısıdır.
  VisualQuality? decide({
    required List<FrameSample> samples,
    required double refreshRate,
    required VisualQuality current,
    VisualQuality ceiling = VisualQuality.high,
    int overrunStreak = 0,
  }) {
    if (samples.length < minSamples(refreshRate)) return null;

    final below = _below(current);
    if (below != null) {
      final budget = _downgradeBudget(current, refreshRate);
      final s = FrameStats.of(samples, budget);
      if (s.jankRatio > downgradeJank ||
          s.p90RasterMicros > budget * downgradeRasterP90 ||
          overrunStreak >= sustainedDecisions) {
        return below;
      }
    }

    final budget = frameBudgetMicros(refreshRate);
    final stats = FrameStats.of(samples, budget);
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

  /// Bir alt kademe.
  static VisualQuality? _below(VisualQuality q) =>
      q == VisualQuality.values.last ? null : VisualQuality.values[q.index + 1];
}

/// Bir oturum boyunca "Otomatik" kademeyi izler.
///
/// - Açılıştaki ilk [AutoQualityPolicy.warmup] ve her kademe değişikliğinden
///   sonraki [AutoQualityPolicy.settle] sayılmaz.
/// - Son [AutoQualityPolicy.windowFrames] örnek tutulur; karar her
///   [AutoQualityPolicy.decisionFrames] örnekte bir verilir.
/// - Ekranın hızı çalışırken değişebilir (uyarlamalı ekranlar): pencere yeni
///   hıza göre kısalır ya da uzar. Örnekler süredir, takılma sayısı değil;
///   her karar bütün pencereyi o anki bütçeyle yeniden değerlendirir.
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
       _ceiling = ceiling;

  /// Eşikler.
  final AutoQualityPolicy policy;

  VisualQuality _current;
  VisualQuality _ceiling;
  final ListQueue<FrameSample> _samples = ListQueue();
  int _sinceDecision = 0;
  int _overrunStreak = 0;
  Duration _ignoreUntil = Duration.zero;
  bool _started = false;
  bool _resumed = false;

  /// Şu anki kademe.
  VisualQuality get current => _current;

  /// Çıkılabilecek en yüksek kademe (kalıcı tavan ve bu oturumdaki inişler).
  VisualQuality get ceiling => _ceiling;

  /// Tampondaki örnek sayısı.
  int get sampleCount => _samples.length;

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

    _samples.addLast(sample);
    final window = policy.windowFrames(refreshRate);
    while (_samples.length > window) {
      _samples.removeFirst();
    }
    _sinceDecision++;
    if (_samples.length < policy.minSamples(refreshRate) ||
        _sinceDecision < policy.decisionFrames(refreshRate)) {
      return null;
    }
    _sinceDecision = 0;

    final samples = _samples.toList(growable: false);
    _overrunStreak =
        policy.overruns(
          samples: samples,
          refreshRate: refreshRate,
          current: _current,
        )
        ? _overrunStreak + 1
        : 0;
    final decided = policy.decide(
      samples: samples,
      refreshRate: refreshRate,
      current: _current,
      ceiling: _ceiling,
      overrunStreak: _overrunStreak,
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
    _samples.clear();
    _sinceDecision = 0;
    _overrunStreak = 0;
  }
}
