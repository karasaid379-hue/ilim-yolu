import 'src/generated/serverpod.dart';

/// Sunucuyu başlatır.
///
/// Üretilen `Serverpod` sınıfı protokol ve uç noktalarla önceden bağlıdır.
/// Bulut depolama eklenmez: sunucu dosya saklamaz (çocuk gizliliği,
/// veri en aza indirme).
Future<void> run(List<String> args) async {
  final pod = Serverpod(args);
  await pod.start();
}
