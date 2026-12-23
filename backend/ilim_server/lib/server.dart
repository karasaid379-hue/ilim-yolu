import 'dart:io';

import 'src/assistant/assistant_config.dart';
import 'src/assistant/assistant_runtime.dart';
import 'src/avatar/avatar_components.dart';
import 'src/avatar/avatar_config.dart';
import 'src/avatar/avatar_runtime.dart';
import 'src/generated/serverpod.dart';

/// Sunucuyu başlatır.
///
/// Üretilen `Serverpod` sınıfı protokol ve uç noktalarla önceden bağlıdır.
/// Bulut depolama eklenmez: sunucu dosya saklamaz (çocuk gizliliği,
/// veri en aza indirme).
///
/// Akıllı Rehber yapılandırması başlamadan önce doğrulanır; kilitlerden biri
/// tutmazsa (ör. staging'de ücretsiz Gemini katmanı, production'da Gemini ya
/// da kendi sunucumuzdaki model, herhangi bir uzak kipte Claude, uzak kipte
/// geliştirici belirteci ya da `https` olmayan model adresi) sunucu
/// **başlamaz** (ADR 0022 §6, ADR 0024 §10, ADR 0025, ADR 0026). Hata iletisi yalnız değer içermeyen kısa bir koddur.
///
/// Rehber varlıkları (katalog, istem, uygunsuz sözcük listesi) eksik ya da
/// bozuksa: staging/production'da sunucu başlamaz; geliştirme ve testte uç
/// `disabled` döner ve stderr'e kısa kod yazılır.
Future<void> run(List<String> args) async {
  final pod = Serverpod(args);
  final AssistantConfig config;
  try {
    config = AssistantConfig.parse(
      runMode: pod.runMode,
      environment: Platform.environment,
      password: caseTolerantPassword(pod.getPassword),
    );
  } on AssistantConfigException catch (e) {
    stderr.writeln('assistant_config_invalid: ${e.code}');
    exit(1);
  }
  // Yapay zekâ avatarı kilitleri (B6-D2): uzak kipte `AVATAR_ENABLED=true`,
  // uygun olmayan bileşen ya da kısa imza anahtarı varsa sunucu başlamaz.
  final AvatarComponents avatar;
  try {
    avatar = AvatarComponents.create(
      AvatarConfig.parse(
        runMode: pod.runMode,
        environment: Platform.environment,
        password: caseTolerantPassword(pod.getPassword),
      ),
    );
  } on AvatarConfigException catch (e) {
    stderr.writeln('avatar_config_invalid: ${e.code}');
    exit(1);
  }
  final fatal = AssistantRuntime.startupFailureIsFatal(pod.runMode);
  // Bakım rolü (göç uygulama) Rehber'i kurmaz; varlıkları da beklemez.
  final servesRequests = pod.config.role.name != 'maintenance';
  if (servesRequests) {
    try {
      AssistantRuntime.verifyAssets(pod.serverDirectory);
    } on Object {
      stderr.writeln('assistant_assets_invalid');
      if (fatal) exit(1);
    }
    // Avatar kataloğu yüklenemezse her kipte sunucu başlamaz (B6 plan §8.1).
    try {
      verifyAvatarAssets(pod.serverDirectory, avatar.events);
    } on AvatarConfigException catch (e) {
      stderr.writeln('avatar_config_invalid: ${e.code}');
      exit(1);
    }
  }
  await pod.start();

  // Rehber çalışma zamanı: bugünün sayaçları tablodan geri yüklenir. Kurulum
  // düşerse geliştirme/testte uç `disabled` döner; uzak kipte sunucu durur.
  if (pod.config.database != null && servesRequests) {
    final session = await pod.createSession(enableLogging: false);
    var installed = false;
    try {
      AssistantRuntime.install(
        await AssistantRuntime.create(
          config: config,
          serverDirectory: pod.serverDirectory,
          password: caseTolerantPassword(pod.getPassword),
          watermarks: DatabaseSpendWatermarkSink(pod),
          restore: session,
        ),
      );
      installed = true;
    } on Object {
      stderr.writeln('assistant_runtime_unavailable');
    } finally {
      await session.close();
    }
    if (!installed && fatal) {
      await pod.shutdown(exitProcess: false);
      exit(1);
    }
    AssistantRuntime.startBackground(pod);
  }

  // Avatar hattı Rehber'in sağlayıcısını ve harcama defterini paylaşır;
  // Rehber kurulamadıysa ya da sağlayıcısı yoksa uçlar `disabled` döner.
  if (servesRequests) {
    AvatarRuntime.install(
      AvatarRuntime.create(
        components: avatar,
        assistant: AssistantRuntime.current,
        serverDirectory: pod.serverDirectory,
      )..registerShutdown(pod),
    );
  }
}
