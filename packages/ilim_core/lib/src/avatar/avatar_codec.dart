/// Kanonik JSON kodlayıcı ve çözücü (B6-A2; plan §7).
///
/// Kanonik biçim kuralları:
/// - Anahtarlar sözlük sırasındadır ve boşluk yoktur; en çok 512 karakter.
/// - Her türün **sabit bir anahtar kümesi** vardır; bütün anahtarlar her zaman
///   yazılır.
/// - `null` kullanılmaz; "yok" anlamı katalogdaki kimlikle verilir
///   (`headwear.yok`, `beard.yok`, `pat.yok`).
/// - Boş dizi `[]` yazılır; dizideki öğeler tekildir ve sözlük sıralıdır.
/// - Sayılar ondalıksız tam sayıdır.
///
/// Çözücü bu kurallara uymayan her değeri tipli bir hata koduyla reddeder.
/// Hata kodları **metin taşımaz**: eşleşen parça, anahtar değeri ya da kayıt
/// içeriği hata nesnesine girmez.
library;

import 'dart:convert';

import '../user/theme.dart' show AvatarKind;
import 'avatar_catalog.dart';
import 'avatar_spec.dart';

/// Kanonik JSON'un en çok uzunluğu.
const int kAvatarCanonicalMaxLength = 512;

/// Bir avatarda en çok aksesuar sayısı.
const int kAvatarMaxAccessories = 2;

/// Çözme hatası kodu (metin taşımaz).
enum AvatarCodecError {
  /// 512 karakterden uzun.
  tooLong,

  /// JSON ayrıştırılamadı.
  malformedJson,

  /// Kök bir nesne değil.
  notAnObject,

  /// `kind` yok, metin değil ya da tanınmıyor.
  unknownKind,

  /// Sabit anahtar kümesinde olan bir anahtar eksik.
  missingKey,

  /// Anahtar kümesinde olmayan fazladan anahtar.
  unexpectedKey,

  /// Taslakta cihazda kalan (hassas) bir anahtar.
  sensitiveKey,

  /// Yanlış veri türü.
  wrongType,

  /// `null` değer (kanonik biçimde yoktur).
  nullValue,

  /// Tam sayı olması gereken değer ondalıklı ya da üstel yazılmış.
  notAnInteger,

  /// Desteklenmeyen `schemaVersion`.
  unsupportedSchema,

  /// Geçersiz `catalogVersion` (1'den küçük ya da çok büyük).
  invalidCatalogVersion,

  /// Kimlik biçimi geçersiz (yol, içerik ve boşluk enjeksiyonu dahil).
  invalidId,

  /// Dizi tekil ve sıralı değil.
  listNotCanonical,

  /// Dizide çok fazla öğe.
  tooManyItems,

  /// Değer geçerli ama kanonik yazılmamış (anahtar sırası, boşluk, kaçış,
  /// yinelenen anahtar).
  nonCanonical,
}

/// Çözme sonucu: ya değer ya hata kodu.
final class AvatarParse<T> {
  const AvatarParse._(this.value, this.error);

  /// Başarılı sonuç.
  const AvatarParse.ok(T value) : this._(value, null);

  /// Başarısız sonuç.
  const AvatarParse.error(AvatarCodecError error) : this._(null, error);

  /// Çözülen değer (başarısızsa `null`).
  final T? value;

  /// Hata kodu (başarılıysa `null`).
  final AvatarCodecError? error;

  /// Başarılı mı.
  bool get isOk => error == null;
}

/// Taslakta bulunamayacak cihazda kalan alan adları.
const Set<String> kAvatarDeviceOnlyKeys = {
  'figureId',
  'hairColorId',
  'skinToneId',
  'hairId',
  'headwearId',
  'facialHairId',
  'faceId',
};

/// Anahtar adında geçtiğinde taslağı "hassas anahtar" nedeniyle reddettiren
/// parçalar (küçük harfle karşılaştırılır).
const List<String> _sensitiveKeyParts = [
  'figure',
  'skin',
  'hair',
  'headwear',
  'facial',
  'beard',
  'face',
  'hijab',
  'basortu',
  'takke',
  'religion',
  'ethnic',
  'gender',
  'race',
];

bool _isSensitiveKey(String key) {
  if (kAvatarDeviceOnlyKeys.contains(key)) return true;
  final lower = key.toLowerCase();
  return _sensitiveKeyParts.any(lower.contains);
}

const Set<String> _characterSpecKeys = {
  'accessoryIds',
  'backgroundId',
  'catalogVersion',
  'faceId',
  'facialHairId',
  'figureId',
  'hairColorId',
  'hairId',
  'headwearId',
  'kind',
  'outfitId',
  'paletteId',
  'schemaVersion',
  'skinToneId',
};

const Set<String> _emblemSpecKeys = {
  'catalogVersion',
  'frameId',
  'kind',
  'motifId',
  'paletteId',
  'patternId',
  'schemaVersion',
};

const Set<String> _characterDraftKeys = {
  'accessoryIds',
  'backgroundId',
  'outfitId',
  'paletteId',
};

const Set<String> _emblemDraftKeys = {
  'frameId',
  'motifId',
  'paletteId',
  'patternId',
};

/// Avatar kanonik JSON codec'i.
abstract final class AvatarCodec {
  /// [spec] için kanonik JSON.
  static String encodeSpec(AvatarSpec spec) => jsonEncode(spec.toJson());

  /// [draft] için kanonik JSON (anahtarlar sıralı, boşluksuz).
  static String encodeDraft(AvatarDraft draft) => jsonEncode(draft.toJson());

  /// Kanonik JSON'u [AvatarSpec]'e çevirir. Kurallara uymayan her değer
  /// hata koduyla reddedilir. Katalog üyeliği burada **denetlenmez**
  /// (ileri sürüm kimlikleri okunabilmelidir); o iş `AvatarSpecValidator`'ındır.
  static AvatarParse<AvatarSpec> decodeSpec(String raw) {
    if (raw.length > kAvatarCanonicalMaxLength) {
      return const AvatarParse.error(AvatarCodecError.tooLong);
    }
    final Object? decoded;
    try {
      decoded = jsonDecode(raw);
    } on FormatException {
      return const AvatarParse.error(AvatarCodecError.malformedJson);
    }
    if (decoded is! Map<String, Object?>) {
      return const AvatarParse.error(AvatarCodecError.notAnObject);
    }
    final kind = _kindOf(decoded['kind']);
    if (kind == null) {
      return const AvatarParse.error(AvatarCodecError.unknownKind);
    }
    final expected = kind == AvatarKind.character
        ? _characterSpecKeys
        : _emblemSpecKeys;
    final keyError = _checkKeys(decoded, expected, draft: false);
    if (keyError != null) return AvatarParse.error(keyError);

    final schema = decoded['schemaVersion'];
    if (schema is! int) {
      return AvatarParse.error(_typeError(schema));
    }
    if (schema != kAvatarSchemaVersion) {
      return const AvatarParse.error(AvatarCodecError.unsupportedSchema);
    }
    final catalogVersion = decoded['catalogVersion'];
    if (catalogVersion is! int) {
      return AvatarParse.error(_typeError(catalogVersion));
    }
    if (catalogVersion < 1 || catalogVersion > 9999) {
      return const AvatarParse.error(AvatarCodecError.invalidCatalogVersion);
    }

    final AvatarSpec spec;
    switch (kind) {
      case AvatarKind.character:
        final fields = _readIds(decoded, const [
          'figureId',
          'hairColorId',
          'skinToneId',
          'hairId',
          'headwearId',
          'facialHairId',
          'faceId',
          'outfitId',
          'paletteId',
          'backgroundId',
        ]);
        if (fields.error != null) return AvatarParse.error(fields.error!);
        final accessories = _readIdList(
          decoded['accessoryIds'],
          requireCanonical: true,
        );
        if (accessories.error != null) {
          return AvatarParse.error(accessories.error!);
        }
        final v = fields.values;
        spec = CharacterSpec(
          catalogVersion: catalogVersion,
          figureId: v['figureId']!,
          hairColorId: v['hairColorId']!,
          skinToneId: v['skinToneId']!,
          hairId: v['hairId']!,
          headwearId: v['headwearId']!,
          facialHairId: v['facialHairId']!,
          faceId: v['faceId']!,
          outfitId: v['outfitId']!,
          accessoryIds: accessories.values,
          paletteId: v['paletteId']!,
          backgroundId: v['backgroundId']!,
        );
      case AvatarKind.emblem:
        final fields = _readIds(decoded, const [
          'motifId',
          'patternId',
          'frameId',
          'paletteId',
        ]);
        if (fields.error != null) return AvatarParse.error(fields.error!);
        final v = fields.values;
        spec = EmblemSpec(
          catalogVersion: catalogVersion,
          motifId: v['motifId']!,
          patternId: v['patternId']!,
          frameId: v['frameId']!,
          paletteId: v['paletteId']!,
        );
    }
    // Kanonik olmayan yazım (anahtar sırası, boşluk, kaçış, yinelenen
    // anahtar): yeniden kodlanmış biçimle bire bir eşleşmeli.
    if (encodeSpec(spec) != raw) {
      return const AvatarParse.error(AvatarCodecError.nonCanonical);
    }
    return AvatarParse.ok(spec);
  }

  /// Model çıktısındaki bir öneri nesnesini [AvatarDraft]'a çevirir.
  ///
  /// [json] çözülmüş JSON değeridir (`Map`). Anahtar kümesi türe göre sabittir;
  /// cihazda kalan bir alan (ten, saç, başlık, sakal, yüz) görülürse taslak
  /// reddedilir ([AvatarCodecError.sensitiveKey]). Dizi sırası serbesttir
  /// (kanonik biçime getirilir); yinelenen öğe reddedilir.
  static AvatarParse<AvatarDraft> decodeDraft(AvatarKind kind, Object? json) {
    if (json is! Map<String, Object?>) {
      return const AvatarParse.error(AvatarCodecError.notAnObject);
    }
    final expected = kind == AvatarKind.character
        ? _characterDraftKeys
        : _emblemDraftKeys;
    final keyError = _checkKeys(json, expected, draft: true);
    if (keyError != null) return AvatarParse.error(keyError);
    switch (kind) {
      case AvatarKind.character:
        final fields = _readIds(json, const [
          'outfitId',
          'paletteId',
          'backgroundId',
        ]);
        if (fields.error != null) return AvatarParse.error(fields.error!);
        final accessories = _readIdList(
          json['accessoryIds'],
          requireCanonical: false,
        );
        if (accessories.error != null) {
          return AvatarParse.error(accessories.error!);
        }
        final v = fields.values;
        return AvatarParse.ok(
          CharacterDraft(
            outfitId: v['outfitId']!,
            paletteId: v['paletteId']!,
            backgroundId: v['backgroundId']!,
            accessoryIds: accessories.values,
          ),
        );
      case AvatarKind.emblem:
        final fields = _readIds(json, const [
          'motifId',
          'patternId',
          'frameId',
          'paletteId',
        ]);
        if (fields.error != null) return AvatarParse.error(fields.error!);
        final v = fields.values;
        return AvatarParse.ok(
          EmblemDraft(
            motifId: v['motifId']!,
            patternId: v['patternId']!,
            frameId: v['frameId']!,
            paletteId: v['paletteId']!,
          ),
        );
    }
  }

  static AvatarKind? _kindOf(Object? value) => switch (value) {
    'character' => AvatarKind.character,
    'emblem' => AvatarKind.emblem,
    _ => null,
  };

  static AvatarCodecError _typeError(Object? value) {
    if (value == null) return AvatarCodecError.nullValue;
    if (value is num) return AvatarCodecError.notAnInteger;
    return AvatarCodecError.wrongType;
  }

  /// Anahtar kümesi sabit: eksik, fazla ya da (taslakta) hassas anahtar.
  static AvatarCodecError? _checkKeys(
    Map<String, Object?> map,
    Set<String> expected, {
    required bool draft,
  }) {
    if (draft) {
      for (final key in map.keys) {
        if (!expected.contains(key) && _isSensitiveKey(key)) {
          return AvatarCodecError.sensitiveKey;
        }
      }
    }
    for (final key in map.keys) {
      if (!expected.contains(key)) return AvatarCodecError.unexpectedKey;
    }
    for (final key in expected) {
      if (!map.containsKey(key)) return AvatarCodecError.missingKey;
    }
    return null;
  }

  static ({Map<String, String> values, AvatarCodecError? error}) _readIds(
    Map<String, Object?> map,
    List<String> keys,
  ) {
    final values = <String, String>{};
    for (final key in keys) {
      final value = map[key];
      if (value is! String) {
        return (values: values, error: _typeError(value));
      }
      if (!isValidAvatarPartId(value)) {
        return (values: values, error: AvatarCodecError.invalidId);
      }
      values[key] = value;
    }
    return (values: values, error: null);
  }

  static ({List<String> values, AvatarCodecError? error}) _readIdList(
    Object? value, {
    required bool requireCanonical,
  }) {
    if (value is! List<Object?>) {
      return (values: const [], error: _typeError(value));
    }
    if (value.length > kAvatarMaxAccessories) {
      return (values: const [], error: AvatarCodecError.tooManyItems);
    }
    final ids = <String>[];
    for (final item in value) {
      if (item is! String) {
        return (values: const [], error: _typeError(item));
      }
      if (!isValidAvatarPartId(item)) {
        return (values: const [], error: AvatarCodecError.invalidId);
      }
      ids.add(item);
    }
    if (ids.toSet().length != ids.length) {
      return (values: const [], error: AvatarCodecError.listNotCanonical);
    }
    if (requireCanonical) {
      final sorted = [...ids]..sort();
      for (var i = 0; i < ids.length; i++) {
        if (ids[i] != sorted[i]) {
          return (values: const [], error: AvatarCodecError.listNotCanonical);
        }
      }
    }
    return (values: ids, error: null);
  }
}
