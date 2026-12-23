/// Avatar seçicisine sekme ekleyen özellik modülü arayüzü (B6-C4; ADR 0009
/// kalıbı).
library;

import 'package:flutter/widgets.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_ui/ilim_ui.dart';

/// Sekmeyi isteyen ekranın bağlamı.
@immutable
class AvatarTabRequest {
  /// Bağlam.
  const AvatarTabRequest({
    required this.age,
    required this.selected,
    required this.onSelected,
    this.profileId,
    this.profileKey,
  });

  /// Profilin yaşı; yeni profilde henüz yazılmamışsa `null`.
  ///
  /// Sekmenin kime gösterileceğine **modül** karar verir: yaş koşulu olan
  /// modül (ör. 18+ yapay zekâ, ADR 0023) yaş `null` ya da yetersizse `null`
  /// döndürür. Bu denetim sunucu yetkisinin yerine geçmez.
  final int? age;

  /// Düzenlenen profil; yeni profilde `null`.
  final int? profileId;

  /// Düzenlenen profilin modül anahtarı (`ModuleProfile.key` ile aynı biçim);
  /// yeni profilde `null`. Profile bağlı ayar tutan modül (ör. yapay zekâ
  /// onayı) bunu kullanır.
  final String? profileKey;

  /// Formda seçili avatar.
  final AvatarSource? selected;

  /// Sekme içeriği bir avatar seçince bildirir. Seçim yalnız forma yazılır;
  /// kayıt formdaki Kaydet ile olur.
  final ValueChanged<AvatarSource> onSelected;
}

/// Avatar seçicisine ek sekme ekleyebilen modül. `UiFeatureModule` uygulayan
/// bir modül bunu da uygular; Dal 1'de uygulayan yoktur, sekme görünmez.
abstract interface class AvatarTabModule {
  /// Sekme; bu istekte gösterilmeyecekse `null`.
  IyAvatarExtraTab? avatarTab(BuildContext context, AvatarTabRequest request);

  /// Sekme henüz gösterilemiyorsa (ör. profil kaydedilmemiş) yerine yazılacak
  /// açıklama; yoksa `null`. Yeni profil ekranı "Yakında" satırı yerine
  /// gösterir.
  String? avatarTabNote(BuildContext context, AvatarTabRequest request);
}
