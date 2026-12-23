# A7: bağımlılık denetimi (Android ve Dart)

Hukuki görüş değildir; ekip/danışman tarafından kontrol edilecek. Okuma tarihi 2026-12-22. iOS SDK tablosu ayrı belgededir: `a7-ios-sdk.md`.

Denetim: `bash tool/bagimlilik_kontrol.sh` (kilitteki paket ve sürüm raporda yoksa düşer; `BAGIMLILIK_APK=<apk>` ile açıklanamayan `.so` de düşer). Öz test: `bash tool/test/bagimlilik_kontrol_test.sh`.

## Yöntem ve sınırlar

- Grafik: `dart pub deps --json` (kök `ilim_yolu`, geliştirme bağımlılıkları ve Dal 2 alt ağacı hariç); sürümler `pubspec.lock`.
- "Android AOT izi": arm64 release `libapp.so` (yerel derleme) içinde `package:<ad>/` dizgisi var mı. "yok", kodun pakete girmediğine güçlü işarettir, kesin kanıt değildir.
- Ağ ve tanımlayıcı: her Dal 1 paketinin `lib/` klasörü (`C:\\pub-cache`, Flutter SDK) `HttpClient(`, `Socket`, `package:http/`, `ANDROID_ID`, `identifierForVendor`, `advertisingIdentifier` için tarandı; eklentilerin Java/Kotlin/Swift/C++ klasörleri de benzer kalıplarla. Bu bir metin taramasıdır, satır satır kod incelemesi değildir.
- "Families: uygun" Google ya da Apple onayı **değildir**; "bu incelemede veri, tanımlayıcı ve ağ kullanımı görülmedi" demektir. Play SDK Index kaydı bakılmadı (doğrulanamadı).

## Sonuç özeti

- Veri toplayan, cihaz tanımlayıcısı okuyan ya da reklam/analitik/çökme raporlayan bileşen görülmedi.
- Birleşik release manifestinde tek izin `org.ilimyolu.ilim_yolu.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION` (kaynağı `androidx.core:core:1.13.1` AAR manifesti; uygulamanın kendi alıcı koruması). `INTERNET`, `RECORD_AUDIO`, `AD_ID` yok.
- `classes.dex`: `HttpURLConnection`, `java.net.Socket`, `java.net.URL`, `okhttp`, `AdvertisingIdClient`, `com.google.android.gms`, `firebase`, `android_id`, `getImei`, `getMacAddress` yok. `Settings.Secure` yalnız `getInt`/`getUriFor` ile (Flutter erişilebilirlik ayarları); `getDeviceId` yalnız `MotionEvent`/`KeyEvent` üzerinde (girdi aygıtı numarası, cihaz tanımlayıcısı değil).
- Dikkat isteyenler: aşağıdaki "Dikkat" bölümü.

## Dart/Flutter: Dal 1 uygulamasının grafiği

<!-- paketler:dal1 -->
| Paket | Sürüm | Android AOT izi | Ne işe yarar | Veri toplama | Cihaz tanımlayıcısı | Ağ | Families | Lisans |
|---|---|---|---|---|---|---|---|---|
| args | 2.7.0 | yok (derleme aracı) | komut satırı ayrıştırma (jni araçları) | yok | yok | yok | uygun | BSD-3 |
| async | 2.13.1 | var | asenkron yardımcıları | yok | yok | yok | uygun | BSD-3 |
| audio_session | 0.2.4 | var | ses oturumu (eklenti) | yok | yok | yok | uygun | MIT |
| boolean_selector | 2.1.2 | yok (test zinciri) | test seçici | yok | yok | yok | uygun | BSD-3 |
| characters | 1.4.1 | var | Unicode karakter dizisi | yok | yok | yok | uygun | BSD-3 |
| clock | 1.1.3 | yok (ayıklanmış) | saat soyutlaması | yok | yok | yok | uygun | Apache-2.0 |
| code_assets | 2.2.0 | yok (derleme aracı) | yerel kod varlığı derleme kancası | yok | yok | yok | uygun | BSD-3 |
| collection | 1.19.1 | var | koleksiyon yardımcıları | yok | yok | yok | uygun | BSD-3 |
| convert | 3.1.2 | var | kodlayıcılar | yok | yok | yok | uygun | BSD-3 |
| crypto | 3.0.8 | var | SHA özetleri (paket doğrulama) | yok | yok | yok | uygun | BSD-3 |
| cupertino_ui | 1.1.8 | var | iOS tarzı bileşenler | yok | yok | yok | uygun | BSD-3 |
| drift | 2.36.0 | var | SQLite erişim katmanı | yok | yok | yok | uygun | MIT |
| fake_async | 1.3.3 | yok (test zinciri) | testte sahte zaman | yok | yok | yok | uygun | Apache-2.0 |
| ffi | 2.2.0 | var | yerel kod çağrısı | yok | yok | yok | uygun | BSD-3 |
| file | 7.0.1 | yok (derleme aracı) | dosya sistemi soyutlaması | yok | yok | yok | uygun | BSD-3 |
| fixnum | 1.1.1 | yok (ayıklanmış) | 64 bit tam sayı | yok | yok | yok | uygun | BSD-3 |
| flutter | 0.0.0 | var | arayüz çerçevesi | yok | yok | `Image.network` vb. API var, çağrılmıyor | uygun | BSD-3 |
| flutter_localizations | 0.0.0 | var | yerelleştirme | yok | yok | yok | uygun | BSD-3 (Flutter) |
| flutter_riverpod | 3.5.0 | var | durum yönetimi | yok | yok | yok | uygun | MIT |
| flutter_soloud | 5.6.0 | var | ses motoru (C++) | yok | yok | `loadUrl` API'si var, çağrılmıyor | uygun | MIT |
| flutter_test | 0.0.0 | yok (test zinciri) | test çerçevesi | yok | yok | yok | uygun | BSD-3 (Flutter) |
| flutter_tts | 4.2.5 | var | cihazın metin okuma motoru | okunacak metni cihaz motoruna verir; motorun davranışı doğrulanamadı | yok | yok | uygun | MIT |
| flutter_web_plugins | 0.0.0 | yok (başka platform) | web eklenti iskeleti | yok | yok | yok | uygun | BSD-3 (Flutter) |
| glob | 2.2.0 | yok (derleme aracı) | dosya kalıbı eşleme | yok | yok | yok | uygun | BSD-3 |
| go_router | 18.2.0 | var | ekran yönlendirme | yok | yok | yok | uygun | BSD-3 |
| hooks | 2.2.0 | yok (derleme aracı) | derleme kancası altyapısı | yok | yok | yok | uygun | BSD-3 |
| http | 1.7.0 | yok (ayıklanmış) | HTTP istemcisi (yalnız flutter_soloud.loadUrl; bkz. istisna) | yok | yok | kitaplık ağ istemcisidir; AOT'de yok | uygun (kullanılmıyor) | BSD-3 |
| http_parser | 4.1.3 | yok (ayıklanmış) | HTTP başlık ayrıştırma (http ile) | yok | yok | yok | uygun | BSD-3 |
| intl | 0.20.3 | var | tarih/sayı biçimleme | yok | yok | yok | uygun | BSD-3 |
| jni | 1.2.1 | var | Java köprüsü (path_provider_android) | yok | yok | yok | uygun | BSD-3 |
| jni_flutter | 1.1.0 | var | jni için Flutter bağlamı | yok | yok | yok | uygun | BSD-3 |
| jni_util | 1.0.0 | yok (derleme aracı) | jni araçları | yok | yok | yok | uygun | BSD-3 |
| leak_tracker | 11.0.2 | yok (test zinciri) | testte sızıntı izleme | yok | yok | yok | uygun | BSD-3 |
| leak_tracker_flutter_testing | 3.0.10 | yok (test zinciri) | testte sızıntı izleme | yok | yok | yok | uygun | BSD-3 |
| leak_tracker_testing | 3.0.2 | yok (test zinciri) | testte sızıntı izleme | yok | yok | yok | uygun | BSD-3 |
| listen | 1.0.1 | var | dinlenebilir nesne yardımcıları | yok | yok | yok | uygun | BSD-3 |
| logging | 1.3.0 | var | bellek içi günlük API'si (dışarı göndermez) | yok | yok | yok | uygun | BSD-3 |
| matcher | 0.12.20 | yok (test zinciri) | test eşleyicileri | yok | yok | yok | uygun | BSD-3 |
| material_color_utilities | 0.13.0 | var | renk hesapları | yok | yok | yok | uygun | Apache-2.0 |
| material_ui | 1.13.0 | var | Material bileşenleri | yok | yok | yok | uygun | BSD-3 |
| meta | 1.19.0 | var | kod açıklamaları | yok | yok | yok | uygun | BSD-3 |
| native_toolchain_c | 0.19.6 | yok (derleme aracı) | derlemede C derleyicisi çağırma | yok | yok | yok | uygun | BSD-3 |
| objective_c | 9.6.4 | yok (başka platform) | Objective-C köprüsü (yalnız iOS/macOS) | yok | yok | yok | uygun | BSD-3 |
| package_config | 3.0.0 | yok (derleme aracı) | paket yapılandırması okuma | yok | yok | yok | uygun | BSD-3 |
| path | 1.9.1 | var | yol birleştirme | yok | yok | yok | uygun | BSD-3 |
| path_provider | 2.1.6 | var | uygulama klasörü yolları (eklenti) | yok | yok | yok | uygun | BSD-3 |
| path_provider_android | 2.3.1 | var | path_provider Android uygulaması | yok | yok | yok | uygun | BSD-3 |
| path_provider_foundation | 2.6.0 | yok (başka platform) | path_provider iOS/macOS uygulaması | yok | yok | yok | uygun | BSD-3 |
| path_provider_linux | 2.2.2 | yok (başka platform) | path_provider Linux uygulaması | yok | yok | yok | uygun | BSD-3 |
| path_provider_platform_interface | 2.1.3 | var | path_provider arayüzü | yok | yok | yok | uygun | BSD-3 |
| path_provider_windows | 2.3.0 | yok (başka platform) | path_provider Windows uygulaması | yok | yok | yok | uygun | BSD-3 |
| platform | 3.2.0 | yok (başka platform) | platform soyutlaması | yok | yok | yok | uygun | BSD-3 |
| plugin_platform_interface | 2.1.8 | var | eklenti arayüz tabanı | yok | yok | yok | uygun | BSD-3 |
| process | 5.0.6 | yok (derleme aracı) | süreç soyutlaması | yok | yok | yok | uygun | BSD-3 |
| pub_semver | 2.2.1 | yok (derleme aracı) | sürüm karşılaştırma | yok | yok | yok | uygun | BSD-3 |
| record_use | 1.1.1 | yok (derleme aracı) | derleme kancası kayıtları | yok | yok | yok | uygun | BSD-3 |
| riverpod | 3.5.0 | var | durum yönetimi çekirdeği | yok | yok | yok | uygun | MIT |
| rxdart | 0.28.0 | var | akış yardımcıları (audio_session) | yok | yok | yok | uygun | Apache-2.0 |
| sky_engine | 0.0.0 | yok (`dart:` olarak motorda) | Dart çekirdek kitaplık bildirimleri | yok | yok | yok | uygun | MIT |
| source_span | 1.10.2 | yok (ayıklanmış) | kaynak konumu | yok | yok | yok | uygun | BSD-3 |
| sqlite3 | 3.9.3 | var | SQLite bağlaması ve yerel kitaplık | yok | yok | yalnız derleme anında GitHub'dan ikili indirir (özet denetimli) | uygun | MIT |
| stack_trace | 1.12.2 | var | yığın izi | yok | yok | yok | uygun | BSD-3 |
| state_notifier | 1.0.0 | yok (ayıklanmış) | durum bildirici | yok | yok | yok | uygun | MIT |
| stream_channel | 2.1.4 | var | akış kanalı | yok | yok | yok | uygun | BSD-3 |
| string_scanner | 1.4.1 | yok (ayıklanmış) | metin tarama | yok | yok | yok | uygun | BSD-3 |
| term_glyph | 1.2.2 | yok (test zinciri) | uçbirim simgeleri | yok | yok | yok | uygun | BSD-3 |
| test_api | 0.7.14 | yok (test zinciri) | test API'si | yok | yok | yok | uygun | BSD-3 |
| typed_data | 1.4.0 | yok (ayıklanmış) | tipli veri tamponları | yok | yok | yok | uygun | BSD-3 |
| uuid | 4.7.0 | var | rastgele kimlik üretimi (riverpod içi; cihaza bağlı değil) | yok | yok | yok | uygun | MIT |
| vector_math | 2.4.4 | var | vektör matematiği | yok | yok | yok | uygun | BSD-3 |
| vm_service | 15.4.0 | yok (test zinciri) | geliştirme servisi istemcisi | yok | yok | geliştirme bağlantısı; yayında yok | uygun | BSD-3 |
| web | 1.1.2 | yok (başka platform) | tarayıcı API bağlamaları (yalnız web) | yok | yok | yok | uygun | BSD-3 |
| xdg_directories | 1.1.0 | yok (başka platform) | Linux klasörleri | yok | yok | yok | uygun | BSD-3 |
| yaml | 3.1.4 | yok (derleme aracı) | YAML ayrıştırma (derleme kancası) | yok | yok | yok | uygun | MIT |
<!-- paketler:bitir -->

Kendi paketlerimiz (`ilim_*`) tabloya girmez.

### İstisna: `flutter_soloud → http` (ADR 0018)

`flutter_soloud` 5.6.0, yalnız ağdan ses yükleyen `SoLoud.loadUrl` için `http` paketine bağımlıdır. Uygulama bu API'yi çağırmaz (`packages/ilim_audio/test/dependency_rules_test.dart`); arm64 release `libapp.so` içinde `package:http/` ve `loadUrl` eşleşmesi 0; birleşik manifestte `INTERNET` yok. İstisna yalnız bu kenara aittir (`tool/sinir_gecisli.dart`). `flutter_soloud` yükseltilirken ADR 0018 adımları yinelenir.

## Android yerel bağımlılıkları (`releaseRuntimeClasspath`)

Kaynak: `./gradlew :app:dependencies --configuration releaseRuntimeClasspath`. Lisanslar Gradle önbelleğindeki POM dosyalarından; AAR manifestlerinde izin ve `.so` tarandı. Ağ ve tanımlayıcı sütunu yukarıdaki manifest ve dex bulgularına dayanır; kitaplık kaynakları ayrıca okunmadı. Bu tablo `bagimlilik_kontrol.sh` denetimine girmez; lisans ekranındaki kayıtla eşleşmesi `ilim_ui` lisans testinde denetlenir.

<!-- android:basla -->
| Bileşen | Sürüm | Ne işe yarar | Veri / tanımlayıcı / ağ | Families | Lisans | Pakete dosya girer |
|---|---|---|---|---|---|---|
| androidx.activity:activity | 1.8.1 | Activity API (Flutter gömme) | görülmedi | uygun | Apache-2.0 | evet |
| androidx.annotation:annotation | 1.8.1 | derleme açıklamaları | görülmedi | uygun | Apache-2.0 | hayır (yalnız üst veri) |
| androidx.annotation:annotation-experimental | 1.4.0 | derleme açıklamaları | görülmedi | uygun | Apache-2.0 | evet |
| androidx.annotation:annotation-jvm | 1.8.1 | derleme açıklamaları | görülmedi | uygun | Apache-2.0 | evet |
| androidx.arch.core:core-common | 2.2.0 | lifecycle altyapısı | görülmedi | uygun | Apache-2.0 | evet |
| androidx.arch.core:core-runtime | 2.2.0 | lifecycle altyapısı | görülmedi | uygun | Apache-2.0 | evet |
| androidx.collection:collection | 1.1.0 | koleksiyonlar | görülmedi | uygun | Apache-2.0 | evet |
| androidx.concurrent:concurrent-futures | 1.1.0 | future yardımcıları | görülmedi | uygun | Apache-2.0 | evet |
| androidx.core:core | 1.13.1 | uyumluluk katmanı; iç alıcı iznini ekler | görülmedi | uygun | Apache-2.0 | evet |
| androidx.core:core-ktx | 1.13.1 | uyumluluk katmanı; iç alıcı iznini ekler | görülmedi | uygun | Apache-2.0 | evet |
| androidx.customview:customview | 1.0.0 | `fragment`/`media` alt bağımlılığı | görülmedi | uygun | Apache-2.0 | evet |
| androidx.exifinterface:exifinterface | 1.4.1 | Flutter görsel yönü (EXIF) | görülmedi | uygun | Apache-2.0 | evet |
| androidx.fragment:fragment | 1.7.1 | Flutter gömme | görülmedi | uygun | Apache-2.0 | evet |
| androidx.interpolator:interpolator | 1.0.0 | `fragment`/`media` alt bağımlılığı | görülmedi | uygun | Apache-2.0 | evet |
| androidx.lifecycle:lifecycle-common | 2.7.0 | yaşam döngüsü | görülmedi | uygun | Apache-2.0 | evet |
| androidx.lifecycle:lifecycle-common-java8 | 2.7.0 | yaşam döngüsü | görülmedi | uygun | Apache-2.0 | evet |
| androidx.lifecycle:lifecycle-livedata | 2.7.0 | yaşam döngüsü | görülmedi | uygun | Apache-2.0 | evet |
| androidx.lifecycle:lifecycle-livedata-core | 2.7.0 | yaşam döngüsü | görülmedi | uygun | Apache-2.0 | evet |
| androidx.lifecycle:lifecycle-livedata-core-ktx | 2.7.0 | yaşam döngüsü | görülmedi | uygun | Apache-2.0 | evet |
| androidx.lifecycle:lifecycle-process | 2.7.0 | yaşam döngüsü | görülmedi | uygun | Apache-2.0 | evet |
| androidx.lifecycle:lifecycle-runtime | 2.7.0 | yaşam döngüsü | görülmedi | uygun | Apache-2.0 | evet |
| androidx.lifecycle:lifecycle-viewmodel | 2.7.0 | yaşam döngüsü | görülmedi | uygun | Apache-2.0 | evet |
| androidx.lifecycle:lifecycle-viewmodel-savedstate | 2.7.0 | yaşam döngüsü | görülmedi | uygun | Apache-2.0 | evet |
| androidx.loader:loader | 1.0.0 | `fragment`/`media` alt bağımlılığı | görülmedi | uygun | Apache-2.0 | evet |
| androidx.media:media | 1.7.0 | `audio_session` ses odağı türleri | görülmedi | uygun | Apache-2.0 | evet |
| androidx.profileinstaller:profileinstaller | 1.3.1 | açılış profili kurulumu; dışa açık alıcı `DUMP` izniyle korunur | görülmedi | uygun | Apache-2.0 | evet |
| androidx.savedstate:savedstate | 1.2.1 | durum saklama | görülmedi | uygun | Apache-2.0 | evet |
| androidx.startup:startup-runtime | 1.1.1 | başlatıcı sağlayıcı (`exported=false`) | görülmedi | uygun | Apache-2.0 | evet |
| androidx.tracing:tracing | 1.2.0 | sistem izleme işaretleri (cihaz içi) | görülmedi | uygun | Apache-2.0 | evet |
| androidx.versionedparcelable:versionedparcelable | 1.1.1 | `fragment`/`media` alt bağımlılığı | görülmedi | uygun | Apache-2.0 | evet |
| androidx.viewpager:viewpager | 1.0.0 | `fragment`/`media` alt bağımlılığı | görülmedi | uygun | Apache-2.0 | evet |
| androidx.window:window | 1.2.0 | katlanabilir ekran bilgisi | görülmedi | uygun | Apache-2.0 | evet |
| androidx.window:window-java | 1.2.0 | katlanabilir ekran bilgisi | görülmedi | uygun | Apache-2.0 | evet |
| androidx.window.extensions.core:core | 1.0.0 | katlanabilir ekran bilgisi | görülmedi | uygun | Apache-2.0 | evet |
| com.getkeepsafe.relinker:relinker | 1.4.5 | yerel kitaplık yükleme | görülmedi | uygun | Apache-2.0 | evet |
| com.google.guava:listenablefuture | 1.0 | boş arayüz paketi | görülmedi | uygun | Apache-2.0 (kendi POM'unda alan yok; üst POM `guava-parent` 26.0-android) | evet |
| org.jetbrains:annotations | 23.0.0 | açıklamalar | görülmedi | uygun | Apache-2.0 | evet |
| org.jetbrains.kotlin:kotlin-stdlib | 2.4.20 | Kotlin standart kitaplığı | görülmedi | uygun | Apache-2.0 | evet |
| org.jetbrains.kotlin:kotlin-stdlib-common | 2.4.20 | Kotlin standart kitaplığı | görülmedi | uygun | Apache-2.0 | hayır (yalnız üst veri) |
| org.jetbrains.kotlin:kotlin-stdlib-jdk7 | 1.8.20 | Kotlin standart kitaplığı | görülmedi | uygun | Apache-2.0 | evet |
| org.jetbrains.kotlin:kotlin-stdlib-jdk8 | 1.8.20 | Kotlin standart kitaplığı | görülmedi | uygun | Apache-2.0 | evet |
| org.jetbrains.kotlinx:kotlinx-coroutines-android | 1.7.1 | eşyordamlar | görülmedi | uygun | Apache-2.0 | evet |
| org.jetbrains.kotlinx:kotlinx-coroutines-bom | 1.7.1 | eşyordamlar | görülmedi | uygun | Apache-2.0 | hayır (yalnız üst veri) |
| org.jetbrains.kotlinx:kotlinx-coroutines-core | 1.7.1 | eşyordamlar | görülmedi | uygun | Apache-2.0 | hayır (yalnız üst veri) |
| org.jetbrains.kotlinx:kotlinx-coroutines-core-jvm | 1.7.1 | eşyordamlar | görülmedi | uygun | Apache-2.0 | evet |
| org.jspecify:jspecify | 1.0.0 | boş değer açıklamaları | görülmedi | uygun | Apache-2.0 | evet |
| io.flutter: flutter_embedding_release, arm64_v8a_release, armeabi_v7a_release, x86_64_release | 1.0.0-9512202… | Flutter motoru ve gömme | görülmedi (motorda `dart:io` soketleri vardır; izin yok) | uygun | BSD-3 (POM'da alan yok; Flutter `NOTICES`) | evet |
| eklenti modülleri: audio_session, flutter_soloud, flutter_tts, jni, jni_flutter | paket sürümü | yukarıdaki Dart tablosu | yukarıdaki tablo | uygun | yukarıdaki tablo | evet |
<!-- android:bitir -->

"Pakete dosya girer: evet" olan Apache-2.0 satırları, lisans ekranındaki "Android bileşenleri" kaydıyla birebir aynı olmalıdır (`packages/ilim_ui/test/licenses/licenses_test.dart`). Bir Gradle bağımlılığı değişirse rapor yeniden alınır, tablo ve `ilimUiAndroidComponents` birlikte güncellenir; test, tablonun güncel Gradle grafiğiyle uyumunu denetlemez.

## Yerel kitaplıklar (`.so`) ve bileşenleri

ABI'ler: `arm64-v8a`, `armeabi-v7a`, `x86_64`; her birinde aynı beş dosya (15 dosya). Açıklanamayan yerel kitaplık **yok**.

| Dosya | Bileşen | Kaynağı | Ağ sembolü |
|---|---|---|---|
| `libapp.so` | Uygulamanın Dart kodu (yukarıdaki "AOT izi: var" paketleri) | Flutter AOT derlemesi | yok (armeabi-v7a'da yalnız `connect` dizgisi geçiyor; `socket`/`getaddrinfo` yok) |
| `libflutter.so` | Flutter motoru | `io.flutter:*_release` | `socket`, `connect`, `getaddrinfo`, `sendto` |
| `libflutter_soloud_plugin.so` | `flutter_soloud` (SoLoud, miniaudio, dr_libs, Signalsmith) | derleme kancası, kaynaktan | yok |
| `libsqlite3.so` | `sqlite3` paketi (SQLite) | derleme kancasının indirdiği hazır ikili | yok |
| `libdartjni.so` | `jni` (`path_provider_android` kullanır) | CMake, kaynaktan | yok |

### Gömülü kod denetimi

`flutter_soloud` 5.6.0 `hook/build.dart` kaynak listesi ve `jni` 1.2.1 `src/CMakeLists.txt` üzerinden; yalnız Android'de derlenenler (`no_xiph_libs: true`, VST3 kapalı).

| Gömülü kod | Kitaplık | Bildirim gerekir mi | Lisans ekranında |
|---|---|---|---|
| Signalsmith Stretch, Signalsmith Linear | soloud | evet (MIT) | eklendi |
| PFFFT / FFTPACK (`src/pffft/pffft.c`) | soloud | evet (ikili dağıtım maddesi) | eklendi |
| SoLoud (çekirdek, filtreler, ses kaynakları) | soloud | hayır (zlib); yine de eklendi | eklendi |
| miniaudio, dr_wav, dr_mp3, dr_flac | soloud | hayır (kamu malı ya da MIT-0) | yok |
| SoLoud içindeki AY/sndchip (kamu malı), sfxr, vizsn, vic (zlib), fftreal (WTFPL), Ooura FFT (ücretsiz kullanım) | soloud | hayır (`src/soloud/LICENSE`: ikili dağıtımda atıf gerekmez) | SoLoud kaydı altında |
| SoLoud `speech/klatt` | soloud | dosyada lisans başlığı yok; `src/soloud/LICENSE` beyanına dayanılıyor, ayrıca **doğrulanamadı** | SoLoud kaydı altında |
| libc++ (statik) | soloud | hayır (Apache-2.0, LLVM istisnası) | yok |
| `third_party/global_jni_env` (AOSP) | dartjni | evet (Apache-2.0) | eklendi |
| `dartjni.c`, `dart_api_dl.c` | dartjni | `jni` paketinin BSD-3 `LICENSE`'ı kapsıyor | `NOTICES` |
| SQLite | sqlite3 | hayır (kamu malı); `sqlite3` paketinin MIT metni `NOTICES`'ta | `NOTICES` |

Java/Kotlin AAR ve JAR bağımlılıkları ayrıca tarandı (Gradle önbelleğindeki AAR/JAR ve içlerindeki `classes.jar`): hiçbirinde NOTICE dosyası yok; tek gömülü lisans dosyası `exifinterface` AAR'ındaki Apache-2.0 metnidir ve lisans ekranına o kopyalanmıştır. POM'larda Apache dışı lisanslı bileşen görülmedi.

## APK içeriği

İncelenen dosya: `flutter build apk --release -t lib/main_offline.dart` (2026-12-22 16:16, yerel kip, debug imzası, bütün ABI'ler; geliştirme içerik paketiyle). Bu bir **sürüm adayı değildir**; Parça 8'de adayın SHA-256 özetiyle yinelenir. 121 dosya:

| Bölüm | İçerik | Açıklaması |
|---|---|---|
| `lib/` (15) | yukarıdaki `.so` dosyaları | yukarıda |
| `classes.dex` | R8 ile küçültülmüş Java/Kotlin: uygulama (`MainActivity`, `AudioRouteChannel`), eklentiler, AndroidX, Kotlin | Gradle tablosu |
| `assets/flutter_assets/` | içerik paketi (`content.db`, `manifest.json`), `ilim_ui` yazı tipleri (OFL metinleriyle), iki zemin görseli, gömülü kod ve Android bileşeni lisans metinleri (`assets/licenses/`; aşağıdaki APK bu eklemeden önce derlendi), `MaterialIcons` alt kümesi, gölgelendiriciler, `NOTICES.Z`, varlık manifestleri | proje ve Flutter; belge dosyası (README, OKU-BENI) **yok**; ses dosyası henüz yok |
| `assets/dexopt/` | açılış profili | AndroidX profileinstaller |
| `res/`, `resources.arsc`, `AndroidManifest.xml` | ikon, açılış ekranı, yedek dışlama kuralı | proje |
| `META-INF/`, `kotlin/`, `DebugProbesKt.bin`, `kotlin-tooling-metadata.json` | kitaplık sürüm damgaları ve Kotlin üst verisi | AndroidX, Kotlin, coroutines |

Açıklanamayan bileşen görülmedi.

## Dikkat isteyen bileşenler

1. **Gömülü lisanslar (kapandı):** Signalsmith Stretch ve Linear (MIT), PFFFT/FFTPACK, SoLoud ve AOSP JNI başlığı bildirimleri uygulamanın lisans ekranına eklendi (`design/LISANSLAR.md`, "Yerel koda gömülü üçüncü taraf kod"; aşağıdaki denetim).
2. **`flutter_tts`:** okunacak metni cihazın TTS motoruna verir. Motor üçüncü taraf bir uygulamadır; çevrimdışı ses seçilir (ADR 0018) ama motorun ne yaptığı **doğrulanamadı**; uçak modunda cihaz testi B7.
3. **`libflutter.so`:** soket sembolleri içe aktarır (`dart:io`). `INTERNET` izni olmadığından ağ açılamaz.
4. **`sqlite3`:** yerel ikili derleme anında GitHub sürümünden indirilir (`releaseTag = sqlite3-3.9.3`, özetler `lib/src/hook/asset_hashes.dart`). Derleme makinesi ağı gerektirir; uygulama çalışırken ağ yoktur. SQLite kamu malıdır.
5. **`jni`:** `libdartjni.so` bütün ABI'ler için gelir; hedef ABI dışındakiler `build.gradle.kts` içinde çıkarılır (A7 Parça 5a).

6. **Android bileşenleri (kapandı):** AndroidX, Kotlin, relinker gibi Apache-2.0 bağımlılıklar Flutter `NOTICES` dosyasında yer almaz; adları ve Apache-2.0 tam metni lisans ekranına "Android bileşenleri" kaydıyla eklendi (bütün platformlarda görünür).

## Geliştirme, araç ve Dal 2 paketleri (uygulamaya girmez)

Kilitte durur, Dal 1 uygulamasının yayın grafiğinde yoktur; veri, tanımlayıcı ve lisans incelemesi yapılmadı. Dal 2 bağımlılıkları B7'de incelenir.

<!-- paketler:diger -->
| Paket | Sürüm | İşaret |
|---|---|---|
| serverpod_client | 4.2.0 | Dal 2 |
| serverpod_serialization | 4.2.0 | Dal 2 |
| web_socket | 1.0.1 | Dal 2 |
| web_socket_channel | 3.0.3 | Dal 2 |
| _fe_analyzer_shared | 111.0.0 | geliştirme/araç |
| analyzer | 14.7.0 | geliştirme/araç |
| build | 5.0.0 | geliştirme/araç |
| build_config | 1.4.0 | geliştirme/araç |
| build_daemon | 4.1.7 | geliştirme/araç |
| build_runner | 2.17.1 | geliştirme/araç |
| built_collection | 6.0.0 | geliştirme/araç |
| built_value | 8.13.1 | geliştirme/araç |
| charcode | 1.4.0 | geliştirme/araç |
| checked_yaml | 2.0.4 | geliştirme/araç |
| cli_config | 0.2.0 | geliştirme/araç |
| cli_util | 0.6.2 | geliştirme/araç |
| coverage | 1.16.2 | geliştirme/araç |
| dart_style | 3.1.14 | geliştirme/araç |
| drift_dev | 2.36.0 | geliştirme/araç |
| flutter_driver | 0.0.0 | geliştirme/araç |
| flutter_lints | 6.0.0 | geliştirme/araç |
| frontend_server_client | 4.2.0 | geliştirme/araç |
| fuchsia_remote_debug_protocol | 0.0.0 | geliştirme/araç |
| graphs | 2.3.2 | geliştirme/araç |
| http_multi_server | 3.2.3 | geliştirme/araç |
| integration_test | 0.0.0 | geliştirme/araç |
| io | 1.1.0 | geliştirme/araç |
| json_annotation | 4.12.0 | geliştirme/araç |
| lints | 6.1.0 | geliştirme/araç |
| mime | 2.1.0 | geliştirme/araç |
| node_preamble | 2.0.2 | geliştirme/araç |
| path_parsing | 1.1.0 | geliştirme/araç |
| petitparser | 7.3.0 | geliştirme/araç |
| pointycastle | 4.0.0 | geliştirme/araç |
| pool | 1.5.3 | geliştirme/araç |
| pubspec_parse | 1.7.0 | geliştirme/araç |
| recase | 4.1.0 | geliştirme/araç |
| shelf | 1.4.3 | geliştirme/araç |
| shelf_packages_handler | 3.0.3 | geliştirme/araç |
| shelf_static | 1.2.1 | geliştirme/araç |
| shelf_web_socket | 3.0.0 | geliştirme/araç |
| source_gen | 4.3.1 | geliştirme/araç |
| source_map_stack_trace | 2.1.2 | geliştirme/araç |
| source_maps | 0.10.14 | geliştirme/araç |
| sqlparser | 0.46.0 | geliştirme/araç |
| stream_transform | 2.1.2 | geliştirme/araç |
| sync_http | 0.3.2 | geliştirme/araç |
| test | 1.32.0 | geliştirme/araç |
| test_core | 0.6.20 | geliştirme/araç |
| unorm_dart | 0.3.4 | geliştirme/araç |
| vector_graphics_codec | 1.2.0 | geliştirme/araç |
| vector_graphics_compiler | 1.3.8 | geliştirme/araç |
| watcher | 1.2.1 | geliştirme/araç |
| webdriver | 3.2.0 | geliştirme/araç |
| webkit_inspection_protocol | 1.2.1 | geliştirme/araç |
| xml | 7.0.1 | geliştirme/araç |
| yaml_edit | 2.2.4 | geliştirme/araç |
<!-- paketler:bitir -->
