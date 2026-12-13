import 'bootstrap.dart';

/// Dal 1 (çevrimdışı) giriş noktası: hiçbir modül kaydetmez.
Future<void> main() => bootstrap(modules: const []);
