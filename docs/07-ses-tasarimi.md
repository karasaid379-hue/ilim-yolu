# Ses tasarımı

Kural özeti: `.claude/skills/ses-tasarimi/SKILL.md`. Araştırma: `docs/arastirma/` (ses bölümü).

## İlkeler

1. **Az, kısa, yumuşak.** Ses, görseli destekler; tek başına bilgi taşımaz (her ses olayının görsel karşılığı vardır).
2. **Cezalandırmayan yanlış sesi.** Buzzer, alarm, gülme efekti yok; alçak ve kısa bir "bonk".
3. **Sessizlik de seçenek.** Arka plan sesi varsayılan kapalı; iOS'ta sessiz anahtarına uyulur.
4. **Dini hassasiyet.** Enstrümansız mod; Kur'an tilaveti, ezan, ilahi efekt olarak kullanılmaz.

## Olay tablosu

| Olay | Karakter | Süre | Göreli düzey | Titreşim |
|---|---|---|---|---|
| Başlat | Yükselen iki nota | ≤ 600 ms | 0 dB | hafif |
| Geri sayım 3, 2 | Kısa tık | ≤ 120 ms | −6 dB | – |
| Geri sayım 1 | Parlak tık | ≤ 150 ms | −4 dB | – |
| Doğru | Yukarı giden çan | ≤ 400 ms | −2 dB | hafif |
| Yanlış | Alçak, yumuşak "bonk" | ≤ 350 ms | −6 dB | – |
| Süre doldu | Nötr kısa ton | ≤ 300 ms | −6 dB | – |
| Seri x2 … x6 | Doğru sesinin üstüne kısa ışıltı; her seviyede bir perde yukarı (x6'da en parlak) | ≤ 500 ms | −3 dB | hafif (yalnızca x3 ve x6) |
| Bonus damlası bara indi | Yumuşak "plink" (su damlası) | ≤ 250 ms | −8 dB | – |
| Bar doldu (tur içinde bir kez) | Yumuşak, tok bir "dolum" çınlaması | ≤ 600 ms | −4 dB | orta |
| Bar taştı (tur içinde bir kez) | Kısa, parlak ışıltı yükselişi | ≤ 800 ms | −4 dB | orta |
| Yıldız yandı | Işıltı | ≤ 700 ms | −5 dB | – |
| Tur sonu | Kısa tebrik cıngılı (enstrümansız modda insan sesiyle "Tebrikler") | ≤ 1,5 sn | 0 dB | orta |
| Arka plan: Doğa | Rüzgâr, su, kuş (döngü, kesintisiz) | 60–120 sn | −18 dB | – |
| Arka plan: Yumuşak ton | Ambiyans pad (enstrümansız modda kapalı) | 60–120 sn | −20 dB | – |

Tekrar eden seslerde ±%5 perde, ±2 dB rastgele değişim.

## Kaynaklar ve lisans

| Kaynak | Lisans | Not |
|---|---|---|
| Kenney (kenney.nl) ses paketleri | CC0 | Atıf gerekmez; Kenney logosu kullanılmaz |
| ChipTone ile üretilen sesler | CC0 | Arayüz efektleri için ideal |
| Freesound | CC0 / CC BY / CC BY-NC | Yalnızca CC0 veya atıflı CC BY; NC kullanılmaz |
| Sonniss GDC paketleri | Telifsiz, atıfsız | Sesler tek başına yeniden dağıtılamaz; yapay zekâ eğitimi yasak |
| BBC Ses Efektleri | Ticari olmayan | Mağaza uygulamasında kullanılmaz |

Her dosya `design/LISANSLAR.md`'ye kaynak ve lisansla yazılır.

## Dosya hazırlığı

Mono, 44,1 kHz; başta ve sonda 2–10 ms fade; tepe −1 dBTP; efektler arası yükseklik eşitlenir. Kısa efektler WAV (veya Android OGG / iOS M4A); arka plan döngüleri sıkıştırılmış ve kesintisiz döngü noktalı. Toplam ses varlığı hedefi < 2 MB.

## Flutter

- **flutter_soloud** (Flutter'ın resmî ses tarifinde kullanılan düşük gecikmeli motor): efektler önceden yüklenir, arka plan döngüsü yumuşak geçişle başlar/biter.
- Titreşim: Flutter'ın yerleşik `HapticFeedback` sınıfı (`lightImpact`, `selectionClick`); ek paket gerekmez.
- iOS: ses oturumu **Ambient** (sessiz anahtarına uyar, başka uygulamanın müziğini kesmez). flutter_soloud'un iOS varsayılan kategorisi belgelenmemiştir; gerçek cihazda doğrulanır.
- Testlerde sahte `AudioService`.
