import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_ui/ilim_ui.dart';

/// Plan §6 katman tablosu (üretici sabitinden bağımsız ikinci kaynak).
const Map<String, int> _planZ = {
  'background': 0,
  'headwear.back': 10,
  'hair.back': 20,
  'outfit.back': 25,
  'body': 30,
  'outfit': 40,
  'accessory.neck': 45,
  'head': 50,
  'face': 60,
  'facialHair': 70,
  'accessory.face': 75,
  'hair.front': 80,
  'headwear.front': 90,
  'accessory.head': 95,
  'accessory.hand': 100,
  'emblem.frame': 0,
  'emblem.pattern': 10,
  'emblem.motif': 20,
};

const _anchors = {
  'head_top': PartAnchor.headTop,
  'face_center': PartAnchor.faceCenter,
  'neck': PartAnchor.neck,
  'hand_front': PartAnchor.handFront,
  'body': PartAnchor.body,
  'canvas': PartAnchor.canvas,
};

/// Her yuva için ayırt edilebilir, saydam olmayan renkler.
const _test = AvatarColors(
  skin: Color(0xFFE11D48),
  primary: Color(0xFF16A34A),
  secondary: Color(0xFF2563EB),
  accent: Color(0xFFF59E0B),
  hair: Color(0xFF7C3AED),
  detail: Color(0xFF0891B2),
  backdrop: Color(0xFFDB2777),
  backdropAlt: Color(0xFF65A30D),
  eyeWhite: Color(0xFFFEFEFE),
);

Future<ByteData> _render(PartArt art, {int size = 280}) async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  art.paint(canvas, _test);
  final image = await recorder.endRecording().toImage(size, size);
  return (await image.toByteData())!;
}

Color _pixel(ByteData data, int x, int y, {int width = 280}) {
  final i = (y * width + x) * 4;
  return Color.fromARGB(
    data.getUint8(i + 3),
    data.getUint8(i),
    data.getUint8(i + 1),
    data.getUint8(i + 2),
  );
}

void _expectColor(ByteData data, int x, int y, Color expected, String reason) {
  final c = _pixel(data, x, y);
  expect(c.a, 1.0, reason: '$reason: ($x,$y) saydam');
  expect(
    [(c.r * 255).round(), (c.g * 255).round(), (c.b * 255).round()],
    [
      (expected.r * 255).round(),
      (expected.g * 255).round(),
      (expected.b * 255).round(),
    ],
    reason: '$reason: ($x,$y) renk',
  );
}

void main() {
  final manifest =
      jsonDecode(
            File('../../design/assets/avatar-parts/parcalar.json')
                .readAsStringSync(),
          )!
          as Map<String, Object?>;
  final baseIds = [
    for (final a
        in (manifest['baseArts']! as List<Object?>)
            .cast<Map<String, Object?>>())
      a['id']! as String,
  ];
  final declared = <String, Map<String, Object?>>{};
  for (final a
      in (manifest['baseArts']! as List<Object?>)
          .cast<Map<String, Object?>>()) {
    declared[a['id']! as String] = {...a, 'covers': <Object?>[]};
  }
  final partLayers = <String, List<String>>{};
  for (final p
      in (manifest['parts']! as List<Object?>).cast<Map<String, Object?>>()) {
    final arts = (p['arts']! as List<Object?>).cast<Map<String, Object?>>();
    if (arts.isNotEmpty) {
      partLayers[p['id']! as String] = [
        for (final a in arts) a['id']! as String,
      ];
    }
    for (final a in arts) {
      declared[a['id']! as String] = {
        ...a,
        'covers': p['covers'] ?? <Object?>[],
      };
    }
  }

  group('üretilen parça dizini', () {
    test('katalog tamamlandı: bekleyen çizim yoktur', () {
      expect(generatedPartPending, isEmpty);
    });

    test('çizimler bildirimle birebir aynı küme (eksik ve fazla yok)', () {
      // (b) arts'ı dolu her parçanın ve her taban çizimin çizimi vardır.
      final expected = <String>{
        for (final a in manifest['baseArts']! as List<Object?>)
          (a! as Map<String, Object?>)['id']! as String,
        for (final ids in partLayers.values) ...ids,
      };
      expect(
        expected.difference(generatedPartArt.keys.toSet()),
        isEmpty,
        reason: 'bildirimde olup çizilmemiş',
      );
      // (c) katalogda karşılığı olmayan fazladan çizim yoktur.
      expect(
        generatedPartArt.keys.toSet().difference(expected),
        isEmpty,
        reason: 'çizilmiş ama bildirimde yok',
      );
      expect(generatedPartArt.keys.toSet(), declared.keys.toSet());
      // Sayı bildirimden gelir: yeni varyant eklemek testi değiştirmez.
      expect(generatedPartArt.length, declared.length);
      expect(generatedPartArt.length, greaterThanOrEqualTo(97));
    });

    test('arts: [] olan parçalar çizim gerektirmez ve haritada yoktur', () {
      final empty = [
        for (final p
            in (manifest['parts']! as List<Object?>)
                .cast<Map<String, Object?>>())
          if ((p['arts']! as List<Object?>).isEmpty) p['id']! as String,
      ];
      expect(empty, containsAll(['pat.yok', 'headwear.yok', 'beard.yok']));
      for (final id in empty) {
        expect(generatedPartLayers.containsKey(id), isFalse, reason: id);
        expect(generatedPartArt.containsKey(id), isFalse, reason: id);
      }
      // Çizimli parçaların hiçbiri boş çizim listesiyle gelmez.
      for (final ids in generatedPartLayers.values) {
        expect(ids, isNotEmpty);
        expect(ids, everyElement(isIn(generatedPartArt.keys)));
      }
    });

    test('her kişi türünde tam bir body ve bir head taban çizimi', () {
      expect(generatedBaseArtIds, baseIds);
      expect(generatedBaseArtIds, everyElement(isIn(generatedPartArt.keys)));
      for (final figure in AvatarCatalog.current.partsIn(AvatarSlot.figure)) {
        expect(
          [
            for (final id in generatedBaseArtIds)
              if (generatedPartArt[id]!.drawnFor(figure.id))
                generatedPartArt[id]!.layer,
          ]..sort(),
          ['body', 'head'],
          reason: figure.id,
        );
      }
    });

    test('katman, zIndex, anchor ve covers bildirimle aynı', () {
      for (final e in generatedPartArt.entries) {
        final art = e.value;
        final j = declared[e.key]!;
        expect(art.id, e.key);
        expect(art.layer, j['layer'], reason: e.key);
        expect(art.zIndex, j['zIndex'], reason: e.key);
        expect(art.zIndex, _planZ[art.layer], reason: e.key);
        expect(art.anchor, _anchors[j['anchor']], reason: e.key);
        expect(art.covers, (j['covers']! as List<Object?>).cast<String>());
        expect(art.onlyWhenCovered, j['when'] == 'covered', reason: e.key);
        expect(
          art.figures,
          ((j['figures'] as List<Object?>?) ?? const []).cast<String>(),
          reason: e.key,
        );
      }
    });

    test('yerleşimler bildirimle aynı', () {
      final declaredPlacements =
          (manifest['placements'] as Map<String, Object?>?) ?? const {};
      expect(generatedPlacements.keys.toSet(), declaredPlacements.keys.toSet());
      for (final e in declaredPlacements.entries) {
        final groups = e.value! as Map<String, Object?>;
        PartPlacement expected(String group) {
          final v = (groups[group] as List<Object?>?)?.cast<num>();
          return v == null
              ? PartPlacement.identity
              : PartPlacement(
                  v[0].toDouble(),
                  v[1].toDouble(),
                  v[2].toDouble(),
                );
        }

        expect(generatedPlacements[e.key]!.head, expected('head'));
        expect(generatedPlacements[e.key]!.body, expected('body'));
      }
    });

    test('başörtüsü tek ön katmandır ve saçı (başlık altı dahil) kapatır', () {
      for (final figure in ['kadin', 'kiz']) {
        final front = generatedPartArt['headwear.basortusu.front.$figure']!;
        expect(front.layer, 'headwear.front');
        expect(front.zIndex, 90);
        expect(
          front.covers,
          unorderedEquals(['hair.back', 'hair.front', kUnderHatCover]),
        );
      }
      expect(generatedPartArt['headwear.takke.front']!.covers, ['hair.front']);
      expect(generatedPartArt['hair.kisa.front']!.layer, 'hair.front');
    });

    test('parça → çizim eşlemesi bildirimle aynı', () {
      expect(generatedPartLayers, partLayers);
      expect(generatedBaseArtIds, baseIds);
      for (final ids in generatedPartLayers.values) {
        final z = [for (final id in ids) declared[id]!['zIndex']! as int];
        expect(z, [...z]..sort());
      }
    });

    test('çizimli parçalar katalogda vardır', () {
      final catalog = AvatarCatalog.current;
      for (final id in generatedPartLayers.keys) {
        expect(catalog.contains(id), isTrue, reason: id);
      }
    });
  });

  group('çizim', () {
    for (final e in generatedPartArt.entries) {
      test('${e.key} boş olmayan piksel çizer', () async {
        final data = await _render(e.value);
        var painted = 0;
        for (var i = 3; i < data.lengthInBytes; i += 4) {
          if (data.getUint8(i) > 0) painted++;
        }
        expect(painted, greaterThan(100), reason: e.key);
      });
    }

    // Gövde, kıyafet, başörtüsü eteği, el aksesuarı ve zemin kutunun altına
    // ya da yanlarına bilerek taşar (SVG viewBox kırpar); baştaki öğeler,
    // sakal, yüz ve amblem katmanları hiçbir yönden taşmaz.
    const bleeding = <String>{
      'background',
      'body',
      'outfit',
      'outfit.back',
      'accessory.neck',
      'accessory.hand',
      'headwear.front',
    };

    /// [draw] çizimini 100 piksel paylı tuvale yapar; 280×280 dışında boyanan
    /// piksel sayısını döndürür.
    Future<int> outside(void Function(Canvas) draw) async {
      final recorder = ui.PictureRecorder();
      draw(Canvas(recorder)..translate(100, 100));
      final image = await recorder.endRecording().toImage(480, 480);
      final data = (await image.toByteData())!;
      var count = 0;
      for (var y = 0; y < 480; y++) {
        for (var x = 0; x < 480; x++) {
          final inside = x >= 100 && x < 380 && y >= 100 && y < 380;
          if (!inside && data.getUint8((y * 480 + x) * 4 + 3) > 0) count++;
        }
      }
      return count;
    }

    test('baş, yüz, saç ve amblem çizimleri kutunun dışına taşmaz', () async {
      for (final e in generatedPartArt.entries) {
        if (bleeding.contains(e.value.layer)) continue;
        expect(
          await outside((canvas) => e.value.paint(canvas, _test)),
          0,
          reason: e.key,
        );
      }
    });

    test('birleşik boyayıcı hiçbir çizimi 280×280 dışına çıkarmaz', () async {
      final cover = PartArt(
        id: 'test.cover',
        layer: 'headwear.front',
        zIndex: 90,
        anchor: PartAnchor.canvas,
        covers: const ['hair.front'],
        paint: (canvas, colors) {},
      );
      final catalog = AvatarCatalog.current;
      for (final e in generatedPartArt.entries) {
        final art = e.value;
        final figure = art.figures.isEmpty ? 'figure.kiz' : art.figures.first;
        String d(AvatarSlot s) => catalog.defaultFor(s, figureId: figure);
        final plan = ComposedAvatarPlan.resolve(
          CharacterSpec(
            figureId: figure,
            hairColorId: d(AvatarSlot.hairColor),
            skinToneId: d(AvatarSlot.skinTone),
            hairId: d(AvatarSlot.hair),
            headwearId: d(AvatarSlot.headwear),
            facialHairId: d(AvatarSlot.facialHair),
            faceId: d(AvatarSlot.face),
            outfitId: d(AvatarSlot.outfit),
            paletteId: d(AvatarSlot.palette),
            backgroundId: d(AvatarSlot.background),
          ),
          artSet: AvatarArtSet(
            arts: {art.id: art, cover.id: cover},
            partArtIds: const {},
            baseArtIds: [art.id, if (art.onlyWhenCovered) cover.id],
            placements: generatedPlacements,
          ),
        );
        expect(plan.layers, contains(art), reason: e.key);
        expect(
          await outside(
            (canvas) =>
                ComposedAvatarPainter(plan).paint(canvas, const Size(280, 280)),
          ),
          0,
          reason: e.key,
        );
      }
    });

    test('yer tutucu renk yuvaya çevrilir', () async {
      Future<void> at(String id, int x, int y, AvatarColorSlot slot) async {
        final data = await _render(generatedPartArt[id]!);
        _expectColor(data, x, y, _test.of(slot), id);
      }

      const skin = AvatarColorSlot.skin;
      const primary = AvatarColorSlot.primary;
      const secondary = AvatarColorSlot.secondary;
      const accent = AvatarColorSlot.accent;
      await at('head.erkek', 143, 111, skin);
      await at('body.erkek', 136, 207, skin);
      await at('face.gulumseyen.erkek', 162, 115, AvatarColorSlot.detail);
      await at('hair.kisa.front', 131, 60, AvatarColorSlot.hair);
      await at('outfit.tisort.erkek', 155, 250, primary);
      await at('outfit.gomlek.erkek', 145, 220, secondary);
      await at('headwear.basortusu.front.kadin', 123, 183, primary);
      await at('headwear.takke_islemeli.front', 134, 54, secondary);
      await at('acc.kitap', 166, 252, accent);
      await at('acc.kitap', 135, 266, skin);
      await at('acc.firca', 196, 184, accent);
      await at('acc.fidan', 117, 269, skin);
      await at('bg.pastel', 122, 252, AvatarColorSlot.backdropAlt);
      await at('bg.dag', 176, 7, AvatarColorSlot.backdrop);
      await at('frame.daire', 171, 139, primary);
      await at('motif.hilal', 107, 173, accent);
    });

    test(
      'saydamlıklı yer tutucu (desen) yuva rengini yarı saydam taşır',
      () async {
        final data = await _render(generatedPartArt['pat.cini']!);
        final c = _pixel(data, 105, 140);
        expect(c.a, closeTo(0.3, 0.02));
        // toByteData önceden çarpılmış alfa verir; yuva rengine geri çevir.
        int channel(double premultiplied) =>
            (premultiplied / c.a * 255).round();
        expect(channel(c.r), closeTo((_test.secondary.r * 255).round(), 3));
        expect(channel(c.g), closeTo((_test.secondary.g * 255).round(), 3));
        expect(channel(c.b), closeTo((_test.secondary.b * 255).round(), 3));
      },
    );

    test('renkler değişince çizim değişir (sabit renk gömülü değil)', () async {
      const other = AvatarColors(
        skin: Color(0xFF111111),
        primary: Color(0xFF222222),
        secondary: Color(0xFF333333),
        accent: Color(0xFF444444),
        hair: Color(0xFF555555),
        detail: Color(0xFF666666),
        backdrop: Color(0xFF777777),
        backdropAlt: Color(0xFF888888),
        eyeWhite: Color(0xFF999999),
      );
      Future<ByteData> paint(AvatarColors colors) async {
        final recorder = ui.PictureRecorder();
        generatedPartArt['outfit.tisort.erkek']!.paint(
          Canvas(recorder),
          colors,
        );
        final image = await recorder.endRecording().toImage(280, 280);
        return (await image.toByteData())!;
      }

      final a = await paint(_test);
      final b = await paint(other);
      expect(a.buffer.asUint8List(), isNot(b.buffer.asUint8List()));
      _expectColor(b, 155, 250, other.primary, 'outfit.tisort.erkek');
    });
  });
}
