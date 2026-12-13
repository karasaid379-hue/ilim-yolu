---
name: ses-tasarimi
description: İlim Yolu ses ve titreşim tasarımı; olay başına ses tablosu, arka plan sesi seçenekleri, enstrümansız mod, lisansı serbest kaynaklar (Kenney, ChipTone), flutter_soloud kullanımı, iOS Ambient kategori ve ses dosyası hazırlama. Ses, müzik, efekt, titreşim, haptik veya ses ayarları işlerinde kullan.
---

# Ses tasarımı

Ayrıntı: `docs/07-ses-tasarimi.md`.

## İlke: az, kısa, yumuşak

| Olay | Ses | Süre | Titreşim |
|---|---|---|---|
| Başlat | yükselen iki nota, yumuşak | ≤ 600 ms | hafif |
| Geri sayım 3-2-1 | kısa "tık" (son sayıda daha parlak) | ≤ 150 ms | yok |
| Doğru | parlak, yukarı giden kısa çan | ≤ 400 ms | `HapticFeedback.lightImpact` |
| Yanlış | alçak, yumuşak "bonk" (buzzer değil) | ≤ 350 ms | yok |
| Süre doldu | nötr kısa ton | ≤ 300 ms | yok |
| Seri x2…x6 | doğru sesine kısa ışıltı; her seviyede bir perde yukarı | ≤ 500 ms | hafif (x3 ve x6) |
| Bonus damlası bara indi | yumuşak "plink" | ≤ 250 ms | yok |
| Bar doldu (turda bir kez) | yumuşak dolum çınlaması | ≤ 600 ms | orta |
| Bar taştı (turda bir kez) | parlak ışıltı yükselişi | ≤ 800 ms | orta |
| Yıldız kazanıldı | ışıltı | ≤ 700 ms | yok |
| Tur sonu | kısa tebrik cıngılı | ≤ 1,5 sn | orta |

- Arka plan sesi varsayılan **kapalı**. Seçenekler: Kapalı / Doğa (rüzgâr, su, kuş) / Yumuşak ton. Ayarlarda ayrıca: Efekt sesleri, Titreşim, **Enstrümansız mod** (yalnızca doğa sesleri ve insan sesiyle tebrik).
- Kur'an tilaveti, ezan veya ilahi arayüz efekti olarak kullanılmaz.
- Sistem ses düzeyi değiştirilmez; iOS'ta `AVAudioSession` kategorisi **Ambient** (sessiz anahtarına uyar, başka uygulamanın sesini kesmez). flutter_soloud'un iOS varsayılan kategorisi gerçek cihazda test edilir.
- Tekrarlanan seslerde ±%5 perde ve ±2 dB rastgele oynama (kulağı yormasın).

## Kaynak ve lisans

- Önce **Kenney** (CC0) ve **ChipTone** ile üretilen sesler (CC0). Freesound'dan yalnızca CC0 olanlar; CC BY kullanılırsa `design/LISANSLAR.md`'ye atıf yazılır. BBC ve "NC" (ticari olmayan) lisanslı sesler kullanılmaz.
- Dosya hazırlığı: mono, 44,1 kHz, başta ve sonda 2–10 ms fade, tepe −1 dBTP, efektler arası yüksekliği eşitle; biçim OGG (Android) ve M4A/CAF (iOS) ya da her ikisinde WAV (kısa efektler).

## Kod

- `ilim_audio` paketinde `AudioService` arayüzü: `preload()`, `play(SoundEvent)`, `setBackground(BackgroundMode)`, `dispose()`. Uygulama başlarken efektler önceden yüklenir.
- flutter_soloud (Flutter'ın resmî ses tarifinde kullanılan, düşük gecikmeli paket). Testlerde sahte `AudioService` kullanılır.
