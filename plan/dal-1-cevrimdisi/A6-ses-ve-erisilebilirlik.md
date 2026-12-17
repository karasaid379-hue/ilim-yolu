# A6 · Ses ve erişilebilirlik

**Amaç:** Özenle seçilmiş, yumuşak ve isteğe bağlı sesler; uygulamanın her yaş ve her yetenek için kullanılabilir olması.

**Önkoşul:** A4 (A5 ile paralel yürüyebilir).

**Model ve efor (otomatik, `/asama-yurut`):** Plan `planlayici-opus-orta` (Opus · medium) · Uygulama `uygulayici-sonnet` (Sonnet · high). **Ultracode ve araştırma:** uygulamadan sonra erişilebilirlik denetimi (istemler `.claude/asama-ayarlari.json`).

**İlgili skill'ler:** `ses-tasarimi`, `tasarim-sistemi`, `cocuk-gizliligi`.

## Kapsam

1. **`ilim_audio`:** flutter_soloud ile `EngineAudioService` (mevcut `AudioService` arayüzünün gerçek uygulaması; önceden yükleme, olay sesleri, arka plan döngüsü, efekt ve arka plan için bağımsız ses düzeyi, rastgele perde/düzey oynaması **yok**, sıklık sınırı 80 ms, tek geri bildirim kanalı), `HapticService` (yalnızca hafif geri bildirimler), `TtsPort` ve `FlutterTtsQuestionReadAloud` (`QuestionReadAloud` uygulaması). Ses oturumunun tek yöneticisi `AudioSessionManager` (**audio_session**): iOS'ta kategori ambient ve etkinleştirme, Android'de ses odağı istenmez; kesinti ve kulaklık (`becomingNoisy`) yalnız burada dinlenir. Yeni paketler ADR 0018'de.
2. **Ses varlıkları:** `docs/07-ses-tasarimi.md` tablosundaki her olay için ses. Kaynak Kenney (CC0) veya ChipTone ile üretim (CC0); dosya hazırlama kuralları; `design/LISANSLAR.md` güncellenir.
3. **Profil > Ses (profil başına, user.db v6):** Sesleri kapat (tercihleri silmez), Efekt sesleri ana anahtarı ve altı alt anahtar (doğru, yanlış, düğme/şık, seri, rozet, tur sonu; düğme/şık varsayılan kapalı), efekt düzeyi (%80, 10'ar adım), Arka plan: Kapalı / Doğa / Yumuşak ton (varsayılan Kapalı), arka plan düzeyi (%35, 5'er adım), Sesli okuma (yalnız otomatik okuma tercihi), Titreşim. Enstrümansız mod arayüzde gösterilmez (karar bekliyor).
4. **Sesli okuma (TTS) davranış tablosu:** cihaz üstü Türkçe sesle soru ve şıkları okuma (`flutter_tts`). Otomatik okuma 1–6 yaşta varsayılan açık, diğer yaşlarda kapalı; elle okuma düğmesi ("Soruyu sesli oku" · "Okumayı durdur" · "Tekrar dinle") tercihten bağımsızdır ve yalnız Türkçe ses yoksa gizlenir; okuma evresi ekran okuyucu kapalıyken yaş kuralıyla (≤ 10 yaş) ya da otomatik okuma açıkken açılır; cevap evresinde tekrar dinlemek süreyi durdurmaz. Türkçe ses yoksa Ses ekranında yükleme yardım kartı. Android'de yalnız çevrimdışı (`network_required` yanlış) tr-TR ses kullanılır. Tablo: `docs/02-oyun-akisi.md` "Sesli okuma ve ekran okuyucu (A6)", ADR 0017 Ek.
5. **Erişilebilirlik geçişi:**
   - Tüm etkileşimli öğelerde Türkçe `Semantics` etiketi; odak sırası mantıklı; dokunma hedefi **48 dp** (Android; iOS 44 dp'yi de karşılar).
   - **Ekran okuyucu** (`MediaQuery.accessibleNavigation`, tur başında okunur): okuma evresi her yaşta açılır ve süresizdir; "Hazırım" cevap süresini başlatır; cevap modu değişmez ve klasik/rahat tur sıralamaya girer; geri bildirimden sonra kendiliğinden geçiş yok, "Sonraki soru" (`advance()`) ile ilerlenir; doğru/yanlış sonucu duyurulur, sonraki soruda odak soru kartına taşınır; otomatik TTS ve arka plan sesi kapalı, elle okuma düğmesi korunur (`readAloudButtonWithScreenReader`; çakışma cihazda doğrulanır). Süresiz mod her yaşta seçilebilir (WCAG 2.2.1) ve "sıralamaya girmez" notu gösterilir.
   - TalkBack ve VoiceOver ile tam tur oynanabiliyor (gerçek cihaz).
   - Metin ölçeği 1.6'ya kadar taşma yok; 2.0'da 320×568 ve 360×640'ta kaydırılabilir.
   - "Hareketi azalt", "şeffaflığı azalt" ve **yüksek kontrast**: yüksek kontrast artık şeffaflığı azaltmaktan **ayrı** bir özelliktir (platform `MediaQuery.highContrast` VEYA Görünüm anahtarı) ve dört palet için gerçek bir yüksek kontrast paletine sahiptir (gövde metni ≥ 7:1, büyük metin ≥ 4.5:1, kenar ≥ 3:1).
   - **A3'te yapıldı (2026-12-15):** uygulama içi "hareketi azalt" ve "şeffaflığı azalt" anahtarları, yazı boyutu (×1.0–×2.0) ve Cam gece/gündüz seçimi (Profil > Görünüm, profil başına; platform ayarıyla VEYA). A6 bunları denetler; yeniden yazmaz. iOS "şeffaflığı azalt" kanalı (`MethodChannel`) cihazda doğrulanır.
   - Renk körlüğü: doğru/yanlış ikon + metinle.

## Kabul ölçütleri

- [ ] `AudioService` sahte uygulamayla birim testleri (sıklık sınırı, tek geri bildirim kanalı, susturmada tercihlerin korunması, yaşam döngüsü, kesinti, kulaklık, eksik dosya, yeniden yükleme yok); gerçek cihazda gecikme (< 50 ms hedef; cihaz başına tablo `docs/arastirma/a6-ses-cihaz-olcumleri.md`).
- [ ] Ses oturumu tek yönetici: flutter_tts iOS kategori çağrıları yalnız merkezi politikadan (`audio_session_policy_test`); Android'de ses odağı istenmez.
- [ ] iOS sessiz anahtarı açıkken efekt, arka plan sesi ve sesli okuma çalmıyor (elle test kaydı, cihaz).
- [ ] Profil bazlı ses ayarları: user.db v1 → v6 göç zinciri testi geçiyor; 1–6 yaşta otomatik okuma tercihi kalıcı; olay → ayar eşlemesi tam.
- [ ] Sesli okuma: TTS yokken, hata verdiğinde ve iptal edildiğinde davranış testli; Android çevrimdışı ses seçimi tablo testli; uçak modunda cihazda doğrulandı.
- [ ] Ekran okuyucu: iki koşullu okuma evresi (ekran okuyucu × otomatik okuma × yaş), `advance()` kuralları, cevap modunun değişmemesi ve Süresiz notu testli; TalkBack ve VoiceOver tam turu, ekran okuyucu + elle TTS ve arka plan sesi çakışma kontrolü cihazda doğrulandı.
- [ ] Erişilebilirlik kontrol listesi `docs/10-test-stratejisi.md` içindeki maddelerle işaretlendi (otomatik testle karşılananlar işaretli, cihaz gerektirenler "açık (cihaz)").
- [ ] Erişilebilirlik matrisi: `textContrastGuideline`, `androidTapTargetGuideline` (48 dp), `iOSTapTargetGuideline`, `labeledTapTargetGuideline`; ana ekran, ayarlar, Ses, Görünüm, profil, soru (okuma, cevap, geri bildirim, ekran okuyucu), sonuç, yanlış inceleme, geçmiş, sıralama ve rozetler × dört palet × normal ve yüksek kontrast geçiyor (`a11y_guidelines_test.dart`).
- [ ] Metin ölçeği 2.0, 320×568 ve 360×640: taşma yok, içerik kaydırılabilir, hedefler ≥ 48 dp (`layout_test.dart`).
- [ ] Tam tur entegrasyon testi ve `bash tool/kapi.sh` yeşil; cihazda yapılamayanlar `PROGRESS.md`'de "açık (cihaz)".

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

- **flutter_soloud `http` istisnası (ADR 0018):** flutter_soloud 5.6.0, yalnız ağdan yükleme API'si (`loadUrl`) için `http` paketine bağımlıdır. Android release AOT çıktısında izi yoktur ve birleşik release manifestinde `INTERNET` yoktur; `tool/sinir_gecisli.dart` yalnız `flutter_soloud > http` kenarına gerekçeli izin verir, başka her `http` yolu kapıyı kırar. flutter_soloud sürümü yükseltilirken ADR 0018'deki yazılı adımlar (bağımlılık ağacı, release `libapp.so` taraması, `tool/manifest_kontrol.sh`) yeniden yürütülür.
- flutter_soloud iOS'ta ses oturumunu etkinleştirmez ve kategori ayarlamaz: oturumun tek sahibi `AudioSessionManager`'dır (audio_session). flutter_soloud ve audio_session dinleyicilerinin çakışması, `no_xiph_libs`'in Android etkisi ve MP3 döngü dikişi gerçek cihazda doğrulanır.
- Ekran okuyucu açıkken elle TTS düğmesi ile TalkBack/VoiceOver sesi çakışabilir: gerçek cihaz testi zorunludur; çakışma önlenemezse `readAloudButtonWithScreenReader` = `false` ile ekran okuyucu açıkken TTS tamamen kapatılır (ADR 0017 Ek).
- TTS Türkçe ses paketi cihazda yoksa ya da yalnız ağ gerektiren sesler varsa: okuma kapalı kalır, Ses ekranında kullanıcıya nasıl kurulacağını anlatan yardım kartı gösterilir. Çevrimdışı çalışma uçak modunda cihazda doğrulanır.
- Cihaz ölçümleri Windows'ta yapılamaz: `docs/arastirma/a6-ses-cihaz-olcumleri.md` şablonu ekip tarafından doldurulur; yapılamayanlar `PROGRESS.md`'de "açık (cihaz)" kalır.
