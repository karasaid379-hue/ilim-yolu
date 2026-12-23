/// Bozuk bulunan kullanıcı verisinin işareti.
library;

import 'dart:io';

/// Büyük kayıt dosyası bir kez bozuk bulundu: sonraki her açılış, temiz çıkana
/// kadar dosyanın tamamını denetler (kısmi denetim bozukluğu görmeyebilir).
///
/// İşaret iki yerdedir: süreç içi bayrak (disk doluysa da çalışır) ve `user/`
/// klasörünün yanında, içi boş bir dosya. Kişisel veri taşımaz. Kayıtlar
/// kenara alınınca ya da kaldırılınca ve temiz bir tam denetimden sonra
/// kalkar.
final class UserDataSuspicion {
  /// [userDirectory] (`user/`) içindeki kayıtların işareti.
  UserDataSuspicion(Directory userDirectory)
    : directory = Directory.fromUri(
        userDirectory.absolute.uri.resolve('../$directoryName/'),
      );

  /// İşaret klasörünün adı.
  static const String directoryName = 'user_check';

  /// İşaret dosyasının adı.
  static const String fileName = 'full_check_required';

  static final Set<String> _flagged = {};

  /// İşaret klasörü; yedekten hariç tutulur.
  final Directory directory;

  File get _file => File.fromUri(directory.uri.resolve(fileName));

  /// Aynı klasör hangi yazımla (kısa ad, sembolik bağ) gelirse gelsin aynı
  /// bayrak.
  String get _key {
    final parent = directory.parent;
    try {
      return parent.resolveSymbolicLinksSync();
    } on FileSystemException {
      return parent.path;
    }
  }

  /// Tam denetim gerekiyor mu.
  bool get isSet => _flagged.contains(_key) || _file.existsSync();

  /// İşaretler. Dosya yazılamazsa süreç içi bayrak kalır; hata atmaz.
  void mark() {
    _flagged.add(_key);
    try {
      directory.createSync(recursive: true);
      _file.writeAsBytesSync(const [], flush: true);
    } on FileSystemException {
      // Bayrak bu süreçte yeter; sonraki tam denetim yeniden işaretler.
    }
  }

  /// İşareti kaldırır. Silinemezse sonraki açılış fazladan bir tam denetim
  /// yapar; hata atmaz.
  void clear() {
    _flagged.remove(_key);
    try {
      if (directory.existsSync()) directory.deleteSync(recursive: true);
    } on FileSystemException {
      // Zararsız: yalnız fazladan denetim.
    }
  }
}
