import 'package:ilim_core/ilim_core.dart';
import 'package:test/test.dart';

import 'avatar_fixtures.dart';

AvatarScoredFields _c(String outfit, List<String> acc, String bg) =>
    AvatarScoredFields.character(
      outfit: outfit,
      accessories: acc,
      background: bg,
    );

AvatarScoredFields _e(String motif, String pattern, String frame) =>
    AvatarScoredFields.emblem(motif: motif, pattern: pattern, frame: frame);

void main() {
  group('AvatarDistinctness.score (§5.4)', () {
    test('karakter: kıyafet, aksesuar kümesi, zemin +1', () {
      final base = _c('outfit.kazak', ['acc.kitap'], 'bg.bahce');
      expect(AvatarDistinctness.score(base, base), 0);
      expect(
        AvatarDistinctness.score(
          base,
          _c('outfit.tisort', ['acc.kitap'], 'bg.bahce'),
        ),
        1,
      );
      expect(
        AvatarDistinctness.score(
          base,
          _c('outfit.kazak', ['acc.top'], 'bg.bahce'),
        ),
        1,
      );
      expect(
        AvatarDistinctness.score(
          base,
          _c('outfit.kazak', ['acc.kitap'], 'bg.dag'),
        ),
        1,
      );
      expect(
        AvatarDistinctness.score(
          base,
          _c('outfit.tisort', ['acc.top'], 'bg.bahce'),
        ),
        2,
      );
      expect(
        AvatarDistinctness.score(
          base,
          _c('outfit.tisort', ['acc.top'], 'bg.dag'),
        ),
        3,
      );
    });

    test('aksesuar kümesi sırasından bağımsız; boş küme farklıdır', () {
      expect(
        AvatarDistinctness.score(
          _c('outfit.a', ['acc.gozluk', 'acc.kitap'], 'bg.a'),
          _c('outfit.a', ['acc.kitap', 'acc.gozluk'], 'bg.a'),
        ),
        0,
      );
      expect(
        AvatarDistinctness.score(
          _c('outfit.a', [], 'bg.a'),
          _c('outfit.a', ['acc.kitap'], 'bg.a'),
        ),
        1,
      );
      expect(
        AvatarDistinctness.score(
          _c('outfit.a', ['acc.kitap'], 'bg.a'),
          _c('outfit.a', ['acc.kitap', 'acc.gozluk'], 'bg.a'),
        ),
        1,
      );
    });

    test('amblem: motif, desen, çerçeve +1', () {
      final base = _e('motif.kitap', 'pat.cini', 'frame.daire');
      expect(AvatarDistinctness.score(base, base), 0);
      expect(
        AvatarDistinctness.score(
          base,
          _e('motif.kus', 'pat.cini', 'frame.daire'),
        ),
        1,
      );
      expect(
        AvatarDistinctness.score(
          base,
          _e('motif.kus', 'pat.yok', 'frame.daire'),
        ),
        2,
      );
      expect(
        AvatarDistinctness.score(
          base,
          _e('motif.kus', 'pat.yok', 'frame.kemer'),
        ),
        3,
      );
    });

    test('palet, ten, yüz ve cihazda kalan alanlar 0 puandır', () {
      final a = sampleCharacter();
      final b = sampleCharacter(
        palette: 'pal.mor',
        skin: 'skin.t1',
        hair: 'hair.kisa',
        headwear: 'headwear.takke',
        facialHair: 'beard.dolgun',
        face: 'face.nese',
      );
      expect(AvatarDistinctness.scoreSpecs(a, b), 0);
      final c = sampleEmblem();
      final d = sampleEmblem(palette: 'pal.mor');
      expect(AvatarDistinctness.scoreSpecs(c, d), 0);
    });

    test('taslak çifti', () {
      final a = CharacterDraft(
        outfitId: 'outfit.kazak',
        accessoryIds: const [],
        backgroundId: 'bg.duz',
        paletteId: 'pal.mor',
      );
      final b = CharacterDraft(
        outfitId: 'outfit.tisort',
        accessoryIds: const ['acc.top'],
        backgroundId: 'bg.duz',
        paletteId: 'pal.gri',
      );
      expect(AvatarDistinctness.scoreDrafts(a, b), 2);
    });

    test('türleri farklı iki avatar en yüksek puanı alır', () {
      expect(
        AvatarDistinctness.score(
          _c('outfit.a', [], 'bg.a'),
          _e('motif.a', 'pat.a', 'frame.a'),
        ),
        3,
      );
    });

    test('eşik 2; isDistinctFromAll ve allPairsDistinct', () {
      expect(AvatarDistinctness.kMinDistinctScore, 2);
      expect(AvatarDistinctness.kSuggestionCount, 3);
      final a = _c('outfit.kazak', [], 'bg.duz');
      final oneDiff = _c('outfit.tisort', [], 'bg.duz');
      final twoDiff = _c('outfit.tisort', ['acc.top'], 'bg.duz');
      expect(AvatarDistinctness.isDistinctFromAll(oneDiff, [a]), isFalse);
      expect(AvatarDistinctness.isDistinctFromAll(twoDiff, [a]), isTrue);
      expect(
        AvatarDistinctness.isDistinctFromAll(twoDiff, [a, oneDiff]),
        isFalse,
      );
      expect(AvatarDistinctness.isDistinctFromAll(twoDiff, const []), isTrue);
      expect(AvatarDistinctness.allPairsDistinct([a, twoDiff]), isTrue);
      expect(AvatarDistinctness.allPairsDistinct([a, oneDiff]), isFalse);
      expect(AvatarDistinctness.allPairsDistinct([a]), isTrue);
    });
  });
}
