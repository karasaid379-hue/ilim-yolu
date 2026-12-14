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

// Aşağıdaki Türkçe metin neden ARB'de değil: `LicenseRegistry` bir
// `BuildContext` ya da `AppLocalizations` bilmez; lisans girdileri uygulama
// açılırken, yerel ayar belli olmadan ve bağlamsız (asenkron akış olarak)
// toplanır. Atıf metni ayrıca yasal bir metindir: çevirisi yapılan bir arayüz
// metni gibi değil, kaynağıyla birebir tutulur (design/LISANSLAR.md ile aynı
// söz). Lisans sayfasının başlığı ve düğmeleri Flutter'ın kendi yerelleştirmesindedir.

/// Avatar atıfları paketi adı.
const ilimUiAvatarLicensePackage = 'İlim Yolu avatarları (Avataaars)';

/// Avataaars atfı (design/LISANSLAR.md, "Görseller").
const ilimUiAvatarLicenseText =
    '10 karakter avatarı: Avataaars tasarımı, Pablo Stanley. '
    '"Free for personal and commercial use". '
    'DiceBear (@dicebear/collection 9.x) ile üretildi; başörtüsü ve kıyafet '
    'seçimleri bu projede ayarlandı.\n\n'
    '6 amblem (kandil, lale, hilal, kitap, kubbe, hatem), desenler ve Nur '
    'zemini İlim Yolu projesine özgüdür.';

bool _registered = false;

/// Yazı tiplerinin OFL metinlerini ve avatar atıflarını [LicenseRegistry]'ye
/// ekler. Birden çok çağrı yalnızca bir kez kayıt yapar.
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
    yield const LicenseEntryWithLineBreaks(<String>[
      ilimUiAvatarLicensePackage,
    ], ilimUiAvatarLicenseText);
  });
}

/// Yalnızca testler için: kaydı sıfırlar.
@visibleForTesting
void resetIlimUiLicensesForTest() => _registered = false;
