# Tasarım sistemi

Görsel kaynak: tasarım tuvalinin kaynak dosyaları, `design/canvas-kaynak/*.dc.html` (her ekranın HTML/CSS kaynağı; ölçü, renk, gölge, animasyon değerleri buradan okunur). Tokenlar: `design/tokens/ilim-yolu.tokens.json`. Tema kartları: `design/theme-factory/`.

## 1. Temalar

| | Oyun: Çini macerası | Cam: Nur camı | Modern: Sade ışık |
|---|---|---|---|
| Varsayılan yaş | 0–14 | 15–29 | 30+ |
| Zemin | Parlak mavi (#1568BB; tuvalde #1673C9, bkz. "Normal mod kontrast düzeltmesi") + 8 köşeli yıldız deseni | Hareketli Nur Örgüsü (gece ve gündüz): hatem kafesi, kafeste yayılan ışıklar, 16 köşeli Nur yıldızları | Açık (#F5F8F8) + tek büyük yıldız filigranı |
| Yüzey | Beyaz kart, alttan 5–7 px "3B" gölge | Buzlu cam (gradyan dolgu, ince parlak kenar, bulanıklık) | Beyaz, 1 px çizgi |
| Birincil eylem | Yeşil 3B buton, lacivert yazı | Turkuaz renkli cam, parıltı | Koyu turkuaz düz buton |
| Başlık / gövde | Baloo 2 / Nunito | Sora / Plus Jakarta Sans (+ Amiri) | Instrument Serif / Manrope |
| Dil | Neşeli, ünlemli ("HAZIR OL!") | Sakin, zarif ("Hazır ol") | Kibar, saygılı ("Hoş geldiniz") |

Tema seçimi: `AppTheme { oyun, cam, modern }` + `ThemeMode.auto` (yaşa göre). Ekran kodu ortaktır; yalnızca `ThemeExtension`'lar ve bileşen varyantları değişir.

## 2. Tokenlar

Renk, yazı, köşe, boşluk, cam ve hareket değerleri JSON dosyasındadır. Önemli kurallar:

- **Hareket:** mikro 150 ms, geri bildirim girişi 250 ms, "pop" 500 ms, seri rozeti büyümesi 450 ms, bonus yıldızı düşüşü 700 ms + sıçrama 300 ms, ekran parlaması 900 ms (yalnız Cam ve Modern; Oyun'da tam ekran parlama yok), puan yükselmesi ("+91") Cam ve Oyun 1,1 sn (`pointsRise`), Modern 1 sn (`pointsRiseModern`), puan barı dolumu 700 ms, taşma renk kayması 1,2 sn, taşma nefesi 2,4 sn döngü, eşik işareti pop 420 ms ve halka 600 ms, geri bildirimde bekleme 1,3 sn, geri sayım adımı 1 sn, okuma evresi en az 3 sn (`readingMin`) en çok 20 sn (`readingMax`; arası `karakter × 100 ms`, `ReadingTimePolicy`), puan sayma 1,2 sn, genel puana aktarma 1,4 sn. Eğri: standart (0.2, 0.8, 0.2, 1), yaylı (0.2, 0.9, 0.3, 1.2), düşüş (0.55, 0, 1, 0.45), bar dolumu (0.16, 1, 0.3, 1), taşma kayması (0.37, 0, 0.63, 1).
- **Yıldız eşikleri:** bar kapasitesinin %30, %60, %80'i.
- **Puan gösterimi:** tur sırasında sayı toplam puandır (ham puan + seri bonusu, en az 0; 2026-12-15); "+91" yükselmesi yalnız ham puan artışını gösterir; "/ en yüksek puan" ve yüzde hiçbir bileşende yok; seri yalnızca x2…x6.
- **Dokunma:** en az 48 dp (tuvalden bilinçli sapma: Android kılavuzu `androidTapTargetGuideline` 48 dp ister; tuvalde 44–46 dp; projenin "en az 44" ilkesiyle uyumludur); şık en az 56 dp. Görünür boyutu 48'den küçük öğelerde (küçük simge, sıkı sekme, anahtar, "Soruyu sesli oku" düğmesi 40 dp) yalnız dokunma alanı 48'e genişler; çip, adım düğmesi, simge düğmesi, gönder düğmesi ve örnek komut kutusu gibi tuvalde 42–46 dp olanlar 48 dp çizilir (`minTarget`, `chipHeight`, `stepperButton`, `iconButtonSize`, `sendSize`, `triesMinHeight`). Kontrol: soru ekranı, ana ekran ve ayar ekranları `androidTapTargetGuideline` + `iOSTapTargetGuideline` + `labeledTapTargetGuideline` + metin kontrastı testlerinden geçer.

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
| `rawScore` | int | Ham puan (eksi olabilir) |
| `streakBonus` | int | Seri bonusu; altın katman olarak çizilir ve sayıya (toplam) girer |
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

Geri çağrılar: `onDropLanded` (seri bonusunun düşen yıldızı bara değdi; çağıran bonusu `streakBonus`'a katar ve `pendingDrop`'u temizler), `onFilled` ("Doldu!" anı; titreşim ve ses için). Bar puan hesaplamaz: verilen sayıları `ilim_core` içindeki `ScoreBarGeometry` ile oranlara çevirir (toplam = kapasite → 1.0; taşma sağ uçtan başlar, 1105/1000 → 0.105; yıldız eşikleri %30/%60/%80, tam sayı karşılaştırmasıyla). Sayı olarak toplam yazılır (`ScoreBarGeometry.total`; katmanlar `visibleRaw` + `visibleBonus` = toplam); "/ en yüksek" ve yüzde hiçbir yerde yoktur. Ekran okuyucu "Puan" etiketini ve toplamı okur; taşmada "taştı" eki eklenir (yüzde ve kapasite okunmaz). Bütün efektler (dolum, renk kayması, süpürme, düşen yıldız, taşma parıltısı, nefes) tek bir `AnimationController` ile çizilir; saat yalnız geçiş, tek seferlik efekt ya da taşma nefesi varken çalışır; "Taştı" etiketi ARB'den gelir (Oyun "TAŞTI!", Cam "Taştı!", Modern "Taştı"). Pil dostu kalitede yalnızca nefes durur.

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

### Tur ekranı bileşenleri (A4)

- **IyQuestionCard:** konu ve zorluk etiketi, soru metni (kırpılmaz), "Soruyu sesli oku" düğmesi yalnız sesli okuma yeteneği varsa. Hadis künyesi bu karta girmez (A5 açıklama ekranı). Modern'de etiket ve soru metni yatayda ortalıdır (sesli oku düğmesinin karşısında aynı genişlikte boşluk bırakılır); Oyun ve Cam tuvaldeki gibi sola yaslıdır.
- **IyReadingPill:** okuma evresi hapı: "Önce soruyu oku", boşalan çubuk ve "Hazırım" (Oyun'da sarı vurgu, Cam ve Modern'de birincil düğme: okuma evresinin tek ana eylemi). Çubuk kendi saatini tutmaz, motorun kalan okuma süresini gösterir (`RoundEngine.phaseTimer`); ara verme, çıkış onayı, donma ve sesli okumanın 20 sn'lik uzatması çubukta da görünür. Hareketi azalt açıkken çubuk dolu durur. Okuma evresi olan turlarda hap yeri her soruda ayrılır ve süre barı okumada dolu durur: okumadan cevaba geçerken yerleşim zıplamaz. Modern'de hap ve "Hazırım" yuvanın genişliğini doldurur (şıklarla aynı genişlik çizgisi; çubuk hapın içini kaplar, büyük metinde başlık hapın içinde sarar); Oyun ve Cam'da hap içeriği kadardır. Sesli okuma yeteneği varsa (ya da ekran okuyucu modunda) `IyReadAloudButton` (simge düğmesi, hedef 48 × 48 dp; okurken simge durdur karesine döner, etiket "Okumayı durdur / Tekrar dinle / Soruyu sesli oku") hapın ve "Hazırım"ın yanında aynı satırdadır (`aside`); böylece Oyun'da dört şık 390 × 844, ölçek 1.0'da kaydırmadan sığar; büyük metinde satır sarılır. Soru kartıyla şıklar arasındaki yuva yalnız okuma hapı ve geri bildirim hapı içindir, her temada ortalıdır; cevap beklenirken boştur (ipucu metni yok). Modern'de ölçeğe bölünmüş genişlik 240 dp'nin altına inince (`readingPillStackBelow`; ör. 390 dp ×1.6 → 219, 320×568 ×2.0) hap tam satır olur, "Hazırım" ve okuma düğmesi altında ortalı sarılır; böylece başlık üç satıra bölünmez (A6 tur B; eşik önce 150 idi). **Yuva sabitliği (A6 tur B):** okuma evresi olan turlarda yer tutucu hap, sesli okuma düğmesi varsa onun yerini görünmez 48 × 48 dp'lik bir kutuyla tutar; aksi hâlde dar yerde (Cam, 390 dp) okumada "Hazırım + düğme" ikinci satıra sarılıp yuva 108 dp olurken cevap evresinde ≈54 dp kalır ve şıklar ≈56 dp zıplardı (`round_screen_test` D1, sesli okuma açık ve kapalı). Okuma düğmesi **okunurken** zeminini vurgu rengine çevirir (Oyun turkuaz, Cam seçili cam, Modern yumuşak vurgu; yüksek kontrastta 2 dp çerçeve) ve simgesi dolu durdur karesidir (`M7 7h10v10H7z`); okunmuyorken tek dalgalı hoparlördür. Üst çubuktaki "Sesleri kapat" iki dalgalı hoparlör kullanır (`IyGlyph.speakerWaves`, tuval Oyun-Soru üst çubuk; üstü çizili hâli ve `toggled` durumu dahil); iki simge böylece ayrışır. "Tekrar dinle" görsel olarak "Soruyu sesli oku"dan ayrılmaz (aynı eylem; ayrım yalnız ekran okuyucu etiketindedir; küçük bir "yenile" ayrımı 40 dp'lik düğmeyi ve dar yuvayı kalabalıklaştırırdı).
- **IyRoundInfo:** geri sayımda (3, 2, 1) puan barının yerinde duran sade tur bilgisi; puan barı geri sayımda çizilmez, ilk soruyla (okuma evresi dahil) gelir. Turun ayarına göre en çok üç satır, öncelik sırasıyla: (a) süre ve puan kuralı (klasik/rahat: motorun cevap süresi `QuizMode.answerSeconds` ve "hızlı cevap daha çok puan"; süresiz: süre sınırı yok ve taban puan `ScoringPolicy.basePoints`), (b) okuma evresi varsa "Önce soruyu oku, hazır olunca Hazırım'a dokun", (c) eksi puan açıksa "Yanlış cevap puan düşürür (iki şıklı sorular hariç)", değilse seri bonusu. Oyun'da oyunsu, Modern'de "siz" dili (ARB `roundInfo*`). Görünüm: Oyun'da beyaz 3B kart, Cam'da soluk cam (`IySurfaceKind.soft`), Modern'de kartsız, üstte puan bölümündeki ince çizgi; her satırda küçük simge (saat, kitap, uyarı/alev). Metin ölçeği 1.6'da satırlar sarar, alan büyür; ×2.0 ve 320×568'de alan sayacı ezmesin diye yüksekliği tur alanının %55'iyle sınırlıdır ve gerekirse kendi içinde kayar (A6, `layout_test`); ekran okuyucu tek blok olarak okur; animasyonu yoktur. Tokenlar `shared.detail.roundInfo*`.
- **IyTimerBar**, **IyScoreBar**, **IyStreakBadge**, **IyBonusDrop:** yukarıdaki tanımlar. Süresiz modda süre barı ve saniye çizilmez.
- **IyScreenFlash:** cevaptan sonra tek seferlik tam ekran parlama; Cam (radyal degrade) ve Modern (ince iç halka). Oyun'da yoktur; "Süre doldu"da, hareketi azaltta ve Pil dostu kalitede çizilmez.
- **IyPointsRise:** doğru cevapta "+91" yükselmesi (`pointsRise`, `pointsRiseModern`); yalnız ham puan artışı. Hareketi azalt açıkken anında ve yerinde görünür.
- **IyRoundOverlay:** tam ekran katman; tur sonu, ara verildi ("Devam Et", "Turu bırak"; örtü opak, soru görünmez) ve kayıt hatası ("Tekrar dene", "Çık"). Kart `IySurface` ile çizilir; Cam'da Yüksek kalitede `IyGlassBackdrop.overlay`; şeffaflığı azalt açıkken örtüler opak.
- **IyResultDots** (yalnız Modern, tuval Modern-Soru): puan barının altında soru başına bir şerit. Renge ek şekil: doğru dolu, yanlış ortasından kırık, boş içi boş çerçeveli; şu anki soru vurgu renginde. Ekran okuyucu tek görsel olarak "Soru sonuçları: N doğru, N yanlış, N boş" okur.
- Soru sırasında Cam zemininin hızı 0,5'tir.
- **Pil dostu kalitede tur ekranı:** döngüsel ve tam ekran parlamalar kapanır (`IyScreenFlash` çizilmez, puan barının nefesi durur); tek seferlik efektler sürer ("+puan" yükselmesi, okuma hapının boşalması, damla ve dolum geçişi).

**Tuvalden türetilenler (tasarım onayı bekliyor):** şu öğeler tuvalde yoktur ya da yalnız bir temada vardır; tuvalin düzeni ve tokenlarıyla türetildi:
- "Hazırım" düğmesi ve Cam ile Modern'deki okuma hapı (tuvalde okuma evresi yalnız Oyun'da var; ADR 0017);
- "Ara verildi" ve "Kayıt yapılamadı" katmanları;
- Cam ve Modern tur sonundaki yıldızlar;
- geri sayımın, soru ve şıklar gizliyken sayaçla aynı yerleşimde çizilmesi;
- geri sayımdaki tur bilgi alanı (`IyRoundInfo`; kullanıcı kararı 2026-12-16): tuvalde yoktur, puan kartının yerinde ve tuvalin yüzey, çizgi ve yazı tokenlarıyla türetildi.

**Tuvalden bilinçli sapma (kullanıcı kararı 2026-12-16):** Modern soru ekranında konu · zorluk etiketi, soru metni, okuma hapı ve geri bildirim yuvası tuvaldeki (Modern-Soru) sola yaslı düzen yerine yatayda ortalıdır; okuma hapı şıklarla aynı genişliktedir. Şıkların iç düzeni (harf rozeti ve sola yaslı metin) değişmedi.

**Tuvalden bilinçli sapma: normal mod kontrast düzeltmesi (A6, kullanıcı onayı 2026-12-17; erişilebilirlik ilkesi).** Denetimde dört normal mod açığı bulundu; tuvaldeki değerler yerine şunlar kullanılır (token dosyası, `Iy*` sınıfları ve `tokens_match_test` birlikte güncellendi; çiftler `contrast_test`, `shell_contrast_test` ve `iy_surface_contrast_test` içinde zorunludur, `_knownGaps` yalnız Modern kenar çiftini taşır):

| Öğe | Tuval | Şimdi | Oran (önce → sonra) |
|---|---|---|---|
| Oyun zemini (`bgTop/bgMid/bgBottom`) | `#1673C9` | `#1568BB` | beyaz metin, desen çizgisi üstünde ≈3.9 → 4.84 (düz zemin 4.86 → 5.63) |
| Oyun desen çizgisi (`oyunDesen.stroke`) | alfa .13 (`0x21`) | alfa .08 (`0x14`) | (yukarıdaki) |
| Oyun desen noktası (`oyunDesen.dot`) | alfa .16 (`0x29`) | alfa ≈.106 (`0x1B`) | nokta üstünde beyaz metin 4.13 → 4.58 (çizgi gerekçesiyle birlikte) |
| Oyun süre çubuğu izi (`timerTrack`) | `rgba(255,255,255,.30)` | `rgba(4,34,74,.45)` (koyu kuyu) | dolgu/iz 1.95 → 6.16; düşük dolgu/iz 1.03 → 3.24 |
| Modern düşük süre dolgusu (`timerLowFill`) | `#E0A100` | `#8A6100` | dolgu/iz 1.89 → 4.62 |
| Modern uyarı simgesi (`warning`) | `#E0A100` | `#8A6100` | beyaz üstünde 2.27 → 5.54 (`warningSoft` 4.96) |
| Cam gündüz kürsü kenarı (`medal1/2/3Edge`) | `#F6D27E` / `#DFE8F2` / `#E3B08A` | `#627C90` (üçü) | kenar/zemin ≈1.29 → ≥ 3.23 (gradyanın en koyu yerinde; kullanıcı `#6A8497` önermişti, `#C3E3EE` üstünde 2.90 verdiği için biraz koyulaştırıldı) |

Cam gündüz kürsüsünde kaide çerçevesi artık madalya kenarıdır (opak 1 dp; gece değişmez: yüz renginden); avatar halkası madalya rengini (altın, gümüş, bronz) yüz renginden alır. Modern `border` / yüzey çifti (1.25:1) normal modda tuval değeriyle kalır (süs çerçevesi; yüzeyi gölge ayırır; yüksek kontrastta 2 dp koyu çerçeve vardır). Oyun'un tuvalden gelen başka renkleri (sarı dolgu `#FFCF3D`, turkuaz `#2FD3C9`) üstündeki koyu metinle ≥ 8:1 doğrulandı; bozulan çift yok. Tuval kaynağı (`design/canvas-kaynak`, `design/theme-factory/ilim-yolu-oyun.md`) değiştirilmedi.

### IyAssistantSheet ve IyQuizReadyCard (Akıllı Rehber)

- **IyAssistantSheet:** ana ekrandaki komut çubuğundan açılan alt sayfa; başlık "Akıllı Rehber" (Oyun: "Akıllı Rehber Nur"), yanında "Cihazda çalışır" veya "Çevrimiçi" etiketi; kart, altta metin alanı (200 karakter) ve yatay kayan örnek çipler. Kart uzarsa yalnızca kart kayar; metin alanı ve çipler yerinde kalır. **Mikrofon düğmesi** (sesli komut): dokununca dinler ("Dinliyorum…" ve ses dalgası); tanınan metin alana yazılır, kendiliğinden gönderilmez; kullanıcı görür ve gönderir. Tanıyıcı yoksa veya izin verilmediyse düğme görünmez. **Dal 1 yayınında tanıyıcı yoktur (`NoSpeechRecognizer`), bu yüzden mikrofon gizlidir** (ADR 0016); düğme ve dinleme görünümü sahte tanıyıcıyla test edilir. Kartın altında sabit kapsam notu: "Akıllı Rehber yalnızca yarışma hazırlar; dini sorulara cevap vermez…".
- **IyQuizReadyCard ("Yarışman Hazır!"):** başlık, kullanıcının komutu (alıntı), satırlar: Konular · Soru sayısı · Zorluk · Mod (tekrar turunda "Yanlışlarını tekrar"), uyarı satırı (az soru, seviye), birincil [Başla], ikincil [Değiştir], yapay zekâ kaynaklı kartlarda "Yanlış anladı" bağlantısı. Varyantlar: hazır, tekrar turu, anlaşılamadı (örnek çipler), reddedildi (dinî hüküm: sabit metin ve yönlendirme; bilgi sorusu: konu önerisi düğmesi), kapsam dışı. Kayıtlı ayardan gelen satırlarda küçük "kayıtlı ayar" etiketi. Oyun temasında maskot Nur kartın üstünde konuşma balonuyla; Modern temada "siz" dili ("Yarışmanız hazır"). Tuvaldeki karşılıkları: `Cam-Hazir`, `Oyun-Hazir`, `Modern-Hazir`.

### IySurface

`variant: card | glass | glassSubtle | glassTinted | flat`. Cam varyantları görsel kaliteye göre aşağıdaki tabloya uyar.

**Görsel kalite** (Profil > Görünüm). Kullanıcının seçimi `VisualQualityPreference`'tır: `auto` (Otomatik, varsayılan), `high`, `balanced`, `batterySaver`. Çizimde kullanılan çözülmüş kademe her zaman üç değerden biridir (`VisualQuality`: `high`, `balanced`, `batterySaver`); Otomatik'te kademe cihazın kare sürelerinden seçilir.

| Ayar | Cam yüzeyleri | Cam zemini (`CamZemin`) | Döngüsel animasyonlar |
|---|---|---|---|
| Otomatik (varsayılan) | Aşağıdaki üç kademeden biri; ölçüme göre | | |
| Yüksek | Azami kalite: her üst düzey cam gerçek bulanıklık (`BackdropFilter.grouped`), tuvaldeki kendi blur + saturate değeriyle; bütçe yok | Hareketli, tam katman | Açık |
| Dengeli | Taklit cam: yarı saydam dolgu + koyu alt katman (ya da önceden bulanıklaştırılmış zemin) | Hareketli | Açık |
| Pil dostu | Taklit cam | Sabit | Kapalı (puan barı ve seri rozeti döngüleri, Nur, dinleme dalgası durur) |

**Yüksek (kullanıcı kararı 2026-12-15: "olabildiğince en iyi"; zayıf cihazları Otomatik korur).** Yapılanlar:

- Bulanıklık bütçesi kalktı (`kMaxRealBlurs = null`; `IyGlassScope.maxRealBlurs` yalnız açıkça verilirse sınırlar). Bir `IyGlassScope` içindeki her üst düzey cam gerçek bulanıklık alır: kartlar ve düğmeler (`glass.surface/subtle/tinted/selected`), çip ve ikincil düğme (14), şık (18, saturate 1.6), geri bildirim hapı (16), seri rozeti (12), başlat küresi (14, saturate 1.8), geri sayım diski (`.g`: 22, 1.6), anahtar yolu (12), Akıllı Rehber alt sayfası (26, 1.6; Yüksek'te tuvaldeki yarı saydam dolguyla, öteki kalitelerde opak). Değerler `themes.cam.glass.backdrop` tokenlarındadır (`IyGlassBackdrop`), tuvalden okunmuştur.
- İç içe cam: gerçek bulanıklıklı bir camın içindeki cam ikinci bulanıklık çizmez. Gerekçe: tuvalde `backdrop-filter` taşıyan öğe bir *backdrop root*'tur; içindeki camın arkası sayfa zemini değil, üst camın dolgusudur. Bulanıklık üstüne bulanıklık tuvalden daha bulanık ve (saturate çarpımı yüzünden) daha doygun görünürdü. İç cam üst camın canlı bulanıklığı üstüne dolgu, kenar ve ışıkla çizilir; önceden bulanıklaştırılmış durağan zemin görüntüsü kullanılmaz (canlı zeminle kayma yapardı). Koyu alt katman (`imitationUnderlay`) kalır: üst camın dolgusu üstüne binen renkli/soluk dolgu aksi hâlde metni 3,76:1'e düşürüyordu. Aynı kural kendi tarifini taşıyan `IyGlassPane`'e de uygulanır (kartın içindeki şık kutusu ve geri bildirim hapı).
- Kontrast: gerçek bulanıklık zemin çizgilerini yumuşatır ama aydınlık bölgeleri (yol ışığı, şerit, aurora, nur yıldızının yayılan ışığı) karartmaz. Gece camında dolgunun altına `realUnderlay` (rgba(3,19,31,.62)) serilir; katmansız kartta gövde metni döngü boyunca 3,45:1'e iniyordu, katmanla bütün türlerde, iç içe camda, şıkta ve hapta her anda ≥ 4.5:1 (`iy_surface_contrast_test`, "Yüksek"). Gündüz katmanı saydamdır.
- İletişim kutuları her kalitede opak kalır (okunurluk kararı, `IlimDialog`); şeffaflığı azalt her kalitede opak; hareketi azalt her kalitede durağan.
- Bilerek yapılmayanlar: kırılma/"sıvı cam" (Flutter 3.50 kararlı sürümünde hazır bir API yok; `ImageFilter.shader` özel gölgelendirici ve Impeller ister, Skia/test ortamında geri dönüşü yok); ek gren/dither (Flutter degradeleri zaten dither'lı çizer; bulanık zeminde bantlaşma görülmedi); `FilterQuality.high` (Cam yolunda raster görüntü yok, zemin ve avatarlar vektördür); zemin animasyonları Dengeli'de de tam katman ve tam akıcılıkta olduğundan Yüksek'e ek bir şey gerekmedi.

**Otomatik.** Ölçüm Flutter'ın kare süreleriyledir (`SchedulerBinding.addTimingsCallback`, `FrameTiming.buildDuration` / `rasterDuration`; motor bunları yaklaşık saniyede bir toplu verir, ek kare ya da zamanlayıcı kurulmaz). Kare bütçesi ekranın o anki tazeleme hızıdır (`View.display.refreshRate`, her bildirimde yeniden okunur; 60/90/120/144 Hz → 16,67/11,11/8,33/6,94 ms; geçersizse 60 Hz, 30–240 Hz arasına sınırlanır). Karar saf Dart'tadır (`ilim_core` `AutoQualityPolicy`, `AutoQualityTracker`; uygulamada `AutoQualityMonitor`, `autoVisualQualityProvider`). Eşikler:

| Kural | Değer |
|---|---|
| Açılışta sayılmayan süre (gölgelendirici derleme) | 3 sn |
| Kademe değişince sayılmayan süre | 2 sn |
| Pencere / karar sıklığı | 4 sn'lik kare / 2 sn'lik karede bir: 60 Hz'de 240/120, 90 Hz'de 360/180, 120 Hz'de 480/240, 144 Hz'de 576/288. Tepki süresi ekran hızına bağlı değildir; ekran hızı çalışırken değişirse pencere yeni hıza uyar |
| Karar için en az örnek | Pencerenin %75'i (60 Hz'de 180, 120 Hz'de 360) |
| Kare maliyeti | build ile raster'ın büyüğü (iki iş parçacığı koşut çalışır) |
| Yukarı (Pil dostu → Dengeli → Yüksek) | takılma ≤ %0,5 ve maliyet p90 ≤ bütçe × 0,5 ve raster p90 ≤ bütçe × 0,4 |
| Aşağı, hızlı (Yüksek → Dengeli) | tek kararda takılma > %5 ya da raster p90 > bütçe × 0,85 |
| Aşağı, sürekli (Yüksek → Dengeli) | art arda 3 kararda takılma > %1 (kesintisiz çizimde ilk karardan 4 sn sonra). %0,5–1 arasında kademe değişmez |
| Build süresi | Takılma oranına zaten girer (maliyet = ikisinin büyüğü); ayrı bir iniş kuralı değildir: camı kapatmak raster'ı ucuzlatır, yavaş build'i düzeltmez |
| Aşağı (Dengeli → Pil dostu) | aynı eşikler, bütçe en az 60 Hz'inki: 120 Hz ekranda 60 kare/sn tutan cihaz hareketini kaybetmez |
| Histerezis (kalıcı tavan) | Bir kademeden inilince o kademe ve üstü tavanın üstünde kalır; tavan `app_meta`'ya anıyla yazılır (`device.visual_quality_ceiling`, `device.visual_quality_ceiling_at`, UTC) ve sonraki açılışlarda da geçerlidir |
| Tavanın bekleme süresi | 7 gün (`AutoQualityPolicy.ceilingRetry`); dolunca üst kademe bir kez daha denenir, yine takılırsa yeniden iner ve süre baştan başlar. Kayıt gelecekteyse (cihaz saati geri alındı) geçen süre bilinemez: tavan kalır, anı bugüne çekilip yeniden yazılır; böylece en çok 7 gün daha sürer |
| Ölçüm koşulu | Tercih Otomatik, tema Cam ve cam opak değil (`glassMode != opaque`). Oyun/Modern'de ve şeffaflığı azalt açıkken cam çizilmez; oradaki kare süreleri Yüksek'in maliyetini göstermez, Yüksek öğrenilmez |
| Kare anı | Her kare kendi raster bitiş anıyla sayılır (`FramePhase.rasterFinish`, motorun monotonik saati); toplu gelen bildirimde ısınmaya düşen kareler tek tek atılır |
| Yeniden başlama | Ölçüm durup yeniden başlayınca (el ile seçimden Otomatik'e dönüş, Cam'a geçiş, şeffaflığı azaltın kapanması) tampon boşaltılır, ilk 2 sn (yerleşme) sayılmaz |

İlk açılışta öğrenilmiş kademe yoksa Dengeli'den başlanır; değişen kademe `app_meta` `device.visual_quality_auto` anahtarına yazılır ve sonraki açılış oradan başlar. Kapanırken daha yüksek bir kademe kaydedilmiş olsa da geçerli tavan aşılmaz (tavandan başlanır). Ölçüm yalnız yukarıdaki koşulda çalışır; el ile bir kademe seçilince durur. Kalite değişince (Otomatik'in oturum içindeki kendiliğinden geçişi dahil) cam bileşenlerin ağacı aynı kalır: yalnızca arka katman (bulanıklık, taklit zemin görüntüsü ya da hiçbiri) değişir, metin alanının odağı ve bileşen durumu korunur (`quality_tree_stability_test`). Tercih `device.visual_quality` anahtarındadır (`auto`, `high`, `balanced`, `batterySaver`); önceki sürümlerin kayıtlı `high`, `balanced`, `batterySaver` değerleri aynen okunur, kayıt yoksa Otomatik.

Ekrandaki açıklamalar: Otomatik "Bu cihazın performansına göre seçilir. Şu an: {kademe}."; Yüksek "En iyi görüntü; güçlü cihazlar içindir. Takılma olursa Otomatik’i seç." (Modern: "seçin"); Dengeli "Cam temasında bulanıklık yok, yarı saydam cam; hareketli zemin."; Pil dostu "Bulanıklık yok, sabit zemin; döngüsel hareketler durur." Profil sekmesindeki özet Otomatik'te "Otomatik (Dengeli)" gibi o anki kademeyi de söyler.

- "Şeffaflığı azalt" açıkken her ayarda opak yüzey kullanılır; "hareketi azalt" açıkken her ayarda döngüler ve giriş animasyonları durur. `IyStartButton`, `IyCountdown`, `IyBonusDrop` yalnızca "hareketi azalt"a bakar.
- Görsel kalite cihaz ayarıdır (profil başına değil); `user.db` `app_meta` tablosunda saklanır ve uygulama yeniden açılınca korunur.
- Cam görünümü (Cihaza uy / Gece / Gündüz), yazı boyutu, "hareketi azalt" ve "şeffaflığı azalt" ise **profil başınadır** (§5).

**Tek cam reçetesi (kullanıcı kararı 2026-12-14):** Cam gece ve gündüzde yüzey çizen her bileşen (kart, kutu, düğme, hap, segment izi, sayı ayarlayıcı, metin alanı, alt gezinme, şık kutusu, geri bildirim hapı, süre çubuğu izi, geri sayım diski, seri rozeti) dolgusunu `IyGlassPane`, kenarını ve üst iç ışığını `IyGlassRim` / `IyGlassFinish` ile çizer. Çerçeve dört kenarda eşit kalınlıkta (`glassRimWidth` 1 dp; yalnız "doğruyu göster" şıkkı tuvaldeki gibi 2 dp) ve tek renktir. Üst ışık (tuvaldeki `inset 0 1px 0`) çerçevenin üstüne binmez; çerçevenin içinde, köşe yarıçapını izleyerek çizilir, yan kenarlara doğru incelip söner ve `glassSheenSoftness` ile yumuşatılır. Şık ve hapların ışık rengi `component.answer/feedback.*.highlight` tokenındadır. Gündüzde bütün camlar ışık taşır (`cam.gunduz.glassHighlight`, `glassSubtleHighlight`); şıklar ve haplar öteki gündüz camlarıyla aynı degrade dolgu ve kenardadır. Şık ve haplar gerçek bulanıklık almaz (bütçe en çok 2), aynı taklit zemini ve "şeffaflığı azalt"ta opak dolguyu kullanır.

Diğer bileşenler: `IyButton`, `IyChip`, `IySegmented`, `IySwitch`, `IySlider` (tema varyantlı kaydırıcı: 48 dp dokunma alanı, anlamsal değer ve artır/azalt, klavye okları, animasyonsuz; `sliderTrackHeight`, `sliderThumb` tokenları), `IyStepper`, `IyTextField`, `IyFeedbackPill`, `IyCountdown`, `IyAvatar`, `IyAvatarPicker`, `IyPodium`, `IyLeaderRow`, `IyBottomNav`, `CamZemin`, `OyunDesen`, `ModernFiligran`.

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

- Gerçek bulanıklık yalnız Yüksek kalitededir; çoklu cam yüzeylerde `BackdropGroup` + `BackdropFilter.grouped` (paylaşılan arka plan katmanı) kullanılır. Yüksek'te bütçe yoktur (kullanıcı kararı 2026-12-15): her üst düzey cam bulanır, iç içe cam ikinci bulanıklık çizmez (§IySurface). Zayıf cihazları Otomatik kalite korur.
- `CamZemin` animasyonu: kafes bir kez `Picture`'a çizilir; ışıklar tek `CustomPainter` + tek `Ticker`, en çok 30 fps; soru ekranında yavaşlar; uygulama arka plandayken durur.
- Metin her zaman yeterince koyu bir alanın üstünde: cam dolgusunun altına gerekirse %20–30 koyu katman.
- Düşük donanım: ilk açılışta basit bir kare süresi ölçümüyle "Dengeli" veya "Pil dostu" önerilir.

## 5. Erişilebilirlik

- Kontrast 4.5:1 (gövde), 3:1 (büyük metin ve ikonlar). Token çiftleri testle doğrulanır.
- Doğru/yanlış renk + ikon + metin birlikte.
- Metin ölçeği 1.6'ya kadar taşmasız; 2.0'da kaydırma.
- "Hareketi azalt": döngüsel animasyonlar durur, geçişler anlık. "Şeffaflığı azalt": cam opak.
- **Profil > Görünüm** (profil başına; `user.db` `profiles` tablosu, profil silinince birlikte silinir). Uygulama tercihi platformun erişilebilirlik ayarını hiçbir zaman zayıflatmaz:

  | Ayar | Seçenekler | Etkin değer |
  |---|---|---|
  | Cam görünümü | Cihaza uy / Gece / Gündüz (yalnızca etkin tema Cam iken görünür) | Cihaza uy: platformun açık/koyu ayarı |
  | Yazı boyutu | Kaydırıcı (`IySlider`) 1.0–2.0, 0,1 adım; değer "%130" görünür, "yüzde 130" okunur; sürüklerken önizleme anında değişir, kayıt sürükleme bitince (adım adım ayarda her adımda) | en büyük(platform, seçim), üst sınır 2.0; platform büyükse "Cihaz ayarı daha büyük: %150 kullanılıyor." |
  | Hareketi azalt | anahtar | platform VEYA uygulama; platformda açıksa anahtar açık ve kilitli, "Cihaz ayarı açık" |
  | Şeffaflığı azalt | anahtar | platform (iOS "şeffaflığı azalt"; Android'de böyle bir ayar yok, platform kanalı sonra bağlanır) VEYA uygulama; aynı kilit kuralı. Platformun yüksek kontrastı bunu AÇMAZ |
  | Yüksek kontrast | anahtar (A6 Parça 5) | platform (`MediaQuery.highContrast`) VEYA uygulama (`AppearancePrefs.highContrast`); aynı kilit kuralı |

  Ekran düzeni (sıkı; 390 × 844 ×1.0'da bütün ayarlar en çok 1,5 ekran, testle denetlenir): her bölüm tek kart; başlık ve kısa not. Tema (Otomatik / Oyun / Cam / Modern), Cam görünümü ve Görsel kalite `IySegmented` (genişleyen) ile seçilir; altında yalnızca seçili seçeneğin tek satır açıklaması (Otomatik'te ve Cihaza uy'da "Şu an: …"). `IySegmented` genişleyen kipte önce eşit paylaşır, en geniş etiket sığmazsa genişlikleri etiketle orantılı yapar, toplam da sığmazsa (dar ekran, ×1.6–2.0) seçenekleri alt alta dizer; metin küçültülmez. Kart aralığı `spacing.m`, kart içi `spacing.l`/`spacing.s`. Kayıtlı alan sürekli değerdir: `profiles.text_scale REAL` (şema v3; v2'deki `text_size` metni göçte normal 1.0, large 1.3, larger 1.6, largest 2.0 olarak eşlenir).

  Kökte `IlimAppearanceRoot` bunları `MediaQuery` (`textScaler`, `disableAnimations`) ve `IyVisualSettings` ile bir kez uygular. Platformun "kalın yazı" ayarı Flutter'ın `Text` bileşeni tarafından zaten uygulanır; ayrı bir uygulama ayarı yoktur. Yüksek kontrast aşağıda anlatılır.
- **Profil > Ses (A6 Parça 5b) — tasarım onayı bekliyor.** Tuvalde yoktur; Görünüm ekranından türetildi (aynı kart, başlık, not, `IySwitch`/`IySegmented`/`IySlider` ve tokenlar; kapısızdır, tercihler profil başınadır). Düzen, sırayla: ekran okuyucu açıkken bilgi notu; "Sesleri kapat"; "Efekt sesleri" ana anahtarı, altı alt anahtar (doğru, yanlış, düğme ve şık, seri, rozet, tur sonu) ve 0–100 efekt düzeyi kaydırıcısı (10'ar adım); "Arka plan sesi" Kapalı / Doğa / Yumuşak ton (yalnız seçilinin açıklaması), 0–100 düzey kaydırıcısı (5'er adım; varsayılan 35 ızgarada kalsın diye) ve "yalnız soru çözerken çalar" notu; "Sesli okuma" (otomatik; yetenek yoksa Türkçe ses yardım kartı) ve "Titreşim"; yalnız iOS'ta sessiz anahtar notu. Ana anahtar kapalıyken alt anahtarlar devre dışıdır (değerleri korunur): başlıkları soluk, anahtarları yarı saydam çizilir, "Efekt sesleri kapalı" notu görünür ve ekran okuyucu nedenini okur. "Sesleri kapat" **açıkken** (A6 tur B) efekt ve arka plan kartlarının başında kısa "Sesler kapalı" notu (iki dalgalı hoparlör simgesiyle) görünür; satırlar devre dışı DEĞİLDİR (kullanıcı sessizdeyken de tercihleri düzenleyebilir), yalnız başlık/değer soluk renkle (`textMuted`; metin saydamlaşmaz, 4.5:1 korunur), anahtar ve kaydırıcı `mutedSettingOpacity` (0,6) ile çizilir; yüksek kontrastta soluklaşma yoktur, durumu not söyler. Aynı soluk kural "Efekt sesleri" kapalıyken "Efekt ses düzeyi" kaydırıcısına ve başlığına, arka plan "Kapalı" iken "Arka plan ses düzeyi" kaydırıcısına uygulanır. Not ve yardım kartı simgeleri `noteGlyphSize` (18) tokenından gelir ve metin ölçeğiyle büyür. Oyun'da "Sesli okuma" açıklaması "Soru ekranındaki düğme bu ayardan bağımsız çalışır." der; Türkçe ses yardım kartı Oyun'da "Bir büyüğünden yardım iste." cümlesiyle biter (çocuk kullanıcı). Enstrümansız mod arayüzde yoktur (karar bekliyor). Profil sekmesinde Görünüm satırının altında özet satırı vardır ("Efekt sesleri açık · Arka plan: Kapalı" / "Sesler kapalı"). Yüksek kontrast satırı Görünüm > Erişilebilirlik'te "şeffaflığı azalt"ın altındadır; ayrı olduğunu söyleyen açıklaması vardır.
- Süre: 10 sn / 20 sn / süresiz; okuma evresi (`karakter × 100 ms`, 3–20 sn, "Hazırım" ile erken geçilir); sesli okuma (A6; ADR 0017). Süresiz mod her yaş bandında ve profilde tur başlamadan önce seçilebilir (süreyi kapatma, WCAG 2.2.1). Ekran okuyucu açıkken yarışma ayarlarında bilgi satırı çıkar; cevap modu sessizce değişmez.

### Yüksek kontrast (A6) — tasarım onayı bekliyor

Yüksek kontrast, "şeffaflığı azalt"tan **ayrı** bir özelliktir: ikisi birbirini açmaz. Etkin değer = platform `MediaQuery.highContrast` VEYA profil tercihi. Kök (`IlimAppearanceRoot`) açıksa aynı paletin yüksek kontrast temasını kurar (`buildIyTheme(..., highContrast: true)`; `IyPalette` dört değerli kalır). Normal görünüm birebir aynıdır; yüksek kontrast yalnızca ek paletlerdir. **Tuvalde karşılığı yoktur; değerler türetilmiştir ve tasarım onayı bekler.** Tokenlar `design/tokens/ilim-yolu.tokens.json` içindeki `highContrast` bölümündedir (eşleşme `tokens_match_test` ile denetlenir).

| Hedef | Eşik |
|---|---|
| Gövde metni | en az 7:1 |
| Büyük metin (≥ 18 pt ya da ≥ 14 pt kalın) | en az 4.5:1 |
| Kenar, ikon, bileşen sınırı | en az 3:1, **2 dp** kalınlık |
| Odak halkası | 3 dp, vurgu rengi |

Kurallar:

- Cam yüzeyler neredeyse opaktır (alfa .96–.97; palet değeri, "şeffaflığı azalt"tan bağımsız); bulanıklık, parlama, altlık ve süs desenleri (Oyun deseni, Modern filigranı, Cam zemin ışıkları) kapalıdır. Parlama ve altlık kapalı demek: `IyShadows.forPalette(..., highContrast: true)` Cam'da `card`, `tintedGlow` ve `orbGlow` gölgelerini boş döndürür; `CamZeminTextScrim` (koyu kapsül) çizilmez (zemin düz ve koyudur). Cam'da seçili çip ışımasız kaldığı için onay işareti (✓) taşır (Oyun ve Modern gibi). Oyun'da süre çubuğunun 2 dp iz çerçevesi beyazdır (`onBackground`; yüzey kenarı `#061A33` koyu lacivert zeminden ≈1.4:1 verirdi). Cihaz ayarıyla kilitli (açık) anahtarlar yüksek kontrastta soluklaşmaz (soluk çizim 2 dp kenarı ve 3:1 oranını bozardı): tam opaklık ve düğmenin üstünde küçük kilit simgesi (`IyGlyph.lock`) çizilir; normal modda %50 solukta kalır.
- Her kutunun, şıkkın, hapın ve süre çubuğunun 2 dp çerçevesi vardır. Doğru/yanlış her zaman renk + ikon + metindir.
- Oyun: koyu lacivert zemin (`#0A3A78`), beyaz yüzey, metin `#061A33`. Cam gece: koyu zemin, beyaz metin ve beyaz 2 dp kenar. Cam gündüz: açık zemin, koyu metin ve `#0B3C5D` kenar. Modern: beyaz zemin, `#08161D` metin, `#3F5864` kenar.
- Bileşen tokenları (`IyComponents`, `IyScoreLook`, `IyShellLook`, `IyResultLook`) paletin yüksek kontrast karşılığını verir; ölçümler `test/tokens/high_contrast_test.dart` içindedir.

## 6. Görsel dil ve dini hassasiyet

- Motifler: 8 köşeli yıldız (hatem), 16 köşeli faset Nur yıldızı ve küçük faset beş köşeli yıldızlar (Cam zemini, seri rozeti, bar yıldızları), lale, kandil, hilal, kubbe, açık kitap, nur (ışık).
- Peygamberler ve sahabe tasvir edilmez; ayet metni süs olarak kullanılmaz; Arapça yalnızca anlamı bilinen kısa ifadelerde (ör. "طريق العلم" = İlim Yolu).
- Avatarlar: 10 karakter (çocuk, genç, yetişkin, dede, nine; başörtülü seçenekler) + 6 amblem. Karakterler ve amblemler projeye özgü çizimlerdir (B6 parça kümesinden kurulur; dış kaynak atfı gerekmez).

### Avatar parça kütüphanesi (B6)

- Kaynak: `design/assets/avatar-parts/` (`parcalar.json` ve SVG'ler, 280 × 280 tuval; ölçüler `GEOMETRI.md`). `tools/svg_kod --mode parts` bunlardan çizicileri ve `ilim_core` kataloğunu üretir; üretilen dosyalar elle değiştirilmez. Parça kimliği yeniden kullanılmaz; kaldırılan parça `retired` olarak kalır.
- **Kişi türü** (`figure.kiz`, `figure.erkek_cocuk`, `figure.kadin`, `figure.erkek`) kullanıcının seçimidir; yaştan ya da addan tahmin edilmez. Başörtüleri yalnız kız çocuk ve kadında, takkeler yalnız erkek çocuk ve erkekte, sakal yalnız erkekte sunulur.
- **Katman sırası** (zIndex): zemin 0, arka başlık 10, arka saç 20, kıyafet arkası 25, gövde 30, kıyafet 40, boyun aksesuarı 45, baş 50, yüz 60, sakal 70, gözlük 75, ön saç 80, başlık 90, baş aksesuarı 95, el aksesuarı 100. Amblem: çerçeve 0, desen 10, motif 20. Başlık `covers` ile saç katmanlarını kapatır (seçilen saç saklanır).
- **Renk**: parçalar renk taşımaz, renk yuvası taşır. Ten (`skin.t1`–`t6`), saç rengi (kaşlar da) ve palet (`pal.*`: kıyafet, başlık, zemin ve amblem) `tokens.json` `shared.avatar` grubundan `IyAvatarColors` ile çözülür.
- Oluşturucunun ölçüleri, palet başına renkleri ve karo kırpmaları `ilim_ui` `tokens/iy_composer.dart` içindedir; onaylı taslak `design/canvas-kaynak/B6-olustur.dc.html`.
- **Uyum:** aynı katman grubundan iki aksesuar ve ikiden çok aksesuar olmaz; kulaklık kasket ve hasır şapkayla, atkı başörtüleriyle birlikte takılmaz. Başörtüsünde boyun görünmez.
- **Kaldırılan parça:** eski avatar aynen çizilir; oluşturucu "Bu parça artık yok, yerine şunu önerelim" notunu gösterir ve yalnız kullanıcı kaydederse değiştirir.
- **Seçici sekmeleri:** dört sekme olduğunda `IySegmented` 2 × 2 eşit ızgaraya dizilir (etiket sığmazsa tek sütun). Yeni profil ekranında (18+) yapay zekâ sekmesi yerine "profili kaydettikten sonra açılır" açıklaması durur.
- **Yapay zekâ sekmesi (yalnız 18+, `ilim_online_features`):** çok satırlı metin alanı (klavye öğrenmesi, otomatik düzeltme ve öneri kapalı), karakter sayacı, örnek düğmeleri, kişi türü ve isteğe bağlı tercih çipleri, kaynak etiketli öneriler ("Yapay zekâ", "Seçimine göre", "Hazır öneri"). Bilgilendirme diyaloğu her görsel kalitede opak yüzeydedir; "Onaylıyorum, aç" ve "Vazgeç" eşit ağırlıktadır. Golden: dört palet × metin ölçeği 1,0 ve 1,6.

## 7. Varlıklar

`design/assets/`: `avatars/*.svg`, `patterns/oyun-desen.svg`, `patterns/modern-yildiz.svg`, `backgrounds/nur-gece.jpg`, `backgrounds/nur-gunduz.jpg` (Cam zemininin statik yedekleri), `motifs/nur-yildizi-16.svg`, `motifs/yildiz-5-faset.svg`. Nur yıldızının yön referansı `design/referans/nur-yildizi-referans.png` (uygulamaya girmez; uygulamada bizim çizdiğimiz vektör kullanılır). Lisanslar: `design/LISANSLAR.md`.

## A5 ekranları (onaylı taslak)

Sonuç, yanlışları incele, sıralama (Puan, En hızlı), geçmiş ve rozetler tuvalde yoktu; `design/canvas-kaynak/A5-*.dc.html` taslakları (Cam gece, Oyun, Modern) kullanıcı onayıyla ölçü ve renk kaynağıdır. **Cam gündüz taslakta yoktur, gündüz tokenlarından türetilmiştir.** Podyum 1–3 girdiyle çalışır (1. ortada ve en yüksek); Modern'de podyum yerine sıra/ad/değer başlıklı liste vardır. Her ekran temanın zeminindedir (`IlimPage`); yoğun yazılı ekranlarda `IyPageVeil` (Cam).
