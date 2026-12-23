# Sürüm, imza ve sır yönetimi

> **Ekip/danışman tarafından kontrol edilecek.** Bu belge mağaza ve anahtar tarafını anlatır; derleme politikaları, komutlar, ortam değişkenleri ve denetimler [`docs/15-yayin.md`](../15-yayin.md) içindedir. Okuma tarihi: 2026-12-22.

## 1. Sürüm artışı

- Tek kaynak `apps/ilim_yolu/pubspec.yaml` `version: X.Y.Z+N` (bugün `1.0.0+1`). `X.Y.Z` görünen sürüm, `N` Android `versionCode` ve iOS derleme numarasıdır. Uygulamadaki sürüm sabiti (`lib/app_version.dart`) aynı değişiklikte güncellenir.
- `N` mağazaya yüklenen her yapıda artar; yüklenmiş bir numara yeniden kullanılmaz. Play'de üst sınır 2.100.000.000.
- Hata düzeltmesi `Z`, yeni özellik `Y`, kapsamlı değişiklik `X`.
- ABI'ye bölünmüş APK'da Flutter `versionCode`'a ek sayı koyar; Play'e AAB yüklenir.
- Kaynaklar (resmî): https://developer.android.com/studio/publish/versioning · https://support.google.com/googleplay/android-developer/answer/9859152?hl=en

## 2. Android imzası

| Anahtar | Kimde | Kaybedilirse |
|---|---|---|
| Upload key (yükleme anahtarı) | Bizde; AAB bununla imzalanır. RSA en az 2048 bit | Play Console'dan sıfırlama istenir: yeni anahtar üretilir, sertifikası PEM olarak yüklenir. Sıfırlanana kadar güncelleme yüklenemez |
| App signing key (uygulama imzalama anahtarı) | Google (Play App Signing) | Google korur. Kendimiz yönetseydik kaybı geri alınamazdı |
| Deneme (test) anahtarı | Bizde, depo dışında | Yenisi üretilir; yayında kullanılmaz |

- **Play App Signing:** yeni uygulamalar Google'ın ürettiği anahtarla kaydedilir; bu seçim değiştirilmez. Uygulama imzalama ve yükleme anahtarı ayrı tutulur.
- Upload key bir kez, güvenilen bir bilgisayarda üretilir (ör. `keytool -genkeypair -v -keystore upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload`). Komut parolayı sorar; parola komut satırına yazılmaz.
- Play dışında (doğrudan APK) dağıtım yapılırsa imza farklı olacağı için Play sürümünün üzerine güncelleme olmaz; bu kanal açılmadan önce ayrıca karar verilir.
- Kaynaklar (resmî): https://support.google.com/googleplay/android-developer/answer/9842756?hl=en · https://developer.android.com/studio/publish/app-signing

## 3. Anahtar yedeği ve kaybı

- Keystore ve parolaları **ayrı yerlerde**, en az iki kopya: parola yöneticisi ve şifreli çevrimdışı ortam.
- Erişebilen en az iki kişi belirlenir (**bekleniyor**: kimler).
- Yılda bir kez yedekten açılıp sertifika parmak izi (`keytool -list -v`) kayıtla karşılaştırılır.
- Sızma şüphesinde: Play'de upload key sıfırlaması, ilgili parolaların değişmesi, olayın tarihle yazılması.
- Play Console hesabında iki adımlı doğrulama açık; kurtarma kodları yedeklenir.

## 4. iOS sertifikası (B7, macOS)

- Dağıtım sertifikası ve sağlama profili Apple Developer hesabında; Xcode otomatik imzalama öneri.
- Sertifikanın özel anahtarı (`.p12`) yukarıdaki yedek kurallarına girer. Sertifika kaybolur ya da süresi dolarsa hesaptan iptal edilip yenisi alınır.
- App Store Connect API anahtarı kullanılırsa en dar rolle üretilir; `.p8` dosyası yalnız bir kez indirilir, sır olarak saklanır.
- Süre ve sınır ayrıntıları bu okumada resmî sayfadan **doğrulanamadı**; B7'de Apple belgelerinden okunur.

## 5. Sır yönetimi

- Keystore, `.p12`, `.p8`, parolalar ve `key.properties` **depoya girmez**, loga ve ekran görüntüsüne yazılmaz, yapay zekâ aracına verilmez.
- Keystore depo klasörünün dışında durur; derlemeye nasıl verildiği `docs/15-yayin.md` "Gerçek yayın" bölümündedir.
- CI kurulursa sırlar CI'ın sır deposunda tutulur; çatal (fork) derlemelerine açılmaz.
- Commit öncesi izlenen dosyalar arasında `*.jks`, `*.keystore`, `*.p12`, `*.p8`, `key.properties` olmadığı denetlenir.

## 6. SHA-256 kaydı

Her aday ve yayın yapısı için, dosya üretildiği anda:

```bash
git rev-parse HEAD
sha256sum <dosya.aab|apk|ipa>
keytool -printcert -jarfile <dosya.aab>   # imza sertifikasının parmak izi
```

Kayda anahtar ya da parola değil yalnız özet ve **açık** sertifika parmak izi yazılır. Cihaz, boyut, performans ve 16 KB raporları aynı commit ve özeti taşır; özet uyuşmazsa rapor geçersizdir.

| Tarih | Sürüm (`X.Y.Z+N`) | Commit | Tür (deneme / yayın) | Dosya | SHA-256 | Sertifika SHA-256 | Nereye yüklendi |
|---|---|---|---|---|---|---|---|
| – | – | – | – | – | – | – | – |

## 7. Değişen yol → yinelenecek test

Her değişiklikte `bash tool/kapi.sh`; aşağıdakiler ona ektir.

| Değişen | Yinelenecek |
|---|---|
| `packages/ilim_core` puanlama, tur motoru, seçim | Kritik dosya kapsamı, puan testleri, tur ekranı golden'ları |
| `packages/ilim_offline_data` şema, depo, kasa | Göç testleri (v1–v5 → güncel), kesinti ve bozuk dosya testleri, veri envanteri testi, `tool/drift_kontrol.sh`, emülatör `offline_smoke_test`, yükseltme adımı |
| `user.db` sütunu, `app_meta` anahtarı, diske yazılan yeni dosya | Envanter, gizlilik politikası, Data Safety ve App Privacy yeniden okunur |
| `pubspec.yaml`, `pubspec.lock`, Gradle bağımlılığı, eklenti sürümü | Bağımlılık raporu, izin ve manifest denetimi, 16 KB denetimi ve akışları, boyut, iOS SDK tablosu |
| Android manifesti, `data_extraction_rules.xml`, Gradle ayarı | `KAPI_MANIFEST=1 bash tool/manifest_kontrol.sh`, yedek kuralı denetimi, API 24 akışı |
| `apps/ilim_yolu/ios/` | `tool/ios_kontrol.sh`, macOS derlemesi ve iOS cihaz adımları (B7) |
| Arayüz, tema, yazı tipi, ARB | Widget ve golden testleri, kontrast testi, ekran görüntüleri güncel mi |
| Cam, gölge, animasyon, açılış zinciri | Performans gerileme testleri, cihazda açılış ve kare ölçümü |
| `content/`, `tools/icerik_cli` | `tool/icerik_kontrol.sh`, `verify-pack`, boyut, mağaza metnindeki konu listesi |
| Ses dosyaları | Ses denetimi, boyut, uçak modunda efekt adımı |
| `docs/magaza/metin` | `bash tool/magaza_metin_kontrol.sh` |
| Ağ, SDK ya da veri aktarımı ekleyen her şey | Sınır denetimi, envanter, bütün mağaza formları, ADR 0029 |

Yayın adayı değişirse o adaya bağlı bütün raporlar yenilenir.
