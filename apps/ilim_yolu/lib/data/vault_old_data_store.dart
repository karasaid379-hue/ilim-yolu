/// Eski kayıt kopyasının cihaz klasörleri üzerindeki deposu.
library;

import 'package:flutter/foundation.dart';
import 'package:ilim_features/ilim_features.dart';
import 'package:ilim_offline_data/ilim_offline_data.dart';

/// [OldUserDataStore] uygulaması.
final class VaultOldDataStore implements OldUserDataStore {
  /// [vault] kasayı her işlemde yeniden verir.
  const VaultOldDataStore(this.vault);

  /// Kasa.
  final Future<UserDataVault> Function() vault;

  @override
  Future<bool> exists() async {
    try {
      return (await vault()).hasRemovableData;
    } on Object catch (error) {
      debugPrint('Eski kopya denetlenemedi (${error.runtimeType})');
      return false;
    }
  }

  @override
  Future<void> remove() async => (await vault()).discardLeftovers();
}
