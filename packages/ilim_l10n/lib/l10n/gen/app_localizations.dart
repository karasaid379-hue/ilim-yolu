import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_tr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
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
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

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

  /// Uygulamanın adı; başlıkta ve ana ekranda görünür.
  ///
  /// In tr, this message translates to:
  /// **'İlim Yolu'**
  String get appTitle;

  /// Onaylanmamış sorular içeren geliştirme paketi yüklüyken ekranın üstünde görünür.
  ///
  /// In tr, this message translates to:
  /// **'Geliştirme paketi'**
  String get devPackLabel;

  /// Kullanıcı verisi açılışta açılamadığında gösterilen ekranın başlığı.
  ///
  /// In tr, this message translates to:
  /// **'Veriler açılamadı'**
  String get dataErrorTitle;

  /// Kullanıcı verisi açılamadığında ne yapılacağını anlatan metin.
  ///
  /// In tr, this message translates to:
  /// **'Hiçbir kayıt silinmedi. Uygulamayı kapatıp yeniden açın. Sorun sürerse uygulamayı güncelleyin.'**
  String get dataErrorBody;

  /// Şık kutusunun ekran okuyucu etiketi. Örnek: A şıkkı: 5.
  ///
  /// In tr, this message translates to:
  /// **'{letter} şıkkı: {text}'**
  String answerOptionLabel(String letter, String text);

  /// Seçilen şık doğru olduğunda ekran okuyucu etiketi.
  ///
  /// In tr, this message translates to:
  /// **'{letter} şıkkı: {text}, doğru cevap'**
  String answerOptionLabelCorrect(String letter, String text);

  /// Seçilen şık yanlış olduğunda ekran okuyucu etiketi.
  ///
  /// In tr, this message translates to:
  /// **'{letter} şıkkı: {text}, yanlış cevap'**
  String answerOptionLabelWrong(String letter, String text);

  /// Yanlış cevaptan sonra doğru şıkkın gösterildiği durumda ekran okuyucu etiketi.
  ///
  /// In tr, this message translates to:
  /// **'{letter} şıkkı: {text}, doğru şık'**
  String answerOptionLabelReveal(String letter, String text);

  /// Süre çubuğunun ekran okuyucu etiketi.
  ///
  /// In tr, this message translates to:
  /// **'Kalan süre'**
  String get timerRemainingLabel;

  /// Süre çubuğunun ekran okuyucu değeri.
  ///
  /// In tr, this message translates to:
  /// **'{seconds} saniye'**
  String timerRemainingValue(int seconds);

  /// Süre azaldığında (5. ve 3. saniyede) ekran okuyucuya duyurulan metin.
  ///
  /// In tr, this message translates to:
  /// **'{seconds} saniye kaldı'**
  String timerAnnouncement(int seconds);

  /// Süre çubuğunun yanındaki kısa kalan saniye metni.
  ///
  /// In tr, this message translates to:
  /// **'{seconds} sn'**
  String timerSecondsShort(int seconds);

  /// Tur başlamadan önceki geri sayımın altındaki metin.
  ///
  /// In tr, this message translates to:
  /// **'Hazır ol'**
  String get countdownReady;

  /// Oyun temasında geri sayımın altındaki metin (büyük harfle çizilir).
  ///
  /// In tr, this message translates to:
  /// **'Hazır ol!'**
  String get countdownReadyOyun;

  /// Geri sayımın ekran okuyucuya duyurulan her adımı.
  ///
  /// In tr, this message translates to:
  /// **'{number}'**
  String countdownStep(int number);

  /// Doğru cevap geri bildirimi.
  ///
  /// In tr, this message translates to:
  /// **'Doğru!'**
  String get feedbackCorrect;

  /// Doğru cevap geri bildirimi, kazanılan puanla (Oyun ve Cam).
  ///
  /// In tr, this message translates to:
  /// **'Doğru! +{points}'**
  String feedbackCorrectWithPoints(int points);

  /// Doğru cevap geri bildirimi, kazanılan puanla (Modern).
  ///
  /// In tr, this message translates to:
  /// **'Doğru · {points} puan'**
  String feedbackCorrectWithPointsModern(int points);

  /// Yanlış cevap geri bildirimi.
  ///
  /// In tr, this message translates to:
  /// **'Yanlış'**
  String get feedbackWrong;

  /// Süre bittiğinde geri bildirim.
  ///
  /// In tr, this message translates to:
  /// **'Süre doldu'**
  String get feedbackTimeUp;

  /// Sayı ayarlayıcının eksilt düğmesinin varsayılan ekran okuyucu etiketi.
  ///
  /// In tr, this message translates to:
  /// **'Azalt'**
  String get stepperDecrease;

  /// Sayı ayarlayıcının artır düğmesinin varsayılan ekran okuyucu etiketi.
  ///
  /// In tr, this message translates to:
  /// **'Artır'**
  String get stepperIncrease;

  /// Puan barının başındaki kısa etiket ve ekran okuyucu etiketi. Tur sırasında yalnızca ham puan gösterilir.
  ///
  /// In tr, this message translates to:
  /// **'Puan'**
  String get scoreLabel;

  /// Tur sırasında gösterilen ham puan (binlik ayraçlı). En yüksek puan ve yüzde yazılmaz.
  ///
  /// In tr, this message translates to:
  /// **'{points}'**
  String scoreValue(int points);

  /// Puan barı kapasiteyi aştığında ekran okuyucunun okuduğu değer: ham puan (binlik ayraçlı) ve taşma durumu. Yüzde ve kapasite okunmaz.
  ///
  /// In tr, this message translates to:
  /// **'{points}, taştı'**
  String scoreValueOverflowing(int points);

  /// Puan barı kapasiteyi aştığında barın yanında görünen etiket (Oyun ve Cam). Oyun temasında büyük harfle yazılır.
  ///
  /// In tr, this message translates to:
  /// **'Taştı!'**
  String get scoreOverflow;

  /// Puan barı kapasiteyi aştığında görünen etiket (Modern; ünlemsiz, sakin dil).
  ///
  /// In tr, this message translates to:
  /// **'Taştı'**
  String get scoreOverflowModern;

  /// Seri rozetinde görünen kısa metin (x2…x6). Yüzde yazılmaz.
  ///
  /// In tr, this message translates to:
  /// **'x{level}'**
  String streakBadgeText(int level);

  /// Seri rozetinin ekran okuyucu etiketi.
  ///
  /// In tr, this message translates to:
  /// **'Seri {level}'**
  String streakBadgeLabel(int level);

  /// Alt gezinme çubuğunun ekran okuyucu etiketi.
  ///
  /// In tr, this message translates to:
  /// **'Ana gezinme'**
  String get navLabel;

  /// Alt gezinme: ana sayfa.
  ///
  /// In tr, this message translates to:
  /// **'Ana sayfa'**
  String get navHome;

  /// Alt gezinme: sıralama.
  ///
  /// In tr, this message translates to:
  /// **'Sıralama'**
  String get navLeaderboard;

  /// Alt gezinme: profil.
  ///
  /// In tr, this message translates to:
  /// **'Profil'**
  String get navProfile;

  /// Avatar seçicide karakter sekmesi.
  ///
  /// In tr, this message translates to:
  /// **'Karakter'**
  String get avatarTabCharacter;

  /// Avatar seçicide amblem sekmesi.
  ///
  /// In tr, this message translates to:
  /// **'Amblem'**
  String get avatarTabEmblem;

  /// Oyun temasında avatar seçicinin başlığı.
  ///
  /// In tr, this message translates to:
  /// **'Avatarını seç'**
  String get avatarPickerTitleOyun;

  /// Cam temasında avatar seçicinin başlığı.
  ///
  /// In tr, this message translates to:
  /// **'Avatarın'**
  String get avatarPickerTitleCam;

  /// Modern temasında avatar seçicinin başlığı (siz dili).
  ///
  /// In tr, this message translates to:
  /// **'Avatarınız'**
  String get avatarPickerTitleModern;

  /// Avatar seçicinin ekran okuyucu etiketi.
  ///
  /// In tr, this message translates to:
  /// **'Avatar seç'**
  String get avatarPickerLabel;

  /// Avatar adı.
  ///
  /// In tr, this message translates to:
  /// **'Dede'**
  String get avatarDede;

  /// Avatar adı.
  ///
  /// In tr, this message translates to:
  /// **'Nine'**
  String get avatarNine;

  /// Avatar adı.
  ///
  /// In tr, this message translates to:
  /// **'Erkek çocuk'**
  String get avatarErkekCocuk;

  /// Avatar adı.
  ///
  /// In tr, this message translates to:
  /// **'Kıvırcık saçlı erkek'**
  String get avatarErkekKivircik;

  /// Avatar adı.
  ///
  /// In tr, this message translates to:
  /// **'Sakallı erkek'**
  String get avatarErkekSakalli;

  /// Avatar adı.
  ///
  /// In tr, this message translates to:
  /// **'Genç erkek'**
  String get avatarGencErkek;

  /// Avatar adı.
  ///
  /// In tr, this message translates to:
  /// **'Genç kız'**
  String get avatarGencKiz;

  /// Avatar adı.
  ///
  /// In tr, this message translates to:
  /// **'Başörtülü kadın'**
  String get avatarKadinBasortulu;

  /// Avatar adı.
  ///
  /// In tr, this message translates to:
  /// **'Başörtülü kız'**
  String get avatarKizBasortulu;

  /// Avatar adı.
  ///
  /// In tr, this message translates to:
  /// **'Saçlı kız'**
  String get avatarKizSacli;

  /// Avatar adı.
  ///
  /// In tr, this message translates to:
  /// **'Hatem amblemi'**
  String get avatarAmblemHatem;

  /// Avatar adı.
  ///
  /// In tr, this message translates to:
  /// **'Hilal amblemi'**
  String get avatarAmblemHilal;

  /// Avatar adı.
  ///
  /// In tr, this message translates to:
  /// **'Kandil amblemi'**
  String get avatarAmblemKandil;

  /// Avatar adı.
  ///
  /// In tr, this message translates to:
  /// **'Kitap amblemi'**
  String get avatarAmblemKitap;

  /// Avatar adı.
  ///
  /// In tr, this message translates to:
  /// **'Kubbe amblemi'**
  String get avatarAmblemKubbe;

  /// Avatar adı.
  ///
  /// In tr, this message translates to:
  /// **'Lale amblemi'**
  String get avatarAmblemLale;

  /// Yerleşik olmayan (görüntü) avatarın ekran okuyucu etiketi.
  ///
  /// In tr, this message translates to:
  /// **'Profil resmi'**
  String get avatarImage;

  /// Sıralamada kullanıcının kendi satırındaki ek (Oyun ve Cam).
  ///
  /// In tr, this message translates to:
  /// **'(sen)'**
  String get leaderMeSuffix;

  /// Sıralamada kullanıcının kendi satırındaki ek (Modern, saygılı dil).
  ///
  /// In tr, this message translates to:
  /// **'(siz)'**
  String get leaderMeSuffixFormal;

  /// Kullanıcının kendi sıra numarası.
  ///
  /// In tr, this message translates to:
  /// **'#{rank}'**
  String leaderMeRank(int rank);

  /// Sıralama satırının ekran okuyucu etiketi.
  ///
  /// In tr, this message translates to:
  /// **'{rank}. sıra, {name}, {value}'**
  String leaderRowLabel(int rank, String name, String value);

  /// Akıllı Rehber alt sayfasının başlığı.
  ///
  /// In tr, this message translates to:
  /// **'Akıllı Rehber'**
  String get assistantTitle;

  /// Akıllı Rehber başlığı (Oyun, maskot Nur ile).
  ///
  /// In tr, this message translates to:
  /// **'Akıllı Rehber Nur'**
  String get assistantTitleNur;

  /// Anlama kaynağı etiketi: cihazda.
  ///
  /// In tr, this message translates to:
  /// **'Cihazda çalışır'**
  String get assistantOnDevice;

  /// Anlama kaynağı etiketi: çevrimiçi.
  ///
  /// In tr, this message translates to:
  /// **'Çevrimiçi'**
  String get assistantOnline;

  /// Akıllı Rehber kapatma düğmesinin etiketi.
  ///
  /// In tr, this message translates to:
  /// **'Kapat'**
  String get assistantClose;

  /// Komutu gönderme düğmesinin etiketi.
  ///
  /// In tr, this message translates to:
  /// **'Gönder'**
  String get assistantSend;

  /// Mikrofon düğmesinin etiketi.
  ///
  /// In tr, this message translates to:
  /// **'Sesle söyle'**
  String get assistantMic;

  /// Mikrofon dinlerken metin alanında görünen ve duyurulan metin.
  ///
  /// In tr, this message translates to:
  /// **'Dinliyorum…'**
  String get assistantListening;

  /// Örnek çiplerin listesinin ekran okuyucu etiketi.
  ///
  /// In tr, this message translates to:
  /// **'Örnek istekler'**
  String get assistantExamples;

  /// Metin alanının ekran okuyucu etiketi (Oyun).
  ///
  /// In tr, this message translates to:
  /// **'Nur’a yaz'**
  String get assistantFieldLabelNur;

  /// Metin alanının ekran okuyucu etiketi (Cam).
  ///
  /// In tr, this message translates to:
  /// **'Akıllı Rehber’e yaz'**
  String get assistantFieldLabel;

  /// Metin alanının ekran okuyucu etiketi (Modern).
  ///
  /// In tr, this message translates to:
  /// **'Akıllı Rehber’e yazın'**
  String get assistantFieldLabelFormal;

  /// Metin alanı ipucu (Oyun).
  ///
  /// In tr, this message translates to:
  /// **'Nur’a yaz…'**
  String get assistantHintNur;

  /// Metin alanı ipucu (Cam).
  ///
  /// In tr, this message translates to:
  /// **'Başka bir yarışma iste…'**
  String get assistantHint;

  /// Metin alanı ipucu (Modern).
  ///
  /// In tr, this message translates to:
  /// **'Başka bir yarışma isteyin…'**
  String get assistantHintFormal;

  /// Nur konuşma balonu: boş durum.
  ///
  /// In tr, this message translates to:
  /// **'Ne yarışması istersin? Yaz, hemen hazırlayayım!'**
  String get nurSaysEmpty;

  /// Nur konuşma balonu: yarışma hazır.
  ///
  /// In tr, this message translates to:
  /// **'Hazırladım! Bir bak, beğenirsen başla.'**
  String get nurSaysReady;

  /// Nur konuşma balonu: tekrar turu.
  ///
  /// In tr, this message translates to:
  /// **'Yanlışlarını birlikte tekrar edelim!'**
  String get nurSaysReview;

  /// Nur konuşma balonu: anlaşılamadı.
  ///
  /// In tr, this message translates to:
  /// **'Hmm, bunu tam anlayamadım.'**
  String get nurSaysUnclear;

  /// Nur konuşma balonu: kapsam dışı.
  ///
  /// In tr, this message translates to:
  /// **'Ben sadece yarışma kurabilirim.'**
  String get nurSaysOff;

  /// Nur konuşma balonu: dinî hüküm sorusu.
  ///
  /// In tr, this message translates to:
  /// **'Bunu bir büyüğüne sormalısın.'**
  String get nurSaysRuling;

  /// Nur konuşma balonu: bilgi sorusu.
  ///
  /// In tr, this message translates to:
  /// **'Cevabı yarışmada öğrenelim mi?'**
  String get nurSaysKnowledge;

  /// Hazır kartının başlığı (Oyun büyük harfle yazar).
  ///
  /// In tr, this message translates to:
  /// **'Yarışman Hazır!'**
  String get readyTitle;

  /// Hazır kartının başlığı (Modern).
  ///
  /// In tr, this message translates to:
  /// **'Yarışmanız hazır'**
  String get readyTitleFormal;

  /// Tekrar turu kartının başlığı.
  ///
  /// In tr, this message translates to:
  /// **'Tekrar turun hazır!'**
  String get reviewTitle;

  /// Tekrar turu kartının başlığı (Modern).
  ///
  /// In tr, this message translates to:
  /// **'Tekrar turunuz hazır'**
  String get reviewTitleFormal;

  /// Boş durum başlığı (Cam).
  ///
  /// In tr, this message translates to:
  /// **'Ne yarışması istersin?'**
  String get emptyTitle;

  /// Boş durum başlığı (Modern).
  ///
  /// In tr, this message translates to:
  /// **'Nasıl bir yarışma istersiniz?'**
  String get emptyTitleFormal;

  /// Boş durum açıklaması (Oyun).
  ///
  /// In tr, this message translates to:
  /// **'Konu, soru sayısı ya da zorluk yaz. Soruları onaylı soru bankasından seçerim; sen “Başla” demeden başlamaz.'**
  String get emptyBodyChild;

  /// Boş durum açıklaması (Cam).
  ///
  /// In tr, this message translates to:
  /// **'Konu, soru sayısı, zorluk ya da süre yaz. Yarışmanı onaylı soru bankasından hazırlarım; sen onaylamadan başlamaz.'**
  String get emptyBody;

  /// Boş durum açıklaması (Modern).
  ///
  /// In tr, this message translates to:
  /// **'Konu, soru sayısı, zorluk ya da süre yazın. Yarışmanızı onaylı soru bankasından hazırlarım; siz onaylamadan başlamaz.'**
  String get emptyBodyFormal;

  /// Kullanıcının komutunun alıntısı.
  ///
  /// In tr, this message translates to:
  /// **'Sen: “{text}”'**
  String commandQuote(String text);

  /// Kullanıcının komutunun alıntısı (Modern).
  ///
  /// In tr, this message translates to:
  /// **'Siz: “{text}”'**
  String commandQuoteFormal(String text);

  /// Hazır kartı satırı: konular.
  ///
  /// In tr, this message translates to:
  /// **'Konular'**
  String get readyRowTopics;

  /// Hazır kartı satırı: soru sayısı.
  ///
  /// In tr, this message translates to:
  /// **'Soru sayısı'**
  String get readyRowCount;

  /// Hazır kartı satırı: zorluk.
  ///
  /// In tr, this message translates to:
  /// **'Zorluk'**
  String get readyRowDifficulty;

  /// Hazır kartı satırı: mod.
  ///
  /// In tr, this message translates to:
  /// **'Mod'**
  String get readyRowMode;

  /// Değerin kullanıcının kayıtlı ayarından geldiğini gösteren küçük etiket.
  ///
  /// In tr, this message translates to:
  /// **'kayıtlı ayar'**
  String get savedSetting;

  /// Hazır kartının başlat düğmesi (varsayılan etiket; Oyun büyük harfle yazar).
  ///
  /// In tr, this message translates to:
  /// **'Başla'**
  String get readyStart;

  /// Hazır kartının ayarları değiştir düğmesi.
  ///
  /// In tr, this message translates to:
  /// **'Değiştir'**
  String get readyChange;

  /// Çevrimiçi anlamayı bildiren satır. {report}, Yanlış anladı bağlantısının yerini tutar; arayüz metni bu yerden ikiye bölüp bağlantıyı araya koyar.
  ///
  /// In tr, this message translates to:
  /// **'Yapay zekâ ile anlaşıldı · {report}'**
  String aiUnderstoodLine(String report);

  /// Yanlış anlamayı bildirme bağlantısı.
  ///
  /// In tr, this message translates to:
  /// **'Yanlış anladı'**
  String get aiMisunderstood;

  /// Bildirim sonrası teşekkür.
  ///
  /// In tr, this message translates to:
  /// **'Teşekkürler, bildirimin alındı.'**
  String get reportThanks;

  /// Bildirim sonrası teşekkür (Modern).
  ///
  /// In tr, this message translates to:
  /// **'Teşekkürler, bildiriminiz alındı.'**
  String get reportThanksFormal;

  /// Anlaşılamadı kartının başlığı.
  ///
  /// In tr, this message translates to:
  /// **'Tam anlayamadım'**
  String get unclearTitle;

  /// Örnek isteklerin üstündeki satır.
  ///
  /// In tr, this message translates to:
  /// **'Şöyle deneyebilirsin:'**
  String get tryHeader;

  /// Örnek isteklerin üstündeki satır (Modern).
  ///
  /// In tr, this message translates to:
  /// **'Şöyle deneyebilirsiniz:'**
  String get tryHeaderFormal;

  /// Örnek istek düğmesinin metni.
  ///
  /// In tr, this message translates to:
  /// **'“{text}”'**
  String tryExample(String text);

  /// Kapsam dışı kartının başlığı.
  ///
  /// In tr, this message translates to:
  /// **'Bunda yardımcı olamam'**
  String get offTitle;

  /// Kapsam dışı kartının başlığı (Modern).
  ///
  /// In tr, this message translates to:
  /// **'Bu konuda yardımcı olamam'**
  String get offTitleFormal;

  /// Kapsam dışı açıklaması (Oyun).
  ///
  /// In tr, this message translates to:
  /// **'Ben yalnızca soru bankasından yarışma kurarım.'**
  String get offBodyChild;

  /// Kapsam dışı açıklaması (Cam).
  ///
  /// In tr, this message translates to:
  /// **'Ben yalnızca onaylı soru bankasından yarışma kurarım.'**
  String get offBody;

  /// Kapsam dışı açıklaması (Modern).
  ///
  /// In tr, this message translates to:
  /// **'Yalnızca onaylı soru bankasından yarışma kurarım.'**
  String get offBodyFormal;

  /// Dinî hüküm sorusu reddi kartının başlığı.
  ///
  /// In tr, this message translates to:
  /// **'Bu bir dinî hüküm sorusu'**
  String get rulingTitle;

  /// Dinî hüküm reddi açıklaması (Oyun).
  ///
  /// In tr, this message translates to:
  /// **'Ben fetva vermem. Bunu bir hocamıza ya da anne babana sorabilirsin.'**
  String get rulingBodyChild;

  /// Dinî hüküm reddi açıklaması (Cam).
  ///
  /// In tr, this message translates to:
  /// **'Akıllı Rehber fetva vermez ve dinî hüküm bildirmez. Bu soruyu bir hocaya ya da Diyanet İşleri Başkanlığı’nın resmî kanallarına sorabilirsin.'**
  String get rulingBody;

  /// Dinî hüküm reddi açıklaması (Modern).
  ///
  /// In tr, this message translates to:
  /// **'Akıllı Rehber fetva vermez ve dinî hüküm bildirmez. Bu soruyu bir hocaya ya da Diyanet İşleri Başkanlığı’nın resmî kanallarına sorabilirsiniz.'**
  String get rulingBodyFormal;

  /// Dinî hüküm reddi kartının kapatma düğmesi (Oyun).
  ///
  /// In tr, this message translates to:
  /// **'Tamam'**
  String get rulingOkChild;

  /// Dinî hüküm reddi kartının kapatma düğmesi (Cam ve Modern).
  ///
  /// In tr, this message translates to:
  /// **'Anladım'**
  String get rulingOk;

  /// Bilgi sorusu reddi başlığı (Oyun).
  ///
  /// In tr, this message translates to:
  /// **'Soruları ben cevaplamıyorum'**
  String get knowledgeTitleChild;

  /// Bilgi sorusu reddi başlığı (Cam ve Modern).
  ///
  /// In tr, this message translates to:
  /// **'Sorulara cevap vermiyorum'**
  String get knowledgeTitle;

  /// Bilgi sorusu reddi açıklaması (Oyun).
  ///
  /// In tr, this message translates to:
  /// **'Ama bu konuda sana bir yarışma kurabilirim!'**
  String get knowledgeBodyChild;

  /// Bilgi sorusu reddi açıklaması (Cam).
  ///
  /// In tr, this message translates to:
  /// **'Ama bu konuda sana bir yarışma kurabilirim:'**
  String get knowledgeBody;

  /// Bilgi sorusu reddi açıklaması (Modern).
  ///
  /// In tr, this message translates to:
  /// **'Ama bu konuda size bir yarışma kurabilirim:'**
  String get knowledgeBodyFormal;

  /// Geliştirme galerisi (yalnızca debug yapıda). Sayfa başlığı.
  ///
  /// In tr, this message translates to:
  /// **'Bileşen galerisi'**
  String get galleryTitle;

  /// Geliştirme galerisi (yalnızca debug yapıda). Palet seçici etiketi.
  ///
  /// In tr, this message translates to:
  /// **'Tema'**
  String get galleryPaletteLabel;

  /// Geliştirme galerisi (yalnızca debug yapıda). Palet adı.
  ///
  /// In tr, this message translates to:
  /// **'Oyun'**
  String get galleryPaletteOyun;

  /// Geliştirme galerisi (yalnızca debug yapıda). Palet adı.
  ///
  /// In tr, this message translates to:
  /// **'Cam gece'**
  String get galleryPaletteCamNight;

  /// Geliştirme galerisi (yalnızca debug yapıda). Palet adı.
  ///
  /// In tr, this message translates to:
  /// **'Cam gündüz'**
  String get galleryPaletteCamDay;

  /// Geliştirme galerisi (yalnızca debug yapıda). Palet adı.
  ///
  /// In tr, this message translates to:
  /// **'Modern'**
  String get galleryPaletteModern;

  /// Geliştirme galerisi (yalnızca debug yapıda). Kalite seçici etiketi.
  ///
  /// In tr, this message translates to:
  /// **'Görsel kalite'**
  String get galleryQualityLabel;

  /// Geliştirme galerisi (yalnızca debug yapıda). Kalite adı.
  ///
  /// In tr, this message translates to:
  /// **'Yüksek'**
  String get galleryQualityHigh;

  /// Geliştirme galerisi (yalnızca debug yapıda). Kalite adı.
  ///
  /// In tr, this message translates to:
  /// **'Dengeli'**
  String get galleryQualityBalanced;

  /// Geliştirme galerisi (yalnızca debug yapıda). Kalite adı.
  ///
  /// In tr, this message translates to:
  /// **'Pil dostu'**
  String get galleryQualityBatterySaver;

  /// Geliştirme galerisi (yalnızca debug yapıda). Anahtar etiketi.
  ///
  /// In tr, this message translates to:
  /// **'Hareketi azalt'**
  String get galleryReduceMotion;

  /// Geliştirme galerisi (yalnızca debug yapıda). Anahtar etiketi.
  ///
  /// In tr, this message translates to:
  /// **'Şeffaflığı azalt'**
  String get galleryReduceTransparency;

  /// Geliştirme galerisi (yalnızca debug yapıda). Zemin anahtarı etiketi.
  ///
  /// In tr, this message translates to:
  /// **'Zemin'**
  String get galleryBackground;

  /// Geliştirme galerisi (yalnızca debug yapıda). Bölüm başlığı.
  ///
  /// In tr, this message translates to:
  /// **'Zeminler'**
  String get gallerySectionBackgrounds;

  /// Geliştirme galerisi (yalnızca debug yapıda). Bölüm başlığı.
  ///
  /// In tr, this message translates to:
  /// **'Düğmeler'**
  String get gallerySectionButtons;

  /// Geliştirme galerisi (yalnızca debug yapıda). Bölüm başlığı.
  ///
  /// In tr, this message translates to:
  /// **'Seçim denetimleri'**
  String get gallerySectionControls;

  /// Geliştirme galerisi (yalnızca debug yapıda). Bölüm başlığı.
  ///
  /// In tr, this message translates to:
  /// **'Şıklar ve geri bildirim'**
  String get gallerySectionAnswers;

  /// Geliştirme galerisi (yalnızca debug yapıda). Bölüm başlığı.
  ///
  /// In tr, this message translates to:
  /// **'Süre ve geri sayım'**
  String get gallerySectionTimer;

  /// Geliştirme galerisi (yalnızca debug yapıda). Bölüm başlığı.
  ///
  /// In tr, this message translates to:
  /// **'Puan ve seri'**
  String get gallerySectionScore;

  /// Geliştirme galerisi (yalnızca debug yapıda). Bölüm başlığı.
  ///
  /// In tr, this message translates to:
  /// **'Avatar ve sıralama'**
  String get gallerySectionPeople;

  /// Geliştirme galerisi (yalnızca debug yapıda). Bölüm başlığı.
  ///
  /// In tr, this message translates to:
  /// **'Akıllı Rehber'**
  String get gallerySectionAssistant;

  /// Geliştirme galerisi (yalnızca debug yapıda). Bölüm başlığı.
  ///
  /// In tr, this message translates to:
  /// **'Gezinme ve yüzeyler'**
  String get gallerySectionNav;

  /// Geliştirme galerisi (yalnızca debug yapıda). Örnek birincil düğme metni.
  ///
  /// In tr, this message translates to:
  /// **'Devam et'**
  String get gallerySampleButton;

  /// Geliştirme galerisi (yalnızca debug yapıda). Örnek ikincil düğme metni.
  ///
  /// In tr, this message translates to:
  /// **'Vazgeç'**
  String get gallerySampleSecondary;

  /// Geliştirme galerisi (yalnızca debug yapıda). Örnek metin düğmesi.
  ///
  /// In tr, this message translates to:
  /// **'Daha fazla'**
  String get gallerySampleText;

  /// Geliştirme galerisi (yalnızca debug yapıda). Örnek devre dışı düğme.
  ///
  /// In tr, this message translates to:
  /// **'Devre dışı'**
  String get gallerySampleDisabled;

  /// Geliştirme galerisi (yalnızca debug yapıda). Örnek konu hapı.
  ///
  /// In tr, this message translates to:
  /// **'Namaz'**
  String get gallerySampleTopicA;

  /// Geliştirme galerisi (yalnızca debug yapıda). Örnek konu hapı.
  ///
  /// In tr, this message translates to:
  /// **'İman'**
  String get gallerySampleTopicB;

  /// Geliştirme galerisi (yalnızca debug yapıda). Örnek konu hapı.
  ///
  /// In tr, this message translates to:
  /// **'Siyer'**
  String get gallerySampleTopicC;

  /// Geliştirme galerisi (yalnızca debug yapıda). Örnek zorluk seçeneği.
  ///
  /// In tr, this message translates to:
  /// **'Kolay'**
  String get gallerySampleEasy;

  /// Geliştirme galerisi (yalnızca debug yapıda). Örnek zorluk seçeneği.
  ///
  /// In tr, this message translates to:
  /// **'Orta'**
  String get gallerySampleMedium;

  /// Geliştirme galerisi (yalnızca debug yapıda). Örnek zorluk seçeneği.
  ///
  /// In tr, this message translates to:
  /// **'Zor'**
  String get gallerySampleHard;

  /// Geliştirme galerisi (yalnızca debug yapıda). Örnek zorluk seçeneği.
  ///
  /// In tr, this message translates to:
  /// **'Karışık'**
  String get gallerySampleMixed;

  /// Geliştirme galerisi (yalnızca debug yapıda). Örnek anahtar etiketi.
  ///
  /// In tr, this message translates to:
  /// **'Bu ayarları hatırla'**
  String get gallerySampleSwitch;

  /// Geliştirme galerisi (yalnızca debug yapıda). Örnek sayı ayarlayıcı etiketi.
  ///
  /// In tr, this message translates to:
  /// **'Soru sayısı'**
  String get gallerySampleQuestionCount;

  /// Geliştirme galerisi (yalnızca debug yapıda). Örnek metin alanı etiketi.
  ///
  /// In tr, this message translates to:
  /// **'Takma ad'**
  String get gallerySampleFieldLabel;

  /// Geliştirme galerisi (yalnızca debug yapıda). Örnek metin alanı ipucu.
  ///
  /// In tr, this message translates to:
  /// **'Bir takma ad yaz'**
  String get gallerySampleFieldHint;

  /// Geliştirme galerisi (yalnızca debug yapıda). Örnek sayı alanı etiketi.
  ///
  /// In tr, this message translates to:
  /// **'Yaş'**
  String get gallerySampleAgeLabel;

  /// Geliştirme galerisi (yalnızca debug yapıda). Örnek başlat düğmesi.
  ///
  /// In tr, this message translates to:
  /// **'Başlat'**
  String get gallerySampleStartLabel;

  /// Geliştirme galerisi (yalnızca debug yapıda). Örnek başlat altyazısı.
  ///
  /// In tr, this message translates to:
  /// **'10 soru · yaklaşık 2 dk'**
  String get gallerySampleStartSubtitle;

  /// Geliştirme galerisi (yalnızca debug yapıda). Örnek geri sayım altyazısı.
  ///
  /// In tr, this message translates to:
  /// **'Karışık · Orta · 10 soru'**
  String get gallerySampleCountdownSubtitle;

  /// Geliştirme galerisi (yalnızca debug yapıda). Örnek yüzey metni.
  ///
  /// In tr, this message translates to:
  /// **'Yüzey'**
  String get gallerySampleSurface;

  /// Geliştirme galerisi (yalnızca debug yapıda). Örnek takma ad (gerçek isim değil).
  ///
  /// In tr, this message translates to:
  /// **'Sabırlı Arı'**
  String get gallerySampleNameA;

  /// Geliştirme galerisi (yalnızca debug yapıda). Örnek takma ad (gerçek isim değil).
  ///
  /// In tr, this message translates to:
  /// **'Çevik Ceylan'**
  String get gallerySampleNameB;

  /// Geliştirme galerisi (yalnızca debug yapıda). Örnek takma ad (gerçek isim değil).
  ///
  /// In tr, this message translates to:
  /// **'Neşeli Bulut'**
  String get gallerySampleNameC;

  /// Geliştirme galerisi (yalnızca debug yapıda). Örnek takma ad: kullanıcının kendi satırı.
  ///
  /// In tr, this message translates to:
  /// **'Meraklı Baykuş'**
  String get gallerySampleNameMe;

  /// Geliştirme galerisi (yalnızca debug yapıda). Örnek sıralama ikinci satırı.
  ///
  /// In tr, this message translates to:
  /// **'Filiz · 52 tur'**
  String get gallerySampleDetail;

  /// Geliştirme galerisi (yalnızca debug yapıda). Örnek Akıllı Rehber komutu.
  ///
  /// In tr, this message translates to:
  /// **'Namazdan 10 kolay soru'**
  String get gallerySampleCommand;

  /// Geliştirme galerisi (yalnızca debug yapıda). Örnek istek çipi.
  ///
  /// In tr, this message translates to:
  /// **'Zor 20 soru'**
  String get gallerySampleExample;

  /// Geliştirme galerisi (yalnızca debug yapıda). Metin ölçeği kaydırıcısının etiketi.
  ///
  /// In tr, this message translates to:
  /// **'Metin ölçeği: {scale}'**
  String galleryTextScale(String scale);

  /// Geliştirme galerisi (yalnızca debug yapıda). Durum başlığı: Normal.
  ///
  /// In tr, this message translates to:
  /// **'Normal'**
  String get galleryStateNormal;

  /// Geliştirme galerisi (yalnızca debug yapıda). Durum başlığı: Bonuslu.
  ///
  /// In tr, this message translates to:
  /// **'Bonuslu'**
  String get galleryStateBonus;

  /// Geliştirme galerisi (yalnızca debug yapıda). Durum başlığı: Dolu.
  ///
  /// In tr, this message translates to:
  /// **'Dolu'**
  String get galleryStateFull;

  /// Geliştirme galerisi (yalnızca debug yapıda). Durum başlığı: Taşma.
  ///
  /// In tr, this message translates to:
  /// **'Taşma'**
  String get galleryStateOverflow;

  /// Geliştirme galerisi (yalnızca debug yapıda). Durum başlığı: kapasiteyi çok aşan puan barı.
  ///
  /// In tr, this message translates to:
  /// **'Büyük taşma'**
  String get galleryStateOverflowBig;

  /// Geliştirme galerisi (yalnızca debug yapıda). Durum başlığı: düğmeyle puan eklenerek dolup taşan puan barı.
  ///
  /// In tr, this message translates to:
  /// **'Canlı taşma'**
  String get galleryStateOverflowLive;

  /// Geliştirme galerisi (yalnızca debug yapıda). Canlı taşma örneğine puan ekleyen düğme.
  ///
  /// In tr, this message translates to:
  /// **'Puan ekle'**
  String get galleryStateAddPoints;

  /// Geliştirme galerisi (yalnızca debug yapıda). Durum başlığı: Damla.
  ///
  /// In tr, this message translates to:
  /// **'Damla'**
  String get galleryStateDrop;

  /// Geliştirme galerisi (yalnızca debug yapıda). Durum başlığı: Seçili.
  ///
  /// In tr, this message translates to:
  /// **'Seçili'**
  String get galleryStateSelected;

  /// Geliştirme galerisi (yalnızca debug yapıda). Durum başlığı: Seçili değil.
  ///
  /// In tr, this message translates to:
  /// **'Seçili değil'**
  String get galleryStateUnselected;

  /// Geliştirme galerisi (yalnızca debug yapıda). Durum başlığı: Açık.
  ///
  /// In tr, this message translates to:
  /// **'Açık'**
  String get galleryStateOn;

  /// Geliştirme galerisi (yalnızca debug yapıda). Durum başlığı: Kapalı.
  ///
  /// In tr, this message translates to:
  /// **'Kapalı'**
  String get galleryStateOff;

  /// Geliştirme galerisi (yalnızca debug yapıda). Durum başlığı: Okuma süresi.
  ///
  /// In tr, this message translates to:
  /// **'Okuma süresi'**
  String get galleryStateReading;

  /// Geliştirme galerisi (yalnızca debug yapıda). Durum başlığı: Bekliyor.
  ///
  /// In tr, this message translates to:
  /// **'Bekliyor'**
  String get galleryStateAnswerIdle;

  /// Geliştirme galerisi (yalnızca debug yapıda). Durum başlığı: Doğru.
  ///
  /// In tr, this message translates to:
  /// **'Doğru'**
  String get galleryStateAnswerCorrect;

  /// Geliştirme galerisi (yalnızca debug yapıda). Durum başlığı: Yanlış.
  ///
  /// In tr, this message translates to:
  /// **'Yanlış'**
  String get galleryStateAnswerWrong;

  /// Geliştirme galerisi (yalnızca debug yapıda). Durum başlığı: Doğru şık gösterildi.
  ///
  /// In tr, this message translates to:
  /// **'Doğru şık gösterildi'**
  String get galleryStateAnswerReveal;

  /// Geliştirme galerisi (yalnızca debug yapıda). Durum başlığı: Sönük.
  ///
  /// In tr, this message translates to:
  /// **'Sönük'**
  String get galleryStateAnswerDim;

  /// Geliştirme galerisi (yalnızca debug yapıda). Durum başlığı: Süre azaldı.
  ///
  /// In tr, this message translates to:
  /// **'Süre azaldı'**
  String get galleryStateTimerLow;

  /// Geliştirme galerisi (yalnızca debug yapıda). Durum başlığı: Yeniden oynat.
  ///
  /// In tr, this message translates to:
  /// **'Yeniden oynat'**
  String get galleryStateReplay;

  /// Geliştirme galerisi (yalnızca debug yapıda). Durum başlığı: Dinliyor.
  ///
  /// In tr, this message translates to:
  /// **'Dinliyor'**
  String get galleryStateListening;

  /// Geliştirme galerisi (yalnızca debug yapıda). Durum başlığı: Kendi satırı.
  ///
  /// In tr, this message translates to:
  /// **'Kendi satırı'**
  String get galleryStateMe;

  /// Geliştirme galerisi (yalnızca debug yapıda). Durum başlığı: En az.
  ///
  /// In tr, this message translates to:
  /// **'En az'**
  String get galleryStateMin;

  /// Geliştirme galerisi (yalnızca debug yapıda). Durum başlığı: En çok.
  ///
  /// In tr, this message translates to:
  /// **'En çok'**
  String get galleryStateMax;

  /// Geliştirme galerisi (yalnızca debug yapıda). Durum başlığı: Açılış.
  ///
  /// In tr, this message translates to:
  /// **'Açılış'**
  String get galleryStateVariantEmpty;

  /// Geliştirme galerisi (yalnızca debug yapıda). Durum başlığı: Hazır.
  ///
  /// In tr, this message translates to:
  /// **'Hazır'**
  String get galleryStateVariantReady;

  /// Geliştirme galerisi (yalnızca debug yapıda). Durum başlığı: Tekrar turu.
  ///
  /// In tr, this message translates to:
  /// **'Tekrar turu'**
  String get galleryStateVariantReview;

  /// Geliştirme galerisi (yalnızca debug yapıda). Durum başlığı: Anlaşılamadı.
  ///
  /// In tr, this message translates to:
  /// **'Anlaşılamadı'**
  String get galleryStateVariantUnclear;

  /// Geliştirme galerisi (yalnızca debug yapıda). Durum başlığı: Hüküm reddi.
  ///
  /// In tr, this message translates to:
  /// **'Hüküm reddi'**
  String get galleryStateVariantRuling;

  /// Geliştirme galerisi (yalnızca debug yapıda). Durum başlığı: Bilgi reddi.
  ///
  /// In tr, this message translates to:
  /// **'Bilgi reddi'**
  String get galleryStateVariantKnowledge;

  /// Geliştirme galerisi (yalnızca debug yapıda). Durum başlığı: Kapsam dışı.
  ///
  /// In tr, this message translates to:
  /// **'Kapsam dışı'**
  String get galleryStateVariantOutOfScope;

  /// Geliştirme galerisi (yalnızca debug yapıda). Durum başlığı: Sayı alanı.
  ///
  /// In tr, this message translates to:
  /// **'Sayı alanı'**
  String get galleryStateNumeric;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['tr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'tr':
      return AppLocalizationsTr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
