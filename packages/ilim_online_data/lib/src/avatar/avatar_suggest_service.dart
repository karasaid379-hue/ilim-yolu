/// Avatar önerisi istemci hizmeti (B6-E1; plan §5.1, §5.4, §8.5).
///
/// Sıra: 18+ kapısı → yerel onay → cihaz koruması ([AvatarInputGuard]) →
/// politika, yetki ve öneri (tek 10 sn bütçe; kalan süre 1,5 sn'nin altındaysa
/// çağrı yapılmaz) → taslakların yeniden doğrulanması → cihazda kalan
/// alanların birleştirilmesi → eksiklerin yerel adaylarla 3'e tamamlanması.
///
/// Sunucuya yalnız temizlenmiş metin, tür, katalog ve onay sürümleri, yetki
/// ve kurulum kimliği gider. [AvatarSpec] hiçbir zaman gönderilmez. Metin,
/// yetki ve istek nesnesi loglanmaz. Hizmet hiçbir şey kaydetmez: avatar
/// yalnız kullanıcının Kaydet'iyle değişir.
library;

import 'dart:async';
import 'dart:convert';

import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_online_contracts/ilim_online_contracts.dart';

import '../assistant/assistant_api.dart';
import 'avatar_api.dart';
import 'avatar_consent.dart';
import 'avatar_input_guard.dart';

/// Hizmetin sonucu.
final class AvatarSuggestOutcome {
  /// Sonuç.
  const AvatarSuggestOutcome(
    this.result, {
    this.piiCategories = const {},
    this.keptOnDevice = false,
  });

  /// Öneriler, durum ve metinsiz neden.
  final AvatarSuggestionResult result;

  /// Cihazda bulunan kişisel bilgi sınıfları (eşleşen parça taşınmaz).
  final Set<AvatarPiiCategory> piiCategories;

  /// Metindeki bazı sözcükler gönderilmeyip cihazda kullanıldı mı.
  final bool keptOnDevice;
}

/// Öneri hizmeti.
final class AvatarSuggestService {
  /// Hizmet. [budget] ve [minimumCall] testte kısaltılabilir.
  AvatarSuggestService({
    required this.api,
    required this.consent,
    this.guard = const AvatarInputGuard(),
    this.budget = AvatarApi.maxWait,
    this.minimumCall = defaultMinimumCall,
    this.startTimer = startStopwatch,
    AvatarCatalog? catalog,
  }) : catalog = catalog ?? AvatarCatalog.current;

  /// Bu süreden az bütçe kaldıysa çağrı yapılmaz.
  static const Duration defaultMinimumCall = Duration(milliseconds: 1500);

  /// Uçlar.
  final AvatarApi api;

  /// Onay yöneticisi.
  final AvatarConsentManager consent;

  /// Cihaz koruması.
  final AvatarInputGuard guard;

  /// Politika, yetki ve önerinin paylaştığı bütçe.
  final Duration budget;

  /// Çağrı için gereken en az kalan süre.
  final Duration minimumCall;

  /// Monotonik ölçer.
  final StartTimer startTimer;

  /// İstemcinin avatar kataloğu.
  final AvatarCatalog catalog;

  /// Öneri ister. [session] bu oturumdaki açık seçimlerdir (kişi türü);
  /// [existing] mevcut birleşik karakter avatarıdır.
  Future<AvatarSuggestOutcome> suggest({
    required String profileKey,
    required int? age,
    required AvatarKind kind,
    required String text,
    AvatarPreferences preferences = const AvatarPreferences(),
    AvatarLocalFields session = const AvatarLocalFields(),
    CharacterSpec? existing,
  }) async {
    if (!avatarAgeAllows(age)) return _rejected(AvatarSuggestReason.disabled);
    consent.activate(profileKey);
    final epoch = consent.epochOf(profileKey);
    final record = await consent.record(profileKey);
    if (record == null) return _rejected(AvatarSuggestReason.consentRequired);

    final verdict = guard.check(text);
    final AvatarLocalFields cues;
    final bool keptOnDevice;
    switch (verdict) {
      case AvatarInputReady():
        cues = verdict.cues;
        keptOnDevice = verdict.strippedAnything;
      case AvatarInputBlocked(:final reason, :final categories):
        // Kullanıcının düzeltmesi gereken metin: öneri de üretilmez.
        if (reason == AvatarSuggestReason.pii ||
            reason == AvatarSuggestReason.tooLong ||
            reason == AvatarSuggestReason.sensitive) {
          return AvatarSuggestOutcome(
            AvatarSuggestionResult.rejected(reason),
            piiCategories: categories,
          );
        }
        cues = verdict.cues;
        keptOnDevice = verdict.strippedAnything;
    }

    final local = kind == AvatarKind.character
        ? ResolvedLocalAvatar.resolve(
            catalog: catalog,
            // Seçici > metinden yakalanan > mevcut avatar > varsayılan.
            session: session.orElse(cues),
            existing: existing,
          )
        : null;
    if (kind == AvatarKind.character && local == null) {
      return _rejected(AvatarSuggestReason.figureRequired);
    }

    final suggester = LocalAvatarSuggester(catalog);
    AvatarSuggestOutcome fallback(
      AvatarSuggestReason reason, [
      List<AvatarSuggestion> accepted = const [],
    ]) {
      // Beklerken geri çekildiyse hiçbir öneri gösterilmez.
      if (consent.epochOf(profileKey) != epoch) {
        return _rejected(AvatarSuggestReason.consentRequired);
      }
      return AvatarSuggestOutcome(
        suggester.fillDistinct(
          accepted,
          kind,
          preferences,
          local,
          reason: reason,
        ),
        keptOnDevice: keptOnDevice,
      );
    }

    if (verdict is AvatarInputBlocked) return fallback(verdict.reason);
    final cleanText = (verdict as AvatarInputReady).cleanText;

    final elapsed = startTimer();
    Duration? remaining() {
      final left = budget - elapsed();
      return left < minimumCall ? null : left;
    }

    var left = remaining();
    if (left == null) return fallback(AvatarSuggestReason.timeout);
    final policyCall = await api.policy(limit: left);
    if (policyCall is! AssistantCallOk<AvatarPolicy>) {
      return fallback(
        _failureReason((policyCall as AssistantCallFailed).failure),
      );
    }
    final policy = policyCall.value;
    if (!policy.enabled) return _rejected(AvatarSuggestReason.disabled);
    if (!consent.matches(record, policy)) return _outdated(profileKey);

    // Yetki sunucuda reddedilirse bir kez yenilenir.
    for (var attempt = 0; ; attempt++) {
      // Geri çekildiyse yeni kabul isteği de gönderilmez.
      if (consent.epochOf(profileKey) != epoch) {
        return _rejected(AvatarSuggestReason.consentRequired);
      }
      left = remaining();
      if (left == null) return fallback(AvatarSuggestReason.timeout);
      final grant = await consent.grant(profileKey, record, limit: left);
      final String token;
      switch (grant) {
        case AvatarGrantReady():
          token = grant.grant;
        case AvatarGrantFailed(:final status, :final failure):
          return switch (status) {
            null => fallback(_failureReason(failure!)),
            AvatarApiStatus.disabled => _rejected(AvatarSuggestReason.disabled),
            AvatarApiStatus.disclosureOutdated => _outdated(profileKey),
            _ => fallback(AvatarSuggestReason.consentInvalid),
          };
      }
      // Gönderimden hemen önce: geri çekildiyse istek çıkmaz.
      final installId = await consent.store.installId();
      if (consent.epochOf(profileKey) != epoch) {
        return _rejected(AvatarSuggestReason.consentRequired);
      }
      left = remaining();
      if (left == null) return fallback(AvatarSuggestReason.timeout);
      final call = await api.suggest(
        AvatarSuggestRequest(
          text: cleanText,
          kind: switch (kind) {
            AvatarKind.character => AvatarKindDto.character,
            AvatarKind.emblem => AvatarKindDto.emblem,
          },
          catalogVersion: catalog.version,
          disclosureVersion: record.disclosureVersion,
          processingPolicyVersion: record.processingPolicyVersion,
          consentGrant: token,
          installId: installId,
        ),
        limit: left,
      );
      if (call is! AssistantCallOk<AvatarSuggestResponse>) {
        return fallback(_failureReason((call as AssistantCallFailed).failure));
      }
      final response = call.value;
      switch (response.status) {
        case AvatarApiStatus.ok:
          final accepted = _drafts(response.drafts, kind, local);
          return fallback(AvatarSuggestReason.invalidOutput, accepted);
        case AvatarApiStatus.consentRequired || AvatarApiStatus.consentInvalid:
          consent.dropGrant(profileKey);
          if (attempt == 0) continue;
          return fallback(AvatarSuggestReason.consentInvalid);
        case AvatarApiStatus.disabled:
          return _rejected(AvatarSuggestReason.disabled);
        case AvatarApiStatus.disclosureOutdated:
          return _outdated(profileKey);
        case AvatarApiStatus.rejectedTooLong:
          return _rejected(AvatarSuggestReason.tooLong);
        case AvatarApiStatus.rejectedPii:
          return _rejected(AvatarSuggestReason.pii);
        case AvatarApiStatus.rejectedSensitive:
          return _rejected(AvatarSuggestReason.sensitive);
        case AvatarApiStatus.rejectedChildSignal:
          return fallback(AvatarSuggestReason.childSignal);
        case AvatarApiStatus.nothingToSend:
          return fallback(AvatarSuggestReason.nothingToSend);
        case AvatarApiStatus.rejectedInappropriate:
          return fallback(AvatarSuggestReason.inappropriate);
        case AvatarApiStatus.rejectedOffTopic:
          return fallback(AvatarSuggestReason.offTopic);
        case AvatarApiStatus.rateLimited:
          return fallback(AvatarSuggestReason.rateLimited);
        case AvatarApiStatus.budgetExhausted:
          return fallback(AvatarSuggestReason.budgetExhausted);
        case AvatarApiStatus.catalogUnsupported:
          return fallback(AvatarSuggestReason.catalogUnsupported);
        case AvatarApiStatus.invalidOutput:
          return fallback(AvatarSuggestReason.invalidOutput);
        case AvatarApiStatus.badRequest ||
            AvatarApiStatus.busy ||
            AvatarApiStatus.providerUnavailable:
          return fallback(AvatarSuggestReason.unavailable);
      }
    }
  }

  AvatarSuggestOutcome _rejected(AvatarSuggestReason reason) =>
      AvatarSuggestOutcome(AvatarSuggestionResult.rejected(reason));

  /// Onay eskidi: yerel kayıt ve yetki silinir; bilgilendirme yeniden
  /// gösterilir.
  Future<AvatarSuggestOutcome> _outdated(String profileKey) async {
    await _withdrawLocally(profileKey);
    return _rejected(AvatarSuggestReason.disclosureOutdated);
  }

  /// Geri çeker ve yalnız **yerel** kayıt silinene kadar bekler. Sunucudaki
  /// iptal süre bütçesinin dışında kalmasın diye beklenmez; hatası yutulur
  /// (yetki en geç 15 dakikada düşer).
  Future<void> _withdrawLocally(String profileKey) async {
    final removed = Completer<void>();
    void done() {
      if (!removed.isCompleted) removed.complete();
    }

    // Yönetici, yerel kayıt silinince (sunucu çağrısından önce) bildirir.
    consent.addChangeListener(done);
    unawaited(
      consent
          .withdraw(profileKey)
          .then<void>((_) {}, onError: (Object _) {})
          .whenComplete(done),
    );
    try {
      await removed.future;
    } finally {
      consent.removeChangeListener(done);
    }
  }

  static AvatarSuggestReason _failureReason(AssistantFailure failure) =>
      failure == AssistantFailure.timeout
      ? AvatarSuggestReason.timeout
      : AvatarSuggestReason.unavailable;

  /// Sunucu taslakları yeniden çözülür, doğrulanır ve cihazda kalan
  /// alanlarla birleştirilir; geçersiz öğe atılır.
  List<AvatarSuggestion> _drafts(
    List<String>? drafts,
    AvatarKind kind,
    ResolvedLocalAvatar? local,
  ) {
    final merger = AvatarDraftMerger(catalog);
    final result = <AvatarSuggestion>[];
    for (final raw in (drafts ?? const <String>[]).take(kAvatarApiMaxDrafts)) {
      final Object? json;
      try {
        json = jsonDecode(raw);
      } on FormatException {
        continue;
      }
      final draft = AvatarCodec.decodeDraft(kind, json).value;
      if (draft == null) continue;
      // Birleştirici taslağı katalog doğrulamasından geçirir.
      final spec = merger.merge(draft, local);
      if (spec == null) continue;
      result.add(
        AvatarSuggestion(spec: spec, source: AvatarSuggestionSource.ai),
      );
    }
    return result;
  }
}
