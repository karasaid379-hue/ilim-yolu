# B0: sürüm doğrulama ve çözümleme denemesi (2026-12-18)

Bu dosya B0 Grup A'nın (Görev 1 ve 2) kaydıdır. ADR 0019 (çözümleme ve yerleşim) için kanıt olarak kullanılır. Deneme depo dışında, `C:\b0-spike` altında depo kopyasıyla (`git archive HEAD`) yapıldı; depoda yalnız bu dosya oluşturuldu.

## 1. Ortam ve sürümler

| Öğe | Değer | Kaynak |
|---|---|---|
| Dart | 3.14.3 (stable), windows_x64 | `dart --version` |
| Flutter | 3.50.3 (stable, 2026-12-10), Dart 3.14.3, DevTools 2.61.0 | `flutter --version` |
| `serverpod` (pub.dev, en güncel kararlı) | 4.2.0, yayın 2026-12-05, `sdk: ^3.12.2` | `curl https://pub.dev/api/packages/serverpod` |
| `serverpod_cli` (pub.dev, en güncel kararlı) | 4.2.0 | `curl https://pub.dev/api/packages/serverpod_cli` |
| Kurulan CLI | `Serverpod version: 4.2.0` | `serverpod version` |
| Gömülü PostgreSQL | 16.13.0-r2 (windows-x64), `C:\serverpod-pg` altına indi | `dart test` ilk koşusu |
| `PUB_CACHE` | `C:\pub-cache` (zaten ayarlı, ASCII) | ortam |
| Terminal yetkisi | Yönetici değil (`net session` reddetti) | `net session` |

Sonuç: 4.2.0 hâlâ en güncel kararlı sürüm. Dart/Flutter yükseltmesi gerekmiyor.

### CLI kurulumu

```bash
dart pub global activate serverpod_cli 4.2.0
```

- `dart install serverpod_cli@4.2.0` bu Dart sürümünde mevcut (`dart install --help`), ancak yürütücüleri PATH'e koyduğu belirtildiği için kullanıcının ortamına dokunmamak adına denenmedi. Pub global etkinleştirmesi yalnız `C:\pub-cache` altına yazar.
- Çalıştırılabilir: `C:\pub-cache\bin\serverpod.bat`. Bu klasör PATH'te değil. Git Bash'te `serverpod` bulunmaz; `serverpod.bat` yazılmalı ya da komut başına `PATH="/c/pub-cache/bin:$PATH"` verilmeli. Kullanıcı ortamı değiştirilmedi.
- Tüm `serverpod` çağrılarında `--no-analytics --no-interactive` kullanıldı (çözümleme ve şablon indirme dışında veri göndermemek için). Şablonlar ağdan indirilir ("Downloading templates for version 4.2.0").

### Gömülü PG ve `SERVERPOD_PG_CACHE_DIR`

- Kullanıcı yolunda `İ` var; varsayılan önbellek `%LOCALAPPDATA%\serverpod\Cache\pg-binaries` bu yola düşerdi. `SERVERPOD_PG_CACHE_DIR` (kaynak: `serverpod_embedded_postgres-4.2.0/lib/src/binary/binary_store.dart`) tüm varsayılanları geçersiz kılar.
- Komut başına geçici verildi: `SERVERPOD_PG_CACHE_DIR='C:\serverpod-pg' dart test ...`. Kullanıcı ortam değişkeni kalıcı değiştirilmedi. `C:\serverpod-pg` klasörü (PG ikilileri) kaldı; silinmedi.
- Kullanıcıya önerilen kalıcı ayar: kullanıcı ortam değişkeni `SERVERPOD_PG_CACHE_DIR=C:\serverpod-pg` ve PATH'e `C:\pub-cache\bin` eklemek. Agent bunları değiştirmez.

## 2. Çözümleme denemesi (Görev 2)

### Deneme düzeni

- `C:\b0-spike\repo`: depo kopyası. Başlangıç doğrulaması: `flutter pub get` başarılı, `pubspec.lock` repodaki dosyayla bire bir aynı (sha256 `547f5197...`).
- `C:\b0-spike\tmpl\ilim`: şablon. Komut:

```bash
serverpod.bat --no-analytics --no-interactive create ilim --template server --no-redis --no-auth --no-webapp --no-website --ide none
```

  `serverpod create --help` bayrakları: `-t/--template` (`fullstack` varsayılan, `server`, `module`), `--[no-]database`, `--[no-]redis`, `--[no-]auth`, `--[no-]webapp`, `--[no-]website`, `--ide` (`none` ile hepsi kapalı), `--org`, `-f/--force`. `--template server` varsayılan olarak veritabanı içerir; `--no-database` verilmedi.
  - Şablon `ilim_server`, `ilim_client` ve kendi workspace kökünü (`name: _`) üretir; kök `pubspec.yaml` içinde `workspace: [ilim_client, ilim_server]` vardır. Bizim yerleşimde bu kök kullanılmaz.
  - Şablon `config/passwords.yaml` üretir (okunmadı). `ilim_server/.gitignore` içinde `config/passwords.yaml`, `.serverpod/`, `**/sp_*.db*` zaten var.

### (a) `ilim_server`'ı ana workspace'e eklemek: KALDI (beklenen)

`C:\b0-spike\repoA`: kök `pubspec.yaml` `workspace:` listesine `backend/ilim_server` eklendi, `flutter pub get`, çıkış kodu 1. Hata metni birebir:

```text
Resolving dependencies...
Because ilim_offline_data depends on drift_dev ^2.36.0 and no versions of drift_dev match >2.36.0 <3.0.0, drift_dev 2.36.0 is required.
And because drift_dev 2.36.0 depends on sqlparser ^0.46.0 and serverpod_database >=4.1.0 depends on sqlparser ^0.45.1, serverpod_database >=4.1.0 is forbidden.
So, because ilim_server depends on serverpod 4.2.0 which depends on serverpod_database 4.2.0, version solving failed.
Failed to update packages.
```

Sonuç: `ilim_server` ana workspace'e giremez; `backend/` ayrı kök gerekir.

### (b)–(f) Ayrı kök yerleşimi: `C:\b0-spike\repoB`

Yerleşim:

```text
pubspec.yaml                          (ana kök; workspace'e iki üye eklendi)
packages/ilim_core/                   (değişmedi)
packages/ilim_online_contracts/       (ana workspace üyesi, resolution: workspace, Serverpod shared package)
packages/ilim_online_client/          (ana workspace üyesi, resolution: workspace, üretilen istemci)
backend/pubspec.yaml                  (ayrı kök; workspace: [ilim_server])
backend/ilim_server/                  (backend workspace üyesi; path bağımlılıkları)
```

`backend/pubspec.yaml`:

```yaml
name: ilim_backend
publish_to: none
environment:
  sdk: ^3.14.0
workspace:
  - ilim_server
```

`packages/ilim_online_contracts/pubspec.yaml` (çalışma zamanı bağımlılığı yalnız `serverpod_serialization`):

```yaml
name: ilim_online_contracts
publish_to: none
resolution: workspace
environment:
  sdk: ^3.14.0
dependencies:
  serverpod_serialization: 4.2.0
dev_dependencies:
  ilim_core: any
  test: ^1.32.0
```

`backend/ilim_server/pubspec.yaml` (şablondan, eklenenler):

```yaml
resolution: workspace
dependencies:
  serverpod: 4.2.0
  serverpod_cloud_storage: 4.2.0
  ilim_core:
    path: ../../packages/ilim_core
  ilim_online_contracts:
    path: ../../packages/ilim_online_contracts
```

`packages/ilim_online_client/pubspec.yaml`:

```yaml
name: ilim_online_client
publish_to: none
resolution: workspace
environment:
  sdk: ^3.14.0
dependencies:
  serverpod_client: 4.2.0
  ilim_online_contracts: any
```

`backend/ilim_server/config/generator.yaml` (anahtarlar `serverpod_cli-4.2.0/lib/src/config/config.dart` kaynağından da doğrulandı):

```yaml
type: server

client_package_path: ../../packages/ilim_online_client
server_test_tools_path: test/integration/test_tools

shared_packages:
  - ../../packages/ilim_online_contracts
```

Yollar `ilim_server` dizinine görelidir; mutlak yol reddedilir. Shared package yalnız `pubspec.yaml` ile bulunur (`name` okunur).

Shared package modelleri: `packages/ilim_online_contracts/lib/**/*.spy.yaml` (denemede `lib/src/*.spy.yaml`: `VersionInfo`, enum `RoundMode`, `AnswerDto`, `RoundUploadDto` listesiyle). Üretilen kod `lib/src/generated/` altına yazılır; `lib/ilim_online_contracts.dart` elle yazılan barrel dosyadır (`export 'src/generated/protocol.dart';`).

## 3. Zorunlu geçiş şartları

| # | Şart | Sonuç | Kanıt |
|---|---|---|---|
| 1 | Ana workspace kendi başına `pub get` | GEÇTİ | `flutter pub get` çıkış 0 (`+ serverpod_client 4.2.0`, `+ serverpod_serialization 4.2.0`, "Changed 2 dependencies!"). Repo kilidine göre fark yalnız bu iki paketin eklenmesi (silinen satır 0). |
| 2 | Backend workspace kendi başına `pub get` | GEÇTİ | `cd backend && dart pub get` çıkış 0, 107 paket; `ilim_core 0.0.0 from path ..\packages\ilim_core`, `ilim_online_contracts 0.0.0 from path ..\packages\ilim_online_contracts`, `sqlparser 0.45.1`. `backend/ilim_server`'dan çalıştırınca da aynı kök bulunur (`.dart_tool/pub/workspace_ref.json` → backend). |
| 3 | Backend iki paketin sembollerini import edip derleyebiliyor | GEÇTİ | `dart analyze` "No issues found!"; `dart compile kernel bin/main.dart` hatasız; `dart test test/bridge_spike_test.dart` (`IstanbulWeek` + `VersionInfo`/`RoundUploadDto`/`AnswerDto` gidiş-dönüş) "All tests passed!"; `withServerpod` entegrasyon testi (`endpoints.version.get`, `version_endpoint_test.dart`) gömülü PG ile geçti. |
| 4 | `serverpod generate` shared package'ı bulup kodu üretiyor | GEÇTİ | `packages/ilim_online_contracts/lib/src/generated/{answer_dto,round_mode,round_upload_dto,version_info,protocol}.dart` üretildi; sunucu ve istemci protokolü `package:ilim_online_contracts/ilim_online_contracts.dart` içe aktarıp `_i7tc54l3.Protocol` modül olarak kaydediyor. İstemci `packages/ilim_online_client/lib/src/protocol/{client,protocol}.dart` olarak, paket adı `ilim_online_client` ile üretildi. |
| 5 | İki taraftaki `pub get`'ler birbirinin kilidini değiştirmiyor | GEÇTİ | sha256 (ilk 16): ana `0be31930bbc5f5d3`, backend `20f3d8cc36aff274`. Sıra: ana get → backend get → backend get (ikinci) → ana get → backend get; her adımdan sonra iki özet de değişmedi. `backend/ilim_server` ve `packages/ilim_online_contracts` içinden `pub get` kilit dosyası oluşturmadı. `serverpod generate` ve `create-migration` de kilitleri değiştirmedi. |

Bilinen risk (Dart SDK, path ile başka workspace üyesine bağlanma): `ilim_core`'un çalışma zamanında workspace içi bağımlılığı yok (yalnız `characters`, `collection`, `meta`), bu yüzden tetiklenmedi. Riski ayrıca `C:\b0-spike\repoC` içinde denedim: `ilim_online_contracts` içine çalışma zamanı bağımlılığı olarak `ilim_core: any` konunca backend `pub get` çöker. Hata metni birebir:

```text
Resolving dependencies...
Because every version of ilim_online_contracts from path depends on ilim_core from hosted and ilim_server depends on ilim_core from path, ilim_online_contracts from path is forbidden.
So, because ilim_server depends on ilim_online_contracts from path, version solving failed.
```

Aynı denemede `ilim_core: any` yerine `ilim_core: {path: ../ilim_core}` yazılınca hem backend hem ana `pub get` geçti. Çıkarımlar:
- Backend'in path ile bağladığı bir pakette (`ilim_core`, `ilim_online_contracts`) workspace içi çalışma zamanı bağımlılığı `any` ile yazılamaz; gerekirse açık `path:` ile yazılmalı.
- `dev_dependencies` içindeki `ilim_core: any` (contracts) bu sorunu çıkarmaz; pub, path bağımlılığının dev bağımlılıklarını yok sayar. Planın "`ilim_core` yalnız dev bağımlılığı" kararı bu açıdan güvenli.
- `ilim_core`'a ileride workspace üyesi bir bağımlılık eklenirse backend çözümlemesi bozulur; `sunucu_kontrol.sh` bunu zaten yakalar (backend `pub get` adımı).

## 4. Bulgular (ADR 0019 için)

- (e) CLI, iç içe kökü doğru buluyor. `serverpod generate` şu üç yerden aynı çıktıyı üretti (üretilen `.dart` ve `protocol.yaml` dosyalarının toplu sha256'sı özdeş): `backend/ilim_server` içinden, `backend` içinden `-d ilim_server` ile, depo kökünden `-d backend/ilim_server` ile. `--force` ile yeniden üretim de aynı. Üretim deterministik; "üretilen kod güncel mi" denetimi `generate` + `git diff --exit-code` ile yapılabilir (üretim 15 sn sürüyor).
- (d) Shared package'ın istemciye yansıması: istemci paketi shared modelleri **yeniden dışa aktarmaz**. `lib/ilim_online_client.dart` elle yazılır ve şunu içermelidir. Contracts barrel'ı `Protocol` sınıfını da dışa aktardığı (üretilen kod `_i7tc54l3.Protocol` kullanıyor) için `hide Protocol` zorunlu; yoksa `ambiguous_export` hatası çıkar:

```dart
export 'package:ilim_online_contracts/ilim_online_contracts.dart' hide Protocol;
export 'package:serverpod_client/serverpod_client.dart';

export 'src/protocol/protocol.dart';
```

  `serverpod generate` bu giriş dosyasını üretmez (yalnız `serverpod create` üretir).
- (f) Biçim ve analiz, ana kökün kurallarıyla (`dart format --output=none --set-exit-if-changed .` ve `dart analyze --fatal-infos`, depo kökünden):
  - `dart format`: üretilen dosyalar ana kökün biçim kurallarında **değişmedi** (540 dosya, 0 değişen). Yalnız elle yazılan barrel dosyası sıralama nedeniyle değişti.
  - `dart analyze --fatal-infos` ana kökün `strict-*` kurallarıyla üretilen koda karşı **14 sorun** verdi (10 hata, 2 uyarı, 2 bilgi; `return_of_invalid_type`, `argument_type_not_assignable`, `inference_failure_on_function_return_type`, `depend_on_referenced_packages` (istemcinin `http` içe aktarımı)). Çözüm: contracts ve client için kendi `analysis_options.yaml`, ana kökü içerip üretilen kodu dışlıyor; sonuç "No issues found!":

```yaml
# packages/ilim_online_contracts/analysis_options.yaml
include: ../../analysis_options.yaml
analyzer:
  exclude:
    - lib/src/generated/**
```

```yaml
# packages/ilim_online_client/analysis_options.yaml
include: ../../analysis_options.yaml
analyzer:
  exclude:
    - lib/src/protocol/**
```

  `backend/ilim_server/analysis_options.yaml` şablonda `lib/src/generated/**` ve `test/integration/test_tools/serverpod_test_tools.dart` dışlar; kök `dart analyze` backend'i de dolaştığında temiz çıktı. Şablonun `formatter: trailing_commas: preserve` ayarı da korunmalı.
- İstemci paketinde test koşturulacaksa `dev_dependencies: test` eklenmeli (aksi hâlde `depend_on_referenced_packages` bilgisi çıkar; test yine de koşar).
- Ana kilit: iki yeni üye yalnız `serverpod_client` ve `serverpod_serialization` ekledi (`uuid`, `yaml`, `collection`, `meta`, `http` zaten kilitteydi). Dal 1 paketlerinin sürümleri değişmedi.
- Backend kilidinde `sqlparser 0.45.1` ve `test 1.34.0` (ana kilitte `test 1.32.0`) vardır; iki kilit bilerek ayrı, sürüm ayrışması beklenen davranış.
- `create-migration` iç içe kökte çalışır: `serverpod.bat --no-analytics --no-interactive create-migration --tag spike` → `migrations\20261217232744955-spike` (zaman damgası UTC). Göç klasörü adı `<UTC zaman damgası>-<tag>` biçiminde. İlk göç olmadan `withServerpod` testi "No migrations found in project" ile düşer: `serverpod generate`'ten sonra göç oluşturmak gerekir.
- Gömülü PG, `withServerpod` testlerinde Windows'ta Dart süreci bitince **kapanmıyor** (ayrık postmaster, `.serverpod/test/pgdata`; sonraki koşu yeniden bağlanır; `AttachedSupervisor`). `sunucu_kontrol.sh` bitişinde şu ile durdurulmalı (yalnız kendi başlattığımız):
  `"$SERVERPOD_PG_CACHE_DIR/16.13.0-r2/windows-x64/bin/pg_ctl.exe" stop -D backend/ilim_server/.serverpod/test/pgdata -m fast`
  Denemede iki koşudan kalan örnek bu komutla durduruldu (6 süreç → 0).
- `dart compile kernel` bir kütüphane dosyasına "No 'main' method found" der; derleme denemesi `bin/main.dart` ile yapılmalı.

## 5. Sonuç

Beş zorunlu şartın beşi de geçti. Önerilen yerleşim (ADR 0019 için): ana workspace + `backend/` ayrı kök, `ilim_online_contracts` ve `ilim_online_client` ana workspace üyesi, `ilim_server` backend kökünde `ilim_core` ve `ilim_online_contracts`'a path bağımlılığıyla. Alternatif yerleşim seçilmedi, çünkü gerek duyulmadı.

Deneme klasörü: `C:\b0-spike` (`repo`, `repoA`, `repoB`, `repoC`, `tmpl`; silinmedi). Çıktı kayıtları: `C:\b0-spike\a_result.txt`, `c_risk.txt`, `pg_test.txt`, `pg_test2.txt`.

## 6. Serverpod Cloud fiyat ve bölge doğrulaması

Kod incelemesi (B0) ADR 0004, ADR 0020, `docs/11` ve `docs/14` içindeki Serverpod Cloud iddialarının kaynağını sordu. İki sayfa **2026-12-18** tarihinde okundu ve aşağıdaki sonuç çıkarıldı. Her iki sayfada da **yayın ya da güncelleme tarihi yoktur**; fiyatlar bu yüzden "2026-12-18 tarihli okuma" olarak anılır ve değişebilir kabul edilir.

Kaynaklar:
- https://serverpod.dev/pricing (fiyat sayfası)
- https://docs.serverpod.dev/cloud (Cloud belgesi)

### 6.1 Doğrulananlar (sayfadan birebir alıntı)

| İddia | Sayfadaki ifade | Sayfa |
|---|---|---|
| Starter plan 5 $/ay | `$5 /mo`; içerik: "Future calls disabled", "1 small podlet", "1 small database", "$5 usage credits" | pricing |
| Growth plan 20 $/ay + kullanım | `$20 /mo +usage`; Future calls dahil | pricing |
| Podlet S saat ücreti | `$0.026` / saat (256 MB, 5K req/min) | pricing |
| Veritabanı S saat ücreti | `$0.043` / saat (1 GB, 60K queries/min) | pricing |
| Veritabanı depolama | `$0.560` / 1 GB, aylık, başlatılan GB bloğu başına | pricing |
| Dosya depolama | `$0.024` | pricing |
| Yedek depolama (ek kullanım kalemi) | "Backup storage `$0.560`/1 GB", aylık; **hangi planda olduğu belirtilmemiş** | pricing |
| Cloud bölgesi | "Every project, including its database and file storage, runs in Frankfurt, Germany, in the EU." | cloud |

### 6.2 Doğrulanamayanlar (sayfalarda yok)

Aşağıdakiler daha önce ADR ve belgelerde "docs.serverpod.dev/cloud" kaynağıyla yazılmıştı, ama iki sayfada da **geçmiyor**. Belgelerde `[DOĞRULANMADI: kaynak sayfada yok, Serverpod'a sorulacak]` etiketiyle işaretlenir; Serverpod'a sorulana ya da yazılı kaynak bulunana kadar karar girdisi sayılmaz.

1. "Yedek yalnız Growth planında vardır."
2. "Yedeklerin en uzun saklama süresi 35 gündür."
3. "Starter planında yedek yoktur."
4. "Podlet Starter'da sıfıra iner" (ölçek-sıfır davranışı).
5. "Serverpod Cloud PostgreSQL 17 kullanır" (docs sayfasında veritabanı sürümü geçmiyor).

Sonuçlar:
- Yedek kalemi fiyat sayfasında **ek kullanım** olarak listelidir (0,56 $/GB/ay). Yani yedeğin planla mı, kullanımla mı geldiği ve süresi **bilinmiyor**; yedek ve geri yükleme kararı (ADR 0020 §3) bu veriye dayandırılamaz.
- "Üretimde PG 17" kuralı Cloud'un sürümüne değil, **seçilen barındırıcının sürümüne** bağlıdır: üretimde PostgreSQL 16'dan farklı bir ana sürüm (ör. 17) seçilirse dağıtımdan önce `sunucu-pg17` işi koşulur (ADR 0004).
- `docs/11` ve ADR 0020'deki "yaklaşık 75 $/ay" toplamı: Growth 20 + podlet S (0,026 × 730 ≈ 18,98) + veritabanı S (0,043 × 730 ≈ 31,39) + ≈ 9 GB × 0,56 ≈ 5,04. Bu **tahmindir; yedek depolama, Growth'a dahil kota ve vergi/kur dahil değildir**. Birim fiyatlar 6.1'deki okumadan gelir.
