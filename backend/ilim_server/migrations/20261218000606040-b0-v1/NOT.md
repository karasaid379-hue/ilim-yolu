# Göç notu: 20261218000606040-b0-v1

Bu dosya Serverpod'un ürettiği göç dosyalarından (`definition.json`,
`definition.sql`, `definition_project.json`, `migration.json`, `migration.sql`)
ayrıdır; Serverpod bu dosyayı okumaz ve yazmaz. Göç klasörüne elle eklenmiştir.

| Soru | Cevap |
|---|---|
| Önceki şema sürümü | Yok. Boş veritabanı; bu ilk göçtür (`ilim` modülü kayıtsız, `serverpod` çekirdek modülü kayıtsız). |
| Yeni şema sürümü | `ilim` modülü: `20261218000606040-b0-v1`. Serverpod çekirdek modülü: `20261016112037532` (Serverpod 4.2.0'ın kendi şeması). |
| Değişiklik özeti | `app_version_policy` tablosu (`id`, `singletonKey`, `minimumSupportedAppVersion`, `latestAppVersion`, `maintenance`, `updatedAt`) ve benzersiz indeks `app_version_policy_singleton_idx` (`singletonKey`). Serverpod çekirdek tabloları (`serverpod_*`: oturum logu, sorgu logu, sağlık ölçümleri, gelecek çağrılar, çalışma zamanı ayarları, bulut depolama tabloları, `serverpod_migrations`). **Elle eklenen:** `app_version_policy` ilk satırı (`'active'`, `1.0.0`, `1.0.0`, bakım kapalı; `INSERT ... ON CONFLICT ("singletonKey") DO NOTHING`). |
| Veri kaybı riski | Yok. Yalnız `CREATE TABLE`, `CREATE INDEX`, `INSERT`; `DROP`, `ALTER` ya da `DELETE` yok. |
| Geri dönüşte yedekten geri yükleme gerekir mi | Bu göç boş veritabanına uygulandığı ve henüz canlı veri taşımadığı için hayır: veritabanı silinip göç yeniden uygulanabilir. Ters göç (down) yoktur. Canlıda veri varken (sonraki göçler) evet: önce yedek alınır, geri dönüş yedekten geri yükleme ile yapılır ve silme listesi (KVKK, ADR 0020) yeniden uygulanır. |
| İleri düzeltme göçü yöntemi | Sorunlu göç geri alınmaz; yeni bir göç yazılır (`serverpod create-migration --tag b0-v2`) ve etkisini düzeltir. `definition.sql` ve `migration.sql` içine `app_version_policy` tohum satırı elle taşınır (aşağıya bakın); `test/integration/migration_test.dart` bunu denetler. |
| Canlı öncesi yedek ve geri yükleme denendi mi | **Hayır**, henüz denenmedi. Barındırma kararı ve danışman onayı (ADR 0020) bekleniyor; bu denemeden önce üretime dağıtım yapılmaz. Üretim öncesi zorunlu adım: yedek al, boş bir veritabanına geri yükle, `dart run bin/main.dart --mode <mod> --role maintenance --apply-migrations` ile şemanın hedefle eşleştiğini doğrula. |

## Tohum satırı: iki dosyada olmak zorunda

Serverpod **sıfır (boş) veritabanında göç zincirini değil, en son göçün
`definition.sql` dosyasını** uygular (`MigrationManager._loadMigrationSQL`,
`fromVersion == null`). Önceki bir sürümü olan veritabanında ise
`migration.sql` zinciri uygulanır. Bu yüzden `app_version_policy` ilk satırı
**hem `migration.sql` hem `definition.sql`** içindedir.

- `serverpod create-migration` her yeni göç için `definition.sql` dosyasını
  baştan üretir; elle eklenen tohum yeni göçte KAYBOLUR. Yeni her göçte tohum
  satırı yeni göçün `definition.sql` ve `migration.sql` dosyasına elle taşınmalıdır.
- Serverpod, `migration_registry.txt` içinde birleştirme çakışması olursa
  "çakışan göçü silip yeniden oluşturun" der. Bu göç silinip yeniden
  oluşturulursa elle eklenen tohum satırları kaybolur; yeniden eklenmelidir.
- Koruma: `test/integration/migration_test.dart` içindeki "Seed guard" testi,
  en son göçün iki dosyasında da tohum olmadığında kırılır.
- `definition.sql` doğrudan bir veritabanını kurmak için kullanılabilir; tohum
  satırı oradadır. `definition.json`, `definition_project.json` ve
  `migration.json` dosyalarına dokunulmamıştır.

## Doğrulama

```bash
cd backend/ilim_server
export SERVERPOD_PG_CACHE_DIR='C:\serverpod-pg'   # ASCII yol
dart test test/integration/migration_test.dart test/integration/version_endpoint_test.dart
```
