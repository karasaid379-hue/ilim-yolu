import 'package:material_ui/material_ui.dart';

import 'audio_services.dart';
import 'bootstrap.dart';
import 'online/online_modules.dart';

/// Dal 2 (çevrimiçi) giriş noktası: çevrimdışı uygulamaya çevrimiçi
/// anlama ve yapay zekâ avatarı modüllerini ekler. Sunucu adresi `--dart-define=SERVER_URL=...` ile
/// verilir; yoksa uygulama çevrimdışı giriş noktasıyla aynı davranır.
///
/// ```sh
/// cd apps/ilim_yolu
/// flutter run -t lib/main_online.dart --dart-define=SERVER_URL=http://10.0.2.2:8080/
/// ```
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final modules = await createOnlineModules();
  await bootstrap(modules: modules, audio: createDeviceAudio);
}
