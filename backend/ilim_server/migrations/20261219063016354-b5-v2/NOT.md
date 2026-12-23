# Göç notu: 20261219063016354-b5-v2

Bu dosya Serverpod'un ürettiği göç dosyalarından (`definition.json`,
`definition.sql`, `definition_project.json`, `migration.json`, `migration.sql`)
ayrıdır; Serverpod bu dosyayı okumaz ve yazmaz. Göç klasörüne elle eklenmiştir.

| Soru | Cevap |
|---|---|
| Önceki şema sürümü | `ilim` modülü: `20261219052503063-b5-v1`. Serverpod çekirdek modülü: `20261016112037532` (değişmedi). |
| Yeni şema sürümü | `ilim` modülü: `20261219063016354-b5-v2`. Serverpod çekirdek modülü: `20261016112037532`. |
| Değişiklik özeti | B5 harcama filigranı (ADR 0024 §6 "Kalıcı yazma"). `assistant_spend_watermark` tablosu (UTC günü, sağlayıcı, model, katman başına filigran: en çok tutar mikro-USD, en çok sağlayıcı çağrısı, en çok giriş + çıkış token) ve benzersiz indeks `assistant_spend_watermark_key_idx` (`day`, `providerId`, `modelId`, `tier`). Filigran sağlayıcı çağrısından **önce**, blok blok (sınırın 1/20'si) ve yalnız yükselerek (`GREATEST`) yazılır; süreç çökerse bugünün harcaması en az bu değerden geri yüklenir. Durum sayaçları (`assistant_daily_usage`) artık istek başına değil, bellekte toplanıp en çok 60 sn'de bir ve kapanışta toplu yazılır (şema değişmedi, yalnız alan açıklaması). **Kişisel veri yoktur:** kullanıcı metni, `installId`, IP, profil ve hesap bilgisi hiçbir sütunda tutulmaz. **Elle taşınan:** `app_version_policy` tohum satırı (b0-v1 ile aynı; aşağıya bakın). |
| Veri kaybı riski | Yok. Yalnız `CREATE TABLE`, `CREATE INDEX` ve idempotent `INSERT ... ON CONFLICT DO NOTHING`; `DROP`, `ALTER` ya da `DELETE` yok. `app_version_policy` satırı varsa dokunulmaz. |
| Geri dönüşte yedekten geri yükleme gerekir mi | Ters göç (down) yoktur. Canlıda veri varken evet: önce yedek alınır, geri dönüş yedekten geri yükleme ile yapılır ve silme listesi (KVKK, ADR 0020) yeniden uygulanır. Yeni tablo yalnız günlük filigran tuttuğu için bu göçten önceki yedeğe dönmek kişisel veri kaybettirmez; yalnız filigran kaybolur (o gün harcama yalnız toplu yazılan toplamdan geri yüklenir, bu yüzden geri dönüş günü Rehber kapalı tutulur). |
| İleri düzeltme göçü yöntemi | Sorunlu göç geri alınmaz; yeni bir göç yazılır (`serverpod create-migration --tag b5-v3`) ve etkisini düzeltir. `definition.sql` ve `migration.sql` içine `app_version_policy` tohum satırı elle taşınır; `test/integration/migration_test.dart` ve `tool/sunucu_kontrol.sh` (b) bunu denetler. |
| Canlı öncesi yedek ve geri yükleme denendi mi | **Hayır**, henüz denenmedi. Barındırma kararı ve danışman onayı (ADR 0020) bekleniyor; bu denemeden önce üretime dağıtım yapılmaz. Üretim öncesi zorunlu adım: yedek al, boş bir veritabanına geri yükle, `dart run bin/main.dart --mode <mod> --role maintenance --apply-migrations` ile şemanın hedefle eşleştiğini doğrula. |

## Tohum satırı: iki dosyada olmak zorunda

Serverpod sıfır (boş) veritabanında göç zincirini değil, **en son göçün
`definition.sql` dosyasını** uygular; önceki sürümü olan veritabanında
`migration.sql` zinciri uygulanır (ayrıntı: `../20261218000606040-b0-v1/NOT.md`).
`serverpod create-migration` bu göçün `definition.sql` dosyasını baştan ürettiği
için `app_version_policy` tohum satırı **elle** taşınmıştır:

- `definition.sql`: `app_version_policy_singleton_idx` indeksinden hemen sonra.
- `migration.sql`: göç sürümü kayıtlarından hemen önce. Satır varsa
  `ON CONFLICT ("singletonKey") DO NOTHING` sayesinde dokunulmaz; önceki
  sürümden yükseltilen veritabanında değer değişmez.

`definition.json`, `definition_project.json` ve `migration.json` dosyalarına
dokunulmamıştır.

## Saklama

- `assistant_spend_watermark`: kişisel veri içermeyen günlük filigran,
  `assistant_daily_usage` ile aynı günlük temizlik işiyle **12 ay** (ADR 0024
  §6). Yalnız bugünün satırı okunur.
- `assistant_daily_usage` ve `assistant_feedback_daily`: değişmedi (12 ay;
  bkz. `../20261219052503063-b5-v1/NOT.md`).

## Doğrulama

```bash
cd backend/ilim_server
export SERVERPOD_PG_CACHE_DIR='C:\serverpod-pg'   # ASCII yol
dart test test/integration/migration_test.dart
bash ../../tool/sunucu_kontrol.sh
```
