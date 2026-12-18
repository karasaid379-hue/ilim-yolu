import 'dart:io';
import 'dart:isolate';

/// Test dosyalarının çalışma dizininden bağımsız yol çözümü.
///
/// `dart test` içinde `Platform.script` güvenilir değildir; paket URI'si
/// `Isolate.resolvePackageUri` ile çözülür.
Future<Directory> packageRoot(String packageName, String libraryFile) async {
  final uri = await Isolate.resolvePackageUri(
    Uri.parse('package:$packageName/$libraryFile'),
  );
  if (uri == null) {
    throw StateError('Paket çözülemedi: $packageName');
  }
  // <kök>/lib/<libraryFile> -> <kök>
  return File.fromUri(uri).parent.parent;
}

/// `backend/ilim_server` klasörü.
Future<Directory> serverRoot() => packageRoot('ilim_server', 'server.dart');

/// `packages/ilim_core` klasörü (path bağımlılığı olduğu için gerçek konum).
Future<Directory> ilimCoreRoot() => packageRoot('ilim_core', 'ilim_core.dart');
