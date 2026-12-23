/// Avatar parça kataloğu modeli (B6-A1).
///
/// Katalog, bir avatarı oluşturan parçaların (kıyafet, aksesuar, zemin,
/// palet, amblem motifi ...) kimlik listesidir. Kimlikler **hiçbir zaman yeniden
/// kullanılmaz**; kaldırılan parça silinmez, `retired` olarak işaretlenir ve
/// eski avatarlar aynen çizilmeye devam eder (plan §5.5).
///
/// Bu dosya yalnız modeli taşır; v1 verisi `catalog_v1.g.dart` içindedir ve
/// `design/assets/avatar-parts/parcalar.json` dosyasından `tools/svg_kod
/// --mode parts` ile üretilir (elle düzenlenmez).
library;

import '../user/theme.dart' show AvatarKind;
import 'catalog_v1.g.dart';

/// Katalogun mevcut (yazılan) sürümü.
const int kAvatarCatalogVersion = 1;

/// Sunucunun ve istemcinin tanıdığı katalog sürümleri.
const Set<int> kSupportedAvatarCatalogVersions = {1};

/// Parça kimliği biçimi: `^[a-z]+(\.[a-z0-9_]+)+$`.
final RegExp kAvatarPartIdPattern = RegExp(r'^[a-z]+(\.[a-z0-9_]+)+$');

/// Bir kimliğin en çok uzunluğu (kanonik JSON'u 512 karakter altında tutar).
const int kAvatarPartIdMaxLength = 40;

/// Kimlik biçimine uyuyor mu (yol, içerik ve boşluk enjeksiyonunu da eler).
bool isValidAvatarPartId(String id) =>
    id.length <= kAvatarPartIdMaxLength && kAvatarPartIdPattern.hasMatch(id);

/// Bir parçanın oturduğu yuva.
enum AvatarSlot {
  /// Karakter zemini.
  background('bg', {AvatarKind.character}, deviceOnly: false),

  /// Kıyafet (cinsiyetten bağımsız).
  outfit('outfit', {AvatarKind.character}, deviceOnly: false),

  /// Aksesuar (en çok 2; aynı katman grubundan iki tane olmaz).
  accessory('acc', {AvatarKind.character}, deviceOnly: false),

  /// Renk paleti (karakterde ve amblemde ortak).
  palette('pal', {AvatarKind.character, AvatarKind.emblem}, deviceOnly: false),

  /// Ten tonu (cihazda kalır).
  skinTone('skin', {AvatarKind.character}, deviceOnly: true),

  /// Kişi türü (`figure.kiz`, `figure.erkek_cocuk`, `figure.kadin`,
  /// `figure.erkek`). Kullanıcı **kendisi** seçer; hiçbir zaman tahmin
  /// edilmez ve cihazda kalır.
  figure('figure', {AvatarKind.character}, deviceOnly: true),

  /// Saç rengi (cihazda kalır).
  hairColor('haircolor', {AvatarKind.character}, deviceOnly: true),

  /// Saç (cihazda kalır).
  hair('hair', {AvatarKind.character}, deviceOnly: true),

  /// Başlık: başörtüsü, takke, bere (cihazda kalır).
  headwear('headwear', {AvatarKind.character}, deviceOnly: true),

  /// Sakal (cihazda kalır).
  facialHair('beard', {AvatarKind.character}, deviceOnly: true),

  /// Yüz ifadesi (cihazda kalır).
  face('face', {AvatarKind.character}, deviceOnly: true),

  /// Amblem motifi (amblemde zorunlu).
  motif('motif', {AvatarKind.emblem}, deviceOnly: false),

  /// Amblem deseni.
  pattern('pat', {AvatarKind.emblem}, deviceOnly: false),

  /// Amblem çerçevesi.
  frame('frame', {AvatarKind.emblem}, deviceOnly: false);

  const AvatarSlot(this.idPrefix, this.kinds, {required this.deviceOnly});

  /// Bu yuvanın kimlik öneki (`bg`, `outfit`, `acc` ...).
  final String idPrefix;

  /// Bu yuvanın kullanılabildiği avatar türleri.
  final Set<AvatarKind> kinds;

  /// Cihazda kalan (hassas) yuva: modele sorulmaz ve taslakta bulunmaz.
  final bool deviceOnly;

  /// Kimlik önekinden yuva; bilinmiyorsa `null`.
  static AvatarSlot? forPrefix(String prefix) {
    for (final slot in values) {
      if (slot.idPrefix == prefix) return slot;
    }
    return null;
  }

  /// [id] kimliğinin önekinden yuva; biçim bozuksa ya da önek bilinmiyorsa
  /// `null`.
  static AvatarSlot? forId(String id) {
    final dot = id.indexOf('.');
    if (dot <= 0) return null;
    return forPrefix(id.substring(0, dot));
  }
}

/// Kimlik kalıbı: `outfit.tisort` gibi tam kimlik ya da `outfit.*` gibi önek.
bool avatarPatternMatches(String pattern, String id) {
  if (pattern.endsWith('.*')) {
    return id.startsWith(pattern.substring(0, pattern.length - 1));
  }
  return pattern == id;
}

bool _isValidPattern(String pattern) {
  if (pattern.endsWith('.*')) {
    final prefix = pattern.substring(0, pattern.length - 2);
    return AvatarSlot.forPrefix(prefix) != null;
  }
  return isValidAvatarPartId(pattern);
}

/// Katalogdaki tek bir parça.
final class AvatarPart {
  /// Bir parça tanımlar (v1 verisi `catalog_v1.g.dart` içinde bunlarla yazılır).
  const AvatarPart(
    this.id,
    this.slot,
    this.layerGroup, {
    this.deviceOnly = false,
    this.retired = false,
    this.replacementId,
    this.compatibleWith = const [],
    this.incompatibleWith = const [],
    this.figures = const [],
  });

  /// Kalıcı kimlik (hiçbir zaman yeniden kullanılmaz).
  final String id;

  /// Oturduğu yuva.
  final AvatarSlot slot;

  /// Çizim katman grubu. Aksesuarlarda `accessory.face|neck|head|hand`;
  /// aynı gruptan iki aksesuar birlikte seçilemez.
  final String layerGroup;

  /// Cihazda kalan hassas parça: modele gönderilmez, taslakta bulunamaz.
  final bool deviceOnly;

  /// Kaldırıldı: yalnız seçicide ve YZ önerilerinde sunulmaz; çizimi korunur.
  final bool retired;

  /// Kaldırılan parçanın yerine önerilen kimlik. Mevcut avatarı **izinsiz
  /// değiştirmez**; yalnız kullanıcıya not olarak sunulur.
  final String? replacementId;

  /// İzinli birleşimler. Boş değilse: bu listedeki kalıpların yuvalarına
  /// düşen her öteki parça, kalıplardan en az biriyle eşleşmelidir.
  final List<String> compatibleWith;

  /// Yasaklı birleşimler: bu kalıplardan biriyle eşleşen parça aynı
  /// avatarda bulunamaz.
  final List<String> incompatibleWith;

  /// Parçanın kullanılabildiği kişi türleri (`figure.*`); boşsa hepsi. Yalnız
  /// cihazda kalan yuvalarda dolu olabilir: sunucu kişi türünü bilmez.
  final List<String> figures;

  /// Bu parçanın kullanılabildiği türler.
  Set<AvatarKind> get kinds => slot.kinds;

  /// Parça [figureId] kişi türünde kullanılabilir mi.
  bool allowsFigure(String figureId) =>
      figures.isEmpty || figures.contains(figureId);
}

/// Bir sürümün tam parça listesi.
final class AvatarCatalog {
  /// Katalog kurar ve bütünlüğünü denetler; bozuksa [ArgumentError] atar
  /// (katalog yüklenemezse sunucu başlamaz).
  ///
  /// [defaults] verilmezse her yuvanın varsayılanı, kaldırılmamış ilk
  /// parçasıdır. [defaultsByFigure], kişi türüne göre farklı varsayılanı olan
  /// cihazda kalan yuvaları belirtir; her kişi türünde her yuvanın varsayılanı
  /// o türde kullanılabilir olmalıdır.
  factory AvatarCatalog({
    required int version,
    required Iterable<AvatarPart> parts,
    Map<AvatarSlot, String>? defaults,
    Map<String, Map<AvatarSlot, String>>? defaultsByFigure,
  }) {
    final list = List<AvatarPart>.unmodifiable(parts);
    final byId = <String, AvatarPart>{};
    for (final part in list) {
      if (!isValidAvatarPartId(part.id)) {
        throw ArgumentError('Geçersiz parça kimliği biçimi.');
      }
      if (AvatarSlot.forId(part.id) != part.slot) {
        throw ArgumentError('Kimlik öneki yuvayla uyuşmuyor: ${part.id}');
      }
      if (byId.containsKey(part.id)) {
        throw ArgumentError('Yinelenen parça kimliği: ${part.id}');
      }
      if (part.slot.deviceOnly && !part.deviceOnly) {
        throw ArgumentError('Cihazda kalan yuvada deviceOnly zorunlu.');
      }
      byId[part.id] = part;
    }
    for (final part in list) {
      if (part.figures.isEmpty) continue;
      if (!part.slot.deviceOnly || part.slot == AvatarSlot.figure) {
        throw ArgumentError(
          'figures yalnız cihazda kalan yuvalarda olabilir: ${part.id}',
        );
      }
      if (part.figures.toSet().length != part.figures.length ||
          part.figures.any((f) => byId[f]?.slot != AvatarSlot.figure)) {
        throw ArgumentError('Geçersiz figures listesi: ${part.id}');
      }
    }
    for (final part in list) {
      final replacement = part.replacementId;
      if (replacement != null) {
        final target = byId[replacement];
        if (target == null || target.slot != part.slot) {
          throw ArgumentError('replacementId aynı yuvada bir parça olmalı.');
        }
      }
      for (final pattern in [
        ...part.compatibleWith,
        ...part.incompatibleWith,
      ]) {
        if (!_isValidPattern(pattern)) {
          throw ArgumentError('Geçersiz uyum kalıbı: $pattern');
        }
      }
    }
    final resolved = <AvatarSlot, String>{};
    for (final slot in AvatarSlot.values) {
      final explicit = defaults?[slot];
      if (explicit != null) {
        final part = byId[explicit];
        if (part == null || part.slot != slot || part.retired) {
          throw ArgumentError('Geçersiz varsayılan: $explicit');
        }
        resolved[slot] = explicit;
        continue;
      }
      final first = list
          .where((p) => p.slot == slot && !p.retired)
          .map((p) => p.id)
          .firstOrNull;
      if (first == null) {
        throw ArgumentError('Yuvada kaldırılmamış parça yok: ${slot.name}');
      }
      resolved[slot] = first;
    }
    final byFigure = <String, Map<AvatarSlot, String>>{};
    for (final entry
        in (defaultsByFigure ?? const <String, Map<AvatarSlot, String>>{})
            .entries) {
      if (byId[entry.key]?.slot != AvatarSlot.figure) {
        throw ArgumentError('Bilinmeyen kişi türü: ${entry.key}');
      }
      for (final d in entry.value.entries) {
        final part = byId[d.value];
        if (!d.key.deviceOnly ||
            d.key == AvatarSlot.figure ||
            part == null ||
            part.slot != d.key ||
            part.retired ||
            !part.allowsFigure(entry.key)) {
          throw ArgumentError('Geçersiz tür varsayılanı: ${d.value}');
        }
      }
      byFigure[entry.key] = Map.unmodifiable(entry.value);
    }
    for (final figure in list) {
      if (figure.slot != AvatarSlot.figure) continue;
      for (final slot in AvatarSlot.values) {
        if (!slot.deviceOnly || slot == AvatarSlot.figure) continue;
        final id = byFigure[figure.id]?[slot] ?? resolved[slot]!;
        if (!byId[id]!.allowsFigure(figure.id)) {
          throw ArgumentError(
            'Varsayılan $id, ${figure.id} türünde kullanılamaz.',
          );
        }
      }
    }
    return AvatarCatalog._(
      version,
      list,
      byId,
      Map.unmodifiable(resolved),
      Map.unmodifiable(byFigure),
    );
  }

  const AvatarCatalog._(
    this.version,
    this.parts,
    this._byId,
    this._defaults,
    this.defaultsByFigure,
  );

  /// Sürüm numarası.
  final int version;

  /// Bütün parçalar (kaldırılanlar dahil).
  final List<AvatarPart> parts;

  final Map<String, AvatarPart> _byId;
  final Map<AvatarSlot, String> _defaults;

  /// Kişi türü kimliği → o türe özgü varsayılanlar.
  final Map<String, Map<AvatarSlot, String>> defaultsByFigure;

  /// Verilen sürümün kataloğu; tanınmayan sürümde `null`.
  static AvatarCatalog? forVersion(int version) => switch (version) {
    1 => catalogV1,
    _ => null,
  };

  /// Bu sürümde yazılan güncel katalog.
  static AvatarCatalog get current => catalogV1;

  /// Kimliğe göre parça; yoksa `null`.
  AvatarPart? byId(String id) => _byId[id];

  /// Kimlik katalogda var mı.
  bool contains(String id) => _byId.containsKey(id);

  /// [slot] yuvasının varsayılan (nötr) kimliği. [figureId] verilirse o kişi
  /// türünün varsayılanı döner.
  ///
  /// `defaultFor(AvatarSlot.figure)` yalnız bozuk bir kaydı **gösterirken**
  /// kullanılır; öneri ve birleştirme kişi türünü hiçbir zaman varsayılandan
  /// almaz.
  String defaultFor(AvatarSlot slot, {String? figureId}) =>
      defaultsByFigure[figureId]?[slot] ?? _defaults[slot]!;

  /// [slot] yuvasında [figureId] kişi türüne sunulan (kaldırılmamış) parçalar.
  List<AvatarPart> partsFor(AvatarSlot slot, String figureId) => [
    for (final part in offeredIn(slot))
      if (part.allowsFigure(figureId)) part,
  ];

  /// [slot] yuvasının bütün parçaları (kaldırılanlar dahil).
  List<AvatarPart> partsIn(AvatarSlot slot) => [
    for (final part in parts)
      if (part.slot == slot) part,
  ];

  /// Seçicide sunulan parçalar: kaldırılmamış olanlar.
  List<AvatarPart> offeredIn(AvatarSlot slot) => [
    for (final part in parts)
      if (part.slot == slot && !part.retired) part,
  ];

  /// YZ taslağında kullanılabilen kimlikler: kaldırılmamış ve cihazda
  /// kalmayan parçalar. Model şemasının enum'ları buradan gelir.
  List<String> draftIdsIn(AvatarSlot slot) => [
    for (final part in offeredIn(slot))
      if (!part.deviceOnly) part.id,
  ];
}
