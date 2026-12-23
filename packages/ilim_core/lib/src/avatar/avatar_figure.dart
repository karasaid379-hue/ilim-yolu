/// Kişi türü değişimi (B6).
///
/// Kişi türünü **kullanıcı seçer**; hiçbir zaman tahmin edilmez.
library;

import 'avatar_catalog.dart';
import 'avatar_spec.dart';

/// [spec]'in kişi türünü [figureId] yapar ve yeni türde kullanılamayan
/// parçaları o türün varsayılanına çeker; uyumlu parçalar korunur. Saf
/// işlevdir.
///
/// [figureId] katalogda bir kişi türü değilse [ArgumentError] atar. Katalogda
/// olmayan (bilinmeyen) kimlikler olduğu gibi bırakılır; onları doğrulayıcı
/// reddeder, gösterim çözücüsü varsayılanla çizer.
CharacterSpec withFigure(
  CharacterSpec spec,
  String figureId, {
  AvatarCatalog? catalog,
}) {
  final cat =
      catalog ??
      AvatarCatalog.forVersion(spec.catalogVersion) ??
      AvatarCatalog.current;
  if (cat.byId(figureId)?.slot != AvatarSlot.figure) {
    throw ArgumentError.value(figureId, 'figureId', 'kişi türü değil');
  }
  String keep(AvatarSlot slot, String id) =>
      cat.byId(id)?.allowsFigure(figureId) ?? true
      ? id
      : cat.defaultFor(slot, figureId: figureId);
  return spec.copyWith(
    figureId: figureId,
    hairColorId: keep(AvatarSlot.hairColor, spec.hairColorId),
    skinToneId: keep(AvatarSlot.skinTone, spec.skinToneId),
    hairId: keep(AvatarSlot.hair, spec.hairId),
    headwearId: keep(AvatarSlot.headwear, spec.headwearId),
    facialHairId: keep(AvatarSlot.facialHair, spec.facialHairId),
    faceId: keep(AvatarSlot.face, spec.faceId),
  );
}
