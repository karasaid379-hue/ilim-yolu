# Mimari

## Genel yapı

```mermaid
flowchart TB
  subgraph App[apps/ilim_yolu]
    MO[main_offline.dart] --> BS[bootstrap(modules)]
    MN[main_online.dart · Dal 2] --> BS
  end
  BS --> F[ilim_features<br/>ekranlar + Riverpod]
  F --> UI[ilim_ui<br/>3 tema + bileşenler]
  F --> CORE[ilim_core<br/>modeller, puanlama, motor, arayüzler]
  F --> DATA[ilim_offline_data<br/>drift: content.db + user.db]
  F --> AUD[ilim_audio]
  DATA --> CORE
  CLI[tools/icerik_cli] --> PACK[(content.db + manifest)]
  CLI -- ContentPackWriter --> DATA
  PACK --> DATA
  subgraph D2[Dal 2 – yalnızca ekler]
    OF[ilim_online_features<br/>OnlineModule] --> OD[ilim_online_data<br/>istemci, outbox gönderici]
    OD --> OC[ilim_online_contracts<br/>Serverpod shared package]
    OCL[ilim_online_client<br/>üretilen istemci] --> OC
    SRV[backend/ilim_server<br/>Serverpod + PostgreSQL] --> OC
    SRV --> CORE
  end
  MN -. kayıt .-> OF
  OF -. FeatureModule .-> CORE
  OD -. OutboxReader .-> CORE
```

Oklar "bağımlıdır" anlamındadır. Dal 1 paketlerinden Dal 2'ye ok yoktur.

**Dal 2 çözümleme ve yerleşim notu (ADR 0019):**

- `ilim_online_contracts` → `ilim_core` oku **yoktur**: sözleşme paketinin çalışma zamanı bağımlılığı yalnız `serverpod_serialization`'dır; `ilim_core` yalnız dev bağımlılığıdır (Dal 1 yüküyle uyum testi). Puan hesabı için `ilim_server` doğrudan `ilim_core`'a bağlanır.
- `ilim_online_client`, `ilim_online_contracts`'a bağlıdır; `serverpod generate` tarafından üretilir. Ad kalıbı `ilim_online_*` zorunludur (sınır denetimi paketleri bu kalıpla tanır).
- `ilim_online_contracts` ve `ilim_online_client` **ana workspace** üyesidir. `backend/` ise **ayrı bir pub workspace kökü** ve ayrı `pubspec.lock` dosyasıdır; `ilim_server`, `ilim_core` ve `ilim_online_contracts`'a path ile bağlanır. Neden: `serverpod_database` `sqlparser ^0.45.1`, Dal 1'in `drift_dev`'i `^0.46.0` ister; tek workspace çözülemez. Dal 1 kilidi değişmez (ADR 0019).

## Paketler

| Paket | Bağımlılıklar | Sorumluluk |
|---|---|---|
| `ilim_core` | yalnızca saf Dart | Modeller (`Question`, `Topic`, `Profile`, `Round`, `AnswerOutcome`), `ScoringPolicy`, `RoundEngine` (durum makinesi), `AgeLevel`/`AgeBand`/`AppTheme` eşlemesi (`AgeRules`), yarışma ayarı kuralları (`TopicSelection`, `SettingsPolicy`), cihaz sıralaması hesapları, rozet kuralları, Akıllı Rehber çekirdeği (`QuizIntent`, `IntentValidator`, `IntentResolver`, `RuleBasedIntentParser`), arayüzler (`QuestionRepository`, `ProfileRepository`, `RoundRepository`, `MistakeRepository`, `FeatureModule`, `OutboxReader`, `ContentPackSource`, `IntentParser`, `Clock`) |
| `ilim_offline_data` | `ilim_core`, drift, sqlite3, crypto (saf Dart) | `content.db` (salt okunur paket) ve kurulumu, `user.db` (yazılabilir), depo uygulamaları, göçler, paket yazıcısı |
| `ilim_ui` | `ilim_core`, `ilim_l10n`, Flutter, `tools/svg_kod` ile üretilen çiziciler | Tokenlar, 3 tema (`ThemeExtension`), bileşenler, zeminler, animasyon yardımcıları |
| `ilim_audio` | `ilim_core` (flutter_soloud A6'da) | `AudioService`, `HapticService`, `SoundEvent`. A4'te yalnız arayüzler ve sessiz servisler (`SilentAudioService`, `SilentHapticService`) vardır; yarışma ekranı ses ve titreşim olaylarını bunlara gönderir. Gerçek ses motoru ve titreşim A6'da sağlayıcıların (`audioServiceProvider`, `hapticServiceProvider`) geçersiz kılınmasıyla bağlanır |
| `ilim_l10n` | Flutter, flutter_localizations, intl, material_ui | Türkçe ARB ve üretilen `AppLocalizations` (ADR 0010) |
| `ilim_features` | yukarıdakiler, Riverpod, go_router | Ekranlar, yönlendirme, sağlayıcılar |
| `tools/icerik_cli` | `ilim_core`, `ilim_offline_data` (paket yazıcısı), yaml, args | İçerik doğrulama ve paketleme |
| `ilim_online_contracts` (Dal 2) | `serverpod_serialization` (dev: `ilim_core`) | Serverpod shared package: `RoundUploadDto`, `AnswerDto`, `VersionInfo`, enum'lar; yapısal doğrulama (`round_upload_rules`), SemVer ve API sürümü (ADR 0021) |
| `ilim_online_client` (Dal 2) | `serverpod_client`, `ilim_online_contracts` | `serverpod generate` ile üretilen istemci |
| `backend/ilim_server` (Dal 2) | `serverpod`, `ilim_core`, `ilim_online_contracts` (ayrı workspace kökü) | Sunucu; B0'da `VersionEndpoint` ve `app_version_policy` |
| Diğer Dal 2 paketleri | Dal 1'in yalnızca `ilim_core` arayüzleri | Bkz. `docs/adr/0006-dal-siniri-ve-genisleme-noktalari.md` |

## Veri

### content.db (salt okunur)

Şemanın tek kaynağı `ilim_offline_data` içindeki `content.drift`; sözleşme: ADR 0013.

- `pack_meta(key, value)`
- `topics(id, group_id, parent_id, name, sort_order, min_level, icon)`: gruplar ve alt konular.
- `topic_aliases(topic_id, alias, alias_norm)`: konu ağacındaki grup ve alt konu anahtar kelimeleri (Akıllı Rehber için).
- `questions(id, topic_id, levels /* bit maskesi */, difficulty, text, choices_json, answer_index, explanation, explanation_simple, tags_json, status, version)`
- `sources(id, title, author, publisher, year, url, license)`, `question_sources(question_id, source_id, sort_order, locator)`
- `hadith_refs(question_id, collection, number, numbering, grade, grader, translation_source)`, `ayah_refs(question_id, surah, ayah, translation_source)`
- FTS5 `questions_fts(question_id, text, topic_name)`: `normalizeForSearch` çıktısı; `topic_name` grup adı ve alt konu adıdır.

Paket `manifest.json` ile gelir ve pakette zaman damgası yoktur.

### user.db

- `profiles(id, name, age, level, theme_mode, avatar_id, created_at, last_used_at)`
- `profile_settings(profile_id, mixed, topic_ids_json, difficulty /* easy|medium|hard|mixed */, count, mode /* classic|relaxed|untimed */, penalty, remember)`
- `rounds(run_id, profile_id, config_json, source /* standard|review */, mode, pack_version, started_at, finished_at, paused, raw_score, streak_bonus, score, bar_capacity, correct_count, wrong_count, late_count, best_streak, median_correct_ms, scoring_version, penalty_points, average_response_ms, guarantee_percent, penalty_enabled, streak_step, streak_cap)`: şema v4 turun puanlama ayarını da saklar (`scoring_version`, `guarantee_percent` = `c`, `penalty_enabled`, `streak_step`, `streak_cap`); yaş ve seviye yazılmaz. `raw_score` eksi olabilir, `score` = toplam (en az 0). v3 → v4 göçünde eski satırlar `scoring_version = 2`, `penalty_points = 0`, `average_response_ms` ve `guarantee_percent` NULL alır; `penalty_enabled` `config_json`'dan doldurulur.
- `round_answers(run_id, idx, question_id, choice, correct, reading_ms, answer_ms, points, bonus)`
- `outbox(id, profile_id, kind, payload_json, created_at, sent_at)`: yük sürümü 2 (`docs/03-puanlama-ve-siralama.md` §6). Yükte ad, yaş, seviye ve puan (ham, bonus, toplam) yoktur; turun puanlama ayarı (`scoring_version`, `guarantee_percent`, `penalty_enabled`, `streak_step`, `streak_cap`), bilgi amaçlı `penalty_points` ve `average_response_ms`, cevaplar ve süreler vardır. Puanı Dal 2 sunucusu bunlardan yeniden hesaplar.
- `badges(profile_id, badge_id, earned_at)`, `app_meta(key, value)`: `app_meta` cihaz ayarlarını (görsel kalite, ebeveyn kapısı yanlış sayacı ve bekleme) göçsüz taşır.

`profiles.avatar_id` iki biçimden birini tutar (şema göçü yoktur; `ilim_core`, `stored_avatar.dart`):

- yerleşik avatarın kısa adı (`dede`, `amblem-hatem` ...);
- elle kurulan ya da önerilen avatarın kanonik JSON'u (`{` ile başlar, en çok 512 karakter): `kind` (`character` / `emblem`), `schemaVersion`, `catalogVersion` ve parça kimlikleri, anahtarlar sözlük sırasında. Karakter: `figureId`, `skinToneId`, `hairColorId`, `hairId`, `headwearId`, `facialHairId`, `faceId`, `outfitId`, `accessoryIds` (en çok 2), `paletteId`, `backgroundId`. Amblem: `motifId`, `patternId`, `frameId`, `paletteId`.

Yazma yalnız doğrulayıcıdan geçen değerle ve yalnız kullanıcı formda Kaydet (ya da profil oluşturmada Başla) deyince olur; avatar güncellemesi beklenen eski değerle yapılır (`updateAvatarIfUnchanged`). Okuma ve gösterim hiçbir zaman yazmaz: bozuk ya da ileri sürümden kayıt hatem olarak gösterilir ve ham değer korunur.

`profile_settings.remember` her zaman yazılır; öteki sütunlar yalnızca hatırla açıkken güncellenir (`SettingsPolicy.toPersist`). Ad ve yaş yalnızca `profiles` tablosundadır; silme zincirlemedir ve `PRAGMA secure_delete = ON` ile yapılır.

### Yaş seviyesi ve yaş bandı

- `AgeLevel` (fidan, filiz, genc, yetiskin) **içerik seviyesidir**; `content.db`'deki `topics.min_level`, `questions.levels` bit maskesi ve `profiles.level` buna bağlıdır (ADR 0013). Dört değerli kalır.
- `AgeBand` (guided, fidan, filiz, genc, yetiskin) **profilin yaş bandıdır**; arayüz davranışını belirler. 1–3 yaş `guided` ("Ebeveyn Eşliğinde") bandındadır ve içerik seviyesi olarak `fidan` kullanır (`AgeBand.contentLevel`).
- `AgeRules.forAge(yaş)` tek yerden bant, içerik seviyesi, tema, puan ön ayarı (`AgePreset`), okuma evresi, eksi puan görünürlüğü, varsayılan süre kipi ve cihaz üstü konuşma tanıma zorunluluğunu verir. Davranış tablosu: `docs/02-oyun-akisi.md` §1.

Profile bağlı bütün satırlar profille birlikte silinir (`ON DELETE CASCADE`). Zaman damgaları UTC mikrosaniyedir. Tur, cevaplar ve outbox kaydı tek işlemde yazılır; aynı `run_id` ile yeniden yazım yeni satır oluşturmaz (kayıt hatasında "Tekrar dene"). Şema kaydı `drift_schemas/` altındadır; güncelliği `tool/drift_kontrol.sh` denetler.

### Açılış

`bootstrap` uygulama destek klasörü altında `content/` ve `user/` açar (`OfflineDataEnvironment`), paketi `ContentPackInstaller` ile kurar, modüllerin `init` çağrısını yapar (hata atan modül eklenmez) ve depoları Riverpod sağlayıcılarına verir. Android'de yedekleme manifestte kapalıdır; iOS'ta iki klasör her açılışta yedekten hariç tutulur.

## Durum yönetimi ve akış

- Riverpod 3: ekran başına `Notifier`/`AsyncNotifier`; `RoundEngine` saf Dart sınıfıdır, `RoundController` onu sarar ve tek bir `Ticker` ile sürer. Enjekte edilenler: `MonotonicElapsed` (süreler; cihaz saati puana girmez), `Clock` (yalnız kaydın zaman damgaları), `AudioService`, `HapticService` ve `QuestionReadAloud`.
- go_router: `/profil-olustur`, `/` (ana), `/ayarlar`, `/tur`, `/sonuc/:runId`, `/siralama`, `/profil`, `/gecmis`, `/kunye`. `UiFeatureModule.routes` ek rotalar ekler. Akıllı Rehber ve "Yarışman Hazır!" kartı ana ekran üzerinde alt sayfa olarak açılır; [Değiştir] `/ayarlar`'ı "bu tur için" kipinde açar.
- Tema: `themeModeProvider` (otomatik/oyun/cam/modern) + `visualQualityProvider` + platform erişilebilirlik bayrakları.

## Genişleme noktaları (Dal 2 için)

```dart
// packages/ilim_core (saf Dart)
abstract interface class FeatureModule {
  String get id;
  List<LeaderboardSource> get leaderboardSources; // "Herkes" sekmesi
  IntentParser? get intentParser;             // yapay zekâ ayrıştırıcısı (yoksa kural tabanlı)
  Future<void> init(ModuleContext context);   // OutboxReader, ContentPackSource erişimi
}

// packages/ilim_features (Flutter)
abstract interface class UiFeatureModule implements FeatureModule {
  List<RouteBase> get routes;                 // go_router rotaları
  List<HomeCardBuilder> get homeCards;        // ana ekrana ek kartlar
  List<SettingsSectionBuilder> get settingsSections;
}
```

Avatar seçicisine sekme eklemek isteyen modül ayrıca `AvatarTabModule` (`ilim_features`, `module_api.dart`) uygular; modül yoksa ya da `null` döndürürse sekme görünmez. Sekmenin yaş koşulu modülün işidir (18+ yapay zekâ, ADR 0023).

`ilim_core` Flutter'a bağımlı olmadığı için `RouteBase` gibi Flutter türleri `ilim_features` içindeki ince sarmalayıcıdadır. Dal 2, `ilim_features`'tan yalnızca `package:ilim_features/module_api.dart` dosyasını import eder (ADR 0009).

### Yapay zekâ avatarı (B6; ADR 0027)

```mermaid
flowchart LR
  M[Tanıtım metni<br/>18+ ve onaylı] --> G[AvatarInputGuard<br/>cihazda]
  G -->|temizlenmiş metin, tür, onay yetkisi| S[avatar.suggest]
  S --> K[Korumalar ve PreSendCheck] --> L[LlmProvider]
  L --> O[Çıktı kapısı]
  O -->|AvatarDraft: yalnız kimlikler| B[Cihazda birleştirme<br/>+ yerel öneriyle tamamlama]
  B --> F[Forma uygula, Kaydet]
```

- Elle oluşturma ve yerel öneri Dal 1'dedir (`ilim_core`, `ilim_ui`, `ilim_features`); ağ istemez.
- Kişi türü, ten, saç, saç rengi, başlık, sakal ve yüz cihazda kalır; `AvatarDraft` bu alanları tanımlamaz.
- Dal 2 parçaları: `ilim_online_contracts` (0.3.0), `ilim_online_data/src/avatar`, `ilim_online_features/src/avatar` (`OnlineAvatarModule`), `backend/ilim_server/lib/src/avatar` ve `avatar_endpoint.dart`.
- Onay kaydı ve kurulum kimliği `user.db`'de değil, uygulama destek dizinindeki `yz_avatar.json` dosyasındadır.

## Akıllı Rehber (niyet ayrıştırma)

```dart
abstract interface class IntentParser {
  String get id;                                         // 'rules' | 'llm'
  Future<IntentParseResult> parse(String text, IntentContext context);
}

final class IntentContext {        // yalnızca cihazda kullanılır; hiçbir alanı sağlayıcıya gönderilmez
  final AgeLevel level;
  final ProfileSettings savedSettings;
  final TopicCatalog catalog;      // content.db: konu kimlikleri, adları, takma adları, min_level
}

final class QuizIntent {           // şema v3; yalnızca kurulabilir niyetler
  final QuizIntentKind kind;       // createRound | reviewMistakes
  final TopicSelection? topics;    // null = belirtilmedi; MixedTopics | SelectedTopics
  final int? questionCount; final Difficulty? difficulty; final QuizMode? timeMode;
}

sealed class IntentParseResult {}
final class Parsed extends IntentParseResult {
  final QuizIntent intent; final IntentSource source;      // rules | llm
  final int? requestedCount;                               // sayı geçerli değere çekildiyse kullanıcının yazdığı
  final Future<void> Function()? reportMisunderstanding;   // Dal 1'de null, Dal 2'de dolu
}
final class Unclear extends IntentParseResult { final List<String> suggestedTopicIds; }
final class Refused extends IntentParseResult { final RefusalReason reason; final List<String> suggestedTopicIds; }
```

JSON'daki `intent: unclear` ve `intent: refuse` değerleri `Unclear` ve `Refused` sonuçlarına eşlenir; `QuizIntent` onları taşımaz (ADR 0015).

Akış: metin → `IntentParser` → `IntentValidator` (şema v3: `content/schema/niyet.schema.json`, ADR 0015) → `IntentResolver` (kayıtlı ayarlar, seviye filtresi, bankadaki soru sayısı, `MistakeRepository`) → `RoundConfig` → "Yarışman Hazır!" kartı → [Başla] → `RoundEngine`. Dal 1'de `RuleBasedIntentParser` kullanılır. Dal 2'de `OnlineModule.intentParser` bir `LlmIntentParser` verir; bu sınıf kural tabanlı ayrıştırıcıyı yedek olarak içinde taşır. Yapay zekâ çıktısı hiçbir zaman ekranda metin olarak gösterilmez. Ayrıntı: `docs/08-yapay-zeka.md`.

## Test katmanları

Bkz. `docs/10-test-stratejisi.md`: birim (ilim_core), depo (bellek içi drift), widget + golden (üç tema), entegrasyon (çevrimdışı tam tur), sunucu (Dal 2, gömülü PostgreSQL; Docker Compose isteğe bağlı).
