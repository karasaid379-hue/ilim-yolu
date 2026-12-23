// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'online_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class OnlineLocalizationsTr extends OnlineLocalizations {
  OnlineLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get onlineAssistTitle => 'Çevrimiçi anlama';

  @override
  String get onlineAssistOffNote =>
      'Kapalı. Akıllı Rehber komutlarını yalnız bu cihazda anlar.';

  @override
  String get onlineAssistOnNote =>
      'Açık. Yazdığın komutlar, otomatik güvenlik kontrollerinden sonra yapay zekâ sağlayıcısına gönderilebilir. Kişisel veya hassas bilgilerini yazma.';

  @override
  String get onlineAssistLoadingNote => 'Ayar okunuyor…';

  @override
  String get onlineAssistCheckingNote => 'Sunucu bilgisi alınıyor…';

  @override
  String get onlineAssistUnavailable =>
      'Çevrimiçi anlama şu anda açılamıyor. Akıllı Rehber bu cihazda çalışmaya devam eder.';

  @override
  String get onlineAssistDialogTitle => 'Çevrimiçi anlama açılsın mı?';

  @override
  String get onlineAssistDisclosure =>
      'Yazdığın metin, otomatik güvenlik kontrollerinden sonra yapay zekâ sağlayıcısına gönderilebilir. Kişisel veya hassas bilgilerini yazma.';

  @override
  String get onlineAssistDisclosureSelfHosted =>
      'Yazdığın metin, otomatik güvenlik kontrollerinden sonra İlim Yolu\'nun kiraladığı bir sunucuda çalışan yapay zekâ modeline gönderilebilir; bir yapay zekâ şirketine gönderilmez. Kişisel veya hassas bilgilerini yazma.';

  @override
  String onlineAssistProvider(String provider) {
    return 'Yapay zekâ sağlayıcısı: $provider.';
  }

  @override
  String onlineAssistGoogleReview(String provider) {
    return '$provider, kötüye kullanımı önlemek için gönderilen metni bir süre saklayabilir; sağlayıcının yetkili çalışanları bu metni inceleyebilir.';
  }

  @override
  String get onlineAssistTurnOffAnytime =>
      'Bu ayarı istediğin zaman Profil ekranından tek dokunuşla kapatabilirsin.';

  @override
  String get onlineAssistAccept => 'Onaylıyorum, aç';

  @override
  String get onlineAssistCancel => 'Vazgeç';

  @override
  String get onlineAssistDevPreviewLink => 'Geliştirici önizlemesi';

  @override
  String get devPreviewTitle => 'Geliştirici önizlemesi';

  @override
  String get devPreviewEmpty =>
      'Henüz çözümleme yok. Akıllı Rehber\'e bir komut yaz, sonra bu sayfaya dön.';

  @override
  String get devPreviewOutcome => 'Akış sonucu';

  @override
  String get devPreviewCleanText => 'Temiz metin';

  @override
  String get devPreviewModelIntent => 'Model niyeti (JSON)';

  @override
  String get devPreviewValidation => 'Doğrulama';

  @override
  String get devPreviewSources => 'Alan kaynakları';

  @override
  String get devPreviewResult => 'Karta giden niyet (JSON)';

  @override
  String get devPreviewModelUsed => 'Model sonucu kullanıldı';

  @override
  String get devPreviewModelNotUsed => 'Model sonucu kullanılmadı';

  @override
  String get devPreviewSourceRules => 'kural';

  @override
  String get devPreviewSourceModel => 'model';

  @override
  String get devPreviewSourceUnset => 'boş';

  @override
  String get devPreviewNone => '—';

  @override
  String get devPreviewBack => 'Geri';

  @override
  String get avatarAiTabLabel => 'Yapay zekâ';

  @override
  String get avatarAiCreateNote =>
      'Yapay zekâ önerisi, profili kaydettikten sonra profil düzenleme ekranında açılır.';

  @override
  String get avatarAiLoading => 'Ayar okunuyor…';

  @override
  String get avatarAiOffNote =>
      'Yapay zekâ önerisi kapalı. Açarsan yazdığın kısa tanıtıma göre avatar önerileri alabilirsin.';

  @override
  String get avatarAiEnableButton => 'Yapay zekâ önerisini aç';

  @override
  String get avatarAiChecking => 'Sunucu bilgisi alınıyor…';

  @override
  String get avatarAiUnavailable =>
      'Yapay zekâ önerisi şu anda açılamıyor. “Elle oluştur” sekmesi bu cihazda çalışır.';

  @override
  String get avatarAiClosed =>
      'Yapay zekâ önerisi şu anda kapalı. “Elle oluştur” sekmesini kullanabilirsin.';

  @override
  String get avatarAiOutdated =>
      'Bilgilendirme güncellendi. Yapay zekâ önerisini yeniden açman gerekiyor.';

  @override
  String get avatarAiKindLabel => 'Ne önerilsin?';

  @override
  String get avatarAiKindCharacter => 'Karakter';

  @override
  String get avatarAiKindEmblem => 'Amblem';

  @override
  String get avatarAiFigureTitle => 'Avatarın kim olsun?';

  @override
  String get avatarAiFigureGirl => 'Kız çocuk';

  @override
  String get avatarAiFigureBoy => 'Erkek çocuk';

  @override
  String get avatarAiFigureWoman => 'Kadın';

  @override
  String get avatarAiFigureMan => 'Erkek';

  @override
  String get avatarAiDeviceNote =>
      'Ten, saç, başlık ve sakalı “Elle oluştur” sekmesinden değiştirebilirsin.';

  @override
  String get avatarAiFieldNote =>
      'Ne iş yaptığını ve neyle uğraşmayı sevdiğini anlat.';

  @override
  String get avatarAiPrivacyNever =>
      'Adını, yaşını, okul ya da işyeri adını, adresini, sağlık bilgini, ailenin ya da arkadaşlarının adlarını yazma.';

  @override
  String get avatarAiFieldLabel => 'Kendini kısaca anlat';

  @override
  String get avatarAiFieldHint =>
      'Örnek: Öğretmenim, kitap okumayı ve bahçeyle uğraşmayı severim.';

  @override
  String avatarAiCounter(int count, int max) {
    return '$count/$max';
  }

  @override
  String avatarAiCounterLabel(int count, int max) {
    return '$count karakter yazıldı, en fazla $max';
  }

  @override
  String get avatarAiExampleJob => 'Ne iş yaparsın?';

  @override
  String get avatarAiExampleFreeTime => 'Boş vaktinde ne yaparsın?';

  @override
  String get avatarAiExampleColors => 'Hangi renkleri seversin?';

  @override
  String get avatarAiStartTitle => 'Yazmaya başla';

  @override
  String get avatarAiStarterJob => 'İşim ';

  @override
  String get avatarAiStarterFreeTime => 'Boş vaktimde ';

  @override
  String get avatarAiStarterColors => 'Sevdiğim renkler ';

  @override
  String get avatarAiPrefsShow => 'Tercih ekle (isteğe bağlı)';

  @override
  String get avatarAiPrefsHide => 'Tercihleri gizle';

  @override
  String get avatarAiPrefsNote =>
      'Tercihler gönderilmez; cihazda hazırlanan önerilerde kullanılır.';

  @override
  String get avatarAiHobbiesTitle => 'Uğraşlar';

  @override
  String get avatarAiColorsTitle => 'Renkler';

  @override
  String get avatarAiStyleTitle => 'Tarz';

  @override
  String get avatarAiHobbyBooks => 'Kitap';

  @override
  String get avatarAiHobbyGarden => 'Bahçe';

  @override
  String get avatarAiHobbySports => 'Spor';

  @override
  String get avatarAiHobbyMusic => 'Müzik';

  @override
  String get avatarAiHobbyTechnology => 'Teknoloji';

  @override
  String get avatarAiHobbyArt => 'Sanat';

  @override
  String get avatarAiHobbyCooking => 'Mutfak';

  @override
  String get avatarAiHobbyCraft => 'Zanaat';

  @override
  String get avatarAiHobbyNature => 'Doğa';

  @override
  String get avatarAiHobbyAnimals => 'Hayvanlar';

  @override
  String get avatarAiColorTurquoise => 'Turkuaz';

  @override
  String get avatarAiColorNavy => 'Lacivert';

  @override
  String get avatarAiColorGreen => 'Yeşil';

  @override
  String get avatarAiColorBurgundy => 'Bordo';

  @override
  String get avatarAiColorPurple => 'Mor';

  @override
  String get avatarAiColorOrange => 'Turuncu';

  @override
  String get avatarAiColorYellow => 'Sarı';

  @override
  String get avatarAiColorGray => 'Gri';

  @override
  String get avatarAiStyleCasual => 'Günlük';

  @override
  String get avatarAiStyleFormal => 'Şık';

  @override
  String get avatarAiStyleSporty => 'Sportif';

  @override
  String get avatarAiStyleCozy => 'Rahat';

  @override
  String get avatarAiStyleWorkwear => 'İş ve atölye';

  @override
  String get avatarAiSuggest => '3 avatar öner';

  @override
  String get avatarAiWorking => 'Öneriler hazırlanıyor…';

  @override
  String get avatarAiResultsTitle => 'Öneriler';

  @override
  String get avatarAiSourceAi => 'Yapay zekâ';

  @override
  String get avatarAiSourceRules => 'Seçimine göre';

  @override
  String get avatarAiSourceDefault => 'Hazır öneri';

  @override
  String avatarAiSuggestionLabel(int number) {
    return 'Öneri $number';
  }

  @override
  String get avatarAiApply => 'Seç';

  @override
  String avatarAiApplyLabel(int number) {
    return 'Öneri $number: seç';
  }

  @override
  String get avatarAiApplied => 'Seçildi';

  @override
  String get avatarAiSaveNote =>
      'Seçtiğin avatar, Kaydet’e dokununca kaydedilir.';

  @override
  String get avatarAiPartial =>
      'Yeterince farklı öneri bulunamadı. Daha fazlası için “Elle oluştur” sekmesini kullanabilirsin.';

  @override
  String get avatarAiKeptOnDevice =>
      'Bazı sözcükler yapay zekâya gönderilmedi; görünüşle ilgili olanlar bu cihazda uygulandı.';

  @override
  String get avatarAiPiiWarning =>
      'Metinde kişisel bilgi olabilir. O kısmı çıkarıp yeniden dene. Metin yapay zekâya gönderilmedi.';

  @override
  String avatarAiPiiCategories(String categories) {
    return 'Olası bilgi türü: $categories.';
  }

  @override
  String get avatarAiPiiPhone => 'telefon numarası';

  @override
  String get avatarAiPiiEmail => 'e-posta adresi';

  @override
  String get avatarAiPiiUrl => 'bağlantı';

  @override
  String get avatarAiPiiHandle => 'kullanıcı adı';

  @override
  String get avatarAiPiiBirthDate => 'doğum tarihi';

  @override
  String get avatarAiPiiAge => 'yaş';

  @override
  String get avatarAiPiiAddress => 'adres';

  @override
  String get avatarAiPiiLocation => 'konum';

  @override
  String get avatarAiPiiPersonName => 'kişi adı';

  @override
  String get avatarAiPiiRelationName => 'yakın adı';

  @override
  String get avatarAiPiiInstitutionName => 'kurum adı';

  @override
  String get avatarAiPiiHealth => 'sağlık bilgisi';

  @override
  String get avatarAiPiiPrivateLife => 'özel hayat bilgisi';

  @override
  String get avatarAiSensitiveWarning =>
      'Metinde din, köken ya da görünüşle ilgili hassas bir ifade kaldı. O kısmı çıkarıp yeniden dene. Metin yapay zekâya gönderilmedi.';

  @override
  String avatarAiTooLong(int max) {
    return 'Metin en fazla $max karakter olabilir.';
  }

  @override
  String get avatarAiFigureRequired => 'Önce avatarın kim olacağını seç.';

  @override
  String get avatarAiReasonChildSignal =>
      'Metinde küçük yaşta olduğunu düşündüren bir ifade var; metin yapay zekâya gönderilmedi.';

  @override
  String get avatarAiReasonNothingToSend =>
      'Yapay zekâya gönderilecek bir şey kalmadı.';

  @override
  String get avatarAiReasonInappropriate =>
      'Bu metinle yapay zekâ önerisi üretilemedi.';

  @override
  String get avatarAiReasonOffTopic =>
      'Metin avatarla ilgili görünmüyor. İşini ya da uğraşlarını anlatabilirsin.';

  @override
  String get avatarAiReasonUnavailable =>
      'Yapay zekâ önerisi şu anda alınamadı.';

  @override
  String get avatarAiReasonTimeout => 'Yapay zekâ zamanında yanıt vermedi.';

  @override
  String get avatarAiReasonLimit =>
      'Yapay zekâ önerisi için sınıra ulaşıldı. Daha sonra yeniden dene.';

  @override
  String get avatarAiLocalFallback =>
      'Aşağıdaki öneriler bu cihazda hazırlandı.';

  @override
  String get avatarAiDialogTitle => 'Yapay zekâ önerisi açılsın mı?';

  @override
  String get avatarAiDialogServiceLabel => 'Hizmet';

  @override
  String get avatarAiDialogServiceValue => 'İlim Yolu';

  @override
  String get avatarAiDialogProviderLabel => 'Yapay zekâ sağlayıcısı';

  @override
  String get avatarAiDialogDisclosure =>
      'Yazdığın metin, otomatik güvenlik kontrollerinden sonra yapay zekâ sağlayıcısına gönderilebilir. Kişisel veya hassas bilgilerini yazma.';

  @override
  String avatarAiDialogReview(String provider) {
    return '$provider, kötüye kullanımı önlemek için gönderilen metni bir süre saklayabilir; sağlayıcının yetkili çalışanları bu metni inceleyebilir.';
  }

  @override
  String get avatarAiDialogAbroad => 'Metin yurt dışında işlenir.';

  @override
  String get avatarAiDialogDeviceOnly =>
      'Kız/erkek, başörtüsü, takke, ten rengi gibi seçimler cihazında kalır.';

  @override
  String get avatarAiDialogLimits =>
      'Otomatik kontroller her şeyi yakalayamayabilir.';

  @override
  String avatarAiDialogPolicy(int version) {
    return 'Veri işleme politikası sürümü: $version.';
  }

  @override
  String get avatarAiDialogTurnOff =>
      'Bu ayarı istediğin zaman Profil ekranından kapatabilirsin.';

  @override
  String get avatarAiAccept => 'Onaylıyorum, aç';

  @override
  String get avatarAiCancel => 'Vazgeç';

  @override
  String get avatarAiCloseFailed => 'Kapatılamadı, yeniden dene.';

  @override
  String get avatarAiSectionTitle => 'Yapay zekâ avatarı';

  @override
  String get avatarAiSectionOff =>
      'Kapalı. Avatarını bu cihazda kendin kurabilirsin.';

  @override
  String get avatarAiSectionOn =>
      'Açık. Profili düzenlerken “Yapay zekâ” sekmesinden öneri isteyebilirsin.';
}
