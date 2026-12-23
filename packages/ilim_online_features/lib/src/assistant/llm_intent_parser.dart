/// Akıllı Rehber'in çevrimiçi anlaması: `IntentParser` uygulaması (B5;
/// ADR 0023, ADR 0024).
///
/// Akış:
/// 1. Kural ayrıştırıcısı her zaman çalışır (ham sonuç). Kural fetva,
///    kişisel veri ya da uygunsuz nedeniyle reddettiyse sunucu **hiç
///    çağrılmaz** ve kural reddi döner ([isRuleResultFinal]). Bilgi sorusu
///    ve konu dışı retlerinde akış sürer: model yalnız ret nedenini
///    değiştirebilir, ret geri alınmaz (ADR 0024 §8.10).
/// 2. Yerel kapı: profil yaşı 18+ ve kullanıcı onayı; değilse sunucu
///    **hiç çağrılmaz**. Onay her okunuşta yaşa göre yeniden denetlenir;
///    cihazdaki yaşı 18'in altına düşen profillerin onayı silinir.
/// 2a. Çocuk işareti (ADR 0023, 2026-12-20): yazan kendisinin 18 yaşından
///    küçük olduğunu söylüyorsa ("8 yaşındayım", "3. sınıftayım") politika
///    dahil **hiçbir ağ çağrısı yapılmaz**; kural sonucu birebir döner ve
///    Rehber kartının altına [AssistantNote.childSignal] notu iletilir
///    ([parseWithNotes]). Kural reddinde de not iletilir. Ayar açık kalır;
///    sayaç, log, profil işareti ya da sunucu bildirimi yoktur.
/// 3. İstemci temizleyicisi; çağrı engellenirse kural sonucu. Engelin nedeni
///    kişisel veriyse ve kural isteği anlamadıysa `refuse`/`personal_data`
///    ([resultWhenBlocked], ADR 0024 §8.9).
/// 4. Sunucu politikası (önbellekli); dar olan kural uygulanır.
/// 5. Uç çağrısı (yeniden deneme yok). Politika ve uç çağrısı **toplam 4 sn**
///    bütçeyi paylaşır: süre `parse` başında tek `Stopwatch` ile ölçülür,
///    her çağrıya kalan süre verilir; kalan süre [minCallBudget]'ten azsa
///    sunucuya gidilmez.
/// 6. `ok` ise model niyeti istemcide yeniden doğrulanır ve kural sonucuyla
///    alan bazında birleştirilir ([IntentMerger]).
///
/// Sunucunun `ok` dışındaki her durumunda, her hata ve zaman aşımında
/// `RuleBasedIntentParser` sonucu **birebir** döner. Kullanıcıya hata
/// metni gösterilmez. Metin saklanmaz ve loglanmaz; "Yanlış anladı"
/// bildiriminde metin yoktur.
///
/// Onaylanan bilgilendirme sürümü sunucununkinden eskiyse ya da onaylanan
/// sağlayıcının adı sunucunun bildirdiği sağlayıcı adıyla eşleşmiyorsa
/// (sağlayıcı adı saklanmamış eski kayıt dahil; yönetici kararı 2026-12-20)
/// ayar kapatılır ve ayrıştırma isteği gönderilmez (onay geçersizdir,
/// ADR 0023 §2); kullanıcı ayarlardan yeni bilgilendirmeyi onaylayarak
/// yeniden açar.
///
/// Geliştirici önizlemesi ([trace] açıkken, yalnız debug): son çözümlemenin
/// temiz metni, model niyeti, doğrulama ve alan kaynakları bellekte tutulur
/// ([lastTrace]); hiçbir yere yazılmaz.
library;

import 'dart:convert';

import 'package:flutter/foundation.dart' show kDebugMode;

import 'package:ilim_features/module_api.dart';
import 'package:ilim_online_contracts/ilim_online_contracts.dart';
import 'package:ilim_online_data/ilim_online_data.dart';

import 'online_profile.dart';

/// Çevrimiçi anlama ayrıştırıcısı.
final class LlmIntentParser
    implements ProfileAwareIntentParser, NoteAwareIntentParser {
  /// Bir ayrıştırıcı oluşturur. [now] yalnız bildirim günü içindir.
  /// [profile] verilmezse uygulama [attachProfiles] ile bağlar; bağlanana
  /// dek sunucu çağrılmaz. [disclosedProviders] verilmezse yapıya göre
  /// izin listesi kullanılır ([clientDisclosedProviders], `kDebugMode`).
  LlmIntentParser({
    required this.api,
    required this.store,
    required this.appVersion,
    this._profile,
    RuleBasedIntentParser? rules,
    this.merger = const IntentMerger(),
    this.policyTtl = const Duration(minutes: 10),
    this.trace = false,
    DateTime Function()? now,
    Stopwatch Function()? stopwatch,
    Set<String>? disclosedProviders,
  }) : rules = rules ?? RuleBasedIntentParser(),
       disclosedProviders =
           disclosedProviders ?? clientDisclosedProviders(debug: kDebugMode),
       _now = now ?? DateTime.now,
       _newStopwatch = stopwatch ?? Stopwatch.new,
       _clock = (stopwatch ?? Stopwatch.new)()..start();

  /// Bir `parse` çağrısının sunucuya ayrılan toplam süresi (politika + uç).
  static const Duration totalBudget = AssistantApi.timeout;

  /// Bir sunucu çağrısını başlatmak için gereken en az kalan süre.
  static const Duration minCallBudget = Duration(milliseconds: 800);

  /// Ayrıştırıcı kimliği (Dal 1 denetleyicisi bu kimlikte sonucu yeniden
  /// doğrular: `checkParseResult`).
  static const String parserId = 'llm';

  /// Uç çağrıları.
  final AssistantApi api;

  /// Profil ayarları ve kurulum kimliği.
  final OnlineAssistSettingsStore store;

  OnlineProfileReader? _profile;

  /// Uygulama sürümü.
  final String appVersion;

  /// Kural ayrıştırıcısı.
  final RuleBasedIntentParser rules;

  /// Birleştirici.
  final IntentMerger merger;

  /// Sunucu politikasının önbellek süresi.
  final Duration policyTtl;

  /// Geliştirici önizlemesi için iz tutulur mu (yalnız debug).
  final bool trace;

  /// Son çözümlemenin izi ([trace] kapalıysa hep null).
  LlmParseTrace? lastTrace;

  /// İstemcinin bilgilendirmesinde adı geçebilen sağlayıcılar.
  final Set<String> disclosedProviders;

  final DateTime Function() _now;
  final Stopwatch Function() _newStopwatch;
  final Stopwatch _clock;
  final Expando<String> _catalogVersions = Expando();
  AssistantPolicy? _policy;
  Duration? _policyAt;

  @override
  String get id => parserId;

  @override
  void attachProfiles(ModuleProfileReader profiles) {
    _profile = () async {
      final active = profiles.activeProfile();
      if (active == null) return null;
      return OnlineProfile(
        profileKey: active.key,
        age: active.age,
        deviceProfileNames: await profiles.deviceProfileNames(),
        deviceProfiles: [
          for (final p in await profiles.deviceProfiles())
            (profileKey: p.key, age: p.age),
        ],
      );
    };
  }

  /// Son çözümlemenin alan kaynakları (yalnız geliştirici önizlemesi).
  Map<IntentField, FieldSource>? lastSources;

  @override
  Future<IntentParseResult> parse(String text, IntentContext context) async =>
      (await parseWithNotes(text, context)).result;

  @override
  Future<NotedParseResult> parseWithNotes(
    String text,
    IntentContext context,
  ) async {
    final budget = _newStopwatch()..start();
    final rule = rules.parseText(text, context.catalog);
    lastSources = null;
    lastTrace = null;
    final trace = this.trace ? _TraceBuilder() : null;
    final notes = <AssistantNote>{};
    try {
      final result =
          await _online(text, context, rule, trace, budget, notes) ?? rule;
      trace?.result = result;
      return NotedParseResult(result, notes: notes);
    } on Object catch (error) {
      // Metin ve ayrıntı loglanmaz; kural sonucu birebir.
      trace
        ?..outcome = 'error:${error.runtimeType}'
        ..result = rule;
      return NotedParseResult(rule, notes: notes);
    } finally {
      if (trace != null) lastTrace = trace.build();
    }
  }

  Future<IntentParseResult?> _online(
    String text,
    IntentContext context,
    IntentParseResult rule,
    _TraceBuilder? trace,
    Stopwatch budget,
    Set<AssistantNote> notes,
  ) async {
    // Yalnız cihazda, evet/hayır; metin ya da eşleşen parça tutulmaz.
    final childSignal = hasChildSignal(text);

    // 1. Kuralın kesin reddinde sağlayıcıya gidilmez (ADR 0024 §8.10).
    // Çocuk işaretinde not için yerel kapıya yine bakılır (ağ yok).
    if (isRuleResultFinal(rule) && !childSignal) {
      trace?.outcome = 'ruleRefused';
      return null;
    }

    // 2. Yerel kapı (sunucu çağrılmadan).
    final reader = _profile;
    final who = reader == null ? null : await reader();
    if (who == null) {
      trace?.outcome = 'noProfile';
      return null;
    }
    // Yaşı 18'in altına düşen (etkin olmayan dahil) profillerin onayı silinir.
    await OnlineAssistPolicy.revokeIneligible(store, who.deviceProfiles);
    final stored = await store.read(who.profileKey);
    if (OnlineAssistPolicy.mustRevoke(age: who.age, settings: stored)) {
      await store.disable(who.profileKey);
      trace?.outcome = 'revoked';
      return null;
    }
    final settings = stored;
    final local = OnlineAssistPolicy.localDecision(
      age: who.age,
      settings: settings,
    );
    if (!local.isAllowed) {
      trace?.outcome = 'local:${local.denial!.name}';
      return null;
    }

    // 2a. Çocuk işareti: politika dahil hiçbir ağ çağrısı yok; kural sonucu
    // ve kartın altında not. Hiçbir şey kaydedilmez.
    if (childSignal) {
      notes.add(AssistantNote.childSignal);
      trace?.outcome = 'scrub:${ScrubBlockReason.childSignal.name}';
      return null;
    }

    // 3. Temizleyici.
    final catalog = context.catalog;
    final scrubbed = PiiScrubber.forCatalog(
      catalog,
      profileNames: who.deviceProfileNames,
    ).scrub(text);
    if (scrubbed is! ScrubClean) {
      final reason = (scrubbed as ScrubBlocked).reason;
      if (reason == ScrubBlockReason.childSignal) {
        notes.add(AssistantNote.childSignal);
      }
      trace?.outcome = 'scrub:${reason.name}';
      return resultWhenBlocked(rule, reason);
    }
    trace?.cleanText = scrubbed.text;

    // 4. Sunucu politikası: dar olan. Toplam bütçeden kalan süreyle.
    Duration? remaining() {
      final left = totalBudget - budget.elapsed;
      return left < minCallBudget ? null : left;
    }

    final policy = await _serverPolicy(remaining);
    final decision = OnlineAssistPolicy.decide(
      age: who.age,
      settings: settings,
      server: policy,
      providers: disclosedProviders,
    );
    if (!decision.isAllowed) {
      // Sunucunun bilgilendirmesi onaylanandan yeniyse ya da sunucunun
      // sağlayıcısı onaylanan sağlayıcı değilse onay eskimiştir: ayar kapanır
      // (ADR 0023 §2). İstemci sunucunun metnini gösteremiyorsa
      // (disclosureUnsupported) sunucuya yine gidilmez; onay o sunucuyu
      // kapsamıyorsa yine kapanır.
      final outdated =
          decision.denial == OnlineAssistDenial.disclosureOutdated ||
          (decision.denial == OnlineAssistDenial.disclosureUnsupported &&
              policy != null &&
              !OnlineAssistPolicy.consentMatches(settings, policy));
      if (outdated) await store.disable(who.profileKey);
      trace?.outcome = 'policy:${decision.denial!.name}';
      return null;
    }

    // 5. Uç çağrısı.
    final catalogVersion = _catalogVersions[catalog] ??= catalogVersionOf(
      catalog,
    );
    final left = remaining();
    if (left == null) {
      trace?.outcome = 'budget';
      return null;
    }
    final call = await api.parse(
      AssistantParseRequest(
        text: scrubbed.text,
        catalogVersion: catalogVersion,
        installId: await store.installId(),
        disclosureVersion: settings.acceptedDisclosureVersion,
        appVersion: appVersion,
        intentSchemaVersion: kIntentSchemaVersion,
      ),
      limit: left,
    );
    if (call is! AssistantCallOk<AssistantParseResponse>) {
      trace?.outcome =
          'call:${(call as AssistantCallFailed<AssistantParseResponse>).failure.name}';
      return null;
    }
    final response = call.value;
    if (response.status == AssistantParseStatus.disclosureOutdated) {
      _policy = null; // Yeni bilgilendirme sürümü için politika tazelenir.
      await store.disable(who.profileKey);
    }
    trace?.outcome = 'status:${response.status.name}';
    if (assistantStatusFallsBack(response.status)) return null;
    final intentJson = response.intentJson;
    trace?.modelIntentJson = intentJson;
    if (intentJson == null ||
        response.intentSchemaVersion != kIntentSchemaVersion) {
      trace?.outcome = 'schemaMismatch';
      return null;
    }

    // 6. İstemcide yeniden doğrulama ve birleştirme.
    final validation = IntentValidator(catalog)
        .validate(jsonDecode(intentJson), source: IntentSource.llm);
    trace?.validation = switch (validation) {
      IntentAccepted() => 'accepted',
      IntentRejected(:final errors) => [
        for (final e in errors) e.code.name,
      ].join(', '),
    };
    if (validation is! IntentAccepted) return null;
    final outcome = merger.mergeText(
      text,
      rules: rules,
      rule: rule,
      model: validation.result,
      context: context,
    );
    lastSources = outcome.sources;
    trace
      ?..sources = outcome.sources
      ..usedModel = outcome.usedModel;
    final merged = outcome.result;
    if (merged is! Parsed || !outcome.usedModel) return merged;
    return Parsed(
      intent: merged.intent,
      source: merged.source,
      requestedCount: merged.requestedCount,
      reportMisunderstanding: _reporter(response, intentJson),
    );
  }

  /// "Yanlış anladı": yükte kullanıcı metni, profil ve kurulum bilgisi yok.
  Future<void> Function()? _reporter(
    AssistantParseResponse response,
    String intentJson,
  ) {
    final id = response.parseRequestId;
    final prompt = response.promptVersion;
    final model = response.modelId;
    if (id == null || prompt == null || model == null) return null;
    return () async {
      await api.report(
        MisunderstandingReport(
          parseRequestId: id,
          intentJson: intentJson,
          promptVersion: prompt,
          intentSchemaVersion: kIntentSchemaVersion,
          modelId: model,
          appVersion: appVersion,
          reportedAt: utcDayOf(_now()),
        ),
      );
    };
  }

  Future<AssistantPolicy?> _serverPolicy(Duration? Function() remaining) async {
    final cached = _policy;
    final at = _policyAt;
    if (cached != null && at != null && _clock.elapsed - at < policyTtl) {
      return cached;
    }
    final left = remaining();
    if (left == null) return null;
    final result = await api.policy(limit: left);
    if (result is! AssistantCallOk<AssistantPolicy>) return null;
    _policy = result.value;
    _policyAt = _clock.elapsed;
    return result.value;
  }
}

/// Geliştirici önizlemesi için son çözümlemenin izi (yalnız debug, bellekte).
final class LlmParseTrace {
  /// Bir iz oluşturur.
  const LlmParseTrace({
    required this.outcome,
    required this.cleanText,
    required this.modelIntentJson,
    required this.validation,
    required this.sources,
    required this.usedModel,
    required this.resultJson,
  });

  /// Akışın nerede bittiği (makine etiketi, ör. `status:ok`,
  /// `local:underAge`).
  final String outcome;

  /// Temizleyiciden geçen metin; temizleyiciye ulaşılmadıysa null.
  final String? cleanText;

  /// Sunucunun döndürdüğü niyet JSON'u.
  final String? modelIntentJson;

  /// İstemci doğrulaması: `accepted` ya da hata kodları.
  final String? validation;

  /// Alan başına kaynak.
  final Map<IntentField, FieldSource>? sources;

  /// Model sonucu kullanıldı mı.
  final bool usedModel;

  /// Karta giden sonucun niyet JSON'u.
  final String resultJson;

  /// Değer yazılmaz (log güvenliği).
  @override
  String toString() => 'LlmParseTrace';
}

final class _TraceBuilder {
  String outcome = 'merged';
  String? cleanText;
  String? modelIntentJson;
  String? validation;
  Map<IntentField, FieldSource>? sources;
  bool usedModel = false;
  IntentParseResult? result;

  LlmParseTrace build() => LlmParseTrace(
    outcome: outcome,
    cleanText: cleanText,
    modelIntentJson: modelIntentJson,
    validation: validation,
    sources: sources,
    usedModel: usedModel,
    resultJson: result == null ? '' : jsonEncode(result!.toIntentJson()),
  );
}
