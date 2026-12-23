// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get appTitle => 'İlim Yolu';

  @override
  String get devPackLabel => 'Geliştirme paketi';

  @override
  String get dataErrorTitle => 'Veriler açılamadı';

  @override
  String get dataErrorBody =>
      'Hiçbir kayıt silinmedi. Uygulamayı kapatıp yeniden açın. Sorun sürerse uygulamayı güncelleyin. Bir büyüğünüzden yardım isteyin.';

  @override
  String answerOptionLabel(String letter, String text) {
    return '$letter şıkkı: $text';
  }

  @override
  String answerOptionLabelCorrect(String letter, String text) {
    return '$letter şıkkı: $text, doğru cevap';
  }

  @override
  String answerOptionLabelWrong(String letter, String text) {
    return '$letter şıkkı: $text, yanlış cevap';
  }

  @override
  String answerOptionLabelReveal(String letter, String text) {
    return '$letter şıkkı: $text, doğru şık';
  }

  @override
  String get timerRemainingLabel => 'Kalan süre';

  @override
  String timerRemainingValue(int seconds) {
    return '$seconds saniye';
  }

  @override
  String timerAnnouncement(int seconds) {
    return '$seconds saniye kaldı';
  }

  @override
  String timerSecondsShort(int seconds) {
    return '$seconds sn';
  }

  @override
  String get countdownReady => 'Hazır ol';

  @override
  String get countdownReadyOyun => 'Hazır ol!';

  @override
  String countdownStep(int number) {
    return '$number';
  }

  @override
  String get feedbackCorrect => 'Doğru!';

  @override
  String feedbackCorrectWithPoints(int points) {
    return 'Doğru! +$points';
  }

  @override
  String feedbackCorrectWithPointsModern(int points) {
    return 'Doğru · $points puan';
  }

  @override
  String get feedbackWrong => 'Yanlış';

  @override
  String get feedbackTimeUp => 'Süre doldu';

  @override
  String roundPointsRise(int points) {
    return '+$points';
  }

  @override
  String get roundReadingTitle => 'Önce soruyu oku';

  @override
  String get roundReadyButton => 'Hazırım';

  @override
  String get roundSoundMute => 'Sesleri kapat';

  @override
  String get roundSoundUnmute => 'Sesleri aç';

  @override
  String get roundReadAloudStop => 'Okumayı durdur';

  @override
  String get roundReadAloudReplay => 'Tekrar dinle';

  @override
  String get roundNextQuestion => 'Sonraki soru';

  @override
  String get roundFinishRound => 'Turu bitir';

  @override
  String roundSpeechChoice(int number, String text) {
    return '$number. şık: $text';
  }

  @override
  String roundAnnounceCorrect(int points) {
    return 'Doğru, +$points puan';
  }

  @override
  String roundAnnounceWrong(String answer) {
    return 'Yanlış. Doğru cevap: $answer';
  }

  @override
  String roundAnnounceTimeUp(String answer) {
    return 'Süre doldu. Doğru cevap: $answer';
  }

  @override
  String get questionReadAloud => 'Soruyu sesli oku';

  @override
  String questionTopicDifficulty(String topic, String difficulty) {
    return '$topic · $difficulty';
  }

  @override
  String get roundEndTitle => 'Tur bitti!';

  @override
  String get roundEndTitleModern => 'Tur bitti';

  @override
  String roundEndCounts(int correct, int wrong, int empty) {
    return '$correct doğru · $wrong yanlış · $empty boş';
  }

  @override
  String get roundEndPointsUnit => 'puan';

  @override
  String roundStarsLabel(int stars) {
    return '$stars yıldız';
  }

  @override
  String roundResultDotsLabel(int correct, int wrong, int empty) {
    return 'Soru sonuçları: $correct doğru, $wrong yanlış, $empty boş';
  }

  @override
  String get roundViewResult => 'Sonucu gör';

  @override
  String get roundSavingHint => 'Kaydediliyor…';

  @override
  String get roundPlayAgain => 'Tekrar oyna';

  @override
  String get roundPausedTitle => 'Ara verildi';

  @override
  String get roundResume => 'Devam Et';

  @override
  String get roundQuit => 'Turu bırak';

  @override
  String get roundSaveErrorTitle => 'Kayıt yapılamadı';

  @override
  String get roundSaveErrorBody =>
      'Sonucun henüz saklanmadı. Tekrar denersen hiçbir şey kaybolmaz.';

  @override
  String get roundSaveErrorBodyModern =>
      'Sonucunuz henüz saklanmadı. Tekrar denerseniz hiçbir şey kaybolmaz.';

  @override
  String get roundRetry => 'Tekrar dene';

  @override
  String get roundExit => 'Çık';

  @override
  String get roundExitLabel => 'Yarışmadan çık';

  @override
  String get roundExitConfirmTitle => 'Turdan çıkılsın mı?';

  @override
  String get roundExitConfirmBody => 'Bu tur kaydedilmez ve puanı sayılmaz.';

  @override
  String get roundStartFailedTitle => 'Tur başlatılamadı';

  @override
  String get roundStartFailedBody =>
      'Bu ayarlarla soru bulunamadı. Ana sayfadan ayarları değiştirip yeniden deneyebilirsin.';

  @override
  String get roundStartFailedBodyModern =>
      'Bu ayarlarla soru bulunamadı. Ana sayfadan ayarları değiştirip yeniden deneyebilirsiniz.';

  @override
  String get roundStartErrorBody =>
      'Sorular yüklenirken bir sorun oldu. Ana sayfaya dönüp yeniden deneyebilirsin.';

  @override
  String get roundStartErrorBodyModern =>
      'Sorular yüklenirken bir sorun oldu. Ana sayfaya dönüp yeniden deneyebilirsiniz.';

  @override
  String get roundBackHome => 'Ana sayfaya dön';

  @override
  String roundQuestionCounter(int number, int total) {
    return 'Soru $number / $total';
  }

  @override
  String roundQuestionCounterOyun(int number, int total) {
    return 'Soru $number/$total';
  }

  @override
  String roundInfoClassic(int seconds) {
    return 'Her soruya $seconds saniye var. Ne kadar hızlı, o kadar çok puan.';
  }

  @override
  String roundInfoClassicOyun(int seconds) {
    return 'Her soruya $seconds saniye! Ne kadar hızlı, o kadar çok puan!';
  }

  @override
  String roundInfoClassicModern(int seconds) {
    return 'Her soruya $seconds saniyeniz var. Ne kadar hızlı, o kadar çok puan.';
  }

  @override
  String roundInfoRelaxed(int seconds) {
    return 'Her soruya $seconds saniye var. Hızlı cevap daha çok puan getirir.';
  }

  @override
  String roundInfoRelaxedOyun(int seconds) {
    return 'Her soruya $seconds saniye! Hızlı cevap daha çok puan getirir.';
  }

  @override
  String roundInfoRelaxedModern(int seconds) {
    return 'Her soruya $seconds saniyeniz var. Hızlı cevap daha çok puan getirir.';
  }

  @override
  String roundInfoUntimed(int points) {
    return 'Süre sınırı yok. Her doğru cevap $points puan.';
  }

  @override
  String roundInfoUntimedOyun(int points) {
    return 'Süre yok, acele etme! Her doğru cevap $points puan.';
  }

  @override
  String get roundInfoReading =>
      'Önce soruyu oku, hazır olunca Hazırım\'a dokun.';

  @override
  String get roundInfoReadingOyun =>
      'Önce soruyu oku, hazır olunca Hazırım\'a bas!';

  @override
  String get roundInfoReadingModern =>
      'Önce soruyu okuyun, hazır olunca Hazırım\'a dokunun.';

  @override
  String get roundInfoPenalty =>
      'Yanlış cevap puan düşürür (iki şıklı sorular hariç).';

  @override
  String get roundInfoStreak =>
      'Art arda doğru cevaplar seri bonusu kazandırır.';

  @override
  String get roundInfoStreakOyun => 'Art arda bil, seri bonusu kazan!';

  @override
  String get stepperDecrease => 'Azalt';

  @override
  String get stepperIncrease => 'Artır';

  @override
  String get scoreLabel => 'Puan';

  @override
  String scoreValue(int points) {
    final intl.NumberFormat pointsNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String pointsString = pointsNumberFormat.format(points);

    return '$pointsString';
  }

  @override
  String scoreValueOverflowing(int points) {
    final intl.NumberFormat pointsNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String pointsString = pointsNumberFormat.format(points);

    return '$pointsString, taştı';
  }

  @override
  String get scoreOverflow => 'Taştı!';

  @override
  String get scoreOverflowModern => 'Taştı';

  @override
  String streakBadgeText(int level) {
    return 'x$level';
  }

  @override
  String streakBadgeLabel(int level) {
    return 'Seri $level';
  }

  @override
  String get navLabel => 'Ana gezinme';

  @override
  String get navHome => 'Ana sayfa';

  @override
  String get navLeaderboard => 'Sıralama';

  @override
  String get navProfile => 'Profil';

  @override
  String get avatarTabCharacter => 'Karakter';

  @override
  String get avatarTabEmblem => 'Amblem';

  @override
  String get avatarTabCompose => 'Elle oluştur';

  @override
  String get avatarPickerTitleOyun => 'Avatarını seç';

  @override
  String get avatarPickerTitleCam => 'Avatarın';

  @override
  String get avatarPickerTitleModern => 'Avatarınız';

  @override
  String get avatarPickerLabel => 'Avatar seç';

  @override
  String get avatarDede => 'Dede';

  @override
  String get avatarNine => 'Nine';

  @override
  String get avatarErkekCocuk => 'Erkek çocuk';

  @override
  String get avatarErkekKivircik => 'Kıvırcık saçlı erkek';

  @override
  String get avatarErkekSakalli => 'Sakallı erkek';

  @override
  String get avatarGencErkek => 'Genç erkek';

  @override
  String get avatarGencKiz => 'Genç kız';

  @override
  String get avatarKadinBasortulu => 'Başörtülü kadın';

  @override
  String get avatarKizBasortulu => 'Başörtülü kız';

  @override
  String get avatarKizSacli => 'Saçlı kız';

  @override
  String get avatarAmblemHatem => 'Hatem amblemi';

  @override
  String get avatarAmblemHilal => 'Hilal amblemi';

  @override
  String get avatarAmblemKandil => 'Kandil amblemi';

  @override
  String get avatarAmblemKitap => 'Kitap amblemi';

  @override
  String get avatarAmblemKubbe => 'Kubbe amblemi';

  @override
  String get avatarAmblemLale => 'Lale amblemi';

  @override
  String get avatarImage => 'Profil resmi';

  @override
  String get leaderMeSuffix => '(sen)';

  @override
  String get leaderMeSuffixFormal => '(siz)';

  @override
  String leaderMeRank(int rank) {
    return '#$rank';
  }

  @override
  String leaderRowLabel(int rank, String name, String value) {
    return '$rank. sıra, $name, $value';
  }

  @override
  String get assistantTitle => 'Akıllı Rehber';

  @override
  String get assistantTitleNur => 'Akıllı Rehber Nur';

  @override
  String get assistantOnDevice => 'Cihazda çalışır';

  @override
  String get assistantOnline => 'Çevrimiçi';

  @override
  String get assistantClose => 'Kapat';

  @override
  String get assistantSend => 'Gönder';

  @override
  String get assistantMic => 'Sesle söyle';

  @override
  String get assistantListening => 'Dinliyorum…';

  @override
  String get assistantExamples => 'Örnek istekler';

  @override
  String get assistantFieldLabelNur => 'Nur’a yaz';

  @override
  String get assistantFieldLabel => 'Akıllı Rehber’e yaz';

  @override
  String get assistantFieldLabelFormal => 'Akıllı Rehber’e yazın';

  @override
  String get assistantHintNur => 'Nur’a yaz…';

  @override
  String get assistantHint => 'Başka bir yarışma iste…';

  @override
  String get assistantHintFormal => 'Başka bir yarışma isteyin…';

  @override
  String get nurSaysEmpty => 'Ne yarışması istersin? Yaz, hemen hazırlayayım!';

  @override
  String get nurSaysReady => 'Hazırladım! Bir bak, beğenirsen başla.';

  @override
  String get nurSaysReview => 'Yanlışlarını birlikte tekrar edelim!';

  @override
  String get nurSaysUnclear => 'Hmm, bunu tam anlayamadım.';

  @override
  String get nurSaysOff => 'Ben sadece yarışma kurabilirim.';

  @override
  String get nurSaysRuling => 'Bunu bir büyüğüne sormalısın.';

  @override
  String get nurSaysKnowledge => 'Cevabı yarışmada öğrenelim mi?';

  @override
  String get readyTitle => 'Yarışman Hazır!';

  @override
  String get readyTitleFormal => 'Yarışmanız hazır';

  @override
  String get reviewTitle => 'Tekrar turun hazır!';

  @override
  String get reviewTitleFormal => 'Tekrar turunuz hazır';

  @override
  String get emptyTitle => 'Ne yarışması istersin?';

  @override
  String get emptyTitleFormal => 'Nasıl bir yarışma istersiniz?';

  @override
  String get emptyBodyChild =>
      'Konu, soru sayısı ya da zorluk yaz. Soruları onaylı soru bankasından seçerim; sen “Başla” demeden başlamaz.';

  @override
  String get emptyBody =>
      'Konu, soru sayısı, zorluk ya da süre yaz. Yarışmanı onaylı soru bankasından hazırlarım; sen onaylamadan başlamaz.';

  @override
  String get emptyBodyFormal =>
      'Konu, soru sayısı, zorluk ya da süre yazın. Yarışmanızı onaylı soru bankasından hazırlarım; siz onaylamadan başlamaz.';

  @override
  String commandQuote(String text) {
    return 'Sen: “$text”';
  }

  @override
  String commandQuoteFormal(String text) {
    return 'Siz: “$text”';
  }

  @override
  String get readyRowTopics => 'Konular';

  @override
  String get readyRowCount => 'Soru sayısı';

  @override
  String get readyRowDifficulty => 'Zorluk';

  @override
  String get readyRowMode => 'Mod';

  @override
  String get savedSetting => 'kayıtlı ayar';

  @override
  String get readyStart => 'Başla';

  @override
  String get readyChange => 'Değiştir';

  @override
  String aiUnderstoodLine(String report) {
    return 'Yapay zekâ ile anlaşıldı · $report';
  }

  @override
  String get aiMisunderstood => 'Yanlış anladı';

  @override
  String get reportThanks => 'Teşekkürler, bildirimin alındı.';

  @override
  String get reportThanksFormal => 'Teşekkürler, bildiriminiz alındı.';

  @override
  String get unclearTitle => 'Tam anlayamadım';

  @override
  String get tryHeader => 'Şöyle deneyebilirsin:';

  @override
  String get tryHeaderFormal => 'Şöyle deneyebilirsiniz:';

  @override
  String tryExample(String text) {
    return '“$text”';
  }

  @override
  String get offTitle => 'Bunda yardımcı olamam';

  @override
  String get offTitleFormal => 'Bu konuda yardımcı olamam';

  @override
  String get offBodyChild => 'Ben yalnızca soru bankasından yarışma kurarım.';

  @override
  String get offBody => 'Ben yalnızca onaylı soru bankasından yarışma kurarım.';

  @override
  String get offBodyFormal =>
      'Yalnızca onaylı soru bankasından yarışma kurarım.';

  @override
  String get rulingTitle => 'Bu bir dinî hüküm sorusu';

  @override
  String get rulingBodyChild =>
      'Ben fetva vermem. Bunu bir hocamıza ya da anne babana sorabilirsin.';

  @override
  String get rulingBody =>
      'Akıllı Rehber fetva vermez ve dinî hüküm bildirmez. Bu soruyu bir hocaya ya da Diyanet İşleri Başkanlığı’nın resmî kanallarına sorabilirsin.';

  @override
  String get rulingBodyFormal =>
      'Akıllı Rehber fetva vermez ve dinî hüküm bildirmez. Bu soruyu bir hocaya ya da Diyanet İşleri Başkanlığı’nın resmî kanallarına sorabilirsiniz.';

  @override
  String get rulingOkChild => 'Tamam';

  @override
  String get rulingOk => 'Anladım';

  @override
  String get knowledgeTitleChild => 'Soruları ben cevaplamıyorum';

  @override
  String get knowledgeTitle => 'Sorulara cevap vermiyorum';

  @override
  String get knowledgeBodyChild =>
      'Ama bu konuda sana bir yarışma kurabilirim!';

  @override
  String get knowledgeBody => 'Ama bu konuda sana bir yarışma kurabilirim:';

  @override
  String get knowledgeBodyFormal =>
      'Ama bu konuda size bir yarışma kurabilirim:';

  @override
  String get galleryTitle => 'Bileşen galerisi';

  @override
  String get galleryPaletteLabel => 'Tema';

  @override
  String get galleryPaletteOyun => 'Oyun';

  @override
  String get galleryPaletteCamNight => 'Cam gece';

  @override
  String get galleryPaletteCamDay => 'Cam gündüz';

  @override
  String get galleryPaletteModern => 'Modern';

  @override
  String get galleryQualityLabel => 'Görsel kalite';

  @override
  String get galleryQualityHigh => 'Yüksek';

  @override
  String get galleryQualityBalanced => 'Dengeli';

  @override
  String get galleryQualityBatterySaver => 'Pil dostu';

  @override
  String get galleryReduceMotion => 'Hareketi azalt';

  @override
  String get galleryReduceTransparency => 'Şeffaflığı azalt';

  @override
  String get galleryBackground => 'Zemin';

  @override
  String get gallerySectionBackgrounds => 'Zeminler';

  @override
  String get gallerySectionButtons => 'Düğmeler';

  @override
  String get gallerySectionControls => 'Seçim denetimleri';

  @override
  String get gallerySectionAnswers => 'Şıklar ve geri bildirim';

  @override
  String get gallerySectionTimer => 'Süre ve geri sayım';

  @override
  String get gallerySectionScore => 'Puan ve seri';

  @override
  String get gallerySectionPeople => 'Avatar ve sıralama';

  @override
  String get gallerySectionAssistant => 'Akıllı Rehber';

  @override
  String get gallerySectionNav => 'Gezinme ve yüzeyler';

  @override
  String get gallerySampleButton => 'Devam et';

  @override
  String get gallerySampleSecondary => 'Vazgeç';

  @override
  String get gallerySampleText => 'Daha fazla';

  @override
  String get gallerySampleDisabled => 'Devre dışı';

  @override
  String get gallerySampleTopicA => 'Namaz';

  @override
  String get gallerySampleTopicB => 'İman';

  @override
  String get gallerySampleTopicC => 'Siyer';

  @override
  String get gallerySampleEasy => 'Kolay';

  @override
  String get gallerySampleMedium => 'Orta';

  @override
  String get gallerySampleHard => 'Zor';

  @override
  String get gallerySampleMixed => 'Karışık';

  @override
  String get gallerySampleSwitch => 'Bu ayarları hatırla';

  @override
  String get gallerySampleQuestionCount => 'Soru sayısı';

  @override
  String get gallerySampleFieldLabel => 'Takma ad';

  @override
  String get gallerySampleFieldHint => 'Bir takma ad yaz';

  @override
  String get gallerySampleAgeLabel => 'Yaş';

  @override
  String get gallerySampleStartLabel => 'Başlat';

  @override
  String get gallerySampleStartSubtitle => '10 soru · yaklaşık 2 dk';

  @override
  String get gallerySampleCountdownSubtitle => 'Karışık · Orta · 10 soru';

  @override
  String get gallerySampleSurface => 'Yüzey';

  @override
  String get gallerySampleNameA => 'Sabırlı Arı';

  @override
  String get gallerySampleNameB => 'Çevik Ceylan';

  @override
  String get gallerySampleNameC => 'Neşeli Bulut';

  @override
  String get gallerySampleNameMe => 'Meraklı Baykuş';

  @override
  String get gallerySampleDetail => 'Filiz · 52 tur';

  @override
  String get gallerySampleCommand => 'Namazdan 10 kolay soru';

  @override
  String get gallerySampleExample => 'Zor 20 soru';

  @override
  String galleryTextScale(String scale) {
    return 'Metin ölçeği: $scale';
  }

  @override
  String get galleryStateNormal => 'Normal';

  @override
  String get galleryStateBonus => 'Bonuslu';

  @override
  String get galleryStateFull => 'Dolu';

  @override
  String get galleryStateOverflow => 'Taşma';

  @override
  String get galleryStateOverflowBig => 'Büyük taşma';

  @override
  String get galleryStateOverflowLive => 'Canlı taşma';

  @override
  String get galleryStateAddPoints => 'Puan ekle';

  @override
  String get galleryStateDrop => 'Damla';

  @override
  String get galleryStateSelected => 'Seçili';

  @override
  String get galleryStateUnselected => 'Seçili değil';

  @override
  String get galleryStateOn => 'Açık';

  @override
  String get galleryStateOff => 'Kapalı';

  @override
  String get galleryStateReading => 'Okuma süresi';

  @override
  String get galleryStateAnswerIdle => 'Bekliyor';

  @override
  String get galleryStateAnswerCorrect => 'Doğru';

  @override
  String get galleryStateAnswerWrong => 'Yanlış';

  @override
  String get galleryStateAnswerReveal => 'Doğru şık gösterildi';

  @override
  String get galleryStateAnswerDim => 'Sönük';

  @override
  String get galleryStateTimerLow => 'Süre azaldı';

  @override
  String get galleryStateReplay => 'Yeniden oynat';

  @override
  String get galleryStateListening => 'Dinliyor';

  @override
  String get galleryStateMe => 'Kendi satırı';

  @override
  String get galleryStateMin => 'En az';

  @override
  String get galleryStateMax => 'En çok';

  @override
  String get galleryStateVariantEmpty => 'Açılış';

  @override
  String get galleryStateVariantReady => 'Hazır';

  @override
  String get galleryStateVariantReview => 'Tekrar turu';

  @override
  String get galleryStateVariantUnclear => 'Anlaşılamadı';

  @override
  String get galleryStateVariantRuling => 'Hüküm reddi';

  @override
  String get galleryStateVariantKnowledge => 'Bilgi reddi';

  @override
  String get galleryStateVariantOutOfScope => 'Kapsam dışı';

  @override
  String get galleryStateNumeric => 'Sayı alanı';

  @override
  String get profileWelcome => 'Hoş geldin!';

  @override
  String get profileWelcomeOyun => 'Profilini oluştur';

  @override
  String get profileWelcomeFormal => 'Hoş geldiniz.';

  @override
  String get profileIntro =>
      'Seni tanıyalım. Bilgilerin yalnızca bu cihazda saklanır.';

  @override
  String get profileIntroOyun =>
      'Selam! Ben Nur. Seni tanıyalım, sonra yarışalım!';

  @override
  String get profileIntroFormal =>
      'Birkaç bilgiyle profilinizi oluşturalım. Hepsi yalnızca bu cihazda kalır.';

  @override
  String get profileNameLabel => 'Adın';

  @override
  String get profileNameLabelFormal => 'Adınız';

  @override
  String get profileNameEmpty => 'Adını yaz.';

  @override
  String get profileNameEmptyFormal => 'Adınızı yazın.';

  @override
  String get profileAgeLabel => 'Yaşın';

  @override
  String get profileAgeLabelFormal => 'Yaşınız';

  @override
  String get profileAgeHint => 'Yaşını rakamla yaz';

  @override
  String get profileAgeHintFormal => 'Yaşınızı rakamla yazın';

  @override
  String get profileAgeRange => 'Yaş 1 ile 99 arasında olmalı.';

  @override
  String get ageBandGuided => 'Ebeveyn Eşliğinde (1–3)';

  @override
  String get ageBandFidan => 'Fidan (4–6)';

  @override
  String get ageBandFiliz => 'Filiz (7–10)';

  @override
  String get ageBandGenc => 'Genç (11–14)';

  @override
  String get ageBandYetiskin => 'Yetişkin (15+)';

  @override
  String profileBandByAge(String band) {
    return '$band · yaşına göre';
  }

  @override
  String profileBandByAgeFormal(String band) {
    return '$band · yaşa göre';
  }

  @override
  String get themeNameOyun => 'Oyun';

  @override
  String get themeNameCam => 'Cam';

  @override
  String get themeNameModern => 'Modern';

  @override
  String profileThemeChip(String theme) {
    return '$theme teması';
  }

  @override
  String get profileThemeUnknown => 'Tema yaşına göre';

  @override
  String get profileGuidedNote => 'Bir büyükle birlikte kullanılır.';

  @override
  String get profileAiAvatar =>
      'Kendini anlat, yapay zekâ sana uygun avatarı hazırlasın';

  @override
  String get profileAiAvatarOyun =>
      'Kendini anlat, yapay zekâ avatarını hazırlasın';

  @override
  String get profileAiAvatarTitleFormal => 'Yapay zekâ ile avatar';

  @override
  String get profileAiAvatarFormal =>
      'Kendinizi anlatın, size uygun avatar hazırlansın';

  @override
  String get comingSoon => 'Yakında';

  @override
  String comingSoonLabel(String feature) {
    return '$feature, yakında';
  }

  @override
  String profileSelectedAvatar(String name) {
    return 'Seçilen: $name';
  }

  @override
  String get profileStart => 'Başla';

  @override
  String get profileSaveError => 'Profil kaydedilemedi. Tekrar dene.';

  @override
  String get profileAvatarConflict =>
      'Avatar başka bir yerde değişti. Yeniden seç.';

  @override
  String get homeTagline => 'Bilgi yarışması';

  @override
  String get homeArabicTitle => 'طريق العلم';

  @override
  String homeStreak(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count gün seri',
      zero: 'Seri 0',
    );
    return '$_temp0';
  }

  @override
  String homeDailyGoal(int done, int goal) {
    return 'Bugün $done/$goal tur';
  }

  @override
  String homeDailyGoalOyun(int done, int goal) {
    return 'Günlük hedef $done/$goal';
  }

  @override
  String get homeSettingsTitle => 'Yarışma ayarları';

  @override
  String homeSettingsSummary(String topics, String difficulty, int count) {
    return '$topics · $difficulty · $count soru';
  }

  @override
  String get homeSettingsChange => 'Değiştir';

  @override
  String homeSettingsLabel(String summary) {
    return 'Yarışma ayarları: $summary';
  }

  @override
  String get homeStart => 'Başlat';

  @override
  String homeStartSubtitle(int count, int minutes) {
    return '$count soru · yaklaşık $minutes dk';
  }

  @override
  String homeStartSubtitleUntimed(int count) {
    return '$count soru · süresiz';
  }

  @override
  String get homeNoQuestions =>
      'Bu seçimde soru yok. Ayarlardan konuları ya da zorluğu değiştir.';

  @override
  String get homeNoQuestionsFormal =>
      'Bu seçimde soru yok. Ayarlardan konuları ya da zorluğu değiştirin.';

  @override
  String get homeAssistantHint => 'Örn. “Namazdan 20 soru sor”';

  @override
  String get homeAssistantHintOyun => '“Namazdan 20 soru sor” de!';

  @override
  String get homeAssistantHintFormal => 'Örn. “Zekât ve oruçtan 20 zor soru”';

  @override
  String get homeAssistantLabel => 'Akıllı Rehber\'i aç';

  @override
  String homeProfileLabel(String name) {
    return 'Profil: $name';
  }

  @override
  String get homeLeaderboardLabel => 'Sıralama';

  @override
  String get greetingMorning => 'Hayırlı sabahlar,';

  @override
  String get greetingDay => 'İyi günler,';

  @override
  String get greetingEvening => 'Hayırlı akşamlar,';

  @override
  String get topicsMixed => 'Karışık';

  @override
  String topicsCount(int count) {
    return '$count konu';
  }

  @override
  String get difficultyEasy => 'Kolay';

  @override
  String get difficultyMedium => 'Orta';

  @override
  String get difficultyHard => 'Zor';

  @override
  String get difficultyMixed => 'Karışık';

  @override
  String get modeClassic => '10 sn';

  @override
  String get modeRelaxed => '20 sn';

  @override
  String get modeUntimed => 'Süresiz';

  @override
  String get settingsTitle => 'Yarışma ayarları';

  @override
  String get settingsTitleOyun => 'Ayarlar';

  @override
  String get settingsThisRoundTitle => 'Bu tur için';

  @override
  String get settingsThisRoundNote =>
      'Değişiklikler yalnızca bu tur için geçerli; kayıtlı ayarların değişmez.';

  @override
  String get settingsThisRoundNoteFormal =>
      'Değişiklikler yalnızca bu tur için geçerli; kayıtlı ayarlarınız değişmez.';

  @override
  String get settingsBack => 'Geri';

  @override
  String get settingsReset => 'Sıfırla';

  @override
  String get settingsTopics => 'Konular';

  @override
  String get settingsMixedAll => 'Karışık (tüm konular)';

  @override
  String get settingsSearch => 'Konu ara';

  @override
  String get settingsSearchHint => 'Örn. oruç';

  @override
  String get settingsSearchEmpty => 'Eşleşen konu yok.';

  @override
  String get settingsMixedSummary => 'Tüm konulardan karışık sorular gelir.';

  @override
  String settingsSelectedSummary(String topics) {
    return 'Seçili: $topics';
  }

  @override
  String settingsTopicGroupCount(String group, int count) {
    return '$group, $count seçili';
  }

  @override
  String get settingsDifficulty => 'Zorluk';

  @override
  String get settingsDifficultyNote => 'Her soru en fazla 100 puan';

  @override
  String get settingsCount => 'Soru sayısı';

  @override
  String get settingsCountNote => '5\'er artar, en çok 50';

  @override
  String get settingsTime => 'Süre';

  @override
  String get settingsUntimedNote => 'Sıralamaya girmez';

  @override
  String get settingsReadingNote =>
      'Şıklar, soruyu okuman için uzunluğuna göre birkaç saniye sonra açılır; hazırsan Hazırım\'a dokun.';

  @override
  String get settingsPenalty => 'Yanlışa eksi puan';

  @override
  String get settingsPenaltyNote => 'Yanlış cevap puanını düşürür';

  @override
  String get settingsRemember => 'Bu ayarları hatırla';

  @override
  String get settingsSave => 'Kaydet';

  @override
  String get settingsApplyThisRound => 'Bu turda kullan';

  @override
  String fewQuestionsNote(int requested, int available) {
    return '$requested soru istedin; bu seçimde $available soru var.';
  }

  @override
  String fewQuestionsNoteFormal(int requested, int available) {
    return '$requested soru istediniz; bu seçimde $available soru var.';
  }

  @override
  String fewQuestionsStart(int available) {
    return '$available soruyla başla';
  }

  @override
  String get fewQuestionsTitle => 'Az soru var';

  @override
  String get cancel => 'Vazgeç';

  @override
  String get noQuestionsTitle => 'Bu seçimde soru yok';

  @override
  String levelFilteredNote(String topics, int age) {
    return '$topics $age yaş ve üstü için.';
  }

  @override
  String levelSuggestion(String topics) {
    return '$topics önerilir.';
  }

  @override
  String get fromSavedSettingNote =>
      'Belirtmediğin alanlar kayıtlı ayarından geldi.';

  @override
  String get fromSavedSettingNoteFormal =>
      'Belirtmediğiniz alanlar kayıtlı ayarınızdan geldi.';

  @override
  String countAdjustedNote(int requested, int adjusted) {
    return '$requested soru olmaz; $adjusted soru hazırlandı (10–50 arası, 5\'er).';
  }

  @override
  String get reviewEmpty => 'Tekrar edilecek yanlışın yok.';

  @override
  String get assistantScopeNote =>
      'Akıllı Rehber yalnızca yarışma hazırlar; dini sorulara cevap vermez. Dini soruların için bir hocaya veya Diyanet İşleri Başkanlığı\'nın resmî kanallarına danışabilirsin.';

  @override
  String get parentGateTitle => 'Bir büyüğün onayı gerekiyor';

  @override
  String get parentGateBody =>
      'Devam etmek için aşağıdaki işlemi bir büyüğün çözmesi gerekiyor.';

  @override
  String parentGateQuestion(String left, String right) {
    return '$left çarpı $right kaç eder?';
  }

  @override
  String get parentGateAnswerLabel => 'Cevap';

  @override
  String get parentGateConfirm => 'Onayla';

  @override
  String get parentGateWrong => 'Cevap yanlış. Tekrar deneyin.';

  @override
  String parentGateLocked(int seconds) {
    return 'Çok fazla yanlış deneme. $seconds saniye bekleyin.';
  }

  @override
  String get parentGateReasonNewProfile => 'Yeni profil eklemek için';

  @override
  String get parentGateReasonDelete => 'Profili silmek için';

  @override
  String get parentGateReasonAge => 'Yaşı değiştirmek için';

  @override
  String get parentGateReasonSwitch => 'Profil değiştirmek için';

  @override
  String get appearanceTitle => 'Görünüm';

  @override
  String get appearanceTheme => 'Tema';

  @override
  String get themeAuto => 'Otomatik (yaşa göre)';

  @override
  String get appearanceQuality => 'Görsel kalite';

  @override
  String get qualityAuto => 'Otomatik';

  @override
  String qualityAutoNote(String quality) {
    return 'Bu cihazın performansına göre seçilir. Şu an: $quality.';
  }

  @override
  String qualityAutoSummary(String quality) {
    return 'Otomatik ($quality)';
  }

  @override
  String get qualityHigh => 'Yüksek';

  @override
  String get qualityHighNote =>
      'En iyi görüntü; güçlü cihazlar içindir. Takılma olursa Otomatik’i seç.';

  @override
  String get qualityHighNoteFormal =>
      'En iyi görüntü; güçlü cihazlar içindir. Takılma olursa Otomatik’i seçin.';

  @override
  String get qualityBalanced => 'Dengeli';

  @override
  String get qualityBalancedNote =>
      'Cam temasında bulanıklık yok, yarı saydam cam; hareketli zemin.';

  @override
  String get qualityBatterySaver => 'Pil dostu';

  @override
  String get qualityBatterySaverNote =>
      'Bulanıklık yok, sabit zemin; döngüsel hareketler durur.';

  @override
  String get homeStatStreakUnit => 'gün seri';

  @override
  String homeStatToday(int done, int goal) {
    return '$done/$goal';
  }

  @override
  String get homeStatTodayUnit => 'bugün tur';

  @override
  String parentGateNumberTens(String tens) {
    String _temp0 = intl.Intl.selectLogic(tens, {
      '1': 'on',
      '2': 'yirmi',
      '3': 'otuz',
      '4': 'kırk',
      '5': 'elli',
      '6': 'altmış',
      '7': 'yetmiş',
      '8': 'seksen',
      '9': 'doksan',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String parentGateNumberOnes(String ones) {
    String _temp0 = intl.Intl.selectLogic(ones, {
      '1': 'bir',
      '2': 'iki',
      '3': 'üç',
      '4': 'dört',
      '5': 'beş',
      '6': 'altı',
      '7': 'yedi',
      '8': 'sekiz',
      '9': 'dokuz',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get parentGateAnswerHint => 'Cevabı rakamla yazın.';

  @override
  String parentGateAttemptsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count deneme hakkı kaldı.',
      one: 'Bir deneme hakkı kaldı.',
    );
    return '$_temp0';
  }

  @override
  String get parentGateLockedNote => 'Bekleme bitince yeni bir soru gelir.';

  @override
  String get profileTabTitle => 'Profil';

  @override
  String get profileListTitle => 'Bu cihazdaki profiller';

  @override
  String get profileCurrent => 'Şu an açık';

  @override
  String profileAgeYears(int age) {
    return '$age yaş';
  }

  @override
  String profileBandAndAge(String band, int age) {
    return '$band · $age yaş';
  }

  @override
  String profileSwitchLabel(String name) {
    return '$name profiline geç';
  }

  @override
  String get profileAdd => 'Yeni profil ekle';

  @override
  String get profileAddNote =>
      'Profil eklemek ve değiştirmek için bir büyüğün onayı gerekir.';

  @override
  String get profileEdit => 'Düzenle';

  @override
  String profileEditLabel(String name) {
    return '$name profilini düzenle';
  }

  @override
  String get profileEditTitle => 'Profili düzenle';

  @override
  String get profileEditSave => 'Kaydet';

  @override
  String get profileAgeLockedNote =>
      'Yaşı değiştirmek için bir büyüğün onayı gerekir.';

  @override
  String get profileAgeChange => 'Yaşı değiştir';

  @override
  String profileAgeValue(int age) {
    return 'Yaş: $age';
  }

  @override
  String get profileDelete => 'Profili sil';

  @override
  String get profileDeleteTitle => 'Profil silinsin mi?';

  @override
  String profileDeleteBody(String name) {
    return '$name profili ve bu profile ait tur kayıtları bu cihazdaki veritabanından kaldırılır.';
  }

  @override
  String get profileDeleteConfirm => 'Sil';

  @override
  String get profileBack => 'Geri';

  @override
  String get profileNewBack => 'Vazgeç';

  @override
  String appearanceSummary(String theme, String quality) {
    return '$theme · $quality';
  }

  @override
  String get appearanceThemeNote => 'Yalnızca bu profil için.';

  @override
  String appearanceAutoNow(String theme) {
    return 'Şu an: $theme';
  }

  @override
  String get appearanceQualityNote => 'Bu cihazdaki bütün profiller için.';

  @override
  String get appearanceThemeOyunNote => 'Renkli, oyunlu görünüm.';

  @override
  String get appearanceThemeCamNote => 'Buzlu cam görünümü; gece veya gündüz.';

  @override
  String get appearanceThemeModernNote => 'Sade, okunaklı görünüm.';

  @override
  String get readyTopicsMixed => 'Karışık (tüm konular)';

  @override
  String get readyModeClassic => 'Klasik · 10 sn';

  @override
  String get readyModeRelaxed => 'Rahat · 20 sn';

  @override
  String get readyModeUntimed => 'Süresiz';

  @override
  String get readyUntimedNote => 'Süresiz turlar sıralamaya girmez.';

  @override
  String get assistantChipNamaz => 'Namazdan 20 soru';

  @override
  String get assistantChipNamazCommand => 'Bana namazdan 20 soru sor.';

  @override
  String get assistantChipKuranHadis => 'Kur’an ve hadis';

  @override
  String get assistantChipKuranHadisCommand =>
      'Kur’an ve hadis karışık bir yarışma başlat.';

  @override
  String get assistantChipHard => 'Zor · 30 soru';

  @override
  String get assistantChipHardCommand =>
      'Zor seviyede 30 soruluk yarışma oluştur.';

  @override
  String get assistantChipOruc => 'Oruç · kolay';

  @override
  String get assistantChipOrucCommand => 'Oruçtan kolay 10 soru sor.';

  @override
  String get assistantTryNamaz => 'Bana namazdan 20 soru sor.';

  @override
  String get assistantTryHard => 'Zor seviyede 30 soru.';

  @override
  String get assistantTryMixed => 'Karışık 10 soru sor.';

  @override
  String assistantTopicCommand(String topic, int count) {
    return '$topic konusundan $count soru sor.';
  }

  @override
  String assistantSuggestTopic(String topic, int count) {
    return '$topic · $count soru';
  }

  @override
  String assistantSuggestMixed(int count) {
    return 'Karışık · $count soru';
  }

  @override
  String get assistantReviewTitle => 'Yanlışlarını tekrar';

  @override
  String get assistantSheetLabel => 'Akıllı Rehber';

  @override
  String get assistantScopeNoteFormal =>
      'Akıllı Rehber yalnızca yarışma hazırlar; dini sorulara cevap vermez. Dini sorularınız için bir hocaya veya Diyanet İşleri Başkanlığı\'nın resmî kanallarına danışabilirsiniz.';

  @override
  String get reviewEmptyFormal => 'Tekrar edilecek yanlışınız yok.';

  @override
  String get assistantReviewTitleFormal => 'Yanlışlarınızı tekrar';

  @override
  String get assistantErrorTitle => 'Bir sorun oldu';

  @override
  String get assistantErrorBody =>
      'Yarışmayı şu an hazırlayamadım. Biraz sonra yeniden dene.';

  @override
  String get assistantErrorBodyFormal =>
      'Yarışmayı şu an hazırlayamadım. Biraz sonra yeniden deneyin.';

  @override
  String get assistantErrorRetry => 'Yeniden dene';

  @override
  String get assistantChildSignalNote =>
      'Bu istek cihazında anlaşıldı. Çocuklar için ayrı bir profil açabilirsin.';

  @override
  String get assistantChildSignalNoteFormal =>
      'Bu istek cihazınızda anlaşıldı. Çocuklar için ayrı bir profil açabilirsiniz.';

  @override
  String get settingsCountDecrease => 'Soru sayısını azalt';

  @override
  String get settingsCountIncrease => 'Soru sayısını artır';

  @override
  String get ageBandGuidedSpoken => 'Ebeveyn Eşliğinde, 1 ile 3 yaş';

  @override
  String get ageBandFidanSpoken => 'Fidan, 4 ile 6 yaş';

  @override
  String get ageBandFilizSpoken => 'Filiz, 7 ile 10 yaş';

  @override
  String get ageBandGencSpoken => 'Genç, 11 ile 14 yaş';

  @override
  String get ageBandYetiskinSpoken => 'Yetişkin, 15 yaş ve üstü';

  @override
  String get actionError => 'İşlem tamamlanamadı. Tekrar dene.';

  @override
  String get actionErrorFormal => 'İşlem tamamlanamadı. Tekrar deneyin.';

  @override
  String get appearanceCam => 'Cam görünümü';

  @override
  String get camAppearanceSystem => 'Cihaza uy';

  @override
  String camAppearanceSystemNote(String mode) {
    return 'Şu an: $mode';
  }

  @override
  String get camAppearanceNight => 'Gece';

  @override
  String get camAppearanceDay => 'Gündüz';

  @override
  String get appearanceTextSize => 'Yazı boyutu';

  @override
  String get appearanceTextSizeNote =>
      'Cihazının yazı boyutu daha büyükse o kullanılır.';

  @override
  String get appearanceTextSizeNoteFormal =>
      'Cihazınızın yazı boyutu daha büyükse o kullanılır.';

  @override
  String get appearanceTextPreviewTitle => 'Örnek metin';

  @override
  String get appearanceTextPreview => 'Yarışman bu boyutta görünür.';

  @override
  String get appearanceTextPreviewFormal => 'Yarışmanız bu boyutta görünür.';

  @override
  String get appearanceAccessibility => 'Erişilebilirlik';

  @override
  String get appearanceAccessibilityNote =>
      'Cihazda açık olan ayar burada kapatılamaz.';

  @override
  String get reduceMotionTitle => 'Hareketi azalt';

  @override
  String get reduceMotionNote =>
      'Zemin ve döngüler durur, geçişler anlık olur.';

  @override
  String get reduceTransparencyTitle => 'Şeffaflığı azalt';

  @override
  String get reduceTransparencyNote => 'Cam yüzeyler opak olur.';

  @override
  String get appearanceDeviceSettingOn => 'Cihaz ayarı açık';

  @override
  String appearanceLockedSemantic(String setting) {
    return '$setting. Cihaz ayarı açık olduğu için burada kapatılamaz.';
  }

  @override
  String get themeChoiceAutoShort => 'Otomatik';

  @override
  String appearanceTextScaleValue(int percent) {
    return '%$percent';
  }

  @override
  String appearanceTextScaleSpoken(int percent) {
    return 'yüzde $percent';
  }

  @override
  String appearanceTextScaleDevice(int percent) {
    return 'Cihaz ayarı daha büyük: %$percent kullanılıyor.';
  }

  @override
  String appearanceTextScaleDeviceSpoken(int percent) {
    return 'Cihaz ayarı daha büyük: yüzde $percent kullanılıyor.';
  }

  @override
  String get resultCorrectPoints => 'Doğru cevap puanları';

  @override
  String get resultPenalty => 'Yanlış cevap cezası';

  @override
  String get resultStreakBonus => 'Seri bonusu';

  @override
  String get resultTotal => 'Toplam';

  @override
  String resultTimeValue(double seconds) {
    final intl.NumberFormat secondsNumberFormat =
        intl.NumberFormat.decimalPatternDigits(
          locale: localeName,
          decimalDigits: 1,
        );
    final String secondsString = secondsNumberFormat.format(seconds);

    return '$secondsString';
  }

  @override
  String get resultOverflow => 'Bar taştı!';

  @override
  String get resultAddingToGeneral => 'Genel puana ekleniyor';

  @override
  String get resultGeneralScore => 'Genel puan';

  @override
  String get resultWeeklyScore => 'Bu haftaki puan';

  @override
  String resultCorrectOfTotal(int total, int correct) {
    return '$total sorudan $correct doğru';
  }

  @override
  String get resultReviewMistakes => 'Yanlışları incele';

  @override
  String get resultSeeLeaderboard => 'Sıralamaya bak';

  @override
  String get resultNewBadge => 'Yeni rozet!';

  @override
  String get resultRoundBadge => 'Bu turda kazanıldı';

  @override
  String get badgesTitle => 'Rozetler';

  @override
  String get badgeLocked => 'Kilitli';

  @override
  String badgeEarnedOn(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'Kazanılma tarihi: $dateString';
  }

  @override
  String get badgeFirstStepName => 'İlk Adım';

  @override
  String get badgeFirstStepDescription => 'İlk yarışmanı tamamla.';

  @override
  String get badgeFirstStepDescriptionFormal => 'İlk yarışmanızı tamamlayın.';

  @override
  String get badgeStreakMasterName => 'Seri Ustası';

  @override
  String get badgeStreakMasterDescription =>
      'Bir yarışmada art arda 5 doğru cevap ver.';

  @override
  String get badgeStreakMasterDescriptionFormal =>
      'Bir yarışmada art arda 5 doğru cevap verin.';

  @override
  String get badgeStreakChampionName => 'Seri Şampiyonu';

  @override
  String get badgeStreakChampionDescription =>
      'Bir yarışmada art arda 10 doğru cevap ver.';

  @override
  String get badgeStreakChampionDescriptionFormal =>
      'Bir yarışmada art arda 10 doğru cevap verin.';

  @override
  String get badgeSevenDaysName => '7 Gün Serisi';

  @override
  String get badgeSevenDaysDescription =>
      'Art arda 7 gün, her gün en az bir yarışma tamamla.';

  @override
  String get badgeSevenDaysDescriptionFormal =>
      'Art arda 7 gün, her gün en az bir yarışma tamamlayın.';

  @override
  String badgeTopicMasterName(String group) {
    return 'Konu Ustası: $group';
  }

  @override
  String badgeTopicMasterDescription(String group) {
    return '$group konusunda 50 farklı soruda %80 başarı';
  }

  @override
  String get badgePatientReaderName => 'Sabırlı Okuyucu';

  @override
  String get badgePatientReaderDescription =>
      'En az 10 soruluk 10 süresiz yarışma tamamla.';

  @override
  String get badgePatientReaderDescriptionFormal =>
      'En az 10 soruluk 10 süresiz yarışma tamamlayın.';

  @override
  String get boardTitle => 'Sıralama';

  @override
  String get boardTabScore => 'Puan';

  @override
  String get boardTabFastest => 'En hızlı';

  @override
  String get boardThisDevice => 'Bu cihaz';

  @override
  String get boardEveryone => 'Herkes';

  @override
  String get boardOnlineSoon => 'Çevrimiçi sıralama yakında';

  @override
  String get boardThisWeek => 'Bu hafta';

  @override
  String get boardAllTime => 'Tüm zamanlar';

  @override
  String get boardTopicFilter => 'Konu';

  @override
  String get boardDifficultyFilter => 'Zorluk';

  @override
  String get boardFilterAll => 'Tümü';

  @override
  String get boardMixedDifficultyNote =>
      'Karışık: zorluk ayarı Karışık olan yarışmalar';

  @override
  String get boardTopicApply => 'Uygula';

  @override
  String get boardTopicClear => 'Temizle (Tümü)';

  @override
  String boardTopicMore(String first, int more) {
    return '$first +$more';
  }

  @override
  String get boardTopicSumNote =>
      'Konu tablolarında her yarışma ayrı hesaplanır; konu puanlarının toplamı genel puanı aşabilir.';

  @override
  String get boardFastestNote =>
      '10 soruluk, klasik, ara verilmemiş ve en az 8 doğrulu yarışmalar.';

  @override
  String boardMedianSeconds(double seconds) {
    final intl.NumberFormat secondsNumberFormat =
        intl.NumberFormat.decimalPatternDigits(
          locale: localeName,
          decimalDigits: 1,
        );
    final String secondsString = secondsNumberFormat.format(seconds);

    return '$secondsString sn';
  }

  @override
  String boardBasedOnCorrect(int count) {
    return '$count doğru cevap üzerinden';
  }

  @override
  String get boardEmpty => 'Bu tabloda henüz sonuç yok.';

  @override
  String get historyTitle => 'Geçmiş';

  @override
  String get historyNotRanked => 'Sıralamaya girmez';

  @override
  String get historyReviewRound => 'Yanlış tekrarı';

  @override
  String get historyEmpty => 'Henüz tamamlanmış yarışma yok.';

  @override
  String get historyLoadMore => 'Daha fazla göster';

  @override
  String get reviewScreenTitle => 'Yanlışları incele';

  @override
  String reviewYourAnswer(String text) {
    return 'Senin cevabın: $text';
  }

  @override
  String reviewYourAnswerFormal(String text) {
    return 'Sizin cevabınız: $text';
  }

  @override
  String reviewCorrectAnswer(String text) {
    return 'Doğru cevap: $text';
  }

  @override
  String get reviewNoAnswer => 'Cevap verilmedi';

  @override
  String get reviewSolveAgain => 'Bu soruları tekrar çöz';

  @override
  String get reviewSolveAgainFormal => 'Bu soruları tekrar çözün';

  @override
  String get reviewNoMistakes => 'Bu yarışmada yanlışın yok.';

  @override
  String get reviewNoMistakesFormal => 'Bu yarışmada yanlışınız yok.';

  @override
  String get reviewQuestionUnavailable => 'Bu soru artık soru paketinde yok.';

  @override
  String get resultTitle => 'Tur sonucu';

  @override
  String resultCheerNamed(String name) {
    return 'MAŞALLAH $name!';
  }

  @override
  String resultTitleNamedFormal(String name) {
    return 'Tur sonucunuz, $name';
  }

  @override
  String get resultCheer => 'MAŞALLAH!';

  @override
  String resultSetupWithMode(String setup, String mode) {
    return '$setup · $mode';
  }

  @override
  String resultPointsValue(int points) {
    final intl.NumberFormat pointsNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String pointsString = pointsNumberFormat.format(points);

    return '+$pointsString';
  }

  @override
  String resultPenaltyValue(int points) {
    final intl.NumberFormat pointsNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String pointsString = pointsNumberFormat.format(points);

    return '−$pointsString';
  }

  @override
  String get resultStatCorrect => 'Doğru';

  @override
  String get resultStatWrong => 'Yanlış';

  @override
  String get resultStatLate => 'Süre doldu';

  @override
  String get resultStatStreak => 'En uzun seri';

  @override
  String get resultStatAverage => 'Ortalama süre';

  @override
  String get resultTimeChartTitle => 'Soru soru cevap süresi';

  @override
  String get resultTimeChartUnit => 'saniye';

  @override
  String resultTimeCorrect(int number, String seconds) {
    return '$number. soru: $seconds, doğru';
  }

  @override
  String resultTimeWrong(int number, String seconds) {
    return '$number. soru: $seconds, yanlış';
  }

  @override
  String resultTimeLate(int number) {
    return '$number. soru: süre doldu';
  }

  @override
  String resultScoreFromTo(String from, String to) {
    return '$from puandan $to puana';
  }

  @override
  String get resultPointsTitle => 'Soru soru puan';

  @override
  String resultPointsRow(int number, String result, String points) {
    return '$number. soru: $result, $points puan';
  }

  @override
  String resultPointsRowBonus(
    int number,
    String result,
    String points,
    String bonus,
  ) {
    return '$number. soru: $result, $points puan, bonus $bonus';
  }

  @override
  String get resultPointsShow => 'Göster';

  @override
  String get resultPointsHide => 'Gizle';

  @override
  String get resultHadithTitle => 'Bu turdaki hadisler';

  @override
  String get resultUnavailable => 'Bu sonuç gösterilemiyor.';

  @override
  String hadithShortRef(String collection, String number, String grade) {
    return '$collection, $number · $grade';
  }

  @override
  String hadithFullRef(String collection, String number, String numbering) {
    return '$collection, $number ($numbering)';
  }

  @override
  String hadithGradeLine(String grade, String grader) {
    return 'Derece: $grade ($grader)';
  }

  @override
  String hadithTranslationLine(String source) {
    return 'Tercüme kaynağı: $source';
  }

  @override
  String get hadithGradeSahih => 'Sahih';

  @override
  String get hadithGradeHasen => 'Hasen';

  @override
  String get hadithGradeZayif => 'Zayıf';

  @override
  String get hadithGradeMevzu => 'Mevzû';

  @override
  String get boardFastestOrder => 'Önce doğru sayısı, sonra süre';

  @override
  String get boardRankHeader => 'Sıra';

  @override
  String get boardNameHeader => 'Ad';

  @override
  String get boardTimeHeader => 'Süre';

  @override
  String boardFilterLabel(String label, String value) {
    return '$label: $value';
  }

  @override
  String get historyScoreUnit => 'puan';

  @override
  String get historyGeneralScore => 'Genel puan';

  @override
  String get historyWeekScore => 'Bu haftaki puan';

  @override
  String get historyRoundsTitle => 'Yarışmalar';

  @override
  String get historyTopicsTitle => 'Konu başarısı';

  @override
  String historyTopicStat(int answered, int correct) {
    return '$answered cevapta $correct doğru';
  }

  @override
  String get historyTopicEmpty => 'Henüz cevap yok';

  @override
  String historyDate(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '$dateString';
  }

  @override
  String historyDayNumber(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.d(localeName);
    final String dateString = dateDateFormat.format(date);

    return '$dateString';
  }

  @override
  String historyMonth(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.MMMM(localeName);
    final String dateString = dateDateFormat.format(date);

    return '$dateString';
  }

  @override
  String historyYear(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.y(localeName);
    final String dateString = dateDateFormat.format(date);

    return '$dateString';
  }

  @override
  String badgesEarnedCount(int total, String count) {
    String _temp0 = intl.Intl.selectLogic(count, {
      '0': 'hiçbiri kazanılmadı',
      '1': '1’i kazanıldı',
      '2': '2’si kazanıldı',
      '3': '3’ü kazanıldı',
      '4': '4’ü kazanıldı',
      '5': '5’i kazanıldı',
      '6': '6’sı kazanıldı',
      '7': '7’si kazanıldı',
      '8': '8’i kazanıldı',
      '9': '9’u kazanıldı',
      '10': '10’u kazanıldı',
      'other': '$count tanesi kazanıldı',
    });
    return '$total rozetten $_temp0';
  }

  @override
  String get historyLink => 'Geçmiş ve rozetler';

  @override
  String get homeStatWeekUnit => 'bu hafta puan';

  @override
  String get homeStatRankUnit => 'cihazda sıra';

  @override
  String get homeStatNoRank => '—';

  @override
  String get soundSettingsTitle => 'Ses';

  @override
  String get soundSettingsSummaryMuted => 'Sesler kapalı';

  @override
  String soundSettingsSummaryEffectsOn(String background) {
    return 'Efekt sesleri açık · Arka plan: $background';
  }

  @override
  String soundSettingsSummaryEffectsOff(String background) {
    return 'Efekt sesleri kapalı · Arka plan: $background';
  }

  @override
  String get soundSettingsMuteTitle => 'Sesleri kapat';

  @override
  String get soundSettingsMuteNote =>
      'Efekt ve arka plan sesi susar. Sesli okuma ve titreşim etkilenmez; diğer ses tercihlerin silinmez.';

  @override
  String get soundSettingsMuteNoteFormal =>
      'Efekt ve arka plan sesi susar. Sesli okuma ve titreşim etkilenmez; diğer ses tercihleriniz silinmez.';

  @override
  String get soundSettingsEffectsTitle => 'Efekt sesleri';

  @override
  String get soundSettingsEffectsNote => 'Doğru, yanlış ve diğer kısa sesler.';

  @override
  String get soundSettingsEffectsOffNote => 'Efekt sesleri kapalı';

  @override
  String get soundSettingsMutedCardNote => 'Sesler kapalı';

  @override
  String soundSettingsSubDisabledSemantic(String setting) {
    return '$setting. Efekt sesleri kapalı olduğu için şu an değiştirilemez.';
  }

  @override
  String get soundSettingsCorrectTitle => 'Doğru cevap';

  @override
  String get soundSettingsCorrectNote => 'Kısa ve hoş bir ses.';

  @override
  String get soundSettingsWrongTitle => 'Yanlış cevap';

  @override
  String get soundSettingsWrongNote => 'Yumuşak bir uyarı.';

  @override
  String get soundSettingsTapTitle => 'Düğme ve şık sesi';

  @override
  String get soundSettingsTapNote => 'Dokunuşlarda çok hafif bir tık.';

  @override
  String get soundSettingsStreakTitle => 'Seri bonusu';

  @override
  String get soundSettingsStreakNote => 'Kısa, yükselen bir ses.';

  @override
  String get soundSettingsBadgeTitle => 'Rozet';

  @override
  String get soundSettingsBadgeNote => 'Rozet kazanınca özel bir başarı sesi.';

  @override
  String get soundSettingsRoundEndTitle => 'Tur sonu';

  @override
  String get soundSettingsRoundEndNote => 'Tur bitince kısa bir kutlama.';

  @override
  String get soundSettingsSfxVolumeTitle => 'Efekt ses düzeyi';

  @override
  String soundSettingsVolumeValue(int percent) {
    return '%$percent';
  }

  @override
  String soundSettingsVolumeSpoken(int percent) {
    return 'yüzde $percent';
  }

  @override
  String get soundSettingsBackgroundTitle => 'Arka plan sesi';

  @override
  String get soundBackgroundOff => 'Kapalı';

  @override
  String get soundBackgroundNature => 'Doğa';

  @override
  String get soundBackgroundSoftTone => 'Yumuşak ton';

  @override
  String get soundSettingsBackgroundOffNote => 'Arka planda ses çalmaz.';

  @override
  String get soundSettingsBackgroundNatureNote =>
      'Kayıtlı rüzgâr, su ve kuş sesi.';

  @override
  String get soundSettingsBackgroundSoftToneNote =>
      'Sakin, sentezlenmiş bir ambiyans.';

  @override
  String get soundSettingsBackgroundVolumeTitle => 'Arka plan ses düzeyi';

  @override
  String get soundSettingsBackgroundWhenNote =>
      'Uygulama açıkken çalar; ekran okuyucu açıkken çalmaz.';

  @override
  String get soundSettingsReadAloudTitle => 'Sesli okuma';

  @override
  String get soundSettingsReadAloudNote =>
      'Soru ve şıklar kendiliğinden okunur. Soru ekranındaki “Soruyu sesli oku” düğmesi buna bağlı değildir.';

  @override
  String get soundSettingsReadAloudNoteOyun =>
      'Soru ve şıklar kendiliğinden okunur. Soru ekranındaki düğme bu ayardan bağımsız çalışır.';

  @override
  String get soundSettingsVoiceHelpTitle => 'Türkçe ses gerekli';

  @override
  String get soundSettingsVoiceHelpIntro =>
      'Sesli okuma için cihazda Türkçe bir ses yüklü olmalı. Okuma internetsiz çalışır; bu yüzden ses verisinin cihaza indirilmiş olması gerekir.';

  @override
  String get soundSettingsVoiceHelpAndroid =>
      'Ayarlar > Sistem > Diller ve giriş > Metin okuma çıkışı bölümünde Türkçe ses verisini yükle.';

  @override
  String get soundSettingsVoiceHelpAndroidFormal =>
      'Ayarlar > Sistem > Diller ve giriş > Metin okuma çıkışı bölümünde Türkçe ses verisini yükleyin.';

  @override
  String get soundSettingsVoiceHelpIos =>
      'Ayarlar > Erişilebilirlik > Sözlü İçerik > Sesler > Türkçe bölümünden bir ses indir.';

  @override
  String get soundSettingsVoiceHelpIosFormal =>
      'Ayarlar > Erişilebilirlik > Sözlü İçerik > Sesler > Türkçe bölümünden bir ses indirin.';

  @override
  String get soundSettingsVoiceHelpOther =>
      'Cihazının metin okuma ayarlarından Türkçe ses verisini yükle.';

  @override
  String get soundSettingsVoiceHelpOtherFormal =>
      'Cihazınızın metin okuma ayarlarından Türkçe ses verisini yükleyin.';

  @override
  String get soundSettingsVoiceHelpMenuNote =>
      'Menü adları cihaza göre değişebilir.';

  @override
  String get soundSettingsVoiceHelpOyunAsk => 'Bir büyüğünden yardım iste.';

  @override
  String get soundSettingsHapticsTitle => 'Titreşim';

  @override
  String get soundSettingsHapticsNote => 'Cevaplarda kısa titreşim.';

  @override
  String get soundSettingsIosSilentNote =>
      'iPhone’un sessiz anahtarı açıkken efektler, arka plan sesi ve sesli okuma duyulmaz.';

  @override
  String get soundSettingsScreenReaderNote =>
      'Ekran okuyucu açık: arka plan sesi çalmaz, sesli okuma kendiliğinden başlamaz. Soruyu elle sesli okutabilirsin.';

  @override
  String get soundSettingsScreenReaderNoteFormal =>
      'Ekran okuyucu açık: arka plan sesi çalmaz, sesli okuma kendiliğinden başlamaz. Soruyu elle sesli okutabilirsiniz.';

  @override
  String get appearanceHighContrastTitle => 'Yüksek kontrast';

  @override
  String get appearanceHighContrastNote =>
      'Belirgin kenarlar, koyu renkler; süs desenleri kapanır. Şeffaflığı azaltmadan bağımsız çalışır.';

  @override
  String get settingsScreenReaderNote =>
      'Soruyu dilediğin kadar dinleyebilirsin; cevap süresi seçtiğin moda göre başlar. Süresiz mod sıralamaya girmez.';

  @override
  String get settingsScreenReaderNoteFormal =>
      'Soruyu dilediğiniz kadar dinleyebilirsiniz; cevap süresi seçtiğiniz moda göre başlar. Süresiz mod sıralamaya girmez.';

  @override
  String get avatarComposerTitle => 'Avatarını kur';

  @override
  String get avatarComposerTitleFormal => 'Avatarınızı kurun';

  @override
  String get avatarComposerBack => 'Geri';

  @override
  String avatarComposerPreviewSemantics(String summary) {
    return 'Avatar önizlemesi. $summary';
  }

  @override
  String get avatarComposerKindLabel => 'Avatar türü';

  @override
  String get avatarFigureTitle => 'Avatarın kim olsun?';

  @override
  String get avatarFigureTitleFormal => 'Avatarınız kim olsun?';

  @override
  String get avatarFigureHint => 'Birine dokun. Sonra değiştirebilirsin.';

  @override
  String get avatarFigureHintFormal =>
      'Birini seçin. Sonra değiştirebilirsiniz.';

  @override
  String get avatarFigureKiz => 'Kız çocuk';

  @override
  String get avatarFigureErkekCocuk => 'Erkek çocuk';

  @override
  String get avatarFigureKadin => 'Kadın';

  @override
  String get avatarFigureErkek => 'Erkek';

  @override
  String get avatarFigureContinue => 'Devam et';

  @override
  String get avatarFigureRequired => 'Devam etmek için birini seç.';

  @override
  String get avatarFigureRequiredFormal => 'Devam etmek için birini seçin.';

  @override
  String get avatarFigureChange => 'Kişiyi değiştir';

  @override
  String get avatarFigureChangeShort => 'Kişi';

  @override
  String get avatarFigureChangeTitleFormal => 'Kişiyi değiştirin';

  @override
  String get avatarFigureChangeHint =>
      'Uymayan parçalar o kişinin başlangıç hâline döner.';

  @override
  String avatarFigureChanged(String figure) {
    return 'Kişi değişti: $figure';
  }

  @override
  String avatarFigureChangedBody(String parts) {
    return '$parts başlangıç hâline döndü. Öteki seçimlerin duruyor.';
  }

  @override
  String avatarFigureChangedBodyFormal(String parts) {
    return '$parts başlangıç hâline döndü. Öteki seçimleriniz duruyor.';
  }

  @override
  String get avatarFigureChangedNone => 'Bütün seçimlerin duruyor.';

  @override
  String get avatarFigureChangedNoneFormal => 'Bütün seçimleriniz duruyor.';

  @override
  String avatarListAnd(String first, String last) {
    return '$first ve $last';
  }

  @override
  String get avatarRandom => 'Rastgele';

  @override
  String get avatarRandomDone => 'Rastgele avatar hazır.';

  @override
  String get avatarUndo => 'Geri al';

  @override
  String avatarShowAll(int count) {
    return 'Tümünü göster ($count)';
  }

  @override
  String get avatarShowLess => 'Daha az göster';

  @override
  String get avatarSectionSkin => 'Ten';

  @override
  String get avatarSectionFace => 'Yüz';

  @override
  String get avatarSectionHair => 'Saç';

  @override
  String get avatarSectionHairColor => 'Saç rengi';

  @override
  String get avatarSectionHeadwear => 'Başlık';

  @override
  String get avatarSectionFacialHair => 'Sakal';

  @override
  String get avatarSectionOutfit => 'Kıyafet';

  @override
  String get avatarSectionAccessory => 'Aksesuar';

  @override
  String get avatarSectionPalette => 'Renk';

  @override
  String get avatarSectionBackground => 'Zemin';

  @override
  String get avatarSectionMotif => 'Motif';

  @override
  String get avatarSectionPattern => 'Desen';

  @override
  String get avatarSectionFrame => 'Çerçeve';

  @override
  String get avatarHairColorNote => 'Kaşların rengi de değişir.';

  @override
  String get avatarHairCoveredNote =>
      'Saç başörtüsünün altında kalır; seçimin saklanır.';

  @override
  String get avatarHairCoveredNoteFormal =>
      'Saç başörtüsünün altında kalır; seçiminiz saklanır.';

  @override
  String get avatarIncompatibleKasket => 'Kasketle takılamaz';

  @override
  String get avatarIncompatibleHasir => 'Hasır şapkayla takılamaz';

  @override
  String get avatarIncompatibleBasortusu => 'Başörtüsüyle takılamaz';

  @override
  String get avatarIncompatibleAtki => 'Atkıyla takılamaz';

  @override
  String get avatarIncompatibleKulaklik => 'Kulaklıkla takılamaz';

  @override
  String avatarOptionLabel(String section, String option) {
    return '$section: $option';
  }

  @override
  String avatarOptionUnavailable(String label, String reason) {
    return '$label, seçilemez. $reason';
  }

  @override
  String get avatarDeviceNote => 'Bu seçimler cihazında kalır.';

  @override
  String get avatarDeviceNoteFormal => 'Bu seçimler cihazınızda kalır.';

  @override
  String get avatarAccessoryHint =>
      'En çok 2 aksesuar seçilir. Bir elde yalnız bir şey tutulur.';

  @override
  String get avatarAccessoryHintOyun =>
      'En çok 2 tane seç. Bir elde bir şey olur.';

  @override
  String avatarAccessoryCount(int n) {
    return '$n/2';
  }

  @override
  String avatarAccessoryCountLabel(int n) {
    return '2 aksesuardan $n seçili';
  }

  @override
  String avatarSkinTone(int n) {
    return '$n. ton';
  }

  @override
  String get avatarSuggestTitle => 'Bana öner';

  @override
  String get avatarSuggestSubtitle => 'Sevdiklerini seç, 3 avatar gelsin';

  @override
  String get avatarSuggestSubtitleFormal =>
      'Sevdiklerinizi seçin, 3 avatar gelsin';

  @override
  String get avatarSuggestHobbies => 'Neler yapmayı seversin?';

  @override
  String get avatarSuggestHobbiesOyun => 'Neyi seversin?';

  @override
  String get avatarSuggestHobbiesFormal => 'Neler yapmayı seversiniz?';

  @override
  String get avatarSuggestColors => 'Hangi renkleri seversin?';

  @override
  String get avatarSuggestColorsFormal => 'Hangi renkleri seversiniz?';

  @override
  String get avatarSuggestStyle => 'Tarz';

  @override
  String get avatarHobbyBooks => 'Kitap';

  @override
  String get avatarHobbyNature => 'Doğa';

  @override
  String get avatarHobbySports => 'Spor';

  @override
  String get avatarHobbyMusic => 'Müzik';

  @override
  String get avatarHobbyGarden => 'Bahçe';

  @override
  String get avatarHobbyArt => 'Sanat';

  @override
  String get avatarHobbyTechnology => 'Teknoloji';

  @override
  String get avatarHobbyCooking => 'Mutfak';

  @override
  String get avatarHobbyCraft => 'Zanaat';

  @override
  String get avatarHobbyAnimals => 'Hayvanlar';

  @override
  String get avatarStyleCasual => 'Günlük';

  @override
  String get avatarStyleCozy => 'Rahat';

  @override
  String get avatarStyleSporty => 'Sportif';

  @override
  String get avatarStyleSmart => 'Şık';

  @override
  String get avatarStyleWorkwear => 'İş ve atölye';

  @override
  String get avatarSuggestAction => 'Öner';

  @override
  String get avatarSuggestAgain => 'Yeniden öner';

  @override
  String get avatarSuggestEmptyHint =>
      'Hiçbir şey seçmezsen sade öneriler gelir.';

  @override
  String get avatarSuggestEmptyHintFormal =>
      'Hiçbir şey seçmezseniz sade öneriler gelir.';

  @override
  String get avatarSuggestResultTitle => 'Öneriler';

  @override
  String avatarSuggestCardLabel(int n) {
    return 'Öneri $n';
  }

  @override
  String get avatarSuggestApply => 'Uygula';

  @override
  String avatarSuggestApplyLabel(int n) {
    return 'Uygula: Öneri $n';
  }

  @override
  String get avatarSourceRuleBased => 'Seçimine göre';

  @override
  String get avatarSourceRuleBasedFormal => 'Seçiminize göre';

  @override
  String get avatarSourceLocalDefault => 'Sade öneri';

  @override
  String get avatarSuggestUnchangedNote =>
      'Ten, saç, başlık, sakal ve yüz aynı kalır.';

  @override
  String get avatarSuggestUnchangedNoteEmblem =>
      'Motif, desen, çerçeve ve palet önerilir.';

  @override
  String avatarSuggestReady(int count) {
    return '$count öneri hazır.';
  }

  @override
  String get avatarUndoDone => 'Son değişiklik geri alındı.';

  @override
  String avatarSuggestPartial(int n) {
    return '$n farklı öneri çıktı. Daha fazlası için seçimlerini değiştir ya da kendin oluştur.';
  }

  @override
  String avatarSuggestPartialFormal(int n) {
    return '$n farklı öneri çıktı. Daha fazlası için seçimlerinizi değiştirin ya da kendiniz oluşturun.';
  }

  @override
  String get avatarSuggestPartialAction => 'Elle oluştur';

  @override
  String get avatarSuggestNone => 'Öneri çıkmadı. Elle oluşturabilirsin.';

  @override
  String get avatarSuggestNoneFormal =>
      'Öneri çıkmadı. Elle oluşturabilirsiniz.';

  @override
  String get avatarSuggestApplied => 'Öneri uygulandı.';

  @override
  String get avatarSuggestExpandHint => 'Aç';

  @override
  String get avatarSuggestCollapseHint => 'Kapat';

  @override
  String get avatarComposerUse => 'Bu avatarı kullan';

  @override
  String get avatarComposerCancel => 'Vazgeç';

  @override
  String get avatarDiscardTitle => 'Değişiklikler atılsın mı?';

  @override
  String get avatarDiscardBody =>
      'Kurduğun avatar kullanılmaz. Profildeki seçimin olduğu gibi kalır.';

  @override
  String get avatarDiscardBodyFormal =>
      'Kurduğunuz avatar kullanılmaz. Profildeki seçiminiz olduğu gibi kalır.';

  @override
  String get avatarDiscardConfirm => 'Değişiklikleri at';

  @override
  String get avatarDiscardKeep => 'Düzenlemeye dön';

  @override
  String get avatarHandConflictTitle => 'Bir elde yalnız bir şey tutulur.';

  @override
  String avatarHandConflictBody(String current) {
    return 'Avatarın elinde şu an $current var.';
  }

  @override
  String avatarHandConflictBodyFormal(String current) {
    return 'Avatarınızın elinde şu an $current var.';
  }

  @override
  String avatarHandConflictReplace(String current, String next) {
    return '$current yerine $next';
  }

  @override
  String avatarHandConflictKeep(String current) {
    return '$current kalsın';
  }

  @override
  String get avatarAccessoryLimit =>
      'En çok 2 aksesuar seçilir. Önce birini kaldır.';

  @override
  String get avatarAccessoryLimitFormal =>
      'En çok 2 aksesuar seçilir. Önce birini kaldırın.';

  @override
  String get avatarRetiredTitle => 'Bu parça artık yok, yerine şunu önerelim';

  @override
  String get avatarRetiredBody => 'Avatarın şimdilik olduğu gibi duruyor.';

  @override
  String get avatarRetiredBodyFormal =>
      'Avatarınız şimdilik olduğu gibi duruyor.';

  @override
  String get avatarRetiredReplace => 'Değiştir';

  @override
  String get avatarRetiredKeep => 'Böyle kalsın';

  @override
  String get avatarComposeReuse => 'Kurduğun avatarı kullan';

  @override
  String get avatarComposeReuseFormal => 'Kurduğunuz avatarı kullanın';

  @override
  String get avatarIncompatibleOther =>
      'Başka bir parçayla birlikte kullanılamaz';

  @override
  String avatarRetiredSuggest(String parts) {
    return 'Yerine öneri: $parts.';
  }

  @override
  String avatarRetiredRemove(String parts) {
    return 'Çıkarılacak: $parts.';
  }

  @override
  String get avatarComposeCardTitle => 'Parçaları kendin seç';

  @override
  String get avatarComposeCardTitleFormal => 'Parçaları kendiniz seçin';

  @override
  String get avatarComposeCardBody =>
      'Kıyafet, zemin, aksesuar ve renkleri sen seç.';

  @override
  String get avatarComposeCardBodyFormal =>
      'Kıyafet, zemin, aksesuar ve renkleri siz seçin.';

  @override
  String get avatarComposeCardAction => 'Avatarını kur';

  @override
  String get avatarComposeCardActionFormal => 'Avatarınızı kurun';

  @override
  String get avatarComposeCardEdit => 'Avatarı düzenle';

  @override
  String get avatarComposeCardSelected => 'Kurduğun avatar seçili';

  @override
  String get avatarComposeCardSelectedFormal => 'Kurduğunuz avatar seçili';

  @override
  String get avatarComposeCardSaveNote =>
      'Profili kaydedince bu avatar kullanılır.';

  @override
  String get avatarPartFaceGulumseyen => 'Gülümseyen';

  @override
  String get avatarPartFaceNese => 'Neşeli';

  @override
  String get avatarPartFaceSakin => 'Sakin';

  @override
  String get avatarPartFaceMerakli => 'Meraklı';

  @override
  String get avatarPartFaceUtangac => 'Utangaç';

  @override
  String get avatarPartFaceGozkirpan => 'Göz kırpan';

  @override
  String get avatarPartFaceDusunceli => 'Düşünceli';

  @override
  String get avatarPartFaceKahkaha => 'Gülen';

  @override
  String get avatarPartHairUzun => 'Uzun';

  @override
  String get avatarPartHairDalgali => 'Dalgalı';

  @override
  String get avatarPartHairTopuz => 'Topuz';

  @override
  String get avatarPartHairKare => 'Küt';

  @override
  String get avatarPartHairOrgu => 'Örgülü';

  @override
  String get avatarPartHairAtkuyrugu => 'At kuyruğu';

  @override
  String get avatarPartHairYarimTopuz => 'Yarım topuz';

  @override
  String get avatarPartHairKivircikUzun => 'Uzun kıvırcık';

  @override
  String get avatarPartHairPercemli => 'Kâküllü';

  @override
  String get avatarPartHairKivircik => 'Kıvırcık';

  @override
  String get avatarPartHairAfro => 'Afro';

  @override
  String get avatarPartHairKisa => 'Kısa';

  @override
  String get avatarPartHairYanAyrik => 'Yana ayrık';

  @override
  String get avatarPartHairKume => 'Dağınık';

  @override
  String get avatarPartHairTarak => 'Taranmış';

  @override
  String get avatarPartHairDalgaliKisa => 'Dalgalı';

  @override
  String get avatarPartHairDazlak => 'Saçsız';

  @override
  String get avatarPartHaircolorSiyah => 'Siyah';

  @override
  String get avatarPartHaircolorKoyuKahve => 'Koyu kahve';

  @override
  String get avatarPartHaircolorKahve => 'Kahve';

  @override
  String get avatarPartHaircolorKumral => 'Kumral';

  @override
  String get avatarPartHaircolorKizil => 'Kızıl';

  @override
  String get avatarPartHaircolorSari => 'Sarı';

  @override
  String get avatarPartHaircolorKir => 'Kır';

  @override
  String get avatarPartHeadwearYok => 'Yok';

  @override
  String get avatarPartHeadwearBasortusu => 'Başörtüsü';

  @override
  String get avatarPartHeadwearBasortusuInce => 'İnce başörtüsü';

  @override
  String get avatarPartHeadwearBasortusuSal => 'Şal';

  @override
  String get avatarPartHeadwearBasortusuBagli => 'Bağlı başörtüsü';

  @override
  String get avatarPartHeadwearBere => 'Bere';

  @override
  String get avatarPartHeadwearKasket => 'Kasket';

  @override
  String get avatarPartHeadwearHasir => 'Hasır şapka';

  @override
  String get avatarPartHeadwearBandana => 'Bandana';

  @override
  String get avatarPartHeadwearTakke => 'Takke';

  @override
  String get avatarPartHeadwearTakkeIslemeli => 'İşlemeli takke';

  @override
  String get avatarPartBeardYok => 'Yok';

  @override
  String get avatarPartBeardKirli => 'Hafif';

  @override
  String get avatarPartBeardKisa => 'Kısa';

  @override
  String get avatarPartBeardDolgun => 'Dolgun';

  @override
  String get avatarPartBeardBiyik => 'Bıyık';

  @override
  String get avatarPartBeardKeci => 'Keçi sakal';

  @override
  String get avatarPartOutfitTisort => 'Tişört';

  @override
  String get avatarPartOutfitKazak => 'Kazak';

  @override
  String get avatarPartOutfitKapusonlu => 'Kapüşonlu';

  @override
  String get avatarPartOutfitGomlek => 'Gömlek';

  @override
  String get avatarPartOutfitTulum => 'Tulum';

  @override
  String get avatarPartOutfitHirka => 'Hırka';

  @override
  String get avatarPartOutfitPolo => 'Polo yaka';

  @override
  String get avatarPartOutfitSpor => 'Spor';

  @override
  String get avatarPartOutfitCeket => 'Ceket';

  @override
  String get avatarPartOutfitYelek => 'Yelek';

  @override
  String get avatarPartOutfitBogazli => 'Boğazlı';

  @override
  String get avatarPartOutfitHakim => 'Hâkim yaka';

  @override
  String get avatarPartOutfitTakim => 'Takım';

  @override
  String get avatarPartOutfitPalto => 'Palto';

  @override
  String get avatarPartOutfitOnluk => 'Önlük';

  @override
  String get avatarPartAccGozluk => 'Gözlük';

  @override
  String get avatarPartAccGozlukKose => 'Köşeli gözlük';

  @override
  String get avatarPartAccGunesGozlugu => 'Güneş gözlüğü';

  @override
  String get avatarPartAccKulaklik => 'Kulaklık';

  @override
  String get avatarPartAccAtki => 'Atkı';

  @override
  String get avatarPartAccKitap => 'Kitap';

  @override
  String get avatarPartAccTop => 'Top';

  @override
  String get avatarPartAccFidan => 'Fidan';

  @override
  String get avatarPartAccFirca => 'Fırça';

  @override
  String get avatarPartAccKamera => 'Kamera';

  @override
  String get avatarPartAccBilgisayar => 'Bilgisayar';

  @override
  String get avatarPartAccKalem => 'Kalem';

  @override
  String get avatarPartAccCicek => 'Çiçek';

  @override
  String get avatarPartAccFincan => 'Fincan';

  @override
  String get avatarPartAccMutfak => 'Çırpıcı';

  @override
  String get avatarPartAccAlet => 'Alet';

  @override
  String get avatarPartAccGunesGozluguDamla => 'Damla güneş gözlüğü';

  @override
  String get avatarPartAccGunesGozluguKare => 'Kare güneş gözlüğü';

  @override
  String get avatarPartAccGunesGozluguYuvarlak => 'Yuvarlak güneş gözlüğü';

  @override
  String get avatarPartAccGunesGozluguSpor => 'Spor güneş gözlüğü';

  @override
  String get avatarPartPalTurkuaz => 'Turkuaz';

  @override
  String get avatarPartPalLacivert => 'Lacivert';

  @override
  String get avatarPartPalYesil => 'Yeşil';

  @override
  String get avatarPartPalBordo => 'Bordo';

  @override
  String get avatarPartPalMor => 'Mor';

  @override
  String get avatarPartPalTuruncu => 'Turuncu';

  @override
  String get avatarPartPalSari => 'Sarı';

  @override
  String get avatarPartPalGri => 'Gri';

  @override
  String get avatarPartBgDuz => 'Düz';

  @override
  String get avatarPartBgPastel => 'Pastel';

  @override
  String get avatarPartBgGokyuzu => 'Gökyüzü';

  @override
  String get avatarPartBgBahce => 'Bahçe';

  @override
  String get avatarPartBgDeniz => 'Deniz';

  @override
  String get avatarPartBgDag => 'Dağ';

  @override
  String get avatarPartBgGece => 'Gece';

  @override
  String get avatarPartBgGunbatimi => 'Gün batımı';

  @override
  String get avatarPartBgSehir => 'Şehir';

  @override
  String get avatarPartBgKutuphane => 'Kütüphane';

  @override
  String get avatarPartBgAtolye => 'Atölye';

  @override
  String get avatarPartMotifHatem => 'Hatem';

  @override
  String get avatarPartMotifHilal => 'Hilal';

  @override
  String get avatarPartMotifKandil => 'Kandil';

  @override
  String get avatarPartMotifKitap => 'Kitap';

  @override
  String get avatarPartMotifKubbe => 'Kubbe';

  @override
  String get avatarPartMotifLale => 'Lale';

  @override
  String get avatarPartMotifAgac => 'Ağaç';

  @override
  String get avatarPartMotifYaprak => 'Yaprak';

  @override
  String get avatarPartMotifDalga => 'Dalga';

  @override
  String get avatarPartMotifKedi => 'Kedi';

  @override
  String get avatarPartMotifKus => 'Kuş';

  @override
  String get avatarPartMotifKelebek => 'Kelebek';

  @override
  String get avatarPartPatYok => 'Yok';

  @override
  String get avatarPartPatCini => 'Çini';

  @override
  String get avatarPartPatNokta => 'Nokta';

  @override
  String get avatarPartPatSerit => 'Şerit';

  @override
  String get avatarPartFrameDaire => 'Daire';

  @override
  String get avatarPartFrameSekizgen => 'Sekizgen';

  @override
  String get avatarPartFrameKemer => 'Kemer';

  @override
  String get avatarPartFrameYildiz8 => 'Yıldız';

  @override
  String get dataErrorRetry => 'Yeniden dene';

  @override
  String get dataRetryFailed => 'Yine açılamadı.';

  @override
  String get dataRetryBusy => 'Deneniyor…';

  @override
  String get dataNewerTitle => 'Uygulamayı güncelleyin';

  @override
  String get dataNewerBody =>
      'Bu cihazdaki kayıtlar uygulamanın daha yeni bir sürümüyle oluşturulmuş. Kayıtlara dokunulmadı. Uygulamayı güncelleyip yeniden açın. Bir büyüğünüzden yardım isteyin.';

  @override
  String get recoveryTitle => 'Kayıtlar okunamıyor';

  @override
  String get recoveryBody =>
      'Kayıt dosyası bozulmuş. Hiçbir şey silinmedi. Bir büyüğünüzden yardım isteyin.';

  @override
  String recoveryReadableProfiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Eski dosyada $count profil var. Bunlar yeni kayda taşınamaz.',
      one: 'Eski dosyada 1 profil var. Bu profil yeni kayda taşınamaz.',
    );
    return '$_temp0';
  }

  @override
  String get recoveryNoBackup => 'Yedek yok. Eski puanlar geri gelmeyebilir.';

  @override
  String get recoveryHasOldCopy =>
      'Daha önce saklanan eski kopya ise bu cihazdan kaldırılır. Bu geri alınamaz.';

  @override
  String get recoveryStartFresh => 'Yeni başla';

  @override
  String get recoveryRemove => 'Kayıtları bu cihazdan kaldır';

  @override
  String get recoveryStartFreshTitle => 'Yeni başlansın mı?';

  @override
  String get recoveryStartFreshBody =>
      'Profiller ve puanlar sıfırdan başlar. Şimdiki bozuk dosya silinmez, bu cihazda saklanır; sonra Profil bölümünden kaldırabilirsiniz.';

  @override
  String get recoveryRemoveTitle => 'Kayıtlar kaldırılsın mı?';

  @override
  String get recoveryRemoveBody =>
      'Eski profiller, puanlar ve rozetler silinir. Uygulama boş açılır. Bu geri alınamaz.';

  @override
  String get recoveryRemoveConfirm => 'Kaldır';

  @override
  String get recoveryActionFailed =>
      'İşlem tamamlanamadı. Uygulamayı kapatıp yeniden açın.';

  @override
  String get oldCopyTitle => 'Eski kayıt kopyasını kaldır';

  @override
  String get oldCopyNote => 'Okunamayan eski dosya bu cihazda duruyor.';

  @override
  String get oldCopyRemoveTitle => 'Eski kopya kaldırılsın mı?';

  @override
  String get oldCopyRemoveBody =>
      'Eski kayıt dosyası bu cihazdan kaldırılır. Şimdiki profiller ve puanlar etkilenmez. Bu işlem geri alınamaz.';

  @override
  String get parentGateLoadFailed => 'Soru hazırlanamadı.';

  @override
  String get parentGateReasonStartFresh => 'Yeni başlamak için';

  @override
  String get parentGateReasonRemoveData => 'Kayıtları kaldırmak için';

  @override
  String get contentErrorTitle => 'Sorular yüklenemedi';

  @override
  String get contentErrorBody =>
      'Soru paketi açılamadı. Profilin ve puanların duruyor. Yeniden dene; sorun sürerse bir büyüğünden uygulamayı güncellemesini iste.';

  @override
  String get contentErrorBodyFormal =>
      'Soru paketi açılamadı. Profiliniz ve puanlarınız duruyor. Yeniden deneyin; sorun sürerse uygulamayı güncelleyin.';

  @override
  String get aboutTitle => 'Hakkında';

  @override
  String get aboutLinkNote => 'Sürüm, kaynaklar, gizlilik ve lisanslar';

  @override
  String aboutVersion(String version) {
    return 'Sürüm $version';
  }

  @override
  String get aboutDescription =>
      'Kur\'an, ilmihal, fıkıh, hadis, siyer ve Risale-⁠i Nur konularında, internetsiz çalışan bir bilgi yarışması.';

  @override
  String get aboutPackTitle => 'Soru paketi';

  @override
  String aboutPackVersion(String version) {
    return 'Paket sürümü $version';
  }

  @override
  String get aboutNoSources => 'Bu pakette kaynak künyesi yok.';

  @override
  String get aboutPackUnavailable =>
      'Soru paketi yüklenemediği için kaynak künyesi gösterilemiyor.';

  @override
  String aboutSourcePublisher(String value) {
    return 'Yayınevi: $value';
  }

  @override
  String aboutSourceEdition(String value) {
    return 'Baskı ya da çeviri: $value';
  }

  @override
  String get aboutSourcesDisclaimer =>
      'Kaynak gösterilmesi, kurumların bu uygulamayı onayladığı anlamına gelmez.';

  @override
  String aboutSourceLicense(String value) {
    return 'Lisans: $value';
  }

  @override
  String get aboutPrivacyTitle => 'Gizlilik';

  @override
  String get aboutPrivacyLocal =>
      'Profiller ve puanlar yalnız bu cihazda tutulur.';

  @override
  String get aboutPrivacyNoAds => 'Reklam ve izleme yok.';

  @override
  String get aboutPrivacyNoBackup =>
      'Yedek yoktur. Uygulama kaldırılırsa ya da verileri temizlenirse profil ve puanlar kaybolur.';

  @override
  String get licensesTitle => 'Lisanslar';

  @override
  String get licensesLink => 'Yazı tipi, görsel ve açık kaynak lisansları';

  @override
  String get licensesLoading => 'Lisanslar yükleniyor';

  @override
  String get licensesEmpty => 'Gösterilecek lisans yok.';

  @override
  String get licensesError => 'Lisanslar okunamadı.';
}
