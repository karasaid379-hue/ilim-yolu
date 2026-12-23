/// Cihazdaki veri ortamı: dizinler, uygulamayla gelen paket ve yedekleme.
library;

import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:ilim_offline_data/ilim_offline_data.dart';
import 'package:path_provider/path_provider.dart';

import 'trial_build.dart';

/// iOS tarafında dosyaları yedekten hariç tutan kanal.
const MethodChannel backupChannel = MethodChannel('ilim_yolu/yedek');

/// Uygulama destek klasörü altındaki `content/` ve `user/` ile veri ortamı.
///
/// Geliştirme paketi yalnızca release olmayan yapılarda kabul edilir;
/// [releaseMode] ve [ios] yalnızca testte verilir.
Future<OfflineDataEnvironment> openDeviceData({
  bool releaseMode = kReleaseMode,
  @visibleForTesting bool? ios,
}) async {
  final vault = await openDeviceVault();
  // Yarıda kalmış bir silme varsa önce tamamlanır.
  await vault.finishPending();
  if (kTrialBuild) debugPrint(kTrialBuildMarker);
  try {
    return await OfflineDataEnvironment.open(
      contentDirectory: Directory.fromUri(vault.root.uri.resolve('content/')),
      userDirectory: vault.userDirectory,
      readAsset: readBundledPack,
      allowDev: !releaseMode,
      allowTrial: kTrialBuild,
    );
  } finally {
    // Açılamayan veri de yedeğe girmemeli. Android'de yedekleme manifestte
    // bütünüyle kapalıdır.
    if (ios ?? Platform.isIOS) {
      await excludeFromBackup(backupExcludedDirectories(vault));
    }
  }
}

/// Uygulama destek klasöründeki kullanıcı verisi kasası.
Future<UserDataVault> openDeviceVault() async =>
    UserDataVault(await getApplicationSupportDirectory());

/// Yedekten hariç tutulan klasörler: içerik, canlı veri, eski kopya ve
/// silinmesi yarım kalanlar.
List<Directory> backupExcludedDirectories(UserDataVault vault) => [
  Directory.fromUri(vault.root.uri.resolve('content/')),
  vault.userDirectory,
  vault.oldDirectory,
  ...vault.pendingDirectories,
];

/// `assets/content/` altındaki dosya; uygulamayla gelmediyse null.
Future<Uint8List?> readBundledPack(String name) async {
  try {
    final data = await rootBundle.load('assets/content/$name');
    return data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
  } on FlutterError {
    return null;
  }
}

/// Var olan [directories] klasörlerini ve içindekileri iCloud ve bilgisayar
/// yedeğinden hariç tutar. Her açılışta çağrılır: yeniden yazılan dosya
/// işaretini kaybeder.
///
/// Hata atmaz: `openDeviceData` bunu `finally` içinde çağırır; buradaki bir
/// hata asıl açılış hatasının (ör. bozuk veri) yerine geçmemelidir.
Future<void> excludeFromBackup(List<Directory> directories) async {
  try {
    final paths = [
      for (final directory in directories)
        if (directory.existsSync()) ...[
          directory.path,
          for (final entry in directory.listSync()) entry.path,
        ],
    ];
    await backupChannel.invokeMethod<void>('haricTut', paths);
  } on MissingPluginException {
    // Kanal yalnızca iOS uygulamasında kayıtlıdır.
  } on PlatformException catch (error) {
    debugPrint('Yedekten hariç tutulamadı: ${error.code}');
  } on Object catch (error) {
    // İleti dosya yolu taşıyabilir; yalnızca tür yazılır.
    debugPrint('Yedekten hariç tutulamadı (${error.runtimeType})');
  }
}
