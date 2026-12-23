import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_ui/ilim_ui.dart';

/// Başörtüsü hiçbir kıyafetle boyunda ten bırakmaz (4 başörtüsü × 15 kıyafet ×
/// kadın ve kız). Aynı karakter en açık ve en koyu tenle çizilir; boyun
/// bölgesinde değişen her piksel görünen tendir.
Future<Uint8List> _render(
  String figure,
  String headwear,
  String outfit,
  String skin,
) async {
  final catalog = AvatarCatalog.current;
  String d(AvatarSlot s) => catalog.defaultFor(s, figureId: figure);
  final plan = ComposedAvatarPlan.resolve(
    CharacterSpec(
      figureId: figure,
      hairColorId: d(AvatarSlot.hairColor),
      skinToneId: skin,
      hairId: d(AvatarSlot.hair),
      headwearId: headwear,
      facialHairId: d(AvatarSlot.facialHair),
      faceId: d(AvatarSlot.face),
      outfitId: outfit,
      paletteId: d(AvatarSlot.palette),
      backgroundId: d(AvatarSlot.background),
    ),
  );
  final recorder = ui.PictureRecorder();
  ComposedAvatarPainter(plan).paint(Canvas(recorder), const Size(280, 280));
  final image = await recorder.endRecording().toImage(280, 280);
  return (await image.toByteData())!.buffer.asUint8List();
}

/// Çene altından kutunun altına kadar, boyun ve yaka şeridinde (x 100–180)
/// teni değiştirince değişen piksel sayısı.
Future<int> _visibleSkin(String figure, String headwear, String outfit) async {
  // Yüz penceresinin alt ucunun (yaklaşık çene) hemen altı.
  final top = figure == 'figure.kiz' ? 176 : 177;
  final light = await _render(figure, headwear, outfit, 'skin.t1');
  final dark = await _render(figure, headwear, outfit, 'skin.t6');
  var count = 0;
  for (var y = top; y < 280; y++) {
    for (var x = 100; x < 180; x++) {
      final i = (y * 280 + x) * 4;
      if (light[i] != dark[i] ||
          light[i + 1] != dark[i + 1] ||
          light[i + 2] != dark[i + 2]) {
        count++;
      }
    }
  }
  return count;
}

void main() {
  final catalog = AvatarCatalog.current;
  final outfits = [for (final p in catalog.partsIn(AvatarSlot.outfit)) p.id];
  final scarves = [
    for (final p in catalog.partsIn(AvatarSlot.headwear))
      if (p.id.startsWith('headwear.basortusu')) p.id,
  ];
  const figures = ['figure.kadin', 'figure.kiz'];

  test('4 başörtüsü ve 15 kıyafet sınanır', () {
    expect(scarves, hasLength(4));
    expect(outfits, hasLength(15));
  });

  test('yöntem teni görür: başlıksız karakterde boyun teni vardır', () async {
    for (final figure in figures) {
      expect(
        await _visibleSkin(figure, 'headwear.yok', 'outfit.tisort'),
        greaterThan(100),
        reason: figure,
      );
    }
  });

  for (final scarf in scarves) {
    for (final figure in figures) {
      test('$scarf · $figure: hiçbir kıyafette boyunda ten yok', () async {
        final visible = <String, int>{};
        for (final outfit in outfits) {
          final n = await _visibleSkin(figure, scarf, outfit);
          if (n > 0) visible[outfit] = n;
        }
        expect(visible, isEmpty);
      });
    }
  }
}
