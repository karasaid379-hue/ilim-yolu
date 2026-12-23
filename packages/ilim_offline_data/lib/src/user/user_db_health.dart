/// user.db açılamadığında nedenin ayrımı ve açılıştan önceki sağlık yoklaması.
library;

import 'dart:io';
import 'dart:isolate';

import 'package:drift/isolate.dart' show DriftRemoteException;
import 'package:sqlite3/sqlite3.dart';

import 'user_data_suspicion.dart';

/// Kullanıcı verisinin neden açılamadığı.
enum UserDataProblem {
  /// Dosya gerçekten bozuk (SQLite "corrupt" ya da "veritabanı değil", ya da
  /// `quick_check` hata bildiriyor). "Yeni başla" yalnız bu durumda sunulur.
  corrupt,

  /// Dosyayı uygulamanın daha yeni bir sürümü yazmış.
  newerVersion,

  /// Geçici ya da belirsiz sorun (kilit, dolu disk, izin, G/Ç). Veriye
  /// dokunulmaz.
  unavailable,
}

/// Kullanıcı verisi açılamadı.
final class UserDataException implements Exception {
  /// [problem] nedeniyle açılamadı.
  const UserDataException(this.problem);

  /// Neden.
  final UserDataProblem problem;

  @override
  String toString() => 'UserDataException(${problem.name})';
}

/// `SQLITE_CORRUPT` ve `SQLITE_NOTADB` birincil sonuç kodları.
const Set<int> _corruptCodes = {11, 26};

/// [error] hangi sınıfa girer. Yalnız SQLite'ın "bozuk" ya da "veritabanı
/// değil" dediği hata bozukluk sayılır; bilinmeyen her hata
/// [UserDataProblem.unavailable] olur, böylece veri yanlışlıkla kenara
/// alınmaz.
UserDataProblem classifyUserDataError(Object error) => switch (error) {
  UserDataException(:final problem) => problem,
  DriftRemoteException(:final remoteCause) => classifyUserDataError(
    remoteCause,
  ),
  SqliteException(:final resultCode) when _corruptCodes.contains(resultCode) =>
    UserDataProblem.corrupt,
  _ => UserDataProblem.unavailable,
};

/// Bu boya kadar olan dosya her açılışta, açılmadan önce baştan sona
/// denetlenir. Tam denetim dosyanın bütün sayfalarını okur; süresi boyla
/// uzar (ölçüm: `docs/arastirma/a7-performans.md`). 8 MB yaklaşık 1.800
/// turdur.
const int fullCheckLimitBytes = 8 * 1024 * 1024;

/// Büyük dosyada açılıştan önce denetlenen tablolar: ilk ekranın okuduğu,
/// geçmişle büyümeyen veriler.
const List<String> _startupTables = [
  'profiles',
  'profile_settings',
  'app_meta',
  'badges',
];

/// [file] açılmadan (göç çalışmadan) önce yoklanır. Dosya yoksa bir şey
/// yapmaz.
///
/// Dosya [currentVersion]'dan yeni bir sürümdeyse ya da bozuksa
/// [UserDataException] atar. Yoklama kendisi bir şey yazmaz; yarım kalmış bir
/// işlem varsa SQLite onu her açılışta olduğu gibi geri alır. Ayrı bir
/// isolate'te çalışır.
///
/// Dosya baştan sona denetlenir. Tek istisna [fullCheckLimit]'ten büyük,
/// göç beklemeyen, düzgün kapanmış ve daha önce bozuk bulunmamış
/// ([UserDataSuspicion]) dosyadır: ilk ekran beklemesin diye yalnız ilk
/// ekranın tabloları denetlenir. Bu denetim boş sayfa listesini ve iki kez
/// kullanılan sayfayı görmez; bu yüzden böyle bir dosya, tamamı
/// denetlenene kadar yazmaya kapalıdır (`UserDatabase.runFullCheck`).
Future<void> checkUserDatabase(
  File file, {
  required int currentVersion,
  int fullCheckLimit = fullCheckLimitBytes,
}) async {
  final suspicion = UserDataSuspicion(file.parent);
  if (!file.existsSync()) {
    suspicion.clear();
    return;
  }
  final path = file.path;
  final large = file.lengthSync() > fullCheckLimit;
  final partial =
      large &&
      // Yarım kalmış işlem (günlük dosyası) düzgün kapanmadığını gösterir.
      !File('$path-journal').existsSync() &&
      !suspicion.isSet;
  final problem = await Isolate.run(
    () => _probe(path, currentVersion, partial),
  );
  // Küçük dosya zaten her açılışta baştan sona denetlenir.
  if (problem == UserDataProblem.corrupt && large) suspicion.mark();
  if (problem != null) throw UserDataException(problem);
  if (!partial) suspicion.clear();
}

/// Tam denetimin sonucu: sorun yoksa [problem] `null`. Dosya okunamadıysa
/// (kilit, G/Ç) [UserDataProblem.unavailable] ve [errorType], hatanın türü;
/// ileti dosya yolu taşıyabildiği için verilmez.
typedef UserDataCheck = ({UserDataProblem? problem, String? errorType});

/// [file]'ın tam denetimi (`quick_check`), uygulama veritabanını okurken de
/// çalışabilir: ayrı bir isolate'te, salt okunur bir bağlantıyla. Hata atmaz.
Future<UserDataCheck> checkWholeUserDatabase(File file) async {
  final path = file.path;
  try {
    return await Isolate.run(() => _checkWhole(path));
  } on Object catch (error) {
    return (
      problem: UserDataProblem.unavailable,
      errorType: '${error.runtimeType}',
    );
  }
}

UserDataCheck _checkWhole(String path) {
  Database? database;
  try {
    database = sqlite3.open(path, mode: OpenMode.readOnly)
      ..execute('PRAGMA busy_timeout = 5000');
    return (problem: _quickCheck(database), errorType: null);
  } on SqliteException catch (error) {
    return (
      problem: classifyUserDataError(error),
      errorType: 'SqliteException ${error.extendedResultCode}',
    );
  } finally {
    database?.close();
  }
}

/// Bütün dosyanın ya da yalnız [table] tablosunun denetimi.
UserDataProblem? _quickCheck(Database database, [String? table]) {
  final check = database
      .select('PRAGMA quick_check(${table ?? 1})')
      .first
      .values
      .first;
  return check == 'ok' ? null : UserDataProblem.corrupt;
}

UserDataProblem? _probe(String path, int currentVersion, bool partial) {
  Database? database;
  try {
    database = sqlite3.open(path, mode: OpenMode.readWrite);
    final version =
        database.select('PRAGMA user_version').first.values.first! as int;
    // Yeni şema yoklanmaz: bu sürüm onu yorumlayamaz.
    if (version > currentVersion) return UserDataProblem.newerVersion;
    // Göç bütün satırları yeniden yazabilir: önce tamamı denetlenir.
    if (!partial || version < currentVersion) return _quickCheck(database);
    for (final table in _startupTables) {
      if (_quickCheck(database, table) case final problem?) return problem;
    }
    return null;
  } on SqliteException catch (error) {
    return classifyUserDataError(error);
  } finally {
    database?.close();
  }
}

/// Açılamayan [file] içinden okunabilen profil sayısı; okunamıyorsa 0. Dosya
/// salt okunur açılır; ad ya da başka içerik okunmaz.
int readableProfileCount(File file) {
  if (!file.existsSync()) return 0;
  Database? database;
  try {
    database = sqlite3.open(file.path, mode: OpenMode.readOnly);
    return database.select('SELECT count(*) FROM profiles').first.values.first!
        as int;
  } on SqliteException {
    return 0;
  } finally {
    database?.close();
  }
}
