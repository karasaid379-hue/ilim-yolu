/// Avatar belirtimi (`AvatarSpec`) ve YZ taslağı (`AvatarDraft`) (B6-A2).
///
/// - [AvatarSpec] cihazda saklanan **tam** avatardır; kişi türü, ten, saç, saç
///   rengi, başlık, sakal ve yüz gibi cihazda kalan alanları da taşır.
/// - [AvatarDraft] sunucudan gelen, **hassas olmayan** taslaktır. Cihazda kalan
///   alanlar ve `faceId` taslakta **tanımlı değildir**; yapısal olarak
///   bulunamazlar.
library;

import '../user/theme.dart' show AvatarKind;
import 'avatar_catalog.dart';

/// Kayıt biçimi sürümü (kanonik JSON'da `schemaVersion`).
const int kAvatarSchemaVersion = 1;

/// Dizi alanlarını kanonik biçime getirir: tekil ve sözlük sıralı.
List<String> _canonicalIds(Iterable<String> ids) =>
    List<String>.unmodifiable(ids.toSet().toList()..sort());

bool _sameList(List<String> a, List<String> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

/// Farklılık puanlamasına giren alanlar (§5.4). Palet, ten, yüz ve cihazda
/// kalan öteki alanlar puanlanmaz.
final class AvatarScoredFields {
  /// Karakter için puanlanan alanlar.
  AvatarScoredFields.character({
    required this.outfit,
    required Iterable<String> accessories,
    required this.background,
  }) : kind = AvatarKind.character,
       accessories = _canonicalIds(accessories),
       motif = null,
       pattern = null,
       frame = null;

  /// Amblem için puanlanan alanlar.
  const AvatarScoredFields.emblem({
    required this.motif,
    required this.pattern,
    required this.frame,
  }) : kind = AvatarKind.emblem,
       outfit = null,
       accessories = const [],
       background = null;

  /// Avatar türü.
  final AvatarKind kind;

  /// Kıyafet (karakter).
  final String? outfit;

  /// Aksesuar kümesi (sıralı, tekil).
  final List<String> accessories;

  /// Zemin (karakter).
  final String? background;

  /// Motif (amblem).
  final String? motif;

  /// Desen (amblem).
  final String? pattern;

  /// Çerçeve (amblem).
  final String? frame;
}

/// Cihazda saklanan tam avatar.
sealed class AvatarSpec {
  const AvatarSpec({required this.catalogVersion, required this.paletteId});

  /// Avatar türü.
  AvatarKind get kind;

  /// Bu belirtimin yazıldığı katalog sürümü.
  final int catalogVersion;

  /// Kayıt biçimi sürümü.
  int get schemaVersion => kAvatarSchemaVersion;

  /// Palet kimliği.
  final String paletteId;

  /// Her yuva için kullanılan kimlik (aksesuarlar ayrı ayrı).
  List<({AvatarSlot slot, String id})> get entries;

  /// Farklılık puanına giren alanlar.
  AvatarScoredFields get scored;

  /// Kanonik anahtar sırasıyla JSON nesnesi (anahtarlar sözlük sırasında).
  Map<String, Object> toJson();
}

/// Karakter avatarı.
final class CharacterSpec extends AvatarSpec {
  /// Karakter belirtimi. [accessoryIds] tekil ve sıralı biçime getirilir.
  CharacterSpec({
    required super.paletteId,
    required this.figureId,
    required this.hairColorId,
    required this.skinToneId,
    required this.hairId,
    required this.headwearId,
    required this.facialHairId,
    required this.faceId,
    required this.outfitId,
    required this.backgroundId,
    Iterable<String> accessoryIds = const [],
    super.catalogVersion = kAvatarCatalogVersion,
  }) : accessoryIds = _canonicalIds(accessoryIds);

  /// Kişi türü (`figure.*`; kullanıcı seçer, cihazda kalır).
  final String figureId;

  /// Saç rengi (cihazda kalır).
  final String hairColorId;

  /// Ten tonu (cihazda kalır).
  final String skinToneId;

  /// Saç (cihazda kalır; başörtüsü varsa saklanır ama çizilmez).
  final String hairId;

  /// Başlık (cihazda kalır).
  final String headwearId;

  /// Sakal (cihazda kalır).
  final String facialHairId;

  /// Yüz ifadesi (cihazda kalır).
  final String faceId;

  /// Kıyafet.
  final String outfitId;

  /// Aksesuarlar (0–2; tekil ve sıralı).
  final List<String> accessoryIds;

  /// Zemin.
  final String backgroundId;

  @override
  AvatarKind get kind => AvatarKind.character;

  @override
  List<({AvatarSlot slot, String id})> get entries => [
    (slot: AvatarSlot.figure, id: figureId),
    (slot: AvatarSlot.skinTone, id: skinToneId),
    (slot: AvatarSlot.hairColor, id: hairColorId),
    (slot: AvatarSlot.hair, id: hairId),
    (slot: AvatarSlot.headwear, id: headwearId),
    (slot: AvatarSlot.facialHair, id: facialHairId),
    (slot: AvatarSlot.face, id: faceId),
    (slot: AvatarSlot.outfit, id: outfitId),
    for (final id in accessoryIds) (slot: AvatarSlot.accessory, id: id),
    (slot: AvatarSlot.palette, id: paletteId),
    (slot: AvatarSlot.background, id: backgroundId),
  ];

  @override
  AvatarScoredFields get scored => AvatarScoredFields.character(
    outfit: outfitId,
    accessories: accessoryIds,
    background: backgroundId,
  );

  @override
  Map<String, Object> toJson() => {
    'accessoryIds': accessoryIds,
    'backgroundId': backgroundId,
    'catalogVersion': catalogVersion,
    'faceId': faceId,
    'facialHairId': facialHairId,
    'figureId': figureId,
    'hairColorId': hairColorId,
    'hairId': hairId,
    'headwearId': headwearId,
    'kind': 'character',
    'outfitId': outfitId,
    'paletteId': paletteId,
    'schemaVersion': schemaVersion,
    'skinToneId': skinToneId,
  };

  /// Alanları değiştirilmiş kopya.
  CharacterSpec copyWith({
    String? figureId,
    String? hairColorId,
    String? skinToneId,
    String? hairId,
    String? headwearId,
    String? facialHairId,
    String? faceId,
    String? outfitId,
    Iterable<String>? accessoryIds,
    String? paletteId,
    String? backgroundId,
    int? catalogVersion,
  }) => CharacterSpec(
    figureId: figureId ?? this.figureId,
    hairColorId: hairColorId ?? this.hairColorId,
    skinToneId: skinToneId ?? this.skinToneId,
    hairId: hairId ?? this.hairId,
    headwearId: headwearId ?? this.headwearId,
    facialHairId: facialHairId ?? this.facialHairId,
    faceId: faceId ?? this.faceId,
    outfitId: outfitId ?? this.outfitId,
    accessoryIds: accessoryIds ?? this.accessoryIds,
    paletteId: paletteId ?? this.paletteId,
    backgroundId: backgroundId ?? this.backgroundId,
    catalogVersion: catalogVersion ?? this.catalogVersion,
  );

  @override
  bool operator ==(Object other) =>
      other is CharacterSpec &&
      other.catalogVersion == catalogVersion &&
      other.figureId == figureId &&
      other.hairColorId == hairColorId &&
      other.skinToneId == skinToneId &&
      other.hairId == hairId &&
      other.headwearId == headwearId &&
      other.facialHairId == facialHairId &&
      other.faceId == faceId &&
      other.outfitId == outfitId &&
      other.paletteId == paletteId &&
      other.backgroundId == backgroundId &&
      _sameList(other.accessoryIds, accessoryIds);

  @override
  int get hashCode => Object.hash(
    catalogVersion,
    figureId,
    hairColorId,
    skinToneId,
    hairId,
    headwearId,
    facialHairId,
    faceId,
    outfitId,
    paletteId,
    backgroundId,
    Object.hashAll(accessoryIds),
  );
}

/// Amblem avatarı.
final class EmblemSpec extends AvatarSpec {
  /// Amblem belirtimi.
  const EmblemSpec({
    required super.paletteId,
    required this.motifId,
    required this.patternId,
    required this.frameId,
    super.catalogVersion = kAvatarCatalogVersion,
  });

  /// Motif (zorunlu).
  final String motifId;

  /// Desen (`pat.yok` "desen yok" demektir).
  final String patternId;

  /// Çerçeve.
  final String frameId;

  @override
  AvatarKind get kind => AvatarKind.emblem;

  @override
  List<({AvatarSlot slot, String id})> get entries => [
    (slot: AvatarSlot.motif, id: motifId),
    (slot: AvatarSlot.pattern, id: patternId),
    (slot: AvatarSlot.frame, id: frameId),
    (slot: AvatarSlot.palette, id: paletteId),
  ];

  @override
  AvatarScoredFields get scored => AvatarScoredFields.emblem(
    motif: motifId,
    pattern: patternId,
    frame: frameId,
  );

  @override
  Map<String, Object> toJson() => {
    'catalogVersion': catalogVersion,
    'frameId': frameId,
    'kind': 'emblem',
    'motifId': motifId,
    'paletteId': paletteId,
    'patternId': patternId,
    'schemaVersion': schemaVersion,
  };

  /// Alanları değiştirilmiş kopya.
  EmblemSpec copyWith({
    String? motifId,
    String? patternId,
    String? frameId,
    String? paletteId,
    int? catalogVersion,
  }) => EmblemSpec(
    motifId: motifId ?? this.motifId,
    patternId: patternId ?? this.patternId,
    frameId: frameId ?? this.frameId,
    paletteId: paletteId ?? this.paletteId,
    catalogVersion: catalogVersion ?? this.catalogVersion,
  );

  @override
  bool operator ==(Object other) =>
      other is EmblemSpec &&
      other.catalogVersion == catalogVersion &&
      other.motifId == motifId &&
      other.patternId == patternId &&
      other.frameId == frameId &&
      other.paletteId == paletteId;

  @override
  int get hashCode =>
      Object.hash(catalogVersion, motifId, patternId, frameId, paletteId);
}

/// Sunucudan gelen, hassas olmayan taslak.
///
/// Cihazda kalan alanlar (kişi türü, ten, saç, saç rengi, başlık, sakal) ve `faceId` bu türde
/// **yoktur**: yapısal olarak bulunamazlar ve `fromJson` bunlardan birini
/// görürse taslağı reddeder (`AvatarCodec.decodeDraft`).
sealed class AvatarDraft {
  const AvatarDraft({required this.paletteId});

  /// Avatar türü.
  AvatarKind get kind;

  /// Palet kimliği.
  final String paletteId;

  /// Taslaktaki her yuva için kimlik.
  List<({AvatarSlot slot, String id})> get entries;

  /// Farklılık puanına giren alanlar.
  AvatarScoredFields get scored;

  /// Anahtarları sözlük sırasında JSON nesnesi.
  Map<String, Object> toJson();
}

/// Karakter taslağı: yalnız kıyafet, aksesuar, palet ve zemin.
final class CharacterDraft extends AvatarDraft {
  /// Karakter taslağı. [accessoryIds] tekil ve sıralı biçime getirilir.
  CharacterDraft({
    required super.paletteId,
    required this.outfitId,
    required this.backgroundId,
    Iterable<String> accessoryIds = const [],
  }) : accessoryIds = _canonicalIds(accessoryIds);

  /// Kıyafet.
  final String outfitId;

  /// Aksesuarlar (0–2; tekil ve sıralı).
  final List<String> accessoryIds;

  /// Zemin.
  final String backgroundId;

  @override
  AvatarKind get kind => AvatarKind.character;

  @override
  List<({AvatarSlot slot, String id})> get entries => [
    (slot: AvatarSlot.outfit, id: outfitId),
    for (final id in accessoryIds) (slot: AvatarSlot.accessory, id: id),
    (slot: AvatarSlot.palette, id: paletteId),
    (slot: AvatarSlot.background, id: backgroundId),
  ];

  @override
  AvatarScoredFields get scored => AvatarScoredFields.character(
    outfit: outfitId,
    accessories: accessoryIds,
    background: backgroundId,
  );

  @override
  Map<String, Object> toJson() => {
    'accessoryIds': accessoryIds,
    'backgroundId': backgroundId,
    'outfitId': outfitId,
    'paletteId': paletteId,
  };

  @override
  bool operator ==(Object other) =>
      other is CharacterDraft &&
      other.outfitId == outfitId &&
      other.paletteId == paletteId &&
      other.backgroundId == backgroundId &&
      _sameList(other.accessoryIds, accessoryIds);

  @override
  int get hashCode => Object.hash(
    outfitId,
    paletteId,
    backgroundId,
    Object.hashAll(accessoryIds),
  );
}

/// Amblem taslağı: motif, desen, çerçeve ve palet.
final class EmblemDraft extends AvatarDraft {
  /// Amblem taslağı.
  const EmblemDraft({
    required super.paletteId,
    required this.motifId,
    required this.patternId,
    required this.frameId,
  });

  /// Motif (zorunlu).
  final String motifId;

  /// Desen.
  final String patternId;

  /// Çerçeve.
  final String frameId;

  @override
  AvatarKind get kind => AvatarKind.emblem;

  @override
  List<({AvatarSlot slot, String id})> get entries => [
    (slot: AvatarSlot.motif, id: motifId),
    (slot: AvatarSlot.pattern, id: patternId),
    (slot: AvatarSlot.frame, id: frameId),
    (slot: AvatarSlot.palette, id: paletteId),
  ];

  @override
  AvatarScoredFields get scored => AvatarScoredFields.emblem(
    motif: motifId,
    pattern: patternId,
    frame: frameId,
  );

  @override
  Map<String, Object> toJson() => {
    'frameId': frameId,
    'motifId': motifId,
    'paletteId': paletteId,
    'patternId': patternId,
  };

  @override
  bool operator ==(Object other) =>
      other is EmblemDraft &&
      other.motifId == motifId &&
      other.patternId == patternId &&
      other.frameId == frameId &&
      other.paletteId == paletteId;

  @override
  int get hashCode => Object.hash(motifId, patternId, frameId, paletteId);
}
