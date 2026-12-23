/// İlim Yolu çevrimiçi özellikleri (Dal 2, Flutter).
///
/// Akıllı Rehber'in çevrimiçi anlaması: alan bazında birleştirici,
/// `LlmIntentParser`, "Çevrimiçi anlama" ayar bölümü ve onay diyaloğu,
/// geliştirici önizlemesi ve bunları uygulamaya ekleyen `OnlineModule`
/// (ADR 0009, ADR 0023, ADR 0024). Dal 1'den ilim_features için yalnız
/// `package:ilim_features/module_api.dart` import edilir.
///
/// Yapay zekâ avatarı (B6; yalnız 18+): profil düzenlemedeki "Yapay zekâ"
/// sekmesi, bilgilendirme diyaloğu, profil ekranındaki bölüm ve
/// `OnlineAvatarModule`. Metinler bu
/// paketin kendi ARB dosyasındadır (ADR 0010).
library;

export 'package:ilim_online_data/ilim_online_data.dart'
    show FieldSource, IntentField, IntentMerger, MergeOutcome;

export 'l10n/gen/online_localizations.dart';
export 'src/assistant/dev_token.dart';
export 'src/assistant/llm_intent_parser.dart';
export 'src/assistant/online_profile.dart';
export 'src/avatar/avatar_ai_consent_dialog.dart';
export 'src/avatar/avatar_ai_section.dart';
export 'src/avatar/avatar_ai_tab.dart';
export 'src/avatar/online_avatar_module.dart';
export 'src/dev/assistant_dev_preview.dart';
export 'src/l10n/online_l10n_scope.dart';
export 'src/module/online_module.dart';
export 'src/settings/online_assist_consent_dialog.dart';
export 'src/settings/online_assist_section.dart';
