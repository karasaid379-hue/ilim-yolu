# Sunucu işletimi (runbook)

Dal 2 sunucusunun (`backend/ilim_server`, Serverpod 4.2.0) yerel çalıştırma, kapı, yapılandırma, göç, yedek ve sorun giderme el kitabı. Karar kayıtları: ADR 0004 (sunucu), ADR 0019 (çözümleme ve yerleşim), ADR 0020 (barındırma ve KVKK; **danışman onayı bekliyor**), ADR 0021 (sunucu hakemliği).

> **Üretime dağıtım kapalıdır.** ADR 0020 danışman onayı alınana kadar `staging` ve `production` yapılandırmalarındaki adresler yer tutucudur (`.invalid`). Geliştirme ve staging ortamlarında gerçek çocuk verisi kullanılmaz.

## 1. Ortam

| Ayar | Değer | Not |
|---|---|---|
| Dart / Flutter | 3.14.3 / 3.50.3 | Serverpod 4.2.0 için yükseltme gerekmez |
| `PUB_CACHE` | ASCII klasör (ör. `C:\pub-cache`) | Windows kullanıcı yolunda `İ` varsa zorunlu (CLAUDE.md) |
| `SERVERPOD_PG_CACHE_DIR` | **ASCII** klasör (öneri: `C:\serverpod-pg`) | Gömülü PostgreSQL ikilileri buraya iner. Boşsa Windows'ta `%LOCALAPPDATA%` kullanılır ve `İ` içeren yolda bozulur; `sunucu_kontrol.sh` ASCII olmayan değeri reddeder |
| `PATH` | Windows'ta `C:\pub-cache\bin` | `serverpod.bat` için. Git Bash: `PATH="/c/pub-cache/bin:$PATH"` ya da `serverpod.bat` yaz |
| Serverpod CLI | 4.2.0 | `dart pub global activate serverpod_cli 4.2.0` |

Kalıcı kullanıcı ortam değişkeni (`SERVERPOD_PG_CACHE_DIR`) ve PATH ayarı kullanıcıya önerilir; ajanlar bunları değiştirmez. Komut başına geçici verilebilir:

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

`sunucu_kontrol.sh` adımları: (a) sürüm tutarlılığı, (b) üretilen kod güncel mi + tohum satırı, (c) `dart analyze` ve `dart test`, (d) sıfırdan göç iki ayrı boş kümede ve ikinci koşu, (e) duman testi (`/livez`, `/readyz`, `/startupz` ve `POST /version`). Duman testi ve göç `--mode test` ile koşar; geliştirme verisine ve 8080/8081/8090 portlarına dokunmaz. Betik yalnız kendi başlattığı gömülü PostgreSQL'i ve sunucu sürecini durdurur. Aynı anda tek koşu vardır: betik `backend/ilim_server/.serverpod/.sunucu_kontrol.lock` kilidini (içinde PID) alır; ikinci eşzamanlı koşu "başka bir sunucu_kontrol koşusu sürüyor" diyerek çıkar. Sahibi ölmüş (bayat) kilit kendiliğinden kaldırılır; takılı kalırsa ve başka koşu yoksa o klasörü silin.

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
- Geri yükleme tatbikatı: yedek al → boş bir veritabanına geri yükle → silme listesini uygula → `--apply-migrations` ile şemayı doğrula → `VersionEndpoint` duman testi. Sonuç ilgili göçün `NOT.md` dosyasına ve `PROGRESS.md`'ye yazılır. B7'de ayrıca tatbikat yapılır.

## 8. PostgreSQL 17 kuralı

B0 testleri gömülü PostgreSQL 16.13 üzerinde koşar. Serverpod Cloud'un PostgreSQL sürümü bilinmiyor [DOĞRULANMADI: kaynak sayfada yok, Serverpod'a sorulacak]. **Üretimde PostgreSQL 17 seçilirse (ya da test edilenden farklı bir ana sürüm kullanılacaksa), dağıtımdan önce CI'daki `sunucu-pg17` işi yeşil olmak zorundadır** (ADR 0004). İş elle tetiklenir (`workflow_dispatch`), bir `postgres:17` servis konteynerine ortam değişkenleriyle (bkz. 4) göçü iki kez uygular. İşin ilk gerçek koşusu henüz yapılmadı ve yerelde çalıştırılamadı; ilk koşuda doğrulanmalıdır. Ayrıca bu iş B7 yayın kontrol listesindedir.

## 9. Sağlık uçları ve sürüm uç noktası

- **Sağlık uçları** Serverpod'a yerleşiktir: `GET /livez`, `GET /readyz`, `GET /startupz`. Sağlıklıyken 200 döner. `SERVERPOD_HEALTH_CHECK_SECRETS` tanımlı değilken **gövde boştur** (ayrıntı sızmaz); `sunucu_kontrol.sh` bunu denetler. Gizli anahtarlı ayrıntı gövdesi (`healthCheckSecrets`) B7'de, izleme kurulurken yapılandırılır.
- **`VersionEndpoint.get()`** kimlik doğrulaması gerektirmez ve kişisel veri döndürmez. Dönüş `VersionInfo`: `{apiVersion: "1", minimumSupportedAppVersion, latestAppVersion, maintenance}`. Örnek: `POST /version` gövde `{"method":"get"}`.
  - Kaynak `app_version_policy` tablosudur: tek satır, `singletonKey = 'active'` benzersiz indeksi. İlk satır göçte eklenir.
  - Kayıt yoksa, sürüm metni geçerli SemVer değilse ya da `latestAppVersion < minimumSupportedAppVersion` ise istemciye yalnız genel `ApiUnavailableException(code: service_unavailable)` gider; neden yalnız sunucu logunda veri içermeyen kısa bir kodla yazılır (`version_policy_missing`, `version_policy_invalid_version`, `version_policy_latest_below_minimum`, `version_policy_read_failed`).
  - İstemci, `minimumSupportedAppVersion`'dan eski sürümü uyarır; `maintenance` bakım bildirir. Politika satırını güncellemenin işletim yolu (yönetim arayüzü yok) B7'de kararlaştırılır.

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
