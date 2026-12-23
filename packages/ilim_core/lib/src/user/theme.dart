/// Tema, görsel kalite ve avatar modelleri (saf Dart).
library;

import 'dart:typed_data';

import '../avatar/avatar_spec.dart';

/// Uygulama teması. Yaşa göre varsayılan atanır; kullanıcı değiştirebilir.
enum AppTheme {
  /// "Çini macerası": 0–14 yaş.
  oyun,

  /// "Nur camı": 15–29 yaş.
  cam,

  /// "Sade ışık": 30 yaş ve üstü.
  modern;

  /// Yaşa göre varsayılan tema: ≤14 oyun, ≤29 cam, üstü modern.
  static AppTheme forAge(int age) {
    if (age <= 14) return oyun;
    if (age <= 29) return cam;
    return modern;
  }

  /// Saklanan ada göre tema; bilinmiyorsa `null`.
  static AppTheme? tryParse(String? name) {
    for (final value in values) {
      if (value.name == name) return value;
    }
    return null;
  }
}

/// Çizimde kullanılan, çözülmüş görsel kalite kademesi ("Yüksek / Dengeli /
/// Pil dostu"). Kullanıcının seçimi [VisualQualityPreference]'tır; "Otomatik"
/// seçiliyken kademe cihazın kare sürelerinden seçilir
/// (`AutoQualityTracker`).
enum VisualQuality {
  /// Gerçek bulanıklık ve tam hareket.
  high,

  /// Sınırlı bulanıklık, hafif hareket.
  balanced,

  /// Bulanıklık kapalı, zemin animasyonu durur.
  batterySaver;

  /// Saklanan ada göre kalite; bilinmiyorsa `null`.
  static VisualQuality? tryParse(String? name) {
    for (final value in values) {
      if (value.name == name) return value;
    }
    return null;
  }
}

/// Kullanıcının görsel kalite tercihi (cihaz ayarı, `app_meta`).
///
/// Kayıtlı ad, [VisualQuality] adlarıyla aynıdır (`high`, `balanced`,
/// `batterySaver`); "Otomatik" `auto` olarak saklanır. Kayıt yoksa
/// [auto]'dur.
enum VisualQualityPreference {
  /// Cihazın performansına göre (varsayılan).
  auto,

  /// El ile Yüksek: azami kalite.
  high,

  /// El ile Dengeli.
  balanced,

  /// El ile Pil dostu.
  batterySaver;

  /// El ile seçilmiş kademe; Otomatik'te `null`.
  VisualQuality? get fixed => switch (this) {
    auto => null,
    high => VisualQuality.high,
    balanced => VisualQuality.balanced,
    batterySaver => VisualQuality.batterySaver,
  };

  /// Kademeyi el ile seçen tercih.
  static VisualQualityPreference of(VisualQuality quality) => switch (quality) {
    VisualQuality.high => high,
    VisualQuality.balanced => balanced,
    VisualQuality.batterySaver => batterySaver,
  };

  /// Saklanan ada göre tercih; bilinmiyorsa `null`.
  static VisualQualityPreference? tryParse(String? name) {
    for (final value in values) {
      if (value.name == name) return value;
    }
    return null;
  }
}

/// Avatar türü: karakter ya da amblem.
enum AvatarKind {
  /// İnsan karakteri.
  character,

  /// Projeye özgü amblem.
  emblem,
}

/// Yerleşik 16 avatar. [slug], `design/assets/avatars/<slug>.svg` dosya adıdır.
enum AvatarId {
  /// Dede.
  dede('dede', AvatarKind.character),

  /// Nine.
  nine('nine', AvatarKind.character),

  /// Erkek çocuk.
  erkekCocuk('erkek-cocuk', AvatarKind.character),

  /// Kıvırcık saçlı erkek.
  erkekKivircik('erkek-kivircik', AvatarKind.character),

  /// Sakallı erkek.
  erkekSakalli('erkek-sakalli', AvatarKind.character),

  /// Genç erkek.
  gencErkek('genc-erkek', AvatarKind.character),

  /// Genç kız.
  gencKiz('genc-kiz', AvatarKind.character),

  /// Başörtülü kadın.
  kadinBasortulu('kadin-basortulu', AvatarKind.character),

  /// Başörtülü kız.
  kizBasortulu('kiz-basortulu', AvatarKind.character),

  /// Saçlı kız.
  kizSacli('kiz-sacli', AvatarKind.character),

  /// Hatem (8 köşeli yıldız) amblemi.
  amblemHatem('amblem-hatem', AvatarKind.emblem),

  /// Hilal amblemi.
  amblemHilal('amblem-hilal', AvatarKind.emblem),

  /// Kandil amblemi.
  amblemKandil('amblem-kandil', AvatarKind.emblem),

  /// Kitap amblemi.
  amblemKitap('amblem-kitap', AvatarKind.emblem),

  /// Kubbe amblemi.
  amblemKubbe('amblem-kubbe', AvatarKind.emblem),

  /// Lale amblemi.
  amblemLale('amblem-lale', AvatarKind.emblem);

  const AvatarId(this.slug, this.kind);

  /// Dosya adı gövdesi ve profilde saklanan kimlik.
  final String slug;

  /// Karakter mi amblem mi.
  final AvatarKind kind;

  /// SVG dosya adı.
  String get fileName => '$slug.svg';

  /// Saklanan kimlikten avatar; bilinmiyorsa `null`.
  static AvatarId? tryParse(String? slug) {
    for (final value in values) {
      if (value.slug == slug) return value;
    }
    return null;
  }

  /// Yalnızca karakterler.
  static List<AvatarId> get characters =>
      values.where((a) => a.kind == AvatarKind.character).toList();

  /// Yalnızca amblemler.
  static List<AvatarId> get emblems =>
      values.where((a) => a.kind == AvatarKind.emblem).toList();
}

/// Avatarın kaynağı. Flutter tipi içermez; ilim_ui bunu çizime eşler.
sealed class AvatarSource {
  const AvatarSource();
}

/// Yerleşik avatar.
final class BuiltInAvatar extends AvatarSource {
  /// Yerleşik avatar kaynağı.
  const BuiltInAvatar(this.id);

  /// Avatar kimliği.
  final AvatarId id;

  @override
  bool operator ==(Object other) => other is BuiltInAvatar && other.id == id;

  @override
  int get hashCode => Object.hash(BuiltInAvatar, id);
}

/// Parçalardan kurulmuş (birleşik) avatar. İlim_ui bunu vektör olarak çizer;
/// kayıt ve çözümleme `StoredAvatar` içindedir (B6).
final class ComposedAvatar extends AvatarSource {
  /// Birleşik avatar kaynağı.
  const ComposedAvatar(this.spec);

  /// Gösterim için çözülmüş belirtim.
  final AvatarSpec spec;

  @override
  bool operator ==(Object other) =>
      other is ComposedAvatar && other.spec == spec;

  @override
  int get hashCode => Object.hash(ComposedAvatar, spec);
}

/// Görüntü baytlarıyla verilen avatar (Dal 2'de üretilen avatar için uzantı).
final class ImageAvatar extends AvatarSource {
  /// Kodlanmış görüntü baytlarından avatar.
  const ImageAvatar(this.bytes);

  /// Kodlanmış (PNG/JPEG/WebP) görüntü baytları.
  final Uint8List bytes;

  /// Aynı nesne ya da aynı baytlar eşit sayılır; böylece bir avatarı yeniden
  /// kurmak (ör. liste yeniden çizilirken) gereksiz görüntü çözmeye yol açmaz.
  @override
  bool operator ==(Object other) {
    if (other is! ImageAvatar) return false;
    if (identical(other.bytes, bytes)) return true;
    if (other.bytes.length != bytes.length) return false;
    for (var i = 0; i < bytes.length; i++) {
      if (other.bytes[i] != bytes[i]) return false;
    }
    return true;
  }

  /// Uzunluk ve ilk 16 bayttan hesaplanır (eşit baytlar için tutarlı, ucuz).
  @override
  int get hashCode =>
      Object.hash(ImageAvatar, bytes.length, Object.hashAll(bytes.take(16)));
}
