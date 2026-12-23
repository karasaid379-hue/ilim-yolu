/// Ebeveyn kapısından geçmesi gereken işlemler (Flutter'sız).
library;

/// Ebeveyn kapısından geçmesi gereken işlem.
///
/// Kapısız kalanlar: ilk profili oluşturma, açılışta son profilin
/// kendiliğinden açılması, ad, avatar, tema ve görünüm
/// (`docs/09-gizlilik-ve-magaza.md` §5).
enum ParentGateAction {
  /// İlk profilden sonraki her yeni profil.
  newProfile,

  /// Profil silme.
  deleteProfile,

  /// Yaş düzenleme.
  editAge,

  /// Etkin profilden başka bir profile geçiş (çocuk ↔ yetişkin dahil her
  /// geçiş).
  switchProfile,

  /// Okunamayan kayıtları kenara alıp boş kayıtla başlama.
  startFresh,

  /// Eski ya da okunamayan kayıtları bu cihazdan kaldırma.
  removeData,
}

/// Kapıdan geçildiğinin kanıtı (`ParentGatePassed`) kapının kendisindedir
/// (`parent_gate_dialog.dart`): kurucusu dışarıya kapalıdır, yalnızca kapı
/// üretir.
