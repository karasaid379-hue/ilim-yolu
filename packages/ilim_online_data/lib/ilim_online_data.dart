/// İlim Yolu çevrimiçi veri katmanı (Dal 2, saf Dart).
///
/// Akıllı Rehber'in çevrimiçi anlaması için istemci mantığı: katalog parmak
/// izi, çocuk işareti, kişisel bilgi temizleyicisi, alan bazında
/// birleştirici, 18+ politikası, profil ayarları ve süre sınırlı uç
/// çağrıları (ADR 0023, ADR 0024). Yapay zekâ avatarı (B6): cihaz girdi
/// koruması, onay akışı ve öneri hizmeti. Dal 1 paketlerini import etmez.
library;

export 'src/assistant/assist_flow.dart';
export 'src/assistant/assistant_api.dart';
export 'src/assistant/catalog_fingerprint.dart';
export 'src/assistant/child_signal.dart'
    show hasChildSignal, isFirstPersonSchoolWord;
export 'src/assistant/intent_merger.dart';
export 'src/assistant/online_assist_policy.dart';
export 'src/assistant/online_assist_store.dart';
export 'src/assistant/pii_scrubber.dart';
export 'src/assistant/review_cue.dart';
export 'src/assistant/rule_misreads.dart';
export 'src/avatar/avatar_api.dart';
export 'src/avatar/avatar_consent.dart';
export 'src/avatar/avatar_consent_store.dart';
export 'src/avatar/avatar_input_guard.dart';
export 'src/avatar/avatar_suggest_service.dart';
