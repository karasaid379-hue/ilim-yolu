import 'dart:math' as math;
import 'dart:ui' as ui show Gradient;
import 'dart:ui' show lerpDouble;

import 'package:flutter/rendering.dart';

import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_l10n/ilim_l10n.dart';
import 'package:material_ui/material_ui.dart';

import '../foundation/iy_keyframes.dart';
import '../foundation/iy_visual_settings.dart';
import '../theme/iy_theme.dart';
import '../tokens/iy_motion.dart';
import '../tokens/iy_palette.dart';
import '../tokens/iy_score.dart';
import 'score_clock.dart';
import 'score_shapes.dart';

/// Ham puanın ve taban katmanların (ham + bonus) çizilen sağ uçları.
@immutable
class _Fill {
  const _Fill(this.raw, this.fill);

  factory _Fill.of(ScoreBarGeometry g) => _Fill(g.rawFraction, g.fillFraction);

  final double raw, fill;

  static _Fill lerp(_Fill a, _Fill b, double t) =>
      _Fill(lerpDouble(a.raw, b.raw, t)!, lerpDouble(a.fill, b.fill, t)!);

  @override
  bool operator ==(Object other) =>
      other is _Fill && other.raw == raw && other.fill == fill;

  @override
  int get hashCode => Object.hash(raw, fill);
}

/// Puan barı (v4 "Nur akışı"): ham puan dolgusu, altın bonus katmanı, soru
/// dilimleri, sekiz kollu yıldız eşik işaretleri (%30/%60/%80) ve taşmada
/// sağ uçtan saçılan yıldız parıltısı.
///
/// Bar puan hesaplamaz; verilen [rawScore], [streakBonus] ve [capacity]
/// değerlerini [ScoreBarGeometry] ile çizer. Kapasite barın tam boyudur:
/// toplam kapasiteye eşitse bar uçtan uca dolar ("Doldu!" ışık süpürmesi,
/// [onFilled]). Aşarsa bar yeniden dolmaz: dolu barın rengi sağ uçtan sola
/// doğru, aşan puanın kapasiteye oranı kadar ve yavaşça taşma tonuna dönüşür
/// (sol taraf aynı kalır); her ek puanda uçtan yıldızlar saçılır; bar sakin
/// bir nefesle parlar ve "Taştı" etiketi görünür. Sayı toplamdır (ham puan
/// + bonus, en az 0; karar 9, 2026-12-15): bonus damlası bara değince sayı
/// da artar. En yüksek puan ve yüzde hiçbir yerde gösterilmez. Ekran
/// okuyucu toplamı, taşmada "taştı" ekiyle okur.
///
/// [pendingDrop] pozitif olunca [badge] yuvasındaki rozetten bara bir bonus
/// damlası iner; damla bara değince [onDropLanded] çağrılır (çağıran bonusu
/// [streakBonus]'a katar ve [pendingDrop]'u temizler).
///
/// Bütün efektler tek bir [AnimationController] ile çizilir; saat yalnızca
/// geçiş, tek seferlik efekt ya da taşma nefesi varken çalışır. "Hareketi
/// azalt" açıkken değerler anında son hâline gelir; pop, dönüş, halka ve
/// süpürme yoktur, nefes orta değerde durur. "Pil dostu" kalitede yalnızca
/// nefes durur. "Şeffaflığı azalt" açıkken iz opak, ışımalar yok, taşma
/// sınırı keskin çizgidir.
class IyScoreBar extends StatefulWidget {
  /// Barı kurar. [capacity] pozitif olmalıdır (soru sayısı × 100).
  const IyScoreBar({
    required this.rawScore,
    required this.streakBonus,
    required this.capacity,
    this.pendingDrop,
    this.badge,
    this.numberAccessory,
    this.onDropLanded,
    this.onFilled,
    this.onStarLit,
    this.showHeader = true,
    super.key,
  }) : assert(capacity > 0, 'capacity pozitif olmalı');

  /// Başlık satırı (sayı, "Taştı" etiketi, rozet yuvası) çizilsin mi.
  /// Kapalıyken yalnız bar çizilir ve ekran okuyucu anlamını çağıran verir
  /// (sonuç ekranı sayıyı kendi düzeniyle yazar).
  final bool showHeader;

  /// Ham puan (eksi olabilir).
  final int rawScore;

  /// Seri bonusu; altın katman olarak çizilir ve sayıya (toplam) girer.
  final int streakBonus;

  /// Bar kapasitesi (soru sayısı × 100).
  final int capacity;

  /// Düşmekte olan bonus damlası. Pozitif değere geçince damla başlar.
  final int? pendingDrop;

  /// Satırın sağındaki yuva (seri rozeti); damla buradan kopar.
  final Widget? badge;

  /// Başlık satırının son öğesinin (sayı ya da taşınca "Taştı!" etiketi)
  /// hemen sağında, araya `header.gap` bırakılarak ve yerleşimi etkilemeden
  /// çizilen öğe: doğru cevaptaki "+puan" yükselişi. Alt kenarı o öğenin
  /// alt kenarıyla hizalıdır. Sağda yer yoksa (büyük metin, çok basamak)
  /// satırın üstüne, sağa yaslı çizilir. Metin ölçeği ve basamak sayısı ne
  /// olursa olsun sayının, etiketin ve seri rozetinin üstüne binmez. Dokunuş
  /// almaz.
  final Widget? numberAccessory;

  /// Damla bara değdiğinde.
  final VoidCallback? onDropLanded;

  /// Bar kapasiteye ulaştığında ("Doldu!" anı; titreşim ve ses için).
  final VoidCallback? onFilled;

  /// Bir eşik işareti (%30, %60, %80) yandığında, yanan işaret sayısıyla
  /// (1–3). Dolgu eşiğe vardığı karede çağrılır: ışıltı sesi görselle aynı
  /// anda gelir. Hareketi azalt açıkken değer değiştiği karenin sonunda
  /// çağrılır. Bar kurulurken zaten yanık olan işaretler için çağrılmaz.
  final ValueChanged<int>? onStarLit;

  @override
  State<IyScoreBar> createState() => IyScoreBarState();

  /// Üç eşik işaretinin (%30, %60, %80) bar kutusundaki çizim
  /// dikdörtgenleri (dinlenme hâli, kontur dahil). İşaretler barın yatay
  /// sınırlarının içinde kalır: uç işareti (ve gerekirse diğerleri) kendi
  /// yarıçapı kadar içeri çekilir, sayfa kenarından taşmaz.
  static List<Rect> markerRects(Size bar, IyScoreStarLook star) {
    final stroke = math.max(star.offWidth, star.outlineWidth) / 2;
    return [
      for (final at in scoreStarThresholds)
        _markerRect(bar, star, at, star.size / 2, stroke),
    ];
  }

  static Rect _markerRect(
    Size bar,
    IyScoreStarLook star,
    double at,
    double r,
    double stroke,
  ) {
    final reach = r + stroke;
    final cx = bar.width <= 2 * reach
        ? bar.width / 2
        : (at * bar.width).clamp(reach, bar.width - reach);
    return Rect.fromCircle(center: Offset(cx, star.centerY), radius: reach);
  }
}

/// [IyScoreBar] durumu. Çizilen değerler test için okunabilir.
class IyScoreBarState extends State<IyScoreBar>
    with SingleTickerProviderStateMixin {
  static const double _never = -1e9;
  static const int _markers = 3;

  late final ScoreClock _clock = ScoreClock(this);
  final GlobalKey _stackKey = GlobalKey();
  final GlobalKey _badgeKey = GlobalKey();
  final GlobalKey _barKey = GlobalKey();
  final _BarCache _cache = _BarCache();

  late ScoreBarGeometry _geometry = _geometryOf(widget);

  // Taban dolgu geçişi (scoreFill, easeFill).
  late _Fill _fillFrom = _Fill.of(_geometry);
  late _Fill _fillTo = _fillFrom;
  double _fillStart = _never;

  // Taşma renk cephesi geçişi (overflowShift, easeOverflow); dolgu bara
  // ulaşmadan başlamaz.
  late double _overFrom = _geometry.overflowFraction;
  late double _overTo = _overFrom;
  double _overStart = _never;

  // "Taştı" etiketi bu andan itibaren görünür; pop da bu anda başlar.
  double _tagFrom = _never;

  // Taşma parıltısı: her ek puanda barın sağ ucundan yıldızlar saçılır.
  // [_spillSeed] her saçılmada artar, yıldızların açısı kayar.
  double _spillStart = _never;
  int _spillCount = 0;

  bool _fillPending = false;
  double _sweepStart = _never;
  final List<double> _litStart = List<double>.filled(_markers, _never);
  late final List<bool> _litShown = _litFor(_fillTo);
  int _popCount = 0;

  bool _dropActive = false;
  bool _dropMeasured = false;
  bool _landed = false;
  double _dropStart = _never;
  Offset _dropFrom = Offset.zero;
  Offset _dropTo = Offset.zero;
  double _dropBarTop = 0;

  bool _motionOn = true;
  bool _loopsOn = true;
  bool _solid = false;
  late IyTheme _iy;

  static ScoreBarGeometry _geometryOf(IyScoreBar w) => ScoreBarGeometry(
    rawScore: w.rawScore,
    streakBonus: w.streakBonus,
    capacity: w.capacity,
  );

  static List<bool> _litFor(_Fill f) => [
    for (final t in scoreStarThresholds) f.fill >= t - 1e-9,
  ];

  // ---- Test için okunan değerler ----

  /// Şu an çizilen ham puan ucu (0–1).
  @visibleForTesting
  double get displayedRaw => _fillAt(_clock.now).raw;

  /// Şu an çizilen taban dolgu ucu (0–1).
  @visibleForTesting
  double get displayedFill => _fillAt(_clock.now).fill;

  /// Şu an çizilen taşma renk cephesi (0–1, bar boyuna göre).
  @visibleForTesting
  double get displayedOverflow => _overAt(_clock.now);

  /// Ön kenar ışığının saydamlık çarpanı.
  @visibleForTesting
  double get leadFactor => _leadAt(_clock.now);

  /// Yanan işaretler (%30, %60, %80).
  @visibleForTesting
  List<bool> get litMarkers => List.unmodifiable(_litFor(_fillAt(_clock.now)));

  /// Şimdiye kadar başlayan işaret pop'u (ve halkası) sayısı.
  @visibleForTesting
  int get popCount => _popCount;

  /// Saat çalışıyor mu.
  @visibleForTesting
  bool get clockRunning => _clock.isRunning;

  /// "Doldu!" süpürmesi sürüyor mu.
  @visibleForTesting
  bool get sweepActive =>
      _active(_sweepStart, _iy.motion.fullSweep, _clock.now);

  /// Taşma geçişinin başlangıcı ve bitişi (saat saniyesi; test için).
  @visibleForTesting
  ({double start, double end}) get overflowWindow =>
      (start: _overStart, end: _overStart + _overSeconds);

  /// Saatin şu anki değeri (saniye).
  @visibleForTesting
  double get clockNow => _clock.now;

  /// Şimdiye kadar başlayan taşma parıltısı (yıldız saçılması) sayısı.
  @visibleForTesting
  int get spillCount => _spillCount;

  /// Taşma parıltısı sürüyor mu.
  @visibleForTesting
  bool get spillActive =>
      _active(_spillStart, _iy.motion.overflowSpill, _clock.now);

  /// Düşen yıldızın iniş noktası (bileşenin kendi koordinatında).
  @visibleForTesting
  Offset get dropTarget => _dropTo;

  /// "Taştı" etiketinin ölçeği.
  @visibleForTesting
  double get tagScale => _tagScale();

  @override
  void initState() {
    super.initState();
    _clock.controller.addListener(_tick);
    if ((widget.pendingDrop ?? 0) > 0) _startDrop();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _iy = IyTheme.of(context);
    final visual = IyVisualSettings.of(context);
    _motionOn = !visual.reduceMotion;
    _loopsOn = _motionOn && visual.quality != VisualQuality.batterySaver;
    _solid = visual.reduceTransparency;
    if (!_motionOn) _settleNow();
    _updateClock();
  }

  @override
  void didUpdateWidget(IyScoreBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    final old = oldWidget;
    final next = _geometryOf(widget);
    if (next != _geometry) {
      final prev = _geometry;
      _geometry = next;
      final now = _clock.now;
      final fillTo = _Fill.of(next);
      if (_motionOn) {
        if (fillTo != _fillTo) {
          final shown = _fillAt(now);
          _fillFrom = shown;
          _fillTo = fillTo;
          _fillStart = now;
          // Renk cephesi taban uç bara ulaşınca başlar; uç kıpırdamıyorsa
          // (yalnız ham/bonus sınırı kayıyorsa) beklemez.
          _fillArrive = shown.fill != fillTo.fill ? now + _fillSeconds : now;
        }
        if (next.overflowFraction != _overTo) {
          final more = next.overflowFraction > _overTo;
          _overFrom = _overAt(now);
          _overTo = next.overflowFraction;
          _overStart = math.max(now, _fillArrive);
          if (more) {
            _spillStart = _overStart;
            _spillCount++;
          }
        }
        if (!prev.isOverflowing && next.isOverflowing) {
          _tagFrom = math.max(now, _fillArrive);
        }
      } else {
        _fillFrom = _fillTo = fillTo;
        _overFrom = _overTo = next.overflowFraction;
        _showLit(_litFor(_fillTo), now: false);
      }
      if (!prev.isFull && next.isFull) {
        if (_motionOn) {
          _fillPending = true;
        } else {
          _afterFrame(widget.onFilled);
        }
      }
    }
    if ((widget.pendingDrop ?? 0) > 0 && (old.pendingDrop ?? 0) <= 0) {
      _startDrop();
    }
    _updateClock();
  }

  /// Taban dolgunun bara ulaştığı (taşma cephesinin başlayabileceği) an.
  double _fillArrive = _never;

  @override
  void dispose() {
    _clock.controller.removeListener(_tick);
    _clock.dispose();
    super.dispose();
  }

  void _afterFrame(VoidCallback? callback) {
    if (callback == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) callback();
    });
  }

  /// Yanan işaretleri günceller; yanan sayısı arttıysa [IyScoreBar.onStarLit]
  /// çağrılır ([now] ise hemen, değilse karenin sonunda).
  void _showLit(List<bool> lit, {required bool now}) {
    int count(Iterable<bool> l) => l.where((x) => x).length;
    final before = count(_litShown);
    _litShown.setAll(0, lit);
    final after = count(lit);
    if (after <= before) return;
    final callback = widget.onStarLit;
    if (callback == null) return;
    if (now) {
      callback(after);
    } else {
      _afterFrame(() => callback(after));
    }
  }

  /// Hareketi azalt: bütün geçişler ve tek seferlik efektler biter.
  void _settleNow() {
    _fillFrom = _fillTo = _Fill.of(_geometry);
    _overFrom = _overTo = _geometry.overflowFraction;
    _fillStart = _never;
    _fillArrive = _never;
    _overStart = _never;
    _tagFrom = _never;
    _spillStart = _never;
    _sweepStart = _never;
    _litStart.fillRange(0, _litStart.length, _never);
    _showLit(_litFor(_fillTo), now: false);
    if (_fillPending) {
      _fillPending = false;
      _afterFrame(widget.onFilled);
    }
    if (_dropActive) {
      _dropActive = false;
      if (!_landed) {
        _landed = true;
        _afterFrame(widget.onDropLanded);
      }
    }
  }

  void _startDrop() {
    _landed = false;
    if (!_motionOn) {
      _landed = true;
      _afterFrame(widget.onDropLanded);
      return;
    }
    _dropActive = true;
    _dropMeasured = false;
    WidgetsBinding.instance.addPostFrameCallback((_) => _measureDrop());
  }

  void _measureDrop() {
    if (!mounted || !_dropActive) return;
    final stack = _stackKey.currentContext?.findRenderObject() as RenderBox?;
    final bar = _barKey.currentContext?.findRenderObject() as RenderBox?;
    if (stack == null || bar == null || !stack.hasSize || !bar.hasSize) {
      _dropActive = false;
      _landed = true;
      widget.onDropLanded?.call();
      return;
    }
    final look = _iy.score;
    final badge = _badgeKey.currentContext?.findRenderObject() as RenderBox?;
    var from = badge != null && badge.hasSize
        ? stack.globalToLocal(
            badge.localToGlobal(badge.size.center(Offset.zero)),
          )
        : Offset(
            stack.size.width - look.header.rowHeight / 2,
            look.header.rowHeight / 2,
          );
    from = from.translate(0, -look.drop.lift);
    final origin = stack.globalToLocal(bar.localToGlobal(Offset.zero));
    _dropFrom = from;
    // Uçta yarım bar boyu içeride: taşma parıltısının saçıldığı nokta.
    final landX = math.min(
      _geometry.frontFraction * bar.size.width,
      bar.size.width - bar.size.height / 2,
    );
    _dropTo = Offset(origin.dx + landX, origin.dy + look.drop.land);
    _dropBarTop = origin.dy;
    _dropStart = _clock.now;
    _dropMeasured = true;
    _updateClock();
  }

  double get _fillSeconds => seconds(_iy.motion.scoreFill);
  double get _overSeconds => seconds(_iy.motion.overflowShift);

  _Fill _fillAt(double now) {
    if (!_motionOn) return _fillTo;
    final p = ((now - _fillStart) / _fillSeconds).clamp(0.0, 1.0);
    if (p >= 1) return _fillTo;
    return _Fill.lerp(_fillFrom, _fillTo, _iy.motion.easeFill.transform(p));
  }

  double _overAt(double now) {
    if (!_motionOn) return _overTo;
    if (now < _overStart) return _overFrom;
    final p = ((now - _overStart) / _overSeconds).clamp(0.0, 1.0);
    if (p >= 1) return _overTo;
    return lerpDouble(
      _overFrom,
      _overTo,
      _iy.motion.easeOverflow.transform(p),
    )!;
  }

  /// Son hareketin (dolgu ya da renk cephesi) bittiği an.
  double get _moveEnd => math.max(
    _fillStart + _fillSeconds,
    _overStart <= _never ? _never : _overStart + _overSeconds,
  );

  /// Ön kenar ışığı: hareket sırasında 1, sonra `leadFade` içinde
  /// `leadRest`'e iner. Hareketi azaltta hep `leadRest`.
  double _leadAt(double now) {
    final rest = _iy.score.bar.leadRest;
    if (!_motionOn) return rest;
    final end = _moveEnd;
    if (end <= _never / 2) return rest;
    final start = math.min(_fillStart, _overStart <= _never ? end : _overStart);
    if (now < start) return rest;
    if (now < end) return 1;
    final fade = seconds(_iy.motion.leadFade);
    final t = fade <= 0 ? 1.0 : ((now - end) / fade).clamp(0.0, 1.0);
    return lerpDouble(1, rest, t)!;
  }

  bool _active(double start, Duration d, double now) =>
      now >= start && now < start + seconds(d);

  bool get _pulseVisible {
    final bar = _iy.score.bar;
    return !_solid &&
        (bar.pulseMin != bar.pulseMax || bar.pulseBlurMin != bar.pulseBlurMax);
  }

  bool _needsClock(double now) {
    if (!_motionOn) return false;
    final motion = _iy.motion;
    if (now < _fillStart + _fillSeconds) return true;
    if (now < _overStart + _overSeconds) return true;
    if (now < _moveEnd + seconds(motion.leadFade)) return true;
    if (_fillPending || (_dropActive && _dropMeasured)) return true;
    if (_active(_sweepStart, motion.fullSweep, now)) return true;
    if (_active(_tagFrom, motion.pop, now)) return true;
    if (now < _spillStart + seconds(motion.overflowSpill)) return true;
    for (final s in _litStart) {
      if (_active(s, motion.starPop, now)) return true;
      if (_active(s, motion.starBurst, now)) return true;
    }
    if (_loopsOn && _geometry.isOverflowing && _pulseVisible) return true;
    return false;
  }

  void _updateClock() {
    if (_needsClock(_clock.now)) {
      _clock.start();
    } else {
      _clock.stop();
    }
  }

  void _tick() {
    final now = _clock.now;
    final motion = _iy.motion;
    final fillEnd = _fillStart + _fillSeconds;
    if (_fillPending && now >= fillEnd) {
      _fillPending = false;
      _sweepStart = fillEnd;
      widget.onFilled?.call();
    }
    final lit = _litFor(_fillAt(now));
    for (var i = 0; i < lit.length; i++) {
      if (lit[i] && !_litShown[i]) {
        _litStart[i] = now;
        _popCount++;
      }
    }
    _showLit(lit, now: true);
    if (_dropActive && _dropMeasured) {
      final t = now - _dropStart;
      if (!_landed && t >= seconds(motion.bonusDropFall)) {
        _landed = true;
        widget.onDropLanded?.call();
      }
      if (t >= seconds(motion.bonusDropFall + motion.bonusDropSplash)) {
        _dropActive = false;
      }
    }
    if (!_needsClock(now)) _clock.stop();
  }

  /// Şu anki çizim değerleri.
  _BarFrame _frame() {
    final now = _clock.now;
    final motion = _iy.motion;
    final f = _fillAt(now);
    double? progress(double start, Duration d) =>
        _motionOn && _active(start, d, now) ? (now - start) / seconds(d) : null;

    final over = _geometry.isOverflowing;
    double? pulse;
    if (over && _pulseVisible) {
      if (_loopsOn) {
        final cycle = seconds(motion.overflowPulse);
        final phase = cycle <= 0 ? 0.0 : (now / cycle) % 1.0;
        pulse = 0.5 - 0.5 * math.cos(2 * math.pi * phase);
      } else {
        // Hareketi azalt ve pil dostu: orta değerde durağan.
        pulse = 0.5;
      }
    }
    return _BarFrame(
      raw: f.raw,
      fill: f.fill,
      overflow: _overAt(now),
      slices: _geometry.sliceBoundaries,
      pulse: pulse,
      lead: _leadAt(now),
      sweep: progress(_sweepStart, motion.fullSweep),
      lit: _litFor(f),
      pops: [for (final s in _litStart) progress(s, motion.starPop)],
      bursts: [for (final s in _litStart) progress(s, motion.starBurst)],
      overflowing: _tagVisible(),
      spill: _motionOn && now >= _spillStart
          ? progress(_spillStart, motion.overflowSpill)
          : null,
      spillSeed: _spillCount,
      solid: _solid,
    );
  }

  _DropFrame? _dropFrame() {
    if (!_dropActive || !_dropMeasured) return null;
    return _DropFrame(
      from: _dropFrom,
      to: _dropTo,
      barTop: _dropBarTop,
      elapsed: Duration(
        microseconds: ((_clock.now - _dropStart) * 1e6).round(),
      ),
    );
  }

  bool _tagVisible() =>
      _geometry.isOverflowing && (!_motionOn || _clock.now >= _tagFrom);

  double _tagScale() {
    if (!_motionOn) return 1;
    final now = _clock.now;
    final pop = seconds(_iy.motion.pop);
    final p = ((now - _tagFrom) / pop).clamp(0.0, 1.0);
    if (p >= 1) return 1;
    // Tuvalde `.pop` anahtar kareleri: Oyun .3 → 1.2 → .95 → 1, Cam
    // .5 → 1.12 → 1 (bölüm başına yaylı eğri).
    return switch (_iy.palette) {
      IyPalette.oyun => iyPopOyun(p).scale,
      IyPalette.modern => 0.5 + 0.5 * _iy.motion.easeSpring.transform(p),
      _ => iyPopCam(p).scale,
    };
  }

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    final l10n = AppLocalizations.of(context);
    final look = iy.score;
    final header = look.header;
    final colors = iy.colors;
    TextStyle family(IyFontRole role) =>
        role == IyFontRole.display ? iy.type.display : iy.type.body;

    final numberStyle = family(header.numberFont).copyWith(
      fontSize: header.numberSize,
      fontWeight: FontWeight.values[header.numberWeight ~/ 100 - 1],
      color: colors.text,
      height: 1.1,
      letterSpacing: 0,
      fontFeatures: header.numberTabular
          ? const [FontFeature.tabularFigures()]
          : null,
    );
    final labelStyle = iy.type.body.copyWith(
      fontSize: header.labelSize,
      fontWeight: FontWeight.values[header.labelWeight ~/ 100 - 1],
      color: header.labelColor,
      height: 1.1,
      letterSpacing: 0,
    );

    // Karar 9 (2026-12-15): sayı toplamdır (ham + bonus, en az 0); sayı ile
    // barın dolumu tutar. Toplam [ScoreBarGeometry]'den gelir, burada
    // hesaplanmaz.
    final scoreText = l10n.scoreValue(_geometry.total);
    final spoken = _geometry.isOverflowing
        ? l10n.scoreValueOverflowing(_geometry.total)
        : scoreText;
    final items = <Widget>[
      if (header.iconSize > 0)
        CustomPaint(
          size: Size.square(header.iconSize),
          painter: _IconPainter(header),
        ),
      if (header.labelSize > 0) Text(l10n.scoreLabel, style: labelStyle),
      Text(scoreText, style: numberStyle),
      if (_geometry.isOverflowing)
        AnimatedBuilder(
          animation: _clock.controller,
          builder: (context, child) {
            if (!_tagVisible()) return const SizedBox.shrink();
            final s = _tagScale();
            return Opacity(
              opacity: s >= 1 ? 1 : ((s - 0.5) * 2).clamp(0.0, 1.0),
              child: Transform.scale(scale: s, child: child),
            );
          },
          child: IyOverflowTag(
            text: iy.palette == IyPalette.modern
                ? l10n.scoreOverflowModern
                : l10n.scoreOverflow,
          ),
        ),
    ];

    final row = ConstrainedBox(
      constraints: BoxConstraints(minHeight: header.rowHeight),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              container: true,
              label: l10n.scoreLabel,
              value: spoken,
              child: ExcludeSemantics(
                // Metin ölçeği büyüdükçe öğeler küçültülmez, alt satıra sarılır.
                child: _TrailingAccessory(
                  gap: header.gap,
                  children: [
                    Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: header.gap,
                      runSpacing: iy.spacing.xxs,
                      children: items,
                    ),
                    if (widget.numberAccessory != null)
                      IgnorePointer(child: widget.numberAccessory),
                  ],
                ),
              ),
            ),
          ),
          if (widget.badge != null) ...[
            SizedBox(width: header.gap),
            // Rozetin döngüsü başlığı ve kartı yeniden boyatmaz.
            KeyedSubtree(
              key: _badgeKey,
              child: RepaintBoundary(child: widget.badge),
            ),
          ],
        ],
      ),
    );

    return Stack(
      key: _stackKey,
      clipBehavior: Clip.none,
      children: [
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (widget.showHeader) ...[row, SizedBox(height: header.rowGap)],
            ExcludeSemantics(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: look.bar.inset),
                child: RepaintBoundary(
                  child: SizedBox(
                    key: _barKey,
                    height: look.bar.height,
                    child: CustomPaint(
                      painter: _BarPainter(
                        look: look,
                        turnCurve: iy.motion.easeStandard,
                        cache: _cache,
                        frame: _frame,
                        repaint: _clock.controller,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        Positioned.fill(
          child: IgnorePointer(
            child: ExcludeSemantics(
              // Barın saatiyle her karede boyanır (damla olmasa da).
              child: RepaintBoundary(
                child: CustomPaint(
                  painter: _DropPainter(
                    look: look.drop,
                    fall: iy.motion.bonusDropFall,
                    splash: iy.motion.bonusDropSplash,
                    curve: iy.motion.easeDrop,
                    frame: _dropFrame,
                    repaint: _clock.controller,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Başlık satırı ([Wrap]) ve [IyScoreBar.numberAccessory]: öğe satırın son
/// öğesinin sağına, sığmazsa satırın üstüne yerleşir. Boyut yalnız satırdır.
class _TrailingAccessory extends MultiChildRenderObjectWidget {
  const _TrailingAccessory({required this.gap, required super.children});

  final double gap;

  @override
  _RenderTrailingAccessory createRenderObject(BuildContext context) =>
      _RenderTrailingAccessory(gap, Directionality.of(context));

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderTrailingAccessory renderObject,
  ) {
    renderObject
      ..gap = gap
      ..textDirection = Directionality.of(context);
  }
}

class _TrailingParentData extends ContainerBoxParentData<RenderBox> {}

class _RenderTrailingAccessory extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _TrailingParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _TrailingParentData> {
  _RenderTrailingAccessory(this._gap, this._textDirection);

  double _gap;
  set gap(double value) {
    if (value == _gap) return;
    _gap = value;
    markNeedsLayout();
  }

  TextDirection _textDirection;
  set textDirection(TextDirection value) {
    if (value == _textDirection) return;
    _textDirection = value;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _TrailingParentData) {
      child.parentData = _TrailingParentData();
    }
  }

  @override
  double computeMinIntrinsicWidth(double height) =>
      firstChild?.getMinIntrinsicWidth(height) ?? 0;

  @override
  double computeMaxIntrinsicWidth(double height) =>
      firstChild?.getMaxIntrinsicWidth(height) ?? 0;

  @override
  double computeMinIntrinsicHeight(double width) =>
      firstChild?.getMinIntrinsicHeight(width) ?? 0;

  @override
  double computeMaxIntrinsicHeight(double width) =>
      firstChild?.getMaxIntrinsicHeight(width) ?? 0;

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      firstChild?.getDryLayout(constraints) ?? constraints.smallest;

  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) =>
      firstChild?.getDistanceToActualBaseline(baseline);

  @override
  void performLayout() {
    final row = firstChild;
    if (row == null) {
      size = constraints.smallest;
      return;
    }
    row.layout(constraints, parentUsesSize: true);
    size = row.size;
    final accessory = childAfter(row);
    if (accessory == null) return;
    accessory.layout(const BoxConstraints(), parentUsesSize: true);
    final a = accessory.size;

    // Satırın son öğesinin kutusu (soldan sağa ölçüyle).
    var last = Rect.fromLTWH(0, 0, 0, size.height);
    if (row is RenderWrap && row.lastChild != null) {
      final item = row.lastChild!;
      final offset = (item.parentData! as BoxParentData).offset;
      // Torunun boyutu doğrudan okunamaz; Wrap öğeye bu sınırları verir.
      last = offset & item.getDryLayout(BoxConstraints(maxWidth: size.width));
    }
    final rtl = _textDirection == TextDirection.rtl;
    final end = rtl ? size.width - last.left : last.right;
    double x, y;
    if (end + _gap + a.width <= size.width) {
      x = end + _gap;
      y = last.bottom - a.height;
    } else {
      x = (end - a.width).clamp(0.0, math.max(0.0, size.width - a.width));
      y = -a.height;
    }
    if (rtl) x = size.width - x - a.width;
    (accessory.parentData! as _TrailingParentData).offset = Offset(x, y);
  }

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      firstChild?.hitTest(result, position: position) ?? false;
}

/// Taşma etiketi ("Taştı!", sonuç ekranında "Bar taştı!"), temanın
/// `score.tag` görünümüyle.
class IyOverflowTag extends StatelessWidget {
  /// Etiket. [text] ARB'den gelir.
  const IyOverflowTag({required this.text, super.key});

  /// Metin.
  final String text;

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    final look = iy.score.tag;
    final base = look.font == IyFontRole.display
        ? iy.type.display
        : iy.type.body;
    final style = base.copyWith(
      fontSize: look.size,
      fontWeight: FontWeight.values[look.weight ~/ 100 - 1],
      color: look.text,
      height: 1.1,
      letterSpacing: 0,
    );
    // Genişliği metne uyar (Wrap içinde de tam genişliğe yayılmaz).
    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: look.minHeight),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: iy.radii.chipRadius,
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: look.fill,
          ),
          border: look.borderWidth > 0
              ? Border.all(color: look.border, width: look.borderWidth)
              : null,
          boxShadow: look.shadow.color.a > 0 ? [look.shadow] : null,
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: look.padH,
            vertical: look.padV,
          ),
          child: Center(
            widthFactor: 1,
            child: Text(look.upper ? trUpper(text) : text, style: style),
          ),
        ),
      ),
    );
  }
}

class _IconPainter extends CustomPainter {
  const _IconPainter(this.look);

  final IyScoreHeaderLook look;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide / 24;
    canvas
      ..save()
      ..scale(s);
    final path = scoreStarIconPath();
    const box = Rect.fromLTWH(0, 0, 24, 24);
    canvas.drawPath(
      path,
      Paint()..shader = verticalShader(box, look.iconFill, look.iconStops),
    );
    if (look.iconStrokeWidth > 0) {
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeJoin = StrokeJoin.round
          ..strokeWidth = look.iconStrokeWidth
          ..color = look.iconStroke,
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_IconPainter old) => old.look != look;
}

/// Barın bir karesi.
@immutable
class _BarFrame {
  const _BarFrame({
    required this.raw,
    required this.fill,
    required this.overflow,
    required this.slices,
    required this.pulse,
    required this.lead,
    required this.sweep,
    required this.lit,
    required this.pops,
    required this.bursts,
    required this.overflowing,
    required this.spill,
    required this.spillSeed,
    required this.solid,
  });

  /// Ham, taban ve taşma cephesi oranları (0–1).
  final double raw, fill, overflow;
  final List<double> slices;

  /// Nefes karışımı (0–1); taşma yoksa ya da çizilmiyorsa null.
  final double? pulse;

  /// Ön kenar ışığının saydamlık çarpanı.
  final double lead;
  final double? sweep;
  final List<bool> lit;
  final List<double?> pops, bursts;

  /// Bar taşıyor mu (uçta nefesle parlayan yıldız).
  final bool overflowing;

  /// Taşma parıltısının ilerlemesi (0–1); saçılma yoksa null.
  final double? spill;

  /// Saçılma sırası: yıldızların açısını her seferinde kaydırır.
  final int spillSeed;

  /// "Şeffaflığı azalt": opak iz, ışımasız çizim.
  final bool solid;
}

/// Boyut ve tokenlara bağlı, kareden kareye değişmeyen çizim nesneleri:
/// iz yolu, nefes dış yolu ve dikey degrade shader'ları.
class _BarCache {
  Size? _size;
  IyScoreLook? _look;
  late RRect rrect;
  late Path outside;
  late Shader raw, bonus, overflow;
  final Map<double, Shader> _markerShaders = {};

  void update(Size size, IyScoreLook look) {
    if (size == _size && identical(look, _look)) return;
    _size = size;
    _look = look;
    final bar = look.bar;
    final rect = Offset.zero & size;
    rrect = RRect.fromRectAndRadius(rect, Radius.circular(size.height / 2));
    final reach = blurSigma(bar.pulseBlurMax) * 3 + bar.pulseBlurMax;
    outside = Path.combine(
      PathOperation.difference,
      Path()..addRect(rect.inflate(reach)),
      Path()..addRRect(rrect),
    );
    raw = verticalShader(rect, bar.raw, bar.rawStops);
    bonus = verticalShader(rect, bar.bonus, bar.bonusStops);
    overflow = verticalShader(rect, bar.overflow, bar.overflowStops);
    _markerShaders.clear();
  }

  /// Ulaşılmış işaret dolgusu (merkezli, [radius] yarıçaplı kutuda).
  Shader marker(double radius, IyScoreStarLook star) =>
      _markerShaders.putIfAbsent(
        radius,
        () => verticalShader(
          Rect.fromCircle(center: Offset.zero, radius: radius),
          star.on,
          star.onStops,
        ),
      );
}

class _BarPainter extends CustomPainter {
  _BarPainter({
    required this.look,
    required this.turnCurve,
    required this.cache,
    required this.frame,
    super.repaint,
  });

  final IyScoreLook look;

  /// İşaretin bir kerelik dönüş eğrisi (`easeStandard`).
  final Curve turnCurve;
  final _BarCache cache;
  final _BarFrame Function() frame;

  @override
  void paint(Canvas canvas, Size size) {
    cache.update(size, look);
    final f = frame();
    final bar = look.bar;
    final w = size.width;
    final h = size.height;
    final rrect = cache.rrect;

    // 1. Taşma nefesi: barın dışına ışıma (CSS box-shadow gibi altına
    // çizilmez).
    final pulse = f.pulse;
    if (pulse != null) {
      final glow = Color.lerp(bar.pulseMin, bar.pulseMax, pulse)!;
      final blur = lerpDouble(bar.pulseBlurMin, bar.pulseBlurMax, pulse)!;
      if (glow.a > 0 && blur > 0) {
        canvas
          ..save()
          ..clipPath(cache.outside)
          ..drawRRect(rrect, glowPaint(glow, blur))
          ..restore();
      }
    }

    // 2. İz.
    canvas.drawRRect(
      rrect,
      Paint()..color = f.solid ? bar.trackSolid : bar.track,
    );
    if (bar.trackBorderWidth > 0 && bar.trackBorder.a > 0) {
      canvas.drawRRect(
        rrect.deflate(bar.trackBorderWidth / 2),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = bar.trackBorderWidth
          ..color = bar.trackBorder,
      );
    }
    if (bar.trackInsetHeight > 0 && bar.trackInset.a > 0) {
      canvas
        ..save()
        ..clipRRect(rrect)
        ..drawRect(
          Rect.fromLTWH(0, 0, w, bar.trackInsetHeight),
          Paint()..color = bar.trackInset,
        )
        ..restore();
    }

    // 3. Kırpma içinde katmanlar.
    canvas
      ..save()
      ..clipRRect(rrect);
    final rawW = f.raw * w;
    final fillW = f.fill * w;
    _layer(
      canvas,
      Rect.fromLTWH(0, 0, rawW, h),
      cache.raw,
      f.solid ? null : bar.rawGlow,
      bar.rawGlowBlur,
      bar.rawEdge,
      bar.edgeHeight,
    );
    _layer(
      canvas,
      Rect.fromLTRB(rawW, 0, fillW, h),
      cache.bonus,
      f.solid ? null : bar.bonusGlow,
      bar.bonusGlowBlur,
      bar.bonusEdge,
      bar.edgeHeight,
    );
    // Taşma sağ uçtan başlar ve sola doğru ilerler; sol taraf aynı kalır.
    final ox = f.overflow * w;
    if (ox > 0) _overflowTone(canvas, w, ox, h, bar, solid: f.solid);
    if (bar.frontEdgeWidth > 0 && fillW > 0 && fillW < w) {
      canvas.drawRect(
        Rect.fromLTWH(
          math.max(0, fillW - bar.frontEdgeWidth),
          0,
          math.min(bar.frontEdgeWidth, fillW),
          h,
        ),
        Paint()..color = bar.frontEdge,
      );
    }
    if (bar.highlightHeight > 0 && bar.highlight.a > 0) {
      final right = bar.highlightOnFill ? fillW : w;
      final width = right - 2 * bar.highlightInset;
      if (width > 0) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(
              bar.highlightInset,
              bar.highlightTop,
              width,
              bar.highlightHeight,
            ),
            Radius.circular(bar.highlightHeight / 2),
          ),
          Paint()..color = bar.highlight,
        );
      }
    }
    final slicePaint = Paint()..color = bar.slice;
    for (final b in f.slices) {
      canvas.drawRect(
        Rect.fromCenter(
          center: Offset(b * w, h / 2),
          width: bar.sliceWidth,
          height: h,
        ),
        slicePaint,
      );
    }
    if (f.lead > 0 && bar.leadGlow.a > 0) {
      if (ox > 0) {
        _lead(canvas, w - ox, h, bar, f.lead, solid: f.solid, leftward: true);
      } else if (fillW > 0) {
        _lead(canvas, fillW, h, bar, f.lead, solid: f.solid);
      }
    }
    final sweep = f.sweep;
    if (sweep != null) _sweep(canvas, size, bar, sweep);
    canvas.restore();

    // 4. Eşik işaretleri (kırpmanın dışında).
    _markers(canvas, size, f);

    // 5. Taşma parıltısı: sağ uçta nefesle parlayan yıldız ve her ek
    // puanda uçtan saçılan yıldızlar (kırpmanın dışında).
    if (f.overflowing) _spill(canvas, size, f);
  }

  /// Barın sağ ucundaki taşma yıldızları. Uçtaki yıldız nefesle (ya da
  /// hareketi azaltta orta değerde) parlar; saçılan yıldızlar sağa doğru
  /// yelpaze açılır, büyüyüp söner.
  void _spill(Canvas canvas, Size size, _BarFrame f) {
    final star = look.star;
    final h = size.height;
    final origin = Offset(size.width - h / 2, h / 2);
    final base = IyScoreTokens.overflowSpillSize;
    final pulse = f.pulse ?? 0.5;

    void sparkle(Offset c, double r, double alpha) {
      if (r <= 0 || alpha <= 0) return;
      if (!f.solid && star.glow.a > 0) {
        final g = r * 2.2;
        canvas.drawCircle(
          c,
          g,
          Paint()
            ..shader = ui.Gradient.radial(c, g, [
              fade(star.glow, alpha),
              fade(star.glow, 0),
            ]),
        );
      }
      // Birim yol ve birim shader ölçekle büyütülür (önbellek büyümez).
      canvas
        ..save()
        ..translate(c.dx, c.dy)
        ..scale(r)
        ..drawPath(
          sparklePath,
          Paint()
            ..shader = cache.marker(1, star)
            ..color = Color.fromRGBO(0, 0, 0, alpha),
        )
        ..restore();
    }

    // Uçtaki yıldız.
    sparkle(origin, base * 0.7 * (0.9 + 0.2 * pulse), 0.75 + 0.25 * pulse);

    final t = f.spill;
    if (t == null) return;
    final n = IyScoreTokens.overflowSpillCount;
    final reach = IyScoreTokens.overflowSpillDistance;
    final e = Curves.easeOut.transform(t);
    // Büyüme ilk %30'da, sönme son %50'de.
    final grow = (t / 0.3).clamp(0.0, 1.0);
    final alpha = t < 0.5 ? 1.0 : 1 - (t - 0.5) / 0.5;
    final shift = (f.spillSeed % 3) * 12.0;
    for (var i = 0; i < n; i++) {
      final deg = n == 1 ? 0.0 : -75 + 150 * i / (n - 1) + shift - 12;
      final a = deg * math.pi / 180;
      final d = reach * (0.55 + 0.45 * ((i + f.spillSeed) % 2)) * e;
      final c = origin + Offset(math.cos(a) * d, math.sin(a) * d);
      final r = base / 2 * (i.isEven ? 1.0 : 0.75) * (0.4 + 0.6 * grow);
      sparkle(c, r, alpha);
    }
  }

  void _layer(
    Canvas canvas,
    Rect rect,
    Shader shader,
    Color? glow,
    double glowBlur,
    Color edge,
    double edgeHeight,
  ) {
    if (rect.width <= 0) return;
    if (glow != null && glow.a > 0 && glowBlur > 0) {
      canvas.drawRect(rect, glowPaint(glow, glowBlur));
    }
    canvas.drawRect(rect, Paint()..shader = shader);
    if (edgeHeight > 0 && edge.a > 0) {
      canvas.drawRect(
        Rect.fromLTWH(
          rect.left,
          rect.bottom - edgeHeight,
          rect.width,
          edgeHeight,
        ),
        Paint()..color = edge,
      );
    }
  }

  /// Taşma tonu: `[w − ox, w]` aralığında, sağ uçtan başlayıp sola doğru
  /// dolu barın rengi dönüşür (kullanıcı kararı 2026-12-14); sol taraf aynı
  /// kalır. Gövde dikey degrade; sol ucunda `overflowFeather` genişliğinde
  /// saydamlaşma şeridi. Şeffaflığı azaltta sınır keskin ve `overflowEdge`
  /// çizgisiyle.
  void _overflowTone(
    Canvas canvas,
    double w,
    double ox,
    double h,
    IyScoreBarLook bar, {
    required bool solid,
  }) {
    final start = w - ox;
    if (solid) {
      canvas.drawRect(
        Rect.fromLTRB(start, 0, w, h),
        Paint()..shader = cache.overflow,
      );
      if (bar.overflowEdgeWidth > 0 && bar.overflowEdge.a > 0) {
        canvas.drawRect(
          Rect.fromLTWH(start, 0, math.min(bar.overflowEdgeWidth, ox), h),
          Paint()..color = bar.overflowEdge,
        );
      }
      return;
    }
    final feather = math.min(bar.overflowFeather, ox);
    final body = start + feather;
    if (body < w) {
      canvas.drawRect(
        Rect.fromLTRB(body, 0, w, h),
        Paint()..shader = cache.overflow,
      );
    }
    if (feather > 0) {
      final mid = bar.overflow[bar.overflow.length ~/ 2];
      canvas.drawRect(
        Rect.fromLTRB(start, 0, body, h),
        Paint()
          ..shader = ui.Gradient.linear(Offset(start, 0), Offset(body, 0), [
            fade(mid, 0),
            mid,
          ]),
      );
    }
  }

  /// Ön kenar ışığı: saydamdan `leadGlow`'a yatay degrade (blur yok).
  /// Şeffaflığı azaltta opak, düz uç çizgisi.
  void _lead(
    Canvas canvas,
    double front,
    double h,
    IyScoreBarLook bar,
    double factor, {
    required bool solid,
    bool leftward = false,
  }) {
    if (solid) {
      final width = math.min(bar.leadSolidWidth, front);
      canvas.drawRect(
        leftward
            ? Rect.fromLTWH(front, 0, bar.leadSolidWidth, h)
            : Rect.fromLTWH(front - width, 0, width, h),
        Paint()..color = bar.leadGlow.withValues(alpha: 1),
      );
      return;
    }
    if (leftward) {
      // Taşma cephesi sola ilerler: ışık cephenin sağında, cepheye doğru
      // parlar.
      final color = fade(bar.leadGlow, factor);
      canvas.drawRect(
        Rect.fromLTWH(front, 0, bar.leadWidth, h),
        Paint()
          ..shader = ui.Gradient.linear(
            Offset(front + bar.leadWidth, 0),
            Offset(front, 0),
            [fade(color, 0), color],
          ),
      );
      return;
    }
    final left = math.max(0.0, front - bar.leadWidth);
    if (front - left <= 0) return;
    final color = fade(bar.leadGlow, factor);
    canvas.drawRect(
      Rect.fromLTRB(left, 0, front, h),
      Paint()
        ..shader = ui.Gradient.linear(
          Offset(front - bar.leadWidth, 0),
          Offset(front, 0),
          [fade(color, 0), color],
        ),
    );
  }

  void _sweep(Canvas canvas, Size size, IyScoreBarLook bar, double t) {
    final bw = bar.sweepWidth * size.width;
    final x = lerpDouble(-1.2 * bw, 2.6 * bw, Curves.easeOut.transform(t))!;
    final clear = fade(bar.sweep, 0);
    canvas
      ..save()
      ..translate(x + bw / 2, size.height / 2)
      ..skew(math.tan(bar.sweepSkew * math.pi / 180), 0);
    final rect = Rect.fromLTWH(-bw / 2, -size.height / 2, bw, size.height);
    canvas
      ..drawRect(
        rect,
        Paint()
          ..shader = LinearGradient(colors: [clear, bar.sweep, clear])
              .createShader(rect),
      )
      ..restore();
  }

  /// Sekiz kollu yıldız işaretler: sönük kontur, ulaşılmış dolu ve kristal
  /// yüzeyli; yandığı an bir kez büyüyüp döner ve yıldız halkası açılır.
  void _markers(Canvas canvas, Size size, _BarFrame f) {
    final star = look.star;
    final rects = IyScoreBar.markerRects(size, star);
    for (var i = 0; i < rects.length; i++) {
      final c = rects[i].center;
      final r = star.size / 2;
      if (r <= 0) continue;
      final path = hatemMarkerPath(r);
      if (f.lit[i]) {
        if (!f.solid && star.glow.a > 0 && star.glowRadius > 0) {
          final radius = star.size * star.glowRadius;
          canvas.drawCircle(
            c,
            radius,
            Paint()
              ..shader = ui.Gradient.radial(c, radius, [
                star.glow,
                fade(star.glow, 0),
              ]),
          );
        }
        final q = f.pops[i];
        final scale = q == null ? 1.0 : keyframeValue(star.popScale, q);
        final turn = q == null
            ? 0.0
            : star.turnDeg *
                  math.pi /
                  180 *
                  turnCurve.transform(q.clamp(0.0, 1.0));
        canvas
          ..save()
          ..translate(c.dx, c.dy)
          ..rotate(turn)
          ..scale(scale)
          ..drawPath(path, Paint()..shader = cache.marker(r, star));
        if (star.facet.a > 0 && star.facetRatio > 0) {
          canvas.drawPath(
            octagonPath(r * star.facetRatio),
            Paint()..color = star.facet,
          );
        }
        if (star.outlineWidth > 0 && star.outline.a > 0) {
          canvas.drawPath(
            path,
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeJoin = StrokeJoin.round
              ..strokeWidth = star.outlineWidth
              ..color = star.outline,
          );
        }
        canvas.restore();
      } else {
        canvas
          ..save()
          ..translate(c.dx, c.dy);
        if (star.offFill.a > 0) {
          canvas.drawPath(path, Paint()..color = star.offFill);
        }
        if (star.offWidth > 0 && star.off.a > 0) {
          canvas.drawPath(
            path,
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeJoin = StrokeJoin.round
              ..strokeWidth = star.offWidth
              ..color = star.off,
          );
        }
        canvas.restore();
      }
      final b = f.bursts[i];
      if (b != null && star.burstWidth > 0) {
        final e = Curves.easeOut.transform(b);
        final s = lerpDouble(star.burstScale.first, star.burstScale.last, e)!;
        if (s > 0) {
          canvas
            ..save()
            ..translate(c.dx, c.dy)
            ..scale(s)
            ..drawPath(
              path,
              Paint()
                ..style = PaintingStyle.stroke
                ..strokeJoin = StrokeJoin.round
                ..strokeWidth = star.burstWidth / s
                ..color = fade(star.burst, 1 - b),
            )
            ..restore();
        }
      }
    }
  }

  // Değerler [frame] ile her karede okunur; yeniden kurulduğunda (yeni puan,
  // ayar değişikliği) daima çizilir.
  @override
  bool shouldRepaint(_BarPainter old) => true;
}

/// Damlanın bir karesi.
@immutable
class _DropFrame {
  const _DropFrame({
    required this.from,
    required this.to,
    required this.barTop,
    required this.elapsed,
  });

  final Offset from, to;
  final double barTop;
  final Duration elapsed;
}

class _DropPainter extends CustomPainter {
  _DropPainter({
    required this.look,
    required this.fall,
    required this.splash,
    required this.curve,
    required this.frame,
    super.repaint,
  });

  final IyBonusDropLook look;
  final Duration fall, splash;
  final Curve curve;
  final _DropFrame? Function() frame;

  @override
  void paint(Canvas canvas, Size size) {
    final f = frame();
    if (f == null) return;
    paintBonusDrop(
      canvas,
      look,
      from: f.from,
      to: f.to,
      barTop: f.barTop,
      elapsed: f.elapsed,
      fall: fall,
      splash: splash,
      dropCurve: curve,
    );
  }

  @override
  bool shouldRepaint(_DropPainter old) => true;
}
