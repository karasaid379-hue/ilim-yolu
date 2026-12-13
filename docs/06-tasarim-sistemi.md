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

- **Hareket:** mikro 150 ms, geri bildirim girişi 250 ms, "pop" 500 ms, seri rozeti büyümesi 450 ms, bonus damlası düşüşü 700 ms + sıçrama 300 ms, ekran parlaması 900 ms, taşma nabzı 1,2 sn döngü, geri bildirimde bekleme 1,3 sn, geri sayım adımı 1 sn, okuma 2,5 sn, puan sayma 1,2 sn, genel puana aktarma 1,4 sn. Eğri: standart (0.2, 0.8, 0.2, 1), yaylı (0.2, 0.9, 0.3, 1.2), düşüş (0.55, 0, 1, 0.45).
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
| `pendingDrop` | int? | Düşmekte olan bonus damlası (animasyon bitince `streakBonus`'a katılır) |

| Durum | Görünüm |
|---|---|
| Normal | Ham puan tema renginde sıvı dolgu (Cam: turkuaz ışıklı sıvı, cam tüp; Oyun: çizgili akan dolgu; Modern: ince çizgi); %30/%60/%80'de yıldız işaretleri yanar |
| Bonuslu | Sıvının üstünde altın katman, ince parlak sınır (menisküs) |
| Damla | Rozetten bara eğri boyunca düşen damla; değdiği yerde halka/sıçrama ve katmanın yükselmesi |
| Tam dolum (toplam = kapasite) | Bar uçtan uca dolar; boşluk veya ayrılmış taşma payı bırakılmaz. "Doldu!" anı: bar boyunca ışık süpürmesi, uçtaki Nur yıldızı parlar, kısa titreşim ve ses |
| Taşma katmanı (toplam > kapasite) | Tur sürer. Kapasiteyi aşan puan ve seri bonusları aynı barın üstünde soldan yeniden ilerleyen parlak altın ikinci katmanda birikir (bar dışına uzamaz). Bar hafifçe gerilir, nabız gibi parlar; "Taştı" etiketi. Cam: kenarlarda ışık çatlakları; Oyun: yıldızlar sallanır; Modern: ikinci katman ince altın çizgi |
| Hareketi azalt | Damla ve titreme yok; değerler anında; taşma durağan ışıma + "Taştı" etiketi |

\1

Görünüm (v3): bar soru sayısı kadar dilime ince çizgilerle bölünür; ham puan katmanında yavaş akan parıltı (Cam: içten parlayan nur, Oyun: çizgili akış, Modern: düz renk ve parlak kenar); %30/%60/%80 işaretleri küçük Nur yıldızlarıdır, geçilince yanar ve kısa ışık saçar. Tasarım tuvalindeki bar v2 görünümüdür; v3 bu tabloya göre yapılır.

### IyStreakBadge (seri rozeti)

\1

Görünüm (v3): rozet bir **seri madalyonudur**: ortada xN, arkasında 16 köşeli Nur yıldızı, altında beş basamak noktası (x2…x6) dolar. Her seviyede yıldız ışınları uzar ve ışıltı artar; x6'da tam altın hâle ve yavaş dönen ışınlar. Oyun: madalyon üstünde alev ve kıvılcım, seviye renkleri; Cam: cam madalyon, içten nur; Modern: sade hap rozet ve beş nokta. Yüzde yok.

### IyBonusDrop (bonus damlası)

Seri bonusu oluşunca rozetten kopar, 700 ms'de bara iner (düşüş eğrisi), 300 ms sıçrama. Cam: nur/su damlası (yarı saydam, parlak tepe yansıması); Oyun: altın damla; Modern: küçük altın nokta. Damla üstünde sayı yazmaz (bonus tutarı yalnızca sonuç ekranında görünür).

### IyAssistantSheet ve IyQuizReadyCard (Akıllı Rehber)

- **IyAssistantSheet:** ana ekrandaki komut çubuğundan açılan alt sayfa; başlık "Akıllı Rehber" (Oyun: "Akıllı Rehber Nur"), yanında "Cihazda çalışır" veya "Çevrimiçi" etiketi; kart, altta metin alanı (200 karakter) ve yatay kayan örnek çipler. Kart uzarsa yalnızca kart kayar; metin alanı ve çipler yerinde kalır. **Mikrofon düğmesi** (sesli komut): dokununca dinler ("Dinliyorum…" ve ses dalgası); tanınan metin alana yazılır, kullanıcı görür ve gönderir. Tanıyıcı yoksa veya izin verilmediyse düğme görünmez.
- **IyQuizReadyCard ("Yarışman Hazır!"):** başlık, kullanıcının komutu (alıntı), satırlar: Konular · Soru sayısı · Zorluk · Mod (tekrar turunda "Yanlışlarını tekrar"), uyarı satırı (az soru, seviye), birincil [Başla], ikincil [Değiştir], yapay zekâ kaynaklı kartlarda "Yanlış anladı" bağlantısı. Varyantlar: hazır, tekrar turu, anlaşılamadı (örnek çipler), reddedildi (dinî hüküm: sabit metin ve yönlendirme; bilgi sorusu: konu önerisi düğmesi), kapsam dışı. Kayıtlı ayardan gelen satırlarda küçük "kayıtlı ayar" etiketi. Oyun temasında maskot Nur kartın üstünde konuşma balonuyla; Modern temada "siz" dili ("Yarışmanız hazır"). Tuvaldeki karşılıkları: `Cam-Hazir`, `Oyun-Hazir`, `Modern-Hazir`.

### IySurface

`variant: card | glass | glassSubtle | glassTinted | flat`. Cam varyantları görsel kaliteye göre: Yüksek = gerçek `BackdropFilter` (gruplu), Dengeli = önceden bulanıklaştırılmış zemin + yarı saydam dolgu, Pil dostu / şeffaflığı azalt = opak yüzey.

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

Gece ve gündüz: sistemin açık/koyu ayarını izler. **Gece:** gece mavisi gradyan, açık renkli kafes, beyaz-turkuaz ışık, altın yıldızlar. **Gündüz:** açık gök mavisi–inci gradyan, koyu turkuaz-lacivert ve çok soluk kafes, yumuşak altın-turkuaz ışık, altın yıldızlarda ince koyu altın kontur; cam yüzeyler beyaz dolgulu, metin koyu (`themes.cam.gunduz`). Metin kontrastı iki modda da en az 4.5:1. Statik yedekler: `nur-gece.jpg`, `nur-gunduz.jpg`.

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
