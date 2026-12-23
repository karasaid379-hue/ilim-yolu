# A2 performans notları

Bu dosya A2 (tasarım sistemi) performans ölçümlerinin yeridir. 60 fps ölçümünü kullanıcı profil modunda, orta segment bir Android cihazda elle yapar.

## CamZemin v3 (Nur Örgüsü): CustomPainter mı, fragment shader mı

**Durum:** `CamZemin` şimdilik yalnızca `CustomPainter` ile çiziliyor (`packages/ilim_ui/lib/src/backgrounds/nur_orgu_painter.dart`). `FragmentProgram` kullanılmıyor.

**Karar:** Shader'a geçip geçmeme ölçüme bağlı. Profil modundaki ölçüm sonucu gelmeden geçiş yapılmaz. İlk ölçüm emülatörde yapıldı (2026-12-14) ve ölçüt aşılmadı (bkz. "Ölçüm 1: emülatör"). Yıldız ve galeri düzeltmelerinden sonra aynı gün yapılan ikinci emülatör ölçümünde ışıklı pencerelerde ölçüt aşıldı (bkz. "Ölçüm 2: emülatör"). İki sonuç da geçicidir; emülatör orta segment gerçek cihazın yerini tutmaz, karar gerçek cihaz ölçümüyle verilir.

**Şimdiki maliyet:**
- `Ticker` yok. Zamanı 34 ms'lik tek bir periyodik `Timer` ilerletir (≈ 29,4 fps). Çizici yalnızca bu vuruşlarda kirlenir. Bu yüzden motor da saniyede en çok 30 kare üretir. Çizim `RepaintBoundary` içinde kalır.
  - Eski durumda `Ticker` her vsync'te kare istiyordu (60/120 Hz). "≤ 30 fps" kuralı yalnızca boyamayı sınırlıyordu; build/layout/composite ve sahne gönderimi her vsync'te yapılıyordu.
  - Süre `Timer.tick` ile hesaplanır, kaçırılan vuruşlar da sayılır. Tek adım en çok iki karedir, böylece uykudan dönüşte sıçrama olmaz. VM zamanlayıcıları milisaniye çözünürlüklüdür; 33 ms'ye aşağı yuvarlamak 30 fps'i aşacağından aralık 34 ms'ye yukarı yuvarlanır.
  - Arka planda (`AppLifecycleState.hidden/paused/detached`) ve `TickerMode` kapalıyken zamanlayıcı iptal edilir. `TickerMode`, `TickerMode.valuesOf` bağımlılığıyla izlenir. "Hareketi azalt" kipi durağan kare çizer, zamanlayıcı kurmaz. "Hareketi azalt" kapatılınca saat durağan karenin anından (15 sn) devam eder; eskiden saatin önceki değerine geri sıçrıyordu.
- Kafes, parlaklık başına bir kez `Picture` olarak kaydedilir. Soluk ve parlak iki resim vardır.
- Zemin degradesi ve vinyet gradyanı görünüm (gece/gündüz) başına bir kez kurulur. Önceden her karede kuruluyorlardı. Gradyanlar 390 × 844 tuval karesinin koordinatlarında kurulur ve tuval dönüşümüyle ölçeklenir. Bu yüzden ekran boyutu önbellek anahtarına girmez.
- Kare başına katmanlar şunlardır:
  - degrade;
  - 3 aurora dairesi;
  - kafes resmi;
  - ışık varsa ışık parıltısı. `saveLayer` yerine gradyan renklerinin alfasıyla çizilir (aşağıya bakın);
  - ışık varsa parlak kafes maskesi: 2 `saveLayer` (parlak kafes ve `dstIn` ışık maskesi). Bu iki katman ışıkların kapladığı dikdörtgenle (kırpma + katman sınırı) sınırlanır, tam ekran açılmaz. Işıksız boşluklarda katman açılmaz;
  - 4 hatem;
  - 9 faset yıldız. Saydamlık her yüzeyin renk alfasına katılır, `saveLayer` açılmaz;
  - 2 Nur yıldızı (32 yüzey);
  - vinyet.
- **`saveLayer` sınırı:** kare başına en çok 2 (`kNurOrguMaxSaveLayers`); önceden 12'ydi (3 ışık + 9 faset yıldız). `cam_zemin_test.dart` ("kare maliyeti") bütün döngüyü (36 sn, 0,1 sn arayla) sayan bir tuvale çizer. Şunları kilitler: sınır, ışıksız anda 0 katman, katmanın sınırlı açılması ve tuval karesini aşmaması.
- **Görsel eşdeğerlik:** katman kaldırmak, üst üste binen çizimlerde grup saydamlığı ile tek tek saydamlık arasında küçük fark yaratır:
  - faset yıldızlarda bu fark ≈ 0,03 dp'lik dikiş çizgisi ve gündüz dış çizgisiyle sınırlıdır;
  - ışık parıltısında yalnızca iki ışığın kesiştiği yerde beyazın alfası g·(1−g)·a·b kadar artar.
  
  Golden karşılaştırması: değişen piksellerin %99'u ±1/255 (yuvarlama). En büyük fark 20/255'tir ve yıldız kenarlarında görülür. 10× büyütmede gözle ayırt edilmez. `cam_zemin` ve `cam_zemin_text_scrim` golden'ları bu yüzden güncellendi.
- **Yıldızların zemine kaynaşması (2026-12-14, kullanıcı kararı):** yüzey renkleri zemin rengine karıştırılır (`starBlend`). Bu renkler görünüm başına bir kez hesaplanıp önbelleğe alınır, karede yeniden hesaplanmaz. Genel saydamlık (`nurStarOpacity`, `facetStarOpacity`) faset yıldızlardaki gibi yüzey renginin alfasına katılır. Yeni `saveLayer` veya `BlendMode` yoktur; kare maliyeti aynıdır (`kNurOrguMaxSaveLayers` = 2 testi yeşil). Yıldızların yavaşlaması yalnızca zaman formülünü değiştirir, maliyete etkisi yoktur.
- Bunlar arka plandayken, `TickerMode` kapalıyken, "hareketi azalt", "şeffaflığı azalt" ve "Pil dostu" modlarında çalışmaz.

**Ölçülecekler:**
- Profil modunda Cam ana ekranında tam ışık döngüsü boyunca (36 sn, `IyNurOrguTokens.cycle`) raster ve UI iş parçacığı kare süreleri.
- Işıklı anlar (halka 0–9,6 sn, süpürme 16–23 sn, ikinci halka + yol ışığı 22–34,5 sn) ile ışıksız boşluk (14,5–16 sn) ayrı ayrı ölçülür.

**Geçiş ölçütü (öneri):**
- Işıklı anlarda raster süresinin 95. yüzdeliği 16 ms'yi geçerse ışık katmanı (halka, leke, şerit ve parlak kafes maskesi) tek bir fragment shader'a taşınır. Kafes resmi ve semboller `CustomPainter`'da kalır.
- 16 ms'yi geçmezse `CustomPainter` kalır.

## Sürekli animasyonlar: başlat düğmesi ve Nur maskotu

- `IyStartButton`: önceden `AnimatedBuilder` her karede bütün düğmeyi kuruyordu (degrade, gölge, metin). Şimdi durağan gövde basış durumunda bir kez kurulur ve `AnimatedBuilder`'a `child` olarak verilir. Her karede yalnızca `Transform` kurulur; Cam'da buna iki halkanın `Opacity`/`Transform`'u eklenir. Durağan gövde ve bütün düğme ayrı `RepaintBoundary` içindedir.
- `IyNurMascot`: kutu ve lamba bir kez kurulur. Alev çizicisi `repaint: controller` ile kendini yeniden boyar, yeniden kurulmaz. Sallanma yalnızca `Transform.translate`'tir. SVG yolları bir kez ayrıştırılır. Maskot, kutu ve çizici ayrı `RepaintBoundary` içindedir.
- Testler, döngü karelerinde durağan alt ağacın widget örneğinin değişmediğini (yeniden kurulmadığını) ve dönüşümün yine de canlandığını doğrular (`iy_start_button_test.dart`, `iy_nur_mascot_test.dart`).

## Cihazda ölçülecekler (bu değişikliklerden sonra)

Profil modunda, orta segment bir Android cihazda DevTools ile:

- [ ] **30 fps sınırı:** Cam ana ekranında, başka animasyon yokken (başlat düğmesi "hareketi azalt" ile durdurulmuş ya da ekranda değil) DevTools Performance'taki kare sayısı saniyede ≈ 30 olmalı; 60/120 Hz ekranda 60/120 olmamalı. Kare zaman çizelgesinde kareler arası ≈ 34 ms boşluk görülmeli.
- [ ] **Raster süresi:** Işıklı anlarda (halka 0–9,6 sn, süpürme 16–23 sn, ikinci halka + yol ışığı 22–34,5 sn) ve ışıksız boşlukta (14,5–16 sn) raster ortalama ve p95 değerleri. Önceki ölçüm varsa önce/sonra karşılaştırması yapılmalı.
- [ ] **saveLayer:** profil modunun zaman çizelgesinde (DevTools > Performance, raster iş parçacığı) kare başına ekran dışı katman (offscreen pass / `saveLayer`) sayısı ışıklı anda en çok 2, ışıksızken 0 olmalı. Testte bu sayım `cam_zemin_test.dart` ile kilitli; cihazda motorun ek katman açıp açmadığı (ör. `BackdropFilter` ile etkileşim) burada görülür. İsteğe bağlı: `MaterialApp(checkerboardOffscreenLayers: true)` ile (yalnızca geçici, depoya girmez) katmanların yalnızca ışık bölgesini kapladığı gözle doğrulanır.
- [ ] **Başlat düğmesi + maskot:** "Track widget builds" açıkken döngü karelerinde yalnızca `AnimatedBuilder`/`Transform` kurulmalı; `Text` ve `DecoratedBox` görülmemeli. "Repaint Rainbow" açıkken yalnızca düğme ve maskot bölgesi yanıp sönmeli, sayfanın geri kalanı yanıp sönmemeli.
- [ ] **Pil:** Cam ana ekranında 10 dk boşta bekleme; önce/sonra pil yüzdesi ve CPU kullanımı (Android Studio Profiler).

## Ölçüm şablonu: galeri sayfası (profil modu)

Kesin ölçümü kullanıcı orta segment bir Android cihazda yapar. Aşağıdaki ilk ölçüm emülatördedir ve **geçicidir**.

### Galeriyi açma

`/galeri` rotası debug yapıda her zaman, profil yapısında yalnızca `--dart-define=ILIM_GALERI=true` ile kayıtlıdır. Bu tanım verilince uygulama doğrudan galeride açılır. Yayın (release) yapısında rota hiç yoktur: koşul derleme zamanında sabit `false` olur ve galeri ağaç sallamayla atılır (bkz. `apps/ilim_yolu/lib/app_router.dart`). Uygulamanın `lib/main.dart` dosyası olmadığından `-t` verilir.

```bash
cd apps/ilim_yolu
# Profil (ölçüm):
flutter run --profile -t lib/main_offline.dart --dart-define=ILIM_GALERI=true
# Debug (doğrudan galeride açılır; tanımsızken galeri /galeri adresindedir):
flutter run -t lib/main_offline.dart --dart-define=ILIM_GALERI=true
```

Elle ölçüm için DevTools > Performance sekmesinde "Track widget builds" kapalı, her senaryoda 30 sn kayıt alın.

**Yayın yapısı denetimi (2026-12-14):** `flutter build apk --release -t lib/main_offline.dart --target-platform android-x64` çıktısındaki `lib/x86_64/libapp.so` içinde `GalleryScreen`, `_GalleryScreenState`, `gallery_screen.dart` ve `/galeri` dizgileri **0** kez geçiyor. Denetimin işe yaradığını gösteren kontrol: aynı dosyada `PlaceholderHomeScreen` 1 kez geçiyor, yani sınıf adları anlık görüntüde duruyor. Karşılaştırma için profil yapısında, tanımla: `GalleryScreen` 3, `/galeri` 1 kez geçiyor (`libapp.so` 10,2 MB). Tanımsız profil yapısında 0 kez geçiyor (8,1 MB). Galeri metinleri ARB'de olduğundan (`ilim_l10n`) çeviri sınıfında her yapıda bulunur. Galeriye özgü kodsa yayın yapısında yoktur.

### Otomatik ölçüm (flutter drive)

İki ölçüm vardır. İkisi de `tool/kapi.sh` dışındadır ve elle çalıştırılır. Çıktılar `apps/ilim_yolu/build/perf/` altına yazılır: `ozet.json`, `ozet_zemin_uygulama.json`, `<kayıt>.timeline_summary.json` ve `<kayıt>.timeline.json` (Perfetto veya DevTools ile açılabilir).

1. `integration_test/gallery_perf_test.dart` + `test_driver/perf_driver.dart` (`IntegrationTestWidgetsFlutterBinding.traceAction` ve `FrameTiming`):
   - (a) Cam gece paletinde yalnızca `CamZemin` 30 sn çalışır; halka (0–9,6 sn), ışıksız (14,5–16 sn) ve süpürme (16–23 sn) pencereleri ayrı ayrı kaydedilir.
   - (b) Galeride her palet için 6 kez aşağı kaydırılır.
2. `test_driver/zemin_app.dart` + `test_driver/zemin_app_test.dart` (klasik `flutter_driver`): `CamZemin` normal `WidgetsFlutterBinding` ile tam döngü boyunca (36 sn, `IyNurOrguTokens.cycle`) çalışır. Halka (0–9,6 sn), ışıksız (14,5–16 sn), süpürme (16–23 sn) ve ikinci halka + yol ışığı (22–34,5 sn) pencereleri ayrı ayrı kaydedilir. Ölçüm 1 bu düzenekte 30 sn sürüyordu; 22–34,5 sn penceresi Ölçüm 2'de eklendi. Gerekçe: entegrasyon testi bağlaması (`LiveTestWidgetsFlutterBinding`, `fullyLive`) her kareden sonra kendisi yeni kare ister (`flutter_test` `binding.dart`, `_handleDrawFrame` → `platformDispatcher.scheduleFrame()`). Bu yüzden 1. ölçümde kare hızı ekran yenileme hızına çıkar. 30 fps sınırı ve uygulamadaki gerçek raster yükü yalnızca 2. ölçümde görülür.

```bash
cd apps/ilim_yolu
flutter devices   # cihaz kimliği
flutter drive --profile --no-dds --endless-trace-buffer --dart-define=ILIM_GALERI=true \
  -d <cihaz-kimliği> --driver=test_driver/perf_driver.dart \
  --target=integration_test/gallery_perf_test.dart
flutter drive --profile --endless-trace-buffer -d <cihaz-kimliği> \
  --target=test_driver/zemin_app.dart
```

- `--no-dds` gerekir. Yoksa `traceAction` VM hizmetine bağlanamaz: "Failed to connect to VM Service ... This may happen if DDS is enabled".
- `--endless-trace-buffer` gerekir. Yoksa halka arabellek kaydın yalnızca son ≈ 1,5–4 sn'sini tutar.
- Kayıt yalnızca `Dart` ve `Embedder` akışlarını alır.

### Ölçüm 1: emülatör, 2026-12-14 (GEÇİCİ)

> Emülatör orta segment gerçek cihazın yerini tutmaz. GPU, ana bilgisayarın GPU'su üzerinden öykünülür (Impeller, OpenGL ES). Bu sonuçlar **geçicidir**; karar gerçek cihazda tekrarlanan ölçümle kesinleşir.

| Alan | Değer |
|---|---|
| Model | sdk gphone64 x86 64 (Android emülatörü, `emulator-5554`) |
| Android sürümü | Android 17 (API 37) |
| Yonga / RAM | x86_64, 6 çekirdek / 3,8 GB; GPU öykünmesi (`ro.hardware.egl=emulation`), Impeller OpenGL ES |
| Ekran yenileme hızı | 60 Hz (entegrasyon testinde ölçülen ≈ 60 fps) |
| Flutter sürümü | 3.50.3 (stable), Dart 3.14.3 |
| Mod | Profil (`flutter drive --profile`), `ILIM_GALERI=true`, görsel kalite Dengeli |
| Tarih | 2026-12-14 |
| Ölçümü yapan | Yapay zekâ aracı (otomatik) |

Süreler ms cinsindendir. Kaçan kare, 16,67 ms'yi aşan karedir (build / raster). `timeline_summary.json` dosyalarındaki `missed_*` sayıları 16 ms eşiğiyle, bu belgedekiler 16,67 ms ile hesaplanır; bu yüzden ikisi farklı çıkabilir. fps, kayıttaki ilk ve son kare arasındaki süreye göre hesaplanır.

#### A. CamZemin, gerçek bağlama (`zemin_app`, 30 sn): kare hızı ve gerçek raster yükü

| Senaryo | Kare | fps | Build ort. | Build p90 | Build p99 | Raster ort. | Raster p90 | Raster p95 | Raster p99 | Raster en kötü | Kaçan kare (b/r) |
|---|---|---|---|---|---|---|---|---|---|---|---|
| Tümü (0–30 sn) | 884 | 29,44 | 0,88 | 1,11 | 3,35 | 6,56 | 10,04 | 12,41 | 19,77 | 44,66 | 0 / 19 |
| Işıklı: halka (0–9,6 sn) | 284 | 29,48 | 1,02 | 1,40 | 3,59 | 7,40 | 10,91 | 13,66 | 19,20 | 24,42 | 0 / 6 |
| Işıksız (14,5–16 sn) | 44 | 29,32 | 0,69 | 0,83 | 1,22 | 2,66 | 4,14 | 4,57 | 9,19 | 9,19 | 0 / 0 |
| Işıklı: süpürme (16–23 sn) | 206 | 29,42 | 0,86 | 0,98 | 2,26 | 6,50 | 10,29 | 14,66 | 39,19 | 44,66 | 0 / 7 |

Kayıt, ilk kare çizildikten sonra başlar. Pencereler zeminin saatine göre en çok birkaç yüz ms kayabilir.

#### B. CamZemin, entegrasyon testi (`FrameTiming`, 30 sn; bağlama her vsync'te kare ister)

Pencereler, testteki `Stopwatch` saatine göre açılır; bu saat ilk `pumpWidget` çağrısında başlar, zeminin saati ise ilk karede. Bu yüzden pencereler zeminin saatine göre birkaç yüz ms kayabilir.

| Senaryo | Kare | fps | Build ort. | Build p90 | Build p99 | Raster ort. | Raster p90 | Raster p95 | Raster p99 | Raster en kötü | Kaçan kare (b/r) |
|---|---|---|---|---|---|---|---|---|---|---|---|
| Tümü (0–30 sn) | 1692 | 56,37 | 0,84 | 1,00 | 10,15 | 12,52 | 17,07 | 17,90 | 22,84 | 54,93 | 2 / 293 |
| Işıklı: halka (0–9,6 sn) | 572 | 59,58 | 0,80 | 1,10 | 4,11 | 15,92 | 17,29 | 18,04 | 19,89 | 34,70 | 0 / 135 |
| Işıksız (14,5–16 sn) | 89 | 59,33 | 0,87 | 0,88 | 9,37 | 15,90 | 17,47 | 18,16 | 19,70 | 35,29 | 0 / 24 |
| Işıklı: süpürme (16–23 sn) | 406 | 57,86 | 0,59 | 0,80 | 1,22 | 8,34 | 16,91 | 17,61 | 23,54 | 27,51 | 0 / 49 |

Zaman çizelgesi (`TimelineSummary`) aynı pencerelerde yakın değerler verir; örneğin halka için raster ortalaması 16,03, p90 17,45, p99 19,99 ms.

Işıksız boşlukta da raster ≈ 16 ms çıkıyor; bu sırada `saveLayer` yok ve A'daki ortalama 2,66 ms. Bu yüzden B'deki raster değerleri zeminin çizim maliyetini değil, her vsync'te kare üretilen emülatördeki arabellek ve vsync beklemesini yansıtıyor olmalı. Bu bir varsayımdır, gerçek cihazda bakılmalıdır. Shader kararı için A kullanılır.

#### C. Galeri, aşağı kaydırma (her palet için 6 kaydırma, ≈ 7,4 sn, zaman çizelgesi)

| Palet | Kare | fps | Build ort. | Build p90 | Build p99 | Raster ort. | Raster p90 | Raster p95 | Raster p99 | Raster en kötü | Kaçan kare (b/r) |
|---|---|---|---|---|---|---|---|---|---|---|---|
| Oyun | 407 | 54,25 | 10,36 | 14,92 | 26,22 | 13,41 | 19,89 | 26,97 | 46,64 | 70,29 | 29 / 50 |
| Cam gece | 398 | 53,24 | 8,75 | 10,70 | 22,35 | 15,05 | 22,35 | 33,37 | 48,89 | 75,78 | 11 / 71 |
| Cam gündüz | 398 | 53,41 | 8,93 | 11,28 | 21,85 | 14,89 | 22,90 | 32,17 | 51,11 | 72,26 | 12 / 70 |
| Modern | 412 | 55,54 | 7,80 | 9,95 | 23,57 | 13,90 | 16,27 | 21,96 | 38,67 | 65,73 | 19 / 37 |

`FrameTiming` ile ölçülen değerler benzer. Bu ölçüm kaydırmadan sonraki 2 sn'lik beklemeyi de içerdiğinden fps 44–48 çıkıyor. Ayrıntı `build/perf/ozet.json` dosyasındadır.

**CamZemin 30 fps sınırı:** Görüldü. Gerçek bağlamada saniyede 29,44 kare ölçüldü; 34 ms aralıkla beklenen değer 29,4'tür. Bu oran üç pencerede de aynı (29,3–29,5). UI iş parçacığı kare başına ≈ 1 ms harcıyor.

#### Shader kararı için geçici yorum (Ölçüm 1; yerini Ölçüm 2'deki yorum aldı)

- Ölçüt: ışıklı anlarda raster p95 16 ms'yi geçerse ışık katmanı fragment shader'a taşınır.
- Emülatörde ölçüt aşılmadı. Halkada p90 10,91, p95 13,66 ms; süpürmede p90 10,29, p95 14,66 ms. Bu yüzden şimdilik `CustomPainter` kalıyor.
- Pay dar: p95 16 ms'ye yakın. Süpürmede p99 39 ms ve en kötü kare 44,7 ms. Işıklı anlarda raster ortalaması ışıksız boşluğun ≈ 2,5–3 katı (7,40 ve 6,50 ms, ışıksızda 2,66 ms); ek maliyet ışık katmanından geliyor.
- Emülatör GPU'su ana bilgisayarın GPU'sudur ve orta segment bir telefonu temsil etmez. Bu sonuç **kesin karar sayılmaz**; ölçüm gerçek cihazda yukarıdaki komutlarla tekrarlanmalıdır.
- Ayrıca galerinin kaydırılmasında Cam paletlerinde raster p90 22–23 ms. Bu, zeminle birlikte cam bileşenlerin toplam yüküdür ve shader ölçütünün dışındadır. Gerçek cihazda ayrıca izlenmeli.

### Ölçüm 2: emülatör, 2026-12-14, yıldız/galeri düzeltmeleri sonrası (GEÇİCİ)

> Emülatör orta segment gerçek cihazın yerini tutmaz. GPU, ana bilgisayarın GPU'su üzerinden öykünülür ve ana bilgisayarın yükü sonuçları kaydırır. Bu sonuçlar **geçicidir**. A2 kabul ölçütü 9 ("orta segment bir Android cihazda galeri sayfası profil modunda 60 fps'e yakın") yalnızca gerçek cihaz ölçümüyle kapanır (bkz. "Gerçek cihazda ölçüm komutları").

Ölçüm 1'den sonra yıldızlar zemine kaynaştırıldı ve yavaşlatıldı (`starBlend`, yukarıda), galeride de düzeltmeler yapıldı. Bu ölçüm o değişikliklerden sonra, Ölçüm 1 ile aynı komutlarla alındı. Tek fark: `zemin_app` artık tam döngüyü (36 sn) kaydediyor ve 22–34,5 sn penceresi eklendi.

| Alan | Değer |
|---|---|
| Model | sdk gphone64 x86 64 (Android emülatörü, `emulator-5554`) |
| Android sürümü | Android 17 (API 37) |
| Yonga / RAM | x86_64, 6 çekirdek / 3,8 GB; GPU öykünmesi (`ro.hardware.egl=emulation`), Impeller OpenGL ES |
| Ekran yenileme hızı | 60 Hz (`dumpsys display`: `renderFrameRate 60.000004`) |
| Flutter sürümü | 3.50.3 (stable), Dart 3.14.3 |
| Mod | Profil (`flutter drive --profile`), `ILIM_GALERI=true`, görsel kalite Dengeli |
| Tarih | 2026-12-14 |
| Ölçümü yapan | Yapay zekâ aracı (otomatik) |

Süreler ms cinsindendir. Kaçan kare ve fps, Ölçüm 1'deki gibi hesaplanır (16,67 ms eşiği; `timeline_summary.json` içindeki `missed_*` sayıları 16 ms eşiğiyle hesaplanır).

#### A. CamZemin, gerçek bağlama (`zemin_app`, 36 sn): kare hızı ve gerçek raster yükü

Gürültüyü görmek için ölçüm arka arkaya iki kez alındı. `build/perf/ozet_zemin_uygulama.json` 2. koşuyu içerir; 1. koşunun dosyası bu koşuda üzerine yazıldı (sayılar aynı dosyanın önceki hâlinden birebir aktarıldı).

| Senaryo | Koşu | Kare | fps | Build ort. | Build p90 | Build p99 | Raster ort. | Raster p90 | Raster p95 | Raster p99 | Raster en kötü | Kaçan kare (b/r) |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| Tümü (0–36 sn) | 1 | 1055 | 29,35 | 1,99 | 3,38 | 16,67 | 11,20 | 20,62 | 24,55 | 34,79 | 72,90 | 12 / 223 |
| Tümü (0–36 sn) | 2 | 1056 | 29,36 | 1,52 | 2,46 | 5,26 | 10,00 | 16,68 | 20,07 | 28,72 | 114,96 | 1 / 106 |
| Işıklı: halka (0–9,6 sn) | 1 | 281 | 29,19 | 3,66 | 7,81 | 20,42 | 16,02 | 26,20 | 31,51 | 39,62 | 72,90 | 12 / 134 |
| Işıklı: halka (0–9,6 sn) | 2 | 281 | 29,22 | 1,72 | 2,63 | 8,10 | 12,39 | 20,07 | 23,97 | 38,54 | 114,96 | 1 / 50 |
| Işıksız (14,5–16 sn) | 1 | 44 | 29,67 | 1,80 | 2,89 | 3,66 | 3,96 | 5,38 | 7,62 | 8,93 | 8,93 | 0 / 0 |
| Işıksız (14,5–16 sn) | 2 | 44 | 29,29 | 1,30 | 2,05 | 4,53 | 4,51 | 8,46 | 10,22 | 10,50 | 10,50 | 0 / 0 |
| Işıklı: süpürme (16–23 sn) | 1 | 206 | 29,35 | 1,59 | 2,40 | 5,63 | 10,90 | 19,02 | 23,78 | 39,35 | 41,39 | 0 / 35 |
| Işıklı: süpürme (16–23 sn) | 2 | 206 | 29,43 | 1,57 | 2,66 | 5,18 | 9,89 | 16,41 | 23,06 | 39,10 | 40,74 | 0 / 19 |
| Işıklı: ikinci halka + yol ışığı (22–34,5 sn) | 1 | 367 | 29,43 | 1,28 | 1,64 | 5,30 | 9,27 | 14,85 | 17,65 | 21,26 | 27,69 | 0 / 27 |
| Işıklı: ikinci halka + yol ışığı (22–34,5 sn) | 2 | 368 | 29,44 | 1,49 | 2,65 | 4,73 | 9,74 | 15,57 | 17,84 | 23,87 | 26,10 | 0 / 32 |

Kayıt, ilk kare çizildikten sonra başlar. Pencereler zeminin saatine göre en çok birkaç yüz ms kayabilir.

#### B. CamZemin, entegrasyon testi (`FrameTiming`, 30 sn; bağlama her vsync'te kare ister)

Pencereler zeminin saatine göre birkaç yüz ms kayabilir (bkz. Ölçüm 1, B).

| Senaryo | Kare | fps | Build ort. | Build p90 | Build p99 | Raster ort. | Raster p90 | Raster p95 | Raster p99 | Raster en kötü | Kaçan kare (b/r) |
|---|---|---|---|---|---|---|---|---|---|---|---|
| Tümü (0–30 sn) | 1576 | 52,50 | 1,25 | 2,00 | 4,60 | 16,93 | 21,80 | 23,53 | 28,43 | 219,47 | 1 / 646 |
| Işıklı: halka (0–9,6 sn) | 518 | 54,04 | 1,37 | 2,09 | 5,26 | 17,03 | 22,25 | 24,84 | 30,79 | 61,03 | 0 / 223 |
| Işıksız (14,5–16 sn) | 77 | 51,24 | 1,08 | 1,58 | 2,57 | 17,64 | 18,35 | 20,16 | 34,45 | 200,85 | 0 / 21 |
| Işıklı: süpürme (16–23 sn) | 383 | 54,57 | 1,22 | 1,85 | 3,39 | 16,60 | 21,70 | 23,24 | 26,73 | 34,42 | 1 / 148 |

Zaman çizelgesi (`TimelineSummary`) aynı pencerelerde yakın değerler verir; örneğin halka için raster ortalaması 17,46, p90 22,57, p99 31,01 ms.

#### C. Galeri, aşağı kaydırma (her palet için 6 kaydırma, ≈ 7,4 sn, zaman çizelgesi)

| Palet | Kare | fps | Build ort. | Build p90 | Build p99 | Raster ort. | Raster p90 | Raster p95 | Raster p99 | Raster en kötü | Kaçan kare (b/r) |
|---|---|---|---|---|---|---|---|---|---|---|---|
| Oyun | 239 | 30,08 | 25,23 | 38,99 | 63,17 | 24,04 | 37,76 | 55,87 | 90,44 | 144,87 | 207 / 164 |
| Cam gece | 313 | 40,75 | 16,27 | 23,96 | 42,03 | 20,39 | 32,79 | 39,63 | 68,81 | 111,35 | 104 / 161 |
| Cam gündüz | 309 | 40,77 | 16,32 | 23,07 | 39,18 | 19,74 | 31,58 | 44,03 | 66,12 | 164,29 | 100 / 155 |
| Modern | 375 | 48,30 | 13,84 | 19,67 | 33,85 | 15,83 | 24,63 | 29,92 | 58,01 | 91,53 | 78 / 107 |

`FrameTiming` ile ölçülen fps, 2 sn'lik bekleme dahil, 27,12 (Oyun), 39,78 (Cam gece), 40,00 (Cam gündüz) ve 44,01'dir (Modern). Ayrıntı `build/perf/ozet.json` dosyasındadır.

**CamZemin 30 fps sınırı:** Yine görüldü. Gerçek bağlamada tam döngüde saniyede 29,35 ve 29,36 kare ölçüldü; bütün pencerelerde 29,19–29,67.

#### Ölçüm 1 ile karşılaştırma

Fark = Ölçüm 2 − Ölçüm 1 (ms; parantez içinde oran). A'nın "Tümü" satırında Ölçüm 1 0–30 sn, Ölçüm 2 0–36 sn'yi kapsar; bu satır tam olarak karşılaştırılamaz. 22–34,5 sn penceresi Ölçüm 1'de yoktu.

| Senaryo | fps Ö1 | fps Ö2 | Raster ort. Ö1 | Raster ort. Ö2 | Raster ort. farkı | Raster p95 Ö1 | Raster p95 Ö2 | Raster p95 farkı |
|---|---|---|---|---|---|---|---|---|
| A tümü (koşu 1) | 29,44 | 29,35 | 6,56 | 11,20 | +4,64 (+%71) | 12,41 | 24,55 | +12,14 (+%98) |
| A tümü (koşu 2) | 29,44 | 29,36 | 6,56 | 10,00 | +3,44 (+%52) | 12,41 | 20,07 | +7,66 (+%62) |
| A halka (koşu 1) | 29,48 | 29,19 | 7,40 | 16,02 | +8,62 (+%116) | 13,66 | 31,51 | +17,85 (+%131) |
| A halka (koşu 2) | 29,48 | 29,22 | 7,40 | 12,39 | +4,99 (+%67) | 13,66 | 23,97 | +10,31 (+%75) |
| A ışıksız (koşu 1) | 29,32 | 29,67 | 2,66 | 3,96 | +1,30 (+%49) | 4,57 | 7,62 | +3,05 (+%67) |
| A ışıksız (koşu 2) | 29,32 | 29,29 | 2,66 | 4,51 | +1,85 (+%70) | 4,57 | 10,22 | +5,65 (+%124) |
| A süpürme (koşu 1) | 29,42 | 29,35 | 6,50 | 10,90 | +4,40 (+%68) | 14,66 | 23,78 | +9,12 (+%62) |
| A süpürme (koşu 2) | 29,42 | 29,43 | 6,50 | 9,89 | +3,39 (+%52) | 14,66 | 23,06 | +8,40 (+%57) |
| B tümü | 56,37 | 52,50 | 12,52 | 16,93 | +4,41 (+%35) | 17,90 | 23,53 | +5,63 (+%31) |
| B halka | 59,58 | 54,04 | 15,92 | 17,03 | +1,11 (+%7) | 18,04 | 24,84 | +6,80 (+%38) |
| B ışıksız | 59,33 | 51,24 | 15,90 | 17,64 | +1,74 (+%11) | 18,16 | 20,16 | +2,00 (+%11) |
| B süpürme | 57,86 | 54,57 | 8,34 | 16,60 | +8,26 (+%99) | 17,61 | 23,24 | +5,63 (+%32) |
| C Oyun | 54,25 | 30,08 | 13,41 | 24,04 | +10,63 (+%79) | 26,97 | 55,87 | +28,90 (+%107) |
| C Cam gece | 53,24 | 40,75 | 15,05 | 20,39 | +5,34 (+%35) | 33,37 | 39,63 | +6,26 (+%19) |
| C Cam gündüz | 53,41 | 40,77 | 14,89 | 19,74 | +4,85 (+%33) | 32,17 | 44,03 | +11,86 (+%37) |
| C Modern | 55,54 | 48,30 | 13,90 | 15,83 | +1,93 (+%14) | 21,96 | 29,92 | +7,96 (+%36) |

Bütün senaryolar yavaşladı, `CamZemin` içermeyenler de. UI iş parçacığı (build) da yavaşladı: galeri kaydırmada build ortalaması Oyun'da 10,36'dan 25,23 ms'ye, Modern'de 7,80'den 13,84 ms'ye çıktı; A'nın ışıksız penceresinde 0,69'dan 1,80 / 1,30 ms'ye. Aynı ölçümün iki koşusu arasında da fark büyük (halka p95 31,51 ve 23,97 ms). Bu yüzden farkın ne kadarının yıldız/galeri değişikliklerinden, ne kadarının emülatör ve ana bilgisayar yükünden geldiği bu ölçümle ayrılamaz.

#### Shader kararı için geçici yorum (Ölçüm 2, güncel)

- Ölçüt: ışıklı anlarda raster p95 16 ms'yi geçerse ışık katmanı fragment shader'a taşınır.
- Emülatörde ölçüt bu kez **aşıldı**, iki koşuda da ve bütün ışıklı pencerelerde: halka p95 31,51 / 23,97 ms, süpürme 23,78 / 23,06 ms, ikinci halka + yol ışığı 17,65 / 17,84 ms. Işıksız boşlukta p95 7,62 / 10,22 ms; ölçütün altında.
- Işıklı anlarda raster ortalaması ışıksız boşluğun ≈ 2–4 katı (halka 16,02 / 12,39 ms, ışıksızda 3,96 / 4,51 ms). Ek maliyet yine ışık katmanından geliyor. Yıldız değişiklikleri `saveLayer` sayısını değiştirmedi (`kNurOrguMaxSaveLayers` = 2 testi yeşil).
- Bununla birlikte karar **emülatöre göre verilmez**. Aynı dönemde `CamZemin` içermeyen Oyun ve Modern galerileri de belirgin yavaşladı ve iki koşu arasında ışıklı pencerelerde ≈ %30'a varan fark var; emülatör ve ana bilgisayar yükü sonucu belirgin biçimde etkiliyor. `CustomPainter` gerçek cihaz ölçümüne kadar kalıyor.
- Gerçek cihazda da ışıklı pencerelerde p95 16 ms'yi geçerse ışık katmanı (halka, leke, şerit ve parlak kafes maskesi) shader'a taşınır (yukarıdaki "Geçiş ölçütü").
- Galeri kaydırmada Cam paletlerinde raster p95 39,63 ve 44,03 ms, Oyun'da 55,87 ms. Bu, zeminle birlikte bileşenlerin toplam yüküdür ve shader ölçütünün dışındadır; kabul ölçütü 9 gerçek cihazda bununla birlikte değerlendirilmeli.

### Gerçek cihazda ölçüm komutları

A2 kabul ölçütü 9 bu ölçümle kapanır. Telefonda geliştirici seçenekleri ve USB hata ayıklama açık olmalı, telefon şarjda ve ekran parlaklığı sabit olmalı. Ana bilgisayarda başka ağır iş çalışmamalı.

```bash
cd apps/ilim_yolu
adb devices                                   # cihaz kimliği (ör. R5CT1234ABC)
adb -s <cihaz-kimliği> shell dumpsys display | grep -m1 renderFrameRate   # ekran yenileme hızı
# 1) Entegrasyon testi: CamZemin pencereleri (B) + galeri kaydırma (C)
flutter drive --profile --no-dds --endless-trace-buffer --dart-define=ILIM_GALERI=true \
  -d <cihaz-kimliği> --driver=test_driver/perf_driver.dart \
  --target=integration_test/gallery_perf_test.dart
# 2) Gerçek bağlama: CamZemin tam döngü, 36 sn (A); gürültü için iki kez çalıştırın,
#    ikinci çalıştırma build/perf/ozet_zemin_uygulama.json dosyasının üzerine yazar.
flutter drive --profile --endless-trace-buffer -d <cihaz-kimliği> \
  --target=test_driver/zemin_app.dart
```

Sonuçlar `build/perf/ozet.json` ve `build/perf/ozet_zemin_uygulama.json` dosyalarındadır; aşağıdaki şablona ve yukarıdaki tablolara aynı biçimde aktarılır. DevTools ile elle yapılacak denetimler "Cihazda ölçülecekler" listesindedir.

### Gerçek cihaz şablonu

#### Cihaz

| Alan | Değer |
|---|---|
| Model | |
| Android sürümü | |
| Yonga / RAM | |
| Ekran yenileme hızı | |
| Flutter sürümü | |
| Tarih | |
| Ölçümü yapan | |

#### Kare süreleri

Her satır için: UI = UI iş parçacığı, Raster = raster iş parçacığı (ms). Hedef: 60 fps (kare başına ≤ 16,6 ms), 95. yüzdelik ≤ 16 ms.

| Senaryo | Kalite | UI ort. | UI p95 | Raster ort. | Raster p95 | En kötü kare | Atlanan kare (>16,6 ms) % | Not |
|---|---|---|---|---|---|---|---|---|
| Cam gece, galeri en üstte (zemin hareketli) | Yüksek | | | | | | | |
| Cam gece, galeri en üstte | Dengeli | | | | | | | |
| Cam gece, galeri en üstte | Pil dostu | | | | | | | |
| Cam gece, ışıklı an (zaman 0–9,6 sn) | Dengeli | | | | | | | |
| Cam gece, ışıksız boşluk (14,5–16 sn) | Dengeli | | | | | | | |
| Cam gece, süpürme (16–23 sn) | Dengeli | | | | | | | |
| Cam gündüz | Dengeli | | | | | | | |
| Oyun | Dengeli | | | | | | | |
| Modern | Dengeli | | | | | | | |
| Cam gece, puan barı taşma + seri rozeti x6 | Dengeli | | | | | | | |
| Galeriyi kaydırma (en uzun bölüm) | Dengeli | | | | | | | |
| Hareketi azalt açık | Dengeli | | | | | | | |
| Metin ölçeği 2.0 | Dengeli | | | | | | | |

#### Kalite modu karşılaştırması

| Soru | Cevap |
|---|---|
| Yüksek kalitede (gerçek bulanıklık) Dengeliye göre raster p95 farkı | |
| Pil dostu kalitede zemin statik resim mi (jpg) | |
| Aynı anda gerçek `BackdropFilter` sayısı ≤ 2 (DevTools katman denetimi) | |
| Hareketi azalt açıkken sürekli yeniden çizim var mı (DevTools "Repaint Rainbow") | |

#### Sonuç ve karar

- [ ] Hedef (60 fps'e yakın, p95 ≤ 16 ms) sağlandı.
- [ ] Sağlanmadı: ışık katmanı fragment shader'a taşınacak (yukarıdaki "Geçiş ölçütü").
- Notlar:
