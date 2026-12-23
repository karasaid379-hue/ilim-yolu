# Ses tasarımı

Araştırma: `docs/arastirma/` (ses bölümü).

## İlkeler

1. **Az, kısa, yumuşak.** Ses, görseli destekler; tek başına bilgi taşımaz (her ses olayının görsel karşılığı vardır).
2. **Cezalandırmayan yanlış sesi.** Buzzer, alarm, gülme efekti yok; alçak ve kısa bir "bonk".
3. **Sessizlik de seçenek.** Arka plan sesi varsayılan kapalı; iOS'ta sessiz anahtarına uyulur.
4. **Dini hassasiyet.** Kur'an tilaveti, ezan, ilahi efekt olarak kullanılmaz. Enstrümansız mod **karar bekliyor** (aşağıda).

## Olay tablosu

| Olay | Karakter | Süre | Göreli düzey | Titreşim |
|---|---|---|---|---|
| Başlat | Yükselen iki nota | ≤ 600 ms | 0 dB | hafif |
| Geri sayım 3, 2 | Kısa tık | ≤ 120 ms | −6 dB | – |
| Geri sayım 1 | Parlak tık | ≤ 150 ms | −4 dB | – |
| Doğru | İki notalı, sıcak "din-don" | ≤ 400 ms | −2 dB | hafif |
| Yanlış | Alçak, yumuşak "bonk" | ≤ 350 ms | −6 dB | – |
| Süre doldu | Nötr kısa ton | ≤ 300 ms | −6 dB | – |
| Seri x2 … x6 | Doğru sesi bitince. x2 "seriye bağlandı": iki nota kayarak birleşir. x3 … x6 "üst üste doğru": yükselen üç nota, her seviyede bir basamak yukarı | ≤ 500 ms | −5 dB | hafif (yalnızca x3 ve x6) |
| Bonus damlası bara indi | Yumuşak "plink" (su damlası) | ≤ 250 ms | −8 dB | – |
| Bar doldu (tur içinde bir kez) | Yumuşak, tok bir "dolum" çınlaması | ≤ 600 ms | −4 dB | orta |
| Bar taştı (tur içinde bir kez) | Kısa, parlak ışıltı yükselişi | ≤ 800 ms | −4 dB | orta |
| Yıldız yandı | Işıltı | ≤ 700 ms | −5 dB | – |
| Tur sonu | Kısa tebrik cıngılı (enstrümansız modda insan sesiyle "Tebrikler") | ≤ 1,5 sn | 0 dB | orta |
| Düğme dokunuşu | Tok, çok hafif dokunuş; sert başlangıç ve tiz yok | ≤ 80 ms | −18 dB | – |
| Şık seçme | Tok, çok hafif dokunuş; sonuç sesi duyulacaksa susar | ≤ 100 ms | −16 dB | – |
| Rozet kazanma | Özel başarı sesi | ≤ 1 sn | −2 dB | orta |
| Arka plan: Doğa | Ağır deniz dalgası, uzakta rüzgâr ve kuş (döngü, kesintisiz) | 60–120 sn | −18 dB | – |
| Arka plan: Yumuşak ton | Yavaşça soluk alan ambiyans pad (enstrümansız modda kapalı) | 60–120 sn | −20 dB | – |

Her olayın dosyası ve düzeyi **sabittir**: rastgele perde ya da ses düzeyi oynaması yoktur. Seri merdiveni (x2…x6) beş ayrı dosyayla çalar; çalma sırasında perde kaydırılmaz.

### Doğru cevabın zaman çizgisi

Bir doğru cevabın sesleri üst üste binmez, sırayla çalar (`SoundEvent.afterFeedbackMs`; süreler doğru sesinin başından):

| An | Ses |
|---|---|
| 0 ms | Doğru. Şık tıkı aynı ana düştüğü için susar |
| 340 ms | Seri: x2'de "seriye bağlandı", x3 … x6'da "üst üste doğru" |
| 680 ms | Kutlama: taşma, dolma, yıldız ya da bonus damlası |

- 300 ms içinde birden çok kutlama düşerse yalnız en önemlisi duyulur: taşma > dolma > yıldız > damla.
- Anı geçmiş ses beklemez. Doğru sesi kapalıysa ötekiler hemen çalar.
- Bekleyen sesler yeni sonuçta, susturmada ve uygulama arka plana gidince düşer.
- Bu sesler aynı gamdandır (do majör pentatonik): uçları değse de uyumlu kalır.

## Olay → ayar eşlemesi

Her ses olayı tam bir kategoriye girer (`SoundEvent.category`, `ilim_audio`); kategorinin çalıp çalmayacağına `SoundRules.effectAudible` (`ilim_core`) karar verir: genel susturma kapalı, efekt ana anahtarı açık ve kategorinin alt anahtarı açık. Test bu tabloyu koddaki eşlemeyle karşılaştırır.

| Kategori | Ayar (Ses ekranı) | Olaylar |
|---|---|---|
| `correct` | Doğru cevap | `correct` |
| `wrong` | Yanlış cevap | `wrong`, `timeUp` |
| `tap` | Düğme / şık seçme | `buttonTap`, `answerSelect` |
| `streak` | Seri bonusu | `streakX2`, `streakX3`, `streakX4`, `streakX5`, `streakX6`, `bonusDropLanded` |
| `badge` | Rozet kazanma | `badgeEarned` |
| `roundEnd` | Tur tamamlanması | `roundEnd`, `starLit` |
| `flow` | (alt anahtarı yok: yalnız ana anahtar ve genel susturma) | `start`, `countdownTick`, `countdownLast`, `barFilled`, `barOverflowed` |

## Ses ayarları (profil başına, user.db v6)

**Nerede:** Profil sekmesi > **Ses** satırı (`/profil/ses`; satırın altında özet: "Efekt sesleri açık · Arka plan: Kapalı" ya da "Sesler kapalı"). Ekran Görünüm ekranının kardeşidir: kapısızdır, tercihler profil başınadır, değişiklik anında kaydedilir. Sıra: ekran okuyucu açıkken bilgi notu; Sesleri kapat; Efekt sesleri (ana anahtar, altı alt anahtar, efekt düzeyi); Arka plan sesi (Kapalı / Doğa / Yumuşak ton, düzey, "yalnız soru çözerken çalar" notu); Sesli okuma (otomatik) ve Türkçe ses yoksa yardım kartı; Titreşim; yalnız iOS'ta sessiz anahtar notu. Ana anahtar kapalıyken alt anahtarlar devre dışıdır (değerleri korunur, ekran okuyucu nedenini okur). Enstrümansız mod arayüzde **yoktur** (karar bekliyor). Dokunma hedefleri 48 dp'dir.

**Kaydırıcılar:** efekt ses düzeyi **10'ar adım** (0–100, varsayılan %80), arka plan ses düzeyi **5'er adım** (0–100, varsayılan **%35**; 35 ızgarada kalsın diye adım 5'tir). Değer yüzde olarak yazılır ve ekran okuyucuya "yüzde N" diye okunur. İki düzey birbirinden bağımsızdır.


| Ayar | Varsayılan | İşlev |
|---|---|---|
| **Sesleri kapat** (turda düğme + ayar) | Kapalı | Efekt ve arka plan sesini birlikte susturur. Alttaki tercihleri **silmez**; geri açılınca aynen geçerli olur |
| Efekt sesleri (ana anahtar) | Açık | Bütün efektleri yönetir |
| ├ Doğru cevap | Açık | Alt anahtar |
| ├ Yanlış cevap | Açık | Yumuşak uyarı; cezalandırıcı değil |
| ├ Düğme / şık seçme | Açık | Çok hafif tık |
| ├ Seri bonusu | Açık | Kısa yükselen ses |
| ├ Rozet kazanma | Açık | Özel başarı sesi |
| └ Tur tamamlanması | Açık | Kısa kutlama |
| Efekt ses düzeyi | %80 | Kaydırıcı |
| Arka plan sesi | Kapalı | Kapalı / Doğa / Yumuşak ton |
| Arka plan ses düzeyi | %35 | Kaydırıcı; efekt düzeyinden **bağımsız** |
| Sesli okuma (otomatik) | 1–6 yaşta açık, diğer yaşlarda kapalı | Bağımsız; `read_aloud` NULL = yaş varsayılanı |
| Titreşim | Açık | Bağımsız (susturma titreşimi kapatmaz) |
| Enstrümansız mod | **Karar bekliyor** | Yalnız veri alanı ve olay başına "alternatif dosya" eşleme mekanizması vardır; tablo BOŞ ve arayüzde gösterilmez. Sesler dinlenince karar verilecek |

Düzeyler bağımsızdır: efekt düzeyi = `10^(dB/20) × efekt yüzdesi`, arka plan düzeyi = `10^(dB/20) × arka plan yüzdesi` (kısma ve `inactive` çarpanları ayrıca). Değerler başlangıç önerisidir; cihazda dinlenip ayarlanır. Metin okuma cihazın kendi ses düzeyini kullanır.

## Çalma kuralları

- **Önceden yükleme:** sesler uygulama açılırken bir kez yüklenir; dokunuşta dosya yeniden okunmaz. Eksik dosya için dosya başına **bir** geliştirici uyarısı yazılır (yalnız dosya adı), uygulama çökmez. Ses motoru açılamazsa uygulama sessiz çalışır.
- **Sıklık sınırı:** aynı efekt 80 ms'den kısa aralıkla tekrar çalmaz.
- **Tek geri bildirim kanalı:** doğru, yanlış ve süre doldu aynı kanaldan çalar; yenisi öncekini keser. Seri sesi doğru sesinin ardından gelir.
- Soru başına yeni müzik ya da giriş efekti çalmaz.

### Menülerde düğme tıkı

Yarışma dışındaki ekranlarda ortak düğme bileşenine (`IyPressable`) dokunmak `buttonTap` çalar (`IyTapFeedback`, ses kökü kurar). Yarışma ekranı bu kapsamı kapatır ve kendi seslerini denetleyiciden verir. Titreşim yoktur. "Düğme / şık seçme" anahtarıyla kapanır. Yeni profil açık gelir; yayın öncesi sürümden göç eden profillerde kapalı kalır.

### Arka plan sesi (uygulama genelinde)

1. Soru boyunca düşük düzeyde sürer; şıklar incelenirken değişmez.
2. Metin okuma (TTS) başlayınca belirgin biçimde kısılır (≈ −12 dB), bitince döner.
3. Doğru/yanlış efekti arka planın üstüne çalar.
4. Menülerde de sürer: tur başında, sonunda ve ekran değişiminde durmaz.
5. **Ekran okuyucu açıkken çalmaz.**
6. Uygulama `inactive` olunca kısılır; `hidden`/`paused` olunca durur. Kesinti (telefon görüşmesi) ya da kulaklığın çıkarılması da durdurur. **Hiçbiri kendiliğinden devam etmez:** ses kökü uygulamaya dönüşte, arka plan seçimi değişince ya da ekran okuyucu durumu değişince yeniden başlatır (ara verilmiş turda başlatmaz); tur "Devam Et" ile sürünce denetleyici arka planı yeniden başlatır. Turdaki "Sesleri kapat" düğmesi geri açılınca ise ses döner (kullanıcı eylemi).

**Doğa ile Yumuşak ton farkı:** *Doğa* kayıtlı rüzgâr, su ve kuş sesidir (enstrüman yok, −18 dB); *Yumuşak ton* sentezle üretilmiş ambiyans pad'idir (melodi ve ritim yok, −20 dB). Her ikisi 60–120 sn kesintisiz döngüdür. Yumuşak ton çalgı benzeri bir tını taşıyabileceğinden enstrümansız mod kararında ayrıca ele alınacaktır.

### Ses oturumu, kesinti ve kulaklık

- **iOS:** oturumun tek sahibi merkezi `AudioSessionManager`'dır. Kategori **ambient** (diğer uygulamaların sesiyle karışır, sessiz anahtara ve ekran kilidine uyar; ayrı bir karışma seçeneği gerekmez) ve oturum etkinleştirilir; her metin okumadan önce yeniden uygulanır. flutter_soloud iOS'ta kategori ayarlamaz ve oturumu etkinleştirmez; flutter_tts'in iOS çağrıları (`setSharedInstance`, `setIosAudioCategory`) yalnız bu politikadan, `ambient` ile yapılır (test denetler). iOS'ta kesinti `interruptionEventStream` ile gelir.
- **Android:** ses odağı **istenmez** (`setActive` çağrılmaz; kalıcı odak başka uygulamanın müziğini keserdi). Ses, başka uygulamanın sesiyle karışarak çalar. Odak istenmediğinden kesinti olayları güvenilmez; kesinti ve kulaklık yönetimi uygulama yaşam döngüsü ve `becomingNoisy` ile yapılır. audio_session'ın Android `becomingNoisy` olayı ses odağı olmadan gelmez; uygulama kendi küçük yerel alıcısını kullanır (`ACTION_AUDIO_BECOMING_NOISY`, izin gerekmez, odak istenmez; ADR 0018). Telefon görüşmesi davranışı **cihazda** doğrulanır.
- **iOS sessiz anahtarı:** sessiz anahtar açıkken efektler, arka plan sesi ve sesli okuma duyulmaz (Ses ekranında not).

### Sesli okuma (TTS)

Cihaz üstü metin okuma (flutter_tts), A4'teki `QuestionReadAloud` arayüzünün uygulamasıdır (`FlutterTtsQuestionReadAloud`). Tamamlanma ve iptal `awaitSpeakCompletion` ile değil işleyicilerle ve nesil sayacıyla izlenir; hata dışarı sızmaz. Android'de Türkçe ses seçimi: önce `isLanguageInstalled('tr-TR')`; tr-TR sesler arasında `network_required == "0"` olan varsa o seçilir; alan bilinmiyorsa yüklü dil kabul edilir; yalnız ağ gerektiren sesler varsa okuma kapalı kalır ve Ses ekranında yardım kartı gösterilir. Gerçek çevrimdışı çalışma uçak modunda cihazda doğrulanır. Ayrıntı: ADR 0017, ADR 0018.

## Kaynaklar ve lisans

| Kaynak | Lisans | Not |
|---|---|---|
| Kenney (kenney.nl) ses paketleri | CC0 | Atıf gerekmez; Kenney logosu kullanılmaz |
| ChipTone ile üretilen sesler | CC0 | Arayüz efektleri için ideal |
| Freesound | CC0 / CC BY / CC BY-NC | Yalnızca CC0 veya atıflı CC BY; NC kullanılmaz |
| Sonniss GDC paketleri | Telifsiz, atıfsız | Sesler tek başına yeniden dağıtılamaz; yapay zekâ eğitimi yasak |
| BBC Ses Efektleri | Ticari olmayan | Mağaza uygulamasında kullanılmaz |

Her dosya `design/LISANSLAR.md`'ye kaynak ve lisansla yazılır.

## Dosyalar ve hazırlık

Ses dosyaları `packages/ilim_audio/assets/sounds/` altındadır; dosya adları, her olayın karakteri, süresi, düzeyi ve hazırlama kuralları `packages/ilim_audio/docs/OKU-BENI.md`'de yazılıdır (ses ekibi bunu okur; kodla birebir aynıdır, test denetler).

- **Efektler: WAV**, mono, 44,1 kHz, 16 bit; başta ve sonda 2–10 ms fade; tepe −1 dBTP; efektler arası yükseklik eşitlenir. Efektlerin toplamı hedef < 1 MB, tüm ses varlığı < 2 MB.
- **Arka plan döngüleri: MP3 ya da WAV.** 60 sn'lik 44,1 kHz mono WAV ≈ 5,3 MB'tır (bütçeyi aşar); bu yüzden döngü için MP3 (64 kbps mono ≈ 0,5 MB / 60 sn) ya da kısa (15–20 sn) 22,05 kHz WAV döngü değerlendirilir. **MP3'te kodlayıcı gecikmesi döngü dikişinde tık ya da boşluk bırakabilir** (uyarı ve önlemler `OKU-BENI.md`'de); dikiş cihazda dinlenerek doğrulanır. Dosya adları `background_nature` ve `background_soft_tone`; uygulama `.mp3` sonra `.wav` dener.
- Android ve iOS için ayrı biçim (OGG, M4A) kullanılmaz: derleme `flutter_soloud`'un Xiph (Ogg/Vorbis/Opus/FLAC) kitaplıkları olmadan yapılır (`no_xiph_libs`, ADR 0018).

## Flutter

- **flutter_soloud** (Flutter'ın resmî ses tarifinde kullanılan düşük gecikmeli motor): efektler belleğe yüklenir, arka plan döngüsü diskten akıtılır ve yumuşak girişle başlar. Yalnız `loadAsset` kullanılır; ağdan yükleme API'si ve `package:http` bu pakette kullanılmaz (ADR 0018).
- Titreşim: Flutter'ın yerleşik `HapticFeedback` sınıfı (`lightImpact`, `mediumImpact`); ek paket gerekmez, izin istemez. Profilin titreşim ayarına uyar.
- Ses oturumu: `audio_session`; yalnız iOS'ta kategori ve etkinleştirme, Android'de hiçbiri (yukarıda).
- Mimari: `AudioService` (arayüz) → `EngineAudioService` (gerçek) / `SilentAudioService`; portlar `SoundEngine`, `AudioSessionManager`, `TtsPort`; gerçek bağdaştırıcılar `package:ilim_audio/platform.dart` altında ve yalnız uygulama (`bootstrap.dart`) import eder. Testlerde sahteler `package:ilim_audio/audio_testing.dart`'ta.
