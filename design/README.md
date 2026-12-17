# Tasarım

Seçilen yön: **üç tema** (Oyun, Cam, Modern); varsayılan tema yaşa göre atanır (0–14 Oyun, 15–29 Cam, 30+ Modern) ve ayarlardan değiştirilebilir.

| Klasör / dosya | İçerik | Kim kullanır |
|---|---|---|
| `tokens/ilim-yolu.tokens.json` | Üç temanın renk, yazı, köşe, boşluk, cam ve hareket değerleri | A2: Dart `ThemeExtension`'larına dönüştürülür |
| `theme-factory/` | Her tema için kısa tema kartı (renk paleti, yazı tipleri, kullanım yeri) | Sunum, afiş, mağaza görselleri; theme-factory skill'i ile başka çıktılara uygulanabilir |
| `onizleme/` | Her ekranın 390 × 844 görüntüsü (`cam-2-ana.png` gibi), durum görüntüleri (`*-4-soru-seri-ve-damla.png`, `*-4-soru-bar-tasti.png`, `*-7-rehber-*.png`), her tema için tüm ekranları yan yana gösteren `*-tum-ekranlar.jpg`, ayrıca `akilli-rehber-durumlari.jpg` ve `puanlama-v2-gosterimi.jpg` | Ekip ve Claude Code: görünüm karşılaştırması, golden testlere referans |
| `canvas-kaynak/*.dc.html` | Tasarım tuvalindeki 23 ekranın kaynak dosyası (HTML/CSS + küçük JS mantığı) | Claude Code: ölçü, renk, gölge ve animasyon değerlerini buradan okur |
| `canvas-kaynak/canvas.json` | Tuvaldeki ekranların düzeni | Bilgi amaçlı |
| `canvas-kaynak/varlik-eslemesi.json` | Kaynak dosyalardaki `/_blob/…` görsel adreslerinin yerel karşılıkları | Claude Code |
| `assets/` | Avatarlar, amblemler, desenler, statik zeminler | A2/A3: `apps/ilim_yolu/assets/` altına kopyalanır |
| `uretken-sanat/` | "Nur Örgüsü" üretken sanat çalışması ve felsefesi | Cam zemini için görsel referans |
| `LISANSLAR.md` | Yazı tipi, görsel, ses ve içerik lisansları | Künye ekranı, mağaza başvurusu |

Canlı tasarım tuvali: https://claude.ai/artifact/A5dmtd7btkwGaGbtwEcRuE

## Ekran listesi

| Ekran | Oyun | Cam | Modern |
|---|---|---|---|
| Profil oluşturma | `Oyun-Profil` | `Main` | `Modern-Profil` |
| Ana ekran | `Oyun-Ana` | `Cam-Ana` | `Modern-Ana` |
| Yarışma ayarları | `Oyun-Ayarlar` | `Cam-Ayarlar` | `Modern-Ayarlar` |
| Geri sayım ve soru | `Oyun-Soru` | `Cam-Soru` | `Modern-Soru` |
| Sonuç | `Oyun-Sonuc` | `Cam-Sonuc` | `Modern-Sonuc` |
| Sıralama | `Oyun-Siralama` | `Cam-Siralama` | `Modern-Siralama` |
| Akıllı Rehber ve "Yarışman Hazır!" kartı | `Oyun-Hazir` (maskot Nur) | `Cam-Hazir` | `Modern-Hazir` ("siz" dili: "Yarışmanız hazır") |
| Hareketli zemin | – | `Cam-Zemin` (v3, gece; tüm Cam ekranlarında) ve `Cam-Zemin-Gunduz` (v3, gündüz) | – |

## Kaynak dosyaları okurken

- Her `.dc.html` dosyası 390 × 844 boyutunda bir telefon ekranıdır. `<helmet>` içinde yazı tipi ve CSS sınıfları, gövdede düzen, en altta `<script>` içinde örnek veri ve etkileşim mantığı (geri sayım, puan, durumlar) vardır.
- `{{ … }}` ifadeleri tuvalin şablon sözdizimidir; Flutter'a çevirirken mantığı Dart'a, görünümü widget ağacına taşıyın. HTML'i birebir kopyalamak değil, ölçü ve davranışı yakalamak hedeftir.
- Soru ekranlarındaki puanlama değerleri (`P = { B, T, g, c, s, K }`) `docs/03-puanlama-ve-siralama.md` ile aynıdır; tek doğru kaynak `ilim_core` içindeki puanlama kodudur.
- Prototipteki örnek sorular `content/sorular/ornek-taslak.yaml` içinde düzeltilmiş hâlleriyle yer alır.
- **Durum ayarları (Tweaks):** soru ekranlarında `durum` = Canlı tur / Seri ve damla / Bar taştı; Rehber ekranlarında `durum` = Açılış / Hazır / Tekrar turu / Anlaşılamadı / Reddedildi ve `anlama` = Cihazda / Çevrimiçi. Tuvalde ekranı seçip Tweaks sekmesinden değiştirin.
- **Puan gösterimi (Puanlama v2):** tur içinde sayı olarak toplam puan (ham + seri bonusu, en az 0; 2026-12-15) ve seri rozeti (x2–x6) görünür; seri bonusu bara damla olarak iner ve değince sayıya eklenir, ham puan ve bonus ayrımı sonuç ekranında açıklanır. En yüksek puan ve yüzde gösterilmez; bar kapasitesi soru sayısı × 100'dür ve seriyle taşabilir. Ayrıntı: `docs/03-puanlama-ve-siralama.md`.
- **Rehber ekranlarındaki küçük ayrıştırıcı** yalnızca tasarımı canlandırmak içindir: gerçek `RuleBasedIntentParser` (A3) gibi davranır ama onun yerine geçmez. Ekrandaki "bankadaki soru sayısı" değerleri örnektir. Doğrulama örnekleri: `content/yz-degerlendirme/ornek.jsonl` (31 örneğin hepsiyle niyet uyumu kontrol edildi).
- **Oyun ayarları** 13 yaş altı profili gösterir; bu yüzden "Yanlışa eksi puan" satırı yoktur. Cam ve Modern'de satır görünür (4 şıklı soruda −33).
- Ayarlar ekranındaki "Süresiz" seçilince "Sıralamaya girmez" notu çıkar; Rehber kartı da süresiz ve tekrar turlarında aynı uyarıyı gösterir.

- **Tuval ile plan arasındaki fark (2026-12-13):** Cam zemini tuvalde v3'e güncellendi (Nur Örgüsü; gece ve gündüz). Tuvaldeki puan barı ve seri rozeti v2 görünümüdür; tam dolum, taşma katmanı ve v3 görünümü `docs/06-tasarim-sistemi.md` ve A4'e göre yapılır. Tuvalde mikrofon yoktur; sesli komut A3'te eklenir. `onizleme/` görüntüleri tuvalden alınmıştır (Cam zemini güncel; bar ve seri rozeti eski).
- **A5 ekranları: onaylı taslak.** `canvas-kaynak/A5-*.dc.html` (sonuç, yanlışlar, sıralama, En hızlı, geçmiş, rozetler; Cam gece, Oyun, Modern). Cam gündüz gündüz tokenlarından türetilir. `support.js` depoda olmadığından taslaklar tarayıcıda şablon alanlarıyla görünür; karşılaştırma için golden görüntüleri kullanın.
- **Tuvalden sapmalar (kullanıcı kararı 2026-12-16):** Modern soru ekranında etiket, soru metni, okuma hapı ve geri bildirim yuvası ortalıdır (tuvalde sola yaslı); okuma hapı şıklarla aynı genişliktedir. Geri sayımda puan barı çizilmez, yerinde turun ayarına göre değişen küçük bir bilgi alanı (`IyRoundInfo`) durur; tuvalde yoktur, tuvalin yüzey ve yazı tokenlarıyla türetildi. Soru sırasındaki "Hızlı cevap daha çok puan getirir" ipucu kaldırıldı, bilgisi bu alana taşındı. Ayrıntı: `docs/06-tasarim-sistemi.md` §Tur ekranı bileşenleri.
- `assets/motifs/`: 16 köşeli faset Nur yıldızı ve faset beş köşeli yıldız (özgün vektör). `referans/nur-yildizi-referans.png` yalnızca yön göstermek içindir, uygulamaya girmez.
