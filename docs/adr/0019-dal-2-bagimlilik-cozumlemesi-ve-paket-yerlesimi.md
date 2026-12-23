# 0019 · Dal 2 bağımlılık çözümlemesi ve paket yerleşimi

- **Durum:** Kabul
- **Tarih:** 2026-12-18
- **Aşama:** B0

## Bağlam

Dal 2 sunucusu Serverpod 4.2.0 ile yazılır (ADR 0004). Sunucunun `ilim_core` (puan formülü) ve ortak veri sözleşmeleriyle aynı depoda yaşaması gerekir; ama Dal 1'in kilidi (`pubspec.lock`) değişmemelidir (ADR 0006, ADR 0008 istisnası: kök `pubspec.yaml`, `pubspec.lock`, `tool/*`, CI, `.gitignore` ve `docs/` yalnız ekleme alır; Dal 1 paketlerine ve `apps/` klasörüne dokunulmaz).

Bu kayıt, çözümleme denemesinin sonucunu ve ondan çıkan yerleşimi, adlandırmayı, sürüm kuralını ve işletim tuzaklarını yazar. Ayrıntılı deneme kaydı: `docs/arastirma/2026-12-18-b0-surum-dogrulama.md` (depo kopyasıyla `C:\b0-spike` altında, depo dışında yapıldı).

## Kanıt: `ilim_server` ana workspace'e giremez

`backend/ilim_server` kök `pubspec.yaml`'ın `workspace:` listesine eklenip `flutter pub get` çalıştırıldığında çıkış kodu 1'dir. Hata metni birebir:

```text
Resolving dependencies...
Because ilim_offline_data depends on drift_dev ^2.36.0 and no versions of drift_dev match >2.36.0 <3.0.0, drift_dev 2.36.0 is required.
And because drift_dev 2.36.0 depends on sqlparser ^0.46.0 and serverpod_database >=4.1.0 depends on sqlparser ^0.45.1, serverpod_database >=4.1.0 is forbidden.
So, because ilim_server depends on serverpod 4.2.0 which depends on serverpod_database 4.2.0, version solving failed.
Failed to update packages.
```

Çakışma: `serverpod_database` `sqlparser ^0.45.1`, Dal 1'deki `drift_dev 2.36.0` `sqlparser ^0.46.0` ister. Bir workspace tek bir kilitte çözülür; iki aralığın kesişimi yoktur. Dal 1 kilidini sunucuya göre geri çekmek (drift yükseltmesi ya da düşürmesi) Dal 1'e dokunmak olur ve ADR 0006'ya aykırıdır.

## Karar

### 1. Yerleşim

```text
pubspec.yaml                          ana kök (Dal 1 + sözleşme + istemci)
pubspec.lock                          Dal 1 kilidi (değişim: yalnız serverpod_client ve serverpod_serialization eklendi)
packages/ilim_core/                   değişmedi
packages/ilim_online_contracts/       ana workspace üyesi; Serverpod shared package
packages/ilim_online_client/          ana workspace üyesi; üretilen istemci
backend/pubspec.yaml                  AYRI kök (name: ilim_backend, workspace: [ilim_server])
backend/pubspec.lock                  AYRI kilit
backend/ilim_server/                  backend üyesi; ilim_core ve ilim_online_contracts'a path bağımlılığı
```

- `backend/` kendi workspace kökü ve kendi kilidiyle çözülür. `serverpod generate` ve `create-migration` kilitleri değiştirmez.
- `ilim_online_contracts` ve `ilim_online_client` ana workspace üyesidir (`resolution: workspace`): uygulama (`main_online`) onlara ana kilit üzerinden bağlanabilir ve sürümleri Dal 1 kilidine yalnız `serverpod_client` ve `serverpod_serialization` ekler.
- `ilim_server`, `ilim_core` ve `ilim_online_contracts`'a **açık `path:` bağımlılığıyla** bağlanır (`../../packages/...`). Backend'in path ile bağladığı bir paketin içindeki workspace içi çalışma zamanı bağımlılığı `any` ile yazılamaz (aşağıdaki "contracts bağımlılığı").
- Alternatif yerleşim denenmedi: ilk seçenek yeterli oldu.
- **Not (B5, karar: yönetici 2026-12-19): sözleşme paketi için `dependency_overrides`.** B5'te `ilim_server`, uçtan uca testler için üretilen istemciyi (`ilim_online_client`) `dev_dependencies` altında `path:` ile bağlar. İstemci sözleşme paketine barındırılmış sürüm kısıtıyla bağlı olduğundan backend kökünde aynı paket iki kaynaktan (path ve hosted) gelir ve çözümleme düşer. Bu yüzden `backend/pubspec.yaml` kökünde **`dependency_overrides: ilim_online_contracts: path: ../packages/ilim_online_contracts`** vardır. Geçersiz kılma **aynı yolu** gösterir; yeni bir kaynak ya da sürüm getirmez, yalnız iki bağımlılığın aynı yerel pakete çözülmesini sağlar. Ana kök (Dal 1 kilidi) etkilenmez; ayrı kök kararı (bu bölüm) geçerliliğini korur. Kaldırma koşulu: istemcinin dev bağımlılığı kaldırılırsa ya da sözleşme paketi yayımlanan bir sürüme bağlanırsa geçersiz kılma da kaldırılır.

- **Not (B5, 2026-12-19): yeni bağımlılıklar (karar j: olduğu gibi kalır).** Sürümler pub.dev'den doğrulandı; hepsi saf Dart, eklenti ve FFI yok.
  - `ilim_server` çalışma zamanı: `characters` (200 karakter sınırı), `crypto` (HMAC/SHA-256), `http` (Gemini REST; SDK yok, ADR 0022) ve **`args`, `yaml`, `yaml_edit`**. Son üçü yalnız editör aracı `bin/neden_araci.dart` içindir; sunucu giriş noktası (`bin/main.dart`) bunları import etmez. Ayrı bir araç paketi açmak yerine sunucu paketinde tutuldu, çünkü araç sunucunun sağlayıcı ve sadeleştirme koduyla aynı kodu kullanır. `yaml` dev bağımlılığından çalışma zamanına taşındı. Dağıtım imajı büyürse (B7) araç ayrı pakete taşınabilir.
  - `ilim_server` dev: `ilim_online_client` (path; uçtan uca test, yukarıdaki not).
  - `ilim_online_data` çalışma zamanı: `characters`, `crypto`, `http`. Dev: `args`, `yaml`, `icerik_cli` ve **`pointycastle`** (AES-256-GCM; şifreli `test-a` değerlendirme seti, `tool/niyet_olcum.dart`). Ölçüm aracının bağımlılıkları dev'dir ve uygulamanın çalışma zamanı grafiğine girmez. `pointycastle` ana kilide girer ama Dal 1 paketlerinin grafiğinde değildir (`tool/sinir_gecisli.dart`).

### 2. Kapı denemesi: beş şart ve sonucu

| # | Şart | Sonuç |
|---|---|---|
| 1 | Ana workspace kendi başına `pub get` yapar | Geçti |
| 2 | Backend workspace kendi başına `pub get` yapar | Geçti (107 paket; `sqlparser 0.45.1`) |
| 3 | Backend iki paketin sembollerini import edip derler | Geçti (`dart analyze`, `dart compile kernel bin/main.dart`, `dart test`, `withServerpod` entegrasyon testi) |
| 4 | `serverpod generate` shared package'ı bulup kodu üretir | Geçti (üretim üç farklı çalışma dizininden aynı çıktıyı verir; deterministik) |
| 5 | İki taraftaki `pub get`'ler birbirinin kilidini değiştirmez | Geçti (sha256 öncesi ve sonrası aynı) |

Bu şartlardan biri sağlanmasaydı başka yerleşim seçilmeyecek, iş duracaktı (plan kuralı). Bu denemeden sonra da kural geçerlidir: yerleşimi bozan bir yükseltme çıkarsa sessizce yerleşim değiştirilmez, yeni bir ADR yazılır.

### 3. Adlandırma: `ilim_online_client`

Üretilen istemci paketinin adı `ilim_online_client`'tir (`ilim_client` değil). Neden: sınır denetimleri Dal 2 paketlerini ad kalıbıyla tanır (`tool/sinir_gecisli.dart` içinde `^(ilim_online_[a-z0-9_]+|ilim_server[a-z0-9_]*)$`; `tool/sinir_kontrol.sh` aynı kalıbı kullanır). `ilim_client` bu kalıba uymaz; bir Dal 1 paketi ona bağlansa betik bunu Dal 2 bağımlılığı saymaz ve sınır sessizce bozulur. Kural: **bütün Dal 2 paketleri `ilim_online_` ile başlar**; sunucu `ilim_server`'dır. Yeni bir Dal 2 paketi eklenirse ad bu kalıba uyar ve (gerekiyorsa) betikteki listeye eklenir.

`ilim_online_client`, `serverpod generate` tarafından `client_package_path: ../../packages/ilim_online_client` ile üretilir. Giriş dosyası (`lib/ilim_online_client.dart`) elle yazılır; contracts barrel'ını `hide Protocol` ile dışa aktarmak zorundadır (aksi hâlde `ambiguous_export`). `serverpod generate` bu dosyayı üretmez.

### 4. Contracts bağımlılığı: çalışma zamanında yalnız `serverpod_serialization`

`ilim_online_contracts` çalışma zamanında **yalnız `serverpod_serialization`**'a bağlıdır (`test/dependency_rules_test.dart` tam eşitlikle denetler; `tool/sinir_kontrol.sh` de denetler). `ilim_core` yalnız **dev** bağımlılığıdır (`outbox_payload_compat_test` için).

Gerekçe (Grup A bulgusu): `ilim_core: any` çalışma zamanı bağımlılığı olarak yazılınca backend `pub get` çöker:

```text
Resolving dependencies...
Because every version of ilim_online_contracts from path depends on ilim_core from hosted and ilim_server depends on ilim_core from path, ilim_online_contracts from path is forbidden.
So, because ilim_server depends on ilim_online_contracts from path, version solving failed.
```

`ilim_core: {path: ../ilim_core}` yazılınca çözümleme geçer, ama sözleşme paketi çalışma zamanında `ilim_core`'a bağlanır ve ileride `ilim_core`'a eklenecek herhangi bir workspace içi bağımlılık backend çözümlemesini kırar (Dart SDK'daki açık hata: başka bir workspace'in üyesine path ile bağlanınca, o workspace'in kendi içinde çözdüğü yerel bağımlılıklar bulunamayabilir). `dev_dependencies` içindeki `ilim_core: any` bu sorunu çıkarmaz (pub, path bağımlılığının dev bağımlılıklarını yok sayar). Sözleşme paketi saf veri olduğu için `ilim_core`'a ihtiyacı zaten yoktur; puan hesabı `ilim_server`'ın doğrudan `ilim_core` bağımlılığındadır.

Kural: `ilim_core`'a workspace içi bir bağımlılık eklenirse backend çözümlemesi bozulur; `sunucu_kontrol.sh` bunu (backend `pub get` adımı) yakalar.

### 5. Sürüm sabitleme

- Bütün `serverpod*` paketleri (`serverpod`, `serverpod_test`, `serverpod_client`, `serverpod_serialization`) ve `serverpod_cli` **tam olarak 4.2.0**'dır; `^` ya da aralık yazılmaz. `sunucu_kontrol.sh` (a) adımı üç pubspec'i, iki kilit dosyasını, CI'daki `serverpod_cli` sürümünü ve kurulu CLI'yı karşılaştırır. Bağımsız sürümlü yardımcılar (`serverpod_logging`, `serverpod_logging_cli`, `serverpod_tui`) bu karşılaştırmanın dışındadır.
- Flutter 3.50.3 / Dart 3.14.3 yükseltilmez.

### 6. Kontrollü yükseltme prosedürü

Serverpod sürümü yalnız ayrı bir dalda ve aşağıdaki sırayla yükseltilir; adımlardan biri kırmızıysa yükseltme yapılmaz:

1. Yeni sürümü pub.dev'de ve Serverpod sürüm notlarında doğrula (tahmin yok): Dart/Flutter alt sınırı, PostgreSQL alt sınırı, kırıcı değişiklikler. `sqlparser` aralığına da bak: drift_dev ile çakışma kalktıysa ayrı kök gereksizleşebilir; bu ayrı bir ADR kararıdır, bu yükseltmenin içinde yapılmaz.
2. Aynı değişiklikte bütün yerleri birlikte güncelle: `backend/ilim_server/pubspec.yaml` (`serverpod`, `serverpod_test`), `packages/ilim_online_contracts/pubspec.yaml` (`serverpod_serialization`), `packages/ilim_online_client/pubspec.yaml` (`serverpod_client`), `.github/workflows/kapi.yml` (`serverpod_cli X.Y.Z` ve önbellek anahtarları) ve CLI'yı: `dart pub global activate serverpod_cli X.Y.Z`.
3. `dart pub get` (kökte) ve `cd backend && dart pub get`. Kilit farklarını incele: ana kilitte yalnız `serverpod_client` ve `serverpod_serialization` değişmeli; Dal 1 paketlerinin sürümleri değişmemeli.
4. `serverpod generate` (`backend/ilim_server` içinde); üretilen kod farkını incele (sözleşme, istemci, sunucu).
5. Şema ya da çekirdek modül değiştiyse `serverpod create-migration --tag <ad>`; göç farkını incele, `NOT.md` yaz, **tohum satırını yeni göçün `definition.sql` ve `migration.sql` dosyalarına elle taşı** (aşağıdaki 7).
6. Kapı: `bash tool/kapi.sh` ve `bash tool/sunucu_kontrol.sh`; üretimde PG 17 kullanılacaksa `sunucu-pg17` işini elle koştur.
7. Sonuçları bu kayda (ya da yeni bir ADR'ye) yaz.

### 7. Göçte tohum kuralı: iki SQL dosyası

Serverpod **boş veritabanında göç zincirini değil, en son göçün `definition.sql` dosyasını** uygular; önceki sürümü olan veritabanında `migration.sql` zinciri uygulanır. `app_version_policy` ilk satırı bu yüzden **hem `migration.sql` hem `definition.sql`** içindedir (`INSERT ... ON CONFLICT ("singletonKey") DO NOTHING`, yeniden uygulanabilir). `serverpod create-migration` her yeni göçte `definition.sql`'i baştan üretir; elle eklenen tohum yeni göçte kaybolur. Korumalar: `test/integration/migration_test.dart` içindeki "Seed guard" testi ve `sunucu_kontrol.sh` (b) adımı en son göçün iki dosyasında da tohum satırı arar (SQL yorum satırları çıkarıldıktan sonra). Her göç klasöründe `NOT.md` bulunur (`migration_test` denetler).

### 8. `serverpod_cloud_storage` bilinçli çıkarıldı

Serverpod şablonu `serverpod_cloud_storage` bağımlılığını getirir; backend pubspec'ine **alınmadı**. Neden: veri en aza indirme (ADR 0020): yüklenen dosya, fotoğraf ya da avatar saklanmaz (avatarlar hazır parçalardan seçilir, bkz. `docs/09`); kullanılmayan bir depolama paketi saldırı yüzeyi ve veri envanteri maddesi olurdu. Not: Serverpod çekirdek şeması (`serverpod_*` tabloları) bulut depolama tablolarını kendi içinde taşır; tablolar vardır ve boştur, paket bağımlılığı yoktur. Dosya depolaması gerekirse ADR 0020 envanteri güncellenerek yeniden ele alınır.

### 9. `tool/sunucu_kontrol.sh`: beş adım tasarımı

Betik ilk hatada durur ve gömülü PostgreSQL'i yalnız kendi başlattığı kadarıyla durdurur. **Aynı anda tek koşu:** betik başında atomik bir kilit alır (`mkdir backend/ilim_server/.serverpod/.sunucu_kontrol.lock`, içinde PID); kilit canlı bir koşudaysa "başka bir sunucu_kontrol koşusu sürüyor" diyerek çıkar, sahibi ölmüş kilit kaldırılır ve kilit `trap EXIT` içinde en son bırakılır. Bu, ortak test kümesini (`.serverpod/test/pgdata`) iki koşunun aynı anda başlatıp durdurmasını (biri "testten önce çalışıyordu" sanıp bırakır, öbürü durdurur) engeller; "yalnız kendi başlattığını durdurur" ilkesi kilit sayesinde tutarlıdır:

| Adım | İçerik |
|---|---|
| (a) Sürüm tutarlılığı | Üç pubspec, iki kilit, CI'daki CLI sürümü ve kurulu `serverpod` CLI aynı sürümde; sürümler tam ve caret'siz |
| (b) Üretilen kod güncel mi | `serverpod generate` öncesi ve sonrası dosya özetleri karşılaştırılır (üretilen dizinler + `migrations/`); en son göçte tohum satırı |
| (c) Analiz ve testler | `dart pub get`, `dart analyze --fatal-infos`, `dart test` (birim + entegrasyon, gömülü PG) |
| (d) Sıfırdan göç | İki ayrı boş kümede göç ("Applied database migration"), ikinci koşu aynı kümede ("Latest database migration already applied") |
| (e) Duman testi | Sunucu başlar; `/livez`, `/readyz`, `/startupz` 200 ve boş gövde; `POST /version` 200 ve `apiVersion` `"1"` |

**Neden `--mode test`:** `test.yaml`'ın kendi veri klasörü (`.serverpod/test/pgdata`) ve port 0 varsayılanı vardır; geliştirme verisine (`.serverpod/development`) ve 8080/8081/8090 portlarına dokunmaz. Boş bir port `SERVERPOD_API_SERVER_PORT` ile verilir. Göç ve duman testi için `--mode development` seçilseydi geliştiricinin yerel verisi ve portları çakışabilirdi.

Gizli değerler: `config/passwords.yaml` yoksa betik `SERVERPOD_DATABASE_PASSWORD` ve `SERVERPOD_SERVICE_SECRET` değerlerini bellekte, geçici ve rastgele üretir; yazdırmaz, dosyaya yazmaz (GitHub Actions'ta ayrıca `::add-mask::` ile maskelenir). `SUNUCU_KONTROL_GECICI_GIZLI=1` ile `passwords.yaml` olsa da bu yol zorlanır (ortam değişkeni dosyanın üstüne yazılır; yerelde CI yolunu sınamak için). **Rastgele parola ile kalıcı test kümesi uyuşmazlığı olmaz:** `serverpod_embedded_postgres 4.2.0` `initdb`'yi `--auth-local=trust --auth-host=scram-sha-256` ile çalıştırır (yerel soket trust, TCP scram) ve var olan kümede her açılışta süper kullanıcı parolasını `postgres --single` ile o açılışın parolasına yeniden yazar (`ClusterStore.setSuperuserPassword`); testler yerel soketi kullanır. Bu davranış iki ardışık koşuda (her biri farklı rastgele parolayla, aynı `.serverpod/test/pgdata` üzerinde) denendi. `KAPI_SUNUCU=0` `tool/kapi.sh`'in bu adımı atlamasını sağlar (CI'daki Linux "kapi" işi; ayrı "sunucu" işi koşar).

### 10. Windows tuzakları

- **`SERVERPOD_PG_CACHE_DIR` ASCII olmalıdır** (ör. `C:\serverpod-pg`). Kullanıcı yolunda `İ` gibi harf varsa varsayılan önbellek (`%LOCALAPPDATA%\serverpod\Cache\pg-binaries`) o yola düşer ve gömülü PG ikilileri inemez. `sunucu_kontrol.sh` ASCII olmayan değeri reddeder.
- **`serverpod` komutu PATH'te olmayabilir**: `C:\pub-cache\bin\serverpod.bat`; Git Bash'te `serverpod.bat` yazılır ya da `PATH="/c/pub-cache/bin:$PATH"` verilir.
- **`dart.bat` ve `taskkill`:** Windows'ta `dart` bir `.bat` sarmalayıcıdır; sunucu sürecini yalnız `kill` ile öldürmek VM ve gömülü PG çocuklarını yaşatır. Betik Windows PID'ini `/proc/<pid>/winpid`'den okur ve yalnız kendi başlattığı sürecin ağacına `taskkill //F //T //PID` uygular.
- **Testten sonra açık kalan gömülü PG:** `withServerpod` testleri bitince Dart süreci Windows'ta gömülü PG'yi kapatmaz (ayrık postmaster, `.serverpod/test/pgdata`; sonraki koşu yeniden bağlanır). Betik, testten önce çalışmıyorsa onu `pg_ctl stop -m fast` ile durdurur. Elle: `"$SERVERPOD_PG_CACHE_DIR/16.13.0-r2/windows-x64/bin/pg_ctl.exe" stop -D backend/ilim_server/.serverpod/test/pgdata -m fast`.
- **`dart compile kernel`** bir kütüphane dosyasına "No 'main' method found" der; derleme denemesi `bin/main.dart` ile yapılır.
- Depo yolu ve `PUB_CACHE` ASCII olmalıdır.

### 11. `main_online.dart`: flavor mu, ayrı uygulama mı? **Release kararı VERİLMEDİ**

**B5 ara kararı (onaylı B5 planı, 2026-12-19):** tek uygulama klasörü, iki giriş noktası, **Android flavor yok**. `apps/ilim_yolu/lib/main_online.dart` ve `lib/online/` B5'te eklendi; çevrimiçi yapı yalnız debug ve profile kipinde çalışır (`createOnlineModules` release kipinde boş liste döner), sunucu adresi `--dart-define=SERVER_URL=...` ile verilir. Android sunumu için yalnız debug kaynak kümesine düz HTTP ağ ayarı eklendi (`android/app/src/debug/`); release ve profile manifestine girmez, `tool/manifest_kontrol.sh` çevrimdışı release manifestinde `INTERNET` olmadığını denetlemeye devam eder. **Release çevrimiçi yapı ve flavor kararı** aşağıdaki seçeneklerle ayrı bir ADR'de verilecektir (B5 "Sonraya kalanlar"); bu bölüm bilgiyi ve seçenekleri yazar.

Bilinenler:
- `tool/sinir_kontrol.sh` uygulamanın `pubspec.yaml`'ında Dal 2 paket bağımlılığına izin verir (yalnız yasaklı paketleri denetler); `tool/sinir_gecisli.dart` uygulama grafiğinde Dal 2 alt ağacına girmez ama Dal 1 paketlerinden Dal 2'ye ulaşmayı ihlal sayar.
- Dart'ta bir pubspec koşullu bağımlılık taşımaz: tek uygulama klasöründe `ilim_online_*` bağımlılığı hem offline hem online derlemenin bağımlılık ağacında görünür; yalnız `main_offline.dart` onu import etmediği için derlenen koda girmez (ADR 0018'deki `flutter_soloud > http` gerekçesine benzer bir kanıt: AOT çıktısında iz yok).
- Android `INTERNET` izni Dal 1 yapısında yoktur ve kapıda birleşik release manifestinde denetlenir (`tool/manifest_kontrol.sh`, ADR 0018). Çevrimiçi yapı bu izni almak zorundadır.

| Seçenek | Artı | Eksi |
|---|---|---|
| (a) Tek uygulama klasörü + Android `productFlavors` / iOS şeması, iki giriş noktası | Kod ve varlık tek yerde; Dal 1 yayını `main_offline` + offline flavor ile çıkar | Dal 1'in Android/iOS proje dosyaları değişir (Dal 1'e dokunma kuralı: kullanıcı onayı gerekir); uygulama pubspec'i Dal 2 bağımlılığı taşır; offline yapıda ağ kodunun bulunmadığının kanıtı (AOT + manifest) kapıya eklenmeli |
| (b) Ayrı uygulama klasörü (ör. `apps/ilim_yolu_online`), kendi pubspec ve platform klasörleri | Dal 1 uygulaması ve manifesti hiç değişmez; ayrım fiziksel | Platform klasörleri, imza ve mağaza kaydı ikilenir; ortak kodun uygulama katmanı (bootstrap, rotalar) paylaşım gerektirir |
| (c) Tek derleme, çalışma zamanı bayrağı | En basit | Dal 1 yayını `INTERNET` izni ve ağ istemci kodu taşır: ADR 0006 ve "Dal 1'de ağ yok" ilkesine aykırı. Bu yüzden listelenir ama ilkeyle çeliştiği için önerilmez |

Karar sonraya kalan işler arasındadır.

## Sonuçlar

- Dal 1 kilidi ve Dal 1 paketleri değişmedi (yalnız iki hosted paket eklendi); `tool/sinir_kontrol.sh` yeşil kalır.
- İki kilit bilerek ayrışır (`test`: ana 1.32.0, backend 1.34.0; `sqlparser`: backend 0.45.1). Bu beklenen davranıştır.
- Kök `dart analyze` ve `dart format` backend'i de dolaşır; bu yüzden `tool/kapi.sh` "Sunucu bağımlılıkları" adımında (`cd backend && dart pub get`) önce backend'i çözer. Contracts ve client kendi `analysis_options.yaml` dosyalarıyla ana kökü içerir ve üretilen kodu dışlar (üretilen kod ana kökün `strict-*` kurallarına uymaz: 14 sorun, 10 hata).
- `serverpod generate` iç içe kökü doğru bulur; "üretilen kod güncel mi" denetimi (b) adımıyla yapılır (üretim ~15 sn).
- Cloud dağıtımında path bağımlılığı sorun olabilir (aşağıda izleme).

## İzleme

- [ ] B7: Serverpod Cloud'da `ilim_core` ve `ilim_online_contracts`'a path bağımlılığıyla dağıtımın çalışıp çalışmadığı denenir (B0'da denenmedi; Cloud'un depo yapısı varsayımı doğrulanmadı).
- [ ] Release çevrimiçi yapı ve flavor kararı (madde 11; B5'te yalnız debug/profile, flavor yok).
- [ ] `sunucu` ve `sunucu-pg17` CI işlerinin ilk gerçek koşusu; `sunucu_kontrol.sh` Linux'ta (pgrep, mawk, generate deterministikliği) doğrulanmadı.
- [ ] drift_dev ya da Serverpod yükseltmesinde `sqlparser` çakışması yeniden değerlendirilir (madde 6, adım 1).
