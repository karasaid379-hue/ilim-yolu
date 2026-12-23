# A7: iOS SDK gizlilik tablosu (ön döküm)

Hukuki görüş değildir; ekip/danışman tarafından kontrol edilecek. iOS bu bilgisayarda (Windows) **derlenemez**. Aşağıdakiler paket kaynaklarından ve Apple'ın sayfasından okundu; arşivdeki manifestler, imzalar, birleşik gizlilik raporu ve IPA **B7 [M]**.

- Apple listesi: https://developer.apple.com/support/third-party-SDK-requirements/ · okuma 2026-12-22 · resmî. Listede bizimkilerden yalnız **Flutter, `path_provider`, `path_provider_ios`** var. `path_provider_foundation`, `flutter_soloud`, `flutter_tts`, `audio_session`, `sqlite3`, `objective_c` ve "sqlite" adında bir kayıt yok.
- Sayfaya göre listedeki SDK'lar için gizlilik manifesti, binary bağımlılık olarak kullanıldığında imza da gerekir; listedekileri yeniden paketleyen SDK'lar da kapsamdadır.
- Paket kaynağı yolları `C:\pub-cache\hosted\pub.dev\` altındadır. Sürümler `pubspec.lock` ile aynıdır.

## Tablo

"Required Reason API" sütunu yalnız **kaynakta görülen çağrıyı** söyler; binary'nin gerçek sembolleri B7'de bakılır.

| SDK | Apple listesinde mi | Gizlilik manifesti var mı | Required Reason API kullanıyor mu | Binary mi | İmza gerekiyor mu |
|---|---|---|---|---|---|
| Flutter (motor) | Evet | Evet (motor kaynağı: dosya zaman damgası `0A2A.1`, `C617.1`; açılış zamanı `35F9.1`) | Evet (kendi manifesti bildiriyor) | Evet (`Flutter.xcframework`) | Evet (binary ve listede); arşivde doğrulama B7 [M] |
| `path_provider` 2.1.6 | Evet | Yok; paket yalnız Dart (yerel kod yok) | Kaynakta yok | Hayır (Dart, uygulama AOT'sine derlenir) | Binary olmadığı için beklenmiyor; B7 [M] |
| `path_provider_ios` | Evet | Uygulanmaz: bu paket kilitte **yok** | Uygulanmaz | Uygulanmaz | Uygulanmaz. `path_provider_foundation` ile aynı sayıldığı varsayılmaz; B7'de gerçek framework adlarıyla eşleştirilir |
| `path_provider_foundation` 2.6.0 | Hayır (listedeki ad değil) | Yok; `ios/`/`darwin/` klasörü yok, `dartPluginClass` + `objective_c` | Kaynakta yok | Hayır (Dart FFI) | B7 [M] (listedeki `path_provider`'ı yeniden paketleyen sayılıp sayılmayacağı doğrulanamadı) |
| `flutter_soloud` 5.6.0 | Hayır | Evet (`ios/flutter_soloud/Sources/flutter_soloud/PrivacyInfo.xcprivacy`: dosya zaman damgası `C617.1`, `3B52.1`; açılış zamanı `35F9.1`) | Evet (aşağıda) | Kaynaktan derlenen dinamik kitaplık (derleme kancası ve `Package.swift`/podspec) | Listede değil; gerekmez. Manifestin arşive girdiği B7 [M] |
| `flutter_tts` 4.2.5 | Hayır | Yok | Kaynakta bulunmadı (`ios/Classes/*.swift`, `*.m`) | Kaynaktan derlenir (podspec `static_framework`) | Gerekmez |
| `audio_session` 0.2.4 | Hayır | Yok | Kaynakta bulunmadı (`ios/audio_session/Sources`) | Kaynaktan derlenir | Gerekmez |
| `sqlite3` 3.9.3 | Hayır | Yok | Kaynak paket önbelleğinde değil (derleme kancası hazır ikili indirir). Aynı sürümün Android ikilisi `stat`, `fstat`, `lstat` içe aktarıyor; iOS için B7 [M] | Evet (`libsqlite3.arm64.ios.dylib`, özet denetimli indirme: `lib/src/hook/asset_hashes.dart:29`) | Listede değil; B7 [M] |
| `objective_c` 9.6.4 | Hayır | Yok | Kaynakta bulunmadı (`src/`) | Kaynaktan derlenen dinamik kitaplık (`hook/build.dart`, yalnız iOS/macOS) | Listede değil; gerekmez |

## Required Reason API kanıtları (kaynak satırları)

`flutter_soloud-5.6.0/ios/flutter_soloud/Sources/flutter_soloud/src/` altında:

| Kategori | Dosya:satır | Çağrı |
|---|---|---|
| Dosya zaman damgası | `native_stream/native_stream_decoder_apple.cpp:42` | `fstat` |
| Dosya zaman damgası | `native_stream/m4a_gapless.cpp:328` | `fstat` |
| Dosya zaman damgası | `soloud/src/audiosource/wav/soloud_wavstream.cpp:349` | `fstat` |
| Dosya zaman damgası | `soloud/src/backend/miniaudio/miniaudio.h:61777` | `fstat` |
| Açılış zamanı | `soloud/src/backend/miniaudio/miniaudio.h:20133`, `20138` | `mach_absolute_time` |

`os_decoder_android.cpp` ve `native_stream_decoder_android.cpp` içindeki `fstat` çağrıları Android içindir.

Flutter motoru manifesti: `flutter/engine/src/flutter/shell/platform/darwin/ios/framework/PrivacyInfo.xcprivacy` (Flutter 3.47.6 kurulumu).

Uygulamanın kendi Swift kodunda (`ios/Runner/AppDelegate.swift`, `SceneDelegate.swift`) ve Dart kodunda (`lib/`, `packages/*/lib`) bu API'lerin doğrudan çağrısı bulunmadı. Yedekten hariç tutma (`isExcludedFromBackup`) Required Reason API listesinde değildir.

## Uygulama manifesti taslağı

`apps/ilim_yolu/ios/Runner/PrivacyInfo.xcprivacy` (Runner hedefinin kaynaklarında; `tool/ios_kontrol.sh` denetler): izleme yok, izleme alan adı yok, toplanan veri yok, API: dosya zaman damgası `C617.1` (uygulama kapsayıcısındaki dosyalar). Bu kayıt, manifesti olmayan paketlenmiş `sqlite3` için ihtiyaten konuldu; Apple'ın SDK başına manifest beklentisini karşıladığı **doğrulanmadı**.

## İzin açıklamaları

`Info.plist`'te mikrofon, konuşma tanıma ve izleme açıklaması ile ATS istisnası yoktur. `audio_session` mikrofon kodunu `AUDIO_SESSION_MICROPHONE` ile korur; varsayılanı 0'dır (`DarwinAudioSession.h:3-4`, `Package.swift:22`). Ortam değişkeni verilmedikçe mikrofon izni istenen kod derlenmez.

## B7 [M] listesi

1. Arşivden (`.ipa`) her framework/dylib'in adı; Apple listesiyle eşleştirme (özellikle `path_provider_*`).
2. Xcode "Generate Privacy Report" çıktısı; App Store Connect uyarıları.
3. `sqlite3` ikilisinin içe aktardığı semboller (`stat` ailesi, `statfs`); gerekirse uygulama manifestine disk alanı gerekçesi.
4. `flutter_soloud` manifestinin arşive hangi yoldan (CocoaPods kaynak paketi ya da SwiftPM) girdiği; derleme kancasının ürettiği kitaplıkla ilişkisi.
5. Flutter.xcframework imzası.
6. İkon, açılış ekranı (`LaunchBackground` açık/koyu) ve yedekten hariç tutmanın cihazda doğrulanması.
7. `Podfile.lock` / `Package.resolved` (depoda yok).
