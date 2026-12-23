import 'dart:io';

import 'package:ilim_core/ilim_core.dart';
import 'package:test/test.dart';

/// Plan §5.2 katalog v1 kimlikleri (anlık görüntüden bağımsız ikinci kaynak).
const Map<String, List<String>> _planV1 = {
  'bg': [
    'duz',
    'gokyuzu',
    'deniz',
    'dag',
    'bahce',
    'gece',
    'atolye',
    'kutuphane',
    'gunbatimi',
    'sehir',
    'pastel',
  ],
  'outfit': [
    'tisort',
    'kazak',
    'gomlek',
    'yelek',
    'kapusonlu',
    'ceket',
    'onluk',
    'tulum',
    'takim',
    'spor',
    'hirka',
    'polo',
    'bogazli',
    'palto',
    'hakim',
  ],
  'acc': [
    'gozluk',
    'atki',
    'kulaklik',
    'kitap',
    'firca',
    'top',
    'bilgisayar',
    'kalem',
    'fidan',
    'kamera',
    'alet',
    'mutfak',
    'gozluk_kose',
    'gunes_gozlugu',
    'gunes_gozlugu_damla',
    'gunes_gozlugu_kare',
    'gunes_gozlugu_yuvarlak',
    'gunes_gozlugu_spor',
    'cicek',
    'fincan',
  ],
  'skin': ['t1', 't2', 't3', 't4', 't5', 't6'],
  'figure': ['kiz', 'erkek_cocuk', 'kadin', 'erkek'],
  'haircolor': [
    'siyah',
    'koyu_kahve',
    'kahve',
    'kumral',
    'kizil',
    'sari',
    'kir',
  ],
  'hair': [
    'kisa',
    'kivircik',
    'dalgali',
    'uzun',
    'topuz',
    'kare',
    'orgu',
    'atkuyrugu',
    'kume',
    'afro',
    'yan_ayrik',
    'yarim_topuz',
    'kivircik_uzun',
    'dazlak',
    'percemli',
    'tarak',
    'dalgali_kisa',
  ],
  'headwear': [
    'yok',
    'basortusu',
    'takke',
    'bere',
    'basortusu_ince',
    'basortusu_sal',
    'basortusu_bagli',
    'kasket',
    'hasir',
    'bandana',
    'takke_islemeli',
  ],
  'beard': ['yok', 'kisa', 'dolgun', 'biyik', 'keci', 'kirli'],
  'face': [
    'gulumseyen',
    'nese',
    'sakin',
    'merakli',
    'utangac',
    'gozkirpan',
    'dusunceli',
    'kahkaha',
  ],
  'pal': [
    'turkuaz',
    'lacivert',
    'yesil',
    'bordo',
    'mor',
    'turuncu',
    'sari',
    'gri',
  ],
  'motif': [
    'hatem',
    'hilal',
    'kandil',
    'kitap',
    'kubbe',
    'lale',
    'agac',
    'yaprak',
    'dalga',
    'kedi',
    'kus',
    'kelebek',
  ],
  'pat': ['yok', 'cini', 'nokta', 'serit'],
  'frame': ['daire', 'sekizgen', 'kemer', 'yildiz8'],
};

AvatarPart _part(
  String id,
  AvatarSlot slot, {
  String group = 'g',
  bool retired = false,
  String? replacement,
  List<String> compat = const [],
  List<String> incompat = const [],
  bool deviceOnly = false,
}) => AvatarPart(
  id,
  slot,
  group,
  retired: retired,
  replacementId: replacement,
  compatibleWith: compat,
  incompatibleWith: incompat,
  deviceOnly: deviceOnly,
);

/// Her yuvada tek parçalı en küçük geçerli katalog.
List<AvatarPart> _minimalParts() => [
  _part('bg.a', AvatarSlot.background),
  _part('outfit.a', AvatarSlot.outfit),
  _part('acc.a', AvatarSlot.accessory),
  _part('pal.a', AvatarSlot.palette),
  _part('skin.a', AvatarSlot.skinTone, deviceOnly: true),
  _part('figure.a', AvatarSlot.figure, deviceOnly: true),
  _part('haircolor.a', AvatarSlot.hairColor, deviceOnly: true),
  _part('hair.a', AvatarSlot.hair, deviceOnly: true),
  _part('headwear.a', AvatarSlot.headwear, deviceOnly: true),
  _part('beard.a', AvatarSlot.facialHair, deviceOnly: true),
  _part('face.a', AvatarSlot.face, deviceOnly: true),
  _part('motif.a', AvatarSlot.motif),
  _part('pat.a', AvatarSlot.pattern),
  _part('frame.a', AvatarSlot.frame),
];

void main() {
  final catalog = AvatarCatalog.forVersion(1)!;

  group('katalog v1', () {
    test('sürüm sabitleri', () {
      expect(kAvatarCatalogVersion, 1);
      expect(kSupportedAvatarCatalogVersions, {1});
      expect(catalog.version, 1);
      expect(AvatarCatalog.current, same(catalog));
      expect(AvatarCatalog.forVersion(2), isNull);
      expect(AvatarCatalog.forVersion(0), isNull);
    });

    test('kimlik anlık görüntüsü (dondurma): catalog_v1_ids.txt', () {
      final snapshot = File('test/avatar/catalog_v1_ids.txt')
          .readAsLinesSync()
          .where((l) => l.isNotEmpty)
          .toList();
      expect(
        catalog.parts.map((p) => p.id).toList(),
        snapshot,
        reason:
            'Katalog v1 donduruldu: kimlik eklemek/çıkarmak/yeniden '
            'sıralamak v2 gerektirir. Üretici (B6-V1) aynı çıktıyı vermeli.',
      );
    });

    test('plan §5.2 kümesi + kişi türü ve saç rengi (133 parça)', () {
      final planIds = {
        for (final entry in _planV1.entries)
          for (final name in entry.value) '${entry.key}.$name',
      };
      expect(planIds.length, 133);
      expect(catalog.parts.map((p) => p.id).toSet(), planIds);
      expect(catalog.parts.length, 133);
    });

    test('her kimlik biçime uyar, yuva önekiyle eşleşir, tekildir', () {
      final seen = <String>{};
      for (final part in catalog.parts) {
        expect(isValidAvatarPartId(part.id), isTrue, reason: part.id);
        expect(AvatarSlot.forId(part.id), part.slot, reason: part.id);
        expect(seen.add(part.id), isTrue, reason: part.id);
        expect(part.retired, isFalse);
        expect(part.replacementId, isNull);
      }
    });

    test('cihazda kalan yuvalar deviceOnly; ötekiler değil', () {
      for (final part in catalog.parts) {
        expect(part.deviceOnly, part.slot.deviceOnly, reason: part.id);
      }
      const deviceSlots = {
        AvatarSlot.skinTone,
        AvatarSlot.figure,
        AvatarSlot.hairColor,
        AvatarSlot.hair,
        AvatarSlot.headwear,
        AvatarSlot.facialHair,
        AvatarSlot.face,
      };
      expect(AvatarSlot.values.where((s) => s.deviceOnly).toSet(), deviceSlots);
    });

    test('model taslağına açık kimlikler hassas önek taşımaz', () {
      for (final slot in AvatarSlot.values) {
        for (final id in catalog.draftIdsIn(slot)) {
          for (final prefix in [
            'figure.',
            'skin.',
            'haircolor.',
            'hair.',
            'headwear.',
            'beard.',
            'face.',
          ]) {
            expect(id.startsWith(prefix), isFalse, reason: id);
          }
        }
        if (slot.deviceOnly) expect(catalog.draftIdsIn(slot), isEmpty);
      }
    });

    test('nötr varsayılanlar katalogdadır ve kaldırılmamıştır', () {
      for (final slot in AvatarSlot.values) {
        final id = catalog.defaultFor(slot);
        final part = catalog.byId(id)!;
        expect(part.slot, slot);
        expect(part.retired, isFalse);
      }
      expect(catalog.defaultFor(AvatarSlot.headwear), 'headwear.yok');
      expect(catalog.defaultFor(AvatarSlot.facialHair), 'beard.yok');
      expect(catalog.defaultFor(AvatarSlot.pattern), 'pat.yok');
    });

    test('yuva kinds: palet iki türde, öteki yuvalar tek türde', () {
      expect(AvatarSlot.palette.kinds, {
        AvatarKind.character,
        AvatarKind.emblem,
      });
      expect(AvatarSlot.motif.kinds, {AvatarKind.emblem});
      expect(AvatarSlot.outfit.kinds, {AvatarKind.character});
      expect(catalog.byId('pal.turkuaz')!.kinds.length, 2);
    });

    test('aksesuar katman grupları: yüz, boyun, baş, el', () {
      String group(String id) => catalog.byId(id)!.layerGroup;
      for (final id in [
        'acc.gozluk',
        'acc.gozluk_kose',
        'acc.gunes_gozlugu',
        'acc.gunes_gozlugu_damla',
        'acc.gunes_gozlugu_kare',
        'acc.gunes_gozlugu_yuvarlak',
        'acc.gunes_gozlugu_spor',
      ]) {
        expect(group(id), 'accessory.face');
      }
      expect(group('acc.atki'), 'accessory.neck');
      expect(group('acc.kulaklik'), 'accessory.head');
      for (final id in [
        'acc.kitap',
        'acc.firca',
        'acc.top',
        'acc.bilgisayar',
        'acc.kalem',
        'acc.fidan',
        'acc.kamera',
        'acc.alet',
        'acc.mutfak',
        'acc.cicek',
        'acc.fincan',
      ]) {
        expect(group(id), 'accessory.hand');
      }
    });

    test('partsIn / offeredIn / contains / byId', () {
      expect(catalog.partsIn(AvatarSlot.outfit).length, 15);
      expect(catalog.offeredIn(AvatarSlot.outfit).length, 15);
      expect(catalog.contains('outfit.tisort'), isTrue);
      expect(catalog.contains('outfit.yok'), isFalse);
      expect(catalog.byId('bg.yok'), isNull);
    });
  });

  group('kimlik biçimi', () {
    test('geçerli kimlikler', () {
      for (final id in ['bg.duz', 'frame.yildiz8', 'acc.a_b', 'a.b.c']) {
        expect(isValidAvatarPartId(id), isTrue, reason: id);
      }
    });

    test('geçersiz kimlikler ve enjeksiyon kalıpları', () {
      for (final id in [
        '',
        'bg',
        'bg.',
        '.duz',
        'BG.duz',
        'bg.Duz',
        'bg duz',
        'bg.duz ',
        '../etc/passwd',
        'file:///x',
        'http://x.y',
        '<svg onload=1>',
        r'bg.\duz',
        'bg.duz/../x',
        'bg.dü',
        'bg.${'a' * 60}',
      ]) {
        expect(isValidAvatarPartId(id), isFalse, reason: id);
      }
    });

    test('kalıp eşleşmesi', () {
      expect(avatarPatternMatches('outfit.*', 'outfit.kazak'), isTrue);
      expect(avatarPatternMatches('outfit.*', 'acc.kitap'), isFalse);
      expect(avatarPatternMatches('acc.kitap', 'acc.kitap'), isTrue);
      expect(avatarPatternMatches('acc.kitap', 'acc.kalem'), isFalse);
    });

    test('AvatarSlot.forPrefix / forId', () {
      expect(AvatarSlot.forPrefix('beard'), AvatarSlot.facialHair);
      expect(AvatarSlot.forPrefix('nope'), isNull);
      expect(AvatarSlot.forId('motif.kedi'), AvatarSlot.motif);
      expect(AvatarSlot.forId('noprefix'), isNull);
      expect(AvatarSlot.forId('.x'), isNull);
    });
  });

  group('katalog kurulumu bütünlük denetimi', () {
    test('en küçük geçerli katalog kurulur; varsayılan ilk kaldırılmamış', () {
      final c = AvatarCatalog(version: 7, parts: _minimalParts());
      expect(c.version, 7);
      expect(c.defaultFor(AvatarSlot.outfit), 'outfit.a');
    });

    test('varsayılan kaldırılmış parçadan seçilmez', () {
      final parts = [
        ..._minimalParts(),
        _part('outfit.old', AvatarSlot.outfit, retired: true),
      ];
      // `outfit.a` önce gelir; sırayı çevir.
      final reordered = [parts.last, ...parts.take(parts.length - 1)];
      final c = AvatarCatalog(version: 7, parts: reordered);
      expect(c.defaultFor(AvatarSlot.outfit), 'outfit.a');
      expect(c.offeredIn(AvatarSlot.outfit).map((p) => p.id), ['outfit.a']);
      expect(c.partsIn(AvatarSlot.outfit).length, 2);
      expect(c.draftIdsIn(AvatarSlot.outfit), ['outfit.a']);
    });

    test('bozuk katalog istisna atar', () {
      void expectBad(List<AvatarPart> parts, {Map<AvatarSlot, String>? d}) {
        expect(
          () => AvatarCatalog(version: 9, parts: parts, defaults: d),
          throwsArgumentError,
        );
      }

      expectBad([..._minimalParts(), _part('bg.a', AvatarSlot.background)]);
      expectBad([..._minimalParts(), _part('Bad.id', AvatarSlot.outfit)]);
      expectBad([..._minimalParts(), _part('outfit.x', AvatarSlot.hair)]);
      expectBad([
        ..._minimalParts()..removeWhere((p) => p.slot == AvatarSlot.frame),
      ]);
      expectBad([
        ..._minimalParts()..removeWhere((p) => p.id == 'skin.a'),
        _part('skin.a', AvatarSlot.skinTone),
      ]);
      expectBad([
        ..._minimalParts(),
        _part('outfit.r', AvatarSlot.outfit, replacement: 'bg.a'),
      ]);
      expectBad([
        ..._minimalParts(),
        _part('outfit.r', AvatarSlot.outfit, replacement: 'outfit.nope'),
      ]);
      expectBad([
        ..._minimalParts(),
        _part('outfit.r', AvatarSlot.outfit, incompat: const ['kotu kalip']),
      ]);
      expectBad([
        ..._minimalParts(),
        _part('outfit.r', AvatarSlot.outfit, compat: const ['zzz.*']),
      ]);
      expectBad(_minimalParts(), d: {AvatarSlot.outfit: 'outfit.yok'});
      expectBad(_minimalParts(), d: {AvatarSlot.outfit: 'bg.a'});
      expectBad(
        [
          ..._minimalParts(),
          _part('outfit.r', AvatarSlot.outfit, retired: true),
        ],
        d: {AvatarSlot.outfit: 'outfit.r'},
      );
    });

    test('geçerli replacementId ve kalıplar kabul edilir', () {
      final c = AvatarCatalog(
        version: 9,
        parts: [
          ..._minimalParts(),
          _part('outfit.new', AvatarSlot.outfit),
          _part(
            'outfit.old',
            AvatarSlot.outfit,
            retired: true,
            replacement: 'outfit.new',
            compat: const ['acc.*'],
            incompat: const ['bg.a'],
          ),
        ],
      );
      expect(c.byId('outfit.old')!.replacementId, 'outfit.new');
    });
  });
}
