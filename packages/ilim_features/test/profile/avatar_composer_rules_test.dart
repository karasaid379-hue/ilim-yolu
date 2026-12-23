/// Oluşturucu denetleyicisinin kuralları (ekran olmadan).
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_features/ilim_features.dart';

({ComposerState Function() state, AvatarComposer composer}) _composer(
  ComposerArgs args,
) {
  final container = ProviderContainer();
  addTearDown(container.dispose);
  final provider = avatarComposerProvider(args);
  container.listen(provider, (_, _) {});
  return (
    state: () => container.read(provider),
    composer: container.read(provider.notifier),
  );
}

CharacterSpec _starter(String figure) => avatarStarterCharacter(figure);

/// [change] ile bazı parçaları değiştirilmiş güncel katalog.
AvatarCatalog _catalog({
  Map<String, AvatarPart Function(AvatarPart)> change = const {},
  int version = 1,
}) => AvatarCatalog(
  version: version,
  parts: [
    for (final part in AvatarCatalog.current.parts)
      change[part.id]?.call(part) ?? part,
  ],
  defaults: {
    for (final slot in AvatarSlot.values)
      slot: AvatarCatalog.current.defaultFor(slot),
  },
  defaultsByFigure: AvatarCatalog.current.defaultsByFigure,
);

AvatarPart Function(AvatarPart) _retired([String? replacement]) =>
    (part) => AvatarPart(
      part.id,
      part.slot,
      part.layerGroup,
      retired: true,
      replacementId: replacement,
      figures: part.figures,
      incompatibleWith: part.incompatibleWith,
    );

void main() {
  group('geri al öteki sekmeyi değiştirmez', () {
    test('karakterde değişiklik, Amblem, geri al', () {
      final c = _composer(ComposerArgs(start: _starter('figure.kiz')));
      c.composer.choose(AvatarSlot.palette, 'pal.gri');
      c.composer.setKind(AvatarKind.emblem);
      expect(c.state().undo, isNull);
      c.composer
        ..undo()
        ..setKind(AvatarKind.character);
      expect(c.state().character!.paletteId, 'pal.gri');
    });

    test('amblemi düzenle, Karakter, kişi seç, geri al', () {
      final c = _composer(ComposerArgs());
      c.composer
        ..setKind(AvatarKind.emblem)
        ..choose(AvatarSlot.palette, 'pal.gri')
        ..setKind(AvatarKind.character)
        ..pickFigure('figure.kiz')
        ..confirmFigure();
      expect(c.state().undo, isNull);
      c.composer.undo();
      expect(c.state().emblem.paletteId, 'pal.gri');
    });

    test('kişi seçilmeden önceki amblem adımı ilk seçimde silinir', () {
      // setKind'den bağımsız: ilk kişi onayı da adımı temizler.
      final c = _composer(ComposerArgs(start: avatarStarterEmblem()));
      c.composer
        ..choose(AvatarSlot.palette, 'pal.gri')
        ..setKind(AvatarKind.character)
        ..pickFigure('figure.erkek')
        ..confirmFigure();
      expect(c.state().undo, isNull);
    });
  });

  test('sonuç, kullanılan kataloğun sürümünü taşır', () {
    final c = _composer(
      ComposerArgs(
        start: _starter('figure.kiz'),
        catalog: _catalog(version: 2),
      ),
    );
    expect(c.composer.result(), isNull);
    c.composer.choose(AvatarSlot.palette, 'pal.gri');
    expect(c.composer.result()!.catalogVersion, 2);
  });

  test('seçili değilken "kullan" değişmemiş avatarı da döndürür', () {
    final start = _starter('figure.kiz');
    final c = _composer(ComposerArgs(start: start, startSelected: false));
    expect(c.composer.isDirty, isFalse);
    expect(c.composer.result(), start);
  });

  group('kaldırılmış parça', () {
    final start = _starter('figure.kiz').copyWith(outfitId: 'outfit.kazak');

    test('Böyle kalsın: parça sonuçta korunur', () {
      final c = _composer(
        ComposerArgs(
          start: start,
          catalog: _catalog(change: {'outfit.kazak': _retired()}),
        ),
      );
      c.composer
        ..keepRetired()
        ..choose(AvatarSlot.palette, 'pal.gri');
      expect((c.composer.result()! as CharacterSpec).outfitId, 'outfit.kazak');
    });

    test('karar verilmeden de parça izinsiz değiştirilmez', () {
      final c = _composer(
        ComposerArgs(
          start: start,
          catalog: _catalog(change: {'outfit.kazak': _retired()}),
        ),
      );
      c.composer.choose(AvatarSlot.palette, 'pal.gri');
      expect((c.composer.result()! as CharacterSpec).outfitId, 'outfit.kazak');
    });

    test('Değiştir: önce replacementId', () {
      final c = _composer(
        ComposerArgs(
          start: start,
          catalog: _catalog(change: {'outfit.kazak': _retired('outfit.yelek')}),
        ),
      );
      expect(c.composer.retiredSwaps(), [
        (from: 'outfit.kazak', to: 'outfit.yelek'),
      ]);
      c.composer.replaceRetired();
      expect(c.state().character!.outfitId, 'outfit.yelek');
    });

    test('replacementId kullanılamıyorsa varsayılan önerilir', () {
      final catalog = _catalog(
        change: {
          'outfit.kazak': _retired('outfit.yelek'),
          'outfit.yelek': _retired(),
        },
      );
      final c = _composer(ComposerArgs(start: start, catalog: catalog));
      expect(c.composer.retiredSwaps().single.to, isNot('outfit.yelek'));
    });
  });

  group('tanınmayan kişi türü', () {
    final start = _starter('figure.kiz').copyWith(
      figureId: 'figure.bilinmiyor',
      outfitId: 'outfit.tulum',
      paletteId: 'pal.gri',
    );

    test('kişi adımıyla açılır; varsayılan tür yazılmaz', () {
      final c = _composer(ComposerArgs(start: start));
      expect(c.state().onFigureStep, isTrue);
      expect(c.state().character, isNull);
      expect(c.state().pickedFigure, isNull);
      expect(c.composer.isDirty, isFalse);
      expect(c.composer.result(), isNull);
    });

    test('tür seçilince öteki parçalar korunur', () {
      final c = _composer(ComposerArgs(start: start));
      c.composer
        ..pickFigure('figure.erkek')
        ..confirmFigure();
      expect(c.state().character!.figureId, 'figure.erkek');
      expect(c.state().character!.outfitId, 'outfit.tulum');
      expect(c.state().character!.paletteId, 'pal.gri');
    });
  });

  test('choose uyumsuz parçayı kendisi de engeller', () {
    final c = _composer(ComposerArgs(start: _starter('figure.erkek')));
    c.composer
      ..toggleAccessory('acc.kulaklik')
      ..choose(AvatarSlot.headwear, 'headwear.kasket');
    expect(c.state().character!.headwearId, 'headwear.yok');
  });
}
