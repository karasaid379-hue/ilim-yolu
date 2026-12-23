/// Cihazda kalan (hassas) avatar alanları (B6-A4/A5).
///
/// Kişi türü, ten, saç, saç rengi, başlık, sakal ve yüz tercihi **cihazda**
/// uygulanır ve modele hiç sorulmaz (karar K4). Bu türler, cihazda yakalanan
/// tercihleri ve çözülmüş değerleri taşır.
///
/// Kişi türü yalnız kullanıcının **seçicide yaptığı seçimden** gelir; metinden
/// ya da başka bir alandan hiçbir zaman türetilmez.
library;

import 'avatar_catalog.dart';
import 'avatar_spec.dart';

/// Oturumda verilmiş ya da metinden cihazda yakalanmış hassas tercihler.
/// `null` "belirtilmedi" demektir.
final class AvatarLocalFields {
  /// Tercihler; verilmeyen alan belirtilmemiş sayılır.
  const AvatarLocalFields({
    this.figureId,
    this.hairColorId,
    this.skinToneId,
    this.hairId,
    this.headwearId,
    this.facialHairId,
    this.faceId,
  });

  /// Kişi türü (yalnız seçiciden).
  final String? figureId;

  /// Saç rengi.
  final String? hairColorId;

  /// Ten tonu.
  final String? skinToneId;

  /// Saç.
  final String? hairId;

  /// Başlık.
  final String? headwearId;

  /// Sakal.
  final String? facialHairId;

  /// Yüz ifadesi.
  final String? faceId;

  /// Hiç tercih yok mu.
  bool get isEmpty =>
      figureId == null &&
      hairColorId == null &&
      skinToneId == null &&
      hairId == null &&
      headwearId == null &&
      facialHairId == null &&
      faceId == null;

  /// Bu alanlar önceliklidir; eksikler [other]'dan tamamlanır.
  AvatarLocalFields orElse(AvatarLocalFields other) => AvatarLocalFields(
    figureId: figureId ?? other.figureId,
    hairColorId: hairColorId ?? other.hairColorId,
    skinToneId: skinToneId ?? other.skinToneId,
    hairId: hairId ?? other.hairId,
    headwearId: headwearId ?? other.headwearId,
    facialHairId: facialHairId ?? other.facialHairId,
    faceId: faceId ?? other.faceId,
  );

  @override
  bool operator ==(Object other) =>
      other is AvatarLocalFields &&
      other.figureId == figureId &&
      other.hairColorId == hairColorId &&
      other.skinToneId == skinToneId &&
      other.hairId == hairId &&
      other.headwearId == headwearId &&
      other.facialHairId == facialHairId &&
      other.faceId == faceId;

  @override
  int get hashCode => Object.hash(
    figureId,
    hairColorId,
    skinToneId,
    hairId,
    headwearId,
    facialHairId,
    faceId,
  );
}

/// Çözülmüş (hepsi dolu) cihazda kalan alanlar: oturum tercihi > mevcut
/// birleşik avatar > kişi türünün varsayılanı.
///
/// Kişi türü seçilmeden bu nesne kurulamaz (sessiz varsayılan yoktur).
final class ResolvedLocalAvatar {
  /// Çözülmüş alanlar.
  const ResolvedLocalAvatar({
    required this.figureId,
    required this.hairColorId,
    required this.skinToneId,
    required this.hairId,
    required this.headwearId,
    required this.facialHairId,
    required this.faceId,
  });

  /// [figureId] kişi türünün varsayılanları.
  factory ResolvedLocalAvatar.defaults(
    AvatarCatalog catalog, {
    required String figureId,
  }) {
    String d(AvatarSlot slot) => catalog.defaultFor(slot, figureId: figureId);
    return ResolvedLocalAvatar(
      figureId: figureId,
      hairColorId: d(AvatarSlot.hairColor),
      skinToneId: d(AvatarSlot.skinTone),
      hairId: d(AvatarSlot.hair),
      headwearId: d(AvatarSlot.headwear),
      facialHairId: d(AvatarSlot.facialHair),
      faceId: d(AvatarSlot.face),
    );
  }

  /// Öncelik sırası: [session] (oturumdaki açık tercih) > [existing] (mevcut
  /// birleşik karakter avatarı) > kişi türünün varsayılanı.
  ///
  /// Kişi türü ne [session] ne [existing] içinde katalogda bulunan bir değerle
  /// verilmişse `null` döner: karakter önerisi üretilemez. Kişi türüyle
  /// uyumsuz bir tercih ya da mevcut değer (ör. metinden yakalanan sakal
  /// ipucu) yok sayılır; kişi türünü **değiştirmez**.
  static ResolvedLocalAvatar? resolve({
    required AvatarCatalog catalog,
    AvatarLocalFields session = const AvatarLocalFields(),
    CharacterSpec? existing,
  }) {
    final figure = session.figureId ?? existing?.figureId;
    if (figure == null || catalog.byId(figure)?.slot != AvatarSlot.figure) {
      return null;
    }
    String pick(AvatarSlot slot, String? chosen, String? current) {
      for (final id in [chosen, current]) {
        if (id == null) continue;
        // Bilinmeyen kimlik burada elenmez; doğrulayıcı reddeder.
        if (catalog.byId(id)?.allowsFigure(figure) ?? true) return id;
      }
      return catalog.defaultFor(slot, figureId: figure);
    }

    return ResolvedLocalAvatar(
      figureId: figure,
      hairColorId: pick(
        AvatarSlot.hairColor,
        session.hairColorId,
        existing?.hairColorId,
      ),
      skinToneId: pick(
        AvatarSlot.skinTone,
        session.skinToneId,
        existing?.skinToneId,
      ),
      hairId: pick(AvatarSlot.hair, session.hairId, existing?.hairId),
      headwearId: pick(
        AvatarSlot.headwear,
        session.headwearId,
        existing?.headwearId,
      ),
      facialHairId: pick(
        AvatarSlot.facialHair,
        session.facialHairId,
        existing?.facialHairId,
      ),
      faceId: pick(AvatarSlot.face, session.faceId, existing?.faceId),
    );
  }

  /// Kişi türü.
  final String figureId;

  /// Saç rengi.
  final String hairColorId;

  /// Ten tonu.
  final String skinToneId;

  /// Saç.
  final String hairId;

  /// Başlık.
  final String headwearId;

  /// Sakal.
  final String facialHairId;

  /// Yüz ifadesi.
  final String faceId;

  @override
  bool operator ==(Object other) =>
      other is ResolvedLocalAvatar &&
      other.figureId == figureId &&
      other.hairColorId == hairColorId &&
      other.skinToneId == skinToneId &&
      other.hairId == hairId &&
      other.headwearId == headwearId &&
      other.facialHairId == facialHairId &&
      other.faceId == faceId;

  @override
  int get hashCode => Object.hash(
    figureId,
    hairColorId,
    skinToneId,
    hairId,
    headwearId,
    facialHairId,
    faceId,
  );
}
