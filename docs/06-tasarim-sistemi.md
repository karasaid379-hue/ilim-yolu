# Tasarım sistemi

Görsel kaynak: tasarım tuvali https://claude.ai/artifact/A5dmtd7btkwGaGbtwEcRuE ve `design/canvas-kaynak/*.dc.html` (her ekranın HTML/CSS kaynağı; ölçü, renk, gölge, animasyon değerleri buradan okunur). Tokenlar: `design/tokens/ilim-yolu.tokens.json`. Tema kartları: `design/theme-factory/`.

## 1. Temalar

| | Oyun: Çini macerası | Cam: Nur camı | Modern: Sade ışık |
|---|---|---|---|
| Varsayılan yaş | 0–14 | 15–29 | 30+ |
| Zemin | Parlak mavi (#1673C9) + 8 köşeli yıldız deseni | Hareketli Nur Örgüsü (gece ve gündüz): hatem kafesi, kafeste yayılan ışıklar, 16 köşeli Nur yıldızları | Açık (#F5F8F8) + tek büyük yıldız filigranı |
| Yüzey | Beyaz kart, alttan 5–7 px "3B" gölge | Buzlu cam (gradyan dolgu, ince parlak kenar, bulanıklık) | Beyaz, 1 px çizgi |
| Birincil eylem | Yeşil 3B buton, lacivert yazı | Turkuaz renkli cam, parıltı | Koyu turkuaz düz buton |
| Başlık / gövde | Baloo 2 / Nunito | Sora / Plus Jakarta Sans (+ Amiri) | Instrument Serif / Manrope |
| Dil | Neşeli, ünlemli ("HAZIR OL!") | Sakin, zarif ("Hazır ol") | Kibar, saygılı ("Hoş geldiniz") |

Tema seçimi: `AppTheme { oyun, cam, modern }` + `ThemeMode.auto` (yaşa göre). Ekran kodu ortaktır; yalnızca `ThemeExtension`'lar ve bileşen varyantları değişir.

## 2. Tokenlar

Renk, yazı, köşe, boşluk, cam ve hareket değerleri JSON dosyasındadır. Önemli kurallar:

- **Hareket:** mikro 150 ms, geri bildirim girişi 250 ms, "pop" 500 ms, seri rozeti büyümesi 450 ms, bonus yıldızı düşüşü 700 ms + sıçrama 300 ms, ekran parlaması 900 ms, puan barı dolumu 700 ms, taşma renk kayması 1,2 sn, taşma nefesi 2,4 sn döngü, eşik işareti pop 420 ms ve halka 600 ms, geri bildirimde bekleme 1,3 sn, geri sayım adımı 1 sn, okuma 2,5 sn, puan sayma 1,2 sn, genel puana aktarma 1,4 sn. Eğri: standart (0.2, 0.8, 0.2, 1), yaylı (0.2, 0.9, 0.3, 1.2), düşüş (0.55, 0, 1, 0.45), bar dolumu (0.16, 1, 0.3, 1), taşma kayması (0.37, 0, 0.63, 1).
- **Yıldız eşikleri:** bar kapasitesinin %30, %60, %80'i.
- **Puan gösterimi:** tur sırasında yalnızca ham puan; "/ en yüksek puan" ve yüzde hiçbir bileşende yok; seri yalnızca x2…x6.
- **Dokunma:** en az 44 dp; şık en az 56 dp.

## 3. Bileşenler

### IyAnswerTile (şık)

| Durum | Görünüm | Davranış |
|---|---|---|
| Boşta | Tema yüzeyi, harf rozeti (A/B/C/D), şık metni | Dokunulabilir |
| Okuma | %60 opak | Dokunulamaz (okuma süresi) |
| Doğru (seçilen) | Yeşil dolgu, beyaz metin, onay ikonu, hafif büyüme | Ses + hafif titreşim |
| Yanlış (seçilen) | Kırmızı dolgu, beyaz metin, çarpı ikonu, sallanma | Yumuşak ses, titreşim yok |
| Doğruyu göster | Yeşil çerçeve, onay ikonu | Yanlış veya süre dolduğunda doğru şık |
| Sönük | %45–55 opak | Diğer şıklar |

Erişilebilirlik: `Semantics(button: true, label: "A şıkkı: 5")`; sonuçta canlı bölge duyurusu "Doğru, 143 puan" / "Yanlış, doğru cevap C: 5".

### IyStartButton (büyük yuvarlak Başlat)

Varyantlar: Oyun (yeşil 3B daire, beyaz halka, zıplama), Cam (cam küre: radyal gradyan, parlak tepe yansıması, dışa yayılan halkalar), Modern (koyu turkuaz daire + günlük hedef halkası). Çap 184–200 dp. Altında küçük bilgi ("10 soru · yaklaşık 2 dk"). "Hareketi azalt"ta nefes/zıplama durur.

### IyTimerBar (süre barı)

Yükseklik: Oyun 18, Cam 12, Modern 8 dp. %30'un altında renk değişir (Oyun turuncu-kırmızı, Cam altın, Modern amber). Saniye sayısı yanında. `Semantics(value: "7 saniye kaldı")` her saniye değil, 5 ve 3 saniyede duyurulur.

### IyScoreBar (puan barı, v3)

| Özellik | Tür | Açıklama |
|---|---|---|
| `rawScore` | int | Ham puan; sayı olarak yalnızca bu gösterilir |
| `streakBonus` | int | Seri bonusu; sayıya eklenmez, altın katman olarak çizilir |
| `capacity` | int | Soru sayısı × 100 |
| `pendingDrop` | int? | Düşmekte olan bonus yıldızı (animasyon bitince `streakBonus`'a katılır) |

| Durum | Görünüm |
|---|---|
| Normal | Ham puan tema renginde dolgu (Cam: turkuaz ışıklı, cam tüp; Oyun: 3B alt kenarlı; Modern: ince çizgi), akan şerit yok; ucunda hareket sırasında parlayan ön kenar ışığı; %30/%60/%80'de sekizgen kristal işaretler yanar |
| Bonuslu | Sıvının üstünde altın katman, ince parlak sınır (menisküs) |
| Düşen yıldız | Rozetten bara eğri boyunca düşen yıldız; değdiği yerde parlama ve halka, katmanın yükselmesi. Taşmada barın sağ ucuna iner |
| Tam dolum (toplam = kapasite) | Bar uçtan uca dolar; boşluk veya ayrılmış taşma payı bırakılmaz. "Doldu!" anı: bar boyunca ışık süpürmesi, uçtaki sekizgen işaret yanar (bir kez büyüyüp döner, halka açılır), kısa titreşim ve ses |
| Taşma (toplam > kapasite) | Tur sürer. Bar yeniden dolmaz: sol taraf aynı kalır, dolu barın rengi sağ uçtan sola doğru, aşan puanın kapasiteye oranı kadar, dolgu bara ulaştıktan sonra 1,2 sn içinde yavaşça taşma tonuna dönüşür (sol ucunda yumuşak saydamlaşma; bar dışına uzamaz). Her ek puanda sağ uçtan yıldızlar saçılır, taşma sürerken uçta bir yıldız nefesle parlar; "Taştı" etiketi. Taşma tonu bonus altınından ayrıdır: Oyun mor-pembe, Cam gece aurora mavisi, Cam gündüz ve Modern kobalt |
| Hareketi azalt | Damla, pop, dönüş, halka ve süpürme yok; değerler anında; taşma durağan ışıma (orta değer) + "Taştı" etiketi |
| Şeffaflığı azalt | İz opak (`trackSolid`), ışımalar yok, taşma sınırı keskin çizgi (`overflowEdge`), ön kenar düz çizgi |

Geri çağrılar: `onDropLanded` (seri bonusunun düşen yıldızı bara değdi; çağıran bonusu `streakBonus`'a katar ve `pendingDrop`'u temizler), `onFilled` ("Doldu!" anı; titreşim ve ses için). Bar puan hesaplamaz: verilen sayıları `ilim_core` içindeki `ScoreBarGeometry` ile oranlara çevirir (toplam = kapasite → 1.0; taşma sağ uçtan başlar, 1105/1000 → 0.105; yıldız eşikleri %30/%60/%80, tam sayı karşılaştırmasıyla). Sayı olarak yalnızca ham puan yazılır; "/ en yüksek" ve yüzde hiçbir yerde yoktur. Ekran okuyucu "Puan" etiketini ve ham puanı okur; taşmada "taştı" eki eklenir (yüzde ve kapasite okunmaz). Bütün efektler (dolum, renk kayması, süpürme, düşen yıldız, taşma parıltısı, nefes) tek bir `AnimationController` ile çizilir; saat yalnız geçiş, tek seferlik efekt ya da taşma nefesi varken çalışır; "Taştı" etiketi ARB'den gelir (Oyun "TAŞTI!", Cam "Taştı!", Modern "Taştı"). Pil dostu kalitede yalnızca nefes durur.

Görünüm (v4 "Nur akışı", kullanıcı kararı 2026-12-14): bar soru sayısı kadar dilime ince çizgilerle bölünür; akan şerit, gerilme, çatlak ve titreme yoktur. %30/%60/%80 ve uçtaki işaretler düz üstlü sekizgen kristallerdir: sönükken yalnız kontur, ulaşılınca dolu ve iç kristal yüzeyli, radyal ışımalı; yandığı an bir kez büyüyüp 45° döner ve sekizgen halka açılır (sürekli döngü yok). Ön kenar ışığı blur değil gradyandır. Tasarım tuvalindeki bar v2 görünümüdür; v4 bu tabloya ve tokenlara göre yapılır (`shared.score.thresholdIcon` = `sekizgen-kristal`, `overflowLayer` = `same-bar-color-shift`).

### IyStreakBadge (seri rozeti)

| Özellik | Tür | Açıklama |
|---|---|---|
| `streak` | int | Art arda doğru sayısı (bu cevap dahil). 2'nin altında rozet görünmez; 6'da kalır (`levelFor`: 0 veya 2–6) |

| Durum | Görünüm |
|---|---|
| x2 … x5 | Ortada xN, arkada 16 köşeli Nur yıldızı, altta beş basamak noktasından seviye kadarı dolu; seviye arttıkça ışınlar uzar, ışıltı artar |
| x6 | Tam altın hâle ve yavaş dönen ışınlar |
| Artış | Rozet büyür (`streakPop`, 450 ms) |
| Seri bozulması | Rozet söner (`streakFade`, 250 ms) |
| Hareketi azalt | Büyüme ve dönme yok; rozet anında görünür ve söner; döngüler durur |
| Pil dostu | Dönen ışınlar ve ışıltı döngüleri durur |

Ekran okuyucu "Seri 4" biçiminde okur (`streakBadgeLabel`); yüzde yazılmaz.

Görünüm (v3): rozet bir **seri madalyonudur**: ortada xN, arkasında 16 köşeli Nur yıldızı, altında beş basamak noktası (x2…x6) dolar. Her seviyede yıldız ışınları uzar ve ışıltı artar; x6'da tam altın hâle ve yavaş dönen ışınlar. Oyun: madalyon üstünde alev ve kıvılcım, seviye renkleri; Cam: cam madalyon, içten nur; Modern: sade hap rozet ve beş nokta. Yüzde yok.

### IyBonusDrop (düşen bonus yıldızı)

Seri bonusu oluşunca rozetten kopar, 700 ms'de bara iner (düşüş eğrisi), 300 ms sıçrama. Dönerek ve parıltı izi bırakarak düşer; Cam ve Oyun: sekiz kollu yıldız; Modern: dört köşeli küçük parıltı. Yıldız üstünde sayı yazmaz (bonus tutarı yalnızca sonuç ekranında görünür).

### IyAssistantSheet ve IyQuizReadyCard (Akıllı Rehber)

- **IyAssistantSheet:** ana ekrandaki komut çubuğundan açılan alt sayfa; başlık "Akıllı Rehber" (Oyun: "Akıllı Rehber Nur"), yanında "Cihazda çalışır" veya "Çevrimiçi" etiketi; kart, altta metin alanı (200 karakter) ve yatay kayan örnek çipler. Kart uzarsa yalnızca kart kayar; metin alanı ve çipler yerinde kalır. **Mikrofon düğmesi** (sesli komut): dokununca dinler ("Dinliyorum…" ve ses dalgası); tanınan metin alana yazılır, kullanıcı görür ve gönderir. Tanıyıcı yoksa veya izin verilmediyse düğme görünmez.
- **IyQuizReadyCard ("Yarışman Hazır!"):** başlık, kullanıcının komutu (alıntı), satırlar: Konular · Soru sayısı · Zorluk · Mod (tekrar turunda "Yanlışlarını tekrar"), uyarı satırı (az soru, seviye), birincil [Başla], ikincil [Değiştir], yapay zekâ kaynaklı kartlarda "Yanlış anladı" bağlantısı. Varyantlar: hazır, tekrar turu, anlaşılamadı (örnek çipler), reddedildi (dinî hüküm: sabit metin ve yönlendirme; bilgi sorusu: konu önerisi düğmesi), kapsam dışı. Kayıtlı ayardan gelen satırlarda küçük "kayıtlı ayar" etiketi. Oyun temasında maskot Nur kartın üstünde konuşma balonuyla; Modern temada "siz" dili ("Yarışmanız hazır"). Tuvaldeki karşılıkları: `Cam-Hazir`, `Oyun-Hazir`, `Modern-Hazir`.

### IySurface

`variant: card | glass | glassSubtle | glassTinted | flat`. Cam varyantları görsel kaliteye göre: Yüksek = gerçek `BackdropFilter` (gruplu), Dengeli = önceden bulanıklaştırılmış zemin + yarı saydam dolgu, Pil dostu / şeffaflığı azalt = opak yüzey.

**Tek cam reçetesi (kullanıcı kararı 2026-12-14):** Cam gece ve gündüzde yüzey çizen her bileşen (kart, kutu, düğme, hap, segment izi, sayı ayarlayıcı, metin alanı, alt gezinme, şık kutusu, geri bildirim hapı, süre çubuğu izi, geri sayım diski, seri rozeti) dolgusunu `IyGlassPane`, kenarını ve üst iç ışığını `IyGlassRim` / `IyGlassFinish` ile çizer. Çerçeve dört kenarda eşit kalınlıkta (`glassRimWidth` 1 dp; yalnız "doğruyu göster" şıkkı tuvaldeki gibi 2 dp) ve tek renktir. Üst ışık (tuvaldeki `inset 0 1px 0`) çerçevenin üstüne binmez; çerçevenin içinde, köşe yarıçapını izleyerek çizilir, yan kenarlara doğru incelip söner ve `glassSheenSoftness` ile yumuşatılır. Şık ve hapların ışık rengi `component.answer/feedback.*.highlight` tokenındadır. Gündüzde bütün camlar ışık taşır (`cam.gunduz.glassHighlight`, `glassSubtleHighlight`); şıklar ve haplar öteki gündüz camlarıyla aynı degrade dolgu ve kenardadır. Şık ve haplar gerçek bulanıklık almaz (bütçe en çok 2), aynı taklit zemini ve "şeffaflığı azalt"ta opak dolguyu kullanır.

Diğer bileşenler: `IyButton`, `IyChip`, `IySegmented`, `IySwitch`, `IyStepper`, `IyTextField`, `IyFeedbackPill`, `IyCountdown`, `IyAvatar`, `IyAvatarPicker`, `IyPodium`, `IyLeaderRow`, `IyBottomNav`, `CamZemin`, `OyunDesen`, `ModernFiligran`.

### CamZemin (v3, Nur Örgüsü)

Temel, `design/uretken-sanat/nur-orgusu.html`'deki **Nur Örgüsü**dür: hatem (8 köşeli yıldız) kafesi ve kafesin yollarında ilerleyen ışık. Hilal ve beş köşeli yıldızların süzüldüğü v2 örneği **iptal edildi**. Tasarım tuvalinde v3: `Cam-Zemin` (gece; tüm Cam ekranlarında) ve `Cam-Zemin-Gunduz`.

Katmanlar (arkadan öne): gradyan → Nur Örgüsü kafesi (soluk çizgiler) → yayılan ışıklar → semboller → kenar gölgesi.

Yayılma biçimleri (aynı anda en çok ikisi; 8–12 sn'de bir sırayla değişir):

1. **Halka dalgası:** büyük bir Nur yıldızından kafes üzerinde halka halka yayılan ışık; geçtiği çizgiler kısa süre parlar.
2. **Yol ışığı:** kafes çizgileri boyunca ilerleyen ışık izleri; kavşaklarda dallanır (Nur Örgüsü'nün akışı).
3. **Şerit süpürmesi:** ekranı çapraz geçen geniş, yumuşak ışık şeridi; desen şeridin altında belirginleşir.
4. **Yıldız parıltısı:** kafes düğümlerinde küçük yıldızlar yanıp söner.

Semboller: 1–2 büyük **Nur yıldızı** (16 köşeli faset altın yıldız, `design/assets/motifs/nur-yildizi-16.svg`; çok yavaş döner, halka dalgalarının kaynağıdır), kafes düğümlerinde küçük faset beş köşeli yıldızlar ve 8 köşeli hatemler.

Gece ve gündüz: sistemin açık/koyu ayarını izler. **Gece:** gece mavisi gradyan, açık renkli kafes, beyaz-turkuaz ışık, altın yıldızlar. **Gündüz:** açık gök mavisi–inci gradyan, koyu turkuaz-lacivert ve çok soluk kafes, yumuşak altın-turkuaz ışık, altın yıldızlarda ince koyu altın kontur; cam yüzeyler beyaz dolgulu, metin koyu (`themes.cam.gunduz`). Metin kontrastı iki modda da en az 4.5:1: gecede yol ışığı ve şerit süpürmesi kafes düğümlerinde parladığında zemin tek başına ~3,3:1'e iner; bu yüzden cam yüzey olmadan zemine doğrudan konan gövde metni `CamZeminTextScrim` (gecede %25 koyu katman, `themes.cam.zemin.color.textScrim`; gündüz saydam) üstünde durur. Büyük metin katmansız konabilir (her anda ≥ 3:1). Statik yedekler: `nur-gece.jpg`, `nur-gunduz.jpg`.

**Yıldızlar (kullanıcı kararı 2026-12-14, tuvalden bilinçli sapma):** tuvaldeki yıldızlar zeminden kopuk duruyordu; yavaş ve zemine kaynaşık yapıldı. Nur yıldızı 300 sn'de bir döner (tuvalde 120). Halka çıkışındaki ölçek darbesi 1,045 tepeye çıkar (tuvalde 1,09), yükselme 0,8 sn, bitiş 1,8 sn (tuvalde 0,35/1,2) ve doğrusal değil yumuşak eğridir. Faset yıldız parıltısı 1,8 kat yavaştır, saydamlığı .45 ile .8 arasında değişir (tuvalde .3 ile 1). Yıldız yüzey renkleri zemin rengine %35 karışır (gece `bgMid`, gündüz `bgTop`). Genel saydamlık Nur yıldızında 0,82, faset yıldızda 0,72'dir. Gündüz dış çizgisi kafes ailesinden `rgba(11,60,93,0.24)` rengindedir. Tokenlar `themes.cam.nurOrgu` ve `themes.cam.zemin` (`nurStarTurn`, `pulse`, `twinkle`) altındadır. Halka, yol ve süpürme zamanlaması değişmedi. `saveLayer` eklenmedi.

Soru ekranında hız yarıya iner; uygulama arka plandayken durur; hareketi azalt açıkken durağan kare; şeffaflığı azalt açıkken düz gradyan.

## 4. Cam efekti ve performans

- Bir ekranda en fazla 1–2 gerçek bulanıklık katmanı; çoklu cam yüzeylerde `BackdropGroup` + `BackdropFilter.grouped` (paylaşılan arka plan katmanı) kullan.
- `CamZemin` animasyonu: kafes bir kez `Picture`'a çizilir; ışıklar tek `CustomPainter` + tek `Ticker`, en çok 30 fps; soru ekranında yavaşlar; uygulama arka plandayken durur.
- Metin her zaman yeterince koyu bir alanın üstünde: cam dolgusunun altına gerekirse %20–30 koyu katman.
- Düşük donanım: ilk açılışta basit bir kare süresi ölçümüyle "Dengeli" veya "Pil dostu" önerilir.

## 5. Erişilebilirlik

- Kontrast 4.5:1 (gövde), 3:1 (büyük metin ve ikonlar). Token çiftleri testle doğrulanır.
- Doğru/yanlış renk + ikon + metin birlikte.
- Metin ölçeği 1.6'ya kadar taşmasız; 2.0'da kaydırma.
- "Hareketi azalt": döngüsel animasyonlar durur, geçişler anlık. "Şeffaflığı azalt": cam opak.
- Süre: 10 sn / 20 sn / süresiz; okuma süresi; sesli okuma.

## 6. Görsel dil ve dini hassasiyet

- Motifler: 8 köşeli yıldız (hatem), 16 köşeli faset Nur yıldızı ve küçük faset beş köşeli yıldızlar (Cam zemini, seri rozeti, bar yıldızları), lale, kandil, hilal, kubbe, açık kitap, nur (ışık).
- Peygamberler ve sahabe tasvir edilmez; ayet metni süs olarak kullanılmaz; Arapça yalnızca anlamı bilinen kısa ifadelerde (ör. "طريق العلم" = İlim Yolu).
- Avatarlar: 10 karakter (çocuk, genç, yetişkin, dede, nine; başörtülü seçenekler) + 6 amblem. Karakterler Avataaars (Pablo Stanley; kişisel ve ticari kullanım serbest) tabanlıdır, DiceBear ile üretilmiştir; amblemler projeye özgüdür. Künye ekranında atıf.

## 7. Varlıklar

`design/assets/`: `avatars/*.svg`, `patterns/oyun-desen.svg`, `patterns/modern-yildiz.svg`, `backgrounds/nur-gece.jpg`, `backgrounds/nur-gunduz.jpg` (Cam zemininin statik yedekleri), `motifs/nur-yildizi-16.svg`, `motifs/yildiz-5-faset.svg`. Nur yıldızının yön referansı `design/referans/nur-yildizi-referans.png` (uygulamaya girmez; uygulamada bizim çizdiğimiz vektör kullanılır). Lisanslar: `design/LISANSLAR.md`.
