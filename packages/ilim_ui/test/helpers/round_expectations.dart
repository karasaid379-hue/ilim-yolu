import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:material_ui/material_ui.dart';

/// Tur ekranı bileşenlerinin (A4 P5) ortak test yardımcıları.

/// [expected] ile Türkçe büyük harf kurallarıyla (i/İ, ı/I) eşleşen `Text`.
///
/// Oyun temasında etiketler büyük harfle çizilir ("HAZIRIM"); bileşenin hangi
/// harf biçimini seçtiği testin konusu değildir.
Finder findTextCI(String expected) => find.byWidgetPredicate(
  (w) =>
      w is Text &&
      (w.data ?? w.textSpan?.toPlainText() ?? '').isNotEmpty &&
      trUpper(w.data ?? w.textSpan!.toPlainText()) == trUpper(expected),
  description: 'Text ≈ "$expected" (büyük/küçük harf önemsiz)',
);

/// Metni [expected] parçasını içeren `Text` (büyük/küçük harf önemsiz).
Finder findTextContainingCI(String expected) => find.byWidgetPredicate(
  (w) =>
      w is Text &&
      trUpper(w.data ?? w.textSpan?.toPlainText() ?? '')
          .contains(trUpper(expected)),
  description: 'Text ⊇ "$expected" (büyük/küçük harf önemsiz)',
);

/// [within] altındaki bütün `Text` metinlerinin tek satırda, Türkçe büyük
/// harfle birleştirilmiş hâli.
String visibleText(WidgetTester tester, Finder within) {
  final parts = <String>[];
  for (final text in tester.widgetList<Text>(
    find.descendant(of: within, matching: find.byType(Text)),
  )) {
    final s = text.data ?? text.textSpan?.toPlainText() ?? '';
    if (s.trim().isNotEmpty) parts.add(trUpper(s));
  }
  return parts.join(' ');
}

/// Etiketi [label] olan (büyük/küçük harf önemsiz) düğmenin `IyPressable`ı.
Finder pressableLabelled(String label) =>
    find.ancestor(of: findTextCI(label), matching: find.byType(IyPressable));

/// [finder] metninin çizim rengi (açık stil rengi, yoksa ata stil).
Color textColorOf(WidgetTester tester, Finder finder) {
  final text = tester.widget<Text>(finder);
  return text.style?.color ??
      DefaultTextStyle.of(tester.element(finder)).style.color!;
}

/// İki ekran görüntüsü arasındaki fark.
typedef PixelDiff = ({int count, Rect? bounds});

/// [a] ve [b] (genişliği [width] olan RGBA görüntüler) arasında, herhangi bir
/// kanalda [tolerance]'tan fazla farklı piksellerin sayısı ve sınırları.
PixelDiff pixelDiff(ByteData a, ByteData b, int width, {int tolerance = 6}) {
  expect(b.lengthInBytes, a.lengthInBytes, reason: 'görüntü boyutları');
  var count = 0;
  var minX = 1 << 30, minY = 1 << 30, maxX = -1, maxY = -1;
  for (var i = 0; i < a.lengthInBytes; i += 4) {
    final d = math.max(
      (a.getUint8(i) - b.getUint8(i)).abs(),
      math.max(
        (a.getUint8(i + 1) - b.getUint8(i + 1)).abs(),
        (a.getUint8(i + 2) - b.getUint8(i + 2)).abs(),
      ),
    );
    if (d <= tolerance) continue;
    count++;
    final p = i ~/ 4;
    final x = p % width, y = p ~/ width;
    minX = math.min(minX, x);
    maxX = math.max(maxX, x);
    minY = math.min(minY, y);
    maxY = math.max(maxY, y);
  }
  return (
    count: count,
    bounds: count == 0
        ? null
        : Rect.fromLTRB(
            minX.toDouble(),
            minY.toDouble(),
            maxX + 1.0,
            maxY + 1.0,
          ),
  );
}

/// İki görüntünün her baytı aynı mı.
bool sameImage(ByteData a, ByteData b) {
  if (a.lengthInBytes != b.lengthInBytes) return false;
  for (var i = 0; i < a.lengthInBytes; i++) {
    if (a.getUint8(i) != b.getUint8(i)) return false;
  }
  return true;
}

/// [data] görüntüsünde [rect] metin kutusunun hemen dışındaki halkanın
/// (2 dp) pikselleriyle [text] rengi arasındaki en düşük kontrast: metnin
/// durduğu zeminin kontrastı.
///
/// [exclude]: halkanın üstüne taşan komşu metin kutuları (bu pikseller zemin
/// sayılmaz).
///
/// [overhang]: tek satırlık metinde satır kutusunun yüksekliğine oranla,
/// işaretli harflerin (Ç, Ş, Ğ) ve alt uzantıların (y, g) kutu dışına taşan
/// kısmı; halka bu taşmanın ötesinden başlar. Çok satırlı metinde 0 bırakılır
/// (yoksa halka metnin kendi satırlarına girer).
///
/// Metin glifleri halkaya girmez; halka metnin altındaki dolgudur. Görüntüde
/// çizilmiş metin zaten kutunun içinde kaldığından ayrı bir "metinsiz" çizim
/// gerekmez.
double worstRingContrast(
  ByteData data,
  int width,
  int height,
  Rect rect,
  Color text, {
  Iterable<Rect> exclude = const [],
  double overhang = 0,
}) {
  final pad = rect.height * overhang;
  final outer = Rect.fromLTRB(
    rect.left - 3,
    rect.top - 3 - pad,
    rect.right + 3,
    rect.bottom + 3 + pad,
  );
  final inner = Rect.fromLTRB(
    rect.left - 1,
    rect.top - 1 - pad,
    rect.right + 1,
    rect.bottom + 1 + pad,
  );
  var worst = double.infinity;
  for (var y = outer.top.floor(); y < outer.bottom.ceil(); y++) {
    for (var x = outer.left.floor(); x < outer.right.ceil(); x++) {
      if (x < 0 || y < 0 || x >= width || y >= height) continue;
      final center = Offset(x + 0.5, y + 0.5);
      if (inner.contains(center)) continue;
      // Komşu metinlerin kendi gliflerini zemin sayma.
      if (exclude.any((r) => r.inflate(1).contains(center))) continue;
      final i = (y * width + x) * 4;
      final background = Color.fromARGB(
        255,
        data.getUint8(i),
        data.getUint8(i + 1),
        data.getUint8(i + 2),
      );
      worst = math.min(worst, contrastRatio(text, background));
    }
  }
  return worst;
}

/// Ekran okuyucu ağacındaki bütün etiketler (derinlemesine).
List<String> semanticsLabels(WidgetTester tester) {
  final labels = <String>[];
  // Görünümün anlamsal ağacı görünümün kendi `PipelineOwner`ındadır;
  // `rootPipelineOwner.semanticsOwner` kökü boş döner.
  final root =
      tester.binding.renderViews.first.owner?.semanticsOwner?.rootSemanticsNode;
  void visit(SemanticsNode node) {
    final d = node.getSemanticsData();
    if (d.label.isNotEmpty) labels.add(d.label);
    node.visitChildren((c) {
      visit(c);
      return true;
    });
  }

  if (root != null) visit(root);
  return labels;
}

/// Ekran okuyucu ağacındaki bütün ipuçları (derinlemesine).
List<String> semanticsHints(WidgetTester tester) {
  final hints = <String>[];
  final root =
      tester.binding.renderViews.first.owner?.semanticsOwner?.rootSemanticsNode;
  void visit(SemanticsNode node) {
    final d = node.getSemanticsData();
    if (d.hint.isNotEmpty) hints.add(d.hint);
    node.visitChildren((c) {
      visit(c);
      return true;
    });
  }

  if (root != null) visit(root);
  return hints;
}

/// [data] görüntüsünde [rect] içine çizilmiş bir şeklin (ikon, yıldız)
/// zeminden ne kadar ayrıştığı: kutunun hemen dışındaki halkanın (2–4 px)
/// ortalama rengi zemin sayılır; kutunun içindeki piksellerin bu zemine en
/// yüksek kontrastı döner. Şeklin bir kısmı (dolgu ya da kontur) zeminden
/// ayrışıyorsa şekil seçilir (WCAG 1.4.11, metin dışı öğe 3:1).
double bestShapeContrast(ByteData data, int width, Rect rect) {
  final height = data.lengthInBytes ~/ (width * 4);
  Color at(int x, int y) {
    final i = (y * width + x) * 4;
    return Color.fromARGB(
      255,
      data.getUint8(i),
      data.getUint8(i + 1),
      data.getUint8(i + 2),
    );
  }

  final outer = rect.inflate(4);
  final inner = rect.inflate(2);
  var r = 0.0;
  var g = 0.0;
  var b = 0.0;
  var n = 0;
  for (var y = outer.top.floor(); y < outer.bottom.ceil(); y++) {
    for (var x = outer.left.floor(); x < outer.right.ceil(); x++) {
      if (x < 0 || y < 0 || x >= width || y >= height) continue;
      if (inner.contains(Offset(x + 0.5, y + 0.5))) continue;
      final c = at(x, y);
      r += c.r;
      g += c.g;
      b += c.b;
      n++;
    }
  }
  final background = Color.from(
    alpha: 1,
    red: r / n,
    green: g / n,
    blue: b / n,
  );
  var best = 1.0;
  for (var y = rect.top.ceil(); y < rect.bottom.floor(); y++) {
    for (var x = rect.left.ceil(); x < rect.right.floor(); x++) {
      best = math.max(best, contrastRatio(at(x, y), background));
    }
  }
  return best;
}

/// [finder] metninin gerçekten çizilen gliflerinin küresel sınırları
/// (boşluklar sayılmaz: sarılan satırların sonundaki boşluk hizayı
/// bozmaz). `Text` kutusu genişliği doldursa da metnin yatay konumu (sola
/// yaslı / ortalı) buradan okunur.
Rect paintedTextRect(WidgetTester tester, Finder finder) {
  final paragraph = tester.renderObject<RenderParagraph>(
    find.descendant(of: finder, matching: find.byType(RichText)).first,
  );
  final plain = paragraph.text.toPlainText();
  Rect? rect;
  for (var i = 0; i < plain.length; i++) {
    if (plain[i].trim().isEmpty) continue;
    for (final box in paragraph.getBoxesForSelection(
      TextSelection(baseOffset: i, extentOffset: i + 1),
    )) {
      rect = rect == null ? box.toRect() : rect.expandToInclude(box.toRect());
    }
  }
  expect(rect, isNotNull, reason: 'metin çizilmemiş');
  return rect!.shift(paragraph.localToGlobal(Offset.zero));
}
