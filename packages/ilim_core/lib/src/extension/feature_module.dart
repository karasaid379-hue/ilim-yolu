import '../assistant/intent_parser.dart';
import 'leaderboard_source.dart';
import 'module_context.dart';

/// Uygulamaya eklenebilen özellik modülünün saf çekirdek arayüzü.
abstract interface class FeatureModule {
  /// Modülün benzersiz kimliği.
  String get id;

  /// Modülün sağladığı sıralama kaynakları.
  List<LeaderboardSource> get leaderboardSources;

  /// Modülün Akıllı Rehber çözümleyicisi; yoksa null.
  IntentParser? get intentParser;

  /// Modülü başlatır.
  Future<void> init(ModuleContext context);
}
