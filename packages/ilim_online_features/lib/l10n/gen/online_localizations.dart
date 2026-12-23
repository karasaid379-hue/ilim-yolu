import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'online_localizations_tr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of OnlineLocalizations
/// returned by `OnlineLocalizations.of(context)`.
///
/// Applications need to include `OnlineLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/online_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: OnlineLocalizations.localizationsDelegates,
///   supportedLocales: OnlineLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the OnlineLocalizations.supportedLocales
/// property.
abstract class OnlineLocalizations {
  OnlineLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static OnlineLocalizations of(BuildContext context) {
    return Localizations.of<OnlineLocalizations>(context, OnlineLocalizations)!;
  }

  static const LocalizationsDelegate<OnlineLocalizations> delegate =
      _OnlineLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('tr')];

  /// Profil ekranındaki bölümün başlığı (yalnız 18 yaş ve üstü profillerde görünür).
  ///
  /// In tr, this message translates to:
  /// **'Çevrimiçi anlama'**
  String get onlineAssistTitle;

  /// Bölüm kapalıyken açıklama.
  ///
  /// In tr, this message translates to:
  /// **'Kapalı. Akıllı Rehber komutlarını yalnız bu cihazda anlar.'**
  String get onlineAssistOffNote;

  /// Bölüm açıkken açıklama. Mutlak güvence vermez (ADR 0023 §3); son cümle onaylı bilgilendirme metninin aynısıdır.
  ///
  /// In tr, this message translates to:
  /// **'Açık. Yazdığın komutlar, otomatik güvenlik kontrollerinden sonra yapay zekâ sağlayıcısına gönderilebilir. Kişisel veya hassas bilgilerini yazma.'**
  String get onlineAssistOnNote;

  /// Profilin ayarı henüz okunmadıyken (açık ya da kapalı denmez).
  ///
  /// In tr, this message translates to:
  /// **'Ayar okunuyor…'**
  String get onlineAssistLoadingNote;

  /// Açma dokunuşundan sonra sunucu politikası beklenirken; ekran okuyucuya duyurulur.
  ///
  /// In tr, this message translates to:
  /// **'Sunucu bilgisi alınıyor…'**
  String get onlineAssistCheckingNote;

  /// Sunucu politikası alınamadığında ya da kapalı olduğunda açma denemesinden sonra.
  ///
  /// In tr, this message translates to:
  /// **'Çevrimiçi anlama şu anda açılamıyor. Akıllı Rehber bu cihazda çalışmaya devam eder.'**
  String get onlineAssistUnavailable;

  /// Onay diyaloğunun başlığı.
  ///
  /// In tr, this message translates to:
  /// **'Çevrimiçi anlama açılsın mı?'**
  String get onlineAssistDialogTitle;

  /// Onaylı bilgilendirme metni (ADR 0023 §3). Değiştirmek bilgilendirme sürümünü artırmayı gerektirir.
  ///
  /// In tr, this message translates to:
  /// **'Yazdığın metin, otomatik güvenlik kontrollerinden sonra yapay zekâ sağlayıcısına gönderilebilir. Kişisel veya hassas bilgilerini yazma.'**
  String get onlineAssistDisclosure;

  /// Kendi sunucumuzdaki açık model için bilgilendirme metni (ADR 0025, bilgilendirme sürüm 2). Mutlak güvence vermez (ADR 0023 §3). Değiştirmek bilgilendirme sürümünü artırmayı gerektirir.
  ///
  /// In tr, this message translates to:
  /// **'Yazdığın metin, otomatik güvenlik kontrollerinden sonra İlim Yolu\'nun kiraladığı bir sunucuda çalışan yapay zekâ modeline gönderilebilir; bir yapay zekâ şirketine gönderilmez. Kişisel veya hassas bilgilerini yazma.'**
  String get onlineAssistDisclosureSelfHosted;

  /// Sağlayıcının sunucudan gelen görünen adı.
  ///
  /// In tr, this message translates to:
  /// **'Yapay zekâ sağlayıcısı: {provider}.'**
  String onlineAssistProvider(String provider);

  /// Sağlayıcının güvenlik amaçlı olası incelemesi (ADR 0022 §4.3, ADR 0023 §3). Sağlayıcı adı sunucudan gelir; sağlayıcı değişirse bilgilendirme sürümü artar (ADR 0023 §2).
  ///
  /// In tr, this message translates to:
  /// **'{provider}, kötüye kullanımı önlemek için gönderilen metni bir süre saklayabilir; sağlayıcının yetkili çalışanları bu metni inceleyebilir.'**
  String onlineAssistGoogleReview(String provider);

  /// Kapatmanın her zaman mümkün olduğu.
  ///
  /// In tr, this message translates to:
  /// **'Bu ayarı istediğin zaman Profil ekranından tek dokunuşla kapatabilirsin.'**
  String get onlineAssistTurnOffAnytime;

  /// Onay diyaloğunda açma düğmesi.
  ///
  /// In tr, this message translates to:
  /// **'Onaylıyorum, aç'**
  String get onlineAssistAccept;

  /// Onay diyaloğunda vazgeçme düğmesi.
  ///
  /// In tr, this message translates to:
  /// **'Vazgeç'**
  String get onlineAssistCancel;

  /// Yalnız debug yapısında görünen bağlantı.
  ///
  /// In tr, this message translates to:
  /// **'Geliştirici önizlemesi'**
  String get onlineAssistDevPreviewLink;

  /// Yalnız debug yapısındaki önizleme sayfasının başlığı.
  ///
  /// In tr, this message translates to:
  /// **'Geliştirici önizlemesi'**
  String get devPreviewTitle;

  /// Önizlemede iz yokken.
  ///
  /// In tr, this message translates to:
  /// **'Henüz çözümleme yok. Akıllı Rehber\'e bir komut yaz, sonra bu sayfaya dön.'**
  String get devPreviewEmpty;

  /// İz alanı: akışın bittiği yer.
  ///
  /// In tr, this message translates to:
  /// **'Akış sonucu'**
  String get devPreviewOutcome;

  /// İz alanı: temizleyiciden geçen metin.
  ///
  /// In tr, this message translates to:
  /// **'Temiz metin'**
  String get devPreviewCleanText;

  /// İz alanı: sunucunun döndürdüğü niyet.
  ///
  /// In tr, this message translates to:
  /// **'Model niyeti (JSON)'**
  String get devPreviewModelIntent;

  /// İz alanı: istemci doğrulaması.
  ///
  /// In tr, this message translates to:
  /// **'Doğrulama'**
  String get devPreviewValidation;

  /// İz alanı: alan başına kaynak.
  ///
  /// In tr, this message translates to:
  /// **'Alan kaynakları'**
  String get devPreviewSources;

  /// İz alanı: birleşik sonuç.
  ///
  /// In tr, this message translates to:
  /// **'Karta giden niyet (JSON)'**
  String get devPreviewResult;

  /// Birleştirmede model sonucu kullanıldıysa.
  ///
  /// In tr, this message translates to:
  /// **'Model sonucu kullanıldı'**
  String get devPreviewModelUsed;

  /// Birleştirmede model sonucu kullanılmadıysa.
  ///
  /// In tr, this message translates to:
  /// **'Model sonucu kullanılmadı'**
  String get devPreviewModelNotUsed;

  /// Alan kaynağı: kural tabanlı ayrıştırıcı.
  ///
  /// In tr, this message translates to:
  /// **'kural'**
  String get devPreviewSourceRules;

  /// Alan kaynağı: yapay zekâ.
  ///
  /// In tr, this message translates to:
  /// **'model'**
  String get devPreviewSourceModel;

  /// Alan kaynağı: değer yok.
  ///
  /// In tr, this message translates to:
  /// **'boş'**
  String get devPreviewSourceUnset;

  /// Değer yok.
  ///
  /// In tr, this message translates to:
  /// **'—'**
  String get devPreviewNone;

  /// Önizlemeden dönüş düğmesi.
  ///
  /// In tr, this message translates to:
  /// **'Geri'**
  String get devPreviewBack;

  /// Avatar seçicisindeki sekme adı (yalnız 18+).
  ///
  /// In tr, this message translates to:
  /// **'Yapay zekâ'**
  String get avatarAiTabLabel;

  /// Yeni profil ekranında (18+) yapay zekâ sekmesi yerine gösterilen açıklama.
  ///
  /// In tr, this message translates to:
  /// **'Yapay zekâ önerisi, profili kaydettikten sonra profil düzenleme ekranında açılır.'**
  String get avatarAiCreateNote;

  /// Profil düzenlemede yapay zekâ avatarı sekmesi (yalnız 18+). Cihazdaki onay kaydı okunurken.
  ///
  /// In tr, this message translates to:
  /// **'Ayar okunuyor…'**
  String get avatarAiLoading;

  /// Profil düzenlemede yapay zekâ avatarı sekmesi (yalnız 18+). Onay yokken açıklama.
  ///
  /// In tr, this message translates to:
  /// **'Yapay zekâ önerisi kapalı. Açarsan yazdığın kısa tanıtıma göre avatar önerileri alabilirsin.'**
  String get avatarAiOffNote;

  /// Profil düzenlemede yapay zekâ avatarı sekmesi (yalnız 18+). Bilgilendirmeyi açan düğme.
  ///
  /// In tr, this message translates to:
  /// **'Yapay zekâ önerisini aç'**
  String get avatarAiEnableButton;

  /// Açma dokunuşundan sonra beklerken; ekran okuyucuya duyurulur.
  ///
  /// In tr, this message translates to:
  /// **'Sunucu bilgisi alınıyor…'**
  String get avatarAiChecking;

  /// Açma denemesi tamamlanamayınca.
  ///
  /// In tr, this message translates to:
  /// **'Yapay zekâ önerisi şu anda açılamıyor. “Elle oluştur” sekmesi bu cihazda çalışır.'**
  String get avatarAiUnavailable;

  /// Sunucu özelliği kapattığında.
  ///
  /// In tr, this message translates to:
  /// **'Yapay zekâ önerisi şu anda kapalı. “Elle oluştur” sekmesini kullanabilirsin.'**
  String get avatarAiClosed;

  /// Onay eskidiğinde.
  ///
  /// In tr, this message translates to:
  /// **'Bilgilendirme güncellendi. Yapay zekâ önerisini yeniden açman gerekiyor.'**
  String get avatarAiOutdated;

  /// Profil düzenlemede yapay zekâ avatarı sekmesi (yalnız 18+). Karakter/amblem seçiminin başlığı.
  ///
  /// In tr, this message translates to:
  /// **'Ne önerilsin?'**
  String get avatarAiKindLabel;

  /// Profil düzenlemede yapay zekâ avatarı sekmesi (yalnız 18+). Öneri türü.
  ///
  /// In tr, this message translates to:
  /// **'Karakter'**
  String get avatarAiKindCharacter;

  /// Profil düzenlemede yapay zekâ avatarı sekmesi (yalnız 18+). Öneri türü.
  ///
  /// In tr, this message translates to:
  /// **'Amblem'**
  String get avatarAiKindEmblem;

  /// Profil düzenlemede yapay zekâ avatarı sekmesi (yalnız 18+). Kişi türü seçimi (cihazda kalır).
  ///
  /// In tr, this message translates to:
  /// **'Avatarın kim olsun?'**
  String get avatarAiFigureTitle;

  /// Profil düzenlemede yapay zekâ avatarı sekmesi (yalnız 18+). Kişi türü.
  ///
  /// In tr, this message translates to:
  /// **'Kız çocuk'**
  String get avatarAiFigureGirl;

  /// Profil düzenlemede yapay zekâ avatarı sekmesi (yalnız 18+). Kişi türü.
  ///
  /// In tr, this message translates to:
  /// **'Erkek çocuk'**
  String get avatarAiFigureBoy;

  /// Profil düzenlemede yapay zekâ avatarı sekmesi (yalnız 18+). Kişi türü.
  ///
  /// In tr, this message translates to:
  /// **'Kadın'**
  String get avatarAiFigureWoman;

  /// Profil düzenlemede yapay zekâ avatarı sekmesi (yalnız 18+). Kişi türü.
  ///
  /// In tr, this message translates to:
  /// **'Erkek'**
  String get avatarAiFigureMan;

  /// Profil düzenlemede yapay zekâ avatarı sekmesi (yalnız 18+). Kişi türünün altındaki not (plan §4.1).
  ///
  /// In tr, this message translates to:
  /// **'Ten, saç, başlık ve sakalı “Elle oluştur” sekmesinden değiştirebilirsin.'**
  String get avatarAiDeviceNote;

  /// Profil düzenlemede yapay zekâ avatarı sekmesi (yalnız 18+). Metin alanının üstündeki yönlendirme.
  ///
  /// In tr, this message translates to:
  /// **'Ne iş yaptığını ve neyle uğraşmayı sevdiğini anlat.'**
  String get avatarAiFieldNote;

  /// Profil düzenlemede yapay zekâ avatarı sekmesi (yalnız 18+). Alanın altındaki bilgi kutusu; zorunlu uyarı.
  ///
  /// In tr, this message translates to:
  /// **'Adını, yaşını, okul ya da işyeri adını, adresini, sağlık bilgini, ailenin ya da arkadaşlarının adlarını yazma.'**
  String get avatarAiPrivacyNever;

  /// Profil düzenlemede yapay zekâ avatarı sekmesi (yalnız 18+). Metin alanının etiketi.
  ///
  /// In tr, this message translates to:
  /// **'Kendini kısaca anlat'**
  String get avatarAiFieldLabel;

  /// Profil düzenlemede yapay zekâ avatarı sekmesi (yalnız 18+). Boş alandaki ipucu (plan §4.1).
  ///
  /// In tr, this message translates to:
  /// **'Örnek: Öğretmenim, kitap okumayı ve bahçeyle uğraşmayı severim.'**
  String get avatarAiFieldHint;

  /// Profil düzenlemede yapay zekâ avatarı sekmesi (yalnız 18+). Karakter sayacı.
  ///
  /// In tr, this message translates to:
  /// **'{count}/{max}'**
  String avatarAiCounter(int count, int max);

  /// Profil düzenlemede yapay zekâ avatarı sekmesi (yalnız 18+). Sayacın ekran okuyucu karşılığı.
  ///
  /// In tr, this message translates to:
  /// **'{count} karakter yazıldı, en fazla {max}'**
  String avatarAiCounterLabel(int count, int max);

  /// Profil düzenlemede yapay zekâ avatarı sekmesi (yalnız 18+). Yazmaya yardım eden örnek düğmesi.
  ///
  /// In tr, this message translates to:
  /// **'Ne iş yaparsın?'**
  String get avatarAiExampleJob;

  /// Profil düzenlemede yapay zekâ avatarı sekmesi (yalnız 18+). Yazmaya yardım eden örnek düğmesi.
  ///
  /// In tr, this message translates to:
  /// **'Boş vaktinde ne yaparsın?'**
  String get avatarAiExampleFreeTime;

  /// Profil düzenlemede yapay zekâ avatarı sekmesi (yalnız 18+). Yazmaya yardım eden örnek düğmesi.
  ///
  /// In tr, this message translates to:
  /// **'Hangi renkleri seversin?'**
  String get avatarAiExampleColors;

  /// Profil düzenlemede yapay zekâ avatarı sekmesi (yalnız 18+). Örnek düğmelerinin başlığı.
  ///
  /// In tr, this message translates to:
  /// **'Yazmaya başla'**
  String get avatarAiStartTitle;

  /// Profil düzenlemede yapay zekâ avatarı sekmesi (yalnız 18+). Örnek düğmesinin alana eklediği başlangıç.
  ///
  /// In tr, this message translates to:
  /// **'İşim '**
  String get avatarAiStarterJob;

  /// Profil düzenlemede yapay zekâ avatarı sekmesi (yalnız 18+). Örnek düğmesinin alana eklediği başlangıç.
  ///
  /// In tr, this message translates to:
  /// **'Boş vaktimde '**
  String get avatarAiStarterFreeTime;

  /// Profil düzenlemede yapay zekâ avatarı sekmesi (yalnız 18+). Örnek düğmesinin alana eklediği başlangıç.
  ///
  /// In tr, this message translates to:
  /// **'Sevdiğim renkler '**
  String get avatarAiStarterColors;

  /// Profil düzenlemede yapay zekâ avatarı sekmesi (yalnız 18+). Yerel tercih seçicilerini açar.
  ///
  /// In tr, this message translates to:
  /// **'Tercih ekle (isteğe bağlı)'**
  String get avatarAiPrefsShow;

  /// Profil düzenlemede yapay zekâ avatarı sekmesi (yalnız 18+). Yerel tercih seçicilerini kapatır.
  ///
  /// In tr, this message translates to:
  /// **'Tercihleri gizle'**
  String get avatarAiPrefsHide;

  /// Profil düzenlemede yapay zekâ avatarı sekmesi (yalnız 18+). Tercihlerin nerede kullanıldığı.
  ///
  /// In tr, this message translates to:
  /// **'Tercihler gönderilmez; cihazda hazırlanan önerilerde kullanılır.'**
  String get avatarAiPrefsNote;

  /// Profil düzenlemede yapay zekâ avatarı sekmesi (yalnız 18+). Tercih başlığı.
  ///
  /// In tr, this message translates to:
  /// **'Uğraşlar'**
  String get avatarAiHobbiesTitle;

  /// Profil düzenlemede yapay zekâ avatarı sekmesi (yalnız 18+). Tercih başlığı.
  ///
  /// In tr, this message translates to:
  /// **'Renkler'**
  String get avatarAiColorsTitle;

  /// Profil düzenlemede yapay zekâ avatarı sekmesi (yalnız 18+). Tercih başlığı.
  ///
  /// In tr, this message translates to:
  /// **'Tarz'**
  String get avatarAiStyleTitle;

  /// Profil düzenlemede yapay zekâ avatarı sekmesi (yalnız 18+). Uğraş tercihi.
  ///
  /// In tr, this message translates to:
  /// **'Kitap'**
  String get avatarAiHobbyBooks;

  /// Profil düzenlemede yapay zekâ avatarı sekmesi (yalnız 18+). Uğraş tercihi.
  ///
  /// In tr, this message translates to:
  /// **'Bahçe'**
  String get avatarAiHobbyGarden;

  /// Profil düzenlemede yapay zekâ avatarı sekmesi (yalnız 18+). Uğraş tercihi.
  ///
  /// In tr, this message translates to:
  /// **'Spor'**
  String get avatarAiHobbySports;

  /// Profil düzenlemede yapay zekâ avatarı sekmesi (yalnız 18+). Uğraş tercihi.
  ///
  /// In tr, this message translates to:
  /// **'Müzik'**
  String get avatarAiHobbyMusic;

  /// Profil düzenlemede yapay zekâ avatarı sekmesi (yalnız 18+). Uğraş tercihi.
  ///
  /// In tr, this message translates to:
  /// **'Teknoloji'**
  String get avatarAiHobbyTechnology;

  /// Profil düzenlemede yapay zekâ avatarı sekmesi (yalnız 18+). Uğraş tercihi.
  ///
  /// In tr, this message translates to:
  /// **'Sanat'**
  String get avatarAiHobbyArt;

  /// Profil düzenlemede yapay zekâ avatarı sekmesi (yalnız 18+). Uğraş tercihi.
  ///
  /// In tr, this message translates to:
  /// **'Mutfak'**
  String get avatarAiHobbyCooking;

  /// Profil düzenlemede yapay zekâ avatarı sekmesi (yalnız 18+). Uğraş tercihi.
  ///
  /// In tr, this message translates to:
  /// **'Zanaat'**
  String get avatarAiHobbyCraft;

  /// Profil düzenlemede yapay zekâ avatarı sekmesi (yalnız 18+). Uğraş tercihi.
  ///
  /// In tr, this message translates to:
  /// **'Doğa'**
  String get avatarAiHobbyNature;

  /// Profil düzenlemede yapay zekâ avatarı sekmesi (yalnız 18+). Uğraş tercihi.
  ///
  /// In tr, this message translates to:
  /// **'Hayvanlar'**
  String get avatarAiHobbyAnimals;

  /// Profil düzenlemede yapay zekâ avatarı sekmesi (yalnız 18+). Renk tercihi.
  ///
  /// In tr, this message translates to:
  /// **'Turkuaz'**
  String get avatarAiColorTurquoise;

  /// Profil düzenlemede yapay zekâ avatarı sekmesi (yalnız 18+). Renk tercihi.
  ///
  /// In tr, this message translates to:
  /// **'Lacivert'**
  String get avatarAiColorNavy;

  /// Profil düzenlemede yapay zekâ avatarı sekmesi (yalnız 18+). Renk tercihi.
  ///
  /// In tr, this message translates to:
  /// **'Yeşil'**
  String get avatarAiColorGreen;

  /// Profil düzenlemede yapay zekâ avatarı sekmesi (yalnız 18+). Renk tercihi.
  ///
  /// In tr, this message translates to:
  /// **'Bordo'**
  String get avatarAiColorBurgundy;

  /// Profil düzenlemede yapay zekâ avatarı sekmesi (yalnız 18+). Renk tercihi.
  ///
  /// In tr, this message translates to:
  /// **'Mor'**
  String get avatarAiColorPurple;

  /// Profil düzenlemede yapay zekâ avatarı sekmesi (yalnız 18+). Renk tercihi.
  ///
  /// In tr, this message translates to:
  /// **'Turuncu'**
  String get avatarAiColorOrange;

  /// Profil düzenlemede yapay zekâ avatarı sekmesi (yalnız 18+). Renk tercihi.
  ///
  /// In tr, this message translates to:
  /// **'Sarı'**
  String get avatarAiColorYellow;

  /// Profil düzenlemede yapay zekâ avatarı sekmesi (yalnız 18+). Renk tercihi.
  ///
  /// In tr, this message translates to:
  /// **'Gri'**
  String get avatarAiColorGray;

  /// Profil düzenlemede yapay zekâ avatarı sekmesi (yalnız 18+). Tarz tercihi.
  ///
  /// In tr, this message translates to:
  /// **'Günlük'**
  String get avatarAiStyleCasual;

  /// Profil düzenlemede yapay zekâ avatarı sekmesi (yalnız 18+). Tarz tercihi.
  ///
  /// In tr, this message translates to:
  /// **'Şık'**
  String get avatarAiStyleFormal;

  /// Profil düzenlemede yapay zekâ avatarı sekmesi (yalnız 18+). Tarz tercihi.
  ///
  /// In tr, this message translates to:
  /// **'Sportif'**
  String get avatarAiStyleSporty;

  /// Profil düzenlemede yapay zekâ avatarı sekmesi (yalnız 18+). Tarz tercihi.
  ///
  /// In tr, this message translates to:
  /// **'Rahat'**
  String get avatarAiStyleCozy;

  /// Profil düzenlemede yapay zekâ avatarı sekmesi (yalnız 18+). Tarz tercihi.
  ///
  /// In tr, this message translates to:
  /// **'İş ve atölye'**
  String get avatarAiStyleWorkwear;

  /// Profil düzenlemede yapay zekâ avatarı sekmesi (yalnız 18+). Öneri isteyen düğme.
  ///
  /// In tr, this message translates to:
  /// **'3 avatar öner'**
  String get avatarAiSuggest;

  /// Profil düzenlemede yapay zekâ avatarı sekmesi (yalnız 18+). Öneri beklenirken; ekran okuyucuya duyurulur.
  ///
  /// In tr, this message translates to:
  /// **'Öneriler hazırlanıyor…'**
  String get avatarAiWorking;

  /// Profil düzenlemede yapay zekâ avatarı sekmesi (yalnız 18+). Sonuç listesinin başlığı.
  ///
  /// In tr, this message translates to:
  /// **'Öneriler'**
  String get avatarAiResultsTitle;

  /// Önerinin kaynağı.
  ///
  /// In tr, this message translates to:
  /// **'Yapay zekâ'**
  String get avatarAiSourceAi;

  /// Önerinin kaynağı: cihazdaki kurallar.
  ///
  /// In tr, this message translates to:
  /// **'Seçimine göre'**
  String get avatarAiSourceRules;

  /// Önerinin kaynağı: cihazdaki nötr öneri.
  ///
  /// In tr, this message translates to:
  /// **'Hazır öneri'**
  String get avatarAiSourceDefault;

  /// Öneri avatarının ekran okuyucu adı.
  ///
  /// In tr, this message translates to:
  /// **'Öneri {number}'**
  String avatarAiSuggestionLabel(int number);

  /// Profil düzenlemede yapay zekâ avatarı sekmesi (yalnız 18+). Öneriyi forma yazan düğme.
  ///
  /// In tr, this message translates to:
  /// **'Seç'**
  String get avatarAiApply;

  /// Uygula düğmesinin ekran okuyucu adı.
  ///
  /// In tr, this message translates to:
  /// **'Öneri {number}: seç'**
  String avatarAiApplyLabel(int number);

  /// Profil düzenlemede yapay zekâ avatarı sekmesi (yalnız 18+). Formda seçili öneri.
  ///
  /// In tr, this message translates to:
  /// **'Seçildi'**
  String get avatarAiApplied;

  /// Profil düzenlemede yapay zekâ avatarı sekmesi (yalnız 18+). Kaydın yalnız Kaydet ile olduğu.
  ///
  /// In tr, this message translates to:
  /// **'Seçtiğin avatar, Kaydet’e dokununca kaydedilir.'**
  String get avatarAiSaveNote;

  /// Profil düzenlemede yapay zekâ avatarı sekmesi (yalnız 18+). 3’ten az öneri olduğunda (plan §5.4).
  ///
  /// In tr, this message translates to:
  /// **'Yeterince farklı öneri bulunamadı. Daha fazlası için “Elle oluştur” sekmesini kullanabilirsin.'**
  String get avatarAiPartial;

  /// Profil düzenlemede yapay zekâ avatarı sekmesi (yalnız 18+). Metinden hassas sözcük çıkarıldığında.
  ///
  /// In tr, this message translates to:
  /// **'Bazı sözcükler yapay zekâya gönderilmedi; görünüşle ilgili olanlar bu cihazda uygulandı.'**
  String get avatarAiKeptOnDevice;

  /// Profil düzenlemede yapay zekâ avatarı sekmesi (yalnız 18+). Kişisel bilgi uyarısı; eşleşen parça gösterilmez.
  ///
  /// In tr, this message translates to:
  /// **'Metinde kişisel bilgi olabilir. O kısmı çıkarıp yeniden dene. Metin yapay zekâya gönderilmedi.'**
  String get avatarAiPiiWarning;

  /// Profil düzenlemede yapay zekâ avatarı sekmesi (yalnız 18+). Cihazda bulunan kişisel bilgi sınıfları (virgülle).
  ///
  /// In tr, this message translates to:
  /// **'Olası bilgi türü: {categories}.'**
  String avatarAiPiiCategories(String categories);

  /// Profil düzenlemede yapay zekâ avatarı sekmesi (yalnız 18+). Kişisel bilgi sınıfının adı (cümle içinde).
  ///
  /// In tr, this message translates to:
  /// **'telefon numarası'**
  String get avatarAiPiiPhone;

  /// Profil düzenlemede yapay zekâ avatarı sekmesi (yalnız 18+). Kişisel bilgi sınıfının adı (cümle içinde).
  ///
  /// In tr, this message translates to:
  /// **'e-posta adresi'**
  String get avatarAiPiiEmail;

  /// Profil düzenlemede yapay zekâ avatarı sekmesi (yalnız 18+). Kişisel bilgi sınıfının adı (cümle içinde).
  ///
  /// In tr, this message translates to:
  /// **'bağlantı'**
  String get avatarAiPiiUrl;

  /// Profil düzenlemede yapay zekâ avatarı sekmesi (yalnız 18+). Kişisel bilgi sınıfının adı (cümle içinde).
  ///
  /// In tr, this message translates to:
  /// **'kullanıcı adı'**
  String get avatarAiPiiHandle;

  /// Profil düzenlemede yapay zekâ avatarı sekmesi (yalnız 18+). Kişisel bilgi sınıfının adı (cümle içinde).
  ///
  /// In tr, this message translates to:
  /// **'doğum tarihi'**
  String get avatarAiPiiBirthDate;

  /// Profil düzenlemede yapay zekâ avatarı sekmesi (yalnız 18+). Kişisel bilgi sınıfının adı (cümle içinde).
  ///
  /// In tr, this message translates to:
  /// **'yaş'**
  String get avatarAiPiiAge;

  /// Profil düzenlemede yapay zekâ avatarı sekmesi (yalnız 18+). Kişisel bilgi sınıfının adı (cümle içinde).
  ///
  /// In tr, this message translates to:
  /// **'adres'**
  String get avatarAiPiiAddress;

  /// Profil düzenlemede yapay zekâ avatarı sekmesi (yalnız 18+). Kişisel bilgi sınıfının adı (cümle içinde).
  ///
  /// In tr, this message translates to:
  /// **'konum'**
  String get avatarAiPiiLocation;

  /// Profil düzenlemede yapay zekâ avatarı sekmesi (yalnız 18+). Kişisel bilgi sınıfının adı (cümle içinde).
  ///
  /// In tr, this message translates to:
  /// **'kişi adı'**
  String get avatarAiPiiPersonName;

  /// Profil düzenlemede yapay zekâ avatarı sekmesi (yalnız 18+). Kişisel bilgi sınıfının adı (cümle içinde).
  ///
  /// In tr, this message translates to:
  /// **'yakın adı'**
  String get avatarAiPiiRelationName;

  /// Profil düzenlemede yapay zekâ avatarı sekmesi (yalnız 18+). Kişisel bilgi sınıfının adı (cümle içinde).
  ///
  /// In tr, this message translates to:
  /// **'kurum adı'**
  String get avatarAiPiiInstitutionName;

  /// Profil düzenlemede yapay zekâ avatarı sekmesi (yalnız 18+). Kişisel bilgi sınıfının adı (cümle içinde).
  ///
  /// In tr, this message translates to:
  /// **'sağlık bilgisi'**
  String get avatarAiPiiHealth;

  /// Profil düzenlemede yapay zekâ avatarı sekmesi (yalnız 18+). Kişisel bilgi sınıfının adı (cümle içinde).
  ///
  /// In tr, this message translates to:
  /// **'özel hayat bilgisi'**
  String get avatarAiPiiPrivateLife;

  /// Profil düzenlemede yapay zekâ avatarı sekmesi (yalnız 18+). Hassas bilgi uyarısı; eşleşen parça gösterilmez.
  ///
  /// In tr, this message translates to:
  /// **'Metinde din, köken ya da görünüşle ilgili hassas bir ifade kaldı. O kısmı çıkarıp yeniden dene. Metin yapay zekâya gönderilmedi.'**
  String get avatarAiSensitiveWarning;

  /// Profil düzenlemede yapay zekâ avatarı sekmesi (yalnız 18+). Uzun metin uyarısı.
  ///
  /// In tr, this message translates to:
  /// **'Metin en fazla {max} karakter olabilir.'**
  String avatarAiTooLong(int max);

  /// Profil düzenlemede yapay zekâ avatarı sekmesi (yalnız 18+). Kişi türü seçilmeden öneri istenince.
  ///
  /// In tr, this message translates to:
  /// **'Önce avatarın kim olacağını seç.'**
  String get avatarAiFigureRequired;

  /// Profil düzenlemede yapay zekâ avatarı sekmesi (yalnız 18+). Yapay zekânın kullanılmama nedeni.
  ///
  /// In tr, this message translates to:
  /// **'Metinde küçük yaşta olduğunu düşündüren bir ifade var; metin yapay zekâya gönderilmedi.'**
  String get avatarAiReasonChildSignal;

  /// Profil düzenlemede yapay zekâ avatarı sekmesi (yalnız 18+). Yapay zekânın kullanılmama nedeni.
  ///
  /// In tr, this message translates to:
  /// **'Yapay zekâya gönderilecek bir şey kalmadı.'**
  String get avatarAiReasonNothingToSend;

  /// Profil düzenlemede yapay zekâ avatarı sekmesi (yalnız 18+). Yapay zekânın kullanılmama nedeni.
  ///
  /// In tr, this message translates to:
  /// **'Bu metinle yapay zekâ önerisi üretilemedi.'**
  String get avatarAiReasonInappropriate;

  /// Profil düzenlemede yapay zekâ avatarı sekmesi (yalnız 18+). Yapay zekânın kullanılmama nedeni.
  ///
  /// In tr, this message translates to:
  /// **'Metin avatarla ilgili görünmüyor. İşini ya da uğraşlarını anlatabilirsin.'**
  String get avatarAiReasonOffTopic;

  /// Profil düzenlemede yapay zekâ avatarı sekmesi (yalnız 18+). Yapay zekânın kullanılmama nedeni.
  ///
  /// In tr, this message translates to:
  /// **'Yapay zekâ önerisi şu anda alınamadı.'**
  String get avatarAiReasonUnavailable;

  /// Profil düzenlemede yapay zekâ avatarı sekmesi (yalnız 18+). Yapay zekânın kullanılmama nedeni.
  ///
  /// In tr, this message translates to:
  /// **'Yapay zekâ zamanında yanıt vermedi.'**
  String get avatarAiReasonTimeout;

  /// Profil düzenlemede yapay zekâ avatarı sekmesi (yalnız 18+). Hız ya da günlük sınır.
  ///
  /// In tr, this message translates to:
  /// **'Yapay zekâ önerisi için sınıra ulaşıldı. Daha sonra yeniden dene.'**
  String get avatarAiReasonLimit;

  /// Profil düzenlemede yapay zekâ avatarı sekmesi (yalnız 18+). Yedek önerilerin kaynağı.
  ///
  /// In tr, this message translates to:
  /// **'Aşağıdaki öneriler bu cihazda hazırlandı.'**
  String get avatarAiLocalFallback;

  /// Yapay zekâ avatarı bilgilendirme diyaloğu (plan §3.3). Başlık.
  ///
  /// In tr, this message translates to:
  /// **'Yapay zekâ önerisi açılsın mı?'**
  String get avatarAiDialogTitle;

  /// Yapay zekâ avatarı bilgilendirme diyaloğu (plan §3.3). Hizmet satırının etiketi.
  ///
  /// In tr, this message translates to:
  /// **'Hizmet'**
  String get avatarAiDialogServiceLabel;

  /// Yapay zekâ avatarı bilgilendirme diyaloğu (plan §3.3). Hizmet satırının değeri.
  ///
  /// In tr, this message translates to:
  /// **'İlim Yolu'**
  String get avatarAiDialogServiceValue;

  /// Yapay zekâ avatarı bilgilendirme diyaloğu (plan §3.3). Sağlayıcı satırının etiketi; değer sunucudan gelen görünen addır.
  ///
  /// In tr, this message translates to:
  /// **'Yapay zekâ sağlayıcısı'**
  String get avatarAiDialogProviderLabel;

  /// Yapay zekâ avatarı bilgilendirme diyaloğu (plan §3.3). Onaylı işlem metni; değiştirmek bilgilendirme sürümünü artırmayı gerektirir.
  ///
  /// In tr, this message translates to:
  /// **'Yazdığın metin, otomatik güvenlik kontrollerinden sonra yapay zekâ sağlayıcısına gönderilebilir. Kişisel veya hassas bilgilerini yazma.'**
  String get avatarAiDialogDisclosure;

  /// Yapay zekâ avatarı bilgilendirme diyaloğu (plan §3.3). Sağlayıcının olası incelemesi.
  ///
  /// In tr, this message translates to:
  /// **'{provider}, kötüye kullanımı önlemek için gönderilen metni bir süre saklayabilir; sağlayıcının yetkili çalışanları bu metni inceleyebilir.'**
  String avatarAiDialogReview(String provider);

  /// Yapay zekâ avatarı bilgilendirme diyaloğu (plan §3.3). Yurt dışı işleme (danışman teyidi bekliyor, ADR 0026).
  ///
  /// In tr, this message translates to:
  /// **'Metin yurt dışında işlenir.'**
  String get avatarAiDialogAbroad;

  /// Yapay zekâ avatarı bilgilendirme diyaloğu (plan §3.3). Cihazda kalan seçimler.
  ///
  /// In tr, this message translates to:
  /// **'Kız/erkek, başörtüsü, takke, ten rengi gibi seçimler cihazında kalır.'**
  String get avatarAiDialogDeviceOnly;

  /// Yapay zekâ avatarı bilgilendirme diyaloğu (plan §3.3). Sınır.
  ///
  /// In tr, this message translates to:
  /// **'Otomatik kontroller her şeyi yakalayamayabilir.'**
  String get avatarAiDialogLimits;

  /// Yapay zekâ avatarı bilgilendirme diyaloğu (plan §3.3). Onaylanan politika sürümü.
  ///
  /// In tr, this message translates to:
  /// **'Veri işleme politikası sürümü: {version}.'**
  String avatarAiDialogPolicy(int version);

  /// Yapay zekâ avatarı bilgilendirme diyaloğu (plan §3.3). Geri çekme.
  ///
  /// In tr, this message translates to:
  /// **'Bu ayarı istediğin zaman Profil ekranından kapatabilirsin.'**
  String get avatarAiDialogTurnOff;

  /// Yapay zekâ avatarı bilgilendirme diyaloğu (plan §3.3). Açma düğmesi.
  ///
  /// In tr, this message translates to:
  /// **'Onaylıyorum, aç'**
  String get avatarAiAccept;

  /// Yapay zekâ avatarı bilgilendirme diyaloğu (plan §3.3). Vazgeçme düğmesi.
  ///
  /// In tr, this message translates to:
  /// **'Vazgeç'**
  String get avatarAiCancel;

  /// Profil ekranındaki yapay zekâ avatarı bölümü (yalnız 18+). Onay cihazdan silinemediğinde.
  ///
  /// In tr, this message translates to:
  /// **'Kapatılamadı, yeniden dene.'**
  String get avatarAiCloseFailed;

  /// Profil ekranındaki bölümün başlığı (yalnız 18+).
  ///
  /// In tr, this message translates to:
  /// **'Yapay zekâ avatarı'**
  String get avatarAiSectionTitle;

  /// Profil bölümü kapalıyken.
  ///
  /// In tr, this message translates to:
  /// **'Kapalı. Avatarını bu cihazda kendin kurabilirsin.'**
  String get avatarAiSectionOff;

  /// Profil bölümü açıkken.
  ///
  /// In tr, this message translates to:
  /// **'Açık. Profili düzenlerken “Yapay zekâ” sekmesinden öneri isteyebilirsin.'**
  String get avatarAiSectionOn;
}

class _OnlineLocalizationsDelegate
    extends LocalizationsDelegate<OnlineLocalizations> {
  const _OnlineLocalizationsDelegate();

  @override
  Future<OnlineLocalizations> load(Locale locale) {
    return SynchronousFuture<OnlineLocalizations>(
      lookupOnlineLocalizations(locale),
    );
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['tr'].contains(locale.languageCode);

  @override
  bool shouldReload(_OnlineLocalizationsDelegate old) => false;
}

OnlineLocalizations lookupOnlineLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'tr':
      return OnlineLocalizationsTr();
  }

  throw FlutterError(
    'OnlineLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
