/// `textContrastGuideline`'ın örneklemesi yanıldığında kullanılan YEDEK ölçüm.
///
/// Flutter'ın yönergesi her düğümün en sık açık ve en sık koyu rengini
/// karşılaştırır. İnce (11-14 dp) metinde en sık "koyu" renk metnin kendi
/// rengi değil kenar yumuşatma tonudur; gradyan zeminde ise metin hiç
/// örneklenmez. Bu yüzden oran gerçekte yeterli olsa da düşük çıkar.
///
/// Yedek ölçüm YALNIZ yönergenin işaretlediği metinler için çalışır (başka
/// metni aklamaz ya da yargılamaz): yönergenin hata iletisinden işaretlenen
/// düğümlerin etiketi okunur ve o metinle aynı düz metne sahip `RichText`'ler
/// ölçülür. Burada metnin gerçek rengi widget'tan okunur (`RichText`'in etkin
/// stili, saydamsa zeminle karıştırılır), zemin rengi o metnin kapladığı
/// alandaki en sık renktir (metin rengine yakın pikseller sayılmaz). Eşik
/// aynıdır: normal metin 4.5, büyük metin (>= 18 dp, ya da kalın ve >= 14 dp)
/// 3.
///
/// Görünürlük `hitTestable` ile DEĞİL, görünür alanla denetlenir
/// (`IgnorePointer`/`AbsorbPointer` altındaki metin de görünürdür). İşaretlenip
/// ölçülemeyen metin (görünür bir karşılığı yok) AKLANMAZ: test düşer.
/// Aklanan ve ölçülemeyen metinler test çıktısına `[kontrast]` ön ekiyle
/// yazılır.
library;

import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

double _channel(double v) =>
    v <= 0.03928 ? v / 12.92 : math.pow((v + 0.055) / 1.055, 2.4).toDouble();

double _luminance(Color c) =>
    0.2126 * _channel(c.r) + 0.7152 * _channel(c.g) + 0.0722 * _channel(c.b);

double _ratio(Color a, Color b) {
  final x = _luminance(a);
  final y = _luminance(b);
  return (math.max(x, y) + 0.05) / (math.min(x, y) + 0.05);
}

Color _over(Color fg, Color bg) => Color.alphaBlend(fg, bg);

bool _near(Color a, Color b) =>
    (a.r - b.r).abs() < 0.08 &&
    (a.g - b.g).abs() < 0.08 &&
    (a.b - b.b).abs() < 0.08;

/// Yönergenin işaretlediği bir metin düğümü.
final class FlaggedText {
  /// İşaretlenen düğüm.
  const FlaggedText(this.label, this.fontSize, this.ratio);

  /// Düğümün etiketi (düz metin).
  final String label;

  /// Yönergenin bildirdiği yazı boyutu.
  final String fontSize;

  /// Yönergenin bulduğu oran.
  final double ratio;

  @override
  String toString() => '"$label" ${fontSize}dp (yönerge oranı $ratio)';
}

final RegExp _flagged = RegExp(
  r'SemanticsNode#\d+\([^\n]*?(?:label|value): "([\s\S]*?)"(?:, [^\n]*?)?\):\n'
  r'Expected contrast ratio of at least ([\d.]+) but found ([\d.]+) '
  r'for a font size of ([^\s.]+(?:\.\d+)?)',
);

/// `SemanticsNode.toString` etiketteki satır sonlarını `\n` diye yazar.
String _unescape(String label) => label
    .replaceAll(r'\n', '\n')
    .replaceAll(r'\r', '\r')
    .replaceAll(r'\t', '\t');

/// Yönergenin hata iletisinden işaretlenen düğümleri çıkarır.
List<FlaggedText> parseFlaggedTexts(String reason) => [
  for (final m in _flagged.allMatches(reason))
    FlaggedText(_unescape(m.group(1)!), m.group(4)!, double.parse(m.group(3)!)),
];

/// Yedek ölçümün sonucu.
final class ContrastMeasurement {
  /// Sonuç.
  ContrastMeasurement({
    required this.failures,
    required this.cleared,
    required this.unmeasured,
  });

  /// Gerçek renkle de eşiğin altında kalanlar.
  final List<String> failures;

  /// Yönerge işaretledi ama gerçek renkle eşiği geçenler (rapor için).
  final List<String> cleared;

  /// Yönerge işaretledi ama ölçülemeyenler (görünür karşılığı yok); aklanmaz.
  final List<String> unmeasured;
}

/// Bir `RenderParagraph`'ın ekranda görünen alanı; görünür değilse `null`.
/// `hitTestable` değil, görünürlük: kapalı (`Offstage`), saydamlığı sıfır ya
/// da kırpılmış (kaydırılan listenin dışı, ekran dışı) metin görünmez sayılır.
Rect? _visibleRect(RenderParagraph render, double width, double height) {
  if (!render.attached || !render.hasSize) return null;
  var box = render.localToGlobal(Offset.zero) & render.size;
  for (RenderObject? node = render.parent; node != null; node = node.parent) {
    if (node is RenderOffstage && node.offstage) return null;
    if (node is RenderOpacity && node.opacity == 0) return null;
    if (node is RenderAnimatedOpacity && node.opacity.value == 0) return null;
    if (node is RenderAbstractViewport && node is RenderBox) {
      final viewport = node as RenderBox;
      box = box.intersect(viewport.localToGlobal(Offset.zero) & viewport.size);
    }
  }
  final rect = box.intersect(Rect.fromLTWH(0, 0, width, height));
  return rect.isEmpty ? null : rect;
}

/// Bir metnin ölçülen oranı.
final class _Measured {
  const _Measured(this.size, this.ratio, this.min, this.text, this.bg);

  final double size;
  final double ratio;
  final double min;
  final Color text;
  final Color bg;

  bool get passes => ratio + 0.01 >= min;

  String describe(String label) =>
      '"$label" ${size}dp: oran ${ratio.toStringAsFixed(2)} '
      '(eşik $min, metin $text, zemin $bg)';
}

/// Ekran görüntüsünü ([data], [width] piksel genişlikte) alır.
Future<(ByteData, int, int)> _screenshot(WidgetTester tester) async {
  final view = tester.binding.renderViews.first;
  final layer = view.debugLayer! as OffsetLayer;
  late int width;
  final byteData = await tester.binding.runAsync<ByteData?>(() async {
    final ratio = 1 / view.flutterView.devicePixelRatio;
    final image = await layer.toImage(view.paintBounds, pixelRatio: ratio);
    width = image.width;
    final data = await image.toByteData();
    image.dispose();
    return data;
  });
  final data = byteData!;
  return (data, width, data.lengthInBytes ~/ 4 ~/ width);
}

/// [render]'ın gerçek metin rengini ve zemin rengini ölçer; görünür değilse
/// ya da ölçülemezse `null`.
_Measured? _measureParagraph(
  RenderParagraph render,
  ByteData data,
  int width,
  int height,
) {
  final style = render.text.style;
  final color = style?.color;
  if (color == null || color.a == 0) return null;
  final rect = _visibleRect(render, width.toDouble(), height.toDouble());
  if (rect == null) return null;
  final left = rect.left.floor();
  final right = rect.right.ceil();
  final top = rect.top.floor();
  final bottom = rect.bottom.ceil();
  // Zemin gürültülü olabilir (cam, gradyan): renkler 4 bitlik kovalara
  // ayrılır, en kalabalık kovanın ortalaması zemin sayılır.
  final counts = <int, int>{};
  final sums = <int, List<int>>{};
  for (var x = left; x < right && x < width; x++) {
    for (var y = top; y < bottom && y < height; y++) {
      final rgba = data.getUint32((y * width + x) * 4);
      final r = (rgba >> 24) & 0xFF;
      final g = (rgba >> 16) & 0xFF;
      final b = (rgba >> 8) & 0xFF;
      final key = ((r >> 4) << 8) | ((g >> 4) << 4) | (b >> 4);
      counts.update(key, (v) => v + 1, ifAbsent: () => 1);
      final sum = sums.putIfAbsent(key, () => [0, 0, 0]);
      sum[0] += r;
      sum[1] += g;
      sum[2] += b;
    }
  }
  final opaqueText = color.a == 1 ? color : null;
  Color? bg;
  var best = 0;
  for (final entry in counts.entries) {
    final sum = sums[entry.key]!;
    final n = entry.value;
    final c = Color.fromARGB(255, sum[0] ~/ n, sum[1] ~/ n, sum[2] ~/ n);
    if (opaqueText != null && _near(c, opaqueText)) continue;
    if (n > best) {
      best = n;
      bg = c;
    }
  }
  if (bg == null) return null;
  final size = style?.fontSize ?? 14;
  final bold = (style?.fontWeight?.value ?? 400) >= 700;
  final large = size >= 18 || (bold && size >= 14);
  final text = _over(color, bg);
  return _Measured(size, _ratio(text, bg), large ? 3.0 : 4.5, text, bg);
}

List<RenderParagraph> _paragraphs(Finder finder) => [
  for (final element in finder.evaluate())
    if (element.renderObject case final RenderParagraph render) render,
];

String _plain(String text) => text.replaceAll('\r\n', '\n');

/// Yönergenin işaretlediği [flagged] metinlerin gerçek renginin zeminine
/// oranını ölçer. Yalnız etiketi işaretlenen düğümle aynı olan, ekranda
/// görünen `RichText`'ler ölçülür.
Future<ContrastMeasurement> measureFlaggedTexts(
  WidgetTester tester,
  List<FlaggedText> flagged,
) async {
  final (data, width, height) = await _screenshot(tester);
  final failures = <String>[];
  final cleared = <String>[];
  final unmeasured = <String>[];
  final paragraphs = _paragraphs(find.byType(RichText));
  for (final flag in flagged) {
    var measured = 0;
    for (final render in paragraphs) {
      if (_plain(render.text.toPlainText()) != _plain(flag.label)) continue;
      final result = _measureParagraph(render, data, width, height);
      if (result == null) continue;
      measured++;
      (result.passes ? cleared : failures).add(result.describe(flag.label));
    }
    if (measured == 0) unmeasured.add(flag.toString());
  }
  return ContrastMeasurement(
    failures: failures,
    cleared: cleared,
    unmeasured: unmeasured,
  );
}

/// Yönergenin hiç bakmadığı (`hitTestable` olmayan: `IgnorePointer`,
/// `AbsorbPointer`, örtülü) ama ekranda görünen metinleri ölçer ve eşiğin
/// altındakileri döndürür. Yalnız RAPOR içindir: test düşürmez.
Future<List<String>> lowContrastUncheckedTexts(WidgetTester tester) async {
  final all = _paragraphs(find.byType(RichText));
  final checked = _paragraphs(find.byType(RichText).hitTestable()).toSet();
  final unchecked = [
    for (final render in all)
      if (!checked.contains(render) &&
          render.text.toPlainText().trim().isNotEmpty)
        render,
  ];
  if (unchecked.isEmpty) return const [];
  final (data, width, height) = await _screenshot(tester);
  return [
    for (final render in unchecked)
      if (_measureParagraph(render, data, width, height)
          case final _Measured result when !result.passes)
        result.describe(render.text.toPlainText()),
  ];
}

/// Flutter'ın `textContrastGuideline`'ı geçmezse, YALNIZ onun işaretlediği
/// metinleri gerçek renklerle ölçer; hiçbiri eşiğin altında kalmazsa ve
/// hepsi ölçülebildiyse geçer. Aklanan ve ölçülemeyen metinler çıktıya
/// yazılır.
Future<void> expectTextContrast(WidgetTester tester, Matcher guideline) async {
  // Yönergenin atladığı (hitTestable olmayan) metinler yalnız raporlanır.
  for (final line in await lowContrastUncheckedTexts(tester)) {
    debugPrint(
      '[kontrast] yönerge bu metne bakmadı (hitTestable değil): $line',
    );
  }
  try {
    await expectLater(tester, guideline);
  } on TestFailure {
    final evaluation = await textContrastGuideline.evaluate(tester);
    if (evaluation.passed) return;
    final flagged = parseFlaggedTexts(evaluation.reason ?? '');
    if (flagged.isEmpty) {
      // İşaretlenen düğüm ayrıştırılamadı: aklanamaz.
      fail(
        'Metin kontrastı yönergesi düştü; yedek ölçüm düğümü '
        'ayrıştıramadı:\n${evaluation.reason}',
      );
    }
    final measurement = await measureFlaggedTexts(tester, flagged);
    for (final line in measurement.cleared) {
      debugPrint('[kontrast] yönerge işaretledi, gerçek renkle geçti: $line');
    }
    for (final line in measurement.unmeasured) {
      debugPrint('[kontrast] yönerge işaretledi, ölçülemedi: $line');
    }
    final problems = [
      ...measurement.failures,
      for (final line in measurement.unmeasured)
        'ölçülemedi (görünür karşılığı yok): $line',
    ];
    expect(problems, isEmpty, reason: problems.join('\n'));
  }
}

/// Erişilebilirlik matrisinin dört yönergesi: Android 48 dp, iOS 44 dp,
/// etiketli hedef ve metin kontrastı ([expectTextContrast] ile, yönerge
/// yanıldığında gerçek renk ölçümüyle; eşik aynıdır).
Future<void> expectAccessibilityGuidelines(WidgetTester tester) async {
  await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
  await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
  await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
  await expectTextContrast(tester, meetsGuideline(textContrastGuideline));
}
