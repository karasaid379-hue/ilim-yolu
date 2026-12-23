# A7 performans raporu (cihazsız bölüm)

Tarih: 2026-12-22. Kapsam: A7 aşaması, Parça 7 ve Parça 3 madde 6'nın telefon gerektirmeyen kısmı.

**Bu dosyadaki hiçbir sayı telefon sonucu değildir.** Süreler geliştirme bilgisayarında, boyama ve katman sayıları `flutter test` içinde ölçüldü. Telefondaki akıcılık ve açılış süresi B7'ye kadar bilinmiyor.

## Özet

- Tur ekranında kare başına boyanan nesne sayısı cevap anında 103–120'den 7–27'ye indi.
- Uzun ekranlar kaydırılırken bütün sayfa yeniden boyanmıyor (121–620 → 1).
- Açılışta büyük kayıt dosyasının tam denetimi ilk kareden sonraya alındı (110 MB dosyada tek başına yaklaşık 7 sn sürüyordu).
- Sıralama, en hızlı turlar, yanlışlar ve konu başarısı sorguları yeniden yazıldı; şema değişmedi.
- 5 × 5.000 turda p95 < 100 ms sınırı **son kodla ve boş makinede** bütün sorgularda tutuyor (en yavaşı konu + zorluk, 67,8 ms). Yük altındaki önceki üç koşuda iki satır sınırı aşmıştı (en çok 133,8 ms). Telefon süresi bilinmiyor (B7).

## Ölçüm koşulları

| Koşul | Değer |
|---|---|
| Bilgisayar | Windows 11, 16 GB RAM; aynı anda emülatör ve başka işler açıktı |
| Yük (son üç sorgu koşusu) | 2,9 GB boş bellek, işlemci %25–29 |
| Yük (önceki sorgu ölçümü) | işlemci yaklaşık %77; tek koşu, 7 yineleme |
| Sürümler | Flutter 3.50.3, drift 2.36, SQLite 3.54.1 |
| Kod | `508999e` üzerinde commit edilmemiş A7 değişiklikleri |
| Veri | 5 profil × 5.000 tur, 337.540 cevap, 110,2 MB dosya (yapay, dini içerik yok) |

Sorgu tablosundaki önce/sonra farkının bir bölümü yük farkından gelir. Boyama, yeniden kurma, sorgu sayısı ve plan ölçüleri yükten etkilenmez.

## Bulgular ve düzeltmeler

| Bulgu | Kanıt | Düzeltme | Önce → sonra |
|---|---|---|---|
| Açılış, kayıt dosyasının tam denetimini bekliyordu | `quick_check` 110 MB'ta 6.974 / 7.539 ms (p50 / p95) | 8 MB üstünde açılışta kısmi denetim; tam denetim ilk kareden sonra, ayrı isolate'te; o bitene kadar yazmalar bekler | 7,5 sn → 1,4–2,1 ms (p95) |
| Yarım kalan turdan sonra bütün geçmiş ilk kareden önce rozet için taranıyordu | 1.000 turda 450–520 ms, 5.000 turda 2,1–3,0 sn | Yalnız o tur değerlendirilir | Geçmişle artmıyor |
| Tur ekranında süre çubuğu bütün sayfayı boyatıyordu | `LayoutBuilder` altındaki her yeniden kurma sayfayı yeniden yerleştiriyordu | Dış `LayoutBuilder` yalnız geri sayımda; süre çubuğu, orta bölüm ve yuvalar için boyama sınırı | Aşağıdaki tablo |
| Kaydırma her karede sayfanın tamamını boyuyordu | Kare başına 121–620 nesne | `IyScrollBoundary` (yalnız kaydırma sürerken sınır olur) ve `PageScroll` | 1; inceleme 127–153 → yaklaşık 20 |
| İnceleme ekranı bütün kartları birden kuruyordu | 50 yanlışta 3.781–4.878 öğe | Tembel liste | 733–860 öğe |
| Geçmişte "Daha fazla" bütün satırları yeniden kuruyordu | 60…240 satır kurma | Gün widget'ları saklanır | 30–32 |
| Sıralama ve en hızlı turlar her satır için alt sorgu açıyordu | Sorgu planı; 218–1.664 ms (p50) | Sorgular yeniden yazıldı | Aşağıdaki tablo |
| Yüksek karşıtlık teması her kök kurmada yeniden üretiliyordu | Kurma başına yaklaşık 0,27 ms | Palet başına saklanır | Palet başına bir kez |
| Otomatik kalite 60 Hz varsayıyordu | Kod okuma | Pencere süreyle tanımlı, bütçe ekranın yenileme hızından | `docs/06` |

### Büyük dosyada denetim ve yazma

Kısmi denetim (`quick_check(tablo)`) boş sayfa listesini ve iki kez kullanılan sayfayı görmez. Böyle bir dosyaya yazmak sağlam turların üzerine yazabilir. Bu yüzden 8 MB üstündeki dosya **yazmaya kapalı** açılır:

- Okumalar hemen çalışır. Yazmalar ve doldurma (`runDataBackfill`) tam denetimi bekler. Bekleme Dart tarafındadır (`UserWriteGate`): SQLite'a gitmez, dosyayı ve veritabanı isolate'ini tutmaz. İlk kare gecikmez.
- Temizse bekleyen yazmalar sırayla sürer. Bozuksa hiçbiri bırakılmaz, hepsi hata alır ve kurtarma ekranı açılır. Dosya üç denemede de okunamazsa yine yazılmaz, "Yeniden dene" ekranı açılır.
- Bozukluk bir kez bulununca işaretlenir (süreç içi bayrak ve `user_check/full_check_required`, boş dosya). İşaret varken açılış ve "Yeniden dene" dosyanın tamamını denetler; uygulama bozuk dosyayla bir daha açılmaz. İşaret "Yeni başla", kaldırma ya da temiz tam denetimle kalkar.
- **Bedeli:** denetim sürerken biten turun kaydı denetim kadar bekler (aşağıdaki "Arka plandaki tam denetim" süreleri). Uygulama o sırada kapatılırsa bekleyen kayıt yazılmamıştır. 8 MB altındaki dosyada bekleme yoktur.

### Kare başına boyanan nesne

| An | Oyun | Cam gece | Cam gündüz | Modern |
|---|---|---|---|---|
| Cevap verme | 110 → 27 | 120 → 8 | 120 → 8 | 103 → 7 |
| Geri sayım | 78 → 27 | 119 → 50 | 119 → 49 | 70 → 24 |

Okuma anı Oyun'da 192 → 2. Geri bildirim Cam'da yaklaşık 100, 260 ve 580. ms'de 203 → 79, 96 → 29 ve 75 → 8; Modern'de 260. ms'de 60 → 7. Yeniden kurma kare başına 10–12 widget'ta kaldı; bunlar yalnız süre göstergesidir.

### Bulanıklık ve katmanlar

- Gerçek bulanıklık (`BackdropFilter`): Yüksek'te ekrana göre 4–10, **Dengeli ve Pil dostu'nda 0**. Saydamlık katmanı en çok 2.
- CamZemin'in 2 `saveLayer` sınırı önceden testle kilitliydi; değişmedi.

### Boyama sınırı neden kalıcı değil

Kalıcı `RepaintBoundary`, kesirli konumda duran içeriğin kenar yumuşatmasını 1–2 renk düzeyi değiştiriyor ve 18 Cam golden'ı ile Oyun geçmiş golden'ını düşürüyordu. `IyScrollBoundary` duran sayfada sınır olmadığı için çizim aynı kalır; golden güncellenmedi.

## Sorgu süreleri (5 profil × 5.000 tur)

Araç: `packages/ilim_offline_data/tool/buyuk_gecmis_olc.dart`. Hücreler p50 / p95, ms; koşu başına 20 yineleme.

| Sorgu | Önce (yüksek yük) | Koşu 1 | Koşu 2 | Koşu 3 |
|---|---|---|---|---|
| Hızlı sağlık denetimi | 6974 / 7539 (tam denetim) | 1,1 / 1,4 | 1,2 / 1,6 | 1,5 / 2,1 |
| Geçmiş, ilk sayfa | 2,0 / 3,0 | 0,7 / 1,0 | 1,0 / 1,4 | 1,0 / 1,6 |
| Günlük ilerleme | 43,4 / 78,0 | 8,6 / 9,5 | 10,7 / 12,4 | 11,3 / 14,1 |
| Puan toplamı, genel | 27,4 / 42,0 | 20,8 / 21,4 | 24,6 / 27,3 | 26,1 / 29,1 |
| Sıralama, konu | 217,7 / 1964,5 | 73,6 / 85,5 | 83,3 / 96,0 | 87,0 / 93,8 |
| Sıralama, zorluk | 603,6 / 1796 | 67,6 / 82,4 | 82,3 / 96,5 | 84,0 / 96,8 |
| Sıralama, konu + zorluk | 370,7 / 855,1 | 72,2 / 76,9 | 93,7 / **100,5** | 94,8 / **103,8** |
| Sıralama, karışık turlar | ölçülmedi | 25,5 / 27,9 | 36,0 / 40,9 | 32,1 / 35,5 |
| En hızlı, tüm zamanlar | 1663,8 / 2620,9 | 37,4 / 44,3 | 48,3 / 55,5 | 45,1 / 51,9 |
| En hızlı, konu | 1650,5 / 2123,8 | 44,6 / 48,5 | 49,5 / 56,9 | 51,7 / 58,3 |
| Konu başarısı | 1233,2 / 2506,7 | 48,9 / 59,2 | 56,5 / 65,5 | 58,0 / 64,0 |
| Çözülmemiş yanlışlar | 1680,9 / 2178,6 | 48,3 / 56,5 | 67,0 / 71,9 | 60,8 / 67,6 |
| Rozet değerlendirme | 266,9 / 1722,2 | 57,0 / 68,8 | 61,3 / 68,1 | 57,1 / 65,3 |
| Tur kaydet (10 soru) | 20,8 / 27,3 | 28,8 / **133,8** | 26,1 / 34,4 | 19,0 / **118,8** |

Diğer sorguların p95'i 12 ms'nin altında. Araç sınır aşıldığı için üç koşuda da 1 ile çıktı. Bu üç koşu başka işler sürerken, yazma kapısı ve rozet işareti değişikliğinden **önce** alındı.

**Koşu 4 (2026-12-22, son kod, makine boş; 110,2 MB, 337.540 cevap):** bütün satırlar sınırın altında. p50 / p95, ms:

| Sorgu | Koşu 4 |
|---|---|
| Hızlı sağlık denetimi | 1,1 / 1,3 |
| Günlük ilerleme | 8,0 / 8,8 |
| Puan toplamı, genel | 17,8 / 18,7 |
| Sıralama, konu | 66,0 / 67,0 |
| Sıralama, zorluk | 62,2 / 63,2 |
| Sıralama, konu + zorluk | 65,6 / 67,8 |
| En hızlı, tüm zamanlar | 32,9 / 34,3 |
| En hızlı, konu | 36,0 / 37,2 |
| Konu başarısı | 41,7 / 43,2 |
| Çözülmemiş yanlışlar | 43,5 / 44,3 |
| Tur kaydet (10 soru) | 15,4 / 18,4 |
| Tam denetim (arka planda, üç koşu) | 146–152 |

Sınırın tutması makinenin yüküne bağlı; yavaş telefonda aşılabilir. B7'de telefonda ölçülür.

- **Konu + zorluk:** süre, süzmeden değil cevap satırlarını okumaktan geliyor. Aynı veride Python'un SQLite'ıyla (3.53.4) süzmesiz okuma p50 61 ms, süzmeli beş yazım 73–82 ms sürdü; koşul sırasını değiştirmek fark ettirmedi. Kalıcı çözüm kapsayan bir dizindir ve şema v7 ister; yapılmadı.
- **`mmap_size`** sıralama sorgularını yaklaşık yarıya indirdi ama eklenmedi: eşlenmiş dosyada okuma hatası uygulamayı doğrudan kapatabilir (SIGBUS).
- **Tur kaydet:** bir yazmadır. Ortancası 19–29 ms; tek tük sıçramalar disk eşitlemesinden geliyor olabilir, kanıtlanmadı. 50 soruluk turda eski ve yeni yazımın üç turdaki en iyi süreleri 26,2 / 22,3 / 19,8 → 17,5 / 15,0 / 15,8 ms.
- **Arka plandaki tam denetim:** koşulara göre 158 ms ile 8,5 sn arasında; disk önbelleğine çok bağlı. İlk kareyi bekletmez ama o sırada gelen yazmaları bekletir.

Bu veri seti uçtur: 5.000 tur, günde 5 turla yaklaşık 2 yıl 9 aydır ve beş profilin hepsinde vardır.

### Giden kutusu

Dal 1'de hiç temizlenmiyor. Bu veride dosyanın yaklaşık %41'i (26.907 sayfanın 11.108'i). `pending(100)` 1 ms'nin altında; etkisi dosya boyutu ve tam denetim süresidir. Davranış değiştirilmedi; saklama kuralı ayrı bir karardır.

## Boyut

`tool/boyut_rapor.sh` ile 2026-12-22 16:15 tarihli `app-release.apk` (84,90 MB, üç mimari birlikte). **Bu paket ses dosyaları eklenmeden derlendi; son ölçüm değildir.**

| Bütçe | Ölçülen (sıkıştırılmış) | Sınır |
|---|---|---|
| Ses | 0 (pakette yok) | 3 MB |
| Yazı tipi | 0,94 MB | 1,5 MB |
| Görsel | 0,52 MB | 1,5 MB |
| İçerik | 0,02 MB | 1 MB |

Tek mimari tahmini: arm64 29,69 MB (hedef ≤ 35), armeabi-v7a 28,16 MB, x86_64 31,28 MB. Depodaki 21 ses dosyası sıkıştırılmamış yaklaşık 1,6 MB. Yazı tipi bütçenin altında olduğu için küçültülmedi.

## Gerileme testleri

Hiçbiri süreye bakmaz.

| Test | Kilitlediği |
|---|---|
| `packages/ilim_features/test/perf/round_frame_work_test.dart` | Tur anlarında boyanan ve yeniden kurulan sayısı |
| `packages/ilim_features/test/perf/screen_work_test.dart` | Kaydırma boyaması, kademeye göre bulanıklık, liste tembelliği |
| `packages/ilim_ui/test/foundation/iy_scroll_boundary_test.dart` | Sınırın yalnız kaydırmada açılması |
| `packages/ilim_offline_data/test/query_plan_test.dart` | Tam tarama yok, sabit sorgu sayısı |
| `packages/ilim_offline_data/test/user_write_gate_test.dart` | Bozuk büyük dosyada hiçbir bayt değişmez; yazma bekler, okuma sürer |
| `packages/ilim_offline_data/test/large_history_test.dart` | Yapay geçmişin gerçek kayıtla aynı satırları yazması |

Kaydırma testi Rehber'i, avatar oluşturucuyu ve tur içindeki kısa kaydırmayı bilerek kapsamaz.

## Düzeltilmeyenler

- Rehber (112–134 nesne), avatar oluşturucu (146–179) ve tur içi kaydırma (46–59) kaydırırken hâlâ sayfayı boyuyor. Kısa ve seyrek oldukları için bırakıldı.
- Geçmiş listesinde açılan satırlar birikiyor (satır başına 47–62 öğe). Tam tembellik, Oyun'da bütün listenin tek kartta durması nedeniyle görünümü değiştirirdi.
- Modern parlaması 900 ms boyunca tam ekran bulanıklık kullanıyor. B7'de `geri_bildirim` sahnesinde bakılacak.
- Açılışta içerik kurulumu ile kayıt dosyasının açılması art arda; birlikte yürütme önerisi uygulanmadı (dosya bu işin kapsamı dışındaydı).

## B7 adımları

İki araç da **cihazda koşmadı**. Ölçüm testinin yalnız analizden geçtiği, açılış betiğinin yalnız sahte `adb` ile öz testi doğrulandı.

Her raporda: model, Android, RAM, boş depolama, uygulama sürümü, commit, derleme türü, veri seti. Yenileme hızı sabit, pil tasarrufu ve arka plan uygulamaları kapalı.

1. **Soğuk açılış:** `--deneme` release yapısını kurun, bir profil oluşturun, sonra `bash tool/acilis_olc.sh`. 30 tekrar; medyan < 2,0 sn, p95 < 3,0 sn. Betik Android'in "Fully drawn" kaydını okur (Android 10+). Bu kaydın ilk Flutter karesine denk geldiğini ilk telefonda ekran kaydıyla doğrulayın. Sıcak açılış ve ilk kurulum ayrı ölçülür.
2. **Kare süresi:** `apps/ilim_yolu` içinde:

   ```bash
   flutter drive --profile --no-dds --dart-define=ILIM_KALITE=high \
     --driver=test_driver/perf_driver.dart \
     --target=integration_test/round_perf_test.dart
   ```

   `high`, `balanced` ve `auto` ile yineleyin. Sonuç `build/perf/ozet.json`'da. Kabul: Redmi 60 Hz'de aşan kare < %1; 90, 120 ve 144 Hz rapor edilir.
3. **Kalite eşikleri:** Redmi sonucuna göre `packages/ilim_core/lib/src/user/auto_quality.dart`, testleri ve `docs/06` birlikte ayarlanır.
4. **Büyük geçmiş:** sıralama ve tur sonu telefonda da denenir. Yavaşsa v7 dizini gündeme gelir.
5. **Boyut:** sürüm adayının APK ve AAB'si `bash tool/boyut_rapor.sh <dosya>` ile; kurulu disk ve açılış belleği telefonda.
