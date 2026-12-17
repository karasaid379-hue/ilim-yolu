# A6 · Ses ve erişilebilirlik: gerçek cihaz ölçümleri

> **DOLDURULACAK.** Bu dosya bir şablondur; hiçbir ölçüm yapılmamıştır. Windows geliştirme ortamında gerçek ses, TTS, ekran okuyucu ve iOS denemesi yapılamaz. Ekip, sürüm adayı derlemesiyle aşağıdaki tabloları doldurur; yapılamayan her madde `PROGRESS.md` içinde "açık (cihaz)" olarak kalır. Dosya adında gerçek tarih yoktur; doldurulunca ilk satırdaki "Doldurma kaydı" yazılır.

**Doldurma kaydı:** kim: ______ · ne zaman: ______ · sürüm adayı (git etiketi / `pubspec` sürümü): ______ · içerik paketi sürümü: ______

İlgili kararlar: `docs/adr/0017-okuma-suresi-ve-sesli-okuma.md` (Ek A6), `docs/adr/0018-ses-eklentileri.md`, `docs/07-ses-tasarimi.md`, `docs/10-test-stratejisi.md` ("Cihazda yapılacaklar (A6)").

## 1. Cihazlar

En az bir Android (düşük/orta sınıf) ve bir iPhone; tercihen en az iki Android sürümü. Ses gecikmesi cihaz başına ölçülür.

| Kod | Cihaz (marka, model) | İşletim sistemi ve sürümü | Ekran okuyucu | Türkçe TTS sesi (ad, çevrimdışı mı) | Not |
|---|---|---|---|---|---|
| A1 | | Android __ | TalkBack __ | | |
| A2 | | Android __ | TalkBack __ | | |
| I1 | | iOS __ | VoiceOver | | |
| I2 | | iOS __ | VoiceOver | | |

## 2. Maddeler

Her hücreye **geçti / kaldı / yapılmadı** yazılır; "kaldı" ise Not sütununa ne olduğu ve hata kaydı yazılır. Madde ancak ilgili tüm cihazlarda geçtiyse kapanır.

| # | Madde | Beklenen | Platform | A1 | A2 | I1 | I2 | Not |
|---|---|---|---|---|---|---|---|---|
| 1 | **TalkBack tam tur**: profil → ayar → tur → sonuç → sıralama; Rehber akışı | Odak sırası mantıklı, bütün öğeler etiketli, okuma evresi süresiz, "Hazırım" ile cevap süresi başlar, "Sonraki soru" ile ilerlenir, sonuç duyurulur, odak yeni sorunun kartına taşınır | Android | | | – | – | |
| 2 | **VoiceOver tam tur** (aynı akış) | Aynı | iOS | – | – | | | |
| 3 | **Ekran okuyucu + elle TTS çakışması**: ekran okuyucu açıkken "Soruyu sesli oku" | İki ses üst üste binmez ya da kabul edilebilir; önlenemiyorsa `readAloudButtonWithScreenReader` = `false` kararı yazılır | Her ikisi | | | | | Karar: |
| 4 | **Ekran okuyucu + arka plan sesi** (Doğa, Yumuşak ton) | Ekran okuyucu açıkken çalmaz; kapatılınca tur ortasında da çalmaya başlamaz (tur başında okunan bayrak) | Her ikisi | | | | | |
| 5 | **iOS sessiz anahtarı** açık | Efektler, arka plan sesi ve sesli okuma duyulmaz; Ses ekranında not görünür | iOS | – | – | | | |
| 6 | **Uçak modunda TTS** | Çevrimdışı Türkçe sesle okur; hata yok | Her ikisi | | | | | Ses adı: |
| 7 | **Türkçe ses yokken** (ses verisi silinmiş ya da yalnız ağ gerektiren) | Elle okuma düğmesi gizli, otomatik okuma yok; Ses ekranında yardım kartı ve cihazın ayar yolu doğru | Her ikisi | | | | | |
| 8 | **Kulaklığı çıkarma** (tur sürerken, arka plan sesi ve TTS çalarken) | Arka plan sesi ve TTS durur; kendiliğinden devam etmez; "Devam Et" ya da yeniden başlatmayla döner; TTS durunca okuma evresi "Hazırım" ya da süreyle sürer (cevap süresi kendiliğinden başlamaz) | Her ikisi | | | | | **Android yöntemi:** uygulama ses odağı istemediği için audio_session olayı gelmez; olay uygulamanın kendi `AudioRouteChannel` alıcısından gelir. Kablolu ya da Bluetooth kulaklık takılıyken çıkar/bağlantıyı kes; ayrıca `adb logcat` ile `ACTION_AUDIO_BECOMING_NOISY` alındığını ve TTS/arka planın durduğunu doğrula. Kulaklıksız (hoparlör) durumda alıcı tetiklenmez. |
| 9 | **Telefon görüşmesi kesintisi** | Ses durur; kendiliğinden devam etmez; tur "Devam Et" ile sürünce arka plan yeniden başlar | Her ikisi | | | | | Android'de odak istenmediği için olay gelmeyebilir: yaşam döngüsü davranışı da yazılır |
| 10 | **Başka uygulamanın müziğiyle birlikte çalma** | Efektler müzikle karışır; müzik kesilmez (Android'de kalıcı odak yok, iOS ambient) | Her ikisi | | | | | |
| 11 | **2.0 yazı ölçeği** (sistem ayarı) ile tam tur | Taşma yok, içerik kaydırılabilir, hedefler yeterli, golden ve yerleşim testiyle uyumlu | Her ikisi | | | | | |
| 12 | **flutter_soloud + audio_session dinleyici çakışması** | Kesinti ve kulaklık olayları bir kez işlenir; ses oturumu bozulmaz; TTS sonrası arka plan seviyesi döner | Her ikisi | | | | | |
| 13 | **`no_xiph_libs` Android etkisi** | Release APK/AAB derlenir ve açılır; WAV ve MP3 sesler çalar; boyut ve açılış süresi notu | Android | | | – | – | APK boyutu: |
| 14 | **MP3 döngü dikişi** (arka plan Doğa ve Yumuşak ton) | Döngü noktasında tık ya da boşluk duyulmaz; duyulursa WAV döngü ya da kodlayıcı gecikmesi düzeltmesi | Her ikisi | | | | | |
| 15 | **Gecikme < 50 ms** (aşağıdaki yöntem) | Dokunma ile efekt arasındaki ortanca fark < 50 ms | Her ikisi | | | | | Ölçülen: bkz. §3 |
| 16 | **iOS "şeffaflığı azalt" kanalı** (`MethodChannel`) | Sistem ayarı açıkken uygulama şeffaflığı azaltır; Görünüm anahtarı kilitli görünür | iOS | – | – | | | |
| 17 | **Yüksek kontrast** (sistem ayarı ve Görünüm anahtarı) | Palet yüksek kontrasta geçer; doğru/yanlış renk + ikon + metin; okunaklı | Her ikisi | | | | | |
| 18 | **Ses ekranı**: tüm anahtarlar ve kaydırıcılar (5'er ve 10'ar adım) ekran okuyucuyla kullanılabilir | Her satırın durumu okunur, kaydırıcı "yüzde N" der | Her ikisi | | | | | |

## 3. Gecikme ölçüm yöntemi

Gecikme **birim testte ölçülmez**; yalnız gerçek cihazda ve gerçek ses çıkışıyla ölçülür.

1. Cihaz sabit bir yüzeye konur; **harici bir mikrofon** (kayıt cihazı ya da ikinci bir telefon) cihazın hoparlörüne ve parmağın dokunduğu yüzeye yakın tutulur. Ses kaydı en az 48 kHz'dir.
2. Uygulama sürüm (release) kipinde çalışır. Titreşim kapalı, "Düğme / şık seçme" sesi açık (Profil > Ses), efekt düzeyi %80, arka plan sesi kapalıdır; cihazın ses düzeyi orta-yüksektir.
3. Soru ekranında bir şık ya da "Hazırım" düğmesine parmakla dokunulur. Kayıtta iki olay görünür: **dokunma tıkı** (parmağın ekrana çarpma sesi) ve **efektin ilk dalga cephesi**.
4. Ses düzenleyicide iki olay arasındaki süre ölçülür (ms). **10 ölçüm** yapılır; **ortanca** (ve en büyük değer) tabloya yazılır. Her ölçüm arasında en az 1 sn beklenir; ilk ölçüm (ısınma) sayılmaz, bu yüzden 11 dokunuş yapılır.
5. Hedef: ortanca < 50 ms. 50–80 ms arası "sınırda", üstü "kaldı" yazılır; gerekçe ve ses motoru gecikme ayarı (önbellek/ses tamponu) not edilir.
6. Aynı ölçüm bir kez Bluetooth kulaklıkla **tekrarlanmaz** (Bluetooth gecikmesi uygulamadan bağımsızdır); gerekirse ayrı notla yazılır.

| Cihaz | Efekt (olay) | 10 ölçüm (ms) | Ortanca (ms) | En büyük (ms) | Sonuç (geçti / kaldı) | Not |
|---|---|---|---|---|---|---|
| A1 | Şık seçme (`answerSelect`) | | | | | |
| A1 | Doğru (`correct`) | | | | | |
| A2 | Şık seçme (`answerSelect`) | | | | | |
| A2 | Doğru (`correct`) | | | | | |
| I1 | Şık seçme (`answerSelect`) | | | | | |
| I1 | Doğru (`correct`) | | | | | |
| I2 | Şık seçme (`answerSelect`) | | | | | |
| I2 | Doğru (`correct`) | | | | | |

## 4. Sonuç özeti (doldurulduktan sonra)

- Geçen maddeler: ______
- Kalan maddeler ve hata kayıtları: ______
- Alınan kararlar (ör. `readAloudButtonWithScreenReader`, arka plan seviyeleri, MP3 → WAV): ______
- `PROGRESS.md`'de "açık (cihaz)" kalanlar: ______
- ADR 0017 Ek (A6) ve ADR 0018 güncellemesi gerekti mi: ______
