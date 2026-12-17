---
name: ses-tasarimi
description: İlim Yolu ses ve titreşim tasarımı; olay başına ses tablosu, olay → kategori → ayar eşlemesi, bağımsız efekt/arka plan düzeyleri, arka plan sesi (Doğa, Yumuşak ton), ses oturumu ve kesinti kuralları, enstrümansız mod kararı, lisansı serbest kaynaklar (Kenney, ChipTone), flutter_soloud kullanımı, iOS Ambient kategori ve ses dosyası hazırlama (WAV/MP3). Ses, müzik, efekt, titreşim, haptik veya ses ayarları işlerinde kullan.
---

# Ses tasarımı

Ayrıntı: `docs/07-ses-tasarimi.md`. Karar kaydı: `docs/adr/0018-ses-eklentileri.md`. Ses ekibi için kılavuz: `packages/ilim_audio/assets/sounds/OKU-BENI.md`.

## İlke: az, kısa, yumuşak

| Olay | Ses | Süre | Titreşim |
|---|---|---|---|
| Başlat | yükselen iki nota, yumuşak | ≤ 600 ms | hafif |
| Geri sayım 3-2-1 | kısa "tık" (son sayıda daha parlak) | ≤ 150 ms | yok |
| Doğru | parlak, yukarı giden kısa çan | ≤ 400 ms | `HapticFeedback.lightImpact` |
| Yanlış | alçak, yumuşak "bonk" (buzzer değil, cezalandırıcı değil) | ≤ 350 ms | yok |
| Süre doldu | nötr kısa ton | ≤ 300 ms | yok |
| Seri x2…x6 | doğru sesine kısa ışıltı; her seviyede bir perde yukarı (beş ayrı sabit dosya) | ≤ 500 ms | hafif (x3 ve x6) |
| Bonus damlası bara indi | yumuşak "plink" | ≤ 250 ms | yok |
| Bar doldu (turda bir kez) | yumuşak dolum çınlaması | ≤ 600 ms | orta |
| Bar taştı (turda bir kez) | parlak ışıltı yükselişi | ≤ 800 ms | orta |
| Yıldız kazanıldı | ışıltı | ≤ 700 ms | yok |
| Tur sonu | kısa tebrik cıngılı | ≤ 1,5 sn | orta |
| Düğme dokunuşu / şık seçme | çok hafif tık (varsayılan **kapalı**) | ≤ 80 / 100 ms | yok |
| Rozet kazanma | özel başarı sesi | ≤ 1 sn | orta |

- **Rastgelelik yok:** rastgele perde ya da ses düzeyi oynaması kaldırıldı. Her olayın dosyası ve düzeyi sabittir; seri merdiveni çalma sırasında perde kaydırılarak değil, ayrı dosyalarla çalar.
- Aynı efekt 80 ms'den kısa aralıkla tekrar çalmaz. Doğru, yanlış ve süre doldu tek kanaldan çalar (yenisi öncekini keser).
- Soru başına yeni müzik ya da giriş efekti çalmaz.

## Olay → kategori → ayar

Eşleme `SoundEvent.category` (`ilim_audio`) ve karar `SoundRules.effectAudible` (`ilim_core`) ile yapılır; tek yerde: `docs/07` "Olay → ayar eşlemesi".

| Kategori | Ayar | Olaylar |
|---|---|---|
| correct | Doğru cevap | correct |
| wrong | Yanlış cevap | wrong, timeUp |
| tap | Düğme / şık seçme (varsayılan kapalı) | buttonTap, answerSelect |
| streak | Seri bonusu | streakX2…X6, bonusDropLanded |
| badge | Rozet kazanma | badgeEarned |
| roundEnd | Tur tamamlanması | roundEnd, starLit |
| flow | (alt anahtar yok) | start, countdownTick, countdownLast, barFilled, barOverflowed |

"Sesleri kapat" (genel susturma) efekt ve arka planı birlikte susturur ama alttaki tercihleri silmez. **Efekt düzeyi ile arka plan düzeyi bağımsızdır** (`10^(dB/20) × yüzde`). Titreşim ayrı bir ayardır.

## Arka plan sesi

- Varsayılan **kapalı**; yalnız tur ekranında çalar. Seçenekler: Kapalı / **Doğa** (kayıtlı rüzgâr, su, kuş; enstrüman yok; −18 dB) / **Yumuşak ton** (sentez ambiyans; −20 dB). İkisi de 60–120 sn kesintisiz döngü.
- TTS sırasında belirgin kısılır; ekran okuyucu açıkken çalmaz; `inactive` kısar, `hidden`/`paused` durdurur; kesinti ve kulaklık çıkarılması durdurur. Hiçbiri kendiliğinden devam etmez: tur sürerken denetleyici yeniden başlatır.
- **Enstrümansız mod: karar bekliyor.** Yalnız veri alanı (`SoundPrefs.instrumentFree`) ve olay başına alternatif dosya eşleme mekanizması vardır (`SoundAssets.instrumentFreeStems`, BOŞ); arayüzde gösterilmez. Kur'an tilaveti, ezan veya ilahi arayüz efekti olarak kullanılmaz.

## Oturum ve platform

- Sistem ses düzeyi değiştirilmez. **iOS:** oturum kategorisi **ambient** (sessiz anahtarına uyar, başka uygulamanın sesini kesmez) ve oturum etkinleştirilir; oturumun tek sahibi `AudioSessionManager`'dır, flutter_tts'in iOS çağrıları yalnız onun politikasından gelir. **Android:** ses odağı istenmez (`setActive` çağrılmaz); kesinti/kulaklık yaşam döngüsü ve `becomingNoisy` ile, davranış cihazda doğrulanır.
- Titreşim: `HapticFeedback` (izin gerekmez); profilin titreşim ayarına uyar.

## Kaynak, lisans ve dosya hazırlığı

- Önce **Kenney** (CC0) ve **ChipTone** ile üretilen sesler (CC0). Freesound'dan yalnızca CC0 olanlar; CC BY kullanılırsa `design/LISANSLAR.md`'ye atıf yazılır. BBC ve "NC" (ticari olmayan) lisanslı sesler kullanılmaz.
- Dosyalar `packages/ilim_audio/assets/sounds/` altındadır. **Efektler WAV**; mono, 44,1 kHz, 16 bit; başta ve sonda 2–10 ms fade; tepe −1 dBTP; efektler arası yükseklik eşit. **Döngüler MP3 ya da WAV:** 60 sn WAV ≈ 5,3 MB (bütçeyi aşar), MP3 ≈ 0,5 MB ama kodlayıcı gecikmesi döngü dikişinde tık bırakabilir; cihazda dinle. OGG/M4A kullanılmaz (Xiph kitaplıkları derlemeden çıkarıldı). Toplam hedef: efektler < 1 MB, hepsi < 2 MB.

## Kod

- `ilim_audio`: `AudioService` arayüzü (`preload`, `play`, `apply(SoundPrefs)`, `setBackground`, `startBackground`/`stopBackground`, `duck`, `onLifecycle`, `dispose`); gerçek uygulama `EngineAudioService`, yedek `SilentAudioService`. Portlar: `SoundEngine`, `AudioSessionManager`, `TtsPort`. Gerçek bağdaştırıcılar `package:ilim_audio/platform.dart` altındadır ve yalnız uygulama (`bootstrap.dart`) import eder; saf kısım ve `ilim_features` eklentiye dokunmaz.
- flutter_soloud yalnız `loadAsset` ile kullanılır; ağdan yükleme API'si ve `package:http` yasaktır (ADR 0018, test denetler). Testlerde `audio_testing.dart` sahteleri kullanılır.
