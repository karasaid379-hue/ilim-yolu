---
name: tasarim-sistemi
description: İlim Yolu tasarım sistemi; Cam, Oyun ve Modern temalarının renk, yazı tipi, boşluk, köşe, gölge, cam ve hareket tokenları, ortak bileşenler, yaşa göre varsayılan tema, cam efektinin performansı ve erişilebilirlik kuralları. Herhangi bir ekran, widget, tema, animasyon, ikon, avatar veya görsel düzenleme işinde kullan.
---

# Tasarım sistemi

Tam doküman: `docs/06-tasarim-sistemi.md`. Tokenlar: `design/tokens/ilim-yolu.tokens.json`. Görsel referans: tasarım tuvali, ekran görüntüleri `design/onizleme/*.png` ve `design/canvas-kaynak/*.dc.html` (değerleri kaynak dosyadan oku, gözle tahmin etme; görünümü ekran görüntüsüyle karşılaştır).

## Temalar ve varsayılan

| Tema | Varsayılan yaş | Yazı tipleri | Karakter |
|---|---|---|---|
| Oyun ("Çini macerası") | 0–14 | Baloo 2 (başlık), Nunito (gövde) | Parlak mavi zemin, çini yıldız deseni, kalın 3B butonlar, yıldızlar ve rozetler |
| Cam ("Nur camı") | 15–29 | Sora (başlık), Plus Jakarta Sans (gövde), Amiri (Arapça) | Hareketli gece mavisi zemin, buzlu cam bileşenler, turkuaz ışık |
| Modern ("Sade ışık") | 30+ | Instrument Serif (başlık), Manrope (gövde) | Açık zemin, tek turkuaz vurgu, ince çizgiler |

Tema `AppTheme` enum'u ile seçilir; ekran mantığı ortaktır, yalnızca `ThemeExtension` tokenları ve bileşen varyantları değişir. Yazı tipleri **pakete gömülür** (çevrimdışı; OFL lisansları `design/LISANSLAR.md`).

## Bileşenler (`ilim_ui`)

`IySurface` (cam/kart/düz), `IyButton` (birincil, ikincil, metin; 3B oyun varyantı), `IyStartButton` (büyük yuvarlak), `IyChip`, `IySegmented`, `IySwitch`, `IyStepper`, `IyTimerBar`, `IyScoreBar` (v2: ham puan sıvısı + altın bonus katmanı, yıldız işaretleri, taşma), `IyStreakBadge` (x2–x6), `IyBonusDrop`, `IyAnswerTile` (boşta/doğru/yanlış/doğruyu göster/sönük), `IyFeedbackPill`, `IyCountdown`, `IyAvatar`, `IyAvatarPicker` (Karakter/Amblem), `IyPodium`, `IyLeaderRow`, `IyAssistantSheet` ve `IyQuizReadyCard` (Akıllı Rehber), `CamZemin` (hareketli zemin: hilal ve beş köşeli yıldızlar).

## Kurallar

1. **Kontrast:** metin en az 4.5:1 (büyük metin 3:1). Cam üstündeki metin yalnızca koyu zeminde beyazdır; doğru/yanlış renkleri tek başına bilgi taşımaz, ikon ve metinle birlikte kullanılır.
2. **Dokunma hedefi:** en az 48×48 dp (tuvalden bilinçli sapma: Android kılavuzu; tuvalde 44–46 dp; CLAUDE.md'deki "en az 44" ile uyumlu); görünür boyut küçükse yalnız dokunma alanı genişler; şıklar en az 56 dp yükseklik.
3. **Cam performansı:** Gerçek `BackdropFilter` yalnız Yüksek kalitededir ve `BackdropGroup` + `BackdropFilter.grouped` ile (`IyGlassScope`) çizilir; Yüksek azami kalitedir, bulanıklık bütçesi yoktur (kullanıcı kararı 2026-12-15), her üst düzey cam tuvaldeki kendi değeriyle (`IyGlassBackdrop`) bulanır, iç içe cam ikinci bulanıklık çizmez. Zayıf cihazları "Otomatik" kalite (varsayılan; Cam'da ve cam opak değilken kare sürelerine göre Yüksek / Dengeli / Pil dostu; inilince 7 günlük kalıcı tavan) korur. Cam bileşenlerin ağacı kaliteden bağımsızdır: kalite değişince yalnızca arka katman değişir, içerideki durum (odak) sıfırlanmaz. Dengeli ve Pil dostu'nda bulanıklık taklittir; Pil dostu'nda zemin animasyonu durur. Ayrıntı: `docs/06-tasarim-sistemi.md` §IySurface.
4. **Hareket:** `MediaQuery.disableAnimations` / platform "hareketi azalt" açıksa döngüsel animasyonlar durur, geçişler anlık olur. Soru sırasında zemin animasyonu yavaşlar (dikkat dağıtmasın).
5. **Şeffaflığı azalt:** açıksa Cam teması opak yüzeylere geçer (Modern renklerine yakın).
6. **Görsel dil:** 8 köşeli yıldız (hatem), 16 köşeli Nur yıldızı, lale, kandil, hilal, kubbe, kitap motifleri. Peygamber ve sahabe tasviri yok; ayet metni süs olarak kullanılmaz.
7. **Avatarlar:** `design/assets/avatars/` (Avataaars tabanlı karakterler: Pablo Stanley, "kişisel ve ticari kullanım serbest", DiceBear ile üretildi; amblemler projeye özgü). Künye ekranında atıf yap.
8. Metin ölçeği 1.6'ya kadar taşmadan çalışmalı (golden test).
9. **Puan gösterimi (v2):** tur sırasında sayı olarak toplam puan (ham + seri bonusu, en az 0; 2026-12-15 kararı); "/ en yüksek puan", yüzde ve seri yüzdesi hiçbir ekranda yok. Seri bonusu rozetten bara damla olarak iner; bar kapasitesi soru sayısı × 100, aşılırsa taşma efekti. Ham puan ve bonus ayrımı sonuç ekranında ("Ham puan · Seri bonusu · Toplam").
10. **Efektler:** seri rozeti, damla ve taşma tek `Ticker`/`AnimationController` ile çizilir; "Pil dostu" kalitede sadeleşir; hareketi azalt açıkken anlık güncellenir ve taşma durağan ışıma + "Taştı" etiketiyle gösterilir.
11. **Cam zemini (v3):** Nur Örgüsü kafesi ve kafeste yayılan ışıklar (halka dalgası, yol ışığı, şerit süpürmesi, yıldız parıltısı); semboller 16 köşeli faset Nur yıldızı (`design/assets/motifs/nur-yildizi-16.svg`) ve küçük faset yıldızlar; gece ve gündüz paleti; hilalli v2 örneği iptal.
12. **Akıllı Rehber metinleri:** "Yarışman Hazır!" kartı ve reddetme/anlaşılamadı metinleri ARB'den gelir; yapay zekâ çıktısı metin olarak gösterilmez.
