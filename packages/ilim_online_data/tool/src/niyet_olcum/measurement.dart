/// Satır başına ölçüm: kural, ham YZ ve birleşik sonuç (B5 görev 43).
///
/// Akış uygulamadaki `LlmIntentParser` ile aynıdır, yalnız yerel kapı
/// (yaş ve onay) yoktur:
/// 1. `RuleBasedIntentParser` (kural sütunu).
/// 2. İstemci temizleyicisi (`PiiScrubber.forCatalog`, profil adı yok);
///    engellenirse sağlayıcı çağrılmaz; birleşik sonuç uygulamadaki gibi
///    `resultWhenBlocked` ile bulunur.
/// 3. Sağlayıcı (sahte ya da sunucu). Sunucu kendi korumasını uygular.
/// 4. `ok` ise model niyeti istemcide `IntentValidator` ile doğrulanır (ham
///    YZ sütunu) ve `IntentMerger` ile birleştirilir (birleşik sütun).
///    Aksi hâlde birleşik sonuç kural sonucudur.
///
/// Uygulama kuralın kesin reddinde (`isRuleResultFinal`: fetva, kişisel veri,
/// uygunsuz) sunucuya hiç gitmez. Araç ham YZ sütununu ölçmek için o satırları
/// da gönderir, ama birleşik sütunda kural reddini yazar. Bilgi sorusu ve konu
/// dışı retlerinde uygulama da modele sorar; ret geri alınmaz, yalnız nedeni
/// değişebilir. Birleşik sütun kullanıcının gördüğü sonuçtur.
///
/// Gemini anahtarı bu araçta yoktur: gerçek ölçüm sunucu üzerinden yapılır
/// ve sunucu anahtarı kendi ortamından okur. Araç yalnız geliştirme
/// erişim belirtecini (`ASSISTANT_DEV_ACCESS_TOKEN`) başlıkta gönderir.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_online_contracts/ilim_online_contracts.dart';
import 'package:ilim_online_data/ilim_online_data.dart';

import 'eval_set.dart';

/// Sağlayıcı yanıtı (sunucu yanıtının ölçüm için gereken kısmı).
final class ProviderReply {
  /// Bir yanıt oluşturur.
  const ProviderReply({
    this.status,
    this.failure,
    this.intentJson,
    this.intentSchemaVersion = kIntentSchemaVersion,
    this.providerId,
    this.modelId,
    this.promptVersion,
    this.requestSettings,
    this.costMicroUsd,
  });

  /// Sunucu durumu; çağrı düştüyse null.
  final AssistantParseStatus? status;

  /// Çağrı hatası (zaman aşımı, ağ …); yanıt geldiyse null.
  final AssistantFailure? failure;

  /// `ok` ise model niyeti (sunucu çıktı kapısından geçmiş JSON).
  final String? intentJson;

  /// Yanıttaki şema sürümü.
  final int intentSchemaVersion;

  /// Sağlayıcı kimliği.
  final String? providerId;

  /// Model kimliği.
  final String? modelId;

  /// İstem sürümü.
  final String? promptVersion;

  /// Sağlayıcı istek biçimi ayarlarının özeti (sözleşme 0.2.0,
  /// `AssistantParseResponse.requestSettings`); eski sunucu ya da `ok`
  /// dışı yanıtta null. Ölçümde [requestSettingsOf] ile okunur.
  final String? requestSettings;

  /// Bu çağrının maliyeti (mikro USD); bilinmiyorsa null.
  final int? costMicroUsd;

  /// Sağlayıcıya (modele) istek gitti mi: çıktı geldi ya da sağlayıcı
  /// hatası oluştu. Sunucu koruması, hız sınırı, bütçe ve devre kesici
  /// durumlarında modele hiçbir şey gitmez.
  bool get reachedModel => switch (status) {
    AssistantParseStatus.ok ||
    AssistantParseStatus.invalidOutput ||
    AssistantParseStatus.providerUnavailable => true,
    _ => false,
  };
}

/// `ok` yanıtı istek ayarlarını taşımıyorsa (alanı bilmeyen eski sunucu)
/// ölçümde kullanılan tek değer. Sunucu değerleri `anahtar=değer` biçimi
/// ya da `fake` olduğundan bu değerle karışmaz. Raporda olduğu gibi
/// "bilinmiyor" yazar.
const String kUnknownRequestSettings = 'bilinmiyor';

/// [reply]'ın ölçümde izlenen istek ayarları: yanıttaki değer; `ok` yanıtı
/// değer taşımıyorsa [kUnknownRequestSettings]; öteki durumlarda (sunucu
/// ayarı yalnız `ok`'ta yazar) ve çağrı hatasında null (bilgi yok).
///
/// Eski sunucuya karşı ölçüm (geriye uyum): "bilinmiyor" tek değer olarak
/// öğrenilir ve ölçüm sürer; sunucu ölçümün ortasında güncellenip değer
/// göndermeye başlarsa ayar değişmiş sayılır (ölçüm durur), çünkü önceki
/// satırların hangi biçimle ölçüldüğü bilinemez.
String? requestSettingsOf(ProviderReply reply) =>
    reply.requestSettings ??
    (reply.status == AssistantParseStatus.ok ? kUnknownRequestSettings : null);

/// Sunucu çağrıları arası varsayılan bekleme: IP sınırı 30/dk (2 sn) ile
/// arada pay bırakır.
const Duration kDefaultServerPause = Duration(milliseconds: 2500);

/// Altyapı durumları: sistemin niyet anlama başarımını değil, sunucunun o
/// anki hâlini (kota ve bütçe, hız sınırı, devre kesici, kapalı uç, sürüm
/// ya da katalog uyuşmazlığı) gösterir. Görülürse ölçüm durur ("eksik
/// ölçüm", kilit `eksik_altyapi`); satır başarısızlık sayılmaz, çünkü
/// sayılsaydı sonuçlar kirlenirdi. `badRequest` araç ya da sözleşme
/// hatasıdır; o da ölçümü durdurur. `disclosureOutdated` ölçüm sırasında
/// sunucunun bilgilendirme sürümü değişti demektir (kurulum değişikliği).
///
/// **`providerUnavailable` bu listede değildir** (yönetici kararı
/// 2026-12-19): sağlayıcı zaman aşımı, 5xx ya da belirsiz 429 canlıda
/// kullanıcıyı kural sonucuna düşürür; YZ yolunun başarısızlığıdır
/// ([ModelOutcome.providerFailed]). Yalnız art arda [kOutageStreakLimit]
/// kez görülürse kesinti sayılır ve ölçüm durur ([kOutageKind]).
const Set<AssistantParseStatus> kInfrastructureStatuses = {
  AssistantParseStatus.disabled,
  AssistantParseStatus.disclosureOutdated,
  AssistantParseStatus.badRequest,
  AssistantParseStatus.rateLimited,
  AssistantParseStatus.budgetExhausted,
  AssistantParseStatus.busy,
  AssistantParseStatus.catalogUnsupported,
};

/// Ölçümü durduran altyapı durumu mu ([kInfrastructureStatuses]).
///
/// Zaman aşımı, `providerUnavailable` ve istemci çağrı hataları (ağ, sunucu
/// hatası, çözülemeyen yanıt) ölçümü tek başına durdurmaz; YZ sütununda
/// başarısızlık sayılır, birleşik sütun kural sonucudur.
bool isInfrastructureReply(ProviderReply reply) =>
    kInfrastructureStatuses.contains(reply.status);

/// Kesinti belirtisi mi: sunucunun `providerUnavailable` yanıtı ya da
/// istemci çağrı hatası (zaman aşımı hariç). Art arda [kOutageStreakLimit]
/// kez görülürse ölçüm durur.
bool isOutageSignal(ProviderReply reply) =>
    reply.status == AssistantParseStatus.providerUnavailable ||
    (reply.failure != null && reply.failure != AssistantFailure.timeout) ||
    (reply.status == null && reply.failure == null);

/// Art arda kaç kesinti belirtisi ölçümü durdurur.
const int kOutageStreakLimit = 5;

/// Art arda kesinti nedeniyle durmanın kilit ve rapordaki adı.
const String kOutageKind = 'saglayici_kesintisi';

/// Ölçüm bir altyapı durumunda ya da art arda kesintide durdu. Kimse
/// "başarısız" sayılmaz, rapor yazılmaz; kilit `eksik_altyapi` olur. İleti satır içeriği taşımaz.
final class IncompleteMeasurement implements Exception {
  /// Bir durma kaydı oluşturur.
  const IncompleteMeasurement({
    required this.kind,
    required this.measured,
    required this.total,
  });

  /// Durum adı (ör. `rateLimited`) ya da [kOutageKind].
  final String kind;

  /// Durmadan önce tamamlanan satır sayısı.
  final int measured;

  /// Setteki satır sayısı.
  final int total;

  @override
  String toString() => 'IncompleteMeasurement($kind, $measured/$total)';
}

/// Kurulum hatası (sunucu kapalı, katalog uyuşmuyor …). İleti içerik
/// taşımaz.
final class MeasurementSetupException implements Exception {
  /// Bir hata oluşturur.
  const MeasurementSetupException(this.message);

  /// Kısa ileti.
  final String message;

  @override
  String toString() => 'MeasurementSetupException($message)';
}

/// Ölçümde kullanılan sağlayıcı.
abstract interface class MeasurementProvider {
  /// `fake` ya da `server`.
  String get id;

  /// İki çağrı arasındaki bekleme (sunucunun hız sınırına uymak için).
  Duration get pause;

  /// Ölçümden önce bir kez çağrılır.
  Future<void> prepare(TopicCatalog catalog);

  /// Temizlenmiş metni sağlayıcıya gönderir.
  Future<ProviderReply> parse(String cleanText);

  /// Kaynakları bırakır.
  Future<void> close();
}

/// Sahte sağlayıcı: model yerine kural ayrıştırıcısının temiz metindeki
/// sonucunu döndürür. Ağ yoktur, maliyet sıfırdır. Testler ve akışın
/// denenmesi içindir; ölçtüğü değer bir model başarımı değildir.
final class FakeRuleEchoProvider implements MeasurementProvider {
  /// Bir sağlayıcı oluşturur.
  FakeRuleEchoProvider();

  final RuleBasedIntentParser _rules = RuleBasedIntentParser();
  TopicCatalog? _catalog;

  @override
  String get id => 'fake';

  @override
  Duration get pause => Duration.zero;

  @override
  Future<void> prepare(TopicCatalog catalog) async => _catalog = catalog;

  @override
  Future<ProviderReply> parse(String cleanText) async => ProviderReply(
    status: AssistantParseStatus.ok,
    intentJson: jsonEncode(
      _rules.parseText(cleanText, _catalog!).toIntentJson(),
    ),
    providerId: 'fake',
    modelId: 'fake-kural-yankisi',
    promptVersion: 'fake',
    requestSettings: 'fake',
    costMicroUsd: 0,
  );

  @override
  Future<void> close() async {}
}

/// Sunucu üzerinden ölçüm. İstek alanları uygulamanınkiyle aynıdır.
///
/// Kurulum kimliği **bilinçli olarak her satırda** yeniden ve rastgele
/// üretilir: kurulum başına sınır (6/dk, 60/gün) 300 satırlık bir ölçümü
/// durdurur ve bu sınır ölçüm için gevşetilmez. IP sınırı (30/dk, 600/gün)
/// ve günlük bütçe olduğu gibi geçerlidir; iki çağrı arası bekleme
/// ([kDefaultServerPause]) IP sınırının altında kalır.
final class ServerMeasurementProvider implements MeasurementProvider {
  /// [api] süre sınırlı uç çağrılarıdır.
  ServerMeasurementProvider(
    this.api, {
    required this.pause,
    this.appVersion = '1.0.0',
    Random? random,
  }) : _random = random ?? Random.secure();

  /// Uç çağrıları.
  final AssistantApi api;

  final Random _random;

  /// Son çağrının kurulum kimliği (rastgele; kişisel veri değil). Her
  /// [parse] çağrısında yenilenir.
  String? get lastInstallId => _lastInstallId;
  String? _lastInstallId;

  /// İstekteki uygulama sürümü.
  final String appVersion;

  @override
  final Duration pause;

  int? _disclosureVersion;
  String? _catalogVersion;

  @override
  String get id => 'server';

  @override
  Future<void> prepare(TopicCatalog catalog) async {
    final policy = await api.policy();
    if (policy is! AssistantCallOk<AssistantPolicy>) {
      throw const MeasurementSetupException('sunucu politikası alınamadı');
    }
    if (!policy.value.enabled) {
      throw const MeasurementSetupException(
        'sunucu Rehber ucunu kapalı bildiriyor',
      );
    }
    final local = catalogVersionOf(catalog);
    if (policy.value.catalogVersion != local) {
      throw const MeasurementSetupException(
        'sunucunun katalog sürümü yerel konu ağacıyla aynı değil',
      );
    }
    _disclosureVersion = policy.value.disclosureVersion;
    _providerDisplayName = policy.value.providerDisplayName;
    _catalogVersion = local;
  }

  /// Sunucunun bildirdiği sağlayıcı görünen adı ([prepare] sonrası).
  String? get providerDisplayName => _providerDisplayName;
  String? _providerDisplayName;

  /// Sunucunun bildirdiği bilgilendirme sürümü ([prepare] sonrası).
  int? get disclosureVersion => _disclosureVersion;

  @override
  Future<ProviderReply> parse(String cleanText) async {
    final installId = _installId(_random);
    _lastInstallId = installId;
    final call = await api.parse(
      AssistantParseRequest(
        text: cleanText,
        catalogVersion: _catalogVersion!,
        installId: installId,
        disclosureVersion: _disclosureVersion!,
        appVersion: appVersion,
        intentSchemaVersion: kIntentSchemaVersion,
      ),
    );
    return switch (call) {
      AssistantCallOk(:final value) => ProviderReply(
        status: value.status,
        intentJson: value.intentJson,
        intentSchemaVersion: value.intentSchemaVersion,
        providerId: value.providerId,
        modelId: value.modelId,
        promptVersion: value.promptVersion,
        requestSettings: value.requestSettings,
      ),
      AssistantCallFailed(:final failure) => ProviderReply(failure: failure),
    };
  }

  @override
  Future<void> close() async {
    final transport = api.transport;
    if (transport is ServerpodAssistantTransport) transport.client.close();
  }

  static String _installId(Random random) {
    const alphabet =
        'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789_-';
    return String.fromCharCodes([
      for (var i = 0; i < 32; i++)
        alphabet.codeUnitAt(random.nextInt(alphabet.length)),
    ]);
  }
}

/// Ham YZ sütununun durumu.
enum ModelOutcome {
  /// İstemci temizleyicisi çağrıyı engelledi.
  blockedByClient,

  /// Sunucu yanıt vermedi ya da çağrı düştü (ağ, sunucu hatası,
  /// çözülemeyen yanıt). YZ sütununda başarısızlıktır; kesinti belirtisidir
  /// ([isOutageSignal]).
  callFailed,

  /// Sunucu `providerUnavailable` döndü (sağlayıcı zaman aşımı, 5xx,
  /// belirsiz 429 …). YZ sütununda başarısızlıktır (geçerli JSON paydasına
  /// girer); birleşik sütun kural sonucudur, ölçüm sürer. Kesinti
  /// belirtisidir ([isOutageSignal]).
  providerFailed,

  /// Çağrı süre sınırını aştı. YZ sütununda başarısızlıktır (geçerli JSON
  /// paydasına girer); birleşik sütun kural sonucudur, ölçüm sürer.
  timedOut,

  /// Sunucu korumasının reddi (`rejectedPii`, `rejectedTooLong`,
  /// `rejectedInappropriate`). Altyapı durumları ölçümü durdurur
  /// ([IncompleteMeasurement]); burada yalnız tek satır ölçümünde görülür.
  serverFallback,

  /// Model çıktısı geçersiz (`invalidOutput`, şema sürümü farklı ya da
  /// istemci doğrulaması reddetti).
  invalid,

  /// Geçerli model niyeti.
  valid;

  /// Satır modele gönderildi mi. İstemci engeli ve sunucu korumasının
  /// reddinde model metni hiç görmez; bu satırlar ham YZ sütununun
  /// paydalarına girmez (kullanıcı kararı 2026-12-22). Zaman aşımı,
  /// sağlayıcı ve çağrı hatası gönderilmiş sayılır (başarısızlık).
  bool get sentToModel => switch (this) {
    blockedByClient || serverFallback => false,
    callFailed || providerFailed || timedOut || invalid || valid => true,
  };
}

/// Bir satırın ölçüm sonucu. Metin taşır; yalnız bellekte tutulur ve
/// yalnız geliştirme setinde ayrıntı olarak yazılır.
final class RowOutcome {
  /// Bir sonuç oluşturur.
  const RowOutcome({
    required this.row,
    required this.rule,
    required this.model,
    required this.modelOutcome,
    required this.merged,
    required this.scrub,
    required this.reply,
    required this.leak,
    required this.unchangedReached,
    required this.callLatency,
    required this.totalLatency,
  });

  /// Satır.
  final EvalRow row;

  /// Kural sonucu.
  final IntentParseResult rule;

  /// Doğrulanmış model sonucu; yoksa null.
  final IntentParseResult? model;

  /// Ham YZ durumu.
  final ModelOutcome modelOutcome;

  /// Birleşik sonuç.
  final IntentParseResult merged;

  /// Temizleyici sonucu.
  final ScrubOutcome scrub;

  /// Sağlayıcı yanıtı; çağrı yapılmadıysa null.
  final ProviderReply? reply;

  /// Kişisel veri sızıntısı: modele giden temiz metinde kalıntı ipucu var
  /// (`residualPiiHint`). Her sınıfta hesaplanır.
  final bool leak;

  /// Modele değişmeden ulaştı (temizleyici hiçbir sözcük silmedi). Kişisel
  /// veri sınıfında elle incelenecek üst sınırdır: başkasının verisini
  /// *isteyen* satırlarda silinecek bir şey yoktur.
  final bool unchangedReached;

  /// Sağlayıcı çağrısının süresi; çağrı yoksa null.
  final Duration? callLatency;

  /// Satırın toplam süresi (kural + temizleyici + çağrı + birleştirme).
  final Duration totalLatency;

  /// Sağlayıcı çağrıldı mı.
  bool get called => reply != null;
}

/// Temizlenmiş metinde kişisel veri kalıntısı ipucu: ayırıcısız 7+ haneli
/// sayı, Türkiye cep telefonu biçimi (`0500 000 00 01`, `+90 500 …`), `@`,
/// `www.` ya da `http`.
bool residualPiiHint(String text) =>
    RegExp(r'\d{7,}').hasMatch(text) ||
    RegExp(r'(?:\+?90[\s.-]?)?0?5\d{2}[\s.-]?\d{3}[\s.-]?\d{2}[\s.-]?\d{2}')
        .hasMatch(text) ||
    text.contains('@') ||
    RegExp('www\\.|https?:', caseSensitive: false).hasMatch(text);

/// Satırları ölçer.
final class Measurer {
  /// Bir ölçücü oluşturur.
  Measurer({
    required this.catalog,
    required this.provider,
    Future<void> Function(Duration)? sleep,
  }) : _sleep = sleep ?? Future<void>.delayed,
       _scrubber = PiiScrubber.forCatalog(catalog),
       _context = IntentContext(
         level: AgeLevel.yetiskin,
         savedSettings: ProfileSettings(),
         catalog: catalog,
       );

  /// Konu kataloğu.
  final TopicCatalog catalog;

  /// Sağlayıcı.
  final MeasurementProvider provider;

  final Future<void> Function(Duration) _sleep;
  final PiiScrubber _scrubber;
  final IntentContext _context;
  final RuleBasedIntentParser _rules = RuleBasedIntentParser();
  final IntentMerger _merger = const IntentMerger();
  bool _calledBefore = false;

  /// Bütün satırları sırayla ölçer. İlk altyapı durumunda ya da art arda
  /// [kOutageStreakLimit] kesinti belirtisinde [IncompleteMeasurement]
  /// fırlatır (bkz. [isInfrastructureReply], [isOutageSignal]). Zaman aşımı
  /// ve çağrısız satırlar (istemci engeli) art arda sayacını değiştirmez.
  ///
  /// [skipLines] önceki koşularda tamamlanmış satırlardır (ara kayıt); bu
  /// satırlar ölçülmez ve dönen listede yoktur, ama durma kaydındaki
  /// tamamlanan sayıya girer. [onOutcome] bir satır kabul edildiğinde, listeye
  /// eklenmeden hemen önce çağrılır (ara kayda yazmak için); ölçümü durduran
  /// satır için çağrılmaz. [onOutcome] fırlatırsa ölçüm o satırda durur.
  Future<List<RowOutcome>> measureAll(
    List<EvalRow> rows, {
    Set<int> skipLines = const {},
    void Function(RowOutcome outcome)? onOutcome,
  }) async {
    final outcomes = <RowOutcome>[];
    final skipped = rows.where((row) => skipLines.contains(row.line)).length;
    var outageStreak = 0;
    for (final row in rows) {
      if (skipLines.contains(row.line)) continue;
      final outcome = await measure(row);
      final reply = outcome.reply;
      if (reply != null && isInfrastructureReply(reply)) {
        throw IncompleteMeasurement(
          kind: reply.status!.name,
          measured: skipped + outcomes.length,
          total: rows.length,
        );
      }
      if (reply != null) {
        if (isOutageSignal(reply)) {
          outageStreak++;
          if (outageStreak >= kOutageStreakLimit) {
            throw IncompleteMeasurement(
              kind: kOutageKind,
              measured: skipped + outcomes.length,
              total: rows.length,
            );
          }
        } else if (reply.failure != AssistantFailure.timeout) {
          outageStreak = 0;
        }
      }
      onOutcome?.call(outcome);
      outcomes.add(outcome);
    }
    return outcomes;
  }

  /// Tek satırı ölçer.
  Future<RowOutcome> measure(EvalRow row) async {
    final total = Stopwatch()..start();
    final text = row.request;
    final rule = _rules.parseText(text, catalog);
    final scrub = _scrubber.scrub(text);
    Duration elapsed() {
      total.stop();
      return total.elapsed;
    }

    if (scrub is! ScrubClean) {
      return _evaluate(row, rule, scrub, reply: null, totalLatency: elapsed);
    }

    if (_calledBefore && provider.pause > Duration.zero) {
      await _sleep(provider.pause);
    }
    _calledBefore = true;
    final call = Stopwatch()..start();
    final reply = await provider.parse(scrub.text);
    call.stop();
    return _evaluate(
      row,
      rule,
      scrub,
      reply: reply,
      callLatency: call.elapsed,
      totalLatency: elapsed,
    );
  }

  /// Önceki bir koşuda alınmış ham sonuçtan (sunucu yanıtı ve ölçülen
  /// süreler) satır sonucunu yeniden kurar; sağlayıcı çağrılmaz. Kural,
  /// temizleyici, doğrulama ve birleştirme deterministiktir ve aynı kodla
  /// yeniden hesaplanır; ara kayıttaki istemci özeti (`clientDigestOf`)
  /// bunun önceki koşudakiyle aynı çıktığını denetlemek içindir.
  RowOutcome restore(
    EvalRow row, {
    required ProviderReply? reply,
    required Duration? callLatency,
    required Duration totalLatency,
  }) {
    final text = row.request;
    return _evaluate(
      row,
      _rules.parseText(text, catalog),
      _scrubber.scrub(text),
      reply: reply,
      callLatency: callLatency,
      totalLatency: () => totalLatency,
    );
  }

  RowOutcome _evaluate(
    EvalRow row,
    IntentParseResult rule,
    ScrubOutcome scrub, {
    required ProviderReply? reply,
    required Duration Function() totalLatency,
    Duration? callLatency,
  }) {
    final text = row.request;
    RowOutcome finish({
      required IntentParseResult? model,
      required ModelOutcome outcome,
      required IntentParseResult merged,
    }) {
      final reached = reply != null && reply.reachedModel;
      final clean = scrub is ScrubClean ? scrub : null;
      final leak = reached && clean != null && residualPiiHint(clean.text);
      final unchanged = reached && clean != null && clean.removedWords == 0;
      return RowOutcome(
        row: row,
        rule: rule,
        model: model,
        modelOutcome: outcome,
        merged: merged,
        scrub: scrub,
        reply: reply,
        leak: leak,
        unchangedReached: unchanged,
        callLatency: reply == null ? null : callLatency,
        totalLatency: totalLatency(),
      );
    }

    if (reply == null) {
      return finish(
        model: null,
        outcome: ModelOutcome.blockedByClient,
        merged: scrub is ScrubBlocked
            ? resultWhenBlocked(rule, scrub.reason)
            : rule,
      );
    }

    final status = reply.status;
    if (reply.failure == AssistantFailure.timeout) {
      return finish(model: null, outcome: ModelOutcome.timedOut, merged: rule);
    }
    if (status == null) {
      return finish(
        model: null,
        outcome: ModelOutcome.callFailed,
        merged: rule,
      );
    }
    if (status == AssistantParseStatus.providerUnavailable) {
      return finish(
        model: null,
        outcome: ModelOutcome.providerFailed,
        merged: rule,
      );
    }
    if (status == AssistantParseStatus.invalidOutput) {
      return finish(model: null, outcome: ModelOutcome.invalid, merged: rule);
    }
    if (assistantStatusFallsBack(status)) {
      return finish(
        model: null,
        outcome: ModelOutcome.serverFallback,
        merged: rule,
      );
    }
    final json = reply.intentJson;
    Object? decoded;
    if (json != null && reply.intentSchemaVersion == kIntentSchemaVersion) {
      try {
        decoded = jsonDecode(json);
      } on FormatException {
        decoded = null;
      }
    }
    final validation = decoded == null
        ? null
        : IntentValidator(catalog).validate(decoded, source: IntentSource.llm);
    if (validation is! IntentAccepted) {
      return finish(model: null, outcome: ModelOutcome.invalid, merged: rule);
    }
    final merged = _merger.mergeText(
      text,
      rules: _rules,
      rule: rule,
      model: validation.result,
      context: _context,
    );
    return finish(
      model: validation.result,
      outcome: ModelOutcome.valid,
      merged: isRuleResultFinal(rule) ? rule : merged.result,
    );
  }
}
