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
  /// **'Hiçbir kayıt silinmedi. Uygulamayı kapatıp yeniden açın. Sorun sürerse uygulamayı güncelleyin. Bir büyüğünüzden yardım isteyin.'**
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

  /// Doğru cevapta puan barının üstünde yükselip kaybolan ham puan artışı (ör. +91). Ekran okuyucuya okunmaz; aynı bilgi geri bildirim hapındadır.
  ///
  /// In tr, this message translates to:
  /// **'+{points}'**
  String roundPointsRise(int points);

  /// Okuma evresinde (süre başlamadan önce) görünen başlık. Oyun temasında olduğu gibi yazılır.
  ///
  /// In tr, this message translates to:
  /// **'Önce soruyu oku'**
  String get roundReadingTitle;

  /// Okuma evresini erken bitirip cevap evresine geçiren düğme.
  ///
  /// In tr, this message translates to:
  /// **'Hazırım'**
  String get roundReadyButton;

  /// Tur ekranının üst çubuğundaki düğmenin ekran okuyucu etiketi (sesler açıkken): efekt ve arka plan seslerini birlikte susturur. Sesli okuma ve titreşim bundan etkilenmez.
  ///
  /// In tr, this message translates to:
  /// **'Sesleri kapat'**
  String get roundSoundMute;

  /// Aynı düğmenin etiketi, sesler kapalıyken: alttaki ses tercihleri aynen geri gelir.
  ///
  /// In tr, this message translates to:
  /// **'Sesleri aç'**
  String get roundSoundUnmute;

  /// Soru kartındaki düğmenin etiketi, soru sesli okunurken.
  ///
  /// In tr, this message translates to:
  /// **'Okumayı durdur'**
  String get roundReadAloudStop;

  /// Soru kartındaki düğmenin etiketi, soru bir kez okunduktan sonra (cevap evresinde de kullanılır; süreyi durdurmaz).
  ///
  /// In tr, this message translates to:
  /// **'Tekrar dinle'**
  String get roundReadAloudReplay;

  /// Ekran okuyucu açıkken geri bildirimden sonra görünen düğme: tur kendiliğinden ilerlemez, bu düğme sonraki soruya geçirir.
  ///
  /// In tr, this message translates to:
  /// **'Sonraki soru'**
  String get roundNextQuestion;

  /// Ekran okuyucu açıkken son sorunun geri bildiriminden sonra görünen düğme: tur sonuna geçirir.
  ///
  /// In tr, this message translates to:
  /// **'Turu bitir'**
  String get roundFinishRound;

  /// Soru sesli okunurken her şıkkın okunuş kalıbı (ör. '1. şık: ...'). Şıklar soru metninden sonra sırayla okunur.
  ///
  /// In tr, this message translates to:
  /// **'{number}. şık: {text}'**
  String roundSpeechChoice(int number, String text);

  /// Doğru cevaptan sonra ekran okuyucuya duyurulan metin.
  ///
  /// In tr, this message translates to:
  /// **'Doğru, +{points} puan'**
  String roundAnnounceCorrect(int points);

  /// Yanlış cevaptan sonra ekran okuyucuya duyurulan metin; doğru şıkkın metni eklenir.
  ///
  /// In tr, this message translates to:
  /// **'Yanlış. Doğru cevap: {answer}'**
  String roundAnnounceWrong(String answer);

  /// Süre dolunca ekran okuyucuya duyurulan metin; doğru şıkkın metni eklenir.
  ///
  /// In tr, this message translates to:
  /// **'Süre doldu. Doğru cevap: {answer}'**
  String roundAnnounceTimeUp(String answer);

  /// Soru kartındaki sesli okuma düğmesinin ekran okuyucu etiketi. Düğme yalnız cihazda sesli okuma yeteneği varsa görünür.
  ///
  /// In tr, this message translates to:
  /// **'Soruyu sesli oku'**
  String get questionReadAloud;

  /// Soru kartındaki konu ve zorluk etiketi (Cam ve Modern; Modern'de büyük harfle çizilir).
  ///
  /// In tr, this message translates to:
  /// **'{topic} · {difficulty}'**
  String questionTopicDifficulty(String topic, String difficulty);

  /// Tur sonu katmanının başlığı (Oyun ve Cam; Oyun'da büyük harfle çizilir).
  ///
  /// In tr, this message translates to:
  /// **'Tur bitti!'**
  String get roundEndTitle;

  /// Tur sonu katmanının başlığı (Modern; ünlemsiz, büyük harfle çizilir).
  ///
  /// In tr, this message translates to:
  /// **'Tur bitti'**
  String get roundEndTitleModern;

  /// Tur sonu katmanında doğru, yanlış ve boş (süresi dolan) soru sayıları.
  ///
  /// In tr, this message translates to:
  /// **'{correct} doğru · {wrong} yanlış · {empty} boş'**
  String roundEndCounts(int correct, int wrong, int empty);

  /// Tur sonu katmanında toplam puanın yanındaki birim.
  ///
  /// In tr, this message translates to:
  /// **'puan'**
  String get roundEndPointsUnit;

  /// Tur sonu katmanındaki yıldızların ekran okuyucu etiketi (0–3 yıldız).
  ///
  /// In tr, this message translates to:
  /// **'{stars} yıldız'**
  String roundStarsLabel(int stars);

  /// Modern yarışma ekranında puan barının altındaki soru sonuçları satırının ekran okuyucu etiketi.
  ///
  /// In tr, this message translates to:
  /// **'Soru sonuçları: {correct} doğru, {wrong} yanlış, {empty} boş'**
  String roundResultDotsLabel(int correct, int wrong, int empty);

  /// Tur sonu katmanında sonuç ekranına geçen düğme; kayıt bitene kadar etkin değildir.
  ///
  /// In tr, this message translates to:
  /// **'Sonucu gör'**
  String get roundViewResult;

  /// Tur sonunda kayıt sürerken etkin olmayan "Sonucu gör" düğmesinin ekran okuyucu ipucu.
  ///
  /// In tr, this message translates to:
  /// **'Kaydediliyor…'**
  String get roundSavingHint;

  /// Tur sonu katmanında aynı ayarlarla yeni tur başlatan düğme.
  ///
  /// In tr, this message translates to:
  /// **'Tekrar oyna'**
  String get roundPlayAgain;

  /// Uygulama arka plana alınınca ya da çıkış onayı açılınca görünen katmanın başlığı. Soru bu katmanın altında görünmez.
  ///
  /// In tr, this message translates to:
  /// **'Ara verildi'**
  String get roundPausedTitle;

  /// Ara verilen turu kalan süreden sürdüren düğme.
  ///
  /// In tr, this message translates to:
  /// **'Devam Et'**
  String get roundResume;

  /// Ara verilen turu bırakan düğme (tur kaydedilmez).
  ///
  /// In tr, this message translates to:
  /// **'Turu bırak'**
  String get roundQuit;

  /// Biten tur cihaza yazılamazsa görünen katmanın başlığı. Kısa sözcüklerle: metin ölçeği 1.6'da da sözcük ortasından bölünmez.
  ///
  /// In tr, this message translates to:
  /// **'Kayıt yapılamadı'**
  String get roundSaveErrorTitle;

  /// Kayıt hatası katmanının açıklaması.
  ///
  /// In tr, this message translates to:
  /// **'Sonucun henüz saklanmadı. Tekrar denersen hiçbir şey kaybolmaz.'**
  String get roundSaveErrorBody;

  /// Kayıt hatası katmanının açıklaması (Modern; siz dili).
  ///
  /// In tr, this message translates to:
  /// **'Sonucunuz henüz saklanmadı. Tekrar denerseniz hiçbir şey kaybolmaz.'**
  String get roundSaveErrorBodyModern;

  /// Kayıt hatasında turu aynı kimlikle yeniden yazmayı deneyen düğme.
  ///
  /// In tr, this message translates to:
  /// **'Tekrar dene'**
  String get roundRetry;

  /// Kayıt hatasında turdan çıkan düğme; çıkış onay ister ve tur kaybolur.
  ///
  /// In tr, this message translates to:
  /// **'Çık'**
  String get roundExit;

  /// Yarışma ekranının sol üstündeki çıkış düğmesinin ekran okuyucu etiketi. Dokununca tur durur ve çıkış onayı açılır.
  ///
  /// In tr, this message translates to:
  /// **'Yarışmadan çık'**
  String get roundExitLabel;

  /// Çıkış onayının başlığı. Onay açıkken tur durur, soru görünmez.
  ///
  /// In tr, this message translates to:
  /// **'Turdan çıkılsın mı?'**
  String get roundExitConfirmTitle;

  /// Çıkış onayının açıklaması: yarım kalan tur kaydedilmez.
  ///
  /// In tr, this message translates to:
  /// **'Bu tur kaydedilmez ve puanı sayılmaz.'**
  String get roundExitConfirmBody;

  /// Turun soruları yüklenemezse (soru yok, kaynak yok ya da veri hatası) görünen başlık.
  ///
  /// In tr, this message translates to:
  /// **'Tur başlatılamadı'**
  String get roundStartFailedTitle;

  /// Tur başlatılamadığında gösterilen açıklama.
  ///
  /// In tr, this message translates to:
  /// **'Bu ayarlarla soru bulunamadı. Ana sayfadan ayarları değiştirip yeniden deneyebilirsin.'**
  String get roundStartFailedBody;

  /// Tur başlatılamadığında (bu ayarlarla soru yok) gösterilen açıklama (Modern; siz dili).
  ///
  /// In tr, this message translates to:
  /// **'Bu ayarlarla soru bulunamadı. Ana sayfadan ayarları değiştirip yeniden deneyebilirsiniz.'**
  String get roundStartFailedBodyModern;

  /// Tur soru yokluğundan değil, veri hatası ya da desteklenmeyen tur kaynağı yüzünden başlatılamadığında gösterilen açıklama.
  ///
  /// In tr, this message translates to:
  /// **'Sorular yüklenirken bir sorun oldu. Ana sayfaya dönüp yeniden deneyebilirsin.'**
  String get roundStartErrorBody;

  /// Tur veri hatası ya da desteklenmeyen kaynak yüzünden başlatılamadığında gösterilen açıklama (Modern; siz dili).
  ///
  /// In tr, this message translates to:
  /// **'Sorular yüklenirken bir sorun oldu. Ana sayfaya dönüp yeniden deneyebilirsiniz.'**
  String get roundStartErrorBodyModern;

  /// Tur başlatılamadığında ana sayfaya dönen düğme.
  ///
  /// In tr, this message translates to:
  /// **'Ana sayfaya dön'**
  String get roundBackHome;

  /// Yarışma ekranının üstündeki soru sayacı (Cam ve Modern). Yalnız soru sırası ve tur soru sayısı; en yüksek puan yazılmaz.
  ///
  /// In tr, this message translates to:
  /// **'Soru {number} / {total}'**
  String roundQuestionCounter(int number, int total);

  /// Yarışma ekranının üstündeki soru sayacı (Oyun; tuvaldeki gibi boşluksuz).
  ///
  /// In tr, this message translates to:
  /// **'Soru {number}/{total}'**
  String roundQuestionCounterOyun(int number, int total);

  /// Geri sayımda (3, 2, 1) puan barının yerindeki tur bilgi alanının ilk satırı: klasik mod (Cam). Saniye motorun gerçek cevap süresinden gelir.
  ///
  /// In tr, this message translates to:
  /// **'Her soruya {seconds} saniye var. Ne kadar hızlı, o kadar çok puan.'**
  String roundInfoClassic(int seconds);

  /// Geri sayımda (3, 2, 1) puan barının yerindeki tur bilgi alanının ilk satırı: klasik mod (Oyun).
  ///
  /// In tr, this message translates to:
  /// **'Her soruya {seconds} saniye! Ne kadar hızlı, o kadar çok puan!'**
  String roundInfoClassicOyun(int seconds);

  /// Geri sayımda (3, 2, 1) puan barının yerindeki tur bilgi alanının ilk satırı: klasik mod (Modern; siz dili).
  ///
  /// In tr, this message translates to:
  /// **'Her soruya {seconds} saniyeniz var. Ne kadar hızlı, o kadar çok puan.'**
  String roundInfoClassicModern(int seconds);

  /// Geri sayımda (3, 2, 1) puan barının yerindeki tur bilgi alanının ilk satırı: rahat mod (Cam). Saniye motorun gerçek cevap süresinden gelir.
  ///
  /// In tr, this message translates to:
  /// **'Her soruya {seconds} saniye var. Hızlı cevap daha çok puan getirir.'**
  String roundInfoRelaxed(int seconds);

  /// Geri sayımda (3, 2, 1) puan barının yerindeki tur bilgi alanının ilk satırı: rahat mod (Oyun).
  ///
  /// In tr, this message translates to:
  /// **'Her soruya {seconds} saniye! Hızlı cevap daha çok puan getirir.'**
  String roundInfoRelaxedOyun(int seconds);

  /// Geri sayımda (3, 2, 1) puan barının yerindeki tur bilgi alanının ilk satırı: rahat mod (Modern; siz dili).
  ///
  /// In tr, this message translates to:
  /// **'Her soruya {seconds} saniyeniz var. Hızlı cevap daha çok puan getirir.'**
  String roundInfoRelaxedModern(int seconds);

  /// Geri sayımda (3, 2, 1) puan barının yerindeki tur bilgi alanının ilk satırı: süresiz mod (Cam ve Modern). Puan, puanlama politikasının taban puanıdır (ilim_core).
  ///
  /// In tr, this message translates to:
  /// **'Süre sınırı yok. Her doğru cevap {points} puan.'**
  String roundInfoUntimed(int points);

  /// Geri sayımda (3, 2, 1) puan barının yerindeki tur bilgi alanının ilk satırı: süresiz mod (Oyun).
  ///
  /// In tr, this message translates to:
  /// **'Süre yok, acele etme! Her doğru cevap {points} puan.'**
  String roundInfoUntimedOyun(int points);

  /// Geri sayımda (3, 2, 1) puan barının yerindeki tur bilgi alanının okuma evresi satırı (Cam): turda okuma evresi varsa (10 yaş ve altı ya da sesli okuma).
  ///
  /// In tr, this message translates to:
  /// **'Önce soruyu oku, hazır olunca Hazırım\'a dokun.'**
  String get roundInfoReading;

  /// Geri sayımda (3, 2, 1) puan barının yerindeki tur bilgi alanının okuma evresi satırı (Oyun).
  ///
  /// In tr, this message translates to:
  /// **'Önce soruyu oku, hazır olunca Hazırım\'a bas!'**
  String get roundInfoReadingOyun;

  /// Geri sayımda (3, 2, 1) puan barının yerindeki tur bilgi alanının okuma evresi satırı (Modern; siz dili).
  ///
  /// In tr, this message translates to:
  /// **'Önce soruyu okuyun, hazır olunca Hazırım\'a dokunun.'**
  String get roundInfoReadingModern;

  /// Geri sayımda (3, 2, 1) puan barının yerindeki tur bilgi alanının eksi puan satırı (bütün temalar): yalnız yanlışa eksi puan açıkken (13 yaş ve üstü). İki şıklı soruda ceza yoktur (ScoringPolicy.penaltyFor).
  ///
  /// In tr, this message translates to:
  /// **'Yanlış cevap puan düşürür (iki şıklı sorular hariç).'**
  String get roundInfoPenalty;

  /// Geri sayımda (3, 2, 1) puan barının yerindeki tur bilgi alanının seri bonusu satırı (Cam ve Modern): eksi puan kapalıyken.
  ///
  /// In tr, this message translates to:
  /// **'Art arda doğru cevaplar seri bonusu kazandırır.'**
  String get roundInfoStreak;

  /// Geri sayımda (3, 2, 1) puan barının yerindeki tur bilgi alanının seri bonusu satırı (Oyun): eksi puan kapalıyken.
  ///
  /// In tr, this message translates to:
  /// **'Art arda bil, seri bonusu kazan!'**
  String get roundInfoStreakOyun;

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

  /// Puan barının başındaki kısa etiket ve ekran okuyucu etiketi. Tur sırasında sayı toplamdır (ham puan + seri bonusu, en az 0; karar 9, 2026-12-15).
  ///
  /// In tr, this message translates to:
  /// **'Puan'**
  String get scoreLabel;

  /// Sıralama, geçmiş ve rozet ekranları (A5).
  ///
  /// In tr, this message translates to:
  /// **'{points}'**
  String scoreValue(int points);

  /// Puan barı kapasiteyi aştığında ekran okuyucunun okuduğu değer: toplam puan (binlik ayraçlı) ve taşma durumu. Yüzde ve kapasite okunmaz.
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

  /// Avatar seçicide parçalardan elle avatar kurulan sekme.
  ///
  /// In tr, this message translates to:
  /// **'Elle oluştur'**
  String get avatarTabCompose;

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

  /// Profil oluşturma başlığı (Cam).
  ///
  /// In tr, this message translates to:
  /// **'Hoş geldin!'**
  String get profileWelcome;

  /// Profil oluşturma başlığı (Oyun).
  ///
  /// In tr, this message translates to:
  /// **'Profilini oluştur'**
  String get profileWelcomeOyun;

  /// Profil oluşturma başlığı (Modern, siz dili).
  ///
  /// In tr, this message translates to:
  /// **'Hoş geldiniz.'**
  String get profileWelcomeFormal;

  /// Profil oluşturma açıklaması (Cam).
  ///
  /// In tr, this message translates to:
  /// **'Seni tanıyalım. Bilgilerin yalnızca bu cihazda saklanır.'**
  String get profileIntro;

  /// Profil oluşturmada maskot Nur'un konuşma balonu (Oyun).
  ///
  /// In tr, this message translates to:
  /// **'Selam! Ben Nur. Seni tanıyalım, sonra yarışalım!'**
  String get profileIntroOyun;

  /// Profil oluşturma açıklaması (Modern, siz dili).
  ///
  /// In tr, this message translates to:
  /// **'Birkaç bilgiyle profilinizi oluşturalım. Hepsi yalnızca bu cihazda kalır.'**
  String get profileIntroFormal;

  /// Ad alanının etiketi.
  ///
  /// In tr, this message translates to:
  /// **'Adın'**
  String get profileNameLabel;

  /// Ad alanının etiketi (siz dili).
  ///
  /// In tr, this message translates to:
  /// **'Adınız'**
  String get profileNameLabelFormal;

  /// Ad boşken alanın altında görünen uyarı.
  ///
  /// In tr, this message translates to:
  /// **'Adını yaz.'**
  String get profileNameEmpty;

  /// Ad boşken uyarı (siz dili).
  ///
  /// In tr, this message translates to:
  /// **'Adınızı yazın.'**
  String get profileNameEmptyFormal;

  /// Yaş alanının etiketi.
  ///
  /// In tr, this message translates to:
  /// **'Yaşın'**
  String get profileAgeLabel;

  /// Yaş alanının etiketi (siz dili).
  ///
  /// In tr, this message translates to:
  /// **'Yaşınız'**
  String get profileAgeLabelFormal;

  /// Yaş henüz yazılmadığında veya geçersizken bant yerinde görünür.
  ///
  /// In tr, this message translates to:
  /// **'Yaşını rakamla yaz'**
  String get profileAgeHint;

  /// Yaş yazılmadığında (siz dili).
  ///
  /// In tr, this message translates to:
  /// **'Yaşınızı rakamla yazın'**
  String get profileAgeHintFormal;

  /// Yaş 0 yazıldığında görünen uyarı.
  ///
  /// In tr, this message translates to:
  /// **'Yaş 1 ile 99 arasında olmalı.'**
  String get profileAgeRange;

  /// Yaş bandı adı: 1–3 yaş.
  ///
  /// In tr, this message translates to:
  /// **'Ebeveyn Eşliğinde (1–3)'**
  String get ageBandGuided;

  /// Yaş bandı adı: 4–6 yaş.
  ///
  /// In tr, this message translates to:
  /// **'Fidan (4–6)'**
  String get ageBandFidan;

  /// Yaş bandı adı: 7–10 yaş.
  ///
  /// In tr, this message translates to:
  /// **'Filiz (7–10)'**
  String get ageBandFiliz;

  /// Yaş bandı adı: 11–14 yaş.
  ///
  /// In tr, this message translates to:
  /// **'Genç (11–14)'**
  String get ageBandGenc;

  /// Yaş bandı adı: 15 yaş ve üstü.
  ///
  /// In tr, this message translates to:
  /// **'Yetişkin (15+)'**
  String get ageBandYetiskin;

  /// Yaş yazıldıkça görünen bant bilgisi.
  ///
  /// In tr, this message translates to:
  /// **'{band} · yaşına göre'**
  String profileBandByAge(String band);

  /// Bant bilgisi (siz dili).
  ///
  /// In tr, this message translates to:
  /// **'{band} · yaşa göre'**
  String profileBandByAgeFormal(String band);

  /// Tema adı: Oyun.
  ///
  /// In tr, this message translates to:
  /// **'Oyun'**
  String get themeNameOyun;

  /// Tema adı: Cam.
  ///
  /// In tr, this message translates to:
  /// **'Cam'**
  String get themeNameCam;

  /// Tema adı: Modern.
  ///
  /// In tr, this message translates to:
  /// **'Modern'**
  String get themeNameModern;

  /// Yaşa göre seçilecek temayı gösteren çip.
  ///
  /// In tr, this message translates to:
  /// **'{theme} teması'**
  String profileThemeChip(String theme);

  /// Yaş yazılmadığında tema çipi.
  ///
  /// In tr, this message translates to:
  /// **'Tema yaşına göre'**
  String get profileThemeUnknown;

  /// 1–3 yaş (Ebeveyn Eşliğinde) bandında görünen not.
  ///
  /// In tr, this message translates to:
  /// **'Bir büyükle birlikte kullanılır.'**
  String get profileGuidedNote;

  /// Yapay zekâ avatarı satırı (Cam). Dal 1'de devre dışı.
  ///
  /// In tr, this message translates to:
  /// **'Kendini anlat, yapay zekâ sana uygun avatarı hazırlasın'**
  String get profileAiAvatar;

  /// Yapay zekâ avatarı satırı (Oyun). Dal 1'de devre dışı.
  ///
  /// In tr, this message translates to:
  /// **'Kendini anlat, yapay zekâ avatarını hazırlasın'**
  String get profileAiAvatarOyun;

  /// Yapay zekâ avatarı satırının başlığı (Modern).
  ///
  /// In tr, this message translates to:
  /// **'Yapay zekâ ile avatar'**
  String get profileAiAvatarTitleFormal;

  /// Yapay zekâ avatarı satırının açıklaması (Modern).
  ///
  /// In tr, this message translates to:
  /// **'Kendinizi anlatın, size uygun avatar hazırlansın'**
  String get profileAiAvatarFormal;

  /// Henüz açılmamış özelliğin rozeti.
  ///
  /// In tr, this message translates to:
  /// **'Yakında'**
  String get comingSoon;

  /// Devre dışı özelliğin ekran okuyucu etiketi.
  ///
  /// In tr, this message translates to:
  /// **'{feature}, yakında'**
  String comingSoonLabel(String feature);

  /// Seçili avatarın adı (Modern).
  ///
  /// In tr, this message translates to:
  /// **'Seçilen: {name}'**
  String profileSelectedAvatar(String name);

  /// Profili kaydedip ana ekrana geçen düğme.
  ///
  /// In tr, this message translates to:
  /// **'Başla'**
  String get profileStart;

  /// Profil kaydı başarısız olunca.
  ///
  /// In tr, this message translates to:
  /// **'Profil kaydedilemedi. Tekrar dene.'**
  String get profileSaveError;

  /// Profil düzenlemede avatar kaydedilirken kayıt, ekran açıldıktan sonra başka yerde değişmişse gösterilen kısa ileti; ekran güncel profili yükler.
  ///
  /// In tr, this message translates to:
  /// **'Avatar başka bir yerde değişti. Yeniden seç.'**
  String get profileAvatarConflict;

  /// Ana ekranda uygulama adının altındaki alt başlık (temaya göre büyük harfle yazılır).
  ///
  /// In tr, this message translates to:
  /// **'Bilgi yarışması'**
  String get homeTagline;

  /// Cam ana ekranında uygulama adının Arapça karşılığı (Tarîku'l-ilm, 'İlim yolu'). Ayet değildir.
  ///
  /// In tr, this message translates to:
  /// **'طريق العلم'**
  String get homeArabicTitle;

  /// Gün serisi rozeti. Veri yoksa 'Seri 0'.
  ///
  /// In tr, this message translates to:
  /// **'{count, plural, =0{Seri 0} other{{count} gün seri}}'**
  String homeStreak(int count);

  /// Günlük hedef (Cam ve Modern).
  ///
  /// In tr, this message translates to:
  /// **'Bugün {done}/{goal} tur'**
  String homeDailyGoal(int done, int goal);

  /// Günlük hedef (Oyun).
  ///
  /// In tr, this message translates to:
  /// **'Günlük hedef {done}/{goal}'**
  String homeDailyGoalOyun(int done, int goal);

  /// Ana ekrandaki ayarlar özet düğmesinin üst satırı.
  ///
  /// In tr, this message translates to:
  /// **'Yarışma ayarları'**
  String get homeSettingsTitle;

  /// Ayarların özeti. Örnek: Karışık · Orta · 10 soru.
  ///
  /// In tr, this message translates to:
  /// **'{topics} · {difficulty} · {count} soru'**
  String homeSettingsSummary(String topics, String difficulty, int count);

  /// Modern ana ekranında ayarlar satırının bağlantısı.
  ///
  /// In tr, this message translates to:
  /// **'Değiştir'**
  String get homeSettingsChange;

  /// Ayarlar düğmesinin ekran okuyucu etiketi.
  ///
  /// In tr, this message translates to:
  /// **'Yarışma ayarları: {summary}'**
  String homeSettingsLabel(String summary);

  /// Büyük yuvarlak başlat düğmesi (Oyun ve Cam'da büyük harfle yazılır).
  ///
  /// In tr, this message translates to:
  /// **'Başlat'**
  String get homeStart;

  /// Başlat düğmesinin alt satırı (süreli kipte).
  ///
  /// In tr, this message translates to:
  /// **'{count} soru · yaklaşık {minutes} dk'**
  String homeStartSubtitle(int count, int minutes);

  /// Başlat düğmesinin alt satırı (süresiz kipte).
  ///
  /// In tr, this message translates to:
  /// **'{count} soru · süresiz'**
  String homeStartSubtitleUntimed(int count);

  /// Seçili ayarlarda hiç soru yokken Başlat yerine görünür.
  ///
  /// In tr, this message translates to:
  /// **'Bu seçimde soru yok. Ayarlardan konuları ya da zorluğu değiştir.'**
  String get homeNoQuestions;

  /// Hiç soru yokken (siz dili).
  ///
  /// In tr, this message translates to:
  /// **'Bu seçimde soru yok. Ayarlardan konuları ya da zorluğu değiştirin.'**
  String get homeNoQuestionsFormal;

  /// Akıllı Rehber komut çubuğunun örneği (Cam).
  ///
  /// In tr, this message translates to:
  /// **'Örn. “Namazdan 20 soru sor”'**
  String get homeAssistantHint;

  /// Akıllı Rehber komut çubuğunun örneği (Oyun).
  ///
  /// In tr, this message translates to:
  /// **'“Namazdan 20 soru sor” de!'**
  String get homeAssistantHintOyun;

  /// Akıllı Rehber komut çubuğunun örneği (Modern).
  ///
  /// In tr, this message translates to:
  /// **'Örn. “Zekât ve oruçtan 20 zor soru”'**
  String get homeAssistantHintFormal;

  /// Komut çubuğunun ekran okuyucu etiketi.
  ///
  /// In tr, this message translates to:
  /// **'Akıllı Rehber\'i aç'**
  String get homeAssistantLabel;

  /// Ana ekrandaki profil düğmesinin ekran okuyucu etiketi.
  ///
  /// In tr, this message translates to:
  /// **'Profil: {name}'**
  String homeProfileLabel(String name);

  /// Kupa düğmesinin ekran okuyucu etiketi.
  ///
  /// In tr, this message translates to:
  /// **'Sıralama'**
  String get homeLeaderboardLabel;

  /// Modern ana ekran selamı (05–11).
  ///
  /// In tr, this message translates to:
  /// **'Hayırlı sabahlar,'**
  String get greetingMorning;

  /// Modern ana ekran selamı (11–17).
  ///
  /// In tr, this message translates to:
  /// **'İyi günler,'**
  String get greetingDay;

  /// Modern ana ekran selamı (17–05).
  ///
  /// In tr, this message translates to:
  /// **'Hayırlı akşamlar,'**
  String get greetingEvening;

  /// Konu seçimi: bütün konular karışık.
  ///
  /// In tr, this message translates to:
  /// **'Karışık'**
  String get topicsMixed;

  /// Birden çok konu seçiliyken özet.
  ///
  /// In tr, this message translates to:
  /// **'{count} konu'**
  String topicsCount(int count);

  /// Zorluk: kolay.
  ///
  /// In tr, this message translates to:
  /// **'Kolay'**
  String get difficultyEasy;

  /// Zorluk: orta.
  ///
  /// In tr, this message translates to:
  /// **'Orta'**
  String get difficultyMedium;

  /// Zorluk: zor.
  ///
  /// In tr, this message translates to:
  /// **'Zor'**
  String get difficultyHard;

  /// Zorluk: karışık (her zorluktan).
  ///
  /// In tr, this message translates to:
  /// **'Karışık'**
  String get difficultyMixed;

  /// Süre kipi: klasik (10 saniye).
  ///
  /// In tr, this message translates to:
  /// **'10 sn'**
  String get modeClassic;

  /// Süre kipi: rahat (20 saniye).
  ///
  /// In tr, this message translates to:
  /// **'20 sn'**
  String get modeRelaxed;

  /// Süre kipi: süresiz.
  ///
  /// In tr, this message translates to:
  /// **'Süresiz'**
  String get modeUntimed;

  /// Ayarlar ekranının başlığı (Cam, Modern).
  ///
  /// In tr, this message translates to:
  /// **'Yarışma ayarları'**
  String get settingsTitle;

  /// Ayarlar ekranının başlığı (Oyun).
  ///
  /// In tr, this message translates to:
  /// **'Ayarlar'**
  String get settingsTitleOyun;

  /// 'Bu tur için' kipinde ayarlar ekranının başlığı.
  ///
  /// In tr, this message translates to:
  /// **'Bu tur için'**
  String get settingsThisRoundTitle;

  /// 'Bu tur için' kipinin açıklaması.
  ///
  /// In tr, this message translates to:
  /// **'Değişiklikler yalnızca bu tur için geçerli; kayıtlı ayarların değişmez.'**
  String get settingsThisRoundNote;

  /// 'Bu tur için' kipinin açıklaması (siz dili).
  ///
  /// In tr, this message translates to:
  /// **'Değişiklikler yalnızca bu tur için geçerli; kayıtlı ayarlarınız değişmez.'**
  String get settingsThisRoundNoteFormal;

  /// Geri düğmesinin ekran okuyucu etiketi.
  ///
  /// In tr, this message translates to:
  /// **'Geri'**
  String get settingsBack;

  /// Ayarları yaşa göre varsayılanlara döndüren bağlantı.
  ///
  /// In tr, this message translates to:
  /// **'Sıfırla'**
  String get settingsReset;

  /// Konular bölümünün başlığı (Cam ve Modern'de büyük harfle yazılır).
  ///
  /// In tr, this message translates to:
  /// **'Konular'**
  String get settingsTopics;

  /// Bütün konuları seçen düğme (Cam, Modern).
  ///
  /// In tr, this message translates to:
  /// **'Karışık (tüm konular)'**
  String get settingsMixedAll;

  /// Konu arama düğmesinin ve alanının etiketi.
  ///
  /// In tr, this message translates to:
  /// **'Konu ara'**
  String get settingsSearch;

  /// Konu arama alanının ipucu.
  ///
  /// In tr, this message translates to:
  /// **'Örn. oruç'**
  String get settingsSearchHint;

  /// Aramada sonuç yokken.
  ///
  /// In tr, this message translates to:
  /// **'Eşleşen konu yok.'**
  String get settingsSearchEmpty;

  /// Karışık seçiliyken konu bölümünün altındaki özet.
  ///
  /// In tr, this message translates to:
  /// **'Tüm konulardan karışık sorular gelir.'**
  String get settingsMixedSummary;

  /// Seçili konuların özeti.
  ///
  /// In tr, this message translates to:
  /// **'Seçili: {topics}'**
  String settingsSelectedSummary(String topics);

  /// Konu grubu sekmesinin ekran okuyucu etiketi (seçim varsa).
  ///
  /// In tr, this message translates to:
  /// **'{group}, {count} seçili'**
  String settingsTopicGroupCount(String group, int count);

  /// Zorluk satırının başlığı.
  ///
  /// In tr, this message translates to:
  /// **'Zorluk'**
  String get settingsDifficulty;

  /// Zorluk satırının açıklaması.
  ///
  /// In tr, this message translates to:
  /// **'Her soru en fazla 100 puan'**
  String get settingsDifficultyNote;

  /// Soru sayısı satırının başlığı.
  ///
  /// In tr, this message translates to:
  /// **'Soru sayısı'**
  String get settingsCount;

  /// Soru sayısı satırının açıklaması.
  ///
  /// In tr, this message translates to:
  /// **'5\'er artar, en çok 50'**
  String get settingsCountNote;

  /// Süre satırının başlığı.
  ///
  /// In tr, this message translates to:
  /// **'Süre'**
  String get settingsTime;

  /// Süresiz kip seçiliyken görünen not.
  ///
  /// In tr, this message translates to:
  /// **'Sıralamaya girmez'**
  String get settingsUntimedNote;

  /// 10 yaş ve altında okuma süresi bilgisi: süre soru ve şıkların uzunluğundan hesaplanır (3–20 sn), Hazırım ile erken geçilir.
  ///
  /// In tr, this message translates to:
  /// **'Şıklar, soruyu okuman için uzunluğuna göre birkaç saniye sonra açılır; hazırsan Hazırım\'a dokun.'**
  String get settingsReadingNote;

  /// Eksi puan anahtarının başlığı (13 yaş ve üstü).
  ///
  /// In tr, this message translates to:
  /// **'Yanlışa eksi puan'**
  String get settingsPenalty;

  /// Eksi puan anahtarının açıklaması.
  ///
  /// In tr, this message translates to:
  /// **'Yanlış cevap puanını düşürür'**
  String get settingsPenaltyNote;

  /// Hatırla anahtarının başlığı.
  ///
  /// In tr, this message translates to:
  /// **'Bu ayarları hatırla'**
  String get settingsRemember;

  /// Ayarları kaydeden düğme.
  ///
  /// In tr, this message translates to:
  /// **'Kaydet'**
  String get settingsSave;

  /// 'Bu tur için' kipinde ayarları yalnızca o tura uygulayan düğme.
  ///
  /// In tr, this message translates to:
  /// **'Bu turda kullan'**
  String get settingsApplyThisRound;

  /// İstenenden az soru varken.
  ///
  /// In tr, this message translates to:
  /// **'{requested} soru istedin; bu seçimde {available} soru var.'**
  String fewQuestionsNote(int requested, int available);

  /// İstenenden az soru varken (siz dili).
  ///
  /// In tr, this message translates to:
  /// **'{requested} soru istediniz; bu seçimde {available} soru var.'**
  String fewQuestionsNoteFormal(int requested, int available);

  /// Az soru varken başlat düğmesi.
  ///
  /// In tr, this message translates to:
  /// **'{available} soruyla başla'**
  String fewQuestionsStart(int available);

  /// Az soru onayının başlığı.
  ///
  /// In tr, this message translates to:
  /// **'Az soru var'**
  String get fewQuestionsTitle;

  /// İletişim kutusunu kapatan düğme.
  ///
  /// In tr, this message translates to:
  /// **'Vazgeç'**
  String get cancel;

  /// Hiç soru yokken kart başlığı.
  ///
  /// In tr, this message translates to:
  /// **'Bu seçimde soru yok'**
  String get noQuestionsTitle;

  /// Seviyeye uygun olmayan konu çıkarıldığında. Örnek: Sözler 11 yaş ve üstü için.
  ///
  /// In tr, this message translates to:
  /// **'{topics} {age} yaş ve üstü için.'**
  String levelFilteredNote(String topics, int age);

  /// Aynı gruptan seviyeye uygun konu önerisi.
  ///
  /// In tr, this message translates to:
  /// **'{topics} önerilir.'**
  String levelSuggestion(String topics);

  /// Rehber kartında kayıtlı ayardan gelen alanlar için not.
  ///
  /// In tr, this message translates to:
  /// **'Belirtmediğin alanlar kayıtlı ayarından geldi.'**
  String get fromSavedSettingNote;

  /// Kayıtlı ayar notu (siz dili).
  ///
  /// In tr, this message translates to:
  /// **'Belirtmediğiniz alanlar kayıtlı ayarınızdan geldi.'**
  String get fromSavedSettingNoteFormal;

  /// Ayrıştırıcı sayıyı geçerli değere çektiğinde.
  ///
  /// In tr, this message translates to:
  /// **'{requested} soru olmaz; {adjusted} soru hazırlandı (10–50 arası, 5\'er).'**
  String countAdjustedNote(int requested, int adjusted);

  /// Yanlış tekrarı istenip geçmiş boşken (A5).
  ///
  /// In tr, this message translates to:
  /// **'Tekrar edilecek yanlışın yok.'**
  String get reviewEmpty;

  /// Rehber alt sayfasındaki sabit kapsam notu. Fetva reddi yalnızca tanınan kalıplar için garanti edilir; bu not bu yüzden her zaman görünür.
  ///
  /// In tr, this message translates to:
  /// **'Akıllı Rehber yalnızca yarışma hazırlar; dini sorulara cevap vermez. Dini soruların için bir hocaya veya Diyanet İşleri Başkanlığı\'nın resmî kanallarına danışabilirsin.'**
  String get assistantScopeNote;

  /// Ebeveyn kapısının başlığı.
  ///
  /// In tr, this message translates to:
  /// **'Bir büyüğün onayı gerekiyor'**
  String get parentGateTitle;

  /// Ebeveyn kapısının açıklaması.
  ///
  /// In tr, this message translates to:
  /// **'Devam etmek için aşağıdaki işlemi bir büyüğün çözmesi gerekiyor.'**
  String get parentGateBody;

  /// Ebeveyn kapısının yazıyla sorulan çarpması. Sayılar yazıyla gelir.
  ///
  /// In tr, this message translates to:
  /// **'{left} çarpı {right} kaç eder?'**
  String parentGateQuestion(String left, String right);

  /// Ebeveyn kapısı cevap alanı.
  ///
  /// In tr, this message translates to:
  /// **'Cevap'**
  String get parentGateAnswerLabel;

  /// Ebeveyn kapısını onaylayan düğme.
  ///
  /// In tr, this message translates to:
  /// **'Onayla'**
  String get parentGateConfirm;

  /// Yanlış cevaptan sonra.
  ///
  /// In tr, this message translates to:
  /// **'Cevap yanlış. Tekrar deneyin.'**
  String get parentGateWrong;

  /// 3 yanlıştan sonra bekleme.
  ///
  /// In tr, this message translates to:
  /// **'Çok fazla yanlış deneme. {seconds} saniye bekleyin.'**
  String parentGateLocked(int seconds);

  /// Kapının nedeni: yeni profil.
  ///
  /// In tr, this message translates to:
  /// **'Yeni profil eklemek için'**
  String get parentGateReasonNewProfile;

  /// Kapının nedeni: silme.
  ///
  /// In tr, this message translates to:
  /// **'Profili silmek için'**
  String get parentGateReasonDelete;

  /// Kapının nedeni: yaş düzenleme.
  ///
  /// In tr, this message translates to:
  /// **'Yaşı değiştirmek için'**
  String get parentGateReasonAge;

  /// Kapının nedeni: başka bir profile geçiş.
  ///
  /// In tr, this message translates to:
  /// **'Profil değiştirmek için'**
  String get parentGateReasonSwitch;

  /// Profil > Görünüm başlığı.
  ///
  /// In tr, this message translates to:
  /// **'Görünüm'**
  String get appearanceTitle;

  /// Tema seçimi başlığı.
  ///
  /// In tr, this message translates to:
  /// **'Tema'**
  String get appearanceTheme;

  /// Tema seçeneği: yaşa göre.
  ///
  /// In tr, this message translates to:
  /// **'Otomatik (yaşa göre)'**
  String get themeAuto;

  /// Görsel kalite seçimi başlığı.
  ///
  /// In tr, this message translates to:
  /// **'Görsel kalite'**
  String get appearanceQuality;

  /// Görsel kalite: cihazın performansına göre.
  ///
  /// In tr, this message translates to:
  /// **'Otomatik'**
  String get qualityAuto;

  /// Otomatik görsel kalitenin açıklaması; o an seçilmiş kademe.
  ///
  /// In tr, this message translates to:
  /// **'Bu cihazın performansına göre seçilir. Şu an: {quality}.'**
  String qualityAutoNote(String quality);

  /// Profil sekmesindeki Görünüm özetinde Otomatik kalite ve o anki kademe.
  ///
  /// In tr, this message translates to:
  /// **'Otomatik ({quality})'**
  String qualityAutoSummary(String quality);

  /// Görsel kalite: Yüksek.
  ///
  /// In tr, this message translates to:
  /// **'Yüksek'**
  String get qualityHigh;

  /// Yüksek kalitenin açıklaması.
  ///
  /// In tr, this message translates to:
  /// **'En iyi görüntü; güçlü cihazlar içindir. Takılma olursa Otomatik’i seç.'**
  String get qualityHighNote;

  /// Yüksek kalitenin açıklaması (Modern, siz dili).
  ///
  /// In tr, this message translates to:
  /// **'En iyi görüntü; güçlü cihazlar içindir. Takılma olursa Otomatik’i seçin.'**
  String get qualityHighNoteFormal;

  /// Görsel kalite: Dengeli.
  ///
  /// In tr, this message translates to:
  /// **'Dengeli'**
  String get qualityBalanced;

  /// Dengeli kalitenin açıklaması.
  ///
  /// In tr, this message translates to:
  /// **'Cam temasında bulanıklık yok, yarı saydam cam; hareketli zemin.'**
  String get qualityBalancedNote;

  /// Görsel kalite: Pil dostu.
  ///
  /// In tr, this message translates to:
  /// **'Pil dostu'**
  String get qualityBatterySaver;

  /// Pil dostu kalitenin açıklaması.
  ///
  /// In tr, this message translates to:
  /// **'Bulanıklık yok, sabit zemin; döngüsel hareketler durur.'**
  String get qualityBatterySaverNote;

  /// Modern ana ekran istatistiği: seri sayısının altındaki birim.
  ///
  /// In tr, this message translates to:
  /// **'gün seri'**
  String get homeStatStreakUnit;

  /// Modern ana ekran istatistiği: bugün tamamlanan tur / hedef.
  ///
  /// In tr, this message translates to:
  /// **'{done}/{goal}'**
  String homeStatToday(int done, int goal);

  /// Modern ana ekran istatistiği: günlük hedefin altındaki birim.
  ///
  /// In tr, this message translates to:
  /// **'bugün tur'**
  String get homeStatTodayUnit;

  /// Ebeveyn kapısı: sayının onlar basamağı yazıyla (1–9 → on…doksan). Değer rakam olarak metindir.
  ///
  /// In tr, this message translates to:
  /// **'{tens, select, 1{on} 2{yirmi} 3{otuz} 4{kırk} 5{elli} 6{altmış} 7{yetmiş} 8{seksen} 9{doksan} other{}}'**
  String parentGateNumberTens(String tens);

  /// Ebeveyn kapısı: sayının birler basamağı yazıyla (1–9).
  ///
  /// In tr, this message translates to:
  /// **'{ones, select, 1{bir} 2{iki} 3{üç} 4{dört} 5{beş} 6{altı} 7{yedi} 8{sekiz} 9{dokuz} other{}}'**
  String parentGateNumberOnes(String ones);

  /// Ebeveyn kapısı cevap alanının altındaki ipucu.
  ///
  /// In tr, this message translates to:
  /// **'Cevabı rakamla yazın.'**
  String get parentGateAnswerHint;

  /// Yanlış cevaptan sonra kalan deneme.
  ///
  /// In tr, this message translates to:
  /// **'{count, plural, =1{Bir deneme hakkı kaldı.} other{{count} deneme hakkı kaldı.}}'**
  String parentGateAttemptsLeft(int count);

  /// Bekleme sırasında açıklama.
  ///
  /// In tr, this message translates to:
  /// **'Bekleme bitince yeni bir soru gelir.'**
  String get parentGateLockedNote;

  /// Profil sekmesinin başlığı.
  ///
  /// In tr, this message translates to:
  /// **'Profil'**
  String get profileTabTitle;

  /// Profil listesinin başlığı.
  ///
  /// In tr, this message translates to:
  /// **'Bu cihazdaki profiller'**
  String get profileListTitle;

  /// Etkin profili gösteren etiket.
  ///
  /// In tr, this message translates to:
  /// **'Şu an açık'**
  String get profileCurrent;

  /// Profil satırındaki yaş.
  ///
  /// In tr, this message translates to:
  /// **'{age} yaş'**
  String profileAgeYears(int age);

  /// Profil kartında yaş bandı ve yaş.
  ///
  /// In tr, this message translates to:
  /// **'{band} · {age} yaş'**
  String profileBandAndAge(String band, int age);

  /// Profil satırının ekran okuyucu etiketi.
  ///
  /// In tr, this message translates to:
  /// **'{name} profiline geç'**
  String profileSwitchLabel(String name);

  /// Yeni profil düğmesi (ebeveyn kapısından geçer).
  ///
  /// In tr, this message translates to:
  /// **'Yeni profil ekle'**
  String get profileAdd;

  /// Yeni profil düğmesinin altındaki not.
  ///
  /// In tr, this message translates to:
  /// **'Profil eklemek ve değiştirmek için bir büyüğün onayı gerekir.'**
  String get profileAddNote;

  /// Profili düzenle düğmesi.
  ///
  /// In tr, this message translates to:
  /// **'Düzenle'**
  String get profileEdit;

  /// Düzenle düğmesinin ekran okuyucu etiketi.
  ///
  /// In tr, this message translates to:
  /// **'{name} profilini düzenle'**
  String profileEditLabel(String name);

  /// Profil düzenleme ekranının başlığı.
  ///
  /// In tr, this message translates to:
  /// **'Profili düzenle'**
  String get profileEditTitle;

  /// Profil düzenlemesini kaydeder.
  ///
  /// In tr, this message translates to:
  /// **'Kaydet'**
  String get profileEditSave;

  /// Düzenleme ekranında kilitli yaşın notu.
  ///
  /// In tr, this message translates to:
  /// **'Yaşı değiştirmek için bir büyüğün onayı gerekir.'**
  String get profileAgeLockedNote;

  /// Yaşı düzenlemeyi açan düğme (kapılı).
  ///
  /// In tr, this message translates to:
  /// **'Yaşı değiştir'**
  String get profileAgeChange;

  /// Düzenleme ekranında kilitli yaş.
  ///
  /// In tr, this message translates to:
  /// **'Yaş: {age}'**
  String profileAgeValue(int age);

  /// Profil silme düğmesi (kapılı).
  ///
  /// In tr, this message translates to:
  /// **'Profili sil'**
  String get profileDelete;

  /// Silme onayı başlığı.
  ///
  /// In tr, this message translates to:
  /// **'Profil silinsin mi?'**
  String get profileDeleteTitle;

  /// Silme onayı metni. "Kalıcı/kesin" denmez.
  ///
  /// In tr, this message translates to:
  /// **'{name} profili ve bu profile ait tur kayıtları bu cihazdaki veritabanından kaldırılır.'**
  String profileDeleteBody(String name);

  /// Silmeyi onaylayan düğme.
  ///
  /// In tr, this message translates to:
  /// **'Sil'**
  String get profileDeleteConfirm;

  /// Profil ekranlarında geri düğmesi.
  ///
  /// In tr, this message translates to:
  /// **'Geri'**
  String get profileBack;

  /// Kapıdan sonra açılan profil oluşturmadan dönme.
  ///
  /// In tr, this message translates to:
  /// **'Vazgeç'**
  String get profileNewBack;

  /// Profil sekmesindeki Görünüm satırının özeti.
  ///
  /// In tr, this message translates to:
  /// **'{theme} · {quality}'**
  String appearanceSummary(String theme, String quality);

  /// Görünüm: tema bölümünün notu.
  ///
  /// In tr, this message translates to:
  /// **'Yalnızca bu profil için.'**
  String get appearanceThemeNote;

  /// Otomatik temada yaşa göre seçilen tema.
  ///
  /// In tr, this message translates to:
  /// **'Şu an: {theme}'**
  String appearanceAutoNow(String theme);

  /// Görünüm: görsel kalite bölümünün notu.
  ///
  /// In tr, this message translates to:
  /// **'Bu cihazdaki bütün profiller için.'**
  String get appearanceQualityNote;

  /// Tema seçeneği açıklaması: Oyun.
  ///
  /// In tr, this message translates to:
  /// **'Renkli, oyunlu görünüm.'**
  String get appearanceThemeOyunNote;

  /// Tema seçeneği açıklaması: Cam.
  ///
  /// In tr, this message translates to:
  /// **'Buzlu cam görünümü; gece veya gündüz.'**
  String get appearanceThemeCamNote;

  /// Tema seçeneği açıklaması: Modern.
  ///
  /// In tr, this message translates to:
  /// **'Sade, okunaklı görünüm.'**
  String get appearanceThemeModernNote;

  /// Rehber kartı: karışık konular satırı.
  ///
  /// In tr, this message translates to:
  /// **'Karışık (tüm konular)'**
  String get readyTopicsMixed;

  /// Rehber kartı mod satırı: klasik.
  ///
  /// In tr, this message translates to:
  /// **'Klasik · 10 sn'**
  String get readyModeClassic;

  /// Rehber kartı mod satırı: rahat.
  ///
  /// In tr, this message translates to:
  /// **'Rahat · 20 sn'**
  String get readyModeRelaxed;

  /// Rehber kartı mod satırı: süresiz.
  ///
  /// In tr, this message translates to:
  /// **'Süresiz'**
  String get readyModeUntimed;

  /// Rehber kartı: süresiz kip notu.
  ///
  /// In tr, this message translates to:
  /// **'Süresiz turlar sıralamaya girmez.'**
  String get readyUntimedNote;

  /// Rehber örnek çipi (tuvaldeki gibi).
  ///
  /// In tr, this message translates to:
  /// **'Namazdan 20 soru'**
  String get assistantChipNamaz;

  /// Çipe dokununca gönderilen komut.
  ///
  /// In tr, this message translates to:
  /// **'Bana namazdan 20 soru sor.'**
  String get assistantChipNamazCommand;

  /// Rehber örnek çipi.
  ///
  /// In tr, this message translates to:
  /// **'Kur’an ve hadis'**
  String get assistantChipKuranHadis;

  /// Çipe dokununca gönderilen komut.
  ///
  /// In tr, this message translates to:
  /// **'Kur’an ve hadis karışık bir yarışma başlat.'**
  String get assistantChipKuranHadisCommand;

  /// Rehber örnek çipi.
  ///
  /// In tr, this message translates to:
  /// **'Zor · 30 soru'**
  String get assistantChipHard;

  /// Çipe dokununca gönderilen komut.
  ///
  /// In tr, this message translates to:
  /// **'Zor seviyede 30 soruluk yarışma oluştur.'**
  String get assistantChipHardCommand;

  /// Rehber örnek çipi.
  ///
  /// In tr, this message translates to:
  /// **'Oruç · kolay'**
  String get assistantChipOruc;

  /// Çipe dokununca gönderilen komut.
  ///
  /// In tr, this message translates to:
  /// **'Oruçtan kolay 10 soru sor.'**
  String get assistantChipOrucCommand;

  /// Anlaşılamadı kartındaki örnek istek.
  ///
  /// In tr, this message translates to:
  /// **'Bana namazdan 20 soru sor.'**
  String get assistantTryNamaz;

  /// Anlaşılamadı kartındaki örnek istek.
  ///
  /// In tr, this message translates to:
  /// **'Zor seviyede 30 soru.'**
  String get assistantTryHard;

  /// Anlaşılamadı kartındaki örnek istek.
  ///
  /// In tr, this message translates to:
  /// **'Karışık 10 soru sor.'**
  String get assistantTryMixed;

  /// Önerilen konu için gönderilen komut.
  ///
  /// In tr, this message translates to:
  /// **'{topic} konusundan {count} soru sor.'**
  String assistantTopicCommand(String topic, int count);

  /// Konu önerisi düğmesi (bilgi sorusu reddi, soru yok kartı).
  ///
  /// In tr, this message translates to:
  /// **'{topic} · {count} soru'**
  String assistantSuggestTopic(String topic, int count);

  /// Konu belirsizken öneri düğmesi.
  ///
  /// In tr, this message translates to:
  /// **'Karışık · {count} soru'**
  String assistantSuggestMixed(int count);

  /// Yanlış tekrarı bilgisinin başlığı (kart değildir).
  ///
  /// In tr, this message translates to:
  /// **'Yanlışlarını tekrar'**
  String get assistantReviewTitle;

  /// Alt sayfanın ekran okuyucu adı.
  ///
  /// In tr, this message translates to:
  /// **'Akıllı Rehber'**
  String get assistantSheetLabel;

  /// assistantScopeNote'un "siz" dili (Modern).
  ///
  /// In tr, this message translates to:
  /// **'Akıllı Rehber yalnızca yarışma hazırlar; dini sorulara cevap vermez. Dini sorularınız için bir hocaya veya Diyanet İşleri Başkanlığı\'nın resmî kanallarına danışabilirsiniz.'**
  String get assistantScopeNoteFormal;

  /// reviewEmpty'nin "siz" dili (Modern).
  ///
  /// In tr, this message translates to:
  /// **'Tekrar edilecek yanlışınız yok.'**
  String get reviewEmptyFormal;

  /// assistantReviewTitle'ın "siz" dili (Modern; tuvaldeki başlık).
  ///
  /// In tr, this message translates to:
  /// **'Yanlışlarınızı tekrar'**
  String get assistantReviewTitleFormal;

  /// Rehber komutu beklenmeyen bir hatayla çözemediğinde başlık. Hata ayrıntısı gösterilmez.
  ///
  /// In tr, this message translates to:
  /// **'Bir sorun oldu'**
  String get assistantErrorTitle;

  /// Rehber hata metni.
  ///
  /// In tr, this message translates to:
  /// **'Yarışmayı şu an hazırlayamadım. Biraz sonra yeniden dene.'**
  String get assistantErrorBody;

  /// Rehber hata metninin "siz" dili (Modern).
  ///
  /// In tr, this message translates to:
  /// **'Yarışmayı şu an hazırlayamadım. Biraz sonra yeniden deneyin.'**
  String get assistantErrorBodyFormal;

  /// Rehber hata bilgisindeki düğme: aynı komutu yeniden çözer.
  ///
  /// In tr, this message translates to:
  /// **'Yeniden dene'**
  String get assistantErrorRetry;

  /// Rehber kartının altındaki not (Oyun ve Cam). Yalnız çevrimiçi anlama açık yetişkin profilde, komut yazanın 18 yaşından küçük olduğunu söylediğinde ("8 yaşındayım", "3. sınıftayım") görünür: istek sunucuya gönderilmedi, cihazda anlaşıldı. Hiçbir şey kaydedilmez (ADR 0023 Çocuk işareti).
  ///
  /// In tr, this message translates to:
  /// **'Bu istek cihazında anlaşıldı. Çocuklar için ayrı bir profil açabilirsin.'**
  String get assistantChildSignalNote;

  /// assistantChildSignalNote'un "siz" dili (Modern).
  ///
  /// In tr, this message translates to:
  /// **'Bu istek cihazınızda anlaşıldı. Çocuklar için ayrı bir profil açabilirsiniz.'**
  String get assistantChildSignalNoteFormal;

  /// Soru sayısı adımlayıcısının azalt düğmesinin ekran okuyucu adı.
  ///
  /// In tr, this message translates to:
  /// **'Soru sayısını azalt'**
  String get settingsCountDecrease;

  /// Soru sayısı adımlayıcısının artır düğmesinin ekran okuyucu adı.
  ///
  /// In tr, this message translates to:
  /// **'Soru sayısını artır'**
  String get settingsCountIncrease;

  /// ageBandGuided'ın ekran okuyucu biçimi (parantez ve tire okunmaz).
  ///
  /// In tr, this message translates to:
  /// **'Ebeveyn Eşliğinde, 1 ile 3 yaş'**
  String get ageBandGuidedSpoken;

  /// ageBandFidan'ın ekran okuyucu biçimi.
  ///
  /// In tr, this message translates to:
  /// **'Fidan, 4 ile 6 yaş'**
  String get ageBandFidanSpoken;

  /// ageBandFiliz'in ekran okuyucu biçimi.
  ///
  /// In tr, this message translates to:
  /// **'Filiz, 7 ile 10 yaş'**
  String get ageBandFilizSpoken;

  /// ageBandGenc'in ekran okuyucu biçimi.
  ///
  /// In tr, this message translates to:
  /// **'Genç, 11 ile 14 yaş'**
  String get ageBandGencSpoken;

  /// ageBandYetiskin'in ekran okuyucu biçimi.
  ///
  /// In tr, this message translates to:
  /// **'Yetişkin, 15 yaş ve üstü'**
  String get ageBandYetiskinSpoken;

  /// Profil seçme, silme, görünüm ayarı gibi bir işlem beklenmeyen hatayla bitince kısa bildirim. Hata ayrıntısı gösterilmez.
  ///
  /// In tr, this message translates to:
  /// **'İşlem tamamlanamadı. Tekrar dene.'**
  String get actionError;

  /// actionError'ın "siz" dili (Modern).
  ///
  /// In tr, this message translates to:
  /// **'İşlem tamamlanamadı. Tekrar deneyin.'**
  String get actionErrorFormal;

  /// Görünüm bölümü başlığı: Cam temasının gece/gündüz seçimi. Yalnızca tema Cam iken görünür.
  ///
  /// In tr, this message translates to:
  /// **'Cam görünümü'**
  String get appearanceCam;

  /// Cam görünümü seçeneği: cihazın açık/koyu ayarı.
  ///
  /// In tr, this message translates to:
  /// **'Cihaza uy'**
  String get camAppearanceSystem;

  /// Cihaza uy seçeneğinde cihazın şu anki ayarı (Gece ya da Gündüz).
  ///
  /// In tr, this message translates to:
  /// **'Şu an: {mode}'**
  String camAppearanceSystemNote(String mode);

  /// Cam görünümü seçeneği: koyu.
  ///
  /// In tr, this message translates to:
  /// **'Gece'**
  String get camAppearanceNight;

  /// Cam görünümü seçeneği: açık.
  ///
  /// In tr, this message translates to:
  /// **'Gündüz'**
  String get camAppearanceDay;

  /// Görünüm bölümü başlığı.
  ///
  /// In tr, this message translates to:
  /// **'Yazı boyutu'**
  String get appearanceTextSize;

  /// Yazı boyutu bölümünün açıklaması: tercih cihaz ayarını küçültemez.
  ///
  /// In tr, this message translates to:
  /// **'Cihazının yazı boyutu daha büyükse o kullanılır.'**
  String get appearanceTextSizeNote;

  /// appearanceTextSizeNote'un "siz" dili (Modern).
  ///
  /// In tr, this message translates to:
  /// **'Cihazınızın yazı boyutu daha büyükse o kullanılır.'**
  String get appearanceTextSizeNoteFormal;

  /// Yazı boyutu önizlemesinin başlığı.
  ///
  /// In tr, this message translates to:
  /// **'Örnek metin'**
  String get appearanceTextPreviewTitle;

  /// Yazı boyutu önizleme cümlesi; seçilen boyutta çizilir.
  ///
  /// In tr, this message translates to:
  /// **'Yarışman bu boyutta görünür.'**
  String get appearanceTextPreview;

  /// appearanceTextPreview'un "siz" dili (Modern).
  ///
  /// In tr, this message translates to:
  /// **'Yarışmanız bu boyutta görünür.'**
  String get appearanceTextPreviewFormal;

  /// Görünüm bölümü başlığı: hareketi ve şeffaflığı azalt.
  ///
  /// In tr, this message translates to:
  /// **'Erişilebilirlik'**
  String get appearanceAccessibility;

  /// Erişilebilirlik bölümünün açıklaması.
  ///
  /// In tr, this message translates to:
  /// **'Cihazda açık olan ayar burada kapatılamaz.'**
  String get appearanceAccessibilityNote;

  /// Anahtar başlığı.
  ///
  /// In tr, this message translates to:
  /// **'Hareketi azalt'**
  String get reduceMotionTitle;

  /// Hareketi azalt anahtarının açıklaması.
  ///
  /// In tr, this message translates to:
  /// **'Zemin ve döngüler durur, geçişler anlık olur.'**
  String get reduceMotionNote;

  /// Anahtar başlığı.
  ///
  /// In tr, this message translates to:
  /// **'Şeffaflığı azalt'**
  String get reduceTransparencyTitle;

  /// Şeffaflığı azalt anahtarının açıklaması.
  ///
  /// In tr, this message translates to:
  /// **'Cam yüzeyler opak olur.'**
  String get reduceTransparencyNote;

  /// Platformda açık olduğu için uygulamada kapatılamayan anahtarın notu.
  ///
  /// In tr, this message translates to:
  /// **'Cihaz ayarı açık'**
  String get appearanceDeviceSettingOn;

  /// Platformda açık olan anahtarın ekran okuyucu etiketi.
  ///
  /// In tr, this message translates to:
  /// **'{setting}. Cihaz ayarı açık olduğu için burada kapatılamaz.'**
  String appearanceLockedSemantic(String setting);

  /// Görünüm ekranındaki segmentli tema seçiminde 'Otomatik (yaşa göre)' seçeneğinin kısa adı.
  ///
  /// In tr, this message translates to:
  /// **'Otomatik'**
  String get themeChoiceAutoShort;

  /// Yazı boyutu kaydırıcısının görünen değeri (ör. %130).
  ///
  /// In tr, this message translates to:
  /// **'%{percent}'**
  String appearanceTextScaleValue(int percent);

  /// Yazı boyutu kaydırıcısının ekran okuyucuda okunan değeri.
  ///
  /// In tr, this message translates to:
  /// **'yüzde {percent}'**
  String appearanceTextScaleSpoken(int percent);

  /// Platformun yazı ölçeği seçilenden büyükse etkin değer.
  ///
  /// In tr, this message translates to:
  /// **'Cihaz ayarı daha büyük: %{percent} kullanılıyor.'**
  String appearanceTextScaleDevice(int percent);

  /// appearanceTextScaleDevice'ın ekran okuyucuda okunan biçimi.
  ///
  /// In tr, this message translates to:
  /// **'Cihaz ayarı daha büyük: yüzde {percent} kullanılıyor.'**
  String appearanceTextScaleDeviceSpoken(int percent);

  /// Sonuç ekranı satırı: cezadan önceki puan.
  ///
  /// In tr, this message translates to:
  /// **'Doğru cevap puanları'**
  String get resultCorrectPoints;

  /// Sonuç ekranı satırı; yalnız eksi puan açıkken.
  ///
  /// In tr, this message translates to:
  /// **'Yanlış cevap cezası'**
  String get resultPenalty;

  /// Sonuç ekranı satırı.
  ///
  /// In tr, this message translates to:
  /// **'Seri bonusu'**
  String get resultStreakBonus;

  /// Sonuç ekranı satırı.
  ///
  /// In tr, this message translates to:
  /// **'Toplam'**
  String get resultTotal;

  /// Süre grafiğinde sütunun üstündeki saniye.
  ///
  /// In tr, this message translates to:
  /// **'{seconds}'**
  String resultTimeValue(double seconds);

  /// Toplam bar kapasitesini aşınca.
  ///
  /// In tr, this message translates to:
  /// **'Bar taştı!'**
  String get resultOverflow;

  /// Yalnız sıralamaya giren turda.
  ///
  /// In tr, this message translates to:
  /// **'Genel puana ekleniyor'**
  String get resultAddingToGeneral;

  /// Genel puan etiketi.
  ///
  /// In tr, this message translates to:
  /// **'Genel puan'**
  String get resultGeneralScore;

  /// Haftalık puan etiketi.
  ///
  /// In tr, this message translates to:
  /// **'Bu haftaki puan'**
  String get resultWeeklyScore;

  /// Doğru sayısı.
  ///
  /// In tr, this message translates to:
  /// **'{total} sorudan {correct} doğru'**
  String resultCorrectOfTotal(int total, int correct);

  /// Sonuç ekranı düğmesi.
  ///
  /// In tr, this message translates to:
  /// **'Yanlışları incele'**
  String get resultReviewMistakes;

  /// Sonuç ekranı düğmesi.
  ///
  /// In tr, this message translates to:
  /// **'Sıralamaya bak'**
  String get resultSeeLeaderboard;

  /// Bu turda kazanılan rozetin başlığı.
  ///
  /// In tr, this message translates to:
  /// **'Yeni rozet!'**
  String get resultNewBadge;

  /// Geçmişten açılan turda kazanılmış rozetin başlığı.
  ///
  /// In tr, this message translates to:
  /// **'Bu turda kazanıldı'**
  String get resultRoundBadge;

  /// Rozet koleksiyonu başlığı.
  ///
  /// In tr, this message translates to:
  /// **'Rozetler'**
  String get badgesTitle;

  /// Henüz kazanılmamış rozet.
  ///
  /// In tr, this message translates to:
  /// **'Kilitli'**
  String get badgeLocked;

  /// Rozetin kazanıldığı gün.
  ///
  /// In tr, this message translates to:
  /// **'Kazanılma tarihi: {date}'**
  String badgeEarnedOn(DateTime date);

  /// Rozet adı.
  ///
  /// In tr, this message translates to:
  /// **'İlk Adım'**
  String get badgeFirstStepName;

  /// Rozet açıklaması.
  ///
  /// In tr, this message translates to:
  /// **'İlk yarışmanı tamamla.'**
  String get badgeFirstStepDescription;

  /// "siz" dili.
  ///
  /// In tr, this message translates to:
  /// **'İlk yarışmanızı tamamlayın.'**
  String get badgeFirstStepDescriptionFormal;

  /// Rozet adı.
  ///
  /// In tr, this message translates to:
  /// **'Seri Ustası'**
  String get badgeStreakMasterName;

  /// Rozet açıklaması.
  ///
  /// In tr, this message translates to:
  /// **'Bir yarışmada art arda 5 doğru cevap ver.'**
  String get badgeStreakMasterDescription;

  /// "siz" dili.
  ///
  /// In tr, this message translates to:
  /// **'Bir yarışmada art arda 5 doğru cevap verin.'**
  String get badgeStreakMasterDescriptionFormal;

  /// Rozet adı.
  ///
  /// In tr, this message translates to:
  /// **'Seri Şampiyonu'**
  String get badgeStreakChampionName;

  /// Rozet açıklaması.
  ///
  /// In tr, this message translates to:
  /// **'Bir yarışmada art arda 10 doğru cevap ver.'**
  String get badgeStreakChampionDescription;

  /// "siz" dili.
  ///
  /// In tr, this message translates to:
  /// **'Bir yarışmada art arda 10 doğru cevap verin.'**
  String get badgeStreakChampionDescriptionFormal;

  /// Rozet adı.
  ///
  /// In tr, this message translates to:
  /// **'7 Gün Serisi'**
  String get badgeSevenDaysName;

  /// Rozet açıklaması.
  ///
  /// In tr, this message translates to:
  /// **'Art arda 7 gün, her gün en az bir yarışma tamamla.'**
  String get badgeSevenDaysDescription;

  /// "siz" dili.
  ///
  /// In tr, this message translates to:
  /// **'Art arda 7 gün, her gün en az bir yarışma tamamlayın.'**
  String get badgeSevenDaysDescriptionFormal;

  /// Konu grubu başına rozetin adı.
  ///
  /// In tr, this message translates to:
  /// **'Konu Ustası: {group}'**
  String badgeTopicMasterName(String group);

  /// Kural tanımı; buradaki yüzde kullanıcının yüzdesi değildir.
  ///
  /// In tr, this message translates to:
  /// **'{group} konusunda 50 farklı soruda %80 başarı'**
  String badgeTopicMasterDescription(String group);

  /// Rozet adı.
  ///
  /// In tr, this message translates to:
  /// **'Sabırlı Okuyucu'**
  String get badgePatientReaderName;

  /// Rozet açıklaması.
  ///
  /// In tr, this message translates to:
  /// **'En az 10 soruluk 10 süresiz yarışma tamamla.'**
  String get badgePatientReaderDescription;

  /// "siz" dili.
  ///
  /// In tr, this message translates to:
  /// **'En az 10 soruluk 10 süresiz yarışma tamamlayın.'**
  String get badgePatientReaderDescriptionFormal;

  /// Sıralama ekranı başlığı.
  ///
  /// In tr, this message translates to:
  /// **'Sıralama'**
  String get boardTitle;

  /// Sekme.
  ///
  /// In tr, this message translates to:
  /// **'Puan'**
  String get boardTabScore;

  /// Sekme.
  ///
  /// In tr, this message translates to:
  /// **'En hızlı'**
  String get boardTabFastest;

  /// Kapsam.
  ///
  /// In tr, this message translates to:
  /// **'Bu cihaz'**
  String get boardThisDevice;

  /// Kapsam.
  ///
  /// In tr, this message translates to:
  /// **'Herkes'**
  String get boardEveryone;

  /// "Herkes" kapsamının bilgisi.
  ///
  /// In tr, this message translates to:
  /// **'Çevrimiçi sıralama yakında'**
  String get boardOnlineSoon;

  /// Dönem.
  ///
  /// In tr, this message translates to:
  /// **'Bu hafta'**
  String get boardThisWeek;

  /// Dönem.
  ///
  /// In tr, this message translates to:
  /// **'Tüm zamanlar'**
  String get boardAllTime;

  /// Filtre adı.
  ///
  /// In tr, this message translates to:
  /// **'Konu'**
  String get boardTopicFilter;

  /// Filtre adı.
  ///
  /// In tr, this message translates to:
  /// **'Zorluk'**
  String get boardDifficultyFilter;

  /// Filtre seçeneği.
  ///
  /// In tr, this message translates to:
  /// **'Tümü'**
  String get boardFilterAll;

  /// Karışık zorluk filtresinin açıklaması.
  ///
  /// In tr, this message translates to:
  /// **'Karışık: zorluk ayarı Karışık olan yarışmalar'**
  String get boardMixedDifficultyNote;

  /// Çoklu konu seçim kutusunda onay düğmesi.
  ///
  /// In tr, this message translates to:
  /// **'Uygula'**
  String get boardTopicApply;

  /// Çoklu konu seçim kutusunda seçimi boşaltan düğme.
  ///
  /// In tr, this message translates to:
  /// **'Temizle (Tümü)'**
  String get boardTopicClear;

  /// Konu filtresi düğmesinde birden fazla seçimin özeti.
  ///
  /// In tr, this message translates to:
  /// **'{first} +{more}'**
  String boardTopicMore(String first, int more);

  /// Konu filtresinde bilgi notu.
  ///
  /// In tr, this message translates to:
  /// **'Konu tablolarında her yarışma ayrı hesaplanır; konu puanlarının toplamı genel puanı aşabilir.'**
  String get boardTopicSumNote;

  /// "En hızlı" tablosunun koşulu.
  ///
  /// In tr, this message translates to:
  /// **'10 soruluk, klasik, ara verilmemiş ve en az 8 doğrulu yarışmalar.'**
  String get boardFastestNote;

  /// Ortanca cevap süresi.
  ///
  /// In tr, this message translates to:
  /// **'{seconds} sn'**
  String boardMedianSeconds(double seconds);

  /// Ortancanın kaç cevaptan hesaplandığı.
  ///
  /// In tr, this message translates to:
  /// **'{count} doğru cevap üzerinden'**
  String boardBasedOnCorrect(int count);

  /// Boş tablo.
  ///
  /// In tr, this message translates to:
  /// **'Bu tabloda henüz sonuç yok.'**
  String get boardEmpty;

  /// Geçmiş ekranı başlığı.
  ///
  /// In tr, this message translates to:
  /// **'Geçmiş'**
  String get historyTitle;

  /// Süresiz ve tekrar turlarının etiketi.
  ///
  /// In tr, this message translates to:
  /// **'Sıralamaya girmez'**
  String get historyNotRanked;

  /// Tekrar turunun etiketi.
  ///
  /// In tr, this message translates to:
  /// **'Yanlış tekrarı'**
  String get historyReviewRound;

  /// Boş geçmiş.
  ///
  /// In tr, this message translates to:
  /// **'Henüz tamamlanmış yarışma yok.'**
  String get historyEmpty;

  /// Sonraki sayfa.
  ///
  /// In tr, this message translates to:
  /// **'Daha fazla göster'**
  String get historyLoadMore;

  /// İnceleme ekranı başlığı.
  ///
  /// In tr, this message translates to:
  /// **'Yanlışları incele'**
  String get reviewScreenTitle;

  /// İncelemede seçilen şık.
  ///
  /// In tr, this message translates to:
  /// **'Senin cevabın: {text}'**
  String reviewYourAnswer(String text);

  /// "siz" dili.
  ///
  /// In tr, this message translates to:
  /// **'Sizin cevabınız: {text}'**
  String reviewYourAnswerFormal(String text);

  /// İncelemede doğru şık.
  ///
  /// In tr, this message translates to:
  /// **'Doğru cevap: {text}'**
  String reviewCorrectAnswer(String text);

  /// Süre dolan soru.
  ///
  /// In tr, this message translates to:
  /// **'Cevap verilmedi'**
  String get reviewNoAnswer;

  /// Mini tur düğmesi.
  ///
  /// In tr, this message translates to:
  /// **'Bu soruları tekrar çöz'**
  String get reviewSolveAgain;

  /// "siz" dili.
  ///
  /// In tr, this message translates to:
  /// **'Bu soruları tekrar çözün'**
  String get reviewSolveAgainFormal;

  /// Yanlışsız tur.
  ///
  /// In tr, this message translates to:
  /// **'Bu yarışmada yanlışın yok.'**
  String get reviewNoMistakes;

  /// "siz" dili.
  ///
  /// In tr, this message translates to:
  /// **'Bu yarışmada yanlışınız yok.'**
  String get reviewNoMistakesFormal;

  /// Paketten kalkmış soru.
  ///
  /// In tr, this message translates to:
  /// **'Bu soru artık soru paketinde yok.'**
  String get reviewQuestionUnavailable;

  /// Sonuç ekranı başlığı (Modern).
  ///
  /// In tr, this message translates to:
  /// **'Tur sonucu'**
  String get resultTitle;

  /// Sonuç ekranı başlığı (Oyun ve Cam); ad Türkçe büyük harfle gelir.
  ///
  /// In tr, this message translates to:
  /// **'MAŞALLAH {name}!'**
  String resultCheerNamed(String name);

  /// Sonuç ekranı başlığı (Modern, siz dili).
  ///
  /// In tr, this message translates to:
  /// **'Tur sonucunuz, {name}'**
  String resultTitleNamedFormal(String name);

  /// Sonuç ekranı başlığı (Oyun ve Cam).
  ///
  /// In tr, this message translates to:
  /// **'MAŞALLAH!'**
  String get resultCheer;

  /// Ayar özeti ve süre kipi.
  ///
  /// In tr, this message translates to:
  /// **'{setup} · {mode}'**
  String resultSetupWithMode(String setup, String mode);

  /// Eklenen puan (seri bonusu, genel puana eklenen).
  ///
  /// In tr, this message translates to:
  /// **'+{points}'**
  String resultPointsValue(int points);

  /// Ceza satırının değeri.
  ///
  /// In tr, this message translates to:
  /// **'−{points}'**
  String resultPenaltyValue(int points);

  /// İstatistik etiketi.
  ///
  /// In tr, this message translates to:
  /// **'Doğru'**
  String get resultStatCorrect;

  /// İstatistik etiketi.
  ///
  /// In tr, this message translates to:
  /// **'Yanlış'**
  String get resultStatWrong;

  /// İstatistik etiketi.
  ///
  /// In tr, this message translates to:
  /// **'Süre doldu'**
  String get resultStatLate;

  /// İstatistik etiketi.
  ///
  /// In tr, this message translates to:
  /// **'En uzun seri'**
  String get resultStatStreak;

  /// İstatistik etiketi: cevapların ortalama süresi.
  ///
  /// In tr, this message translates to:
  /// **'Ortalama süre'**
  String get resultStatAverage;

  /// Modern sonuç ekranındaki grafik.
  ///
  /// In tr, this message translates to:
  /// **'Soru soru cevap süresi'**
  String get resultTimeChartTitle;

  /// Grafiğin birimi.
  ///
  /// In tr, this message translates to:
  /// **'saniye'**
  String get resultTimeChartUnit;

  /// Grafik sütununun ekran okuyucu etiketi.
  ///
  /// In tr, this message translates to:
  /// **'{number}. soru: {seconds}, doğru'**
  String resultTimeCorrect(int number, String seconds);

  /// Grafik sütununun ekran okuyucu etiketi.
  ///
  /// In tr, this message translates to:
  /// **'{number}. soru: {seconds}, yanlış'**
  String resultTimeWrong(int number, String seconds);

  /// Grafik sütununun ekran okuyucu etiketi.
  ///
  /// In tr, this message translates to:
  /// **'{number}. soru: süre doldu'**
  String resultTimeLate(int number);

  /// Genel ve haftalık puanın önceki ve yeni değeri (ekran okuyucu).
  ///
  /// In tr, this message translates to:
  /// **'{from} puandan {to} puana'**
  String resultScoreFromTo(String from, String to);

  /// Sonuç ekranında her sorunun puanını gösteren bölümün başlığı.
  ///
  /// In tr, this message translates to:
  /// **'Soru soru puan'**
  String get resultPointsTitle;

  /// Puan satırının ekran okuyucu etiketi (bonussuz).
  ///
  /// In tr, this message translates to:
  /// **'{number}. soru: {result}, {points} puan'**
  String resultPointsRow(int number, String result, String points);

  /// Puan satırının ekran okuyucu etiketi (seri bonuslu).
  ///
  /// In tr, this message translates to:
  /// **'{number}. soru: {result}, {points} puan, bonus {bonus}'**
  String resultPointsRowBonus(
    int number,
    String result,
    String points,
    String bonus,
  );

  /// Katlanmış puan bölümünü açan düğmenin ipucu.
  ///
  /// In tr, this message translates to:
  /// **'Göster'**
  String get resultPointsShow;

  /// Açık puan bölümünü katlayan düğmenin ipucu.
  ///
  /// In tr, this message translates to:
  /// **'Gizle'**
  String get resultPointsHide;

  /// Turda sorulan hadislerin kısa künyesi.
  ///
  /// In tr, this message translates to:
  /// **'Bu turdaki hadisler'**
  String get resultHadithTitle;

  /// Tur kaydı bulunamadı ya da okunamadı.
  ///
  /// In tr, this message translates to:
  /// **'Bu sonuç gösterilemiyor.'**
  String get resultUnavailable;

  /// Kısa hadis künyesi ve derecesi.
  ///
  /// In tr, this message translates to:
  /// **'{collection}, {number} · {grade}'**
  String hadithShortRef(String collection, String number, String grade);

  /// Tam künye: eser, numara, numaralandırma.
  ///
  /// In tr, this message translates to:
  /// **'{collection}, {number} ({numbering})'**
  String hadithFullRef(String collection, String number, String numbering);

  /// Derece ve değerlendiren.
  ///
  /// In tr, this message translates to:
  /// **'Derece: {grade} ({grader})'**
  String hadithGradeLine(String grade, String grader);

  /// Türkçe metnin kaynağı.
  ///
  /// In tr, this message translates to:
  /// **'Tercüme kaynağı: {source}'**
  String hadithTranslationLine(String source);

  /// Hadis derecesi.
  ///
  /// In tr, this message translates to:
  /// **'Sahih'**
  String get hadithGradeSahih;

  /// Hadis derecesi.
  ///
  /// In tr, this message translates to:
  /// **'Hasen'**
  String get hadithGradeHasen;

  /// Hadis derecesi.
  ///
  /// In tr, this message translates to:
  /// **'Zayıf'**
  String get hadithGradeZayif;

  /// Hadis derecesi.
  ///
  /// In tr, this message translates to:
  /// **'Mevzû'**
  String get hadithGradeMevzu;

  /// Sıralama, geçmiş ve rozet ekranları (A5).
  ///
  /// In tr, this message translates to:
  /// **'Önce doğru sayısı, sonra süre'**
  String get boardFastestOrder;

  /// Sıralama, geçmiş ve rozet ekranları (A5).
  ///
  /// In tr, this message translates to:
  /// **'Sıra'**
  String get boardRankHeader;

  /// Sıralama, geçmiş ve rozet ekranları (A5).
  ///
  /// In tr, this message translates to:
  /// **'Ad'**
  String get boardNameHeader;

  /// Sıralama, geçmiş ve rozet ekranları (A5).
  ///
  /// In tr, this message translates to:
  /// **'Süre'**
  String get boardTimeHeader;

  /// Sıralama, geçmiş ve rozet ekranları (A5).
  ///
  /// In tr, this message translates to:
  /// **'{label}: {value}'**
  String boardFilterLabel(String label, String value);

  /// Sıralama, geçmiş ve rozet ekranları (A5).
  ///
  /// In tr, this message translates to:
  /// **'puan'**
  String get historyScoreUnit;

  /// Sıralama, geçmiş ve rozet ekranları (A5).
  ///
  /// In tr, this message translates to:
  /// **'Genel puan'**
  String get historyGeneralScore;

  /// Sıralama, geçmiş ve rozet ekranları (A5).
  ///
  /// In tr, this message translates to:
  /// **'Bu haftaki puan'**
  String get historyWeekScore;

  /// Sıralama, geçmiş ve rozet ekranları (A5).
  ///
  /// In tr, this message translates to:
  /// **'Yarışmalar'**
  String get historyRoundsTitle;

  /// Sıralama, geçmiş ve rozet ekranları (A5).
  ///
  /// In tr, this message translates to:
  /// **'Konu başarısı'**
  String get historyTopicsTitle;

  /// Sıralama, geçmiş ve rozet ekranları (A5).
  ///
  /// In tr, this message translates to:
  /// **'{answered} cevapta {correct} doğru'**
  String historyTopicStat(int answered, int correct);

  /// Sıralama, geçmiş ve rozet ekranları (A5).
  ///
  /// In tr, this message translates to:
  /// **'Henüz cevap yok'**
  String get historyTopicEmpty;

  /// Sıralama, geçmiş ve rozet ekranları (A5).
  ///
  /// In tr, this message translates to:
  /// **'{date}'**
  String historyDate(DateTime date);

  /// Sıralama, geçmiş ve rozet ekranları (A5).
  ///
  /// In tr, this message translates to:
  /// **'{date}'**
  String historyDayNumber(DateTime date);

  /// Sıralama, geçmiş ve rozet ekranları (A5).
  ///
  /// In tr, this message translates to:
  /// **'{date}'**
  String historyMonth(DateTime date);

  /// Sıralama, geçmiş ve rozet ekranları (A5).
  ///
  /// In tr, this message translates to:
  /// **'{date}'**
  String historyYear(DateTime date);

  /// Sıralama, geçmiş ve rozet ekranları (A5).
  ///
  /// In tr, this message translates to:
  /// **'{total} rozetten {count, select, 0{hiçbiri kazanılmadı} 1{1’i kazanıldı} 2{2’si kazanıldı} 3{3’ü kazanıldı} 4{4’ü kazanıldı} 5{5’i kazanıldı} 6{6’sı kazanıldı} 7{7’si kazanıldı} 8{8’i kazanıldı} 9{9’u kazanıldı} 10{10’u kazanıldı} other{{count} tanesi kazanıldı}}'**
  String badgesEarnedCount(int total, String count);

  /// Sıralama, geçmiş ve rozet ekranları (A5).
  ///
  /// In tr, this message translates to:
  /// **'Geçmiş ve rozetler'**
  String get historyLink;

  /// Sıralama, geçmiş ve rozet ekranları (A5).
  ///
  /// In tr, this message translates to:
  /// **'bu hafta puan'**
  String get homeStatWeekUnit;

  /// Sıralama, geçmiş ve rozet ekranları (A5).
  ///
  /// In tr, this message translates to:
  /// **'cihazda sıra'**
  String get homeStatRankUnit;

  /// Sıralama, geçmiş ve rozet ekranları (A5).
  ///
  /// In tr, this message translates to:
  /// **'—'**
  String get homeStatNoRank;

  /// Profil > Ses ekranının başlığı ve Profil ekranındaki satırın adı (A6).
  ///
  /// In tr, this message translates to:
  /// **'Ses'**
  String get soundSettingsTitle;

  /// Profil ekranındaki Ses satırının özeti: genel susturma açıkken.
  ///
  /// In tr, this message translates to:
  /// **'Sesler kapalı'**
  String get soundSettingsSummaryMuted;

  /// Profil ekranındaki Ses satırının özeti.
  ///
  /// In tr, this message translates to:
  /// **'Efekt sesleri açık · Arka plan: {background}'**
  String soundSettingsSummaryEffectsOn(String background);

  /// Profil ekranındaki Ses satırının özeti, efekt ana anahtarı kapalıyken.
  ///
  /// In tr, this message translates to:
  /// **'Efekt sesleri kapalı · Arka plan: {background}'**
  String soundSettingsSummaryEffectsOff(String background);

  /// Ses ekranı: genel susturma anahtarının başlığı.
  ///
  /// In tr, this message translates to:
  /// **'Sesleri kapat'**
  String get soundSettingsMuteTitle;

  /// Genel susturma anahtarının açıklaması (Oyun ve Cam, "sen" dili).
  ///
  /// In tr, this message translates to:
  /// **'Efekt ve arka plan sesi susar. Sesli okuma ve titreşim etkilenmez; diğer ses tercihlerin silinmez.'**
  String get soundSettingsMuteNote;

  /// soundSettingsMuteNote'un "siz" dili (Modern).
  ///
  /// In tr, this message translates to:
  /// **'Efekt ve arka plan sesi susar. Sesli okuma ve titreşim etkilenmez; diğer ses tercihleriniz silinmez.'**
  String get soundSettingsMuteNoteFormal;

  /// Ses ekranı: efekt ana anahtarının başlığı.
  ///
  /// In tr, this message translates to:
  /// **'Efekt sesleri'**
  String get soundSettingsEffectsTitle;

  /// Efekt ana anahtarının açıklaması.
  ///
  /// In tr, this message translates to:
  /// **'Doğru, yanlış ve diğer kısa sesler.'**
  String get soundSettingsEffectsNote;

  /// Efekt ana anahtarı kapalıyken alt anahtarların altında görünen not; alt anahtarlar devre dışıdır ama değerleri korunur.
  ///
  /// In tr, this message translates to:
  /// **'Efekt sesleri kapalı'**
  String get soundSettingsEffectsOffNote;

  /// Efekt ve arka plan kartlarının başında, "Sesleri kapat" açıkken görünen kısa not. Kartlardaki tercihler düzenlenebilir kalır; yalnız soluk gösterilir.
  ///
  /// In tr, this message translates to:
  /// **'Sesler kapalı'**
  String get soundSettingsMutedCardNote;

  /// Devre dışı alt anahtarın ekran okuyucu etiketi.
  ///
  /// In tr, this message translates to:
  /// **'{setting}. Efekt sesleri kapalı olduğu için şu an değiştirilemez.'**
  String soundSettingsSubDisabledSemantic(String setting);

  /// Alt anahtar başlığı.
  ///
  /// In tr, this message translates to:
  /// **'Doğru cevap'**
  String get soundSettingsCorrectTitle;

  /// Doğru cevap sesinin açıklaması.
  ///
  /// In tr, this message translates to:
  /// **'Kısa ve hoş bir ses.'**
  String get soundSettingsCorrectNote;

  /// Alt anahtar başlığı.
  ///
  /// In tr, this message translates to:
  /// **'Yanlış cevap'**
  String get soundSettingsWrongTitle;

  /// Yanlış cevap sesinin açıklaması; cezalandırıcı değildir.
  ///
  /// In tr, this message translates to:
  /// **'Yumuşak bir uyarı.'**
  String get soundSettingsWrongNote;

  /// Alt anahtar başlığı (varsayılan kapalı).
  ///
  /// In tr, this message translates to:
  /// **'Düğme ve şık sesi'**
  String get soundSettingsTapTitle;

  /// Düğme ve şık seçme sesinin açıklaması.
  ///
  /// In tr, this message translates to:
  /// **'Dokunuşlarda çok hafif bir tık.'**
  String get soundSettingsTapNote;

  /// Alt anahtar başlığı.
  ///
  /// In tr, this message translates to:
  /// **'Seri bonusu'**
  String get soundSettingsStreakTitle;

  /// Seri bonusu sesinin açıklaması.
  ///
  /// In tr, this message translates to:
  /// **'Kısa, yükselen bir ses.'**
  String get soundSettingsStreakNote;

  /// Alt anahtar başlığı.
  ///
  /// In tr, this message translates to:
  /// **'Rozet'**
  String get soundSettingsBadgeTitle;

  /// Rozet sesinin açıklaması.
  ///
  /// In tr, this message translates to:
  /// **'Rozet kazanınca özel bir başarı sesi.'**
  String get soundSettingsBadgeNote;

  /// Alt anahtar başlığı.
  ///
  /// In tr, this message translates to:
  /// **'Tur sonu'**
  String get soundSettingsRoundEndTitle;

  /// Tur sonu sesinin açıklaması.
  ///
  /// In tr, this message translates to:
  /// **'Tur bitince kısa bir kutlama.'**
  String get soundSettingsRoundEndNote;

  /// Efekt ses düzeyi kaydırıcısının başlığı ve ekran okuyucu etiketi.
  ///
  /// In tr, this message translates to:
  /// **'Efekt ses düzeyi'**
  String get soundSettingsSfxVolumeTitle;

  /// Ses düzeyi kaydırıcısının görünen değeri.
  ///
  /// In tr, this message translates to:
  /// **'%{percent}'**
  String soundSettingsVolumeValue(int percent);

  /// Ses düzeyi kaydırıcısının ekran okuyucuda okunan değeri.
  ///
  /// In tr, this message translates to:
  /// **'yüzde {percent}'**
  String soundSettingsVolumeSpoken(int percent);

  /// Ses ekranı: arka plan sesi seçiminin başlığı.
  ///
  /// In tr, this message translates to:
  /// **'Arka plan sesi'**
  String get soundSettingsBackgroundTitle;

  /// Arka plan sesi seçeneği.
  ///
  /// In tr, this message translates to:
  /// **'Kapalı'**
  String get soundBackgroundOff;

  /// Arka plan sesi seçeneği.
  ///
  /// In tr, this message translates to:
  /// **'Doğa'**
  String get soundBackgroundNature;

  /// Arka plan sesi seçeneği.
  ///
  /// In tr, this message translates to:
  /// **'Yumuşak ton'**
  String get soundBackgroundSoftTone;

  /// Arka plan sesi kapalıyken seçili seçeneğin açıklaması.
  ///
  /// In tr, this message translates to:
  /// **'Arka planda ses çalmaz.'**
  String get soundSettingsBackgroundOffNote;

  /// Doğa seçeneğinin açıklaması.
  ///
  /// In tr, this message translates to:
  /// **'Kayıtlı rüzgâr, su ve kuş sesi.'**
  String get soundSettingsBackgroundNatureNote;

  /// Yumuşak ton seçeneğinin açıklaması.
  ///
  /// In tr, this message translates to:
  /// **'Sakin, sentezlenmiş bir ambiyans.'**
  String get soundSettingsBackgroundSoftToneNote;

  /// Arka plan ses düzeyi kaydırıcısının başlığı ve ekran okuyucu etiketi.
  ///
  /// In tr, this message translates to:
  /// **'Arka plan ses düzeyi'**
  String get soundSettingsBackgroundVolumeTitle;

  /// Arka plan sesinin ne zaman çaldığını söyleyen sabit not.
  ///
  /// In tr, this message translates to:
  /// **'Uygulama açıkken çalar; ekran okuyucu açıkken çalmaz.'**
  String get soundSettingsBackgroundWhenNote;

  /// Ses ekranı: otomatik sesli okuma anahtarının başlığı.
  ///
  /// In tr, this message translates to:
  /// **'Sesli okuma'**
  String get soundSettingsReadAloudTitle;

  /// Otomatik sesli okuma anahtarının açıklaması.
  ///
  /// In tr, this message translates to:
  /// **'Soru ve şıklar kendiliğinden okunur. Soru ekranındaki “Soruyu sesli oku” düğmesi buna bağlı değildir.'**
  String get soundSettingsReadAloudNote;

  /// Otomatik sesli okuma anahtarının açıklaması (Oyun teması: kısa ve sade).
  ///
  /// In tr, this message translates to:
  /// **'Soru ve şıklar kendiliğinden okunur. Soru ekranındaki düğme bu ayardan bağımsız çalışır.'**
  String get soundSettingsReadAloudNoteOyun;

  /// Cihazda sesli okuma yeteneği yokken görünen yardım kartının başlığı.
  ///
  /// In tr, this message translates to:
  /// **'Türkçe ses gerekli'**
  String get soundSettingsVoiceHelpTitle;

  /// Yardım kartının giriş metni (Oyun ve Cam, "sen" dili ile ortak; ikinci tekil kişi yok).
  ///
  /// In tr, this message translates to:
  /// **'Sesli okuma için cihazda Türkçe bir ses yüklü olmalı. Okuma internetsiz çalışır; bu yüzden ses verisinin cihaza indirilmiş olması gerekir.'**
  String get soundSettingsVoiceHelpIntro;

  /// Android için adım adım yönerge (Oyun ve Cam).
  ///
  /// In tr, this message translates to:
  /// **'Ayarlar > Sistem > Diller ve giriş > Metin okuma çıkışı bölümünde Türkçe ses verisini yükle.'**
  String get soundSettingsVoiceHelpAndroid;

  /// Android yönergesinin "siz" dili (Modern).
  ///
  /// In tr, this message translates to:
  /// **'Ayarlar > Sistem > Diller ve giriş > Metin okuma çıkışı bölümünde Türkçe ses verisini yükleyin.'**
  String get soundSettingsVoiceHelpAndroidFormal;

  /// iOS için adım adım yönerge (Oyun ve Cam).
  ///
  /// In tr, this message translates to:
  /// **'Ayarlar > Erişilebilirlik > Sözlü İçerik > Sesler > Türkçe bölümünden bir ses indir.'**
  String get soundSettingsVoiceHelpIos;

  /// iOS yönergesinin "siz" dili (Modern).
  ///
  /// In tr, this message translates to:
  /// **'Ayarlar > Erişilebilirlik > Sözlü İçerik > Sesler > Türkçe bölümünden bir ses indirin.'**
  String get soundSettingsVoiceHelpIosFormal;

  /// Android ve iOS dışındaki platformlar için genel yönerge (Oyun ve Cam).
  ///
  /// In tr, this message translates to:
  /// **'Cihazının metin okuma ayarlarından Türkçe ses verisini yükle.'**
  String get soundSettingsVoiceHelpOther;

  /// Genel yönergenin "siz" dili (Modern).
  ///
  /// In tr, this message translates to:
  /// **'Cihazınızın metin okuma ayarlarından Türkçe ses verisini yükleyin.'**
  String get soundSettingsVoiceHelpOtherFormal;

  /// Yardım kartının son notu.
  ///
  /// In tr, this message translates to:
  /// **'Menü adları cihaza göre değişebilir.'**
  String get soundSettingsVoiceHelpMenuNote;

  /// Türkçe ses yardım kartının sonunda, yalnız Oyun temasında (çocuk): ses yükleme adımları için bir yetişkinden yardım istenir.
  ///
  /// In tr, this message translates to:
  /// **'Bir büyüğünden yardım iste.'**
  String get soundSettingsVoiceHelpOyunAsk;

  /// Ses ekranı: titreşim anahtarının başlığı.
  ///
  /// In tr, this message translates to:
  /// **'Titreşim'**
  String get soundSettingsHapticsTitle;

  /// Titreşim anahtarının açıklaması.
  ///
  /// In tr, this message translates to:
  /// **'Cevaplarda kısa titreşim.'**
  String get soundSettingsHapticsNote;

  /// Yalnız iOS'ta görünen not.
  ///
  /// In tr, this message translates to:
  /// **'iPhone’un sessiz anahtarı açıkken efektler, arka plan sesi ve sesli okuma duyulmaz.'**
  String get soundSettingsIosSilentNote;

  /// Ekran okuyucu açıkken görünen bilgi notu (Oyun ve Cam).
  ///
  /// In tr, this message translates to:
  /// **'Ekran okuyucu açık: arka plan sesi çalmaz, sesli okuma kendiliğinden başlamaz. Soruyu elle sesli okutabilirsin.'**
  String get soundSettingsScreenReaderNote;

  /// soundSettingsScreenReaderNote'un "siz" dili (Modern).
  ///
  /// In tr, this message translates to:
  /// **'Ekran okuyucu açık: arka plan sesi çalmaz, sesli okuma kendiliğinden başlamaz. Soruyu elle sesli okutabilirsiniz.'**
  String get soundSettingsScreenReaderNoteFormal;

  /// Görünüm ekranı: yüksek kontrast anahtarının başlığı.
  ///
  /// In tr, this message translates to:
  /// **'Yüksek kontrast'**
  String get appearanceHighContrastTitle;

  /// Yüksek kontrast anahtarının açıklaması (kişi eki yok: Oyun, Cam ve Modern "sen"/"siz" dilinde ortak). Doğru ve yanlış her zaman renk, simge ve metinle gösterilir.
  ///
  /// In tr, this message translates to:
  /// **'Belirgin kenarlar, koyu renkler; süs desenleri kapanır. Şeffaflığı azaltmadan bağımsız çalışır.'**
  String get appearanceHighContrastNote;

  /// Yarışma ayarlarında, ekran okuyucu açıkken görünen bilgi satırı (Oyun ve Cam). Cevap modunu sessizce değiştirmez.
  ///
  /// In tr, this message translates to:
  /// **'Soruyu dilediğin kadar dinleyebilirsin; cevap süresi seçtiğin moda göre başlar. Süresiz mod sıralamaya girmez.'**
  String get settingsScreenReaderNote;

  /// settingsScreenReaderNote'un "siz" dili (Modern).
  ///
  /// In tr, this message translates to:
  /// **'Soruyu dilediğiniz kadar dinleyebilirsiniz; cevap süresi seçtiğiniz moda göre başlar. Süresiz mod sıralamaya girmez.'**
  String get settingsScreenReaderNoteFormal;

  /// Avatar oluşturucu: ekran başlığı (Oyun ve Cam).
  ///
  /// In tr, this message translates to:
  /// **'Avatarını kur'**
  String get avatarComposerTitle;

  /// Avatar oluşturucu: ekran başlığı ("siz" dili, Modern).
  ///
  /// In tr, this message translates to:
  /// **'Avatarınızı kurun'**
  String get avatarComposerTitleFormal;

  /// Avatar oluşturucu: geri düğmesinin ekran okuyucu etiketi.
  ///
  /// In tr, this message translates to:
  /// **'Geri'**
  String get avatarComposerBack;

  /// Önizlemenin ekran okuyucu etiketi; summary parça adlarından kurulur.
  ///
  /// In tr, this message translates to:
  /// **'Avatar önizlemesi. {summary}'**
  String avatarComposerPreviewSemantics(String summary);

  /// Karakter/Amblem seçicisinin grup etiketi.
  ///
  /// In tr, this message translates to:
  /// **'Avatar türü'**
  String get avatarComposerKindLabel;

  /// Kişi seçimi başlığı (Oyun ve Cam).
  ///
  /// In tr, this message translates to:
  /// **'Avatarın kim olsun?'**
  String get avatarFigureTitle;

  /// Kişi seçimi başlığı ("siz" dili, Modern).
  ///
  /// In tr, this message translates to:
  /// **'Avatarınız kim olsun?'**
  String get avatarFigureTitleFormal;

  /// Kişi seçimi açıklaması (Oyun ve Cam).
  ///
  /// In tr, this message translates to:
  /// **'Birine dokun. Sonra değiştirebilirsin.'**
  String get avatarFigureHint;

  /// Kişi seçimi açıklaması ("siz" dili, Modern).
  ///
  /// In tr, this message translates to:
  /// **'Birini seçin. Sonra değiştirebilirsiniz.'**
  String get avatarFigureHintFormal;

  /// Kişi kartı.
  ///
  /// In tr, this message translates to:
  /// **'Kız çocuk'**
  String get avatarFigureKiz;

  /// Kişi kartı.
  ///
  /// In tr, this message translates to:
  /// **'Erkek çocuk'**
  String get avatarFigureErkekCocuk;

  /// Kişi kartı.
  ///
  /// In tr, this message translates to:
  /// **'Kadın'**
  String get avatarFigureKadin;

  /// Kişi kartı.
  ///
  /// In tr, this message translates to:
  /// **'Erkek'**
  String get avatarFigureErkek;

  /// Kişi seçiminin birincil düğmesi.
  ///
  /// In tr, this message translates to:
  /// **'Devam et'**
  String get avatarFigureContinue;

  /// Kişi seçilmemişken düğmenin üstündeki not (Oyun ve Cam).
  ///
  /// In tr, this message translates to:
  /// **'Devam etmek için birini seç.'**
  String get avatarFigureRequired;

  /// Kişi seçilmemişken düğmenin üstündeki not ("siz" dili, Modern).
  ///
  /// In tr, this message translates to:
  /// **'Devam etmek için birini seçin.'**
  String get avatarFigureRequiredFormal;

  /// Önizlemenin yanındaki eylem.
  ///
  /// In tr, this message translates to:
  /// **'Kişiyi değiştir'**
  String get avatarFigureChange;

  /// Yapışkan başlıktaki kısa ad (ekran okuyucu uzun adı okur).
  ///
  /// In tr, this message translates to:
  /// **'Kişi'**
  String get avatarFigureChangeShort;

  /// Kişiyi değiştir ekranının başlığı (Modern).
  ///
  /// In tr, this message translates to:
  /// **'Kişiyi değiştirin'**
  String get avatarFigureChangeTitleFormal;

  /// Kişiyi değiştir ekranının açıklaması.
  ///
  /// In tr, this message translates to:
  /// **'Uymayan parçalar o kişinin başlangıç hâline döner.'**
  String get avatarFigureChangeHint;

  /// Kişi değişince bilgi başlığı.
  ///
  /// In tr, this message translates to:
  /// **'Kişi değişti: {figure}'**
  String avatarFigureChanged(String figure);

  /// Kişi değişince bilgi gövdesi; parts bölüm adlarından kurulur (Oyun ve Cam).
  ///
  /// In tr, this message translates to:
  /// **'{parts} başlangıç hâline döndü. Öteki seçimlerin duruyor.'**
  String avatarFigureChangedBody(String parts);

  /// Kişi değişince bilgi gövdesi; parts bölüm adlarından kurulur ("siz" dili, Modern).
  ///
  /// In tr, this message translates to:
  /// **'{parts} başlangıç hâline döndü. Öteki seçimleriniz duruyor.'**
  String avatarFigureChangedBodyFormal(String parts);

  /// Kişi değişti ama hiçbir parça değişmedi (Oyun ve Cam).
  ///
  /// In tr, this message translates to:
  /// **'Bütün seçimlerin duruyor.'**
  String get avatarFigureChangedNone;

  /// Kişi değişti ama hiçbir parça değişmedi ("siz" dili, Modern).
  ///
  /// In tr, this message translates to:
  /// **'Bütün seçimleriniz duruyor.'**
  String get avatarFigureChangedNoneFormal;

  /// Bölüm adlarını birleştirir (ör. "Saç ve başlık").
  ///
  /// In tr, this message translates to:
  /// **'{first} ve {last}'**
  String avatarListAnd(String first, String last);

  /// Rastgele avatar eylemi.
  ///
  /// In tr, this message translates to:
  /// **'Rastgele'**
  String get avatarRandom;

  /// Ekran okuyucu duyurusu.
  ///
  /// In tr, this message translates to:
  /// **'Rastgele avatar hazır.'**
  String get avatarRandomDone;

  /// Son değişikliği geri alan eylem.
  ///
  /// In tr, this message translates to:
  /// **'Geri al'**
  String get avatarUndo;

  /// 9 ve üstü seçenekli bölümün bağlantısı.
  ///
  /// In tr, this message translates to:
  /// **'Tümünü göster ({count})'**
  String avatarShowAll(int count);

  /// Açık ızgarayı kapatan bağlantı.
  ///
  /// In tr, this message translates to:
  /// **'Daha az göster'**
  String get avatarShowLess;

  /// Avatar oluşturucu bölüm başlığı.
  ///
  /// In tr, this message translates to:
  /// **'Ten'**
  String get avatarSectionSkin;

  /// Avatar oluşturucu bölüm başlığı.
  ///
  /// In tr, this message translates to:
  /// **'Yüz'**
  String get avatarSectionFace;

  /// Avatar oluşturucu bölüm başlığı.
  ///
  /// In tr, this message translates to:
  /// **'Saç'**
  String get avatarSectionHair;

  /// Avatar oluşturucu bölüm başlığı.
  ///
  /// In tr, this message translates to:
  /// **'Saç rengi'**
  String get avatarSectionHairColor;

  /// Avatar oluşturucu bölüm başlığı.
  ///
  /// In tr, this message translates to:
  /// **'Başlık'**
  String get avatarSectionHeadwear;

  /// Avatar oluşturucu bölüm başlığı.
  ///
  /// In tr, this message translates to:
  /// **'Sakal'**
  String get avatarSectionFacialHair;

  /// Avatar oluşturucu bölüm başlığı.
  ///
  /// In tr, this message translates to:
  /// **'Kıyafet'**
  String get avatarSectionOutfit;

  /// Avatar oluşturucu bölüm başlığı.
  ///
  /// In tr, this message translates to:
  /// **'Aksesuar'**
  String get avatarSectionAccessory;

  /// Avatar oluşturucu bölüm başlığı.
  ///
  /// In tr, this message translates to:
  /// **'Renk'**
  String get avatarSectionPalette;

  /// Avatar oluşturucu bölüm başlığı.
  ///
  /// In tr, this message translates to:
  /// **'Zemin'**
  String get avatarSectionBackground;

  /// Avatar oluşturucu bölüm başlığı.
  ///
  /// In tr, this message translates to:
  /// **'Motif'**
  String get avatarSectionMotif;

  /// Avatar oluşturucu bölüm başlığı.
  ///
  /// In tr, this message translates to:
  /// **'Desen'**
  String get avatarSectionPattern;

  /// Avatar oluşturucu bölüm başlığı.
  ///
  /// In tr, this message translates to:
  /// **'Çerçeve'**
  String get avatarSectionFrame;

  /// Saç rengi bölümünün altı.
  ///
  /// In tr, this message translates to:
  /// **'Kaşların rengi de değişir.'**
  String get avatarHairColorNote;

  /// Saç bölümünde, başörtüsü seçiliyken (Oyun ve Cam).
  ///
  /// In tr, this message translates to:
  /// **'Saç başörtüsünün altında kalır; seçimin saklanır.'**
  String get avatarHairCoveredNote;

  /// Saç bölümünde, başörtüsü seçiliyken ("siz" dili, Modern).
  ///
  /// In tr, this message translates to:
  /// **'Saç başörtüsünün altında kalır; seçiminiz saklanır.'**
  String get avatarHairCoveredNoteFormal;

  /// Kulaklık seçeneğinin altı.
  ///
  /// In tr, this message translates to:
  /// **'Kasketle takılamaz'**
  String get avatarIncompatibleKasket;

  /// Kulaklık seçeneğinin altı.
  ///
  /// In tr, this message translates to:
  /// **'Hasır şapkayla takılamaz'**
  String get avatarIncompatibleHasir;

  /// Atkı seçeneğinin altı.
  ///
  /// In tr, this message translates to:
  /// **'Başörtüsüyle takılamaz'**
  String get avatarIncompatibleBasortusu;

  /// Başörtüsü seçeneklerinin altı.
  ///
  /// In tr, this message translates to:
  /// **'Atkıyla takılamaz'**
  String get avatarIncompatibleAtki;

  /// Kasket ve hasır şapka seçeneğinin altı.
  ///
  /// In tr, this message translates to:
  /// **'Kulaklıkla takılamaz'**
  String get avatarIncompatibleKulaklik;

  /// Seçeneğin ekran okuyucu etiketi.
  ///
  /// In tr, this message translates to:
  /// **'{section}: {option}'**
  String avatarOptionLabel(String section, String option);

  /// Uyumsuz seçeneğin ekran okuyucu etiketi.
  ///
  /// In tr, this message translates to:
  /// **'{label}, seçilemez. {reason}'**
  String avatarOptionUnavailable(String label, String reason);

  /// Kişi, ten, yüz, saç, başlık ve sakal bölümlerinin altı (Oyun ve Cam).
  ///
  /// In tr, this message translates to:
  /// **'Bu seçimler cihazında kalır.'**
  String get avatarDeviceNote;

  /// Kişi, ten, yüz, saç, başlık ve sakal bölümlerinin altı ("siz" dili, Modern).
  ///
  /// In tr, this message translates to:
  /// **'Bu seçimler cihazınızda kalır.'**
  String get avatarDeviceNoteFormal;

  /// Aksesuar bölümünün ipucu (Cam ve Modern).
  ///
  /// In tr, this message translates to:
  /// **'En çok 2 aksesuar seçilir. Bir elde yalnız bir şey tutulur.'**
  String get avatarAccessoryHint;

  /// Aksesuar bölümünün ipucu (Oyun).
  ///
  /// In tr, this message translates to:
  /// **'En çok 2 tane seç. Bir elde bir şey olur.'**
  String get avatarAccessoryHintOyun;

  /// Aksesuar başlığındaki sayaç.
  ///
  /// In tr, this message translates to:
  /// **'{n}/2'**
  String avatarAccessoryCount(int n);

  /// Aksesuar sayacının ekran okuyucu etiketi.
  ///
  /// In tr, this message translates to:
  /// **'2 aksesuardan {n} seçili'**
  String avatarAccessoryCountLabel(int n);

  /// Ten tonu adı.
  ///
  /// In tr, this message translates to:
  /// **'{n}. ton'**
  String avatarSkinTone(int n);

  /// Öneri panelinin başlığı.
  ///
  /// In tr, this message translates to:
  /// **'Bana öner'**
  String get avatarSuggestTitle;

  /// Öneri panelinin alt satırı (Oyun ve Cam).
  ///
  /// In tr, this message translates to:
  /// **'Sevdiklerini seç, 3 avatar gelsin'**
  String get avatarSuggestSubtitle;

  /// Öneri panelinin alt satırı ("siz" dili, Modern).
  ///
  /// In tr, this message translates to:
  /// **'Sevdiklerinizi seçin, 3 avatar gelsin'**
  String get avatarSuggestSubtitleFormal;

  /// Uğraşlar grup başlığı (Cam).
  ///
  /// In tr, this message translates to:
  /// **'Neler yapmayı seversin?'**
  String get avatarSuggestHobbies;

  /// Uğraşlar grup başlığı (Oyun).
  ///
  /// In tr, this message translates to:
  /// **'Neyi seversin?'**
  String get avatarSuggestHobbiesOyun;

  /// Uğraşlar grup başlığı (Modern).
  ///
  /// In tr, this message translates to:
  /// **'Neler yapmayı seversiniz?'**
  String get avatarSuggestHobbiesFormal;

  /// Renkler grup başlığı (Oyun ve Cam).
  ///
  /// In tr, this message translates to:
  /// **'Hangi renkleri seversin?'**
  String get avatarSuggestColors;

  /// Renkler grup başlığı ("siz" dili, Modern).
  ///
  /// In tr, this message translates to:
  /// **'Hangi renkleri seversiniz?'**
  String get avatarSuggestColorsFormal;

  /// Tarz grup başlığı (yalnız karakter).
  ///
  /// In tr, this message translates to:
  /// **'Tarz'**
  String get avatarSuggestStyle;

  /// Uğraş tercihi hapı.
  ///
  /// In tr, this message translates to:
  /// **'Kitap'**
  String get avatarHobbyBooks;

  /// Uğraş tercihi hapı.
  ///
  /// In tr, this message translates to:
  /// **'Doğa'**
  String get avatarHobbyNature;

  /// Uğraş tercihi hapı.
  ///
  /// In tr, this message translates to:
  /// **'Spor'**
  String get avatarHobbySports;

  /// Uğraş tercihi hapı.
  ///
  /// In tr, this message translates to:
  /// **'Müzik'**
  String get avatarHobbyMusic;

  /// Uğraş tercihi hapı.
  ///
  /// In tr, this message translates to:
  /// **'Bahçe'**
  String get avatarHobbyGarden;

  /// Uğraş tercihi hapı.
  ///
  /// In tr, this message translates to:
  /// **'Sanat'**
  String get avatarHobbyArt;

  /// Uğraş tercihi hapı.
  ///
  /// In tr, this message translates to:
  /// **'Teknoloji'**
  String get avatarHobbyTechnology;

  /// Uğraş tercihi hapı.
  ///
  /// In tr, this message translates to:
  /// **'Mutfak'**
  String get avatarHobbyCooking;

  /// Uğraş tercihi hapı.
  ///
  /// In tr, this message translates to:
  /// **'Zanaat'**
  String get avatarHobbyCraft;

  /// Uğraş tercihi hapı.
  ///
  /// In tr, this message translates to:
  /// **'Hayvanlar'**
  String get avatarHobbyAnimals;

  /// Tarz tercihi hapı.
  ///
  /// In tr, this message translates to:
  /// **'Günlük'**
  String get avatarStyleCasual;

  /// Tarz tercihi hapı.
  ///
  /// In tr, this message translates to:
  /// **'Rahat'**
  String get avatarStyleCozy;

  /// Tarz tercihi hapı.
  ///
  /// In tr, this message translates to:
  /// **'Sportif'**
  String get avatarStyleSporty;

  /// Tarz tercihi hapı.
  ///
  /// In tr, this message translates to:
  /// **'Şık'**
  String get avatarStyleSmart;

  /// Tarz tercihi hapı.
  ///
  /// In tr, this message translates to:
  /// **'İş ve atölye'**
  String get avatarStyleWorkwear;

  /// Öneri düğmesi.
  ///
  /// In tr, this message translates to:
  /// **'Öner'**
  String get avatarSuggestAction;

  /// Sonuç varken öneri düğmesi.
  ///
  /// In tr, this message translates to:
  /// **'Yeniden öner'**
  String get avatarSuggestAgain;

  /// Hiç tercih seçilmemişken öneri düğmesinin altı (Oyun ve Cam).
  ///
  /// In tr, this message translates to:
  /// **'Hiçbir şey seçmezsen sade öneriler gelir.'**
  String get avatarSuggestEmptyHint;

  /// Hiç tercih seçilmemişken öneri düğmesinin altı ("siz" dili, Modern).
  ///
  /// In tr, this message translates to:
  /// **'Hiçbir şey seçmezseniz sade öneriler gelir.'**
  String get avatarSuggestEmptyHintFormal;

  /// Öneri sonuçlarının ekran okuyucu başlığı.
  ///
  /// In tr, this message translates to:
  /// **'Öneriler'**
  String get avatarSuggestResultTitle;

  /// Öneri kartının adı.
  ///
  /// In tr, this message translates to:
  /// **'Öneri {n}'**
  String avatarSuggestCardLabel(int n);

  /// Öneri kartının düğmesi.
  ///
  /// In tr, this message translates to:
  /// **'Uygula'**
  String get avatarSuggestApply;

  /// Öneri kartı düğmesinin ekran okuyucu etiketi.
  ///
  /// In tr, this message translates to:
  /// **'Uygula: Öneri {n}'**
  String avatarSuggestApplyLabel(int n);

  /// Öneri kaynağı: tercihlerden (Oyun ve Cam).
  ///
  /// In tr, this message translates to:
  /// **'Seçimine göre'**
  String get avatarSourceRuleBased;

  /// Öneri kaynağı: tercihlerden ("siz" dili, Modern).
  ///
  /// In tr, this message translates to:
  /// **'Seçiminize göre'**
  String get avatarSourceRuleBasedFormal;

  /// Öneri kaynağı: nötr yerel aday.
  ///
  /// In tr, this message translates to:
  /// **'Sade öneri'**
  String get avatarSourceLocalDefault;

  /// Karakter önerilerinin altındaki not.
  ///
  /// In tr, this message translates to:
  /// **'Ten, saç, başlık, sakal ve yüz aynı kalır.'**
  String get avatarSuggestUnchangedNote;

  /// Amblem önerilerinin altındaki not.
  ///
  /// In tr, this message translates to:
  /// **'Motif, desen, çerçeve ve palet önerilir.'**
  String get avatarSuggestUnchangedNoteEmblem;

  /// Ekran okuyucu duyurusu: gerçek öneri sayısı.
  ///
  /// In tr, this message translates to:
  /// **'{count} öneri hazır.'**
  String avatarSuggestReady(int count);

  /// "Geri al" sonrası ekran okuyucu duyurusu.
  ///
  /// In tr, this message translates to:
  /// **'Son değişiklik geri alındı.'**
  String get avatarUndoDone;

  /// Üçten az öneri çıktı (Oyun ve Cam).
  ///
  /// In tr, this message translates to:
  /// **'{n} farklı öneri çıktı. Daha fazlası için seçimlerini değiştir ya da kendin oluştur.'**
  String avatarSuggestPartial(int n);

  /// Üçten az öneri çıktı ("siz" dili, Modern).
  ///
  /// In tr, this message translates to:
  /// **'{n} farklı öneri çıktı. Daha fazlası için seçimlerinizi değiştirin ya da kendiniz oluşturun.'**
  String avatarSuggestPartialFormal(int n);

  /// Kısmi sonuçta bölümlere götüren düğme.
  ///
  /// In tr, this message translates to:
  /// **'Elle oluştur'**
  String get avatarSuggestPartialAction;

  /// Hiç öneri yok (Oyun ve Cam).
  ///
  /// In tr, this message translates to:
  /// **'Öneri çıkmadı. Elle oluşturabilirsin.'**
  String get avatarSuggestNone;

  /// Hiç öneri yok ("siz" dili, Modern).
  ///
  /// In tr, this message translates to:
  /// **'Öneri çıkmadı. Elle oluşturabilirsiniz.'**
  String get avatarSuggestNoneFormal;

  /// Öneri uygulandıktan sonraki satır.
  ///
  /// In tr, this message translates to:
  /// **'Öneri uygulandı.'**
  String get avatarSuggestApplied;

  /// Kapalı öneri panelinin ekran okuyucu ipucu.
  ///
  /// In tr, this message translates to:
  /// **'Aç'**
  String get avatarSuggestExpandHint;

  /// Açık öneri panelinin ekran okuyucu ipucu.
  ///
  /// In tr, this message translates to:
  /// **'Kapat'**
  String get avatarSuggestCollapseHint;

  /// Alt çubuğun birincil düğmesi.
  ///
  /// In tr, this message translates to:
  /// **'Bu avatarı kullan'**
  String get avatarComposerUse;

  /// Alt çubuğun ikincil düğmesi.
  ///
  /// In tr, this message translates to:
  /// **'Vazgeç'**
  String get avatarComposerCancel;

  /// Kaydetmeden çıkış onayı başlığı.
  ///
  /// In tr, this message translates to:
  /// **'Değişiklikler atılsın mı?'**
  String get avatarDiscardTitle;

  /// Kaydetmeden çıkış onayı gövdesi (Oyun ve Cam).
  ///
  /// In tr, this message translates to:
  /// **'Kurduğun avatar kullanılmaz. Profildeki seçimin olduğu gibi kalır.'**
  String get avatarDiscardBody;

  /// Kaydetmeden çıkış onayı gövdesi ("siz" dili, Modern).
  ///
  /// In tr, this message translates to:
  /// **'Kurduğunuz avatar kullanılmaz. Profildeki seçiminiz olduğu gibi kalır.'**
  String get avatarDiscardBodyFormal;

  /// Onay kutusunun ikincil düğmesi.
  ///
  /// In tr, this message translates to:
  /// **'Değişiklikleri at'**
  String get avatarDiscardConfirm;

  /// Onay kutusunun birincil düğmesi.
  ///
  /// In tr, this message translates to:
  /// **'Düzenlemeye dön'**
  String get avatarDiscardKeep;

  /// İkinci el aksesuarı uyarısı.
  ///
  /// In tr, this message translates to:
  /// **'Bir elde yalnız bir şey tutulur.'**
  String get avatarHandConflictTitle;

  /// İkinci el aksesuarı uyarısının gövdesi (Oyun ve Cam).
  ///
  /// In tr, this message translates to:
  /// **'Avatarın elinde şu an {current} var.'**
  String avatarHandConflictBody(String current);

  /// İkinci el aksesuarı uyarısının gövdesi ("siz" dili, Modern).
  ///
  /// In tr, this message translates to:
  /// **'Avatarınızın elinde şu an {current} var.'**
  String avatarHandConflictBodyFormal(String current);

  /// Uyarıdaki değiştir düğmesi.
  ///
  /// In tr, this message translates to:
  /// **'{current} yerine {next}'**
  String avatarHandConflictReplace(String current, String next);

  /// Uyarıdaki vazgeç düğmesi.
  ///
  /// In tr, this message translates to:
  /// **'{current} kalsın'**
  String avatarHandConflictKeep(String current);

  /// Üçüncü aksesuara dokununca (Oyun ve Cam).
  ///
  /// In tr, this message translates to:
  /// **'En çok 2 aksesuar seçilir. Önce birini kaldır.'**
  String get avatarAccessoryLimit;

  /// Üçüncü aksesuara dokununca ("siz" dili, Modern).
  ///
  /// In tr, this message translates to:
  /// **'En çok 2 aksesuar seçilir. Önce birini kaldırın.'**
  String get avatarAccessoryLimitFormal;

  /// Kaldırılmış parça notu.
  ///
  /// In tr, this message translates to:
  /// **'Bu parça artık yok, yerine şunu önerelim'**
  String get avatarRetiredTitle;

  /// Kaldırılmış parça notunun gövdesi (Oyun ve Cam).
  ///
  /// In tr, this message translates to:
  /// **'Avatarın şimdilik olduğu gibi duruyor.'**
  String get avatarRetiredBody;

  /// Kaldırılmış parça notunun gövdesi ("siz" dili, Modern).
  ///
  /// In tr, this message translates to:
  /// **'Avatarınız şimdilik olduğu gibi duruyor.'**
  String get avatarRetiredBodyFormal;

  /// Kaldırılmış parçanın yerine öneriyi kabul eder.
  ///
  /// In tr, this message translates to:
  /// **'Değiştir'**
  String get avatarRetiredReplace;

  /// Kaldırılmış parçayı şimdilik tutar.
  ///
  /// In tr, this message translates to:
  /// **'Böyle kalsın'**
  String get avatarRetiredKeep;

  /// "Elle oluştur" kartı: bu formda saklanan kurulu avatarı yeniden seçer (Oyun ve Cam).
  ///
  /// In tr, this message translates to:
  /// **'Kurduğun avatarı kullan'**
  String get avatarComposeReuse;

  /// Kurulu avatarı yeniden seçme ("siz" dili, Modern).
  ///
  /// In tr, this message translates to:
  /// **'Kurduğunuz avatarı kullanın'**
  String get avatarComposeReuseFormal;

  /// Kendi metni olmayan uyumsuz parça çiftinin nedeni.
  ///
  /// In tr, this message translates to:
  /// **'Başka bir parçayla birlikte kullanılamaz'**
  String get avatarIncompatibleOther;

  /// Kaldırılmış parçanın yerine önerilen parçaların adları.
  ///
  /// In tr, this message translates to:
  /// **'Yerine öneri: {parts}.'**
  String avatarRetiredSuggest(String parts);

  /// Yerine öneri olmayan kaldırılmış aksesuarların adları.
  ///
  /// In tr, this message translates to:
  /// **'Çıkarılacak: {parts}.'**
  String avatarRetiredRemove(String parts);

  /// "Elle oluştur" sekmesi kartının başlığı (Oyun ve Cam).
  ///
  /// In tr, this message translates to:
  /// **'Parçaları kendin seç'**
  String get avatarComposeCardTitle;

  /// "Elle oluştur" sekmesi kartının başlığı ("siz" dili, Modern).
  ///
  /// In tr, this message translates to:
  /// **'Parçaları kendiniz seçin'**
  String get avatarComposeCardTitleFormal;

  /// "Elle oluştur" sekmesi kartının açıklaması (Oyun ve Cam).
  ///
  /// In tr, this message translates to:
  /// **'Kıyafet, zemin, aksesuar ve renkleri sen seç.'**
  String get avatarComposeCardBody;

  /// "Elle oluştur" sekmesi kartının açıklaması ("siz" dili, Modern).
  ///
  /// In tr, this message translates to:
  /// **'Kıyafet, zemin, aksesuar ve renkleri siz seçin.'**
  String get avatarComposeCardBodyFormal;

  /// "Elle oluştur" sekmesi kartının düğmesi (Oyun ve Cam).
  ///
  /// In tr, this message translates to:
  /// **'Avatarını kur'**
  String get avatarComposeCardAction;

  /// "Elle oluştur" sekmesi kartının düğmesi ("siz" dili, Modern).
  ///
  /// In tr, this message translates to:
  /// **'Avatarınızı kurun'**
  String get avatarComposeCardActionFormal;

  /// Kurulmuş avatar seçiliyken kartın düğmesi.
  ///
  /// In tr, this message translates to:
  /// **'Avatarı düzenle'**
  String get avatarComposeCardEdit;

  /// Kurulmuş avatar seçiliyken kartın başlığı (Oyun ve Cam).
  ///
  /// In tr, this message translates to:
  /// **'Kurduğun avatar seçili'**
  String get avatarComposeCardSelected;

  /// Kurulmuş avatar seçiliyken kartın başlığı ("siz" dili, Modern).
  ///
  /// In tr, this message translates to:
  /// **'Kurduğunuz avatar seçili'**
  String get avatarComposeCardSelectedFormal;

  /// Kurulmuş avatar seçiliyken kartın notu.
  ///
  /// In tr, this message translates to:
  /// **'Profili kaydedince bu avatar kullanılır.'**
  String get avatarComposeCardSaveNote;

  /// Avatar parçası adı: face.gulumseyen.
  ///
  /// In tr, this message translates to:
  /// **'Gülümseyen'**
  String get avatarPartFaceGulumseyen;

  /// Avatar parçası adı: face.nese.
  ///
  /// In tr, this message translates to:
  /// **'Neşeli'**
  String get avatarPartFaceNese;

  /// Avatar parçası adı: face.sakin.
  ///
  /// In tr, this message translates to:
  /// **'Sakin'**
  String get avatarPartFaceSakin;

  /// Avatar parçası adı: face.merakli.
  ///
  /// In tr, this message translates to:
  /// **'Meraklı'**
  String get avatarPartFaceMerakli;

  /// Avatar parçası adı: face.utangac.
  ///
  /// In tr, this message translates to:
  /// **'Utangaç'**
  String get avatarPartFaceUtangac;

  /// Avatar parçası adı: face.gozkirpan.
  ///
  /// In tr, this message translates to:
  /// **'Göz kırpan'**
  String get avatarPartFaceGozkirpan;

  /// Avatar parçası adı: face.dusunceli.
  ///
  /// In tr, this message translates to:
  /// **'Düşünceli'**
  String get avatarPartFaceDusunceli;

  /// Avatar parçası adı: face.kahkaha.
  ///
  /// In tr, this message translates to:
  /// **'Gülen'**
  String get avatarPartFaceKahkaha;

  /// Avatar parçası adı: hair.uzun.
  ///
  /// In tr, this message translates to:
  /// **'Uzun'**
  String get avatarPartHairUzun;

  /// Avatar parçası adı: hair.dalgali.
  ///
  /// In tr, this message translates to:
  /// **'Dalgalı'**
  String get avatarPartHairDalgali;

  /// Avatar parçası adı: hair.topuz.
  ///
  /// In tr, this message translates to:
  /// **'Topuz'**
  String get avatarPartHairTopuz;

  /// Avatar parçası adı: hair.kare.
  ///
  /// In tr, this message translates to:
  /// **'Küt'**
  String get avatarPartHairKare;

  /// Avatar parçası adı: hair.orgu.
  ///
  /// In tr, this message translates to:
  /// **'Örgülü'**
  String get avatarPartHairOrgu;

  /// Avatar parçası adı: hair.atkuyrugu.
  ///
  /// In tr, this message translates to:
  /// **'At kuyruğu'**
  String get avatarPartHairAtkuyrugu;

  /// Avatar parçası adı: hair.yarim_topuz.
  ///
  /// In tr, this message translates to:
  /// **'Yarım topuz'**
  String get avatarPartHairYarimTopuz;

  /// Avatar parçası adı: hair.kivircik_uzun.
  ///
  /// In tr, this message translates to:
  /// **'Uzun kıvırcık'**
  String get avatarPartHairKivircikUzun;

  /// Avatar parçası adı: hair.percemli.
  ///
  /// In tr, this message translates to:
  /// **'Kâküllü'**
  String get avatarPartHairPercemli;

  /// Avatar parçası adı: hair.kivircik.
  ///
  /// In tr, this message translates to:
  /// **'Kıvırcık'**
  String get avatarPartHairKivircik;

  /// Avatar parçası adı: hair.afro.
  ///
  /// In tr, this message translates to:
  /// **'Afro'**
  String get avatarPartHairAfro;

  /// Avatar parçası adı: hair.kisa.
  ///
  /// In tr, this message translates to:
  /// **'Kısa'**
  String get avatarPartHairKisa;

  /// Avatar parçası adı: hair.yan_ayrik.
  ///
  /// In tr, this message translates to:
  /// **'Yana ayrık'**
  String get avatarPartHairYanAyrik;

  /// Avatar parçası adı: hair.kume.
  ///
  /// In tr, this message translates to:
  /// **'Dağınık'**
  String get avatarPartHairKume;

  /// Avatar parçası adı: hair.tarak.
  ///
  /// In tr, this message translates to:
  /// **'Taranmış'**
  String get avatarPartHairTarak;

  /// Avatar parçası adı: hair.dalgali_kisa.
  ///
  /// In tr, this message translates to:
  /// **'Dalgalı'**
  String get avatarPartHairDalgaliKisa;

  /// Avatar parçası adı: hair.dazlak.
  ///
  /// In tr, this message translates to:
  /// **'Saçsız'**
  String get avatarPartHairDazlak;

  /// Avatar parçası adı: haircolor.siyah.
  ///
  /// In tr, this message translates to:
  /// **'Siyah'**
  String get avatarPartHaircolorSiyah;

  /// Avatar parçası adı: haircolor.koyu_kahve.
  ///
  /// In tr, this message translates to:
  /// **'Koyu kahve'**
  String get avatarPartHaircolorKoyuKahve;

  /// Avatar parçası adı: haircolor.kahve.
  ///
  /// In tr, this message translates to:
  /// **'Kahve'**
  String get avatarPartHaircolorKahve;

  /// Avatar parçası adı: haircolor.kumral.
  ///
  /// In tr, this message translates to:
  /// **'Kumral'**
  String get avatarPartHaircolorKumral;

  /// Avatar parçası adı: haircolor.kizil.
  ///
  /// In tr, this message translates to:
  /// **'Kızıl'**
  String get avatarPartHaircolorKizil;

  /// Avatar parçası adı: haircolor.sari.
  ///
  /// In tr, this message translates to:
  /// **'Sarı'**
  String get avatarPartHaircolorSari;

  /// Avatar parçası adı: haircolor.kir.
  ///
  /// In tr, this message translates to:
  /// **'Kır'**
  String get avatarPartHaircolorKir;

  /// Avatar parçası adı: headwear.yok.
  ///
  /// In tr, this message translates to:
  /// **'Yok'**
  String get avatarPartHeadwearYok;

  /// Avatar parçası adı: headwear.basortusu.
  ///
  /// In tr, this message translates to:
  /// **'Başörtüsü'**
  String get avatarPartHeadwearBasortusu;

  /// Avatar parçası adı: headwear.basortusu_ince.
  ///
  /// In tr, this message translates to:
  /// **'İnce başörtüsü'**
  String get avatarPartHeadwearBasortusuInce;

  /// Avatar parçası adı: headwear.basortusu_sal.
  ///
  /// In tr, this message translates to:
  /// **'Şal'**
  String get avatarPartHeadwearBasortusuSal;

  /// Avatar parçası adı: headwear.basortusu_bagli.
  ///
  /// In tr, this message translates to:
  /// **'Bağlı başörtüsü'**
  String get avatarPartHeadwearBasortusuBagli;

  /// Avatar parçası adı: headwear.bere.
  ///
  /// In tr, this message translates to:
  /// **'Bere'**
  String get avatarPartHeadwearBere;

  /// Avatar parçası adı: headwear.kasket.
  ///
  /// In tr, this message translates to:
  /// **'Kasket'**
  String get avatarPartHeadwearKasket;

  /// Avatar parçası adı: headwear.hasir.
  ///
  /// In tr, this message translates to:
  /// **'Hasır şapka'**
  String get avatarPartHeadwearHasir;

  /// Avatar parçası adı: headwear.bandana.
  ///
  /// In tr, this message translates to:
  /// **'Bandana'**
  String get avatarPartHeadwearBandana;

  /// Avatar parçası adı: headwear.takke.
  ///
  /// In tr, this message translates to:
  /// **'Takke'**
  String get avatarPartHeadwearTakke;

  /// Avatar parçası adı: headwear.takke_islemeli.
  ///
  /// In tr, this message translates to:
  /// **'İşlemeli takke'**
  String get avatarPartHeadwearTakkeIslemeli;

  /// Avatar parçası adı: beard.yok.
  ///
  /// In tr, this message translates to:
  /// **'Yok'**
  String get avatarPartBeardYok;

  /// Avatar parçası adı: beard.kirli.
  ///
  /// In tr, this message translates to:
  /// **'Hafif'**
  String get avatarPartBeardKirli;

  /// Avatar parçası adı: beard.kisa.
  ///
  /// In tr, this message translates to:
  /// **'Kısa'**
  String get avatarPartBeardKisa;

  /// Avatar parçası adı: beard.dolgun.
  ///
  /// In tr, this message translates to:
  /// **'Dolgun'**
  String get avatarPartBeardDolgun;

  /// Avatar parçası adı: beard.biyik.
  ///
  /// In tr, this message translates to:
  /// **'Bıyık'**
  String get avatarPartBeardBiyik;

  /// Avatar parçası adı: beard.keci.
  ///
  /// In tr, this message translates to:
  /// **'Keçi sakal'**
  String get avatarPartBeardKeci;

  /// Avatar parçası adı: outfit.tisort.
  ///
  /// In tr, this message translates to:
  /// **'Tişört'**
  String get avatarPartOutfitTisort;

  /// Avatar parçası adı: outfit.kazak.
  ///
  /// In tr, this message translates to:
  /// **'Kazak'**
  String get avatarPartOutfitKazak;

  /// Avatar parçası adı: outfit.kapusonlu.
  ///
  /// In tr, this message translates to:
  /// **'Kapüşonlu'**
  String get avatarPartOutfitKapusonlu;

  /// Avatar parçası adı: outfit.gomlek.
  ///
  /// In tr, this message translates to:
  /// **'Gömlek'**
  String get avatarPartOutfitGomlek;

  /// Avatar parçası adı: outfit.tulum.
  ///
  /// In tr, this message translates to:
  /// **'Tulum'**
  String get avatarPartOutfitTulum;

  /// Avatar parçası adı: outfit.hirka.
  ///
  /// In tr, this message translates to:
  /// **'Hırka'**
  String get avatarPartOutfitHirka;

  /// Avatar parçası adı: outfit.polo.
  ///
  /// In tr, this message translates to:
  /// **'Polo yaka'**
  String get avatarPartOutfitPolo;

  /// Avatar parçası adı: outfit.spor.
  ///
  /// In tr, this message translates to:
  /// **'Spor'**
  String get avatarPartOutfitSpor;

  /// Avatar parçası adı: outfit.ceket.
  ///
  /// In tr, this message translates to:
  /// **'Ceket'**
  String get avatarPartOutfitCeket;

  /// Avatar parçası adı: outfit.yelek.
  ///
  /// In tr, this message translates to:
  /// **'Yelek'**
  String get avatarPartOutfitYelek;

  /// Avatar parçası adı: outfit.bogazli.
  ///
  /// In tr, this message translates to:
  /// **'Boğazlı'**
  String get avatarPartOutfitBogazli;

  /// Avatar parçası adı: outfit.hakim.
  ///
  /// In tr, this message translates to:
  /// **'Hâkim yaka'**
  String get avatarPartOutfitHakim;

  /// Avatar parçası adı: outfit.takim.
  ///
  /// In tr, this message translates to:
  /// **'Takım'**
  String get avatarPartOutfitTakim;

  /// Avatar parçası adı: outfit.palto.
  ///
  /// In tr, this message translates to:
  /// **'Palto'**
  String get avatarPartOutfitPalto;

  /// Avatar parçası adı: outfit.onluk.
  ///
  /// In tr, this message translates to:
  /// **'Önlük'**
  String get avatarPartOutfitOnluk;

  /// Avatar parçası adı: acc.gozluk.
  ///
  /// In tr, this message translates to:
  /// **'Gözlük'**
  String get avatarPartAccGozluk;

  /// Avatar parçası adı: acc.gozluk_kose.
  ///
  /// In tr, this message translates to:
  /// **'Köşeli gözlük'**
  String get avatarPartAccGozlukKose;

  /// Avatar parçası adı: acc.gunes_gozlugu.
  ///
  /// In tr, this message translates to:
  /// **'Güneş gözlüğü'**
  String get avatarPartAccGunesGozlugu;

  /// Avatar parçası adı: acc.kulaklik.
  ///
  /// In tr, this message translates to:
  /// **'Kulaklık'**
  String get avatarPartAccKulaklik;

  /// Avatar parçası adı: acc.atki.
  ///
  /// In tr, this message translates to:
  /// **'Atkı'**
  String get avatarPartAccAtki;

  /// Avatar parçası adı: acc.kitap.
  ///
  /// In tr, this message translates to:
  /// **'Kitap'**
  String get avatarPartAccKitap;

  /// Avatar parçası adı: acc.top.
  ///
  /// In tr, this message translates to:
  /// **'Top'**
  String get avatarPartAccTop;

  /// Avatar parçası adı: acc.fidan.
  ///
  /// In tr, this message translates to:
  /// **'Fidan'**
  String get avatarPartAccFidan;

  /// Avatar parçası adı: acc.firca.
  ///
  /// In tr, this message translates to:
  /// **'Fırça'**
  String get avatarPartAccFirca;

  /// Avatar parçası adı: acc.kamera.
  ///
  /// In tr, this message translates to:
  /// **'Kamera'**
  String get avatarPartAccKamera;

  /// Avatar parçası adı: acc.bilgisayar.
  ///
  /// In tr, this message translates to:
  /// **'Bilgisayar'**
  String get avatarPartAccBilgisayar;

  /// Avatar parçası adı: acc.kalem.
  ///
  /// In tr, this message translates to:
  /// **'Kalem'**
  String get avatarPartAccKalem;

  /// Avatar parçası adı: acc.cicek.
  ///
  /// In tr, this message translates to:
  /// **'Çiçek'**
  String get avatarPartAccCicek;

  /// Avatar parçası adı: acc.fincan.
  ///
  /// In tr, this message translates to:
  /// **'Fincan'**
  String get avatarPartAccFincan;

  /// Avatar parçası adı: acc.mutfak.
  ///
  /// In tr, this message translates to:
  /// **'Çırpıcı'**
  String get avatarPartAccMutfak;

  /// Avatar parçası adı: acc.alet.
  ///
  /// In tr, this message translates to:
  /// **'Alet'**
  String get avatarPartAccAlet;

  /// Avatar parçası adı: acc.gunes_gozlugu_damla.
  ///
  /// In tr, this message translates to:
  /// **'Damla güneş gözlüğü'**
  String get avatarPartAccGunesGozluguDamla;

  /// Avatar parçası adı: acc.gunes_gozlugu_kare.
  ///
  /// In tr, this message translates to:
  /// **'Kare güneş gözlüğü'**
  String get avatarPartAccGunesGozluguKare;

  /// Avatar parçası adı: acc.gunes_gozlugu_yuvarlak.
  ///
  /// In tr, this message translates to:
  /// **'Yuvarlak güneş gözlüğü'**
  String get avatarPartAccGunesGozluguYuvarlak;

  /// Avatar parçası adı: acc.gunes_gozlugu_spor.
  ///
  /// In tr, this message translates to:
  /// **'Spor güneş gözlüğü'**
  String get avatarPartAccGunesGozluguSpor;

  /// Avatar parçası adı: pal.turkuaz.
  ///
  /// In tr, this message translates to:
  /// **'Turkuaz'**
  String get avatarPartPalTurkuaz;

  /// Avatar parçası adı: pal.lacivert.
  ///
  /// In tr, this message translates to:
  /// **'Lacivert'**
  String get avatarPartPalLacivert;

  /// Avatar parçası adı: pal.yesil.
  ///
  /// In tr, this message translates to:
  /// **'Yeşil'**
  String get avatarPartPalYesil;

  /// Avatar parçası adı: pal.bordo.
  ///
  /// In tr, this message translates to:
  /// **'Bordo'**
  String get avatarPartPalBordo;

  /// Avatar parçası adı: pal.mor.
  ///
  /// In tr, this message translates to:
  /// **'Mor'**
  String get avatarPartPalMor;

  /// Avatar parçası adı: pal.turuncu.
  ///
  /// In tr, this message translates to:
  /// **'Turuncu'**
  String get avatarPartPalTuruncu;

  /// Avatar parçası adı: pal.sari.
  ///
  /// In tr, this message translates to:
  /// **'Sarı'**
  String get avatarPartPalSari;

  /// Avatar parçası adı: pal.gri.
  ///
  /// In tr, this message translates to:
  /// **'Gri'**
  String get avatarPartPalGri;

  /// Avatar parçası adı: bg.duz.
  ///
  /// In tr, this message translates to:
  /// **'Düz'**
  String get avatarPartBgDuz;

  /// Avatar parçası adı: bg.pastel.
  ///
  /// In tr, this message translates to:
  /// **'Pastel'**
  String get avatarPartBgPastel;

  /// Avatar parçası adı: bg.gokyuzu.
  ///
  /// In tr, this message translates to:
  /// **'Gökyüzü'**
  String get avatarPartBgGokyuzu;

  /// Avatar parçası adı: bg.bahce.
  ///
  /// In tr, this message translates to:
  /// **'Bahçe'**
  String get avatarPartBgBahce;

  /// Avatar parçası adı: bg.deniz.
  ///
  /// In tr, this message translates to:
  /// **'Deniz'**
  String get avatarPartBgDeniz;

  /// Avatar parçası adı: bg.dag.
  ///
  /// In tr, this message translates to:
  /// **'Dağ'**
  String get avatarPartBgDag;

  /// Avatar parçası adı: bg.gece.
  ///
  /// In tr, this message translates to:
  /// **'Gece'**
  String get avatarPartBgGece;

  /// Avatar parçası adı: bg.gunbatimi.
  ///
  /// In tr, this message translates to:
  /// **'Gün batımı'**
  String get avatarPartBgGunbatimi;

  /// Avatar parçası adı: bg.sehir.
  ///
  /// In tr, this message translates to:
  /// **'Şehir'**
  String get avatarPartBgSehir;

  /// Avatar parçası adı: bg.kutuphane.
  ///
  /// In tr, this message translates to:
  /// **'Kütüphane'**
  String get avatarPartBgKutuphane;

  /// Avatar parçası adı: bg.atolye.
  ///
  /// In tr, this message translates to:
  /// **'Atölye'**
  String get avatarPartBgAtolye;

  /// Avatar parçası adı: motif.hatem.
  ///
  /// In tr, this message translates to:
  /// **'Hatem'**
  String get avatarPartMotifHatem;

  /// Avatar parçası adı: motif.hilal.
  ///
  /// In tr, this message translates to:
  /// **'Hilal'**
  String get avatarPartMotifHilal;

  /// Avatar parçası adı: motif.kandil.
  ///
  /// In tr, this message translates to:
  /// **'Kandil'**
  String get avatarPartMotifKandil;

  /// Avatar parçası adı: motif.kitap.
  ///
  /// In tr, this message translates to:
  /// **'Kitap'**
  String get avatarPartMotifKitap;

  /// Avatar parçası adı: motif.kubbe.
  ///
  /// In tr, this message translates to:
  /// **'Kubbe'**
  String get avatarPartMotifKubbe;

  /// Avatar parçası adı: motif.lale.
  ///
  /// In tr, this message translates to:
  /// **'Lale'**
  String get avatarPartMotifLale;

  /// Avatar parçası adı: motif.agac.
  ///
  /// In tr, this message translates to:
  /// **'Ağaç'**
  String get avatarPartMotifAgac;

  /// Avatar parçası adı: motif.yaprak.
  ///
  /// In tr, this message translates to:
  /// **'Yaprak'**
  String get avatarPartMotifYaprak;

  /// Avatar parçası adı: motif.dalga.
  ///
  /// In tr, this message translates to:
  /// **'Dalga'**
  String get avatarPartMotifDalga;

  /// Avatar parçası adı: motif.kedi.
  ///
  /// In tr, this message translates to:
  /// **'Kedi'**
  String get avatarPartMotifKedi;

  /// Avatar parçası adı: motif.kus.
  ///
  /// In tr, this message translates to:
  /// **'Kuş'**
  String get avatarPartMotifKus;

  /// Avatar parçası adı: motif.kelebek.
  ///
  /// In tr, this message translates to:
  /// **'Kelebek'**
  String get avatarPartMotifKelebek;

  /// Avatar parçası adı: pat.yok.
  ///
  /// In tr, this message translates to:
  /// **'Yok'**
  String get avatarPartPatYok;

  /// Avatar parçası adı: pat.cini.
  ///
  /// In tr, this message translates to:
  /// **'Çini'**
  String get avatarPartPatCini;

  /// Avatar parçası adı: pat.nokta.
  ///
  /// In tr, this message translates to:
  /// **'Nokta'**
  String get avatarPartPatNokta;

  /// Avatar parçası adı: pat.serit.
  ///
  /// In tr, this message translates to:
  /// **'Şerit'**
  String get avatarPartPatSerit;

  /// Avatar parçası adı: frame.daire.
  ///
  /// In tr, this message translates to:
  /// **'Daire'**
  String get avatarPartFrameDaire;

  /// Avatar parçası adı: frame.sekizgen.
  ///
  /// In tr, this message translates to:
  /// **'Sekizgen'**
  String get avatarPartFrameSekizgen;

  /// Avatar parçası adı: frame.kemer.
  ///
  /// In tr, this message translates to:
  /// **'Kemer'**
  String get avatarPartFrameKemer;

  /// Avatar parçası adı: frame.yildiz8.
  ///
  /// In tr, this message translates to:
  /// **'Yıldız'**
  String get avatarPartFrameYildiz8;

  /// Veri ya da içerik açılamadığında yeniden deneme düğmesi.
  ///
  /// In tr, this message translates to:
  /// **'Yeniden dene'**
  String get dataErrorRetry;

  /// Yeniden deneme başarısız olunca gösterilen not.
  ///
  /// In tr, this message translates to:
  /// **'Yine açılamadı.'**
  String get dataRetryFailed;

  /// Yeniden deneme sürerken düğme metni.
  ///
  /// In tr, this message translates to:
  /// **'Deneniyor…'**
  String get dataRetryBusy;

  /// Kayıtlar uygulamanın daha yeni sürümüyle yazılmışsa başlık.
  ///
  /// In tr, this message translates to:
  /// **'Uygulamayı güncelleyin'**
  String get dataNewerTitle;

  /// Daha yeni şema açıklaması.
  ///
  /// In tr, this message translates to:
  /// **'Bu cihazdaki kayıtlar uygulamanın daha yeni bir sürümüyle oluşturulmuş. Kayıtlara dokunulmadı. Uygulamayı güncelleyip yeniden açın. Bir büyüğünüzden yardım isteyin.'**
  String get dataNewerBody;

  /// Bozuk kullanıcı verisinde kurtarma ekranının başlığı.
  ///
  /// In tr, this message translates to:
  /// **'Kayıtlar okunamıyor'**
  String get recoveryTitle;

  /// Kurtarma ekranının açıklaması.
  ///
  /// In tr, this message translates to:
  /// **'Kayıt dosyası bozulmuş. Hiçbir şey silinmedi. Bir büyüğünüzden yardım isteyin.'**
  String get recoveryBody;

  /// Bozuk dosyada okunabilen profil sayısı.
  ///
  /// In tr, this message translates to:
  /// **'{count, plural, =1{Eski dosyada 1 profil var. Bu profil yeni kayda taşınamaz.} other{Eski dosyada {count} profil var. Bunlar yeni kayda taşınamaz.}}'**
  String recoveryReadableProfiles(int count);

  /// Geri yükleme vaat etmeyen not.
  ///
  /// In tr, this message translates to:
  /// **'Yedek yok. Eski puanlar geri gelmeyebilir.'**
  String get recoveryNoBackup;

  /// Yeni başla onayında, ikinci bozulmada eski kopya uyarısı.
  ///
  /// In tr, this message translates to:
  /// **'Daha önce saklanan eski kopya ise bu cihazdan kaldırılır. Bu geri alınamaz.'**
  String get recoveryHasOldCopy;

  /// Kurtarma ekranında boş kayıtla başlama düğmesi.
  ///
  /// In tr, this message translates to:
  /// **'Yeni başla'**
  String get recoveryStartFresh;

  /// Kurtarma ekranında kalıcı silme düğmesi.
  ///
  /// In tr, this message translates to:
  /// **'Kayıtları bu cihazdan kaldır'**
  String get recoveryRemove;

  /// Yeni başla onay kutusunun başlığı.
  ///
  /// In tr, this message translates to:
  /// **'Yeni başlansın mı?'**
  String get recoveryStartFreshTitle;

  /// Yeni başla onay metni.
  ///
  /// In tr, this message translates to:
  /// **'Profiller ve puanlar sıfırdan başlar. Şimdiki bozuk dosya silinmez, bu cihazda saklanır; sonra Profil bölümünden kaldırabilirsiniz.'**
  String get recoveryStartFreshBody;

  /// Kalıcı silme onay kutusunun başlığı.
  ///
  /// In tr, this message translates to:
  /// **'Kayıtlar kaldırılsın mı?'**
  String get recoveryRemoveTitle;

  /// Kalıcı silme onay metni.
  ///
  /// In tr, this message translates to:
  /// **'Eski profiller, puanlar ve rozetler silinir. Uygulama boş açılır. Bu geri alınamaz.'**
  String get recoveryRemoveBody;

  /// Silme onay düğmesi.
  ///
  /// In tr, this message translates to:
  /// **'Kaldır'**
  String get recoveryRemoveConfirm;

  /// Kenara alma ya da silme başarısızsa.
  ///
  /// In tr, this message translates to:
  /// **'İşlem tamamlanamadı. Uygulamayı kapatıp yeniden açın.'**
  String get recoveryActionFailed;

  /// Profil sekmesinde yalnız eski kopya varken görünen satır.
  ///
  /// In tr, this message translates to:
  /// **'Eski kayıt kopyasını kaldır'**
  String get oldCopyTitle;

  /// Eski kopya satırının açıklaması.
  ///
  /// In tr, this message translates to:
  /// **'Okunamayan eski dosya bu cihazda duruyor.'**
  String get oldCopyNote;

  /// Eski kopyayı silme onayının başlığı.
  ///
  /// In tr, this message translates to:
  /// **'Eski kopya kaldırılsın mı?'**
  String get oldCopyRemoveTitle;

  /// Eski kopyayı silme onay metni.
  ///
  /// In tr, this message translates to:
  /// **'Eski kayıt dosyası bu cihazdan kaldırılır. Şimdiki profiller ve puanlar etkilenmez. Bu işlem geri alınamaz.'**
  String get oldCopyRemoveBody;

  /// Ebeveyn kapısının kaydı okunamadığında gösterilen metin.
  ///
  /// In tr, this message translates to:
  /// **'Soru hazırlanamadı.'**
  String get parentGateLoadFailed;

  /// Ebeveyn kapısının nedeni: yeni başla.
  ///
  /// In tr, this message translates to:
  /// **'Yeni başlamak için'**
  String get parentGateReasonStartFresh;

  /// Ebeveyn kapısının nedeni: kayıt silme.
  ///
  /// In tr, this message translates to:
  /// **'Kayıtları kaldırmak için'**
  String get parentGateReasonRemoveData;

  /// Soru paketi eksik ya da bozukken başlık.
  ///
  /// In tr, this message translates to:
  /// **'Sorular yüklenemedi'**
  String get contentErrorTitle;

  /// Soru paketi hatası açıklaması.
  ///
  /// In tr, this message translates to:
  /// **'Soru paketi açılamadı. Profilin ve puanların duruyor. Yeniden dene; sorun sürerse bir büyüğünden uygulamayı güncellemesini iste.'**
  String get contentErrorBody;

  /// Soru paketi hatası açıklaması (siz dili).
  ///
  /// In tr, this message translates to:
  /// **'Soru paketi açılamadı. Profiliniz ve puanlarınız duruyor. Yeniden deneyin; sorun sürerse uygulamayı güncelleyin.'**
  String get contentErrorBodyFormal;

  /// Hakkında ekranının başlığı ve Profil sekmesindeki satır.
  ///
  /// In tr, this message translates to:
  /// **'Hakkında'**
  String get aboutTitle;

  /// Profil sekmesindeki Hakkında satırının açıklaması.
  ///
  /// In tr, this message translates to:
  /// **'Sürüm, kaynaklar, gizlilik ve lisanslar'**
  String get aboutLinkNote;

  /// Uygulama sürümü.
  ///
  /// In tr, this message translates to:
  /// **'Sürüm {version}'**
  String aboutVersion(String version);

  /// Uygulamanın kısa açıklaması.
  ///
  /// In tr, this message translates to:
  /// **'Kur\'an, ilmihal, fıkıh, hadis, siyer ve Risale-⁠i Nur konularında, internetsiz çalışan bir bilgi yarışması.'**
  String get aboutDescription;

  /// Künyede soru paketi bölümünün başlığı.
  ///
  /// In tr, this message translates to:
  /// **'Soru paketi'**
  String get aboutPackTitle;

  /// Kurulu soru paketinin sürümü.
  ///
  /// In tr, this message translates to:
  /// **'Paket sürümü {version}'**
  String aboutPackVersion(String version);

  /// Paket kaynak bilgisi taşımıyorsa.
  ///
  /// In tr, this message translates to:
  /// **'Bu pakette kaynak künyesi yok.'**
  String get aboutNoSources;

  /// Paket kullanılamıyorsa.
  ///
  /// In tr, this message translates to:
  /// **'Soru paketi yüklenemediği için kaynak künyesi gösterilemiyor.'**
  String get aboutPackUnavailable;

  /// Kaynağın yayınevi.
  ///
  /// In tr, this message translates to:
  /// **'Yayınevi: {value}'**
  String aboutSourcePublisher(String value);

  /// Kaynağın baskısı ya da çevirisi.
  ///
  /// In tr, this message translates to:
  /// **'Baskı ya da çeviri: {value}'**
  String aboutSourceEdition(String value);

  /// Hakkında kaynak listesinin altındaki not.
  ///
  /// In tr, this message translates to:
  /// **'Kaynak gösterilmesi, kurumların bu uygulamayı onayladığı anlamına gelmez.'**
  String get aboutSourcesDisclaimer;

  /// Kaynağın lisansı.
  ///
  /// In tr, this message translates to:
  /// **'Lisans: {value}'**
  String aboutSourceLicense(String value);

  /// Gizlilik özeti başlığı.
  ///
  /// In tr, this message translates to:
  /// **'Gizlilik'**
  String get aboutPrivacyTitle;

  /// Gizlilik özeti.
  ///
  /// In tr, this message translates to:
  /// **'Profiller ve puanlar yalnız bu cihazda tutulur.'**
  String get aboutPrivacyLocal;

  /// Gizlilik özeti.
  ///
  /// In tr, this message translates to:
  /// **'Reklam ve izleme yok.'**
  String get aboutPrivacyNoAds;

  /// Gizlilik özeti: yedek yok uyarısı.
  ///
  /// In tr, this message translates to:
  /// **'Yedek yoktur. Uygulama kaldırılırsa ya da verileri temizlenirse profil ve puanlar kaybolur.'**
  String get aboutPrivacyNoBackup;

  /// Lisans ekranının başlığı.
  ///
  /// In tr, this message translates to:
  /// **'Lisanslar'**
  String get licensesTitle;

  /// Lisans ekranına giden satırın açıklaması.
  ///
  /// In tr, this message translates to:
  /// **'Yazı tipi, görsel ve açık kaynak lisansları'**
  String get licensesLink;

  /// Lisans listesi hazırlanırken.
  ///
  /// In tr, this message translates to:
  /// **'Lisanslar yükleniyor'**
  String get licensesLoading;

  /// Lisans listesi boşsa.
  ///
  /// In tr, this message translates to:
  /// **'Gösterilecek lisans yok.'**
  String get licensesEmpty;

  /// Lisans listesi okunamazsa.
  ///
  /// In tr, this message translates to:
  /// **'Lisanslar okunamadı.'**
  String get licensesError;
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
