import 'audio_services.dart';
import 'bootstrap.dart';

/// Dal 1 (çevrimdışı) giriş noktası: hiçbir modül kaydetmez. Ses, titreşim ve
/// sesli okuma cihazdaki gerçek servislerle kurulur; ağ gerekmez.
Future<void> main() => bootstrap(modules: const [], audio: createDeviceAudio);
