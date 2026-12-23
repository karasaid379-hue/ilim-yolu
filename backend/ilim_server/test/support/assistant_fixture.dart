import 'dart:io';

import 'package:ilim_online_contracts/ilim_online_contracts.dart';
import 'package:ilim_server/src/assistant/assistant_config.dart';
import 'package:ilim_server/src/assistant/assistant_runtime.dart';
import 'package:ilim_server/src/assistant/catalog/catalog_registry.dart';
import 'package:ilim_server/src/assistant/llm/llm_provider.dart';
import 'package:ilim_server/src/assistant/pipeline/request_context.dart';
import 'package:ilim_server/src/assistant/spend/spend_ledger.dart';
import 'package:ilim_server/src/assistant/spend/spend_watermark.dart';
import 'package:ilim_server/src/assistant/util/clock.dart';
import 'package:path/path.dart' as p;
import 'package:serverpod/serverpod.dart' show Session;

import 'paths.dart';

/// Testlerin geliştirici belirteci (gerçek bir sır değildir).
const String kTestDevToken = 'test-gelistirici-belirteci-0123456789abcdef';

/// Sentetik kurulum kimliği.
const String kTestInstallId = 'kurulum-test-000000000001';

/// Güncel katalog sürümü (assets/katalog/index.json).
Future<String> currentCatalogVersion() async {
  final root = await serverRoot();
  return CatalogRegistry.load(
    Directory(p.join(root.path, 'assets', 'katalog')),
  ).currentVersion;
}

/// Test kipinde, belirteçli bir Rehber çalışma zamanı kurar. Filigran
/// verilmezse bellekte tutulur.
Future<AssistantRuntime> buildTestRuntime({
  required LlmProvider provider,
  Map<String, String> env = const {},
  bool withToken = true,
  LedgerTier? tier,
  Clock clock = systemClock,
  MonotonicClock monotonic = monotonicNow,
  Session? restore,
  SpendWatermarkSink? watermarks,
}) async {
  final root = await serverRoot();
  return AssistantRuntime.create(
    config: AssistantConfig.parse(
      runMode: 'test',
      environment: {
        if (withToken) AssistantEnv.devAccessToken: kTestDevToken,
        ...env,
      },
      password: (_) => null,
    ),
    serverDirectory: root,
    password: (_) => null,
    watermarks: watermarks ?? MemorySpendWatermarkSink(),
    providerOverride: provider,
    tierOverride: tier,
    clock: clock,
    monotonic: monotonic,
    restore: restore,
  );
}

/// Sentetik istek.
AssistantParseRequest testRequest({
  required String catalogVersion,
  String text = 'ilmihalden 20 kolay soru',
  String installId = kTestInstallId,
  int disclosureVersion = kAssistantDisclosureVersion,
  String appVersion = '1.0.0',
  int intentSchemaVersion = 3,
}) => AssistantParseRequest(
  text: text,
  catalogVersion: catalogVersion,
  installId: installId,
  disclosureVersion: disclosureVersion,
  appVersion: appVersion,
  intentSchemaVersion: intentSchemaVersion,
);

/// Belirteçli çağrı bağlamı.
RequestContext testContext({
  String? devToken = kTestDevToken,
  bool hasUrlQuery = false,
  Set<String>? requestKeys,
  Set<String> extraParameters = const {},
  String remoteAddress = '203.0.113.10',
  List<String> forwardedFor = const [],
}) => RequestContext(
  devToken: devToken,
  hasUrlQuery: hasUrlQuery,
  requestKeys: requestKeys,
  extraParameters: extraParameters,
  remoteAddress: remoteAddress,
  forwardedFor: forwardedFor,
);
