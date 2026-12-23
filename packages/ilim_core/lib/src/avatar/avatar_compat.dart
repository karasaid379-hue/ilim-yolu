/// Oluşturucudaki uyumsuzluk sorgusu (B6-C3).
///
/// Doğrulayıcı bir belirtimi bütün olarak kabul ya da reddeder; seçici ise her
/// seçenek için "neden seçilemez" diye sorar. Bu dosya o soruyu katalogun
/// `incompatibleWith` kurallarıyla (iki yönde) yanıtlar. Saf işlevlerdir.
library;

import 'avatar_catalog.dart';
import 'avatar_spec.dart';

/// [a] ile [b] parçaları `incompatibleWith` kurallarına göre (hangi yönde
/// yazılmış olursa olsun) birlikte bulunamaz mı.
bool avatarPartsClash(AvatarCatalog catalog, String a, String b) {
  bool forbids(String owner, String other) =>
      catalog
          .byId(owner)
          ?.incompatibleWith
          .any((pattern) => avatarPatternMatches(pattern, other)) ??
      false;
  return forbids(a, b) || forbids(b, a);
}

/// [spec]'e [candidateId] eklenemiyorsa buna neden olan, avatarda duran
/// parçanın kimliği; engel yoksa `null`.
///
/// Adayın kendi yuvasındaki parça sayılmaz (aday onun yerine geçer).
/// Aksesuar adayında öteki aksesuarlar da sayılmaz: aynı katman grubu ve en
/// çok iki kuralı ayrı işlenir; burada yalnız cihazdaki parçalarla (başlık
/// vb.) olan uyumsuzluk sorulur.
String? avatarBlockingPart(
  AvatarCatalog catalog,
  AvatarSpec spec,
  String candidateId,
) {
  final slot = catalog.byId(candidateId)?.slot;
  if (slot == null) return null;
  for (final entry in spec.entries) {
    if (entry.slot == slot) continue;
    if (avatarPartsClash(catalog, candidateId, entry.id)) return entry.id;
  }
  return null;
}
