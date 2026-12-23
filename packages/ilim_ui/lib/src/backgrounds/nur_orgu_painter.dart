import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../motifs/motif_geometry.dart';
import '../tokens/iy_cam_zemin.dart';
import '../tokens/iy_nur_orgu.dart';
import 'nur_orgu_geometry.dart';
import 'nur_orgu_timeline.dart';

/// Tuval karesi (390 × 844).
const Size kNurOrguFrame = Size(
  IyNurOrguTokens.frameWidth,
  IyNurOrguTokens.frameHeight,
);

/// Kafes resimlerinin önbelleği: alan ve parlaklık başına bir kez kaydedilir.
class _LatticePictures {
  _LatticePictures(this.base, this.lit);

  final ui.Picture base;
  final ui.Picture lit;
}

final Map<(Size, Brightness), _LatticePictures> _latticeCache = {};

/// Önbellekte en çok bu kadar giriş tutulur (gece ve gündüz).
const int _latticeCacheLimit = 2;

_LatticePictures _lattice(Size area, IyCamZeminLook look) {
  final key = (area, look.brightness);
  final hit = _latticeCache[key];
  if (hit != null) return hit;
  final path = nurOrguLatticePath(Offset.zero & area);
  ui.Picture record(Color color, double width) {
    _latticeRecordings++;
    final recorder = ui.PictureRecorder();
    Canvas(recorder, Offset.zero & area).drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = width
        ..strokeJoin = StrokeJoin.round
        ..isAntiAlias = true
        ..color = color,
    );
    return recorder.endRecording();
  }

  final pictures = _LatticePictures(
    record(look.latticeLine, IyNurOrguTokens.latticeStrokeWidth),
    record(look.latticeLit, look.latticeLitWidth),
  );
  while (_latticeCache.length >= _latticeCacheLimit) {
    final oldest = _latticeCache.keys.first;
    final old = _latticeCache.remove(oldest)!;
    old.base.dispose();
    old.lit.dispose();
  }
  _latticeCache[key] = pictures;
  return pictures;
}

/// Şimdiye dek kaydedilen kafes resmi sayısı (test için): kare başına resim
/// kaydedilmediğini doğrular.
int _latticeRecordings = 0;

/// Kafes resminin kaç kez kaydedildiği (test için).
@visibleForTesting
int get debugNurOrguLatticeRecordings => _latticeRecordings;

/// Zamandan bağımsız boyalar (zemin degradesi ve vinyet). Gradyanlar tuval
/// karesinin (390 × 844) koordinatlarında kurulur ve tuval dönüşümüyle
/// ölçeklenir; bu yüzden ekran boyutuna değil yalnızca görünüme bağlıdır ve
/// görünüm başına bir kez kurulur.
class _ScenePaints {
  _ScenePaints(this.background, this.vignette);

  final Paint background;
  final Paint vignette;
}

final Map<IyCamZeminLook, _ScenePaints> _scenePaintCache = {};

/// Kurulan zemin/vinyet boya çifti sayısı (test için).
int _scenePaintBuilds = 0;

/// Zemin ve vinyet gradyanlarının kaç kez kurulduğu (test için): kare başına
/// yeni gradyan kurulmadığını doğrular.
@visibleForTesting
int get debugNurOrguScenePaintBuilds => _scenePaintBuilds;

/// Çizicinin şimdiye dek kaç kez boyadığı (test için).
int _paints = 0;

/// [NurOrguPainter.paint] çağrı sayısı (test için): saniyedeki yeniden çizim
/// sayısını ölçer.
@visibleForTesting
int get debugNurOrguPaints => _paints;

/// Bir karede açılabilecek en çok `saveLayer` sayısı. Yalnızca ışıklı
/// anlarda, parlak kafesi ışığın altında göstermek için iki katman açılır
/// (parlak kafes + `dstIn` ışık maskesi); ikisi de ışıkların kapladığı
/// dikdörtgenle sınırlıdır. Işık parıltısı ve faset yıldız saydamlığı renk
/// alfasına katıldığından katman açmaz.
const int kNurOrguMaxSaveLayers = 2;

/// Önbellekteki kafes resmi sayısı (test için).
@visibleForTesting
int get debugNurOrguLatticeCacheSize => _latticeCache.length;

final List<(Path, Color)> _nurFacets = facetPaths(nurStar16Facets());
final List<(Path, Color)> _smallFacets = facetPaths(facetStar5Facets());

/// Zemin rengine karıştırılmış yıldız yüzeyleri (Nur yıldızı, faset yıldız);
/// görünüm başına bir kez kurulur.
typedef _TintedFacets = (List<(Path, Color)>, List<(Path, Color)>);

final Map<IyCamZeminLook, _TintedFacets> _tintedFacetCache = {};

_TintedFacets _tintedFacets(IyCamZeminLook look) {
  final hit = _tintedFacetCache[look];
  if (hit != null) return hit;
  List<(Path, Color)> tint(List<(Path, Color)> facets) => [
    for (final (path, color) in facets)
      (path, Color.lerp(color, look.starTint, IyNurOrguTokens.starBlend)!),
  ];
  while (_tintedFacetCache.length >= _latticeCacheLimit) {
    _tintedFacetCache.remove(_tintedFacetCache.keys.first);
  }
  return _tintedFacetCache[look] = (tint(_nurFacets), tint(_smallFacets));
}

final Path _nurOutline = facetStarOutlinePath(nurStar16Facets());
final Path _smallOutline = facetStarOutlinePath(facetStar5Facets());
final List<Path> _hatemPaths = [
  for (final h in IyNurOrguTokens.hatems)
    () {
      final points = hatem8Points(
        Offset(h.x, h.y),
        IyNurOrguTokens.hatemRadius,
      );
      final path = Path()..moveTo(points.first.dx, points.first.dy);
      for (final p in points.skip(1)) {
        path.lineTo(p.dx, p.dy);
      }
      return path..close();
    }(),
];

/// Çizim biçimi.
enum NurOrguLayers {
  /// Bütün katmanlar.
  full,

  /// Yalnızca zemin degradesi ("şeffaflığı azalt").
  gradientOnly,
}

/// Cam zemini (Nur Örgüsü) çizicisi. Bütün katmanlar [time] anına göre
/// çizilir; [time] değiştikçe yeniden çizer. Tuval karesi (390 × 844) ekranı
/// örtecek biçimde ortalanıp ölçeklenir.
///
/// Katmanlar (arkadan öne): degrade → aurora → soluk kafes → ışık parıltısı
/// → ışığın altında parlak kafes (`dstIn` maskesi) → hatemler → faset
/// yıldızlar → Nur yıldızları → vinyet.
///
/// Maliyet: kare başına en çok [kNurOrguMaxSaveLayers] `saveLayer` (yalnızca
/// ışıklı anlarda, ışıkların dikdörtgeniyle sınırlı); zemin ve vinyet
/// gradyanları ile kafes resimleri önbellekten gelir.
class NurOrguPainter extends CustomPainter {
  /// [time] saniye cinsinden mutlak an.
  NurOrguPainter({
    required this.time,
    required this.look,
    this.layers = NurOrguLayers.full,
    NurOrguTimeline? timeline,
  }) : timeline = timeline ?? NurOrguTimeline.standard,
       super(repaint: time);

  /// Mutlak an (sn).
  final ValueListenable<double> time;

  /// Gece ya da gündüz renkleri.
  final IyCamZeminLook look;

  /// Çizilecek katmanlar.
  final NurOrguLayers layers;

  /// Işık döngüsü.
  final NurOrguTimeline timeline;

  static const Rect _frame = Rect.fromLTWH(
    0,
    0,
    IyNurOrguTokens.frameWidth,
    IyNurOrguTokens.frameHeight,
  );

  static Float64List _boxMatrix() => Float64List.fromList(<double>[
    _frame.width, 0, 0, 0, //
    0, _frame.height, 0, 0, //
    0, 0, 1, 0, //
    0, 0, 0, 1,
  ]);

  /// Zemin degradesi ve vinyet boyaları; görünüm başına bir kez kurulur.
  _ScenePaints _scenePaints() {
    final hit = _scenePaintCache[look];
    if (hit != null) return hit;
    _scenePaintBuilds++;
    final paints = _ScenePaints(
      Paint()
        ..shader = ui.Gradient.linear(
          Offset.zero,
          const Offset(IyNurOrguTokens.gradientX2, IyNurOrguTokens.gradientY2),
          look.gradient,
          IyNurOrguTokens.gradientStops,
          TileMode.clamp,
          _boxMatrix(),
        ),
      // Vinyet (nesne kutusuna göre elips).
      Paint()
        ..shader = ui.Gradient.radial(
          const Offset(IyNurOrguTokens.vignetteCx, IyNurOrguTokens.vignetteCy),
          IyNurOrguTokens.vignetteR,
          [look.vignette.withValues(alpha: 0), look.vignette],
          const [IyNurOrguTokens.vignetteStop, 1],
          TileMode.clamp,
          _boxMatrix(),
        ),
    );
    while (_scenePaintCache.length >= _latticeCacheLimit) {
      _scenePaintCache.remove(_scenePaintCache.keys.first);
    }
    return _scenePaintCache[look] = paints;
  }

  @override
  void paint(Canvas canvas, Size size) {
    _paints++;
    final paints = _scenePaints();
    final scale = math.max(
      size.width / _frame.width,
      size.height / _frame.height,
    );
    canvas
      ..save()
      ..clipRect(Offset.zero & size)
      ..translate(
        (size.width - _frame.width * scale) / 2,
        (size.height - _frame.height * scale) / 2,
      )
      ..scale(scale)
      ..drawRect(_frame, paints.background);
    if (layers == NurOrguLayers.full) {
      _paintScene(canvas, time.value);
      canvas.drawRect(_frame, paints.vignette);
    }
    canvas.restore();
  }

  void _paintScene(Canvas canvas, double t) {
    final frame = timeline.frameAt(t);

    // Aurora lekeleri.
    for (var i = 0; i < IyNurOrguTokens.aurora.length; i++) {
      final a = IyNurOrguTokens.aurora[i];
      final (dx, dy) = NurOrguTimeline.auroraOffset(a, t);
      final center = Offset(a.cx + dx, a.cy + dy);
      final color = look.aurora[i];
      canvas.drawCircle(
        center,
        a.r,
        Paint()
          ..shader = ui.Gradient.radial(center, a.r, [
            color,
            color.withValues(alpha: 0),
          ]),
      );
    }

    // Soluk kafes.
    final lattice = _lattice(kNurOrguFrame, look);
    canvas.drawPicture(lattice.base);

    // Işıklar: önce kafesin üstüne doğrudan yumuşak parıltı, sonra parlak
    // kafes yalnızca ışığın düştüğü yerde (ışık katmanı `dstIn` maskesi).
    final lightBounds = frame.hasLight ? _lightBounds(frame) : null;
    if (lightBounds != null) {
      // Parıltının saydamlığı (g) katman yerine gradyan renklerinin alfasına
      // katılır. Işıklar üst üste binmediği yerde sonuç aynıdır; binen yerde
      // beyazın alfası g·(1−g)·a·b kadar artar (a, b: iki ışığın o noktadaki
      // alfası) ve gözle ayırt edilmez.
      _paintLights(canvas, frame, alpha: look.lightGlow);
      // Maske iki katman ister (parlak kafes + `dstIn` ışıklar); ikisi de
      // ışıkların kapladığı dikdörtgenle sınırlanır. Dışarıda maske zaten
      // saydam olduğundan görüntü değişmez; kırpma, `dstIn` katmanının
      // sınırı dışında parlak kafesin kalmamasını güvenceye alır.
      canvas
        ..save()
        ..clipRect(lightBounds)
        ..saveLayer(lightBounds, Paint())
        ..drawPicture(lattice.lit)
        ..saveLayer(lightBounds, Paint()..blendMode = BlendMode.dstIn);
      _paintLights(canvas, frame);
      canvas
        ..restore()
        ..restore()
        ..restore();
    }

    // Hatemler.
    final hatemPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = IyNurOrguTokens.hatemStrokeWidth
      ..strokeJoin = StrokeJoin.round;
    for (var i = 0; i < _hatemPaths.length; i++) {
      final opacity = NurOrguTimeline.hatemOpacity(
        IyNurOrguTokens.hatems[i],
        t,
      );
      canvas.drawPath(
        _hatemPaths[i],
        hatemPaint
          ..color = look.hatem.withValues(alpha: look.hatem.a * opacity),
      );
    }

    // Yıldız yüzeyleri zemin rengine karışık ve genel saydamlıkla çizilir
    // (kullanıcı kararı 2026-12-14: zemine kaynaşık yıldızlar).
    final (nurFacets, smallFacets) = _tintedFacets(look);

    // Faset yıldızlar. Saydamlık katman (`saveLayer`) yerine her yüzeyin renk
    // alfasına katılır: yüzeyler birbirine yalnızca 0,5 birimlik dikiş
    // çizgisinde (yıldız ölçeğinde ≈ 0,03 dp) değer, fark piksel altıdır.
    for (final s in IyNurOrguTokens.facetStars) {
      final opacity =
          IyNurOrguTokens.facetStarOpacity *
          NurOrguTimeline.twinkleOpacity(s, t, frame.sparkle);
      canvas
        ..save()
        ..translate(s.x, s.y)
        ..scale(s.scale);
      _paintFacets(
        canvas,
        smallFacets,
        _smallOutline,
        s.scale,
        opacity: opacity,
      );
      canvas.restore();
    }

    // Nur yıldızları: ışıma dairesi, darbe ölçeği ve dönüş.
    for (var i = 0; i < IyNurOrguTokens.nurStars.length; i++) {
      final s = IyNurOrguTokens.nurStars[i];
      final pulse = frame.starPulse[i];
      const base = IyNurOrguTokens.pulseGlowBase;
      final glowOpacity = base + (1 - base) * pulse;
      final center = Offset(s.x, s.y);
      final glow = look.glow.withValues(alpha: look.glow.a * glowOpacity);
      canvas.drawCircle(
        center,
        s.glowRadius,
        Paint()
          ..shader = ui.Gradient.radial(center, s.glowRadius, [
            glow,
            glow.withValues(alpha: 0),
          ]),
      );
      final grow = 1 + (IyNurOrguTokens.pulseScale - 1) * pulse;
      canvas
        ..save()
        ..translate(s.x, s.y)
        ..scale(grow)
        ..rotate(NurOrguTimeline.starTurn(s, t))
        ..scale(s.scale);
      _paintFacets(
        canvas,
        nurFacets,
        _nurOutline,
        grow * s.scale,
        opacity: IyNurOrguTokens.nurStarOpacity,
      );
      canvas.restore();
    }
  }

  void _paintFacets(
    Canvas canvas,
    List<(Path, Color)> facets,
    Path outline,
    double unit, {
    double opacity = 1,
  }) {
    final fill = Paint();
    final seam = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = IyNurOrguTokens.facetStrokeWidth
      ..strokeJoin = StrokeJoin.round;
    Color fade(Color c) =>
        opacity >= 1 ? c : c.withValues(alpha: c.a * opacity);
    for (final (path, color) in facets) {
      final c = fade(color);
      canvas
        ..drawPath(path, fill..color = c)
        ..drawPath(path, seam..color = c);
    }
    final edge = look.starOutline;
    if (edge != null) {
      canvas.drawPath(
        outline,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = IyNurOrguTokens.outlineWidth / unit
          ..strokeJoin = StrokeJoin.round
          ..color = fade(edge),
      );
    }
  }

  /// Bu karedeki ışıkların (halka, leke, şerit) kapladığı dikdörtgen, tuval
  /// karesiyle kesişimi; ışık yoksa ya da tümü kare dışındaysa `null`.
  static Rect? _lightBounds(NurOrguFrame frame) {
    Rect? bounds;
    void add(Rect r) => bounds = bounds?.expandToInclude(r) ?? r;
    for (final r in frame.rings) {
      if (r.radius > 0) {
        add(Rect.fromCircle(center: Offset(r.x, r.y), radius: r.radius));
      }
    }
    for (final b in frame.blobs) {
      if (b.radius > 0) {
        add(Rect.fromCircle(center: Offset(b.x, b.y), radius: b.radius));
      }
    }
    final sweep = frame.sweep;
    if (sweep != null) {
      const s = IyNurOrguTokens.sweep;
      final angle = s.angle * math.pi / 180;
      final cos = math.cos(angle);
      final sin = math.sin(angle);
      final pivot = Offset(s.pivot.$1, s.pivot.$2);
      final rect = Rect.fromLTWH(sweep.x, s.y, s.width, s.height);
      final corners = [
        for (final c in [
          rect.topLeft,
          rect.topRight,
          rect.bottomLeft,
          rect.bottomRight,
        ])
          () {
            final d = c - pivot;
            return pivot +
                Offset(d.dx * cos - d.dy * sin, d.dx * sin + d.dy * cos);
          }(),
      ];
      add(
        Rect.fromPoints(
          corners[0],
          corners[1],
        ).expandToInclude(Rect.fromPoints(corners[2], corners[3])),
      );
    }
    final found = bounds;
    if (found == null) return null;
    // Kenar yumuşatması için bir birim pay.
    final clipped = found.inflate(1).intersect(_frame);
    return clipped.isEmpty ? null : clipped;
  }

  /// Işıkları çizer; [alpha] bütün ışıkların saydamlığını çarpar.
  void _paintLights(Canvas canvas, NurOrguFrame frame, {double alpha = 1}) {
    const white = IyCamZeminLook.lightRingColor;
    for (final r in frame.rings) {
      if (r.radius <= 0) continue;
      final center = Offset(r.x, r.y);
      final c = white.withValues(alpha: r.opacity * alpha);
      canvas.drawCircle(
        center,
        r.radius,
        Paint()
          ..shader = ui.Gradient.radial(center, r.radius, [
            c.withValues(alpha: 0),
            c,
            c.withValues(alpha: 0),
          ], IyNurOrguTokens.ringStops),
      );
    }
    for (final b in frame.blobs) {
      final center = Offset(b.x, b.y);
      canvas.drawCircle(
        center,
        b.radius,
        Paint()
          ..shader = ui.Gradient.radial(center, b.radius, [
            for (final a in IyNurOrguTokens.blobAlphas)
              white.withValues(alpha: a * b.opacity * alpha),
          ], IyNurOrguTokens.blobStops),
      );
    }
    final sweep = frame.sweep;
    if (sweep != null) {
      const s = IyNurOrguTokens.sweep;
      final c = white.withValues(alpha: sweep.opacity * alpha);
      final rect = Rect.fromLTWH(sweep.x, s.y, s.width, s.height);
      canvas
        ..save()
        ..translate(s.pivot.$1, s.pivot.$2)
        ..rotate(s.angle * math.pi / 180)
        ..translate(-s.pivot.$1, -s.pivot.$2)
        ..drawRect(
          rect,
          Paint()
            ..shader = ui.Gradient.linear(
              rect.centerLeft,
              rect.centerRight,
              [c.withValues(alpha: 0), c, c.withValues(alpha: 0)],
              const [0, 0.5, 1],
            ),
        )
        ..restore();
    }
  }

  @override
  bool shouldRepaint(NurOrguPainter oldDelegate) =>
      oldDelegate.time != time ||
      oldDelegate.look != look ||
      oldDelegate.layers != layers ||
      oldDelegate.timeline != timeline;
}
