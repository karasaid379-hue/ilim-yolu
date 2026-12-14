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
      'Hiçbir kayıt silinmedi. Uygulamayı kapatıp yeniden açın. Sorun sürerse uygulamayı güncelleyin.';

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
}
