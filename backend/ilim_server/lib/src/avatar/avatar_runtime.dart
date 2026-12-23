/// Yapay zekâ avatarı çalışma zamanı (B6-D6; plan §8.2).
///
/// Sunucu başlarken (`server.dart`) bir kez kurulur. Sağlayıcı örneği ve
/// harcama defteri Akıllı Rehber çalışma zamanından alınır; sağlayıcı yoksa
/// özellik kapalıdır. Testler kendi parçalarıyla [install] eder.
library;

import 'dart:io';
import 'dart:math';

import 'package:ilim_core/ilim_core.dart';
import 'package:serverpod/serverpod.dart';

import '../assistant/assistant_runtime.dart';
import '../assistant/guard/inappropriate_filter.dart';
import '../assistant/llm/anthropic_provider.dart';
import '../assistant/prompt/prompt_template.dart';
import '../assistant/util/clock.dart';
import 'avatar_components.dart';
import 'avatar_config.dart';
import 'avatar_events.dart';
import 'consent/consent_service.dart';
import 'guard/avatar_text_guard.dart';
import 'output/avatar_schema.dart';
import 'pipeline/avatar_admission.dart';
import 'pipeline/avatar_pipeline.dart';
import 'prompt/avatar_prompt.dart';

String _path(Directory server, List<String> parts) =>
    [server.path, ...parts].join(Platform.pathSeparator);

PromptTemplate _loadTemplate(Directory server) => PromptTemplate.load(
  Directory(_path(server, ['prompts'])),
  kAvatarPromptVersion,
);

InappropriateFilter _loadFilter(Directory server) => InappropriateFilter.load(
  File(_path(server, ['assets', 'guard', 'uygunsuz-tr.txt'])),
);

/// Desteklenen her katalog sürümünü, istemi ve uygunsuz sözcük listesini
/// yükleyerek denetler. Eksik ya da bozuksa olayı kaydeder ve
/// [AvatarConfigException] fırlatır: sunucu başlamaz (plan §8.1).
void verifyAvatarAssets(
  Directory serverDirectory,
  AvatarEventLog events, {
  AvatarCatalog? Function(int version) catalogFor = AvatarCatalog.forVersion,
}) {
  try {
    for (final version in kSupportedAvatarCatalogVersions) {
      final catalog = catalogFor(version);
      if (catalog == null) throw StateError('katalog yok');
      for (final kind in AvatarKind.values) {
        buildAvatarResponseSchema(kind, catalog);
        AvatarPromptBuilder.renderCatalog(kind, catalog);
      }
    }
    _loadTemplate(serverDirectory);
    _loadFilter(serverDirectory);
  } on Object {
    events.operation(AvatarOperationError.catalogLoadFailed);
    throw const AvatarConfigException('catalog_load_failed');
  }
}

/// Kurulmuş avatar hattı.
final class AvatarRuntime {
  AvatarRuntime._({
    required this.components,
    required this.consent,
    required this.pipeline,
    required this.onClose,
  });

  /// Parçaları birbirine bağlar. [assistant] yoksa ya da sağlayıcısı yoksa
  /// özellik kapalıdır (`disabled`).
  factory AvatarRuntime.create({
    required AvatarComponents components,
    required AssistantRuntime? assistant,
    required Directory serverDirectory,
    Random? random,
    MonotonicClock monotonic = monotonicNow,
  }) {
    final shared = assistant?.pipeline.provider;
    AvatarBackend? backend;
    var onClose = _nothing;
    if (assistant != null && shared != null) {
      // Göreve göre yalnız `max_tokens` ve bağlantı süresi değişir.
      final task = shared is AnthropicProvider
          ? shared.forTask(
              maxOutputTokens: AvatarLimits.maxOutputTokens,
              connectTimeout: AvatarLimits.connectTimeout,
            )
          : shared;
      if (task is AnthropicProvider) onClose = task.close;
      backend = AvatarBackend(
        provider: task,
        ledger: assistant.pipeline.ledger,
        extendLease: (estimate, maxOutputTokens) =>
            assistant.pipeline.extendSpendLease(
              estimate,
              maxOutputTokens: maxOutputTokens,
            ),
      );
    }
    final consent = ConsentService(
      config: components.config,
      authorizer: components.authorizer,
      signer: components.signer,
      store: components.consentStore,
      provider: shared == null
          ? null
          : AvatarProviderInfo(
              id: shared.id,
              displayName: shared.displayName,
            ),
      events: components.events,
    );
    final admission = AvatarAdmission(
      consent: consent,
      guard: AvatarTextGuard(inappropriate: _loadFilter(serverDirectory)),
    );
    return AvatarRuntime._(
      components: components,
      consent: consent,
      pipeline: AvatarPipeline(
        admission: admission,
        components: components,
        backend: backend,
        prompts: AvatarPromptBuilder(
          _loadTemplate(serverDirectory),
          random: random,
        ),
        monotonic: monotonic,
      ),
      onClose: onClose,
    );
  }

  /// Sınırlayıcılar, depolar ve olay defteri.
  final AvatarComponents components;

  /// Politika, onay ve iptal.
  final ConsentService consent;

  /// Öneri hattı.
  final AvatarPipeline pipeline;

  /// Avatarın kendi açtığı kaynakları kapatan işlev.
  final void Function() onClose;

  static void _nothing() {}

  static AvatarRuntime? _current;

  /// Etkin çalışma zamanı; yoksa uçlar `disabled` döner.
  static AvatarRuntime? get current => _current;

  /// Çalışma zamanını yerleştirir (sunucu başlangıcı ve testler).
  static void install(AvatarRuntime? runtime) => _current = runtime;

  /// Kapanış görevinin kimliği.
  static const String shutdownTaskId = 'avatar_close';

  /// Avatarın kendi açtığı kaynakları kapatır. Paylaşılan sağlayıcıya
  /// dokunmaz.
  void close() => onClose();

  /// Kapanışta [close] çağrılsın.
  void registerShutdown(Serverpod pod) {
    pod.experimental.shutdownTasks
      ..removeTask(shutdownTaskId)
      ..addTask(shutdownTaskId, () async => close());
  }
}
