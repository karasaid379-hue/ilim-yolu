# 0018 · Ses, ses oturumu ve metin okuma eklentileri (flutter_soloud, audio_session, flutter_tts)

- **Durum:** Kabul
- **Tarih:** 2026-12-17
- **Aşama:** A6 (Parça 3)

## Bağlam

A6; gerçek ses motoru (ADR 0005), merkezi ses oturumu ve cihaz üstü metin okuma getirir. Üç yeni yerel eklenti gerekir ve Dal 1'de ağ yasağı vardır (`tool/yasak_paketler.txt`, `tool/sinir_gecisli.dart`). Parça 0'da paketlerin bağımlılık ağaçları ve kaynakları incelendi; bu kayıt kararları ve doğrulananları yazar.

## Paketler (pub.dev, 2026-12-17)

| Paket | Sürüm | Alt sınır (SDK) | Not |
|---|---|---|---|
| `flutter_soloud` | ^5.6.0 | Dart ≥ 3.11, Flutter ≥ 3.41 | Derleme kancası (hooks) ile yerel C++ derler; `flutter test` de araç zincirini ister (ilk koşu ~2 dk) |
| `flutter_tts` | ^4.2.5 | Dart ≥ 3.4 | Android ve iOS için cihazın kendi TTS motoru |
| `audio_session` | ^0.2.4 | Dart ^3.6, Flutter ≥ 3.27 | `rxdart` getirir |

Hepsi yalnız `packages/ilim_audio`'ya eklenir. Projenin Dart ^3.14 ve Flutter 3.50 sürümleriyle uyumludur.

## Kararlar

### 1. flutter_soloud > http: DAR, gerekçeli istisna

flutter_soloud 5.6.0 `http` paketine bağımlıdır; bu `tool/yasak_paketler.txt` kuralını tetikler. İnceleme sonucu:

- `http` yalnız ağdan ses yükleyen API (`SoLoud.loadUrl`) içindir; `loadAsset` (paket varlıkları) ağa dokunmaz.
- Android arm64 **release AOT** çıktısında (`libapp.so`) `package:http` / `loadUrl` izi yoktur (eşleşme 0): kullanılmayan ağdan yükleme kodu AOT çıktısına girmez.
- **Birleşik release manifestinde `INTERNET` izni yoktur** (birleşik manifest: `build/app/intermediates/merged_manifests/release/processReleaseManifest/AndroidManifest.xml`).
- Yerel C++ koduna ağ girmez.

Karar: `tool/sinir_gecisli.dart` yalnız **`flutter_soloud > http` kenarına** gerekçeli ve yorumlu izin verir. `http` başka bir yoldan (başka bir paket ya da doğrudan bağımlılık) gelirse kapı yine kırmızıdır; istisnalı `http`'nin alt ağacı da denetlenir (öz test: `tool/test/sinir_kontrol_test.sh`). Güvenceler:

1. `packages/ilim_audio/test/dependency_rules_test.dart`: `lib/` ve `test/` içinde ağdan yükleme API'si, `package:http` ve `package:flutter_soloud/src/` yok; pubspec beyaz listesi dar (`flutter`, `ilim_core`, `flutter_soloud`, `audio_session`, `flutter_tts`).
2. Kapıda `tool/manifest_kontrol.sh`: birleşik release manifestinde `INTERNET` ve `RECORD_AUDIO` yok (SDK yoksa "atlandı"; `KAPI_MANIFEST=1` zorlar).
3. **flutter_soloud sürümü yükseltilirken (yazılı adım):** (a) `dart pub deps` ile yeni bağımlılık ağacını incele; (b) `flutter build apk --release -t lib/main_offline.dart` ile Android arm64 release derle ve `libapp.so`'da `package:http`/ağdan yükleme izinin olmadığını doğrula (ör. `strings libapp.so | grep -c "package:http"` = 0); (c) `bash tool/manifest_kontrol.sh`; (d) yerel kaynak ağacında soket/ağ çağrısı aranır; (e) sonuçları bu kayda ekle. Biri başarısızsa yükseltme yapılmaz.

### 2. Xiph kitaplıkları kapalı, ses biçimleri WAV/MP3

Kök `pubspec.yaml`: `hooks: user_defines: flutter_soloud: no_xiph_libs: true`. Xiph (Ogg/Vorbis/Opus/FLAC) kitaplıkları derleme zamanında GitHub `latest` indirmesiyle gelir (belirsiz sürüm, ağ erişimi gerektirir); kapatılınca `flutter test` çıktısı "Xiph libs [disabled]" olur (Parça 0'da doğrulandı). Efektler WAV; arka plan döngüleri WAV/MP3 (OGG/M4A kullanılmaz). 60 sn'lik 44,1 kHz mono WAV ≈ 5,3 MB olduğundan döngü için MP3 ya da kısa WAV değerlendirilir; MP3'ün dikiş (gapless) uyarısı `packages/ilim_audio/docs/OKU-BENI.md`'dedir. **Android'de `no_xiph_libs`'in etkisi doğrulanmadı: cihazda/derlemede doğrulanır.**

### 3. Ses oturumu: tek sahip, platforma göre politika

- **iOS:** flutter_soloud iOS'ta oturumu etkinleştirmez ve kategori ayarlamaz (`noAudioSessionActivate`, kategori yok). Bu yüzden iOS'ta `AudioSessionManager` kategoriyi **ambient** yapar ve `setActive(true)` çağırır; her metin okumadan önce yeniden uygular. iOS'ta `interruptionEventStream` çalışır.
- **Android:** ses odağı **istenmez**, `AudioSession.setActive(true)` **çağrılmaz** (varsayılanı kalıcı odaktır ve başka uygulamanın müziğini keser). `interruptionEventStream` Android'de ses odağı talep edilince çalışır; odak talep etmeyen uygulama ona güvenemez (olaylar hiç gelmez demek değildir). flutter_soloud Android'de cihaz bildirimlerinden yalnız started/stopped bildirir; telefon görüşmesini soloud bildirimiyle yakalamaya güvenilmez. Bu yüzden Android'de kesinti ve kulaklık yönetimi: **uygulama yaşam döngüsü** (`inactive` kıs, `hidden`/`paused` dur), **uygulamanın kendi yerel alıcısı** ve cihaz testi. **audio_session `becomingNoisyEventStream` Android'de ses odağı olmadan GELMEZ:** 0.2.4 `AndroidAudioManager.kt` `registerNoisyReceiver()`'ı yalnız `requestAudioFocus` başarılıysa çağırır, biz odak istemeyiz. Bu yüzden Android'de `ACTION_AUDIO_BECOMING_NOISY` için küçük bir `BroadcastReceiver` yazılmıştır (`apps/ilim_yolu/android/.../AudioRouteChannel.kt`, kanal `ilim/audio_route`; Dart tarafı `ilim_audio/lib/src/platform/android_noisy_channel.dart`, `PluginAudioSessionBackend` Android'de olayı bu kanaldan besler). İzin GEREKMEZ, ses odağı İSTENMEZ, ağ yoktur. Kanal kayıtlı değilse (test) akış boştur, çökme yoktur. iOS'ta audio_session akışı kullanılır.
- Politika `AudioSessionPolicy` saf değer nesnesidir; arka uç sahte olarak test edilir (iOS ambient + etkinleştirme; Android'de `setActive` yok). Kesinti ve kulaklık olayları yalnız `AudioSessionManager`'da dinlenir.
- flutter_soloud kendi kesinti/route dinleyicilerini taşır: audio_session ile çakışma riski **cihaz testi** maddesidir.

### 4. flutter_tts: oturum paylaşımı ve tamamlanma

- `setSharedInstance(true)` iOS'ta oturumu **etkinleştirir** (yalnız bir "paylaşım bayrağı" değildir) ve `setIosAudioCategory` kategoriyi değiştirir. İkisi de yalnız `AudioSessionPolicy.applyToTts` içinden çağrılır; kategori her zaman `ambient`'tır (seçenek gerekmez, ambient karışmayı kendiliğinden sağlar). Başka hiçbir dosya çağıramaz (kaynak taraması testi + sahte TTS kaydı).
- `awaitSpeakCompletion` GÜVENİLİR DEĞİLDİR (iOS yalnız didFinish'te tamamlar; Android onStop'ta tamamlamaz). Tamamlanma, iptal ve hata **işleyicilerle** (`setCompletionHandler`, `setCancelHandler`, `setErrorHandler`) ve bir **nesil sayacıyla** izlenir; işleyiciler hangi konuşmaya ait olduklarını bildirmediğinden iptal olayı EŞZAMANSIZDIR (flutter_tts 4.2.5: Android `onStop` `handler.post` ile, iOS `didCancel` kendi kuyruğundan; olay `stop()` döndükten sonra gelebilir) ve işleyiciler hangi konuşmaya ait olduklarını bildirmez. Bu yüzden `TtsPort` bir **başlama işleyicisi** de taşır (`setStartHandler`: Android `onStart`, iOS `didStart`) ve bir parça YALNIZ başlama olayı geldikten sonra "başladı" sayılır; başlamamış parça için gelen tamamlandı/iptal olayları önceki okumaya aittir ve yok sayılır (hata olayı her durumda geçerlidir). Kalan küçük risk: durdurulan okumanın başlama olayı yeni okumadan sonra gelirse (olay kuyruğunda sıra korunduğundan beklenmez) cihaz testi maddesidir. `QuestionReadAloud.speak` okumanın nasıl bittiğini döndürür (`ReadAloudResult`: `completed`/`cancelled`/`failed`); okuma evresini yalnız `completed` bitirir, iptal, hata ve kesintide evre "Hazırım" ya da süre ile sürer. `speak(focus: false)`: Android'de ses odağı istenmez. Hata dışarı sızmaz; `maxDuration` dolunca durdurulur.
- **Android çevrimdışı Türkçe ses seçimi** (saf fonksiyon, tablo testli): `getVoices` Android'de `Map<String, String>` döner ve `network_required` `"0"`/`"1"` STRING'idir, dil `tr-TR`. Önce `isLanguageInstalled('tr-TR')` (**yalnız Android**; iOS'ta uygulanmamıştır, MissingPluginException verir; iOS'ta `isLanguageAvailable`). Çevrimdışı (`"0"`) tr-TR ses varsa `setVoice({'name','locale'})`; ses listesi boş ya da alan bilinmiyorsa yüklü dil kabul edilir; tr-TR seslerin hepsi ağ gerektiriyorsa `onDevice=false` olur ve `ReadAloudPolicy` okumayı kapatır (yardım kartı Parça 5). Dilin yüklü olması çevrimdışı garantisi sayılmaz: **uçak modunda cihazda doğrulanır**.
- Android 11+ için kaynak manifeste `<queries><intent><action android:name="android.intent.action.TTS_SERVICE"/></intent></queries>` eklenir (izin değildir).
- flutter_tts'in Kotlin Gradle Plugin uyarısı riski izlenir: Android derlemesinde KGP/AGP sürüm uyarısı çıkarsa eklenti sürümü ve proje Gradle ayarı birlikte değerlendirilir.

### 5. Mimari

`EngineAudioService` mevcut `AudioService` arayüzünün gerçek uygulamasıdır (ikinci servis yok). Arkasında portlar: `SoundEngine`, `AudioSessionManager` (`AudioSessionBackend` ile), `TtsPort`. Gerçek bağdaştırıcılar `package:ilim_audio/platform.dart` altındadır ve yalnız uygulama import eder; saf kısım eklentiye dokunmaz (test denetler). `dart:io` bu pakette kullanılmaz (platform `defaultTargetPlatform` ile bulunur). Efekt ve arka plan düzeyleri bağımsızdır; rastgele perde/düzey oynaması yoktur.

## Sonuçlar

- Derleme ilk seferde yerel C++ derler (Windows'ta MSVC gerekir); sonraki koşular önbellekten gelir.
- Yeni eklenti eklemek ya da `http`'ye başka bir yol açmak kapıyı kırar.
- Cihazda doğrulanacaklar (`docs/arastirma/a6-ses-cihaz-olcumleri.md`): Android'de `no_xiph_libs` etkisi, MP3 döngü dikişi, iOS sessiz anahtarı, soloud ve audio_session dinleyicilerinin çakışması, telefon görüşmesi ve kulaklık davranışı, ekran okuyucu + elle TTS çakışması, uçak modunda TTS, gecikme < 50 ms.
