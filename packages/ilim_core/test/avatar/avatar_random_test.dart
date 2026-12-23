import 'dart:math';

import 'package:ilim_core/ilim_core.dart';
import 'package:test/test.dart';

/// "Rastgele" ve başlangıç avatarları (B6-C3).
void main() {
  final catalog = AvatarCatalog.current;
  final validator = AvatarSpecValidator(catalog);
  final figures = [for (final p in catalog.offeredIn(AvatarSlot.figure)) p.id];

  test('dört kişi türü vardır', () {
    expect(figures, [
      'figure.kiz',
      'figure.erkek_cocuk',
      'figure.kadin',
      'figure.erkek',
    ]);
  });

  for (final figure in [
    'figure.kiz',
    'figure.erkek_cocuk',
    'figure.kadin',
    'figure.erkek',
  ]) {
    test('1000 tohum geçerli ve kişi türü aynı: $figure', () {
      final accessoryCounts = <int>{};
      final headwear = <String>{};
      for (var seed = 0; seed < 1000; seed++) {
        final spec = randomCharacterSpec(Random(seed), figureId: figure);
        final result = validator.validateSpec(spec);
        expect(result.isValid, isTrue, reason: '$seed: ${result.issues}');
        expect(spec.figureId, figure);
        expect(encodeComposedForWrite(spec), isNotNull);
        accessoryCounts.add(spec.accessoryIds.length);
        headwear.add(spec.headwearId);
      }
      expect(accessoryCounts, {0, 1, 2});
      // Kişi türüne sunulan bütün başlıklar çıkabiliyor, ötekiler hiç.
      expect(headwear, {
        for (final p in catalog.partsFor(AvatarSlot.headwear, figure)) p.id,
      });
    });
  }

  test('amblem: 1000 tohum geçerli', () {
    for (var seed = 0; seed < 1000; seed++) {
      final spec = randomEmblemSpec(Random(seed));
      expect(validator.validateSpec(spec).isValid, isTrue, reason: '$seed');
    }
  });

  test('aynı tohum aynı sonucu verir', () {
    expect(
      randomCharacterSpec(Random(7), figureId: 'figure.kadin'),
      randomCharacterSpec(Random(7), figureId: 'figure.kadin'),
    );
    expect(randomEmblemSpec(Random(7)), randomEmblemSpec(Random(7)));
  });

  test('kişi türü olmayan kimlik reddedilir', () {
    expect(
      () => randomCharacterSpec(Random(1), figureId: 'hair.uzun'),
      throwsArgumentError,
    );
    expect(() => avatarStarterCharacter('hair.uzun'), throwsArgumentError);
  });

  test('başlangıç avatarları geçerli ve yazılabilir', () {
    for (final figure in figures) {
      final spec = avatarStarterCharacter(figure);
      expect(spec.figureId, figure);
      expect(validator.validateSpec(spec).isValid, isTrue, reason: figure);
    }
    expect(validator.validateSpec(avatarStarterEmblem()).isValid, isTrue);
  });

  test('uyumsuzluklar iki yönlü sorulur', () {
    final kasket = avatarStarterCharacter('figure.erkek')
        .copyWith(headwearId: 'headwear.kasket');
    expect(
      avatarBlockingPart(catalog, kasket, 'acc.kulaklik'),
      'headwear.kasket',
    );
    final kulaklik = avatarStarterCharacter('figure.erkek')
        .copyWith(accessoryIds: ['acc.kulaklik']);
    expect(
      avatarBlockingPart(catalog, kulaklik, 'headwear.hasir'),
      'acc.kulaklik',
    );
    final basortulu = avatarStarterCharacter('figure.kadin');
    expect(
      avatarBlockingPart(catalog, basortulu, 'acc.atki'),
      'headwear.basortusu',
    );
    final atkili = basortulu.copyWith(
      headwearId: 'headwear.yok',
      accessoryIds: ['acc.atki'],
    );
    expect(
      avatarBlockingPart(catalog, atkili, 'headwear.basortusu_sal'),
      'acc.atki',
    );
    expect(avatarBlockingPart(catalog, atkili, 'headwear.bere'), isNull);
  });
}
