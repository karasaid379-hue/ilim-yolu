# 0016 · Sesli komut: Dal 1'de paket yok, Dal 2'de gömülü motor

- **Durum:** Kabul
- **Tarih:** 2026-12-14
- **Aşama:** A3 (soyutlama), Dal 2 (gerçek tanıma)

## Bağlam

A3 planı Akıllı Rehber'e platformun konuşma tanıma servisiyle (`speech_to_text` gibi) sesli komut eklemeyi öngörüyordu. 13 yaş altında yalnızca cihaz üstü tanıma kullanılacak, ses cihazdan çıkmayacaktı.

A3 planlama incelemesinde şu görüldü: `speech_to_text` 7.5.0'da `onDevice: true` seçeneği Android'de cihaz üstü tanıyıcı yoksa uzak (sunucu tabanlı) tanıyıcıya sessizce düşebiliyor. Uygulama bunu güvenilir biçimde ayırt edemediği için "ses cihazdan çıkmaz" garantisi verilemiyor. Ayrıca sistem tanıyıcısı Android'de `INTERNET` ve `RECORD_AUDIO` izinlerini, iOS'ta konuşma tanıma iznini gerektirir. Dal 1'in ilkesi ağ izni olmamasıdır (CLAUDE.md, ilke 1 ve 3).

## Seçenekler

| Seçenek | Artı | Eksi |
|---|---|---|
| Sistem tanıyıcısı (`speech_to_text`), Dal 1'de | Hazır, küçük | Ses uzak sunucuya gidebilir; `INTERNET` izni Dal 1'e girer; çocuk gizliliği garantisi verilemez |
| Sistem tanıyıcısı yalnızca 13 yaş ve üstüne | Kısmen | Aynı izin sorunu; yaşa göre izin bildirimi mağazada ayrıştırılamaz |
| **Dal 1'de paket yok; motordan bağımsız soyutlama; Dal 2'de gömülü çevrimdışı motor** | Dal 1 izinsiz ve garantili; arayüz hazır | Dal 1 yayınında sesli komut yok |

## Karar

1. Dal 1'e `INTERNET` ve `RECORD_AUDIO` izni eklenmez, `speech_to_text` (ve başka bir konuşma tanıma paketi) kurulmaz.
2. A3'te yalnızca şunlar yapılır:
   - Rehber arayüzündeki mikrofon yeri ve dinleme durumu.
   - `VoicePolicy` (`ilim_core`): her yaşta yalnızca cihaz üstü motor; mikrofon yalnızca tanıyıcı çalışıyor, cihaz üstü, `tr-TR` destekli ve izin reddedilmemişse görünür. Sunucu tabanlı tanıma yolu yoktur ve ayarla açılamaz (2026-12-15 kullanıcı kararı).
   - Motordan bağımsız `SpeechRecognizer` arayüzü, testler için `FakeSpeechRecognizer`, üretim için `NoSpeechRecognizer`.
   - Yayında mikrofon gizli kalır.
3. `tool/sinir_kontrol.sh` uygulama manifestinde izin beyaz listesi denetler; `INTERNET` ve `RECORD_AUDIO` Dal 1'de yasaktır.
4. Gerçek çevrimdışı tr-TR tanıma Dal 2'de, sistem tanıyıcısına bağlı olmayan gömülü bir motorla (Sherpa-ONNX veya Vosk) `SpeechRecognizer` uygulaması olarak eklenir. Model boyutu, izin ve mağaza etkisi o aşamada değerlendirilir.

## Sonuçlar

- Dal 1 yayınının veri beyanında ses ve konuşma tanıma yoktur.
- Rehber metni yazarak tam çalışır; tanınan metin (Dal 2'de) alana yazılır ve kendiliğinden gönderilmez.
- Gizlilik metni iki madde olarak yazılır: "Uygulama sesi kaydetmez, saklamaz, göndermez" ve işletim sistemi tanıyıcısının davranışı (Dal 1'de kullanılmaz; Dal 2'de gömülü motor kullanıldığı için devreye girmez).
- Geri dönüş: ileride sistem tanıyıcısı istenirse yalnızca Dal 2'de, yeni bir ADR ile ve cihaz üstü garantisi doğrulanarak eklenir.
