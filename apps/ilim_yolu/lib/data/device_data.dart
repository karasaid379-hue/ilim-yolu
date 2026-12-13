/// Cihazdaki veri ortamı: dizinler, uygulamayla gelen paket ve yedekleme.
library;

import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:ilim_offline_data/ilim_offline_data.dart';
import 'package:path_provider/path_provider.dart';

/// iOS tarafında dosyaları yedekten hariç tutan kanal.
const MethodChannel backupChannel = MethodChannel('ilim_yolu/yedek');

/// Uygulama destek klasörü altındaki `content/` ve `user/` ile veri ortamı.
///
/// Geliştirme paketi yalnızca release olmayan yapılarda kabul edilir;
/// [releaseMode] yalnızca testte verilir.
Future<OfflineDataEnvironment> openDeviceData({
  bool releaseMode = kReleaseMode,
}) async {
  final support = await getApplicationSupportDirectory();
  final content = Directory.fromUri(support.uri.resolve('content/'));
  final user = Directory.fromUri(support.uri.resolve('user/'));
  final environment = await OfflineDataEnvironment.open(
    contentDirectory: content,
    userDirectory: user,
    readAsset: readBundledPack,
    allowDev: !releaseMode,
  );
  // Android'de yedekleme manifestte bütünüyle kapalıdır.
  if (Platform.isIOS) await excludeFromBackup([content, user]);
  return environment;
}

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
Future<void> excludeFromBackup(List<Directory> directories) async {
  final paths = [
    for (final directory in directories)
      if (directory.existsSync()) ...[
        directory.path,
        for (final entry in directory.listSync()) entry.path,
      ],
  ];
  try {
    await backupChannel.invokeMethod<void>('haricTut', paths);
  } on MissingPluginException {
    // Kanal yalnızca iOS uygulamasında kayıtlıdır.
  } on PlatformException catch (error) {
    debugPrint('Yedekten hariç tutulamadı: ${error.code}');
  }
}
