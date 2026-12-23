# Sunucu işletimi (runbook)

Dal 2 sunucusunun (`backend/ilim_server`, Serverpod 4.2.0) yerel çalıştırma, kapı, yapılandırma, göç, yedek ve sorun giderme el kitabı. Karar kayıtları: ADR 0004 (sunucu), ADR 0019 (çözümleme ve yerleşim), ADR 0020 (barındırma ve KVKK; **danışman onayı bekliyor**), ADR 0021 (sunucu hakemliği).

> **Üretime dağıtım kapalıdır.** ADR 0020 danışman onayı alınana kadar `staging` ve `production` yapılandırmalarındaki adresler yer tutucudur (`.invalid`). Geliştirme ve staging ortamlarında gerçek çocuk verisi kullanılmaz.

## 1. Ortam

| Ayar | Değer | Not |
|---|---|---|
| Dart / Flutter | 3.14.3 / 3.50.3 | Serverpod 4.2.0 için yükseltme gerekmez |
| `PUB_CACHE` | ASCII klasör (ör. `C:\pub-cache`) | Windows kullanıcı yolunda `İ` varsa zorunlu |
| `SERVERPOD_PG_CACHE_DIR` | **ASCII** klasör (öneri: `C:\serverpod-pg`) | Gömülü PostgreSQL ikilileri buraya iner. Boşsa Windows'ta `%LOCALAPPDATA%` kullanılır ve `İ` içeren yolda bozulur; `sunucu_kontrol.sh` ASCII olmayan değeri reddeder |
| `PATH` | Windows'ta `C:\pub-cache\bin` | `serverpod.bat` için. Git Bash: `PATH="/c/pub-cache/bin:$PATH"` ya da `serverpod.bat` yaz |
| Serverpod CLI | 4.2.0 | `dart pub global activate serverpod_cli 4.2.0` |

Kalıcı kullanıcı ortam değişkeni (`SERVERPOD_PG_CACHE_DIR`) ve PATH ayarı önerilir; betikler bunları değiştirmez. Komut başına geçici verilebilir:

```bash
SERVERPOD_PG_CACHE_DIR='C:\serverpod-pg' dart test
```

Tüm `serverpod` çağrılarında `--no-analytics --no-interactive` kullanılır.

## 2. Kapılar

```bash
bash tool/sunucu_kontrol.sh     # depo kökünden; beş adım (ADR 0019 §9)
bash tool/kapi.sh               # "Sunucu bağımlılıkları" ve "Sunucu" adımları dahil
KAPI_SUNUCU=0 bash tool/kapi.sh # sunucu adımını atlar (CI'daki Linux "kapi" işi)
```

`sunucu_kontrol.sh` adımları: (a) sürüm tutarlılığı, (b) üretilen kod güncel mi + tohum satırı, (c) `dart analyze` ve `dart test`, (d) sıfırdan göç iki ayrı boş kümede ve ikinci koşu, (e) duman testi (`/livez`, `/readyz`, `/startupz`, `POST /version`, Akıllı Rehber ucu ve avatar ucu: politika, onay, öneri, geri çekme, ret; sahte sağlayıcı ve geçici imza anahtarıyla). Duman testi ve göç `--mode test` ile koşar; geliştirme verisine ve 8080/8081/8090 portlarına dokunmaz. Betik yalnız kendi başlattığı gömülü PostgreSQL'i ve sunucu sürecini durdurur. Aynı anda tek koşu vardır: betik `backend/ilim_server/.serverpod/.sunucu_kontrol.lock` kilidini (içinde PID) alır; ikinci eşzamanlı koşu "başka bir sunucu_kontrol koşusu sürüyor" diyerek çıkar. Sahibi ölmüş (bayat) kilit kendiliğinden kaldırılır; takılı kalırsa ve başka koşu yoksa o klasörü silin.

CI (`.github/workflows/kapi.yml`): `sunucu` işi her itmede koşar; `sunucu-pg17` işi yalnız elle tetiklenir (bkz. 8). Her iki işin ilk gerçek koşusu henüz yapılmadı.

Elle komutlar:

```bash
cd backend && dart pub get                                  # backend ayrı kök (ana kök `dart pub get` backend'i çözmez)
cd backend/ilim_server && serverpod.bat --no-analytics --no-interactive generate
cd backend/ilim_server && dart analyze
cd backend/ilim_server && dart test
```

## 3. Yapılandırma ve gizli bilgi

- `backend/ilim_server/config/{development,test,staging,production}.yaml` **depoda** durur ve gizli bilgi içermez (`config_test` tarar). Staging ve production adresleri yer tutucudur; gerçek adresler dağıtımda ortam değişkenleriyle ya da onaylı bir değişiklikle verilir.
- `config/passwords.yaml` yalnız **yerelde** bulunur ve `.gitignore` listesindedir (`git check-ignore -v backend/ilim_server/config/passwords.yaml` eşleşmeli; `git ls-files` içinde olmamalı). Depoda yalnız **`config/passwords.example.yaml`** (yer tutucu değerli şablon) vardır: kopyalayıp `passwords.yaml` yapın ve değerleri kendi makinenizde ürettiğiniz rastgele değerlerle doldurun. Gerçek değerleri sohbete, loga, koda ya da depoya yazmayın; ajanlar `passwords.yaml` dosyasını okumaz.
- **Üretimde** `passwords.yaml` kullanılmaz: gizli değerler ortam değişkenlerinden (`SERVERPOD_DATABASE_PASSWORD`, `SERVERPOD_SERVICE_SECRET`; isteğe bağlı `SERVERPOD_HEALTH_CHECK_SECRETS`) ya da barındırıcının gizli yönetiminden gelir. Serverpod, özel parolalar için `SERVERPOD_PASSWORD_*` ortam değişkeni biçimini de destekler; B0'da kullanılmaz, B1'de özel parola eklenirse ad Serverpod kaynağından doğrulanır.
- `.env` yalnız (isteğe bağlı) Docker Compose içindir; depoya girmez (`.gitignore`: `.env`, `.env.*`, istisna `!.env.example`).
- `sunucu_kontrol.sh`, `passwords.yaml` yoksa gizli değerleri bellekte, geçici ve rastgele üretir; yazdırmaz ve yazmaz. `SUNUCU_KONTROL_GECICI_GIZLI=1` ile (`passwords.yaml` olsa da) bu yol zorlanır. Rastgele parola kalıcı test kümesini bozmaz: gömülü PostgreSQL var olan kümede her açılışta parolayı o açılışın değerine yeniden yazar, yerel soket zaten `trust`tır (ADR 0019 §9).

## 4. Harici veritabanı ortam değişkenleri

`development.yaml` ve `test.yaml` gömülü PostgreSQL'i `database.dataPath` ile açar. Harici bir veritabanına (Compose, `sunucu-pg17`, staging, üretim) geçmek yapılandırma dosyasına dokunmadan ortam değişkenleriyle yapılır; ortam değişkeni dosyadaki değerin üstüne yazılır. Adlar `serverpod_shared 4.2.0` kaynağından doğrulanmıştır ve `backend/ilim_server/README.md` ve `tool/sunucu_kontrol.sh` ile birebir aynıdır:

| Ortam değişkeni | Anlam |
|---|---|
| `SERVERPOD_DATABASE_DATA_PATH` | Gömülü PostgreSQL veri klasörü. **Boş (`""`)** verilirse gömülü PostgreSQL kapanır (harici veritabanı) |
| `SERVERPOD_DATABASE_HOST` | Veritabanı adresi |
| `SERVERPOD_DATABASE_PORT` | Veritabanı portu (Compose varsayılanı 8090) |
| `SERVERPOD_DATABASE_NAME` | Veritabanı adı |
| `SERVERPOD_DATABASE_USER` | Veritabanı kullanıcısı |
| `SERVERPOD_DATABASE_PASSWORD` | Veritabanı parolası (gizli; dosyaya yazılmaz) |
| `SERVERPOD_SERVICE_SECRET` | Servis sırrı (gizli) |
| `SERVERPOD_API_SERVER_PORT`, `SERVERPOD_API_SERVER_PUBLIC_PORT`, `SERVERPOD_API_SERVER_PUBLIC_HOST` | API portu ve herkese açık adres (yer tutucuları dağıtımda geçersiz kılar) |
| `SERVERPOD_HEALTH_CHECK_SECRETS` | Sağlık uçlarının ayrıntı gövdesi için sırlar (B7; bkz. 9) |

Staging ve production dosyalarında `database.requireSsl: true`'dur.

## 5. Docker Compose (isteğe bağlı)

Varsayılan geliştirme yolu gömülü PostgreSQL'dir; Docker gerekmez. `backend/ilim_server/docker-compose.yaml` üretimle aynı ana sürümde (PostgreSQL 17) denemek isteyenler içindir: `postgres:17`, kalıcı volume, yalnız `127.0.0.1` üzerinde dinleyen port (varsayılan 8090). Parola dosyada yoktur: `ILIM_DEV_DB_PASSWORD` ortam değişkeninden (ya da depoya girmeyen yerel `.env`'den) gelir. Doğrulama (konteyner başlatmaz):

```bash
cd backend/ilim_server && ILIM_DEV_DB_PASSWORD=ornek docker compose config
```

Compose yolu B0'da yerelde çalıştırılmadı (Docker hizmeti kapalıydı); yalnız `docker compose config` ile doğrulandı. Ayrıntılı komutlar `backend/ilim_server/README.md` içindedir.

## 6. Göç prosedürü

- **Ters göç (down) yoktur.** Sorunlu göç geri alınmaz; **ileri düzeltme göçü** yazılır. Geri dönüş yalnız yedekten geri yükleme iledir (bkz. 7).
- Göç oluşturma: `cd backend/ilim_server && serverpod.bat --no-analytics --no-interactive create-migration --tag <ad>`. Klasör adı `<UTC zaman damgası>-<tag>` olur.
- **Her göç klasöründe `NOT.md` olur** (Serverpod okumaz; elle eklenir): önceki ve yeni şema sürümü, değişiklik özeti, veri kaybı riski, geri dönüşte yedekten geri yükleme gerekip gerekmediği, ileri düzeltme yöntemi, canlı öncesi yedek ve geri yükleme denendi mi. `migration_test` en son göçte `NOT.md` varlığını denetler.
- **Tohum kuralı:** `app_version_policy` ilk satırı **hem `migration.sql` hem `definition.sql`** içinde olmak zorundadır (Serverpod boş veritabanında en son göçün `definition.sql` dosyasını uygular; `create-migration` her göçte `definition.sql`'i baştan üretir ve elle eklenen tohum kaybolur). Yeni göçte tohum satırı iki dosyaya elle taşınır; "Seed guard" testi ve `sunucu_kontrol.sh` (b) bunu denetler.
- **Canlı veri varken:** göçten önce **yedek alınır ve geri yükleme gerçekten denenir** (boş veritabanına geri yükle, `--apply-migrations` ile şemanın eşleştiğini doğrula). Bu deneme henüz yapılmadı (b0-v1 `NOT.md`: "Hayır"); üretime çıkmadan önce zorunludur.
- **Veri kaybı riskli göç:** `create-migration` yıkıcı değişikliği `--force` olmadan reddeder (CLI yardımından doğrula). `--force` yalnız yedek alındıktan ve `NOT.md` yazıldıktan sonra, ve mümkünse yıkıcı adımı ikiye bölerek (önce ileri uyumlu ekleme, veri taşıma, sonra eski sütunu kaldıran ayrı bir göç) kullanılır.
- **Repair migration** (`serverpod create-repair-migration`; CLI yardımından doğrula) yalnız **şema sapması** için kullanılır (veritabanı şeması göç tanımından ayrışmışsa); veri düzeltme aracı değildir.
- Uygulama: `dart run bin/main.dart --mode <mod> --role maintenance --apply-migrations`. Beklenen çıktı: ilk koşuda `Applied database migration`, ikincisinde `Latest database migration already applied`.
- Merge çakışması: `migration_registry.txt` çakışırsa Serverpod "çakışan göçü silip yeniden oluşturun" der; yeniden oluşturulan göçte tohum ve `NOT.md` yeniden eklenmelidir.

## 7. Yedek ve geri yükleme

- Serverpod Cloud'da yedeğin hangi planla geldiği, ne kadar saklandığı ve Starter'da olup olmadığı bilinmiyor [DOĞRULANMADI: kaynak sayfada yok, Serverpod'a sorulacak]. Fiyat sayfasında yalnız "Backup storage 0,56 $/GB" ek kullanım kalemi görünür (`docs/arastirma/2026-12-18-b0-surum-dogrulama.md` §6). Yedek süresi dolmadan silinen bir hesabın verisi yedekte yaşar (ADR 0020); süre öğrenilene kadar en kötü durum için tasarlanır.
- Kendi VPS ya da başka sağlayıcıda yedek sıklığı, şifreleme ve süresi bizim kararımızdır (ADR 0020, danışman onayı bekliyor).
- **Geri yüklemeden sonra silme listesini yeniden uygula.** Yedekten geri yükleme silinmiş hesapları geri getirebilir. Hesap silmelerinin listesi (silinen hesap kimlikleri ya da anahtarlı özetleri ve silme tarihi) tutulur; geri yüklemeden hemen sonra, **trafiğe açmadan önce** liste yeniden uygulanır. Listenin biçimi ve saklama süresi ADR 0020'de (danışman onayı bekliyor); süre yedeklerin en uzun ömründen kısa olamaz. Liste B1'de hesap silme ile birlikte hayata geçer; B0'da silinecek hesap yoktur.
- Geri yükleme tatbikatı: yedek al → boş bir veritabanına geri yükle → silme listesini uygula → `--apply-migrations` ile şemayı doğrula → `VersionEndpoint` duman testi. Sonuç ilgili göçün `NOT.md` dosyasına yazılır. B7'de ayrıca tatbikat yapılır.

## 8. PostgreSQL 17 kuralı

B0 testleri gömülü PostgreSQL 16.13 üzerinde koşar. Serverpod Cloud'un PostgreSQL sürümü bilinmiyor [DOĞRULANMADI: kaynak sayfada yok, Serverpod'a sorulacak]. **Üretimde PostgreSQL 17 seçilirse (ya da test edilenden farklı bir ana sürüm kullanılacaksa), dağıtımdan önce CI'daki `sunucu-pg17` işi yeşil olmak zorundadır** (ADR 0004). İş elle tetiklenir (`workflow_dispatch`), bir `postgres:17` servis konteynerine ortam değişkenleriyle (bkz. 4) göçü iki kez uygular. İşin ilk gerçek koşusu henüz yapılmadı ve yerelde çalıştırılamadı; ilk koşuda doğrulanmalıdır. Ayrıca bu iş B7 yayın kontrol listesindedir.

## 9. Sağlık uçları ve sürüm uç noktası

- **Sağlık uçları** Serverpod'a yerleşiktir: `GET /livez`, `GET /readyz`, `GET /startupz`. Sağlıklıyken 200 döner. `SERVERPOD_HEALTH_CHECK_SECRETS` tanımlı değilken **gövde boştur** (ayrıntı sızmaz); `sunucu_kontrol.sh` bunu denetler. Gizli anahtarlı ayrıntı gövdesi (`healthCheckSecrets`) B7'de, izleme kurulurken yapılandırılır.
- **`VersionEndpoint.get()`** kimlik doğrulaması gerektirmez ve kişisel veri döndürmez. Dönüş `VersionInfo`: `{apiVersion: "1", minimumSupportedAppVersion, latestAppVersion, maintenance}`. Örnek: `POST /version` gövde `{"method":"get"}`.
  - Kaynak `app_version_policy` tablosudur: tek satır, `singletonKey = 'active'` benzersiz indeksi. İlk satır göçte eklenir.
  - Kayıt yoksa, sürüm metni geçerli SemVer değilse ya da `latestAppVersion < minimumSupportedAppVersion` ise istemciye yalnız genel `ApiUnavailableException(code: service_unavailable)` gider; neden yalnız sunucu logunda veri içermeyen kısa bir kodla yazılır (`version_policy_missing`, `version_policy_invalid_version`, `version_policy_latest_below_minimum`, `version_policy_read_failed`).
  - İstemci, `minimumSupportedAppVersion`'dan eski sürümü uyarır; `maintenance` bakım bildirir. Politika satırını güncellemenin işletim yolu (yönetim arayüzü yok) B7'de kararlaştırılır.

## 9a. Akıllı Rehber çevrimiçi anlama (B5)

Kararlar: ADR 0026 (ana sağlayıcı: Claude Haiku 5.5; staging ve production kilitli), ADR 0022 (Gemini) ve ADR 0025 (kendi sunucumuzda Qwen 3.8 27B; ikisi de kodda durur, ölçüm ve ana yolda yerlerini 0026 aldı), ADR 0023 (yaş ve onay), ADR 0024 (çalışma kuralları). Yapılandırma `backend/ilim_server/lib/src/assistant/assistant_config.dart` içinde okunur ve doğrulanır; geçersiz değerde sunucu **başlamaz** ve logda yalnız değer içermeyen kısa bir kod görünür (`provider_invalid`, `gemini_tier_invalid`, `gemini_free_tier_remote`, `gemini_production_blocked`, `fake_provider_remote`, `dev_token_remote`, `dev_token_weak`, `gemini_key_missing`, `spend_limit_invalid`, `free_limit_invalid`, `provider_not_disclosed`, `selfhosted_production_blocked`, `selfhosted_base_url_missing`, `selfhosted_base_url_invalid`, `selfhosted_base_url_insecure`, `selfhosted_model_invalid`, `selfhosted_model_not_disclosed`, `selfhosted_thinking_invalid`, `anthropic_production_blocked`, `anthropic_key_missing`, `anthropic_thinking_invalid`).

### Sunucu ortam değişkenleri

| Ortam değişkeni | Varsayılan | Anlam |
|---|---|---|
| `ASSISTANT_ENABLED` | geliştirme/test `true`, staging/production `false` | Uç genel olarak açık mı (`true`/`false`) |
| `ASSISTANT_PROVIDER` | geliştirme/test `fake`, staging/production `none` | `none`, `fake`, `gemini`, `selfhosted`, `anthropic`. `fake` uzak kipte reddedilir. `anthropic` staging, production ve tanınmayan her kipte reddedilir (`kAnthropicProductionCleared = false`, ADR 0026). `selfhosted` production'da reddedilir (`kSelfHostedProductionCleared = false`, ADR 0025); staging'de yalnız `https` adresle. Sağlayıcı, güncel bilgilendirme sürümünde (şimdi **3**) adıyla kayıtlı olmalıdır (`kDisclosureProvidersByVersion`; ADR 0023 §2). İstemci `fake` sağlayıcıyla ayarı yalnız **debug** yapısında açabilir; yayın ve profil yapısının izin listesi "Google Gemini", "İlim Yolu sunucusu (Qwen)" ve "Anthropic Claude"dur |
| `SELFHOSTED_BASE_URL` | yok | Kendi model sunucumuzun (vLLM ya da `llama-server`) kök adresi, `/v1` **olmadan** (`https://gpu.ornek`); uç `{adres}/v1/chat/completions` olur. `selfhosted` sağlayıcıda zorunlu. Staging/production'da yalnız `https`; geliştirme/testte `http` yalnız `localhost` ve `127.0.0.1` (ör. SSH tüneli). Kullanıcı bilgisi, sorgu ve parça kabul edilmez. Sağlayıcı `selfhosted` değilse yok sayılır |
| `SELFHOSTED_MODEL` | `Qwen/Qwen3.8-27B` | İstekteki `model` değeri (vLLM `--served-model-name` ile aynı olmalı). Harf, rakam ve `._:/-`, en çok 128 karakter. Bilgilendirmede görünen ad "İlim Yolu sunucusu (Qwen)" olduğu için Qwen ailesinden olmalı; başka model yeni bilgilendirme sürümü ister. Yanıtta, "Yanlış anladı" toplamında, kullanım sayacında ve ölçüm dondurma kaydında görünür |
| `SELFHOSTED_DISABLE_THINKING` | `true` | `true` ise istekte `chat_template_kwargs: {"enable_thinking": false}` gönderilir; `false` ise gönderilmez (Qwen 3.8 için doğrulanmadı, ADR 0025 açık konu 4) |
| `ANTHROPIC_DISABLE_THINKING` | `false` | `true` ise Claude isteğinde `thinking: {"type": "disabled"}` gönderilir; `false` ise düşünme model varsayılanıyla açıktır (çaba düzeyi her durumda `low`). Ölçüm ortasında değiştirilmez. Model sabittir (`claude-haiku-5-5`), ortamdan seçilmez |
| `GEMINI_TIER` | yok | `free` ya da `paid`; sağlayıcı `gemini` ise zorunlu. `free` staging/production'da reddedilir (ücretsiz katman yalnız geliştirme ve sentetik veri) |
| `B5_DAILY_SPEND_LIMIT_USD` | `0` | Staging/production günlük harcama tavanı (ondalık USD). 0: ücretli çağrı yok |
| `B5_DEV_SPEND_LIMIT_USD` | `0` | Geliştirme/test günlük harcama tavanı (ondalık USD). 0: ücretli çağrı yok; `anthropic` geliştirmede de bunu ister (`tool/claude_gelistirme_sunucu.ps1` 1 verir) |
| `B5_FREE_DAILY_REQUEST_LIMIT` | `300` | Ücretsiz katman günlük sağlayıcı çağrısı sınırı. Ölçüm gününde en az **400** olmalı (`content/yz-degerlendirme/README.md`); Gemini ücretsiz kotası bunu ayrıca kısıtlayabilir |
| `B5_FREE_DAILY_TOKEN_LIMIT` | `1000000` | Ücretsiz katman günlük giriş + çıkış token sınırı |
| `ASSISTANT_DEV_ACCESS_TOKEN` | yok | Geliştirici erişim belirteci (en az 32 karakter). Yalnız geliştirme/test kipinde; uzak kipte tanımlıysa sunucu başlamaz. Yerine `passwords.yaml` anahtarı `assistantDevAccessToken` da kullanılabilir. İstemci belirteci `x-ilim-dev-token` başlığında gönderir. Gerçek kullanıcı kimlik doğrulaması değildir |
| `ASSISTANT_TRUSTED_PROXIES` | boş | `X-Forwarded-For` başlığına güvenilen vekil adresleri (virgülle). Boşsa bağlantının uzak adresi kullanılır (ADR 0024) |

**Anthropic anahtarı (`anthropic` sağlayıcısında zorunlu):** Serverpod `getPassword` ile `anthropicApiKey` anahtarından gelir: yalnız süreç ortamında `SERVERPOD_PASSWORD_anthropicApiKey` (Windows'ta `ANTHROPICAPIKEY` adı da aranır) ya da `passwords.yaml`. Düz `ANTHROPIC_API_KEY` ortam değişkeni **okunmaz**. Geliştirmede `tool/claude_gelistirme_sunucu.ps1` anahtarı ekranda göstermeden sorar, dosyaya yazmaz ve sunucu kapanınca ortamdan siler. Sayaç katmanı `paid`'dir: girdi, önbellek yazma, önbellek okuma ve çıktı token'ları ayrı fiyatlarla sayılır (ADR 0026).

**Kendi model sunucumuzun anahtarı (isteğe bağlı):** vLLM `--api-key` ile korunuyorsa anahtar Serverpod `getPassword` ile `selfhostedApiKey` anahtarından gelir (`passwords.yaml` ya da yalnız süreç ortamında `SERVERPOD_PASSWORD_selfhostedApiKey`; Windows'ta `SELFHOSTEDAPIKEY` adı da aranır). Anahtar yoksa `Authorization` başlığı gönderilmez. Geliştirmede `tool/qwen_gelistirme_sunucu.ps1` anahtarı ekranda göstermeden sorar ve dosyaya yazmaz. Sayaçta token fiyatı 0'dır ve katman `none`'dır (USD tavanı uygulanmaz); kurulum/IP hız sınırları, eşzamanlılık, devre kesici ve süre sınırları geçerlidir (ADR 0025).

Gemini anahtarı sunucuda düz bir ortam değişkeninden (ör. `GEMINI_API_KEY`) **okunmaz**; Serverpod `getPassword` ile `geminiApiKey` anahtarından gelir: ya `passwords.yaml` ya da Serverpod'un parola ortam değişkeni `SERVERPOD_PASSWORD_geminiApiKey` (dosyaya yazmadan, yalnız süreç ortamında; geliştirmede `tool/gemini_gelistirme_sunucu.ps1` bu yolu kullanır). Windows'ta Dart ortam adlarını büyük harfe çevirdiği için Serverpod anahtarı `GEMINIAPIKEY` diye kaydeder; `caseTolerantPassword` (assistant_config.dart) büyük harfli adı da arar. Gerçek değer sohbete, loga, koda ya da depoya yazılmaz. Production'da Gemini, ADR 0022 §6 uygunluğu alınana kadar kapalıdır (`kGeminiProductionCleared = false`).

### Araç ortam değişkenleri (sunucu süreci okumaz)

| Ortam değişkeni | Kullanan | Anlam |
|---|---|---|
| `GEMINI_API_KEY` | Yalnız `neden` aracı (`backend/ilim_server/bin/neden_araci.dart`, `--saglayici gemini`) | Açıklama sadeleştirme taslağı için anahtar. Araç gerçek sağlayıcıda katman beyanı ister (`--katman ucretsiz` ya da `--katman ucretli`, varsayılan yok). Yalnız projenin kendi yazdığı, alıntısız açıklama gönderilir; alıntı ya da Arapça harf varsa sağlayıcı çağrılmaz (çıkış kodu 2, "atlandı"). Kullanıcı kararı 2026-12-20 (`content/aciklama-onaylari/README.md`, ADR 0024 ek) |
| `YZ_TEST_KEY` | Yalnız niyet ölçüm aracı (`packages/ilim_online_data/tool/niyet_olcum.dart`) | Şifreli `test-a` setinin 32 baytlık anahtarı. Depoya ve sohbete yazılmaz |

### Uygulama derleme tanımları (`--dart-define`, yalnız `main_online.dart`)

| Tanım | Anlam |
|---|---|
| `SERVER_URL` | Sunucu adresi. Tanımlı değilse ya da geçersizse çevrimiçi modüller kurulmaz (uygulama çevrimdışı davranır) |
| `ASSISTANT_DEV_ACCESS_TOKEN` | Yalnız debug yapısında okunur; release yapısında yok sayılır |

**Vekil ve hata izleme: gövde kaydedilmez (ADR 0024 §11).** Kullanıcının Rehber'e yazdığı metin istek gövdesindedir. Sunucunun önündeki ters vekil (nginx, Caddy, bulut yük dengeleyici) ve sunucu tarafındaki hata izleme aracı (varsa) **istek ve yanıt gövdesini kaydetmeyecek** biçimde ayarlanır; erişim logunda yalnız yöntem, yol, durum kodu ve süre kalır, sorgu dizgisi metin taşımaz. Örnek: nginx'te `$request_body` içeren bir `log_format` kullanılmaz; hata izleme aracında istek gövdesi ve yerel değişken yakalama kapatılır. Bu ayar birim testle kanıtlanamaz; dağıtımda elle denetlenir ve `docs/denetim/b5-cevrimici-anlama-kapisi.md` §7 maddeleri işaretlenir. İstemcide hata izleme SDK'sı yoktur (yasak paket listesi).

### Denetim listesi (dağıtımdan önce)

- [ ] Ters vekil ve hata izleme aracı istek/yanıt gövdesi kaydetmiyor (yukarıdaki paragraf; denetim §7).
- [ ] `ASSISTANT_PROVIDER`, `GEMINI_TIER` ve harcama tavanları ortamda doğru; uzak kipte `ASSISTANT_DEV_ACCESS_TOKEN` tanımlı değil.
- [ ] `geminiApiKey` yalnız barındırıcının gizli yönetiminde ya da yerel `passwords.yaml`'da; depoda ve logda yok.
- [ ] (`anthropic`) `anthropicApiKey` yalnız gizli yönetimde; depoda ve logda yok. Yayın kilidi (`kAnthropicProductionCleared`) ancak ADR 0026 açık konuları kapandıktan sonra ayrı bir değişiklikle açılır.
- [ ] `ASSISTANT_TRUSTED_PROXIES` yalnız gerçek vekil adreslerini içeriyor.
- [ ] (`selfhosted`) `SELFHOSTED_BASE_URL` `https` ve yalnız uygulama sunucusundan erişilebilir (güvenlik duvarı ya da `--api-key`); `selfhostedApiKey` yalnız gizli yönetimde, depoda ve logda yok.
- [ ] (`selfhosted`) Model sunucusu istek ve istem logu tutmuyor: vLLM'de istek logu kapalı (ör. `--disable-log-requests`; sürümde bayrağın adı doğrulanır), `llama-server`'da ayrıntılı istem logu kapalı; GPU sağlayıcısının konsol/log toplama özelliği istem gövdesini yakalamıyor.
- [ ] (`selfhosted`) `SELFHOSTED_MODEL` vLLM `--served-model-name` (ya da `llama-server` model adı) ile aynı ve Qwen ailesinden; `SELFHOSTED_DISABLE_THINKING` ölçümde doğrulanan değerde.
- [ ] (`selfhosted`) Barındırma yeri ve KVKK aktarım yolu ADR 0025 açık konularında kapatıldı; production kilidi (`kSelfHostedProductionCleared`) ancak ondan sonra ayrı bir değişiklikle açılır.

## 9b. Yapay zekâ avatarı (B6)

Karar kaydı: ADR 0027. Denetim listesi: `docs/denetim/b6-yz-avatar.md`. Sağlayıcı, anahtar ve harcama defteri §9a ile ortaktır; sağlayıcı yoksa uçlar `disabled` döner. `anthropic` ile geliştirmede `B5_DEV_SPEND_LIMIT_USD` 0'dan büyük olmalıdır.

### Ortam değişkenleri ve parolalar

| Ad | Varsayılan | Anlam |
|---|---|---|
| `AVATAR_ENABLED` | geliştirme/test `true`, uzak kip `false` | Özellik açık mı. Uzak kipte `true` bugün sunucuyu başlatmaz (kilit) |
| `AVATAR_DAILY_PROVIDER_CALL_LIMIT` | `1000` | Günlük sağlayıcı çağrısı denemesi (UTC günü) |
| `AVATAR_DAILY_TOKEN_LIMIT` | `1000000` | Günlük giriş + çıkış token tavanı |
| `avatarConsentSigningKey` (parola) | yok | Onay yetkisi imza anahtarı; en az 32 bayt rastgele, başka hiçbir parolayla aynı değil. `passwords.yaml` ya da `SERVERPOD_PASSWORD_avatarConsentSigningKey`. Yoksa ya da kısaysa uçlar `disabled` |
| `avatarConsentSigningKeyPrevious` (parola) | yok | Yalnız anahtar değişimi sırasında |

`ASSISTANT_DEV_ACCESS_TOKEN` ve `ASSISTANT_TRUSTED_PROXIES` ortaktır. Sabit sınırlar: kurulum başına 3/dk ve 20/gün, IP başına 15/dk ve 200/gün, eşzamanlı 2 çağrı, metin 200 karakter, `max_tokens` 1024, toplam süre 8,5 sn (bağlantı 1,5 sn, okuma 7 sn). Sayaçlar ve iptal listesi bellektedir; yeniden başlatınca sıfırlanır ve birden çok sunucu örneğine uygun değildir.

### Başlatma ve çalışma kodları

- `avatar_config_invalid: <kod>` (sunucu başlamaz): `enabled_invalid`, `daily_limit_invalid`, `dev_token_remote`, `dev_token_weak`, `consent_key_weak`, `consent_key_missing`, `consent_key_reused`, `consent_key_previous_same`, `avatar_real_traffic_blocked`, `avatar_authorizer_closed`, `avatar_consent_store_in_memory`, `avatar_counter_store_in_memory`, `catalog_load_failed`.
- `avatar_error: <kod>` (işletim): `provider_crash`, `catalog_load_failed`, `ledger_error`, `internal_error`.
- `avatar_security: <kod>` (güvenlik): `consent_signature_invalid`, `consent_binding_mismatch`, `consent_revoked_used`, `request_field_rejected`.
- `avatar_provider_failure <tür> [HTTP kodu]`.

Bu satırlarda metin, yetki, yanıt, kimlik ve IP yoktur.

### İmza anahtarı değişimi (henüz denenmedi)

1. En az 32 baytlık yeni rastgele anahtar üretin; sohbete, loga ya da depoya yazmayın.
2. Eski değeri `avatarConsentSigningKeyPrevious`, yenisini `avatarConsentSigningKey` yapıp sunucuyu yeniden başlatın.
3. En az 15 dakika bekleyin (eski yetkiler dolar).
4. `avatarConsentSigningKeyPrevious` değerini kaldırıp yeniden başlatın.

Anahtar sızdıysa önceki anahtar olarak tutmayın; doğrudan değiştirin (açık yetkiler geçersiz olur, istemci yenisini ister).

### Sağlayıcı dondurma kaydı (ölçümden önce doldurulur; henüz yok)

| Alan | Bugünkü değer |
|---|---|
| Model | `claude-haiku-5-5` |
| İstem | `avatar_suggest_v1` (özeti `prompts/SURUMLER.json`) |
| `max_tokens` / çaba | 1024 / `low` |
| `ANTHROPIC_DISABLE_THINKING` | ölçümde kullanılan değer |
| Süre sınırları | 1,5 / 7 / 8,5 sn |
| Katalog sürümü | 1 |
| Tarih, ölçen, sonuç | boş |

Ölçüm ortasında bu değerler değiştirilmez.

### Log katmanı denetimi (dağıtımdan önce, elle)

Tanıtım metni, istek gövdesi, model yanıtı ve onay yetkisi hiçbir katmanda tutulmaz.

| Katman | Denetim | Tamam |
|---|---|---|
| Uygulama (`debugPrint`) | Yalnız hata türü | [ ] |
| Serverpod oturum ve sorgu logu | `logSessions => false`; tablolarda metin yok | [ ] |
| Sunucu stdout/stderr ve istisnalar | Yalnız sınıf kodu (`sunucu_kontrol` (e) sahte sağlayıcıyla arar) | [ ] |
| Ters vekil / yük dengeleyici | Gövde ve sorgu dizgisi kaydı kapalı | [ ] |
| İstek izleme ve hata raporlama | Gövde ve yerel değişken yakalama kapalı | [ ] |
| Altyapı ve barındırıcı logları | Gövde toplanmıyor | [ ] |
| Sağlayıcı (Anthropic) | Bizim denetimimizde değil; süre bilgilendirmede söyleniyor | [ ] |

## 10. Sorun giderme

| Belirti | Neden ve çözüm |
|---|---|
| `sunucu_kontrol.sh`: "SERVERPOD_PG_CACHE_DIR ASCII dışı..." | Önbellek yolu `İ` gibi harf içeriyor. ASCII klasör ver (`C:\serverpod-pg`) |
| Gömülü PG ikilileri inmiyor ya da sqlite3 hook'u düşüyor | Kullanıcı/önbellek yolu ASCII değil. `PUB_CACHE` ve `SERVERPOD_PG_CACHE_DIR` ASCII yap; depo yolu da ASCII olmalı |
| `serverpod` komutu bulunamadı (Windows) | `C:\pub-cache\bin` PATH'te değil; Git Bash'te `serverpod.bat` yaz ya da PATH'e ekle |
| `dart test` sonrası gömülü PostgreSQL açık kalıyor (Windows) | `withServerpod` testleri bitince Dart süreci gömülü PG'yi kapatmaz (ayrık postmaster). **Önlem:** sunucu testlerini elle `dart test` yerine `bash tool/sunucu_test.sh [dart test argümanları]` ile koştur; betik çıkışta yalnız kendi başlattığı PG'yi kapatır (`tool/sunucu_kontrol.sh` koşarken reddedilir). Zaten açık kalmışsa elle durdur: `"$SERVERPOD_PG_CACHE_DIR/16.13.0-r2/windows-x64/bin/pg_ctl.exe" stop -D backend/ilim_server/.serverpod/test/pgdata -m fast`. Platform ve sürüm klasörü farklıysa `ls "$SERVERPOD_PG_CACHE_DIR"/*/*/bin/pg_ctl*` ile bul. Yalnız kendi başlattığın veri klasörünü durdur |
| Sunucu süreci öldürülünce gömülü PG çocukları yaşıyor (Windows) | `dart` bir `.bat` sarmalayıcıdır. Süreç ağacını öldür: `taskkill //F //T //PID <winpid>` (Git Bash'te `/proc/<pid>/winpid`) |
| `withServerpod` testi "No migrations found in project" ile düşüyor | `serverpod generate`'ten sonra `create-migration` çalıştırılmamış |
| `backend` içinde `dart pub get` "ilim_online_contracts ... is forbidden" | Contracts ya da `ilim_core` içine çalışma zamanı workspace bağımlılığı (`any`) eklenmiş; ADR 0019 §4 |
| `ambiguous_export` (`Protocol`) | `ilim_online_client.dart` contracts'ı `hide Protocol` ile dışa aktarmalı |
| "Seed guard" ya da `sunucu_kontrol.sh` (b) tohum hatası | Yeni göçte tohum satırı iki SQL dosyasına taşınmamış (bkz. 6) |
| `dart compile kernel` "No 'main' method found" | Kütüphane dosyası verilmiş; `bin/main.dart` ile dene |
| Sağlık ucu 200 ama gövde boş | Beklenen davranış (`SERVERPOD_HEALTH_CHECK_SECRETS` yok) |

## 11. Açık işletim konuları

- Üretim barındırma ve yedek kararı: ADR 0020 (araştırma ve danışman onayı).
- `sunucu` ve `sunucu-pg17` CI işlerinin ilk gerçek koşusu; Linux'ta `sunucu_kontrol.sh` (pgrep, mawk, `generate` deterministikliği) doğrulanmadı.
- Cloud'da `ilim_core` ve `ilim_online_contracts` path bağımlılığıyla dağıtım (B7, ADR 0019).
- Sorgu logu kararı (B1), `healthCheckSecrets` (B7), politika satırı güncelleme yolu (B7).
