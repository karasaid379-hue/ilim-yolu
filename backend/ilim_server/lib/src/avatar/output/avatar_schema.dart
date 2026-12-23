/// Avatar yanıt şeması: iki durumlu, yalnız kimlikler (B6-D5; plan §8.3).
///
/// - İlgili metin: `{"relevant": true, "suggestions": [3 öğe]}`.
/// - İlgisiz metin: `{"relevant": false, "suggestions": []}`.
///
/// Serbest metin alanı yoktur; enum'lar katalog sürümünün sunulabilir
/// (kaldırılmamış, cihazda kalmayan) kimlikleridir. Sağlayıcı dizi sayı
/// sınırlarını uygulamaz (`toAnthropicSchema` bunları açıklamaya taşır);
/// "tam 3 öneri" ve "en çok 2 aksesuar" çıktı kapısında denetlenir.
library;

import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_online_contracts/ilim_online_contracts.dart';

/// Zarf alanları.
const String kAvatarRelevantKey = 'relevant';

/// Öneri dizisi alanı.
const String kAvatarSuggestionsKey = 'suggestions';

/// [kind] ve [catalog] için yanıt şeması.
Map<String, Object?> buildAvatarResponseSchema(
  AvatarKind kind,
  AvatarCatalog catalog,
) {
  Map<String, Object?> one(AvatarSlot slot) => {
    'type': 'string',
    'enum': catalog.draftIdsIn(slot),
  };
  final fields = switch (kind) {
    AvatarKind.character => <String, Object?>{
      'outfitId': one(AvatarSlot.outfit),
      'accessoryIds': {
        'type': 'array',
        'maxItems': kAvatarMaxAccessories,
        'items': one(AvatarSlot.accessory),
      },
      'backgroundId': one(AvatarSlot.background),
      'paletteId': one(AvatarSlot.palette),
    },
    AvatarKind.emblem => <String, Object?>{
      'motifId': one(AvatarSlot.motif),
      'patternId': one(AvatarSlot.pattern),
      'frameId': one(AvatarSlot.frame),
      'paletteId': one(AvatarSlot.palette),
    },
  };
  return {
    'type': 'object',
    'additionalProperties': false,
    'required': [kAvatarRelevantKey, kAvatarSuggestionsKey],
    'properties': {
      kAvatarRelevantKey: {'type': 'boolean'},
      kAvatarSuggestionsKey: {
        'type': 'array',
        'maxItems': kAvatarApiMaxDrafts,
        'items': {
          'type': 'object',
          'additionalProperties': false,
          'required': [...fields.keys],
          'properties': fields,
        },
      },
    },
  };
}
