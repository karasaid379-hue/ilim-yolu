# ilim_server

İlim Yolu çevrimiçi sunucusu (Dal 2, erken YZ hattı, ADR 0008). Serverpod 4.2.0.

## Yerleşim

- `backend/` kendi pub workspace kökü ve kendi `pubspec.lock` dosyasıdır; ana
  workspace'e girmez (`sqlparser` sürüm çakışması, bkz.
  `docs/arastirma/2026-12-18-b0-surum-dogrulama.md`).
- Sözleşmeler `packages/ilim_online_contracts` (Serverpod shared package),
  üretilen istemci `packages/ilim_online_client`. İkisi ana workspace
  üyesidir; sunucu contracts ve `ilim_core`'a path ile bağlanır.
- Puan hesabı `ilim_core`'dadır; sunucuda ikinci bir formül yazılmaz.

## Komutlar

Windows'ta `serverpod` komutu için `C:\pub-cache\bin` PATH'te olmalıdır
(Git Bash'te `PATH="/c/pub-cache/bin:$PATH"`). Gömülü PostgreSQL ikilileri için
`SERVERPOD_PG_CACHE_DIR` ASCII bir klasör olmalıdır (ör. `C:\serverpod-pg`).

```bash
cd backend && dart pub get
cd backend/ilim_server && serverpod.bat --no-analytics --no-interactive generate
cd backend/ilim_server && dart analyze
cd backend/ilim_server && SERVERPOD_PG_CACHE_DIR='C:\serverpod-pg' dart test
```

Bütün sunucu kapısı tek komutla (sürüm tutarlılığı, üretilen kod, analiz ve
testler, sıfırdan göç iki kez, `/livez` `/readyz` `/startupz` duman testi):

```bash
bash tool/sunucu_kontrol.sh   # depo kökünden; gömülü PostgreSQL ve serverpod CLI 4.2.0 gerekir
```

Betik gizli değerleri (config/passwords.yaml yoksa) geçici ve rastgele üretir,
kendi başlattığı gömülü PostgreSQL'i ve sunucu sürecini sonunda kapatır.
`bash tool/kapi.sh` bu betiği "Sunucu" adımında koşturur; `KAPI_SUNUCU=0` atlar.

## Yapılandırma ve gizli bilgiler

- `config/{development,test,staging,production}.yaml` depoda. Adresleri
  yer tutucudur (`.invalid`); staging ve production'da `dataPath` yoktur
  (gömülü PostgreSQL yalnız geliştirme ve testte), `requireSsl: true`, Insights
  ve web sunucusu yoktur.
- `config/passwords.yaml` yalnız yerelde ve ignore listesindedir; şablon
  `config/passwords.example.yaml`. Üretimde parolalar
  `SERVERPOD_DATABASE_PASSWORD` ve `SERVERPOD_SERVICE_SECRET` ortam
  değişkenlerinden gelir. Hiçbir gizli değer depoya, koda ya da loga yazılmaz.
- Oturum logu saklaması (`cleanupInterval`, `retentionPeriod`,
  `retentionCount`) her dosyada birlikte ayarlıdır (30 gün).

## Docker Compose (isteğe bağlı alternatif; varsayılan gömülü PostgreSQL)

Varsayılan geliştirme ve test yolu gömülü PostgreSQL'dir; Docker gerekmez.
Üretimle aynı ana sürümde (PostgreSQL 17) denemek isteyenler için
`docker-compose.yaml` bir `postgres:17` servisi, kalıcı bir volume ve yalnız
`127.0.0.1` üzerinde dinleyen bir port (varsayılan 8090) tanımlar. Parola dosyada
yoktur: `ILIM_DEV_DB_PASSWORD` ortam değişkeninden gelir.

`.env` dosyası depoya girmez (`.gitignore`). Compose, bu klasördeki `.env`
dosyasını otomatik okur; içeriği şöyle olmalıdır (değeri kendin üret):

```text
ILIM_DEV_DB_PASSWORD=<DEGER-GIRIN>
ILIM_DEV_DB_PORT=8090
```

Doğrulama (konteyner başlatmaz):

```bash
cd backend/ilim_server && ILIM_DEV_DB_PASSWORD=ornek docker compose config
```

Compose'taki PostgreSQL'i kullanmak için `config/development.yaml` içindeki
gömülü veritabanı ayarı (`dataPath`) ortam değişkenleriyle geçersiz kılınır;
dosyaya dokunulmaz. Anahtar adları `serverpod_shared 4.2.0`
(`environment_variables.dart`) kaynağından doğrulanmıştır; ortam değişkeni
yapılandırma dosyasındaki değerin üstüne yazılır ve boş `dataPath` gömülü
PostgreSQL'i kapatır:

```bash
cd backend/ilim_server
docker compose up -d
export SERVERPOD_DATABASE_DATA_PATH=""            # gömülü PostgreSQL kapalı, harici veritabanı
export SERVERPOD_DATABASE_HOST=localhost          # yaml'daki değerle aynı
export SERVERPOD_DATABASE_PORT=8090               # ILIM_DEV_DB_PORT ile aynı olmalı
export SERVERPOD_DATABASE_NAME=ilim
export SERVERPOD_DATABASE_USER=postgres
export SERVERPOD_DATABASE_PASSWORD="$ILIM_DEV_DB_PASSWORD"   # passwords.yaml'daki development.database yerine
dart run bin/main.dart --apply-migrations
```

`HOST`, `PORT` (varsayılan 8090), `NAME` ve `USER` zaten `development.yaml`
ile aynıdır; gerçekte yalnız `DATA_PATH` ve parola gereklidir, diğerlerini
yazmak harici veritabanına geçildiğini açıkça belgeler. Compose yolu B0'da
yerelde çalıştırılmadı (Docker arka plan hizmeti kapalıydı); yalnız
`docker compose config` ile doğrulandı. CI'daki elle tetiklenen `sunucu-pg17`
işi göçü aynı ortam değişkenleriyle PostgreSQL 17'ye uygular.

## Sunucu içeriği (B0)

- `VersionEndpoint.get()` -> `VersionInfo` (kimlik doğrulama gerektirmez).
  Kaynak: `app_version_policy` tablosu (tek satır, `singletonKey = 'active'`
  benzersiz indeksi). Kayıt eksik ya da bozuksa istemciye yalnız genel
  `ApiUnavailableException(code: service_unavailable)` gider.
- Göçler `migrations/`; göç klasöründeki `NOT.md` dosyasını okuyun. Serverpod
  boş veritabanında en son göçün `definition.sql` dosyasını uygular; tohum
  satırı iki SQL dosyasında da olmalıdır (test denetler).
- `/livez`, `/readyz`, `/startupz` Serverpod'a yerleşiktir; gizli anahtar
  (`SERVERPOD_HEALTH_CHECK_SECRETS`) tanımlı değilse gövde boştur.
