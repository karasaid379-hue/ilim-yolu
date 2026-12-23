import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:ilim_online_contracts/ilim_online_contracts.dart';
import 'package:ilim_server/src/assistant/assistant_runtime.dart';
import 'package:ilim_server/src/assistant/guard/inappropriate_filter.dart';
import 'package:ilim_server/src/assistant/llm/fake_llm_provider.dart';
import 'package:ilim_server/src/assistant/llm/llm_provider.dart';
import 'package:ilim_server/src/assistant/pipeline/request_context.dart';
import 'package:ilim_server/src/assistant/spend/spend_ledger.dart';
import 'package:ilim_server/src/assistant/spend/spend_watermark.dart';
import 'package:ilim_server/src/assistant/util/clock.dart';
import 'package:ilim_server/src/avatar/auth/caller_authorizer.dart';
import 'package:ilim_server/src/avatar/avatar_components.dart';
import 'package:ilim_server/src/avatar/avatar_config.dart';
import 'package:ilim_server/src/avatar/avatar_events.dart';
import 'package:ilim_server/src/avatar/avatar_runtime.dart';
import 'package:ilim_server/src/avatar/consent/consent_grant.dart';
import 'package:ilim_server/src/avatar/consent/consent_service.dart';
import 'package:ilim_server/src/avatar/consent/consent_store.dart';
import 'package:ilim_server/src/avatar/guard/avatar_text_guard.dart';
import 'package:ilim_server/src/avatar/limits/counter_store.dart';
import 'package:ilim_server/src/avatar/pipeline/avatar_admission.dart';
import 'package:path/path.dart' as p;

import 'assistant_fixture.dart';
import 'paths.dart';

/// Sentetik imza anahtarları (gerçek sır değildir).
const String kTestSigningKey = 'test-avatar-imza-anahtari-etkin-0123456789';

/// Anahtar değişimi testlerinin ikinci anahtarı.
const String kTestSigningKey2 = 'test-avatar-imza-anahtari-yeni-9876543210';

/// Sentetik sağlayıcı (`fake`).
const AvatarProviderInfo kTestProvider = AvatarProviderInfo(
  id: 'fake',
  displayName: 'Sahte sağlayıcı (geliştirme)',
);

/// Sunucunun uygunsuz sözcük listesiyle avatar metin koruması.
Future<AvatarTextGuard> buildAvatarTextGuard() async {
  final root = await serverRoot();
  return AvatarTextGuard(
    inappropriate: InappropriateFilter.load(
      File(p.join(root.path, 'assets', 'guard', 'uygunsuz-tr.txt')),
    ),
  );
}

/// Test kipinde avatar yapılandırması.
AvatarConfig testAvatarConfig({
  String runMode = 'test',
  Map<String, String> env = const {},
  Map<String, String> passwords = const {
    AvatarPasswords.consentSigningKey: kTestSigningKey,
  },
  bool withToken = true,
}) => AvatarConfig.parse(
  runMode: runMode,
  environment: {
    if (withToken) 'ASSISTANT_DEV_ACCESS_TOKEN': kTestDevToken,
    ...env,
  },
  password: (key) => passwords[key],
);

/// B1'in yetişkin yetkisinin yerine geçen sahte denetleyici: yaş yalnız
/// buradan gelir.
final class FakeEntitlementAuthorizer implements CallerAuthorizer {
  /// [subjectId] `null` ise yetki yok (18 altı ya da yaşı doğrulanmamış).
  FakeEntitlementAuthorizer({this.subjectId = 'yetiskin-1', this.sessionId});

  /// Yetkili kişi.
  String? subjectId;

  /// Oturum.
  String? sessionId;

  /// Çağrı sayısı.
  int calls = 0;

  @override
  bool get isProductionGrade => false;

  @override
  Future<AvatarCaller?> authorize({
    required RequestContext context,
    String? installId,
  }) async {
    calls++;
    final subject = subjectId;
    return subject == null
        ? null
        : AvatarCaller(subjectId: subject, sessionId: sessionId);
  }
}

/// Elle ilerletilen saat.
final class TestClock {
  /// Şimdiki an.
  DateTime now = DateTime.utc(2026, 12, 22, 12);

  /// Saat işlevi.
  DateTime call() => now;

  /// İlerletir.
  void advance(Duration by) => now = now.add(by);
}

/// Onay ve kabul bölümünün sahte saatli düzeneği.
final class AvatarHarness {
  AvatarHarness._(
    this.guard, {
    required this.config,
    required this.authorizer,
    required this.signingKey,
    required this.previousKey,
    required this.provider,
    required this.clock,
    required this.store,
    required this.events,
    required this.lines,
  });

  /// Kurar. [signingKey] `null` ise anahtar yoktur.
  static Future<AvatarHarness> create({
    AvatarConfig? config,
    CallerAuthorizer? authorizer,
    String? signingKey = kTestSigningKey,
    String? previousKey,
    AvatarProviderInfo? provider = kTestProvider,
    TestClock? clock,
    InMemoryConsentStore? store,
  }) async {
    final time = clock ?? TestClock();
    final lines = <String>[];
    return AvatarHarness._(
      await buildAvatarTextGuard(),
      config: config ?? testAvatarConfig(),
      authorizer: authorizer ?? FakeEntitlementAuthorizer(),
      signingKey: signingKey,
      previousKey: previousKey,
      provider: provider,
      clock: time,
      store: store ?? InMemoryConsentStore(clock: time.call),
      events: AvatarEventLog(sink: lines.add),
      lines: lines,
    );
  }

  final AvatarTextGuard guard;
  final AvatarConfig config;
  final CallerAuthorizer authorizer;
  final String? signingKey;
  final String? previousKey;
  final AvatarProviderInfo? provider;
  final TestClock clock;
  final InMemoryConsentStore store;
  final AvatarEventLog events;

  /// Olay defterinin yazdığı satırlar.
  final List<String> lines;

  late final ConsentGrantSigner? signer = signingKey == null
      ? null
      : ConsentGrantSigner(
          activeKey: signingKey!,
          previousKey: previousKey,
          clock: clock.call,
        );

  late final ConsentService consent = ConsentService(
    config: config,
    authorizer: authorizer,
    signer: signer,
    store: store,
    provider: provider,
    events: events,
  );

  late final AvatarAdmission admission = AvatarAdmission(
    consent: consent,
    guard: guard,
  );

  /// Güncel değerlerle kabul işlemi.
  AvatarConsentAcceptance acceptance({
    String installId = kTestInstallId,
    int disclosureVersion = kAvatarDisclosureVersion,
    int processingPolicyVersion = kAvatarProcessingPolicyVersion,
    String providerId = 'fake',
  }) => AvatarConsentAcceptance(
    disclosureVersion: disclosureVersion,
    processingPolicyVersion: processingPolicyVersion,
    providerId: providerId,
    installId: installId,
  );

  /// Geçerli bir yetki metni alır.
  Future<String> grant({String installId = kTestInstallId}) async {
    final result = await consent.grant(
      acceptance(installId: installId),
      testContext(),
    );
    return result.grant!;
  }

  /// Sentetik öneri isteği.
  AvatarSuggestRequest request(
    String grant, {
    String text = 'Kitap okurum, bahçeyle uğraşırım.',
    String installId = kTestInstallId,
    int disclosureVersion = kAvatarDisclosureVersion,
    int processingPolicyVersion = kAvatarProcessingPolicyVersion,
    int catalogVersion = 1,
  }) => AvatarSuggestRequest(
    text: text,
    kind: AvatarKindDto.character,
    catalogVersion: catalogVersion,
    disclosureVersion: disclosureVersion,
    processingPolicyVersion: processingPolicyVersion,
    consentGrant: grant,
    installId: installId,
  );

  /// Kabul bölümünü koşturur.
  Future<AvatarAdmissionResult> admit(
    AvatarSuggestRequest request, [
    RequestContext? context,
  ]) => admission.admit(request, context ?? testContext());
}

/// [body] sırasında stdout, stderr ve `print` çıktısını toplar.
Future<String> captureOutput(Future<void> Function() body) async {
  final buffer = StringBuffer();
  await IOOverrides.runZoned(
    () => runZoned(
      body,
      zoneSpecification: ZoneSpecification(
        print: (_, _, _, line) => buffer.writeln(line),
      ),
    ),
    stdout: () => _BufferStdout(buffer),
    stderr: () => _BufferStdout(buffer),
  );
  return buffer.toString();
}

final class _BufferStdout implements Stdout {
  _BufferStdout(this._buffer);

  final StringBuffer _buffer;

  @override
  Encoding encoding = utf8;

  @override
  String lineTerminator = '\n';

  @override
  void write(Object? object) => _buffer.write(object);

  @override
  void writeln([Object? object = '']) => _buffer.writeln(object);

  @override
  void writeAll(Iterable<dynamic> objects, [String sep = '']) =>
      _buffer.writeAll(objects, sep);

  @override
  void add(List<int> data) => _buffer.write(utf8.decode(data));

  @override
  void writeCharCode(int charCode) => _buffer.writeCharCode(charCode);

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

/// Sentetik kurulum kimlikleri (16+ karakter).
String testInstallId(int n) => 'kurulum-avatar-${'$n'.padLeft(10, '0')}';

/// Akıllı Rehber çalışma zamanıyla paylaşımlı tam avatar düzeneği.
final class AvatarStack {
  AvatarStack._({
    required this.assistant,
    required this.components,
    required this.runtime,
    required this.lines,
    required this.clock,
    required this.fake,
  });

  /// Kurar. [provider] verilmezse [fake] kullanılır; [withAssistant] yanlışsa
  /// Rehber çalışma zamanı yoktur.
  static Future<AvatarStack> create({
    LlmProvider? provider,
    CallerAuthorizer? authorizer,
    ConsentStore? consentStore,
    CounterStore? counterStore,
    Map<String, String> env = const {},
    Map<String, String> assistantEnv = const {},
    LedgerTier? tier,
    SpendWatermarkSink? watermarks,
    MonotonicClock monotonic = monotonicNow,
    bool withAssistant = true,
  }) async {
    final clock = TestClock();
    final lines = <String>[];
    final fake = FakeLlmProvider();
    final assistant = withAssistant
        ? await buildTestRuntime(
            provider: provider ?? fake,
            env: assistantEnv,
            tier: tier,
            watermarks: watermarks,
            clock: clock.call,
          )
        : null;
    final components = AvatarComponents.create(
      testAvatarConfig(env: env),
      authorizer: authorizer ?? FakeEntitlementAuthorizer(),
      consentStore: consentStore,
      counterStore: counterStore,
      clock: clock.call,
      events: AvatarEventLog(sink: lines.add),
    );
    final runtime = AvatarRuntime.create(
      components: components,
      assistant: assistant,
      serverDirectory: await serverRoot(),
      monotonic: monotonic,
    );
    runtime.pipeline.diagnostic = lines.add;
    return AvatarStack._(
      assistant: assistant,
      components: components,
      runtime: runtime,
      lines: lines,
      clock: clock,
      fake: fake,
    );
  }

  final AssistantRuntime? assistant;
  final AvatarComponents components;
  final AvatarRuntime runtime;

  /// Olay ve tanı satırları.
  final List<String> lines;
  final TestClock clock;
  final FakeLlmProvider fake;

  /// Güncel değerlerle yetki alır.
  Future<String> grant({String? installId}) async {
    final policy = await runtime.consent.policy(testContext());
    final result = await runtime.consent.grant(
      AvatarConsentAcceptance(
        disclosureVersion: policy.disclosureVersion,
        processingPolicyVersion: policy.processingPolicyVersion,
        providerId: policy.providerId,
        installId: installId ?? testInstallId(1),
      ),
      testContext(),
    );
    return result.grant!;
  }

  /// Bir öneri isteği; [grant] verilmezse yeni yetki alınır.
  Future<AvatarSuggestResponse> suggest({
    String text = 'Kitap okurum, bahçeyle uğraşırım.',
    String? grant,
    String? installId,
    AvatarKindDto kind = AvatarKindDto.character,
    int catalogVersion = 1,
    String remoteAddress = '203.0.113.10',
  }) async {
    final install = installId ?? testInstallId(1);
    final token = grant ?? await this.grant(installId: install);
    return runtime.pipeline.suggest(
      AvatarSuggestRequest(
        text: text,
        kind: kind,
        catalogVersion: catalogVersion,
        disclosureVersion: kAvatarDisclosureVersion,
        processingPolicyVersion: kAvatarProcessingPolicyVersion,
        consentGrant: token,
        installId: install,
      ),
      testContext(remoteAddress: remoteAddress),
    );
  }

  /// Bugünün avatar sayacı.
  Future<int> used(AvatarCounter counter) =>
      components.counterStore.usedToday(counter);
}
