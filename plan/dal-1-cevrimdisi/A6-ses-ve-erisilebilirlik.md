# A6 · Ses ve erişilebilirlik

**Amaç:** Özenle seçilmiş, yumuşak ve isteğe bağlı sesler; uygulamanın her yaş ve her yetenek için kullanılabilir olması.

**Önkoşul:** A4 (A5 ile paralel yürüyebilir).

**Model ve efor (otomatik, `/asama-yurut`):** Plan `planlayici-opus-orta` (Opus · medium) · Uygulama `uygulayici-sonnet` (Sonnet · high). **Ultracode ve araştırma:** uygulamadan sonra erişilebilirlik denetimi (istemler `.claude/asama-ayarlari.json`).

**İlgili skill'ler:** `ses-tasarimi`, `tasarim-sistemi`, `cocuk-gizliligi`.

## Kapsam

1. **`ilim_audio`:** flutter_soloud ile `AudioService` (önceden yükleme, olay sesleri, arka plan döngüsü, ses düzeyi dengesi, ±%5 perde oynaması), `HapticService` (yalnızca hafif geri bildirimler). iOS ses oturumu Ambient.
2. **Ses varlıkları:** `docs/07-ses-tasarimi.md` tablosundaki her olay için ses. Kaynak Kenney (CC0) veya ChipTone ile üretim (CC0); dosya hazırlama kuralları; `design/LISANSLAR.md` güncellenir.
3. **Ayarlar > Ses:** Efekt sesleri (aç/kapa), Arka plan: Kapalı / Doğa / Yumuşak ton (varsayılan Kapalı), Enstrümansız mod, Titreşim, Sesli okuma.
4. **Sesli okuma (TTS):** platformun cihaz üstü Türkçe sesiyle soru ve şıkları okuma (`flutter_tts` gibi). Fidan seviyesinde varsayılan açık; okuma bitene kadar süre başlamaz.
5. **Erişilebilirlik geçişi:**
   - Tüm etkileşimli öğelerde Türkçe `Semantics` etiketi; odak sırası mantıklı.
   - TalkBack ve VoiceOver ile tam tur oynanabiliyor; doğru/yanlış sonucu ekran okuyucuya duyuruluyor.
   - Metin ölçeği 1.6'ya kadar taşma yok; 2.0'da kaydırılabilir.
   - "Hareketi azalt", "şeffaflığı azalt", yüksek kontrast; süre modları (10/20 sn, süresiz) WCAG 2.2.1'e uygun.
   - **A3'te yapıldı (2026-12-15):** uygulama içi "hareketi azalt" ve "şeffaflığı azalt" anahtarları, yazı boyutu (×1.0–×2.0) ve Cam gece/gündüz seçimi (Profil > Görünüm, profil başına; platform ayarıyla VEYA). A6 bunları denetler (TalkBack/VoiceOver, kontrast, iOS "şeffaflığı azalt" kanalı); yeniden yazmaz. Yüksek kontrast paleti A6'da kalır: ilim_ui'de bugün ayrı bir yüksek kontrast paleti yok, platform yüksek kontrastı yalnızca şeffaflığı azaltır.
   - Renk körlüğü: doğru/yanlış ikon + metinle.

## Kabul ölçütleri

- [ ] `AudioService` sahte uygulamayla birim testleri; gerçek cihazda gecikme notu (< 50 ms hedef).
- [ ] iOS sessiz anahtarı açıkken efekt sesi çalmıyor (elle test kaydı).
- [ ] Erişilebilirlik kontrol listesi `docs/10-test-stratejisi.md` içindeki maddelerle işaretlendi.
- [ ] `flutter test` içinde `meetsGuideline(textContrastGuideline)`, `androidTapTargetGuideline`, `iOSTapTargetGuideline`, `labeledTapTargetGuideline` testleri ana ekran, ayarlar ve soru ekranında geçiyor.

## Kapı

`bash tool/kapi.sh`

## Claude Code istemi

```
/asama-yurut A6
Ek not: Ses dosyalarını sen üretemezsin; ses listesini ve teknik gereksinimleri
assets/sounds/OKU-BENI.md dosyasına yaz, ekip Kenney/ChipTone ile hazırlayıp koyacak.
Kod, dosya yokken sessizce çalışmaya devam etmeli (eksik ses → uyarı logu, çökme yok).
```

## Riskler

- flutter_soloud'un iOS varsayılan ses kategorisi belgelenmemiş: gerçek iPhone'da test et.
- TTS Türkçe ses paketi cihazda yoksa: kullanıcıya nasıl kurulacağını anlatan yardım metni.
