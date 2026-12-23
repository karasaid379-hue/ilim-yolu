import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_core/ilim_core.dart' show VisualQuality;
import 'package:ilim_ui/ilim_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../score/score_test_helpers.dart';
import 'scene.dart';

/// Cam yüzey kontrast ölçümü. Denetimler süreyi kısaltmak için
/// `components/iy_surface_contrast_*_test.dart` dosyalarına bölünmüştür; toplam
/// sayı `components/iy_surface_contrast_test.dart` ile kilitlidir.
///
/// Bulanıklıksız (taklit) çizilen cam yüzeyin üstündeki gövde metninin
/// kontrastı, hareketli zemin döngüsü boyunca çizilen karelerden ölçülür.
///
/// "Dengeli" ve "Pil dostu" kalitede, ya da "Yüksek"te gerçek bulanıklıklı
/// bir camın içinde cam yüzeyler bulanıklıksız çizilir; önceden
/// bulanıklaştırılmış zemin görüntüsü verilmemişse kafes çizgileri, yol
/// ışığı ve şerit süpürmesi yüzeyin arkasında keskin kalır. Sözleşme: yüzeyin
/// üstündeki gövde metni (kart ve soluk camda `text` ve `textMuted`, renkli ve
/// seçili camda `text`) döngünün her anında ≥ 4.5:1'dir.
///
/// Ölçüm `cam_zemin_contrast_test` ile aynıdır: bir gövde metni satırı
/// boyunda (24 × 24 dp) kayan pencerenin ortalama rengi metin rengiyle
/// karşılaştırılır (yarı saydam metin önce bu renge bindirilir). Nur
/// yıldızlarının gövdesi metin altına konmayan süsleme sembolüdür, ölçüme
/// girmez (ışıması girer).
const int contrastWindow = 24;
const int contrastStride = 12;
const Size _screen = Size(390, 844);
const double contrastStep = 0.25;
const int _window = contrastWindow;
const int _stride = contrastStride;

/// Zemin döngüsünün ölçülen anları (saniye).
final List<double> contrastTimes = [
  for (var i = 0; i < (IyNurOrguTokens.cycle / contrastStep).round(); i++)
    i * contrastStep,
];

/// Bir test dosyasının koştuğu denetim grubu.
enum ContrastGroup {
  /// Yüksek kalite: gerçek kartın içindeki şık ve hap şeritleri.
  stripsInCard,

  /// Yüksek kalite: kendi bulanıklığını seçen şık ve hap.
  strips,

  /// Yüksek kalite: gerçek bulanıklıklı cam yüzey türleri.
  glass,

  /// Bulanıklıksız (taklit) cam yüzey türleri.
  imitation,
}

/// Tek bir kontrast denetimi (bir `testWidgets`).
typedef ContrastCase = ({
  IyPalette palette,
  ContrastGroup group,
  String name,
  Future<void> Function(WidgetTester tester) body,
});

const List<IyPalette> contrastPalettes = [IyPalette.camNight, IyPalette.camDay];

/// [palette] ve [group] denetimlerini test olarak kaydeder.
void runContrastShard(IyPalette palette, ContrastGroup group) {
  for (final c in contrastCases()) {
    if (c.palette != palette || c.group != group) continue;
    testWidgets(c.name, c.body, timeout: const Timeout(Duration(minutes: 5)));
  }
}

bool _onNurStar(Rect window) {
  for (final s in IyNurOrguTokens.nurStars) {
    final r = 100 * s.scale * IyNurOrguTokens.pulseScale;
    final c = Offset(s.x, s.y);
    final nearest = Offset(
      c.dx.clamp(window.left, window.right),
      c.dy.clamp(window.top, window.bottom),
    );
    if ((nearest - c).distance <= r) return true;
  }
  return false;
}

/// Görüntüdeki en kötü kontrast ve yeri ([texts] renklerinin en kötüsü).
({double ratio, Rect at}) _worst(
  ByteData data,
  List<Color> texts, {
  double inset = 0,
  Iterable<int>? rows,
}) {
  final w = _screen.width.round();
  final h = _screen.height.round();
  // Kanal başına toplam alan tabloları (summed-area table).
  final sats = [for (var k = 0; k < 3; k++) Float64List((w + 1) * (h + 1))];
  for (var k = 0; k < 3; k++) {
    final sat = sats[k];
    for (var y = 0; y < h; y++) {
      var row = 0.0;
      for (var x = 0; x < w; x++) {
        row += data.getUint8((y * w + x) * 4 + k);
        sat[(y + 1) * (w + 1) + x + 1] = sat[y * (w + 1) + x + 1] + row;
      }
    }
  }
  double mean(int k, int x, int y) {
    final sat = sats[k];
    return (sat[(y + _window) * (w + 1) + x + _window] -
            sat[y * (w + 1) + x + _window] -
            sat[(y + _window) * (w + 1) + x] +
            sat[y * (w + 1) + x]) /
        (_window * _window);
  }

  final xs = {for (var x = 0; x + _window <= w; x += _stride) x, w - _window};
  final ys =
      rows?.toSet() ??
      {for (var y = 0; y + _window <= h; y += _stride) y, h - _window};
  var worst = (ratio: double.infinity, at: Rect.zero);
  for (final y in ys) {
    for (final x in xs) {
      final rect = Rect.fromLTWH(
        x.toDouble(),
        y.toDouble(),
        _window.toDouble(),
        _window.toDouble(),
      );
      if (_onNurStar(rect)) continue;
      if (rect.left < inset ||
          rect.top < inset ||
          rect.right > w - inset ||
          rect.bottom > h - inset) {
        continue;
      }
      final bg = Color.fromARGB(
        255,
        mean(0, x, y).round(),
        mean(1, x, y).round(),
        mean(2, x, y).round(),
      );
      for (final text in texts) {
        final ratio = contrastRatio(text, bg);
        if (ratio < worst.ratio) worst = (ratio: ratio, at: rect);
      }
    }
  }
  return worst;
}

/// Bütün denetimler (bölünmeden önceki tek dosyayla aynı ad ve sıra).
List<ContrastCase> contrastCases() {
  final cases = <ContrastCase>[];
  final times = contrastTimes;

  void add(
    IyPalette palette,
    ContrastGroup group,
    String name,
    Future<void> Function(WidgetTester tester) body,
  ) => cases.add((palette: palette, group: group, name: name, body: body));

  /// [scene] döngünün her anında çizilir; en kötü kontrast ≥ 4.5 olmalıdır.
  Future<void> expectContrast(
    WidgetTester tester, {
    required IyPalette palette,
    required List<Color> texts,
    required Widget Function(Duration at) scene,
    VisualQuality quality = VisualQuality.balanced,
    double inset = 0,
    Iterable<int>? rows,
  }) async {
    final failures = <String>[];
    var worst = double.infinity;
    var measured = 0;
    for (final t in times) {
      final at = Duration(milliseconds: (t * 1000).round());
      await pumpIy(
        tester,
        scene(at),
        palette: palette,
        quality: quality,
        size: _screen,
      );
      final r = _worst(
        await captureScreen(tester),
        texts,
        inset: inset,
        rows: rows,
      );
      worst = math.min(worst, r.ratio);
      measured++;
      if (r.ratio < kBodyContrast) {
        failures.add(
          't=${t.toStringAsFixed(2)} ${r.ratio.toStringAsFixed(2)} ${r.at}',
        );
      }
    }
    expect(failures, isEmpty, reason: failures.take(10).join('\n'));
    expect(worst, greaterThanOrEqualTo(kBodyContrast));
    expect(measured, times.length);
  }

  // Yüksek: kendi bulanıklığını seçen şık ve hap (IyGlassPane.backdrop).
  // Ekran gerçek boyutlu şık/hap şeritleriyle doldurulur (degrade ve ışık
  // gerçek kutudaki gibi); metin satırı her şeridin ortasındadır, ölçüm o
  // satırda ve yatay iç boşluğun (10 dp) içinde yapılır.
  for (final palette in [IyPalette.camNight, IyPalette.camDay]) {
    final comp = IyComponents.forPalette(palette);
    final scrim = IyComponents.textScrim(palette);
    for (final (name, look, blur, height) in [
      ('şık boşta', comp.answerIdle, IyGlassBackdrop.answer, comp.answerHeight),
      (
        'şık doğru',
        comp.answerCorrect,
        IyGlassBackdrop.answer,
        comp.answerHeight,
      ),
      (
        'şık yanlış',
        comp.answerWrong,
        IyGlassBackdrop.answer,
        comp.answerHeight,
      ),
      (
        'şık gösterilen',
        comp.answerReveal,
        IyGlassBackdrop.answer,
        comp.answerHeight,
      ),
      (
        'hap doğru',
        comp.feedbackCorrect.scrimmed(scrim),
        IyGlassBackdrop.feedback,
        comp.feedbackHeight,
      ),
      (
        'hap yanlış',
        comp.feedbackWrong.scrimmed(scrim),
        IyGlassBackdrop.feedback,
        comp.feedbackHeight,
      ),
      (
        'hap süre doldu',
        comp.feedbackLate.scrimmed(scrim),
        IyGlassBackdrop.feedback,
        comp.feedbackHeight,
      ),
    ]) {
      final h = height.round();
      final count = (_screen.height / h).floor();
      final rows = [for (var i = 0; i < count; i++) i * h + (h - _window) ~/ 2];
      Widget strips(int n) => Column(
        children: [
          for (var i = 0; i < n; i++)
            SizedBox(
              height: h.toDouble(),
              child: IyGlassPane(
                fillTop: look.fill,
                fillBottom: look.fillEnd,
                rim: IyGlassRim(
                  border: look.border,
                  width: look.borderWidth,
                  sheen: look.highlight,
                ),
                radius: BorderRadius.circular(comp.answerRadius),
                backdrop: blur,
              ),
            ),
        ],
      );
      // Gerçek bulanıklıklı kartın içinde (ör. soru kartındaki şık): pane
      // ikinci bulanıklık çizmez, dolgusunun altına imitationUnderlay serer.
      const pad = 16;
      final inner = ((_screen.height - 2 * pad) / h).floor();
      add(
        palette,
        ContrastGroup.stripsInCard,
        'Yüksek: gerçek kartın içinde $name (${palette.name}) metni döngü '
        'boyunca ≥ 4.5',
        (tester) => expectContrast(
          tester,
          palette: palette,
          texts: [look.text],
          quality: VisualQuality.high,
          inset: pad + 10,
          rows: [
            for (var i = 0; i < inner; i++) pad + i * h + (h - _window) ~/ 2,
          ],
          scene: (at) => IyGlassScope(
            child: Stack(
              children: [
                Positioned.fill(child: CamZemin.still(at: at)),
                Positioned.fill(
                  child: IySurface(
                    radius: BorderRadius.zero,
                    padding: const EdgeInsets.all(16),
                    child: strips(inner),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
      add(
        palette,
        ContrastGroup.strips,
        'Yüksek: $name (${palette.name}) metni döngü boyunca ≥ 4.5',
        (tester) => expectContrast(
          tester,
          palette: palette,
          texts: [look.text],
          quality: VisualQuality.high,
          inset: 10,
          rows: rows,
          scene: (at) => IyGlassScope(
            child: Stack(
              children: [
                Positioned.fill(child: CamZemin.still(at: at)),
                Column(
                  children: [
                    for (var i = 0; i < count; i++)
                      SizedBox(
                        height: h.toDouble(),
                        width: _screen.width,
                        child: IyGlassPane(
                          fillTop: look.fill,
                          fillBottom: look.fillEnd,
                          rim: IyGlassRim(
                            border: look.border,
                            width: look.borderWidth,
                            sheen: look.highlight,
                          ),
                          radius: BorderRadius.circular(comp.answerRadius),
                          backdrop: blur,
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
    }
  }

  // Yüksek kalite (kullanıcı kararı 2026-12-15): bütçe yok, her üst düzey cam
  // gerçek bulanıklıkla çizilir; gerçek camın içindeki cam yalnız dolguyla.
  // Sözleşme taklitteki gibidir: gövde metni döngünün her anında ≥ 4.5:1.
  for (final palette in [IyPalette.camNight, IyPalette.camDay]) {
    final colors = IyColors.forPalette(palette);
    for (final kind in IySurfaceKind.values) {
      final texts = [
        colors.text,
        if (kind == IySurfaceKind.card || kind == IySurfaceKind.soft)
          colors.textMuted,
      ];
      add(
        palette,
        ContrastGroup.glass,
        'Yüksek: gerçek bulanıklıklı cam (${palette.name}, ${kind.name}) '
        'üstündeki gövde metni döngü boyunca ≥ 4.5',
        (tester) => expectContrast(
          tester,
          palette: palette,
          texts: texts,
          quality: VisualQuality.high,
          scene: (at) => IyGlassScope(
            child: Stack(
              children: [
                Positioned.fill(child: CamZemin.still(at: at)),
                Positioned.fill(
                  child: IySurface(kind: kind, radius: BorderRadius.zero),
                ),
              ],
            ),
          ),
        ),
      );
      if (kind == IySurfaceKind.card) continue;
      add(
        palette,
        ContrastGroup.glass,
        'Yüksek: gerçek kartın içindeki ${kind.name} cam (${palette.name}) '
        'üstündeki gövde metni döngü boyunca ≥ 4.5',
        (tester) => expectContrast(
          tester,
          palette: palette,
          texts: texts,
          quality: VisualQuality.high,
          scene: (at) => IyGlassScope(
            child: Stack(
              children: [
                Positioned.fill(child: CamZemin.still(at: at)),
                Positioned.fill(
                  // İç cam kartın kenarına yaslanmaz (kartlar iç boşluklu);
                  // iki camın üst ışığı aynı piksellere binmez. Kartın
                  // kendisi yukarıdaki testte ölçülür.
                  child: IySurface(
                    radius: BorderRadius.zero,
                    padding: const EdgeInsets.all(16),
                    child: IySurface(kind: kind, radius: BorderRadius.zero),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }
  }

  for (final palette in [IyPalette.camNight, IyPalette.camDay]) {
    final colors = IyColors.forPalette(palette);
    for (final kind in IySurfaceKind.values) {
      add(
        palette,
        ContrastGroup.imitation,
        'taklit cam yüzey (${palette.name}, ${kind.name}) üstündeki gövde '
        'metni döngü boyunca ≥ 4.5',
        (tester) async {
          final failures = <String>[];
          var worst = double.infinity;
          var measured = 0;
          for (final t in times) {
            final at = Duration(milliseconds: (t * 1000).round());
            await pumpIy(
              tester,
              Stack(
                children: [
                  Positioned.fill(child: CamZemin.still(at: at)),
                  Positioned.fill(
                    child: IySurface(kind: kind, radius: BorderRadius.zero),
                  ),
                ],
              ),
              palette: palette,
              size: _screen,
            );
            final r = _worst(await captureScreen(tester), [
              colors.text,
              // Soluk metin yalnızca kart ve soluk camda kullanılır; renkli
              // ve seçili camın üstündeki metin `text`tir.
              if (kind == IySurfaceKind.card || kind == IySurfaceKind.soft)
                colors.textMuted,
            ]);
            worst = math.min(worst, r.ratio);
            measured++;
            if (r.ratio < kBodyContrast) {
              failures.add(
                't=${t.toStringAsFixed(2)} ${r.ratio.toStringAsFixed(2)} '
                '${r.at}',
              );
            }
          }
          expect(failures, isEmpty, reason: failures.take(10).join('\n'));
          expect(worst, greaterThanOrEqualTo(kBodyContrast));
          expect(measured, times.length);
        },
      );
    }
  }

  return cases;
}
