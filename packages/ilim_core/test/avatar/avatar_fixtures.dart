import 'package:ilim_core/ilim_core.dart';

/// Test için tam karakter avatarı (turkuaz başörtülü örnek).
CharacterSpec sampleCharacter({
  String figure = 'figure.kadin',
  String hairColor = 'haircolor.koyu_kahve',
  String skin = 'skin.t4',
  String hair = 'hair.uzun',
  String headwear = 'headwear.basortusu',
  String facialHair = 'beard.yok',
  String face = 'face.gulumseyen',
  String outfit = 'outfit.kazak',
  List<String> accessories = const ['acc.kitap', 'acc.gozluk'],
  String palette = 'pal.turkuaz',
  String background = 'bg.kutuphane',
  int catalogVersion = 1,
}) => CharacterSpec(
  catalogVersion: catalogVersion,
  figureId: figure,
  hairColorId: hairColor,
  skinToneId: skin,
  hairId: hair,
  headwearId: headwear,
  facialHairId: facialHair,
  faceId: face,
  outfitId: outfit,
  accessoryIds: accessories,
  paletteId: palette,
  backgroundId: background,
);

EmblemSpec sampleEmblem({
  String motif = 'motif.kitap',
  String pattern = 'pat.cini',
  String frame = 'frame.sekizgen',
  String palette = 'pal.yesil',
  int catalogVersion = 1,
}) => EmblemSpec(
  catalogVersion: catalogVersion,
  motifId: motif,
  patternId: pattern,
  frameId: frame,
  paletteId: palette,
);

/// Sabit varsayılan yerel alanlar (kişi türü açıkça verilir).
ResolvedLocalAvatar defaultLocal([String figure = 'figure.erkek']) =>
    ResolvedLocalAvatar.defaults(AvatarCatalog.current, figureId: figure);
