import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_ui/ilim_ui.dart';

import '../helpers/scene.dart';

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

typedef AvatarLayout = ({
  String figure,
  String hair,
  String headwear,
  String beard,
  String face,
  String outfit,
  List<String> accessories,
  String background,
});

/// 12 karakter dizilimi: dört kişi türü; saç, başlık, sakal, yüz, kıyafet,
/// aksesuar ve zemin türle uyumlu biçimde dağıtılmıştır.
const List<AvatarLayout> kCharacterLayouts = [
  (
    figure: 'figure.erkek_cocuk',
    hair: 'hair.kisa',
    headwear: 'headwear.yok',
    beard: 'beard.yok',
    face: 'face.sakin',
    outfit: 'outfit.tisort',
    accessories: [],
    background: 'bg.duz',
  ),
  (
    figure: 'figure.erkek',
    hair: 'hair.kivircik',
    headwear: 'headwear.yok',
    beard: 'beard.kisa',
    face: 'face.gulumseyen',
    outfit: 'outfit.kazak',
    accessories: ['acc.gozluk'],
    background: 'bg.gokyuzu',
  ),
  (
    figure: 'figure.kadin',
    hair: 'hair.dalgali',
    headwear: 'headwear.yok',
    beard: 'beard.yok',
    face: 'face.nese',
    outfit: 'outfit.gomlek',
    accessories: ['acc.atki', 'acc.kitap'],
    background: 'bg.deniz',
  ),
  (
    figure: 'figure.kiz',
    hair: 'hair.uzun',
    headwear: 'headwear.yok',
    beard: 'beard.yok',
    face: 'face.merakli',
    outfit: 'outfit.yelek',
    accessories: ['acc.kulaklik'],
    background: 'bg.dag',
  ),
  (
    figure: 'figure.kadin',
    hair: 'hair.topuz',
    headwear: 'headwear.yok',
    beard: 'beard.yok',
    face: 'face.sakin',
    outfit: 'outfit.kapusonlu',
    accessories: ['acc.firca'],
    background: 'bg.bahce',
  ),
  (
    figure: 'figure.kadin',
    hair: 'hair.kare',
    headwear: 'headwear.basortusu',
    beard: 'beard.yok',
    face: 'face.gulumseyen',
    outfit: 'outfit.ceket',
    accessories: ['acc.gozluk'],
    background: 'bg.gece',
  ),
  (
    figure: 'figure.kiz',
    hair: 'hair.uzun',
    headwear: 'headwear.basortusu',
    beard: 'beard.yok',
    face: 'face.sakin',
    outfit: 'outfit.onluk',
    accessories: ['acc.kalem'],
    background: 'bg.atolye',
  ),
  (
    figure: 'figure.erkek',
    hair: 'hair.kisa',
    headwear: 'headwear.takke',
    beard: 'beard.dolgun',
    face: 'face.sakin',
    outfit: 'outfit.tulum',
    accessories: ['acc.kitap'],
    background: 'bg.kutuphane',
  ),
  (
    figure: 'figure.erkek',
    hair: 'hair.yan_ayrik',
    headwear: 'headwear.takke',
    beard: 'beard.kisa',
    face: 'face.nese',
    outfit: 'outfit.takim',
    accessories: ['acc.bilgisayar'],
    background: 'bg.duz',
  ),
  (
    figure: 'figure.kadin',
    hair: 'hair.dalgali',
    headwear: 'headwear.bere',
    beard: 'beard.yok',
    face: 'face.merakli',
    outfit: 'outfit.spor',
    accessories: ['acc.top'],
    background: 'bg.gokyuzu',
  ),
  (
    figure: 'figure.erkek',
    hair: 'hair.kivircik',
    headwear: 'headwear.bere',
    beard: 'beard.dolgun',
    face: 'face.gulumseyen',
    outfit: 'outfit.tisort',
    accessories: ['acc.fidan', 'acc.gozluk'],
    background: 'bg.bahce',
  ),
  (
    figure: 'figure.erkek',
    hair: 'hair.kume',
    headwear: 'headwear.yok',
    beard: 'beard.kisa',
    face: 'face.sakin',
    outfit: 'outfit.kazak',
    accessories: ['acc.kamera', 'acc.atki'],
    background: 'bg.deniz',
  ),
];

const List<String> kSkins = [
  'skin.t1',
  'skin.t2',
  'skin.t3',
  'skin.t4',
  'skin.t5',
  'skin.t6',
];

const List<String> kPalettes = [
  'pal.turkuaz',
  'pal.lacivert',
  'pal.yesil',
  'pal.bordo',
  'pal.mor',
  'pal.turuncu',
  'pal.sari',
  'pal.gri',
];

CharacterSpec characterSpec(
  AvatarLayout l, {
  String skin = 'skin.t3',
  String palette = 'pal.turkuaz',
  String hairColor = 'haircolor.koyu_kahve',
}) => CharacterSpec(
  figureId: l.figure,
  hairColorId: hairColor,
  skinToneId: skin,
  hairId: l.hair,
  headwearId: l.headwear,
  facialHairId: l.beard,
  faceId: l.face,
  outfitId: l.outfit,
  accessoryIds: l.accessories,
  paletteId: palette,
  backgroundId: l.background,
);

/// 16 sayfa karesi için 12 karakter + 4 amblem.
const List<EmblemSpec> kEmblems = [
  EmblemSpec(
    motifId: 'motif.hatem',
    patternId: 'pat.yok',
    frameId: 'frame.daire',
    paletteId: 'pal.turkuaz',
  ),
  EmblemSpec(
    motifId: 'motif.hilal',
    patternId: 'pat.cini',
    frameId: 'frame.sekizgen',
    paletteId: 'pal.bordo',
  ),
  EmblemSpec(
    motifId: 'motif.kitap',
    patternId: 'pat.nokta',
    frameId: 'frame.kemer',
    paletteId: 'pal.yesil',
  ),
  EmblemSpec(
    motifId: 'motif.lale',
    patternId: 'pat.serit',
    frameId: 'frame.yildiz8',
    paletteId: 'pal.mor',
  ),
];

/// Onay sayfasındaki 20 karakter; golden tablosunda 4 amblemle birlikte 24
/// avatar olur. Alanlar: tür|saç|saç rengi|ten|yüz|kıyafet|palet|zemin|
/// başlık|sakal|aksesuar; boş alan türün varsayılanıdır.
const List<String> kSheetCharacters = [
  'kadin|uzun|kahve|t2|gulumseyen|kazak|sari|duz|||',
  'kadin|||t4|sakin|gomlek|bordo|bahce|basortusu||fidan',
  'erkek|tarak|koyu_kahve|t3|gulumseyen|gomlek|yesil|pastel||dolgun|',
  'kiz|orgu|kizil|t2|kahkaha|tulum|turkuaz|gokyuzu|||',
  'erkek_cocuk|kume|siyah|t4|nese|kapusonlu|turuncu|bahce|||top',
  'erkek|kisa|siyah|t5|sakin|hakim|lacivert|sehir|takke_islemeli|kisa|kitap',
  'kiz|||t3|gulumseyen|tisort|mor|dag|basortusu_sal||cicek',
  'erkek|dalgali_kisa|siyah|t4|gozkirpan|kapusonlu|mor|pastel||kirli|gozluk_kose',
  'kadin|||t2|gulumseyen|takim|lacivert|kutuphane|basortusu_ince||gozluk',
  'erkek_cocuk|kivircik|kahve|t5|gulumseyen|kazak|yesil|gokyuzu|||gunes_gozlugu',
  'kiz|kivircik_uzun|koyu_kahve|t6|gulumseyen|onluk|sari|pastel|||mutfak',
  'erkek_cocuk|kisa|kumral|t2|gozkirpan|spor|lacivert|deniz|kasket||',
  'kiz|atkuyrugu|siyah|t4|merakli|ceket|turuncu|gunbatimi|||kamera',
  'kadin|||t5|kahkaha|palto|yesil|duz|basortusu_bagli||',
  'erkek|kisa|kizil|t2|kahkaha|palto|gri|dag|bere|dolgun|',
  'kiz|percemli|siyah|t1|utangac|polo|bordo|gece|||',
  'erkek|afro|siyah|t6|nese|ceket|sari|sehir|||kulaklik',
  'kadin|dalgali|sari|t2|kahkaha|onluk|turkuaz|bahce|hasir||',
  'erkek_cocuk|kisa|koyu_kahve|t3|gulumseyen|hakim|yesil|pastel|takke||kalem',
  'erkek|dazlak|siyah|t5|gulumseyen|tulum|turkuaz|atolye||keci|alet',
];

CharacterSpec sheetSpec(String row) {
  final f = row.split('|');
  final figure = 'figure.${f[0]}';
  String or(String prefix, String value, AvatarSlot slot) => value.isEmpty
      ? AvatarCatalog.current.defaultFor(slot, figureId: figure)
      : '$prefix.$value';
  return CharacterSpec(
    figureId: figure,
    hairColorId: or('haircolor', f[2], AvatarSlot.hairColor),
    skinToneId: 'skin.${f[3]}',
    hairId: or('hair', f[1], AvatarSlot.hair),
    headwearId: or('headwear', f[8], AvatarSlot.headwear),
    facialHairId: or('beard', f[9], AvatarSlot.facialHair),
    faceId: 'face.${f[4]}',
    outfitId: 'outfit.${f[5]}',
    accessoryIds: [if (f[10].isNotEmpty) 'acc.${f[10]}'],
    paletteId: 'pal.${f[6]}',
    backgroundId: 'bg.${f[7]}',
  );
}

/// Plan boyayıcısıyla [size]×[size] pikselde çizer; premultiplied RGBA döner.
Future<Uint8List> renderPlan(ComposedAvatarPlan plan, {int size = 64}) async {
  final recorder = ui.PictureRecorder();
  ComposedAvatarPainter(plan)
      .paint(Canvas(recorder), Size(size.toDouble(), size.toDouble()));
  final image = await recorder.endRecording().toImage(size, size);
  final data = (await image.toByteData())!;
  return data.buffer.asUint8List();
}

int paintedPixels(Uint8List rgba) {
  var painted = 0;
  for (var i = 3; i < rgba.length; i += 4) {
    if (rgba[i] > 0) painted++;
  }
  return painted;
}

final RegExp _figureSuffix = RegExp(r'\.(kiz|erkek_cocuk|kadin|erkek)$');

/// Katman kimlikleri, kişi eki olmadan (varyant seçimi ayrıca sınanır).
List<String> layerIds(ComposedAvatarPlan plan) => [
  for (final l in plan.layers) l.id.replaceFirst(_figureSuffix, ''),
];

Finder get _painter => find.byWidgetPredicate(
  (w) => w is CustomPaint && w.painter is ComposedAvatarPainter,
);

void main() {
  test('12 dizilimin hepsi katalog doğrulamasından geçer', () {
    final validator = AvatarSpecValidator.forVersion(1)!;
    expect(kCharacterLayouts, hasLength(12));
    for (final l in kCharacterLayouts) {
      expect(
        validator.validateSpec(characterSpec(l)).isValid,
        isTrue,
        reason: '${l.hair} ${l.headwear} ${l.beard} ${l.accessories}',
      );
    }
    for (final e in kEmblems) {
      expect(validator.validateSpec(e).isValid, isTrue, reason: e.motifId);
    }
  });

  group('çizim planı ve katman sırası', () {
    test('karakter: katmanlar zIndex artan sırada ve plan §6 ile aynı', () {
      for (final l in kCharacterLayouts) {
        final plan = ComposedAvatarPlan.resolve(characterSpec(l));
        final z = [for (final a in plan.layers) a.zIndex];
        expect(z, [...z]..sort(), reason: layerIds(plan).toString());
        for (final a in plan.layers) {
          expect(a.zIndex, _planZ[a.layer], reason: a.id);
        }
        // Zemin en altta, gövde kıyafetten, kıyafet baştan önce çizilir.
        final ids = layerIds(plan);
        expect(ids.first, l.background);
        expect(ids.indexOf('body'), lessThan(ids.indexOf(l.outfit)));
        expect(ids.indexOf(l.outfit), lessThan(ids.indexOf('head')));
        expect(ids.indexOf('head'), lessThan(ids.indexOf(l.face)));
      }
    });

    test('baştan sona sıra: arka başlık, arka saç, gövde ... ön başlık', () {
      final plan = ComposedAvatarPlan.resolve(
        characterSpec((
          figure: 'figure.erkek',
          hair: 'hair.afro',
          headwear: 'headwear.takke',
          beard: 'beard.dolgun',
          face: 'face.sakin',
          outfit: 'outfit.tisort',
          accessories: ['acc.atki', 'acc.gozluk'],
          background: 'bg.duz',
        )),
      );
      // takke hair.front'u kapatır; arka saç kalır.
      expect(layerIds(plan), [
        'bg.duz',
        'hair.afro.back',
        'body',
        'outfit.tisort',
        'acc.atki',
        'head',
        'face.sakin',
        'beard.dolgun',
        'acc.gozluk',
        'hair.afro.underhat',
        'headwear.takke.front',
      ]);
    });

    test('çizimi olmayan parçalar: başlık/sakal yok, desen yok', () {
      final plan = ComposedAvatarPlan.resolve(
        characterSpec(kCharacterLayouts.first),
      );
      expect(layerIds(plan), [
        'bg.duz',
        'body',
        'outfit.tisort',
        'head',
        'face.sakin',
        'hair.kisa.front', // hair.front (80) yüzün üstünde çizilir
      ]);
      expect(plan.layers.where((l) => l.id.startsWith('headwear')), isEmpty);
      expect(plan.layers.where((l) => l.id.startsWith('beard')), isEmpty);
    });

    test('amblem: çerçeve(0), desen(10), motif(20) üç katman', () {
      final plan = ComposedAvatarPlan.resolve(kEmblems[1]);
      expect(layerIds(plan), ['frame.sekizgen', 'pat.cini', 'motif.hilal']);
      expect(
        [for (final l in plan.layers) l.layer],
        ['emblem.frame', 'emblem.pattern', 'emblem.motif'],
      );
      expect([for (final l in plan.layers) l.zIndex], [0, 10, 20]);
    });

    test('amblem: pat.yok desen katmanı çizmez', () {
      final plan = ComposedAvatarPlan.resolve(kEmblems.first);
      expect(layerIds(plan), ['frame.daire', 'motif.hatem']);
    });
  });

  group('covers: başörtüsü saçı kapatır', () {
    test('başörtüsü varken saç çizilmez, kayıt saç kimliğini saklar', () {
      for (final hair in ['hair.kare', 'hair.uzun', 'hair.kivircik']) {
        final spec = characterSpec(kCharacterLayouts[5]).copyWith(hairId: hair);
        final plan = ComposedAvatarPlan.resolve(spec);
        expect(
          plan.layers.where((l) => l.id.startsWith('hair.')),
          isEmpty,
          reason: hair,
        );
        expect(layerIds(plan), contains('headwear.basortusu.front'));
        // Saç kaydı saklanır (çizilmez ama silinmez).
        expect((plan.spec as CharacterSpec).hairId, hair);
        expect(spec.hairId, hair);
      }
    });

    test('başörtüsü: saç değişse de çizim piksel piksel aynı', () async {
      final a = ComposedAvatarPlan.resolve(
        characterSpec(kCharacterLayouts[5]).copyWith(hairId: 'hair.kare'),
      );
      final b = ComposedAvatarPlan.resolve(
        characterSpec(kCharacterLayouts[5]).copyWith(hairId: 'hair.kivircik'),
      );
      expect(await renderPlan(a), await renderPlan(b));
    });

    test('başörtüsü yokken saç çizilir ve çizimi etkiler', () async {
      final a = ComposedAvatarPlan.resolve(
        characterSpec(kCharacterLayouts[0]).copyWith(hairId: 'hair.kisa'),
      );
      final b = ComposedAvatarPlan.resolve(
        characterSpec(kCharacterLayouts[0]).copyWith(hairId: 'hair.kivircik'),
      );
      expect(layerIds(a), contains('hair.kisa.front'));
      expect(await renderPlan(a), isNot(await renderPlan(b)));
    });

    test('takke ve bere ön saçı kapatır, arka saç kalır', () {
      for (final headwear in ['headwear.takke', 'headwear.bere']) {
        final plan = ComposedAvatarPlan.resolve(
          characterSpec(kCharacterLayouts[0])
              .copyWith(hairId: 'hair.afro', headwearId: headwear),
        );
        final ids = layerIds(plan);
        expect(ids, contains('hair.afro.back'), reason: headwear);
        expect(ids, isNot(contains('hair.afro.front')), reason: headwear);
        expect(ids, contains('hair.afro.underhat'), reason: headwear);
        expect(ids, contains('$headwear.front'));
      }
    });
  });

  group('ten × palet × 12 dizilim', () {
    test('hepsi boş olmayan çizim üretir', () async {
      var count = 0;
      for (final skin in kSkins) {
        for (final palette in kPalettes) {
          for (final l in kCharacterLayouts) {
            final plan = ComposedAvatarPlan.resolve(
              characterSpec(l, skin: skin, palette: palette),
            );
            final pixels = paintedPixels(await renderPlan(plan, size: 56));
            // Zemin tuvali doldurur; boş çizim ya da yalnız kenar değildir.
            expect(
              pixels,
              greaterThan(56 * 56 ~/ 2),
              reason: '$skin $palette ${l.hair}/${l.headwear}',
            );
            count++;
          }
        }
      }
      expect(count, 6 * 8 * 12);
    });

    test(
      'ten ve palet çizimi değiştirir (renkler spec\'ten çözülür)',
      () async {
        final l = kCharacterLayouts[1];
        final a = await renderPlan(
          ComposedAvatarPlan.resolve(characterSpec(l)),
        );
        final otherSkin = await renderPlan(
          ComposedAvatarPlan.resolve(characterSpec(l, skin: 'skin.t6')),
        );
        final otherPalette = await renderPlan(
          ComposedAvatarPlan.resolve(characterSpec(l, palette: 'pal.bordo')),
        );
        expect(otherSkin, isNot(a));
        expect(otherPalette, isNot(a));
      },
    );

    test('renkler tokenlardan çözülür: ten, palet ve zemin', () {
      final plan = ComposedAvatarPlan.resolve(
        characterSpec(
          kCharacterLayouts[7],
          skin: 'skin.t5',
          palette: 'pal.mor',
        ),
      );
      final skin = IyAvatarColors.skins['skin.t5']!;
      final palette = IyAvatarColors.palettes['pal.mor']!;
      expect(plan.colors.skin, skin.base);
      expect(plan.colors.detail, skin.detail);
      expect(plan.colors.primary, palette.primary);
      expect(plan.colors.secondary, palette.secondary);
      expect(plan.colors.accent, palette.accent);
      expect(plan.colors.backdrop, palette.backdrop);
      expect(plan.colors.backdropAlt, palette.backdropAlt);
      expect(
        plan.colors.hair,
        IyAvatarColors.hairColors['haircolor.koyu_kahve'],
      );
      expect(plan.colors.eyeWhite, IyAvatarColors.eyeWhite);
    });

    test('saç rengi belirtimden çözülür ve çizimi değiştirir', () async {
      final renders = <String>{};
      for (final color in IyAvatarColors.hairColors.keys) {
        final plan = ComposedAvatarPlan.resolve(
          characterSpec(kCharacterLayouts[0], hairColor: color),
        );
        expect(plan.colors.hair, IyAvatarColors.hairColors[color]);
        renders.add((await renderPlan(plan)).join(','));
      }
      expect(renders, hasLength(IyAvatarColors.hairColors.length));
    });

    test('amblemler 4 palette boş olmayan çizim üretir', () async {
      for (final e in kEmblems) {
        for (final palette in kPalettes) {
          final plan = ComposedAvatarPlan.resolve(
            e.copyWith(paletteId: palette),
          );
          expect(
            paintedPixels(await renderPlan(plan, size: 56)),
            greaterThan(56 * 56 ~/ 4),
            reason: '${e.motifId} $palette',
          );
        }
      }
    });
  });

  group('bilinmeyen ve kaldırılmış kimlikler', () {
    test('bilinmeyen kimlik varsayılanla çizilir, istisna fırlatmaz', () async {
      final spec = CharacterSpec(
        figureId: 'figure.erkek',
        hairColorId: 'haircolor.mavi',
        skinToneId: 'skin.t99',
        hairId: 'hair.bilinmeyen',
        headwearId: 'headwear.gelecek',
        facialHairId: 'beard.x',
        faceId: 'face.y',
        outfitId: 'outfit.z',
        accessoryIds: const ['acc.yok_boyle', 'acc.kitap'],
        paletteId: 'pal.zzz',
        backgroundId: 'bg.uydurma',
        catalogVersion: 7,
      );
      final plan = ComposedAvatarPlan.resolve(spec);
      final resolved = plan.spec as CharacterSpec;
      final catalog = AvatarCatalog.current;
      expect(resolved.figureId, 'figure.erkek');
      expect(
        resolved.hairColorId,
        catalog.defaultFor(AvatarSlot.hairColor, figureId: 'figure.erkek'),
      );
      expect(
        resolved.hairId,
        catalog.defaultFor(AvatarSlot.hair, figureId: 'figure.erkek'),
      );
      expect(resolved.headwearId, catalog.defaultFor(AvatarSlot.headwear));
      expect(resolved.outfitId, catalog.defaultFor(AvatarSlot.outfit));
      expect(resolved.accessoryIds, ['acc.kitap']);
      expect(
        plan.colors,
        IyAvatarColors.resolve(
          skinId: catalog.defaultFor(AvatarSlot.skinTone),
          paletteId: catalog.defaultFor(AvatarSlot.palette),
        ),
      );
      expect(layerIds(plan), contains('hair.kisa.front'));
      expect(paintedPixels(await renderPlan(plan)), greaterThan(0));
      // Çözme yalnız gösterimdedir: kaynak belirtim değişmez.
      expect(spec.hairId, 'hair.bilinmeyen');
      expect(spec.skinToneId, 'skin.t99');
      expect(spec.accessoryIds, ['acc.kitap', 'acc.yok_boyle']);
    });

    test('bilinmeyen amblem kimlikleri varsayılanla çizilir', () async {
      const spec = EmblemSpec(
        motifId: 'motif.gelecek',
        patternId: 'pat.gelecek',
        frameId: 'frame.gelecek',
        paletteId: 'pal.gelecek',
      );
      final plan = ComposedAvatarPlan.resolve(spec);
      expect(layerIds(plan), ['frame.daire', 'motif.hatem']);
      expect(paintedPixels(await renderPlan(plan)), greaterThan(0));
    });

    testWidgets('bilinmeyen kimlikli belirtim widget olarak çizilir', (
      tester,
    ) async {
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: IyComposedAvatar(
            size: 80,
            spec: CharacterSpec(
              figureId: 'figure.gelecek',
              hairColorId: 'haircolor.mavi',
              skinToneId: 'skin.t99',
              hairId: 'hair.bilinmeyen',
              headwearId: 'x.y',
              facialHairId: 'beard.x',
              faceId: 'face.y',
              outfitId: 'outfit.z',
              paletteId: 'pal.zzz',
              backgroundId: 'bg.uydurma',
              catalogVersion: 99,
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(_painter, findsOneWidget);
    });

    test(
      'kaldırılmış (retired) parça aynen çizilir, yerine geçen çizilmez',
      () {
        final current = AvatarCatalog.current;
        final catalog = AvatarCatalog(
          version: 1,
          parts: [
            for (final p in current.parts)
              if (p.id == 'outfit.kazak')
                AvatarPart(
                  p.id,
                  p.slot,
                  p.layerGroup,
                  retired: true,
                  replacementId: 'outfit.tisort',
                )
              else
                p,
          ],
          defaults: {
            for (final s in AvatarSlot.values) s: current.defaultFor(s),
          },
          defaultsByFigure: current.defaultsByFigure,
        );
        expect(catalog.byId('outfit.kazak')!.retired, isTrue);
        final spec = characterSpec(kCharacterLayouts[1]);
        expect(spec.outfitId, 'outfit.kazak');
        final plan = ComposedAvatarPlan.resolve(spec, catalog: catalog);
        expect((plan.spec as CharacterSpec).outfitId, 'outfit.kazak');
        expect(layerIds(plan), contains('outfit.kazak'));
        expect(layerIds(plan), isNot(contains('outfit.tisort')));
      },
    );
  });

  group('kişi türü: çizim varyantı ve yerleşim (sahte çizimlerle)', () {
    const red = Color(0xFFFF0000);
    PartArt fake(
      String id, {
      String layer = 'outfit',
      int z = 40,
      PartAnchor anchor = PartAnchor.body,
      List<String> figures = const [],
      Rect rect = const Rect.fromLTWH(100, 100, 40, 40),
    }) => PartArt(
      id: id,
      layer: layer,
      zIndex: z,
      anchor: anchor,
      covers: const [],
      figures: figures,
      paint: (canvas, colors) => canvas.drawRect(rect, Paint()..color = red),
    );

    AvatarArtSet artSet(
      List<PartArt> arts, {
      Map<String, List<String>> parts = const {},
      List<String> base = const [],
      Map<String, FigurePlacement> placements = const {},
    }) => AvatarArtSet(
      arts: {for (final a in arts) a.id: a},
      partArtIds: parts,
      baseArtIds: base,
      placements: placements,
    );

    CharacterSpec spec(String figure) => characterSpec(kCharacterLayouts[0])
        .copyWith(
          figureId: figure,
          hairId: 'hair.kivircik',
          headwearId: 'headwear.yok',
          accessoryIds: const [],
        );

    final variants = artSet(
      [
        fake(
          'outfit.tisort',
          figures: ['figure.erkek', 'figure.erkek_cocuk', 'figure.kiz'],
        ),
        fake('outfit.tisort.kadin', figures: ['figure.kadin']),
        fake(
          'body',
          layer: 'body',
          z: 30,
          figures: ['figure.kadin', 'figure.erkek', 'figure.erkek_cocuk'],
        ),
        fake('body.kiz', layer: 'body', z: 30, figures: ['figure.kiz']),
      ],
      parts: {
        'outfit.tisort': ['outfit.tisort', 'outfit.tisort.kadin'],
      },
      base: ['body', 'body.kiz'],
    );

    test('plan kişi türünün çizimini seçer', () {
      List<String> ids(String figure) => [
        for (final a in ComposedAvatarPlan.resolve(
          spec(figure),
          artSet: variants,
        ).layers)
          a.id,
      ];
      expect(ids('figure.kadin'), ['body', 'outfit.tisort.kadin']);
      expect(ids('figure.erkek'), ['body', 'outfit.tisort']);
      expect(ids('figure.erkek_cocuk'), ['body', 'outfit.tisort']);
      expect(ids('figure.kiz'), ['body.kiz', 'outfit.tisort']);
    });

    const placements = {
      'figure.kiz': FigurePlacement(
        head: PartPlacement(0.5, 10, 20),
        body: PartPlacement(1, 0, 60),
      ),
    };

    test('yerleşim çapaya göre; tek türe özgü ve canvas taşınmaz', () {
      final plan = ComposedAvatarPlan.resolve(
        spec('figure.kiz'),
        artSet: artSet(const [], placements: placements),
      );
      const head = PartPlacement(0.5, 10, 20);
      const body = PartPlacement(1, 0, 60);
      for (final (anchor, expected) in [
        (PartAnchor.headTop, head),
        (PartAnchor.faceCenter, head),
        (PartAnchor.body, body),
        (PartAnchor.neck, body),
        (PartAnchor.handFront, body),
        (PartAnchor.canvas, PartPlacement.identity),
      ]) {
        expect(
          plan.placementOf(fake('a', anchor: anchor)),
          expected,
          reason: anchor.name,
        );
        // Birden çok türü içeren çizim ortaktır: taşınır.
        expect(
          plan.placementOf(
            fake('a', anchor: anchor, figures: ['figure.kiz', 'figure.kadin']),
          ),
          expected,
          reason: anchor.name,
        );
        expect(
          plan.placementOf(fake('a', anchor: anchor, figures: ['figure.kiz'])),
          PartPlacement.identity,
          reason: anchor.name,
        );
      }
      // Yerleşimi olmayan türde her şey dönüşümsüzdür.
      final other = ComposedAvatarPlan.resolve(
        spec('figure.erkek'),
        artSet: artSet(const [], placements: placements),
      );
      expect(
        other.placementOf(fake('a', anchor: PartAnchor.headTop)),
        PartPlacement.identity,
      );
    });

    test('boyayıcı dönüşümü uygular: p\' = s·p + (dx, dy)', () async {
      Future<bool Function(int, int)> paintedAt(PartArt art) async {
        final plan = ComposedAvatarPlan.resolve(
          spec('figure.kiz'),
          artSet: artSet(
            [art],
            parts: {
              'outfit.tisort': [art.id],
            },
            placements: placements,
          ),
        );
        final data = await renderPlan(plan, size: 280);
        return (int x, int y) => data[(y * 280 + x) * 4 + 3] > 0;
      }

      // Baş grubu: (100..140) -> 0,5·p + (10, 20) = x 60..80, y 70..90.
      var at = await paintedAt(fake('h', anchor: PartAnchor.headTop));
      expect(at(61, 71), isTrue);
      expect(at(78, 88), isTrue);
      expect(at(58, 71), isFalse);
      expect(at(82, 88), isFalse);
      expect(at(120, 120), isFalse);

      // Gövde grubu: yalnız 60 aşağı.
      at = await paintedAt(fake('b'));
      expect(at(101, 161), isTrue);
      expect(at(138, 198), isTrue);
      expect(at(120, 120), isFalse);

      // canvas: olduğu yerde.
      at = await paintedAt(fake('c', anchor: PartAnchor.canvas));
      expect(at(101, 101), isTrue);
      expect(at(138, 138), isTrue);
      expect(at(120, 170), isFalse);
    });

    group('başlık altı saç ("when": "covered")', () {
      PartArt hat(String id, List<String> covers) => PartArt(
        id: id,
        layer: 'headwear.front',
        zIndex: 90,
        anchor: PartAnchor.headTop,
        covers: covers,
        paint: (canvas, colors) {},
      );
      PartArt hairArt(String id, {bool covered = false}) => PartArt(
        id: id,
        layer: 'hair.front',
        zIndex: 80,
        anchor: PartAnchor.headTop,
        covers: const [],
        onlyWhenCovered: covered,
        paint: (canvas, colors) {},
      );

      const visor = ['hair.front'];
      const scarf = ['hair.back', 'hair.front', kUnderHatCover];
      final set = artSet(
        [
          hairArt('hair.kivircik.front'),
          hairArt('hair.kivircik.underhat', covered: true),
          hat('headwear.bere', visor),
          hat('headwear.kasket', visor),
          hat('headwear.hasir', visor),
          hat('headwear.bandana', const []),
          hat('headwear.basortusu', scarf),
        ],
        parts: {
          'hair.kivircik': ['hair.kivircik.front', 'hair.kivircik.underhat'],
          for (final id in ['bere', 'kasket', 'hasir', 'bandana', 'basortusu'])
            'headwear.$id': ['headwear.$id'],
        },
      );

      List<String> hairIds(String headwear) => [
        for (final a in ComposedAvatarPlan.resolve(
          spec('figure.kadin').copyWith(headwearId: headwear),
          artSet: set,
        ).layers)
          if (a.id.startsWith('hair.')) a.id,
      ];

      test('bere, kasket, hasırda underhat çizilir, ön saç gizlenir', () {
        for (final id in ['bere', 'kasket', 'hasir']) {
          expect(hairIds('headwear.$id'), [
            'hair.kivircik.underhat',
          ], reason: id);
        }
      });

      test('başörtüsünde underhat asla çizilmez', () {
        expect(hairIds('headwear.basortusu'), isEmpty);
      });

      test('başlık yokken ve saçı kapatmayan başlıkta çizilmez', () {
        expect(hairIds('headwear.yok'), ['hair.kivircik.front']);
        expect(hairIds('headwear.bandana'), ['hair.kivircik.front']);
      });

      test('v1: her başörtüsü hair.underhat kapatır', () {
        final scarves = [
          for (final p in AvatarCatalog.current.partsIn(AvatarSlot.headwear))
            if (p.id.startsWith('headwear.basortusu')) p.id,
        ];
        expect(scarves, hasLength(4));
        for (final id in scarves) {
          final covers = {
            for (final art in generatedPartLayers[id]!)
              ...generatedPartArt[art]!.covers,
          };
          expect(covers, contains(kUnderHatCover), reason: id);
        }
      });
    });

    test('üretilen küme varsayılandır ve her türde taban çizer', () {
      for (final f in AvatarCatalog.current.partsIn(AvatarSlot.figure)) {
        final plan = ComposedAvatarPlan.resolve(spec(f.id));
        expect(layerIds(plan), containsAll(['body', 'head']), reason: f.id);
      }
    });
  });

  group('IyComposedAvatar', () {
    testWidgets(
      'spec değişince yeniden çizilir, aynı spec ağacı yeniden kurmaz',
      (tester) async {
        Widget host(AvatarSpec spec) => Directionality(
          textDirection: TextDirection.ltr,
          child: IyComposedAvatar(size: 64, spec: spec),
        );
        ComposedAvatarPainter painter() =>
            (tester.widget<CustomPaint>(_painter)).painter!
                as ComposedAvatarPainter;

        final a = characterSpec(kCharacterLayouts[0]);
        await tester.pumpWidget(host(a));
        final first = painter();
        expect(first.plan.spec, a);

        // Eşit ama yeni nesne: plan yeniden hesaplanmaz, yeniden çizim gerekmez.
        await tester.pumpWidget(host(characterSpec(kCharacterLayouts[0])));
        final same = painter();
        expect(identical(same.plan, first.plan), isTrue);
        expect(same.shouldRepaint(first), isFalse);

        // Farklı spec: yeni plan, yeniden çizim.
        final b = a.copyWith(skinToneId: 'skin.t1');
        await tester.pumpWidget(host(b));
        final changed = painter();
        expect(changed.plan.spec, b);
        expect(changed.plan, isNot(first.plan));
        expect(changed.shouldRepaint(first), isTrue);
      },
    );

    testWidgets('etiket yoksa gizli, varsa görüntü olarak okunur', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Column(
            children: [
              IyComposedAvatar(
                size: 40,
                spec: characterSpec(kCharacterLayouts[0]),
              ),
              IyComposedAvatar(
                size: 40,
                spec: characterSpec(kCharacterLayouts[1]),
                semanticLabel: 'Avatarım',
              ),
            ],
          ),
        ),
      );
      expect(find.bySemanticsLabel('Avatarım'), findsOneWidget);
      handle.dispose();
    });

    test('plan eşitliği belirtim eşitliğine dayanır', () {
      final a = ComposedAvatarPlan.resolve(characterSpec(kCharacterLayouts[0]));
      final b = ComposedAvatarPlan.resolve(characterSpec(kCharacterLayouts[0]));
      final c = ComposedAvatarPlan.resolve(characterSpec(kCharacterLayouts[1]));
      expect(a, b);
      expect(a.hashCode, b.hashCode);
      expect(a, isNot(c));
    });
  });

  group('IyAvatar ComposedAvatar', () {
    for (final palette in IyPalette.values) {
      testWidgets('${palette.name}: IyComposedAvatar çizer, hatem çizmez', (
        tester,
      ) async {
        await pumpIy(
          tester,
          Center(
            child: IyAvatar(
              source: ComposedAvatar(characterSpec(kCharacterLayouts[3])),
              size: 72,
            ),
          ),
          palette: palette,
        );
        expect(find.byType(IyComposedAvatar), findsOneWidget);
        expect(
          find.byWidgetPredicate(
            (w) => w is CustomPaint && w.painter is VectorArtPainter,
          ),
          findsNothing,
        );
        // Dairesel kırpma ve boyut yerleşik avatarla aynıdır.
        expect(find.byType(ClipOval), findsOneWidget);
        expect(tester.getSize(find.byType(IyAvatar)), const Size(72, 72));
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('yerleşik avatar hâlâ üretilmiş çiziciyi kullanır', (
      tester,
    ) async {
      await pumpIy(
        tester,
        const Center(
          child: IyAvatar(source: BuiltInAvatar(AvatarId.dede), size: 60),
        ),
      );
      expect(find.byType(IyComposedAvatar), findsNothing);
    });
  });

  testWidgets(
    'avatar tablosu golden (20 karakter + 4 amblem)',
    tags: ['golden'],
    (tester) async {
      tester.view.physicalSize = const Size(6 * 160.0, 4 * 160.0);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final specs = <AvatarSpec>[
        for (final row in kSheetCharacters) sheetSpec(row),
        ...kEmblems,
      ];
      expect(specs, hasLength(24));
      final validator = AvatarSpecValidator.forVersion(1)!;
      for (final spec in specs) {
        expect(validator.validateSpec(spec).issues, isEmpty, reason: '$spec');
      }
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: ColoredBox(
            color: const Color(0xFFFFFFFF),
            child: Wrap(
              children: [
                for (final spec in specs)
                  SizedBox(
                    width: 160,
                    height: 160,
                    child: Padding(
                      padding: const EdgeInsets.all(4),
                      // Uygulamada olduğu gibi (IyAvatar) daireye kırpılır.
                      child: ClipOval(child: IyComposedAvatar(spec: spec)),
                    ),
                  ),
              ],
            ),
          ),
        ),
      );
      await expectLater(
        find.byType(ColoredBox).first,
        matchesGoldenFile('goldens/composed_avatar_sheet.png'),
      );
    },
  );
}
