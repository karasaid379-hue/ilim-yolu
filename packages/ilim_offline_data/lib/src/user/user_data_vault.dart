/// Kullanıcı verisi klasörleri: açılamayan veriyi kenara alma ve silme.
library;

import 'dart:io';

import 'user_data_suspicion.dart';

/// Kenara alma ve silmenin ara adımları (kesinti testleri için).
enum VaultStep {
  /// Klasör silinecek ada taşındı, henüz silinmedi.
  markedForDeletion,

  /// Yarım kalmış bir silme şimdi tamamlanacak.
  finishingDeletion,
}

/// [root] (uygulama destek klasörü) altındaki `user/` (canlı veri) ve
/// `user_old/` (en çok bir eski kopya) klasörleri.
///
/// Veritabanı dosyası, günlüğü (`-journal`) ve varsa `-wal`/`-shm` hep aynı
/// klasördedir: klasörün yeniden adlandırılması tek adımdır, yarım kalamaz.
/// Silme önce klasörü `*.deleting` adına taşır; yarım kalırsa
/// [finishPending] sonraki açılışta tamamlar.
///
/// Klasörler yalnız veritabanları kapalıyken değiştirilir.
final class UserDataVault {
  /// Bir kasa. [checkpoint] yalnız testte verilir.
  UserDataVault(this.root, {this._checkpoint});

  /// Uygulama destek klasörü.
  final Directory root;

  final void Function(VaultStep step)? _checkpoint;

  static const String _deleting = '.deleting';

  /// Canlı veri.
  Directory get userDirectory => _directory('user');

  /// Eski kopya.
  Directory get oldDirectory => _directory('user_old');

  /// Canlı verinin "tam denetim gerekiyor" işareti.
  UserDataSuspicion get suspicion => UserDataSuspicion(userDirectory);

  /// Silinmeyi bekleyen (yarım kalmış) klasörler; var olmayabilirler.
  List<Directory> get pendingDirectories => [
    _directory('user$_deleting'),
    _directory('user_old$_deleting'),
  ];

  /// Eski kopya var mı: silinmesi yarım kalan eski kopya da sayılır.
  bool get hasOldCopy =>
      oldDirectory.existsSync() ||
      _directory('user_old$_deleting').existsSync();

  /// Kullanıcının kaldırabileceği eski veri var mı: eski kopya ya da silinmesi
  /// yarım kalan canlı veri.
  bool get hasRemovableData =>
      hasOldCopy || _directory('user$_deleting').existsSync();

  Directory _directory(String name) =>
      Directory.fromUri(root.uri.resolve('$name/'));

  /// Yarım kalan silmeleri tamamlar. Silinemeyen klasör bir sonraki açılışa
  /// kalır; hata atmaz.
  Future<void> finishPending() async {
    for (final name in ['user$_deleting', 'user_old$_deleting']) {
      try {
        await _finishDeleting(_directory(name));
      } on FileSystemException {
        // Sonraki açılışta yeniden denenir.
      }
    }
  }

  /// Canlı veriyi silmeden kenara alır; sonraki açılış boş bir veritabanı
  /// kurar.
  ///
  /// Eski bir kopya varsa [replaceOld] onayı zorunludur: önce o silinir, en
  /// çok bir kopya kalır. Onay yoksa [StateError] atar ve hiçbir şeye
  /// dokunmaz.
  Future<void> setAside({bool replaceOld = false}) async {
    await finishPending();
    if (!userDirectory.existsSync()) {
      suspicion.clear();
      return;
    }
    if (hasOldCopy) {
      if (!replaceOld) throw StateError('eski kopya var, onay gerekli');
      await discardOldCopy();
    }
    await userDirectory.rename(_path(oldDirectory));
    suspicion.clear();
  }

  /// Canlı veriyi kaldırır.
  Future<void> discardCurrent() async {
    await _discard(userDirectory, 'user$_deleting');
    suspicion.clear();
  }

  /// Eski kopyayı kaldırır.
  Future<void> discardOldCopy() => _discard(oldDirectory, 'user_old$_deleting');

  /// Eski kopyayı ve silinmesi yarım kalan verileri kaldırır. Canlı veriye
  /// (`user/`) dokunmaz. Kaldırılamayan olursa hata atar.
  Future<void> discardLeftovers() async {
    try {
      await discardOldCopy();
    } finally {
      await _finishDeleting(_directory('user$_deleting'));
    }
  }

  Future<void> _finishDeleting(Directory trash) async {
    if (!trash.existsSync()) return;
    _checkpoint?.call(VaultStep.finishingDeletion);
    await trash.delete(recursive: true);
  }

  // Önce önceki yarım silme tamamlanır: asıl klasör artık olmasa da veri
  // duruyorsa başarılı dönülmez.
  Future<void> _discard(Directory directory, String trashName) async {
    final trash = _directory(trashName);
    await _finishDeleting(trash);
    if (!directory.existsSync()) return;
    final moved = await directory.rename(_path(trash));
    _checkpoint?.call(VaultStep.markedForDeletion);
    await moved.delete(recursive: true);
  }

  // Sondaki ayraç, yeniden adlandırma hedefinde sorun çıkarır.
  static String _path(Directory directory) =>
      directory.uri.toFilePath().replaceAll(RegExp(r'[/\\]+$'), '');
}
