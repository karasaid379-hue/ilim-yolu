import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:svg_kod/svg_kod.dart';
import 'package:test/test.dart';

String partSvg(String body, {String attrs = 'viewBox="0 0 280 280"'}) =>
    '<svg xmlns="http://www.w3.org/2000/svg" $attrs>$body</svg>';

const _slots = [
  ('background', 'bg', false),
  ('outfit', 'outfit', false),
  ('accessory', 'acc', false),
  ('palette', 'pal', false),
  ('skinTone', 'skin', true),
  ('hair', 'hair', true),
  ('headwear', 'headwear', true),
  ('facialHair', 'beard', true),
  ('face', 'face', true),
  ('motif', 'motif', false),
  ('pattern', 'pat', false),
  ('frame', 'frame', false),
];

Map<String, Object?> _art(String id, String layer, int z, String anchor) => {
  'id': id,
  'layer': layer,
  'zIndex': z,
  'anchor': anchor,
};

/// Her yuvada bir parçalı en küçük geçerli bildirim; [edit] ile bozulur.
String manifestJson({void Function(Map<String, Object?> m)? edit}) {
  final m = <String, Object?>{
    'schemaVersion': 1,
    'catalogVersion': 1,
    'viewBox': 280,
    'slots': [
      for (final s in _slots)
        {'name': s.$1, 'prefix': s.$2, 'deviceOnly': s.$3},
    ],
    'defaults': {
      'background': 'bg.a',
      'outfit': 'outfit.a',
      'accessory': 'acc.a',
      'palette': 'pal.a',
      'skinTone': 'skin.a',
      'hair': 'hair.a',
      'headwear': 'headwear.a',
      'facialHair': 'beard.a',
      'face': 'face.a',
      'motif': 'motif.a',
      'pattern': 'pat.a',
      'frame': 'frame.a',
    },
    'baseArts': [_art('body', 'body', 30, 'body')],
    'parts': [
      {
        'id': 'bg.a',
        'slot': 'background',
        'layerGroup': 'background',
        'arts': [_art('bg.a', 'background', 0, 'canvas')],
      },
      {
        'id': 'outfit.a',
        'slot': 'outfit',
        'layerGroup': 'outfit',
        'arts': [_art('outfit.a', 'outfit', 40, 'body')],
      },
      {
        'id': 'acc.a',
        'slot': 'accessory',
        'layerGroup': 'accessory.hand',
        'arts': [_art('acc.a', 'accessory.hand', 100, 'hand_front')],
      },
      {'id': 'pal.a', 'slot': 'palette', 'layerGroup': 'palette'},
      {'id': 'skin.a', 'slot': 'skinTone', 'layerGroup': 'head'},
      {
        'id': 'hair.a',
        'slot': 'hair',
        'layerGroup': 'hair',
        'arts': [
          _art('hair.a.back', 'hair.back', 20, 'head_top'),
          _art('hair.a.front', 'hair.front', 80, 'head_top'),
        ],
      },
      {
        'id': 'headwear.a',
        'slot': 'headwear',
        'layerGroup': 'headwear',
        'covers': ['hair.front'],
        'arts': [_art('headwear.a', 'headwear.front', 90, 'head_top')],
      },
      {'id': 'beard.a', 'slot': 'facialHair', 'layerGroup': 'facialHair'},
      {
        'id': 'face.a',
        'slot': 'face',
        'layerGroup': 'face',
        'arts': [_art('face.a', 'face', 60, 'face_center')],
      },
      {
        'id': 'motif.a',
        'slot': 'motif',
        'layerGroup': 'motif',
        'arts': [_art('motif.a', 'emblem.motif', 20, 'canvas')],
      },
      {
        'id': 'pat.a',
        'slot': 'pattern',
        'layerGroup': 'pattern',
        'arts': [_art('pat.a', 'emblem.pattern', 10, 'canvas')],
      },
      {
        'id': 'frame.a',
        'slot': 'frame',
        'layerGroup': 'frame',
        'arts': [_art('frame.a', 'emblem.frame', 0, 'canvas')],
      },
    ],
  };
  // JSON gidiş dönüşü: düzenleyicilerin tür sorunu yaşamaması için gevşek türler.
  final loose = jsonDecode(jsonEncode(m)) as Map<String, Object?>;
  edit?.call(loose);
  return jsonEncode(loose);
}

List<Map<String, Object?>> partsOf(Map<String, Object?> m) =>
    (m['parts']! as List<Object?>).cast<Map<String, Object?>>();

Map<String, Object?> part(Map<String, Object?> m, String id) =>
    partsOf(m).firstWhere((e) => e['id'] == id);

Map<String, Object?> firstArt(Map<String, Object?> m, String id) =>
    (part(m, id)['arts']! as List<Object?>).cast<Map<String, Object?>>().first;

/// En küçük bildirime iki kişi türü (`figure.x`, `figure.y`) ve `head` tabanı
/// ekler.
void addFigures(Map<String, Object?> m) {
  (m['slots']! as List<Object?>).add({
    'name': 'figure',
    'prefix': 'figure',
    'deviceOnly': true,
  });
  (m['defaults']! as Map<String, Object?>)['figure'] = 'figure.x';
  (m['baseArts']! as List<Object?>).add(
    _art('head', 'head', 50, 'face_center'),
  );
  for (final id in ['figure.x', 'figure.y']) {
    (m['parts']! as List<Object?>).add(<String, Object?>{
      'id': id,
      'slot': 'figure',
      'layerGroup': 'figure',
    });
  }
}

Map<String, Object?> _figureArt(
  String id,
  String layer,
  int z,
  String anchor,
  List<String> figures,
) => {..._art(id, layer, z, anchor), 'figures': figures};

const _simple = '<rect width="280" height="280" fill="#112233"/>';

PartsArt _partsArt({
  String id = 'outfit.a',
  String layer = 'outfit',
  int z = 40,
  String anchor = 'body',
  List<String> covers = const [],
}) => PartsArt(
  id: id,
  dir: 'outfit',
  layer: layer,
  zIndex: z,
  anchor: anchor,
  covers: covers,
);

String gen(String svg, {PartsArt? art}) => generatePartDart(
  svg: svg,
  art: art ?? _partsArt(),
  source: 'x/outfit.a.svg',
);

void expectFails(
  void Function() body,
  String fragment, [
  TypeMatcher<SvgKodException>? type,
]) {
  expect(
    body,
    throwsA(
      (type ?? isA<SvgKodException>()).having(
        (e) => e.message,
        'message',
        contains(fragment),
      ),
    ),
  );
}

void main() {
  group('yer tutucu renkler', () {
    for (final e in kAvatarColorPlaceholders.entries) {
      final hex = e.key.toRadixString(16).toUpperCase();
      test('#$hex -> AvatarColorSlot.${e.value}', () {
        final out = gen(partSvg('<rect width="9" height="9" fill="#$hex"/>'));
        expect(out, contains('colors.of(AvatarColorSlot.${e.value})'));
        expect(out, isNot(contains('Color(0xFF$hex)')));
      });
    }

    test('yer tutucu küçük harfle de çevrilir', () {
      final out = gen(partSvg('<rect width="9" height="9" fill="#ff00f2"/>'));
      expect(out, contains('colors.of(AvatarColorSlot.primary)'));
    });

    test('saydamlık yuvaya withAlpha olarak taşınır', () {
      final out = gen(
        partSvg(
          '<rect width="9" height="9" fill="#FF00F1" fill-opacity=".5"/>'
          '<path d="M0 0L9 9" stroke="#FF00F6" stroke-opacity=".25" stroke-width="2"/>',
        ),
      );
      expect(out, contains('colors.of(AvatarColorSlot.skin).withAlpha('));
      expect(out, contains('colors.of(AvatarColorSlot.detail).withAlpha('));
    });

    test('göz beyazı yer tutucusu (#FF00F9) eyeWhite yuvasına çevrilir', () {
      final out = gen(partSvg('<rect width="9" height="9" fill="#FF00F9"/>'));
      expect(out, contains('colors.of(AvatarColorSlot.eyeWhite)'));
    });

    test('gradyan duraklarındaki yer tutucu çevrilir', () {
      final out = gen(
        partSvg(
          '<defs><linearGradient id="g" x1="0" y1="0" x2="0" y2="1">'
          '<stop offset="0" stop-color="#FF00F7"/><stop offset="1" stop-color="#FFFFFF"/>'
          '</linearGradient></defs><rect width="280" height="280" fill="url(#g)"/>',
        ),
      );
      expect(out, contains('Gradient.linear('));
      expect(out, contains('colors.of(AvatarColorSlot.backdrop)'));
      expect(out, contains('Color(0xFFFFFFFF)'));
    });

    test('yer tutucu olmayan renk sabit kalır', () {
      final out = gen(partSvg(_simple));
      expect(out, contains('Color(0xFF112233)'));
      expect(out, isNot(contains('colors.of(')));
    });

    for (final bad in ['#FF00F0', '#FF00FA', '#FF00FB', '#FF00FF', '#ff00fe']) {
      test('tanımsız yer tutucu $bad üretimi durdurur', () {
        expectFails(
          () => gen(partSvg('<rect width="9" height="9" fill="$bad"/>')),
          'tanımsız yer tutucu renk',
        );
      });
    }

    test('yer tutucu benzeri olmayan komşu renk geçer', () {
      gen(partSvg('<rect width="9" height="9" fill="#FF0100"/>'));
      gen(partSvg('<rect width="9" height="9" fill="#FE00F1"/>'));
    });
  });

  group('viewBox ve güvenlik (parça modu)', () {
    test('viewBox 280 değilse hata', () {
      for (final vb in ['0 0 100 100', '0 0 280 281', '0 0 560 560']) {
        expectFails(
          () => gen(partSvg(_simple, attrs: 'viewBox="$vb"')),
          'viewBox',
        );
      }
    });

    test('viewBox yoksa hata', () {
      expectFails(
        () => gen(partSvg(_simple, attrs: 'width="280" height="280"')),
        'viewBox',
      );
    });

    test('width/height varsa 280 olmalı', () {
      expectFails(
        () => gen(
          partSvg(
            _simple,
            attrs: 'viewBox="0 0 280 280" width="100" height="100"',
          ),
        ),
        'width',
      );
    });

    test('yasaklı öğe ve öznitelik üretimi durdurur', () {
      expectFails(
        () => gen(partSvg('<script>1</script>')),
        'izin verilmeyen öğe',
        isA<SvgSecurityException>(),
      );
      expectFails(
        () => gen(partSvg('<rect width="1" height="1" onclick="x()"/>')),
        'olay özniteliği',
        isA<SvgSecurityException>(),
      );
      expectFails(
        () => gen(
          '<!DOCTYPE svg><svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 280 280"/>',
        ),
        'DOCTYPE',
        isA<SvgSecurityException>(),
      );
    });

    test('metadata parça modunda yasak', () {
      expectFails(
        () => gen(partSvg('<metadata/>$_simple')),
        'metadata',
        isA<SvgSecurityException>(),
      );
    });
  });

  group('çıktı', () {
    test('iki koşu bayt bayt aynı (deterministik)', () {
      final svg = partSvg(
        '<g opacity=".5"><path d="M10 10L100 10L50 90Z" fill="#FF00F2" stroke="#FF00F6" stroke-width="3"/></g>',
      );
      expect(gen(svg), gen(svg));
      PartsOutput once() => generateParts(
        manifest: PartsManifest.parse(manifestJson()),
        readSvg: (_) => partSvg(_simple),
        sourcePrefix: 's/',
      );
      final a = once();
      final b = once();
      expect(a.uiFiles, b.uiFiles);
      expect(a.catalogFile, b.catalogFile);
    });

    test('PartArt üst verisi taşınır', () {
      final out = gen(
        partSvg(_simple),
        art: _partsArt(
          id: 'headwear.a.front',
          layer: 'headwear.front',
          z: 90,
          anchor: 'head_top',
          covers: ['hair.back', 'hair.front'],
        ),
      );
      expect(out, startsWith(generatedHeader));
      expect(out, contains("id: 'headwear.a.front'"));
      expect(out, contains("layer: 'headwear.front'"));
      expect(out, contains('zIndex: 90'));
      expect(out, contains('anchor: PartAnchor.headTop'));
      expect(out, contains("covers: <String>['hair.back', 'hair.front']"));
      expect(
        out,
        contains(
          'void _paintheadwearAFront(Canvas canvas, AvatarColors colors)',
        ),
      );
      expect(out, contains('// dart format off'));
    });

    test('figür üretimi yer tutucu renk kullanmaz (varsayılan renk)', () {
      final out = generateDart(
        svg: '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 10 10"><rect width="10" height="10" fill="#ff0000"/></svg>',
        name: 'k',
        source: 'k.svg',
      );
      expect(out, contains('Color(0xFFFF0000)'));
      expect(out, isNot(contains('AvatarColors')));
    });
  });

  group('parcalar.json doğrulaması', () {
    void bad(void Function(Map<String, Object?> m) edit, String fragment) {
      expectFails(
        () => PartsManifest.parse(manifestJson(edit: edit)),
        fragment,
      );
    }

    test('geçerli en küçük bildirim kabul edilir', () {
      final m = PartsManifest.parse(manifestJson());
      expect(m.parts, hasLength(12));
      expect(m.allArts.map((a) => a.id), contains('hair.a.back'));
      expect(m.baseArts.single.path, 'base/body.svg');
      expect(
        m.parts.firstWhere((x) => x.id == 'bg.a').arts.single.path,
        'bg/bg.a.svg',
      );
    });

    test('bozuk JSON', () {
      expectFails(() => PartsManifest.parse('{'), 'JSON ayrıştırılamadı');
      expectFails(() => PartsManifest.parse('[]'), 'kök bir nesne');
    });

    test('zIndex katman tablosuyla uyuşmalı', () {
      bad((m) => firstArt(m, 'outfit.a')['zIndex'] = 41, 'zIndex');
    });

    test('katman yuvada kullanılabilir olmalı', () {
      bad(
        (m) => firstArt(m, 'outfit.a')['layer'] = 'face',
        'bu yuvada kullanılamaz',
      );
    });

    test('bilinmeyen katman ve anchor', () {
      bad((m) => firstArt(m, 'outfit.a')['layer'] = 'yok', 'bilinmeyen katman');
      bad(
        (m) => firstArt(m, 'outfit.a')['anchor'] = 'yok',
        'bilinmeyen anchor',
      );
    });

    test('ten ve palet yuvasında çizim olamaz', () {
      bad(
        (m) => part(m, 'pal.a')['arts'] = [_art('pal.a', 'outfit', 40, 'body')],
        'çizim olamaz',
      );
    });

    test('yinelenen parça ve çizim kimliği', () {
      bad((m) => partsOf(m).add(Map.of(part(m, 'bg.a'))), 'yinelenen kimlik');
      bad(
        (m) => partsOf(m).add({
          'id': 'bg.b',
          'slot': 'background',
          'layerGroup': 'background',
          'arts': [_art('bg.a', 'background', 0, 'canvas')],
        }),
        'bg.b',
      );
    });

    test('kimlik biçimi ve yuva öneki', () {
      bad((m) => part(m, 'bg.a')['id'] = 'BG.a', 'geçersiz kimlik');
      bad((m) => part(m, 'bg.a')['id'] = 'outfit.zz', 'yuvayla');
    });

    test('aksesuar katmanı layerGroup ile aynı olmalı', () {
      bad(
        (m) => part(m, 'acc.a')['layerGroup'] = 'accessory.face',
        'layerGroup',
      );
    });

    test('varsayılanlar geçerli olmalı', () {
      bad(
        (m) => (m['defaults']! as Map<String, Object?>)['outfit'] = 'bg.a',
        'geçersiz varsayılan',
      );
      bad(
        (m) => (m['defaults']! as Map<String, Object?>).remove('face'),
        'eksik',
      );
    });

    test('replacementId aynı yuvada olmalı; kalıplar geçerli olmalı', () {
      bad(
        (m) => part(m, 'outfit.a')['replacementId'] = 'bg.a',
        'replacementId',
      );
      bad(
        (m) => part(m, 'outfit.a')['compatibleWith'] = ['zzz.*'],
        'uyum kalıbı',
      );
      bad(
        (m) => part(m, 'outfit.a')['incompatibleWith'] = ['yok.yok'],
        'uyum kalıbı',
      );
    });

    test('viewBox ve sürüm', () {
      bad((m) => m['viewBox'] = 100, 'viewBox');
      bad((m) => m['schemaVersion'] = 2, 'schemaVersion');
      bad((m) => m['catalogVersion'] = 0, 'catalogVersion');
    });

    test('arts z artan sırada olmalı', () {
      bad((m) {
        final arts = part(m, 'hair.a')['arts']! as List<Object?>;
        arts.insert(0, arts.removeLast());
      }, 'z artan');
    });

    test('Dart adı çakışması', () {
      bad((m) {
        for (final id in ['acc.a_b', 'acc.a.b']) {
          partsOf(m).add({
            'id': id,
            'slot': 'accessory',
            'layerGroup': 'accessory.hand',
            'arts': [_art(id, 'accessory.hand', 100, 'hand_front')],
          });
        }
      }, 'çakışıyor');
    });
  });

  group('kişi türü (figures, placements)', () {
    PartsManifest parse([void Function(Map<String, Object?> m)? edit]) =>
        PartsManifest.parse(
          manifestJson(
            edit: (m) {
              addFigures(m);
              edit?.call(m);
            },
          ),
        );
    void bad(void Function(Map<String, Object?> m) edit, String fragment) {
      expectFails(() => parse(edit), fragment);
    }

    void setArts(
      Map<String, Object?> m,
      String partId,
      List<Map<String, Object?>> arts,
    ) => part(m, partId)['arts'] = arts;

    test('figürlü en küçük bildirim kabul edilir', () {
      expect(parse().parts, hasLength(14));
    });

    test('parça figures: cihazda kalan yuvada kabul edilir', () {
      final m = parse((m) {
        part(m, 'face.a')['figures'] = ['figure.x'];
        (m['parts']! as List<Object?>).add(<String, Object?>{
          'id': 'face.b',
          'slot': 'face',
          'layerGroup': 'face',
        });
        m['defaultsByFigure'] = {
          'figure.y': {'face': 'face.b'},
        };
      });
      expect(m.parts.firstWhere((p) => p.id == 'face.a').figures, ['figure.x']);
    });

    test('parça figures: sunucuya giden yuvalarda ve kişi türünde yasak', () {
      for (final id in [
        'outfit.a',
        'acc.a',
        'bg.a',
        'pal.a',
        'motif.a',
        'pat.a',
        'frame.a',
        'figure.x',
      ]) {
        bad(
          (m) => part(m, id)['figures'] = ['figure.x'],
          'yalnız cihazda kalan',
        );
      }
    });

    test('bilinmeyen, boş ya da yinelenen figures', () {
      bad((m) => part(m, 'face.a')['figures'] = ['figure.z'], 'bilinmeyen');
      bad((m) => part(m, 'face.a')['figures'] = <String>[], 'boş');
      bad(
        (m) => part(m, 'face.a')['figures'] = ['figure.x', 'figure.x'],
        'yinelenen',
      );
      bad(
        (m) => firstArt(m, 'outfit.a')['figures'] = ['figure.z'],
        'bilinmeyen kişi türü',
      );
    });

    test('çizim varyantı: kıyafette de olur; her türde tek çizim', () {
      final m = parse(
        (m) => setArts(m, 'outfit.a', [
          _figureArt('outfit.a', 'outfit', 40, 'body', ['figure.x']),
          _figureArt('outfit.a.y', 'outfit', 40, 'body', ['figure.y']),
        ]),
      );
      final outfit = m.parts.firstWhere((p) => p.id == 'outfit.a');
      expect(outfit.figures, isEmpty);
      expect(outfit.arts.map((a) => a.figures), [
        ['figure.x'],
        ['figure.y'],
      ]);
    });

    test('aynı türe aynı katmanda iki çizim ve çizimsiz tür reddedilir', () {
      bad(
        (m) => setArts(m, 'outfit.a', [
          _art('outfit.a', 'outfit', 40, 'body'),
          _figureArt('outfit.a.y', 'outfit', 40, 'body', ['figure.y']),
        ]),
        'iki çizim',
      );
      bad(
        (m) => setArts(m, 'outfit.a', [
          _figureArt('outfit.a', 'outfit', 40, 'body', ['figure.x']),
        ]),
        'figure.y için çizim yok',
      );
      // Parça zaten yalnız figure.x için: figure.y çizimi ölü kalır.
      bad((m) {
        part(m, 'face.a')['figures'] = ['figure.x'];
        setArts(m, 'face.a', [
          _art('face.a', 'face', 60, 'face_center'),
          _figureArt('face.a.y', 'face', 60, 'face_center', ['figure.y']),
        ]);
      }, 'hiçbir kişi türünde');
    });

    test('amblem çizimi kişi türüne göre değişemez', () {
      bad((m) => firstArt(m, 'motif.a')['figures'] = ['figure.x'], 'amblem');
    });

    test('taban: her türde tam bir body ve bir head', () {
      List<Object?> base(Map<String, Object?> m) =>
          m['baseArts']! as List<Object?>;
      parse((m) {
        base(m).removeLast();
        base(m).addAll([
          _figureArt('head', 'head', 50, 'face_center', ['figure.x']),
          _figureArt('head.y', 'head', 50, 'face_center', ['figure.y']),
        ]);
      });
      bad((m) => base(m).removeLast(), '"head"');
      bad(
        (m) =>
            base(m).add(_figureArt('body.y', 'body', 30, 'body', ['figure.y'])),
        'tam bir "body"',
      );
      bad(
        (m) => base(m).add(_art('gogus', 'body', 30, 'body')),
        'ile başlamalı',
      );
    });

    test('uzun kişi ekli çizim kimliği kabul edilir', () {
      parse(
        (m) => setArts(m, 'outfit.a', [
          _art(
            'outfit.a.uzun_bir_varyant_adi.erkek_cocuk',
            'outfit',
            40,
            'body',
          ),
        ]),
      );
    });

    test('outfit.back katmanı zIndex 25 ve yalnız kıyafet yuvasında', () {
      expect(kPartLayerZ['outfit.back'], 25);
      parse(
        (m) => setArts(m, 'outfit.a', [
          _art('outfit.a.back', 'outfit.back', 25, 'body'),
          _art('outfit.a', 'outfit', 40, 'body'),
        ]),
      );
      bad(
        (m) => setArts(m, 'bg.a', [_art('bg.a', 'outfit.back', 25, 'body')]),
        'bu yuvada kullanılamaz',
      );
    });

    Map<String, Object?> underHat(String id, {List<String>? figures}) => {
      ..._art(id, 'hair.front', 80, 'head_top'),
      'when': 'covered',
      'figures': ?figures,
    };
    List<Map<String, Object?>> hairArts(List<Map<String, Object?>> extra) => [
      _art('hair.a.back', 'hair.back', 20, 'head_top'),
      _art('hair.a.front', 'hair.front', 80, 'head_top'),
      ...extra,
    ];

    test('underhat: hair.front ile birlikte, when ayrı sayılır', () {
      final m = parse(
        (m) => setArts(m, 'hair.a', hairArts([underHat('hair.a.underhat')])),
      );
      final arts = m.parts.firstWhere((p) => p.id == 'hair.a').arts;
      expect(arts.map((a) => a.onlyWhenCovered), [false, false, true]);
      // Kişi ekli underhat varyantları da olur.
      parse(
        (m) => setArts(
          m,
          'hair.a',
          hairArts([
            underHat('hair.a.underhat.x', figures: ['figure.x']),
            underHat('hair.a.underhat.y', figures: ['figure.y']),
          ]),
        ),
      );
    });

    test('underhat kuralları: iki çizim, yanlış when, ad ve katman', () {
      bad(
        (m) => setArts(
          m,
          'hair.a',
          hairArts([
            underHat('hair.a.underhat'),
            underHat('hair.a.underhat.y', figures: ['figure.y']),
          ]),
        ),
        'iki çizim',
      );
      bad(
        (m) => setArts(
          m,
          'hair.a',
          hairArts([
            {...underHat('hair.a.underhat'), 'when': 'hep'},
          ]),
        ),
        '"when" yalnız',
      );
      bad(
        (m) => setArts(m, 'hair.a', hairArts([underHat('hair.a.sapka')])),
        '.underhat',
      );
      bad(
        (m) => setArts(
          m,
          'hair.a',
          hairArts([_art('hair.a.underhat', 'hair.front', 80, 'head_top')]),
        ),
        '.underhat',
      );
      bad(
        (m) => setArts(m, 'outfit.a', [
          _art('outfit.a', 'outfit', 40, 'body'),
          {
            ..._art('outfit.a.underhat', 'outfit', 40, 'body'),
            'when': 'covered',
          },
        ]),
        'katmanında',
      );
      // Yalnız başlık altı çizimi olan parça başlıksızken boş kalır.
      bad(
        (m) => setArts(m, 'hair.a', [underHat('hair.a.underhat')]),
        'için çizim yok',
      );
    });

    test('covers "hair.underhat" kabul edilir ve üretilen koda taşınır', () {
      final manifest = parse((m) {
        part(m, 'headwear.a')['covers'] = ['hair.front', 'hair.underhat'];
        setArts(m, 'hair.a', hairArts([underHat('hair.a.underhat')]));
      });
      final out = generateParts(
        manifest: manifest,
        readSvg: (_) => partSvg(_simple),
        sourcePrefix: 's/',
      );
      expect(
        out.uiFiles['headwear_a.g.dart'],
        contains("covers: <String>['hair.front', 'hair.underhat'],"),
      );
      expect(
        out.uiFiles['hair_a_underhat.g.dart'],
        contains('onlyWhenCovered: true,'),
      );
      expect(
        out.uiFiles['hair_a_front.g.dart'],
        isNot(contains('onlyWhenCovered')),
      );
      bad(
        (m) => part(m, 'headwear.a')['covers'] = ['hair.ustu'],
        'covers bilinmeyen',
      );
    });

    test('defaultsByFigure doğrulanır', () {
      Map<String, Object?> byFigure(String figure, String slot, String id) => {
        figure: {slot: id},
      };
      parse(
        (m) => m['defaultsByFigure'] = byFigure('figure.y', 'face', 'face.a'),
      );
      bad(
        (m) => m['defaultsByFigure'] = byFigure('figure.z', 'face', 'face.a'),
        'bilinmeyen kişi türü',
      );
      bad(
        (m) => m['defaultsByFigure'] = byFigure('figure.y', 'face', 'bg.a'),
        'geçersiz varsayılan',
      );
      bad(
        (m) =>
            m['defaultsByFigure'] = byFigure('figure.y', 'outfit', 'outfit.a'),
        'yalnız cihazda kalan',
      );
      // Genel varsayılan (headwear.a) figure.y'de kullanılamıyor.
      bad(
        (m) => part(m, 'headwear.a')['figures'] = ['figure.x'],
        'varsayılanı uyumsuz',
      );
    });

    test('placements ayrıştırılır ve doğrulanır', () {
      final m = parse(
        (m) => m['placements'] = {
          'figure.x': {
            'head': [0.9, 14, 20.5],
            'body': [1, 0, -3],
          },
          'figure.y': {
            'head': [1.1, -2, 0],
          },
        },
      );
      expect(m.placements['figure.x'], {
        'head': [0.9, 14.0, 20.5],
        'body': [1.0, 0.0, -3.0],
      });
      for (final (value, fragment) in [
        ({'figure.z': <String, Object?>{}}, 'bilinmeyen kişi türü'),
        (
          {
            'figure.x': {
              'el': [1, 0, 0],
            },
          },
          'bilinmeyen grup',
        ),
        (
          {
            'figure.x': {
              'head': [1, 0],
            },
          },
          'ölçek, dx, dy',
        ),
        (
          {
            'figure.x': {
              'head': [0, 0, 0],
            },
          },
          'pozitif',
        ),
      ]) {
        bad((m) => m['placements'] = value, fragment);
      }
    });

    test('üretilen kod figures, placements ve tür varsayılanlarını taşır', () {
      final manifest = parse((m) {
        part(m, 'headwear.a')['figures'] = ['figure.x'];
        (m['parts']! as List<Object?>).add(<String, Object?>{
          'id': 'headwear.b',
          'slot': 'headwear',
          'layerGroup': 'headwear',
        });
        m['defaultsByFigure'] = {
          'figure.y': {'headwear': 'headwear.b'},
        };
        m['placements'] = {
          'figure.y': {
            'body': [0.9, 14, 28],
          },
        };
        setArts(m, 'outfit.a', [
          _figureArt('outfit.a', 'outfit', 40, 'body', ['figure.x']),
          _figureArt('outfit.a.y', 'outfit', 40, 'body', ['figure.y']),
        ]);
      });
      final out = generateParts(
        manifest: manifest,
        readSvg: (_) => partSvg(_simple),
        sourcePrefix: 's/',
      );
      expect(
        out.uiFiles['outfit_a_y.g.dart'],
        contains("figures: <String>['figure.y'],"),
      );
      expect(out.uiFiles['acc_a.g.dart'], isNot(contains('figures:')));
      expect(
        out.uiFiles['index.g.dart'],
        contains(
          "'figure.y': FigurePlacement(body: PartPlacement(0.9, 14, 28)),",
        ),
      );
      expect(out.catalogFile, contains("figures: const <String>['figure.x']"));
      expect(out.catalogFile, contains("'figure.y': {"));
      expect(out.catalogFile, contains("AvatarSlot.headwear: 'headwear.b',"));
    });
  });

  group('eksik çizim', () {
    final manifest = PartsManifest.parse(manifestJson());
    String? onlyBody(String rel) =>
        rel == 'base/body.svg' ? partSvg(_simple) : null;

    test('normalde hata', () {
      expectFails(
        () => generateParts(
          manifest: manifest,
          readSvg: onlyBody,
          sourcePrefix: 's/',
        ),
        'çizim eksik',
      );
    });

    test('--allow-missing ile geçer ve "çizim bekliyor" işaretlenir', () {
      final out = generateParts(
        manifest: manifest,
        readSvg: onlyBody,
        sourcePrefix: 's/',
        allowMissing: true,
      );
      expect(out.missing, hasLength(manifest.allArts.length - 1));
      expect(out.missing, isNot(contains('body')));
      final index = out.uiFiles['index.g.dart']!;
      expect(index, contains('generatedPartPending'));
      expect(index, contains("'outfit.a'"));
      expect(out.uiFiles.keys, containsAll(['body.g.dart', 'index.g.dart']));
      expect(out.uiFiles.keys, isNot(contains('outfit_a.g.dart')));
      // Katalog çizimden bağımsız eksiksizdir.
      expect(out.catalogFile, contains("AvatarPart('outfit.a'"));
    });

    test('hiçbiri eksik değilse pending boş', () {
      final out = generateParts(
        manifest: manifest,
        readSvg: (_) => partSvg(_simple),
        sourcePrefix: 's/',
      );
      expect(out.missing, isEmpty);
      expect(
        out.uiFiles['index.g.dart'],
        contains('generatedPartPending = <String>{\n};'),
      );
    });
  });

  group('katalog üretimi', () {
    test('yuvalar, varsayılanlar, deviceOnly ve kurallar', () {
      final m = PartsManifest.parse(
        manifestJson(
          edit: (m) {
            part(m, 'outfit.a')['compatibleWith'] = ['acc.*'];
            part(m, 'outfit.a')['incompatibleWith'] = ['bg.a'];
            partsOf(m).add({
              'id': 'outfit.old',
              'slot': 'outfit',
              'layerGroup': 'outfit',
              'retired': true,
              'replacementId': 'outfit.a',
            });
          },
        ),
      );
      final out = generateCatalogDart(manifest: m, source: 'x/parcalar.json');
      expect(out, startsWith(generatedHeader));
      expect(out, contains('final AvatarCatalog catalogV1 = AvatarCatalog('));
      expect(out, contains("AvatarSlot.skinTone: 'skin.a',"));
      expect(
        out,
        contains(
          "AvatarPart('skin.a', AvatarSlot.skinTone, 'head', deviceOnly: true),",
        ),
      );
      expect(
        out,
        contains("AvatarPart('bg.a', AvatarSlot.background, 'background'),"),
      );
      expect(out, contains("compatibleWith: const <String>['acc.*']"));
      expect(out, contains("incompatibleWith: const <String>['bg.a']"));
      expect(out, contains("retired: true, replacementId: 'outfit.a'"));
      expect(out, contains('catalog_v1_ids.txt'));
    });
  });

  group('depodaki gerçek kaynaklar', () {
    final root = Directory('../..');
    final partsDir = p.join(root.path, 'design', 'assets', 'avatar-parts');
    final manifestText = File(p.join(partsDir, 'parcalar.json'))
        .readAsStringSync()
        .replaceAll('\r\n', '\n');
    final manifest = PartsManifest.parse(manifestText);

    String? read(String rel) {
      final f = File(p.join(partsDir, rel));
      return f.existsSync()
          ? f.readAsStringSync().replaceAll('\r\n', '\n')
          : null;
    }

    test('katalog kimlikleri dondurulmuş anlık görüntüyle aynı sırada', () {
      final snapshot = File(
        p.join(root.path, 'packages/ilim_core/test/avatar/catalog_v1_ids.txt'),
      ).readAsLinesSync().where((l) => l.isNotEmpty).toList();
      expect(manifest.parts.map((x) => x.id).toList(), snapshot);
      expect(snapshot, hasLength(133));
    });

    test('çizim listesi katman tablosuyla uyumlu; taban kişi türü başına', () {
      final ids = manifest.allArts.map((a) => a.id).toSet();
      const figures = ['kiz', 'erkek_cocuk', 'kadin', 'erkek'];
      expect(
        ids,
        containsAll([
          for (final f in figures) ...['body.$f', 'head.$f'],
        ]),
      );
      // Onaylı çizimlerde başörtüsü tek ön katmandır; arka katman tabloda
      // kalır.
      expect(
        ids,
        containsAll([
          'headwear.basortusu.front.kadin',
          'headwear.basortusu.front.kiz',
        ]),
      );
      for (final a in manifest.allArts) {
        expect(a.zIndex, kPartLayerZ[a.layer], reason: a.id);
      }
      expect(kPartLayerZ['headwear.back'], 10);
      expect(kPartLayerZ['headwear.front'], 90);
    });

    test('üretilen dosyalar güncel (ilim_ui parçaları ve katalog)', () {
      final out = generateParts(
        manifest: manifest,
        readSvg: read,
        sourcePrefix: 'design/assets/avatar-parts/',
        allowMissing: true,
      );
      final uiDir = p.join(
        root.path,
        'packages/ilim_ui/lib/src/avatars/parts/generated',
      );
      for (final e in out.uiFiles.entries) {
        final f = File(p.join(uiDir, e.key));
        expect(f.existsSync(), isTrue, reason: e.key);
        expect(
          f.readAsStringSync().replaceAll('\r\n', '\n'),
          e.value,
          reason: e.key,
        );
      }
      final onDisk = Directory(uiDir)
          .listSync()
          .whereType<File>()
          .map((f) => p.basename(f.path))
          .where((n) => n.endsWith('.g.dart'))
          .toSet();
      expect(onDisk, out.uiFiles.keys.toSet());
      final catalog = File(
        p.join(
          root.path,
          'packages/ilim_core/lib/src/avatar/catalog_v1.g.dart',
        ),
      );
      expect(
        catalog.readAsStringSync().replaceAll('\r\n', '\n'),
        out.catalogFile,
      );
    });

    test('bildirilmemiş SVG yok (artık dosya yok)', () {
      final declared = manifest.allArts.map((a) => a.path).toSet();
      for (final f in Directory(
        partsDir,
      ).listSync(recursive: true).whereType<File>()) {
        if (!f.path.endsWith('.svg')) continue;
        final rel = p.posix.joinAll(
          p.split(p.relative(f.path, from: partsDir)),
        );
        expect(declared, contains(rel));
      }
    });

    test('çizimler güvenlik denetiminden geçer, sınırların çok altındadır', () {
      for (final a in manifest.allArts) {
        final svg = read(a.path);
        if (svg == null) continue;
        final r = auditSvg(svg, source: a.path, profile: SvgProfile.part);
        expect(r.bytes, lessThan(16 * 1024), reason: a.id);
        expect(r.elementCount, lessThan(100), reason: a.id);
        expect(r.maxDepth, lessThanOrEqualTo(8), reason: a.id);
      }
    });
  });

  group('mevcut 16 figürün çıktısı değişmedi', () {
    final root = Directory('../..');
    final avatars =
        Directory(p.join(root.path, 'design/assets/avatars'))
            .listSync()
            .whereType<File>()
            .where((f) => f.path.endsWith('.svg'))
            .toList()
          ..sort((a, b) => a.path.compareTo(b.path));

    test('16 figür var', () => expect(avatars, hasLength(16)));

    for (final f in avatars) {
      final base = p.basenameWithoutExtension(f.path);
      test('$base.g.dart bayt bayt aynı', () {
        final expected = File(
          p.join(
            root.path,
            'packages/ilim_ui/lib/src/avatars/generated/$base.g.dart',
          ),
        ).readAsBytesSync();
        final actual = utf8.encode(
          generateDart(
            svg: f.readAsStringSync().replaceAll('\r\n', '\n'),
            name: base,
            source: 'design/assets/avatars/$base.svg',
          ),
        );
        expect(actual, expected);
      });
    }
  });

  group('CLI (parts)', () {
    late Directory tmp;
    late String inDir;
    late String outDir;
    late String catalogOut;

    setUp(() {
      tmp = Directory.systemTemp.createTempSync('svg_kod_parts');
      inDir = p.join(tmp.path, 'in');
      outDir = p.join(tmp.path, 'out');
      catalogOut = p.join(tmp.path, 'core', 'catalog_v1.g.dart');
      Directory(p.join(inDir, 'base')).createSync(recursive: true);
      File(p.join(inDir, 'parcalar.json')).writeAsStringSync(manifestJson());
    });
    tearDown(() => tmp.deleteSync(recursive: true));

    ProcessResult run(List<String> extra) => Process.runSync(
      Platform.resolvedExecutable,
      [
        'run',
        'bin/svg_kod.dart',
        '--mode',
        'parts',
        '--in',
        inDir,
        '--out',
        outDir,
        '--catalog-out',
        catalogOut,
        ...extra,
      ],
      stdoutEncoding: utf8,
      stderrEncoding: utf8,
    );

    void writeAll() {
      final m = PartsManifest.parse(manifestJson());
      for (final a in m.allArts) {
        final f = File(p.join(inDir, a.path))
          ..parent.createSync(recursive: true);
        f.writeAsStringSync(partSvg(_simple));
      }
    }

    test('eksik çizim varsayılan olarak hata; --allow-missing ile uyarı', () {
      final bad = run([]);
      expect(bad.exitCode, 1);
      expect(bad.stderr, contains('çizim eksik'));
      final ok = run(['--allow-missing']);
      expect(ok.exitCode, 0, reason: '${ok.stderr}');
      expect(ok.stderr, contains('UYARI'));
      expect(ok.stderr, contains('çizim bekliyor'));
    });

    test('yazar, --check güncel der; değişince 1 ile çıkar', () {
      writeAll();
      expect(run([]).exitCode, 0);
      expect(File(catalogOut).existsSync(), isTrue);
      expect(File(p.join(outDir, 'index.g.dart')).existsSync(), isTrue);
      expect(run(['--check']).exitCode, 0);
      File(catalogOut).writeAsStringSync('// bozuk');
      expect(run(['--check']).exitCode, 1);
      run([]);
      expect(run(['--check']).exitCode, 0);
      File(p.join(outDir, 'body.g.dart')).writeAsStringSync('// bozuk');
      expect(run(['--check']).exitCode, 1);
      run([]);
      File(p.join(outDir, 'artik.g.dart')).writeAsStringSync('// artık');
      expect(run(['--check']).exitCode, 1);
      expect(run([]).exitCode, 0);
      expect(File(p.join(outDir, 'artik.g.dart')).existsSync(), isFalse);
    });

    test('SVG değişince --check bayat der', () {
      writeAll();
      run([]);
      File(p.join(inDir, 'base', 'body.svg')).writeAsStringSync(
        partSvg('<rect width="280" height="280" fill="#FF00F1"/>'),
      );
      expect(run(['--check']).exitCode, 1);
    });

    test('bildirilmemiş SVG hata', () {
      writeAll();
      File(p.join(inDir, 'base', 'fazla.svg'))
          .writeAsStringSync(partSvg(_simple));
      final r = run([]);
      expect(r.exitCode, 1);
      expect(r.stderr, contains('bildirilmemiş'));
    });

    test('güvensiz parça üretimi durdurur', () {
      writeAll();
      File(p.join(inDir, 'base', 'body.svg'))
          .writeAsStringSync(partSvg('<script>alert(1)</script>'));
      final r = run([]);
      expect(r.exitCode, 1);
      expect(r.stderr, contains('izin verilmeyen öğe'));
    });

    test('--catalog-out olmadan çıkış kodu 64', () {
      final r = Process.runSync(Platform.resolvedExecutable, [
        'run',
        'bin/svg_kod.dart',
        '--mode',
        'parts',
        '--in',
        inDir,
        '--out',
        outDir,
      ]);
      expect(r.exitCode, 64);
    });
  });
}
