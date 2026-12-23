/// Veri ortamının tam denetimi.
library;

import '../offline_data_environment.dart';
import 'drift_round_repository.dart';
import 'user_database.dart' show UserDatabase;
import 'user_db_health.dart';

/// Büyük kayıt dosyasının ilk kareden sonraki tam denetimi.
extension UserDataFullCheck on OfflineDataEnvironment {
  UserDatabase? get _database => switch (rounds) {
    final DriftRoundRepository repository => repository.database,
    _ => null,
  };

  /// Açılışta dosyanın yalnız bir kısmı mı denetlendi: yazmalar
  /// [runFullCheck] temiz bitene kadar bekler.
  bool get awaitsFullCheck => _database?.awaitsFullCheck ?? false;

  /// Bkz. [UserDatabase.runFullCheck].
  Future<UserDataCheck> runFullCheck() =>
      _database?.runFullCheck() ??
      Future.value((problem: null, errorType: null));
}
