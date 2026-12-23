# 0005 · Ses motoru: flutter_soloud

- **Durum:** Kabul
- **Tarih:** 2026-12-12
- **Aşama:** A6

## Bağlam

Doğru/yanlış, geri sayım ve seri sesleri dokunuşla aynı anda, düşük gecikmeyle çalmalı; aynı anda birkaç kısa efekt ve bir arka plan döngüsü olabilmeli. Uygulama çevrimdışı; ses dosyaları pakette.

## Seçenekler

| Seçenek | Artı | Eksi |
|---|---|---|
| **flutter_soloud** | Düşük gecikmeli C++ motor (SoLoud), çoklu ses, döngü, ses düzeyi/perde ayarı; Flutter'ın resmî oyun ses tarifinde kullanılır | Yerel (native) derleme; iOS ses oturumu ayarını cihazda doğrulamak gerekir |
| audioplayers (+ flame_audio) | Yaygın, olgun | Platformun yerel oynatıcılarını kullanır, format desteği platforma bağlı; hızlı ve üst üste efektler için ayrı bir havuz (AudioPool) gerekir |
| just_audio | Müzik ve uzun ses için güçlü (kesintisiz çalma, ses oturumu yönetimi) | Uzun medya için tasarlanmış; çok sayıda kısa efekt için uygun değil |

## Karar

flutter_soloud. Efektler açılışta önceden yüklenir; `AudioService` arayüzü `ilim_audio` paketinde, testlerde sahte uygulama. Titreşim için Flutter'ın `HapticFeedback` sınıfı. iOS'ta oturum kategorisi **Ambient** hedeflenir; paketin varsayılanı belgelerde açık olmadığından gerçek cihazda sessiz anahtarı testi yapılır.

## Sonuçlar

- Ses kapalıyken veya motor başlatılamazsa uygulama sessiz çalışmaya devam eder (hata ekranı yok).
- Ses varlıkları < 2 MB; lisanslar `design/LISANSLAR.md`.

## Not (A6, 2026-12-17)

Uygulama ayrıntıları ve değişen noktalar ADR 0018'dedir: ses oturumunun tek sahibi `AudioSessionManager`'dır (iOS'ta flutter_soloud oturumu etkinleştirmez ve kategori ayarlamaz, bu yüzden ambient'i yönetici ayarlar; Android'de ses odağı istenmez); flutter_soloud'un `http` bağımlılığı için dar bir geçişli denetim istisnası vardır; ses biçimleri WAV/MP3'tür (Xiph kitaplıkları kapalı). Ses varlıkları hedefi: efektler < 1 MB, toplam < 2 MB.
