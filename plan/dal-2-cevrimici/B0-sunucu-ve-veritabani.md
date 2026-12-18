# B0 · Sunucu ve veritabanı

**Amaç:** Çevrimiçi özelliklerin temeli olan Serverpod sunucusu, PostgreSQL ve ortak sözleşme paketi. Dal 1'e dokunmadan eklenir.

**Önkoşul:** Dal 1 tamam (A7) **veya** erken YZ hattı için A3 tamam (ADR 0008). Erken hatta yalnızca `backend/` ve `ilim_online_*` paketleri değişir. ADR 0008 istisnası (kullanıcı onayı, 2026-12-18): kök `pubspec.yaml` ve `pubspec.lock`, `tool/*`, CI, `.gitignore` ve `docs/` dosyalarına **yalnız ekleme** yapılabilir; Dal 1 paketlerine ve `apps/` klasörüne dokunulmaz. Ortam: Windows'ta `PUB_CACHE` ve `SERVERPOD_PG_CACHE_DIR` ASCII klasör olmalı (`docs/14-sunucu-isletim.md`); Serverpod CLI 4.2.0.

**Model ve efor (otomatik, `/asama-yurut`):** Plan `planlayici-opus` (Opus · high) · Uygulama `uygulayici-sonnet` (Sonnet · high). **Ultracode ve araştırma:** planlamadan önce /deep-research (barındırma ve KVKK) (istemler `.claude/asama-ayarlari.json`). **Erken YZ hattı:** A3 tamam olunca başlayabilir.

**İlgili skill'ler:** `cevrimdisi-sinir`, `cocuk-gizliligi`.

**Karar kayıtları:** ADR 0004 (sunucu, Kabul), ADR 0019 (çözümleme ve paket yerleşimi), ADR 0020 (barındırma, KVKK ve veri yaşam döngüsü: Önerildi, **danışman onayı bekliyor**), ADR 0021 (sunucu hakemliği ve türev tablolar). Kanıt: `docs/arastirma/2026-12-18-b0-surum-dogrulama.md`. Runbook: `docs/14-sunucu-isletim.md`.

## Kapsam

1. **Sunucu:** `backend/ilim_server`, Serverpod **4.2.0** (bütün `serverpod*` paketleri ve CLI tam sabit; Flutter/Dart yükseltilmez). `backend/` **ayrı pub workspace kökü** ve ayrı kilittir (`ilim_backend`; `serverpod_database` ile `drift_dev` arasındaki `sqlparser` çakışması, ADR 0019); `ilim_core` ve `ilim_online_contracts`'a path bağımlılığıyla bağlanır.
2. **Veritabanı:** geliştirme ve test Serverpod'un **gömülü PostgreSQL**'i ile (16.13; Docker gerekmez); `docker-compose.yaml` (`postgres:17`) yalnız isteğe bağlı. Staging ve production harici PostgreSQL (`dataPath` yok, `requireSsl: true`). Göçler gerçek PostgreSQL üzerinde testlenir.
3. **Yapılandırma:** `config/{development,test,staging,production}.yaml` depoda (gizli bilgi yok; staging/production adresleri yer tutucu). `config/passwords.yaml` yalnız yerelde ve `.gitignore` listesinde; depoda `passwords.example.yaml`. Üretimde parolalar ortam değişkenlerinden (`SERVERPOD_DATABASE_PASSWORD`, `SERVERPOD_SERVICE_SECRET`). `.env` yalnız isteğe bağlı Compose içindir (`.env.example`, `!.env.example` kuralı). Oturum logu saklaması 30 gün (`sessionLogs`).
4. **Sözleşme paketi:** `packages/ilim_online_contracts` bir **Serverpod shared package**'tır (`.spy.yaml` modelleri). Çalışma zamanı bağımlılığı **yalnız `serverpod_serialization`**; `ilim_core` yalnız dev bağımlılığı (uyum testi). İçerik: `VersionInfo`, `RoundUploadDto`, `AnswerDto`, enum'lar (`QuizModeDto`, `RoundSourceDto`, `DifficultyDto`), saf Dart `app_version.dart` (SemVer), `api_version.dart` ve `round_upload_rules.dart` (yapısal doğrulama). **`readingMs` sözleşmede yoktur** (ADR 0020, kullanıcı kararı); puan alanları ve yerel profil kimliği de yoktur (ADR 0021). Üretilen istemci: `packages/ilim_online_client` (ad kalıbı `ilim_online_*`).
5. **Veritabanı şeması v1:** yalnız **`app_version_policy`** tablosu (tek kayıt, `singletonKey` üzerinde benzersiz indeks, ilk satır göçte; tohum hem `migration.sql` hem `definition.sql` içinde). Diğer tablolar sahip aşamalara bırakıldı: B1 `accounts`, `devices`, `nicknames`, `consents`, `audit_log`; B2 `rounds_raw`, `round_answers_raw`; B3 `weekly_scores`, `fastest_runs`; B4 `pack_releases`. Skor tablolarında istemcinin yazabildiği senkron modlar kullanılmaz.
6. **Uç noktalar:** `VersionEndpoint.get()` → `{apiVersion: "1", minimumSupportedAppVersion, latestAppVersion, maintenance}` (kimlik doğrulamasız, kişisel veri yok; kayıt eksik ya da bozuksa yalnız genel `ApiUnavailableException`). **Sağlık için Serverpod'un yerleşik `/livez`, `/readyz`, `/startupz` uçları** kullanılır (gizli anahtar yokken gövde boş); ayrı bir `health` uç noktası yazılmaz.
7. **Puan köprüsü:** `ilim_core_bridge_test`, `scoring_v2_vectors.json` dosyasındaki **bütün** bölümleri sunucu paketinden koşar (sayı denetimiyle) ve `IstanbulWeek` sınırlarını denetler.
8. **Göç ve işletim:** her göç klasöründe `NOT.md`; ters göç yok (ileri düzeltme göçü); runbook `docs/14-sunucu-isletim.md`.
9. **Kapılar ve CI:** `tool/sunucu_kontrol.sh` (beş adım), `tool/kapi.sh` "Sunucu bağımlılıkları" ve "Sunucu" adımları (`KAPI_SUNUCU=0` atlar), `tool/sinir_kontrol.sh` genişletmesi (contracts ve client'ta sunucu paketleri yasak), `.github/workflows/kapi.yml` `sunucu` işi ve elle tetiklenen `sunucu-pg17` işi.
10. **Barındırma ve KVKK kararı (ADR 0020):** seçenekler, veri en aza indirme, saklama ve silme, yedekler, ayrıştırılmış rıza, yurt dışı aktarım. **Hukuki maddeler danışman onayı bekliyor;** B0 bu onay olmadan "tamam" sayılabilir ama **üretime dağıtım danışman onayına kadar kapalıdır.**

## Kapsam dışı

Hesaplar (B1), tur yükleme ve sunucu puanlaması (B2), sıralama tabloları (B3), paket yayını (B4), `main_online.dart` ve flavor kararı (B1/B5 öncesi; ADR 0019 §11), Serverpod Cloud'a dağıtım (B7), `serverpod_cloud_storage` (bilinçli çıkarıldı), Insights ve web sunucusu, Redis. `audit_log` tablosu B1'e; `NicknameDto` B1'e, `LeaderboardPageDto` B3'e, `PackManifestDto` B4'e bırakıldı. Uygulama tarafı ekranlar yok.

## Kabul ölçütleri

Kutular kapı (2026-12-18, yeşil) ve inceleme sonrası işaretlendi. İşaretsiz kalanlar bilinçli: cihazda `offline_smoke_test` koşmadı; `.env.example` eklenmedi.

| Kabul ölçütü | Test / doğrulama |
|---|---|
| [x] Sunucu gömülü PostgreSQL ile yerelde ayağa kalkıyor; `/livez`, `/readyz`, `/startupz` 200 ve gövde boş; `POST /version` 200 (`apiVersion` `"1"`) | `bash tool/sunucu_kontrol.sh` (e) |
| [x] Göçler boş veritabanında sıfırdan çalışıyor: iki ayrı boş veritabanında başarılı; aynı veritabanında ikinci koşu hata vermiyor ve mükerrer `app_version_policy` satırı oluşmuyor (satır sayısı 1) | `bash tool/sunucu_kontrol.sh` (d); `test/integration/migration_test.dart` |
| [x] Tek kayıt kısıtı ikinci etkin kaydı reddediyor; ilk satır iki SQL dosyasında da var; en son göçte `NOT.md` var; ters göç yok, `NOT.md` geri dönüş notu içeriyor | `migration_test.dart` ("Seed guard"); `sunucu_kontrol.sh` (b); `migrations/*/NOT.md` |
| [x] `VersionEndpoint`: kayıt eksik, `latest < minimum` ve bozuk SemVer durumlarında istemciye yalnız genel hata gidiyor, ayrıntı sızmıyor | `test/integration/version_endpoint_test.dart` |
| [x] `ilim_online_contracts` testleri: DTO anahtar izin listesi ve puan alanlarının (ve `readingMs`'in) yokluğu, yapısal kuralların her biri için olumlu ve olumsuz test, SemVer, Dal 1 yüküyle uyum, çalışma zamanı bağımlılığı yalnız `serverpod_serialization` | `cd packages/ilim_online_contracts && dart test` (`round_upload_dto_test`, `round_upload_rules_test`, `app_version_test`, `version_info_test`, `outbox_payload_compat_test`, `dependency_rules_test`) |
| [x] `ilim_core` puan fonksiyonu sunucudan çağrılabiliyor: `scoring_v2_vectors.json` dosyasındaki bütün bölümler (sayı denetimiyle) ve `IstanbulWeek` sınırları | `cd backend/ilim_server && dart test test/unit/ilim_core_bridge_test.dart` |
| [x] Sürüm tutarlılığı: bütün `serverpod*` bağımlılıkları, iki kilit, CI ve CLI aynı sürümde (4.2.0); üretilen kod güncel | `bash tool/sunucu_kontrol.sh` (a) ve (b) |
| [x] Yapılandırma: dört yapılandırma dosyasında gizli bilgi yok, `passwords.example.yaml` yalnız yer tutucu; `passwords.yaml` ve `.env` depoda değil | `config_test.dart`; `git check-ignore -v backend/ilim_server/config/passwords.yaml` eşleşir; `git ls-files` içinde `passwords.yaml` ve `.env` yok |
| [x] `bash tool/sinir_kontrol.sh` hâlâ yeşil; Dal 1 paketleri ve `apps/` farkı boş; `pubspec.lock` farkı yalnız ekleme (`serverpod_client`, `serverpod_serialization`) | `bash tool/sinir_kontrol.sh`; `bash tool/test/sinir_kontrol_test.sh`; `git diff` |
| [x] ADR 0004 (Kabul), 0019, 0020 (Önerildi, danışman onayı bekliyor), 0021 ve runbook (`docs/14-sunucu-isletim.md`) yazıldı; `docs/01`, `03` §7, `09`, `10`, `11` güncel | Belge incelemesi; ADR dizini tutarlı |
| [x] Kapı: `bash tool/kapi.sh` (sunucu adımı dahil) yeşil | `bash tool/kapi.sh` |
| [ ] Çevrimdışı gerileme testi: `offline_smoke_test` cihazda koşmadı (A3–A6'dan açık iş); bu aşamada Dal 1 farkı boş olduğu için yeni risk yok | Dal 1 farkı boş (`git diff`); cihaz koşusu açık |
| [x] Üretime dağıtım yapılmadı; ADR 0020 danışman onayı bekliyor | ADR 0020 durumu; `production.yaml` yer tutucu |
| [ ] `.env.example` isteğe bağlıdır ve **eklenmedi**: `.claude` izin kuralı (`./.env.*`) yazmayı engelledi. İçeriği (`ILIM_DEV_DB_PASSWORD` yer tutucusu) `backend/ilim_server/README.md` ve `docker-compose.yaml` başlığındadır; elle eklenecek | `git ls-files` içinde `.env` yok; README ve Compose başlığı |

## Kapı

`bash tool/kapi.sh` (sunucu adımı dahil; `KAPI_SUNUCU=0` atlar) ve `bash tool/sunucu_kontrol.sh`. CI: `sunucu` işi (ilk gerçek koşu henüz yok).

## Claude Code istemi

```
/asama-yurut B0
Ek not: Serverpod 4.2.0 sabit (ADR 0019); önce docs/arastirma/2026-12-18-b0-surum-dogrulama.md ve ADR 0004, 0019, 0020, 0021'i oku.
Gizli bilgileri backend/ilim_server/config/passwords.yaml içine koy (yalnız yerel, gitignore'da; depoda yalnız passwords.example.yaml).
Gerçek passwords.yaml ve .env dosyalarını okuma, hiçbir gizli değeri koda, loga ya da depoya yazma; .env yalnız isteğe bağlı Compose içindir.
Dal 1 paketlerine ve apps/ klasörüne dokunma. ADR 0020'deki hukuki maddeleri kesinleştirme: danışman onayı bekliyor.
Bu aşamada yalnız app_version_policy tablosu ve VersionEndpoint var; diğer tablolar ve DTO'lar sahip aşamalara bırakıldı.
```

## Riskler

- **Çözümleme (çözüldü):** `serverpod_database` `sqlparser ^0.45.1`, Dal 1 `drift_dev` `^0.46.0` ister; `backend/` ayrı kök (ADR 0019). Contracts'a çalışma zamanı `ilim_core` bağımlılığı eklenirse backend çözümlemesi çöker.
- **PostgreSQL ana sürümü:** testler 16.13'te koşar; Serverpod Cloud'un PostgreSQL sürümü bilinmiyor [DOĞRULANMADI: kaynak sayfada yok, Serverpod'a sorulacak]. Üretimde PG 17 seçilirse dağıtımdan önce `sunucu-pg17` işi zorunludur (ilk koşusu yapılmadı).
- **Barındırma, KVKK ve maliyet:** ADR 0020 danışman onayı ve araştırma bekliyor; fiyatlar "araştırılacak" (yalnız Serverpod Cloud verisi bilinen, tahmin etiketli). Öğrenci bütçesini `docs/11-kapasite-plani.md` ile karşılaştır; bütçe tavanı kullanıcıdan alınacak.
- **Serverpod Cloud'da path bağımlılığı:** `ilim_core` ve `ilim_online_contracts` path bağımlılığıyla dağıtım denenmedi (B7).
- **Windows ortamı:** ASCII `SERVERPOD_PG_CACHE_DIR`; testten sonra açık kalan gömülü PG; `dart.bat` süreç ağacı (runbook).
- **Linux'ta doğrulanamayanlar:** `sunucu_kontrol.sh` (pgrep, mawk), `serverpod generate` deterministikliği; CI'da ilk koşuda görülecek.
- **Sorgu logu:** kalıcı sorgu logunu tek başına kapatan ayar yok; karar B1'de (ADR 0020).
- **Serverpod sürüm farkları:** oluşturulan proje şablonunu esas al; yükseltme prosedürü ADR 0019 §6.
