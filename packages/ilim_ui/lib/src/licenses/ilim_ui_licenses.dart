import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Gömülü yazı tipi ailesi ve OFL metninin paket yolu.
@immutable
class IlimUiFontLicense {
  /// Aile adı ve OFL dosyasının varlık klasörü.
  const IlimUiFontLicense(this.family, this.folder);

  /// Görünen aile adı.
  final String family;

  /// `assets/fonts/` altındaki klasör.
  final String folder;

  /// OFL metninin varlık anahtarı.
  String get assetKey => 'packages/ilim_ui/assets/fonts/$folder/OFL.txt';
}

/// Pakete gömülü yedi OFL yazı tipi ailesi (design/LISANSLAR.md ile eşleşir).
const ilimUiFontLicenses = <IlimUiFontLicense>[
  IlimUiFontLicense('Sora', 'Sora'),
  IlimUiFontLicense('Plus Jakarta Sans', 'PlusJakartaSans'),
  IlimUiFontLicense('Amiri', 'Amiri'),
  IlimUiFontLicense('Baloo 2', 'Baloo2'),
  IlimUiFontLicense('Nunito', 'Nunito'),
  IlimUiFontLicense('Instrument Serif', 'InstrumentSerif'),
  IlimUiFontLicense('Manrope', 'Manrope'),
];

/// Yerel kitaplıkların içine derlenen ve paketlerin kök `LICENSE` dosyasının
/// (dolayısıyla Flutter'ın `NOTICES` dosyasının) kapsamadığı üçüncü taraf kod.
@immutable
class IlimUiNativeLicense {
  /// Görünen ad, metin dosyası ve metnin alındığı paket dosyası.
  const IlimUiNativeLicense(this.name, this.file, this.package, this.source);

  /// Lisans ekranındaki ad.
  final String name;

  /// `assets/licenses/` altındaki dosya.
  final String file;

  /// Kodu getiren pub paketi.
  final String package;

  /// Metnin paket içindeki kaynağı; test birebir aynılığı denetler.
  final String source;

  /// Metnin varlık anahtarı.
  String get assetKey => 'packages/ilim_ui/assets/licenses/$file';
}

/// `libflutter_soloud_plugin.so` ve `libdartjni.so` içindeki gömülü kod
/// (denetim: docs/arastirma/a7-bagimlilik.md).
const ilimUiNativeLicenses = <IlimUiNativeLicense>[
  IlimUiNativeLicense(
    'Signalsmith Stretch',
    'signalsmith-stretch.txt',
    'flutter_soloud',
    'src/filters/signalsmith-stretch/LICENSE.txt',
  ),
  IlimUiNativeLicense(
    'Signalsmith Linear',
    'signalsmith-linear.txt',
    'flutter_soloud',
    'src/filters/signalsmith-linear/LICENSE.txt',
  ),
  IlimUiNativeLicense(
    'PFFFT / FFTPACK',
    'pffft.txt',
    'flutter_soloud',
    'src/pffft/pffft.c',
  ),
  IlimUiNativeLicense(
    'SoLoud',
    'soloud.txt',
    'flutter_soloud',
    'src/soloud/LICENSE',
  ),
  IlimUiNativeLicense(
    'Android JNI başlığı (jni)',
    'aosp-jni.txt',
    'jni',
    'src/third_party/global_jni_env.h',
  ),
];

/// Android paketine giren Apache-2.0 bileşenlerin ortak lisans kaydının adı.
const ilimUiAndroidLicensePackage = 'Android bileşenleri';

/// Kaydın bileşen listesinden önceki açıklaması.
const ilimUiAndroidLicenseIntro =
    'Android sürümüne aşağıdaki bileşenler girer; her biri Apache License '
    '2.0 ile lisanslıdır. Lisansın tam metni listenin altındadır.';

/// Apache-2.0 tam metni; androidx.exifinterface AAR'ındaki resmî kopya.
const ilimUiApacheLicenseAssetKey =
    'packages/ilim_ui/assets/licenses/apache-2.0.txt';

/// releaseRuntimeClasspath'ten pakete giren bileşenler (Flutter'ınkiler hariç;
/// onlar `NOTICES` içindedir). docs/arastirma/a7-bagimlilik.md tablosuyla
/// eşleşir.
const ilimUiAndroidComponents = <String>[
  'androidx.activity:activity 1.8.1',
  'androidx.annotation:annotation-experimental 1.4.0',
  'androidx.annotation:annotation-jvm 1.8.1',
  'androidx.arch.core:core-common 2.2.0',
  'androidx.arch.core:core-runtime 2.2.0',
  'androidx.collection:collection 1.1.0',
  'androidx.concurrent:concurrent-futures 1.1.0',
  'androidx.core:core 1.13.1',
  'androidx.core:core-ktx 1.13.1',
  'androidx.customview:customview 1.0.0',
  'androidx.exifinterface:exifinterface 1.4.1',
  'androidx.fragment:fragment 1.7.1',
  'androidx.interpolator:interpolator 1.0.0',
  'androidx.lifecycle:lifecycle-common 2.7.0',
  'androidx.lifecycle:lifecycle-common-java8 2.7.0',
  'androidx.lifecycle:lifecycle-livedata 2.7.0',
  'androidx.lifecycle:lifecycle-livedata-core 2.7.0',
  'androidx.lifecycle:lifecycle-livedata-core-ktx 2.7.0',
  'androidx.lifecycle:lifecycle-process 2.7.0',
  'androidx.lifecycle:lifecycle-runtime 2.7.0',
  'androidx.lifecycle:lifecycle-viewmodel 2.7.0',
  'androidx.lifecycle:lifecycle-viewmodel-savedstate 2.7.0',
  'androidx.loader:loader 1.0.0',
  'androidx.media:media 1.7.0',
  'androidx.profileinstaller:profileinstaller 1.3.1',
  'androidx.savedstate:savedstate 1.2.1',
  'androidx.startup:startup-runtime 1.1.1',
  'androidx.tracing:tracing 1.2.0',
  'androidx.versionedparcelable:versionedparcelable 1.1.1',
  'androidx.viewpager:viewpager 1.0.0',
  'androidx.window:window 1.2.0',
  'androidx.window:window-java 1.2.0',
  'androidx.window.extensions.core:core 1.0.0',
  'com.getkeepsafe.relinker:relinker 1.4.5',
  'com.google.guava:listenablefuture 1.0',
  'org.jetbrains:annotations 23.0.0',
  'org.jetbrains.kotlin:kotlin-stdlib 2.4.20',
  'org.jetbrains.kotlin:kotlin-stdlib-jdk7 1.8.20',
  'org.jetbrains.kotlin:kotlin-stdlib-jdk8 1.8.20',
  'org.jetbrains.kotlinx:kotlinx-coroutines-android 1.7.1',
  'org.jetbrains.kotlinx:kotlinx-coroutines-core-jvm 1.7.1',
  'org.jspecify:jspecify 1.0.0',
];

// Aşağıdaki (ve yukarıdaki Android kaydındaki) Türkçe metin neden ARB'de değil: `LicenseRegistry` bir
// `BuildContext` ya da `AppLocalizations` bilmez; lisans girdileri uygulama
// açılırken, yerel ayar belli olmadan ve bağlamsız (asenkron akış olarak)
// toplanır. Atıf metni ayrıca yasal bir metindir: çevirisi yapılan bir arayüz
// metni gibi değil, kaynağıyla birebir tutulur (design/LISANSLAR.md ile aynı
// söz). Lisans sayfasının başlığı ve düğmeleri Flutter'ın kendi yerelleştirmesindedir.

/// Avatar atıfları paketi adı.
const ilimUiAvatarLicensePackage = 'İlim Yolu avatarları';

/// Avatar çizimlerinin künyesi (design/LISANSLAR.md, "Görseller").
const ilimUiAvatarLicenseText =
    'Karakter avatarları, avatar parçaları, 6 amblem (kandil, lale, hilal, '
    'kitap, kubbe, hatem), desenler ve Nur zemini İlim Yolu projesine özgü '
    'çizimlerdir; tüm hakları saklıdır.';

bool _registered = false;

/// Yazı tiplerinin OFL metinlerini, yerel koda gömülü üçüncü taraf lisanslarını,
/// Android bileşenleri kaydını ve avatar atıflarını [LicenseRegistry]'ye ekler. Birden çok çağrı yalnızca bir kez kayıt yapar.
void registerIlimUiLicenses({AssetBundle? bundle}) {
  if (_registered) return;
  _registered = true;
  final source = bundle ?? rootBundle;
  LicenseRegistry.addLicense(() async* {
    for (final font in ilimUiFontLicenses) {
      final text = await source.loadString(font.assetKey);
      yield LicenseEntryWithLineBreaks(<String>[
        '${font.family} (yazı tipi)',
      ], text);
    }
    for (final license in ilimUiNativeLicenses) {
      final text = await source.loadString(license.assetKey);
      yield LicenseEntryWithLineBreaks(<String>[license.name], text);
    }
    final apache = await source.loadString(ilimUiApacheLicenseAssetKey);
    yield LicenseEntryWithLineBreaks(
      const <String>[ilimUiAndroidLicensePackage],
      '$ilimUiAndroidLicenseIntro\n\n'
      '${ilimUiAndroidComponents.join('\n')}\n\n'
      '$apache',
    );
    yield const LicenseEntryWithLineBreaks(<String>[
      ilimUiAvatarLicensePackage,
    ], ilimUiAvatarLicenseText);
  });
}

/// Yalnızca testler için: kaydı sıfırlar.
@visibleForTesting
void resetIlimUiLicensesForTest() => _registered = false;
