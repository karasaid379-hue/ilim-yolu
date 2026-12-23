# 15 · Yayın

Dal 1 (çevrimdışı) Android yayın hattı. A7'de mağazaya gönderim yoktur.
Teknik yayın adımlarının yeri burasıdır. Sürüm artışı, upload key yedeği ve
kaybı, Play App Signing, iOS sertifikası, sır yönetimi, SHA-256 kaydı ve
"değişen yol → yinelenecek test" tablosu `docs/magaza/surum-ve-imza.md`
içindedir.

## Üç derleme politikası

| | Yerel | `--deneme` | Gerçek yayın |
|---|---|---|---|
| Komut | `flutter run` (`--release` dahil) | `bash tool/yayin_derle.sh --deneme` | `bash tool/yayin_derle.sh --paket-surumu X.Y.Z` |
| İçerik | Geliştirme paketi | Yapay toplama soruları (315), `trial` işaretli | ≥ 300 onaylı, bütün eşikler |
| İmza | Debug | Ayrı test anahtarı, depo dışında | Upload key; yoksa durur |
| Ses | Eksikse sessiz | Ağaçtaki dosyalar; yalnız eksik olana yapay ton | 21 gerçek dosya; eksikse durur |
| Kimlik ve ad | Normal | `.deneme` soneki, "İlim Yolu Deneme" | Normal |
| Yayına uygun mu? | Hayır | **Hayır** | Bütün denetimler yeşilse |

Gradle tarafı (`apps/ilim_yolu/android/app/build.gradle.kts`) kipi
`ILIM_DERLEME` ortam değişkeninden okur (`deneme` ya da `yayin`; boşsa yerel)
ve şunları zorlar:

- `--dart-define=ILIM_DENEME=true` yalnız `ILIM_DERLEME=deneme` ile derlenir.
  Deneme paketini kabul eden sabit (`lib/data/trial_build.dart`) gerçek yayında
  `false`'tur; ikilide `ILIM_DENEME_YAPISI` metni bulunmadığı taranır.
- `deneme` ve `yayin` kiplerinde debug imzasına düşülmez; anahtar ortam
  değişkeni eksikse derleme durur. `key.properties` kullanılmaz.
- `minSdk = 24`, `targetSdk = 36` açık sabittir.
- Flutter motorunun paketlenmediği ABI'lerin eklenti kütüphaneleri pakete
  girmez (`--target-platform` ne ise o).

## Gerçek yayın

Gerçek yayın yalnız temiz çalışma ağacından derlenir (`git status --porcelain`
boş) ve sertifika özeti 64 onaltılık hane olarak okunamazsa durur.

Upload key depo dışında tutulur ve yalnız ortam değişkeniyle verilir:

| Değişken | İçerik |
|---|---|
| `ILIM_UPLOAD_KEYSTORE` | Anahtar deposunun yolu (depo dışı) |
| `ILIM_UPLOAD_KEYSTORE_PASSWORD` | Depo parolası |
| `ILIM_UPLOAD_KEY_ALIAS` | Takma ad |
| `ILIM_UPLOAD_KEY_PASSWORD` | Anahtar parolası |

Parolalar komut satırına, günlüğe ya da depoya yazılmaz. Betik önce dört
önkoşulu (içerik paketi sürümü, içerik, ses, anahtar) birlikte denetler ve
eksiklerin hepsini tek seferde yazar (temiz ağaç beşinci önkoşuldur); `--on-denetim` yalnız bu denetimi koşar.

### İçerik paketi sürümü

`--paket-surumu X.Y.Z` gerçek yayında zorunludur; manifeste ve "Hakkında"
ekranına bu değer yazılır. İçerik değişen her yayında artırılır. Deneme paketi
hep `0.0.0-deneme` taşır (parametre verilemez).

## Derleme ve çıktı

- Derleme, çalışma ağacının ayrı kopyasında yapılır (`ILIM_DERLEME_DIZINI`;
  varsayılan deponun yanında `ilim_yolu_derleme`, yol ASCII olmalı). Çalışma
  ağacındaki `assets/` değişmez; git'in yok saydığı dosyalar kopyalanmaz.
- Deneme kipi ağaçtaki ses dosyalarını olduğu gibi kullanır, yalnız eksik ada
  yapay ton üretir (ayrı kopyada; var olan dosyaya yazılmaz). Hangisinin
  kullanıldığı çıktıya ve `kayit.txt`'ye `ses: gerçek N, yapay M` diye yazılır.
- Deneme anahtarı `ILIM_DENEME_ANAHTAR_DIZINI` (varsayılan
  `~/.ilim_yolu/deneme`) içinde bir kez üretilir.
- Çıktı `build/yayin/<kip>/`: APK, AAB ve `kayit.txt` (commit, sertifika
  özeti, boyut, SHA-256, cihaza indirme tahmini).
- Aday geçici klasörde denetlenir; çıktı klasörüne yalnız bütün denetimler
  yeşilse taşınır. Önceki koşunun APK, AAB ve `kayit.txt` dosyaları koşunun
  başında kaldırılır.
- Kopyalanan her dosyanın özeti çalışma ağacıyla karşılaştırılır.
- Deneme paketinin boyutu gerçek yayını temsil etmez.

## Denetimler

`tool/yayin_denetle.sh <deneme|gercek> <apk> <aab>` son çıktıyı denetler
(`yayin_derle.sh` kendisi çağırır):

| Denetim | Araç |
|---|---|
| İzin tablosu, hedef/en düşük API, `debuggable`, `pageSizeCompat`, yedek | `tool/manifest_kontrol.sh`, `tool/android_izin_tablosu.txt` |
| Uygulama kimliği, imza sertifikası | `tool/yayin_kurallari.sh` |
| Debug varlığı, galeri, geliştirici belirteci, Dal 2 (`ilim_online`), `trial` işareti | `tool/yayin_kurallari.sh` |
| 21 ses dosyası | betik |
| İçerik paketi | `icerik_cli verify-pack [--deneme]` |
| 16 KB: bütün `.so` (ELF), `zipalign -P 16`, AAB `PAGE_ALIGNMENT_16K`, bundletool cihaz paketleri | `tool/16kb_kontrol.sh` |

bundletool ayrıca indirilmez: AGP'nin Gradle önbelleğindeki sürüm
(`com.android.tools.build:bundletool`, `build.gradle.kts`) kullanılır.

Betiklerin öz testleri `tool/test/` altındadır ve `tool/kapi.sh` içinde koşar;
`KAPI_YAYIN=1` deneme derlemesini de kapıya ekler.

## Cihaz ve emülatör akışı

`bash tool/emulator_akisi.sh` deneme APK'sını emülatöre temiz kurar ve
açılış, profil, tur, sonuç kaydı, kapat/aç ile ses motorunu sınar. 16 KB
x86_64 emülatör akışı A7'de geçti (`docs/arastirma/a7-surum-adayi.md`);
telefon ve ARM64 16 KB testleri B7'dedir.
