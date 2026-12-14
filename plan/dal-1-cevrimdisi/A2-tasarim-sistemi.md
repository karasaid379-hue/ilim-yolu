# A2 · Tasarım sistemi ve üç tema

**Amaç:** Cam, Oyun ve Modern temalarını tek bileşen setiyle sunan `ilim_ui` paketi.

**Önkoşul:** A0 (A1 ile paralel yürüyebilir).

**Model ve efor (otomatik, `/asama-yurut`):** Plan `planlayici-opus` (Opus · high) · Uygulama `uygulayici-sonnet-orta` (Sonnet · medium); CamZemin, IyScoreBar, IyStreakBadge görevleri `uygulayici-opus` (Opus · high). **Ultracode ve araştırma:** uygulamadan sonra ekran–tasarım karşılaştırması, test düzeltme döngüsü (istemler `.claude/asama-ayarlari.json`).

**İlgili skill'ler:** `tasarim-sistemi`, `cevrimdisi-sinir`.

## Kapsam

1. `design/tokens/ilim-yolu.tokens.json` → Dart `ThemeExtension`'ları (`IyColors`, `IyType`, `IySpacing`, `IyRadii`, `IyShadows`, `IyGlass`, `IyMotion`). Token dosyasından üretim betiği veya elle eşleme; her iki durumda da test, JSON ile Dart değerlerinin eşleştiğini doğrular.
2. Yazı tipleri pakete gömülür (Sora, Plus Jakarta Sans, Amiri, Baloo 2, Nunito, Instrument Serif, Manrope; hepsi OFL). Lisans metinleri `LicenseRegistry`'ye eklenir. Uygulama çalışma anında internetten yazı tipi indirmez.
3. Bileşenler (her biri üç temada): `IySurface`, `IyButton` (birincil/ikincil/metin; Oyun'da 3B), `IyStartButton`, `IyChip`, `IySegmented`, `IySwitch`, `IyStepper`, `IyTextField` (sayı klavyeli varyant), `IyTimerBar`, `IyScoreBar` (v2: ham puan sıvısı, altın bonus katmanı, yıldız işaretleri, taşma hâli; "/ en yüksek" ve yüzde yok), `IyStreakBadge` (x2–x6, temaya özgü efekt), `IyBonusDrop` (rozetten bara düşen damla), `IyAnswerTile` (5 durum), `IyFeedbackPill`, `IyCountdown`, `IyAvatar`, `IyAvatarPicker`, `IyPodium`, `IyLeaderRow`, `IyBottomNav`, `IyAssistantSheet` ve `IyQuizReadyCard` (Akıllı Rehber; hazır, anlaşılamadı, reddedildi varyantları). Ayrıntı: `docs/06-tasarim-sistemi.md` §3.
4. Zeminler: `CamZemin` v3 (Nur Örgüsü kafesi, kafeste yayılan ışıklar: halka dalgası, yol ışığı, şerit süpürmesi, yıldız parıltısı; 16 köşeli Nur yıldızları; gece ve gündüz paleti; `CustomPainter` + `Ticker`, isteğe bağlı fragment shader; "Pil dostu" modda statik `nur-gece.jpg` / `nur-gunduz.jpg`; ayrıntı `docs/06-tasarim-sistemi.md` CamZemin v3), `OyunDesen` (tekrarlı SVG), `ModernFiligran`.
5. Ayarlar: `VisualQuality` (yüksek/dengeli/pil dostu), platform "hareketi azalt" ve "şeffaflığı azalt" algısı; cam bileşenleri bu ayarlara göre gerçek bulanıklık / taklit / opak yüzey seçer.
6. Geliştirici galerisi: yalnızca debug yapısında açılan "Bileşen galerisi" ekranı (tema seçici + metin ölçeği kaydırıcısı).
7. Avatar varlıkları: `design/assets/avatars/*.svg` → `apps/ilim_yolu/assets/avatars/`; `tools/svg_kod` ile üretilen Dart çizicileriyle çizim (ADR 0014); kimlik listesi `ilim_core` içinde (`AvatarId`).

## Kapsam dışı

Gerçek ekran akışları (A3+), ses (A6).

## Kabul ölçütleri

- [ ] Galeride tüm bileşenler üç temada ve iki metin ölçeğinde (1.0, 1.6) taşmadan görünüyor; golden testler bunu kilitliyor.
- [ ] Kontrast testi: tokenlardaki her metin/zemin çifti için oran hesaplanıyor, gövde metninde ≥ 4.5, büyük metinde ≥ 3.0.
- [ ] Cam ekranında aynı anda en fazla 2 gerçek `BackdropFilter`; diğerleri grup veya taklit (widget testi ağacı sayar).
- [ ] "Hareketi azalt" açıkken `CamZemin` ve döngüsel animasyonlar duruyor; damla ve taşma efektleri anlık duruma geçiyor (test).
- [ ] `IyScoreBar` golden testleri: normal, bonuslu, damla ortası, taşma × üç tema; hiçbir durumda en yüksek puan veya yüzde yazmıyor.
- [ ] `IyStreakBadge` golden testleri: x2…x6 (x6'da tam hâle) × üç tema; yüzde yazmıyor; hareketi azalt açıkken büyüme ve dönme yok, rozet anında görünüyor; ekran okuyucu "Seri 4" okuyor.
- [ ] `CamZemin` v3 gece ve gündüzde golden testli; dört yayılma biçimi sırayla geliyor, aynı anda en çok ikisi; metin kontrastı iki modda ≥ 4.5:1.
- [ ] `IyScoreBar` toplam = kapasite olduğunda uçtan uca dolu (test); kapasiteyi aşınca taşma aynı barın içinde sağ uçtan sola ilerliyor (kullanıcı kararı 2026-12-14), tur sürüyor.
- [ ] Orta segment bir Android cihazda galeri sayfası profil modunda 60 fps'e yakın (DevTools ölçümü `docs/` altına not).

## Kapı

`bash tool/kapi.sh`

## Claude Code istemi

```
/asama-yurut A2
Ek not: Görsel değerleri design/canvas-kaynak/*.dc.html dosyalarından ve tokens dosyasından oku;
gözle tahmin etme. CamZemin için önce CustomPainter ile yaz, performans ölçümünü yap, gerekirse
FragmentProgram'a geç. BackdropGroup / BackdropFilter.grouped API'lerinin kurulu Flutter sürümünde
bulunduğunu doğrula.
```

## Riskler

- Cam efekti düşük donanımda takılabilir: "dengeli" modda önceden bulanıklaştırılmış zemin + yarı saydam yüzey kullan.
- Yazı tipi dosyaları APK boyutunu büyütür: yalnızca kullanılan ağırlıkları göm (alt küme seçimi notu).
