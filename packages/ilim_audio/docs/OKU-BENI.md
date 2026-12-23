# Ses dosyaları: okuma kılavuzu

Ses ekibi dosyaları `packages/ilim_audio/assets/sounds/` klasörüne koyar (bu kılavuz uygulama paketine girmesin diye asset klasörünün dışındadır). Klasördeki 21 dosya `tool/ses_uret.py` ile üretilmiştir (kaynaklar: `design/LISANSLAR.md`); cihazda henüz dinlenmedi. Bir dosya eksikse uygulama o sesi atlar (dosya başına bir geliştirici uyarısı, çökme olmaz).

Davranış ve ayar kuralları: `docs/07-ses-tasarimi.md`. Dosya adları ve olay özellikleri kodla birebir aynıdır (`SoundAssets`, `SoundEvent`); bu tablo değişirse kod ve test de değişir (test, her adın bu belgede geçtiğini ve süre/dB değerlerini denetler).

## Ses politikası (her ses için geçerli)

- **Az, kısa, yumuşak.** Ses görseli destekler, tek başına bilgi taşımaz.
- **Doğru:** kısa, hoş, yukarı giden bir çan. Ödül hissi verir, abartmaz.
- **Yanlış:** yumuşak ve alçak bir "bonk". **Cezalandırıcı DEĞİL**: buzzer, alarm, düşen/komik efekt ve gülme yok. Çocuğa "bir öğrenme fırsatı" hissi verir; doğrudan sonraki ses (doğru cevap bilgisi) görselle gelir.
- **Süre doldu:** nötr, kısa, yargısız bir ton (yanlışla aynı sıcaklıkta).
- **Düğme ve şık seçme:** tok, çok hafif dokunuş; sert başlangıç ve tiz yok, kulağı yormamalı. Varsayılan açıktır, Ses ekranından kapatılır.
- **Seri bonusu:** doğru sesinden **ayrı** bir sestir ve o bitince (340 ms) çalar. x2 "seriye bağlandı", x3 … x6 "üst üste doğru" sesidir; her seviye bir basamak yukarıdadır (dosyalar sabittir). Zaman çizgisi: `docs/07`.
- **Rozet kazanma:** özel bir başarı sesi; tur sonu cıngılından ayırt edilir ama aynı ailedendir.
- **Tur sonu:** kısa kutlama cıngılı.
- **Dini hassasiyet:** Kur'an tilaveti, ezan ve ilahi ses efekti olarak kullanılmaz. Enstrümansız mod ertelenmiştir (karar bekliyor); sesler dinlenince kararlaştırılır. Bu yüzden efektler mümkün olduğunca çalgı sesi taşımayan (su damlası, çan benzeri sentez, tık) karakterde tutulursa ileride ayrı bir alternatif dosya gerekmeyebilir.

## Efekt dosyaları

Biçim **WAV**. Dosya adı küçük harf ASCII ve `_`. Düzey sütunu, olayın göreli düzeyidir (dosyalar kendi içinde dengelenir; uygulama bu dB değerini ayrıca uygular, bu yüzden dosyayı o düzeye göre **küçültmeyin**: hepsini aynı algılanan yüksekliğe getirip tepeyi −1 dBTP yapın).

| Dosya | Olay | Karakter | En uzun süre | Düzey |
|---|---|---|---|---|
| `start.wav` | Başlat | Yükselen iki nota, yumuşak | ≤ 600 ms | 0 dB |
| `countdown_tick.wav` | Geri sayım 3, 2 | Kısa tık | ≤ 120 ms | −6 dB |
| `countdown_last.wav` | Geri sayım 1 | Parlak tık | ≤ 150 ms | −4 dB |
| `correct.wav` | Doğru | İki notalı, sıcak "din-don" | ≤ 400 ms | −2 dB |
| `wrong.wav` | Yanlış | Alçak, yumuşak "bonk"; cezalandırıcı değil | ≤ 350 ms | −6 dB |
| `time_up.wav` | Süre doldu | Nötr kısa ton | ≤ 300 ms | −6 dB |
| `streak_x2.wav` | Seri x2 | "Seriye bağlandı": iki nota kayarak birleşir | ≤ 500 ms | −5 dB |
| `streak_x3.wav` | Seri x3 | "Üst üste doğru": yükselen üç nota | ≤ 500 ms | −5 dB |
| `streak_x4.wav` | Seri x4 | Aynı dizi, bir basamak yukarı | ≤ 500 ms | −5 dB |
| `streak_x5.wav` | Seri x5 | Bir basamak daha yukarı | ≤ 500 ms | −5 dB |
| `streak_x6.wav` | Seri x6 | En yüksek basamak | ≤ 500 ms | −5 dB |
| `bonus_drop_landed.wav` | Bonus damlası bara indi | Yumuşak "plink" (su damlası) | ≤ 250 ms | −8 dB |
| `bar_filled.wav` | Bar doldu (turda bir kez) | Yumuşak, tok dolum çınlaması | ≤ 600 ms | −4 dB |
| `bar_overflowed.wav` | Bar taştı (turda bir kez) | Kısa, parlak ışıltı yükselişi | ≤ 800 ms | −4 dB |
| `star_lit.wav` | Yıldız yandı | Işıltı | ≤ 700 ms | −5 dB |
| `round_end.wav` | Tur sonu | Kısa kutlama cıngılı | ≤ 1500 ms | 0 dB |
| `button_tap.wav` | Düğme dokunuşu | Tok, çok hafif dokunuş | ≤ 80 ms | −18 dB |
| `answer_select.wav` | Şık seçme | Tok, çok hafif dokunuş | ≤ 100 ms | −16 dB |
| `badge_earned.wav` | Rozet kazanma | Özel başarı sesi | ≤ 1000 ms | −2 dB |

Hangi olayın hangi ayara bağlı olduğu: `docs/07-ses-tasarimi.md` "Olay → ayar eşlemesi".

## Arka plan döngüleri (uygulama genelinde, varsayılan kapalı)

| Dosya (uzantı `.mp3` ya da `.wav`) | Seçenek | Karakter | Süre | Düzey |
|---|---|---|---|---|
| `background_nature` | Doğa | Kayıtlı deniz dalgası, uzakta rüzgâr ve kuş. **Enstrüman yok.** Sakin, tekdüze, ani olay (öten kuş çığlığı vb.) yok | 60–120 sn, kesintisiz döngü | −18 dB |
| `background_soft_tone` | Yumuşak ton | Sentezle üretilmiş ambiyans (pad); melodi ve ritim yok | 60–120 sn, kesintisiz döngü | −20 dB |

Döngü başı ile sonu arasında tık, boşluk ya da düzey sıçraması **olmamalı** (uygulama döngüyü sonsuza dek tekrarlar). Uygulama aynı adın `.mp3` uzantılısını önce, `.wav` uzantılısını sonra dener; yalnız birini koyun.

### Döngü biçimi: WAV mı MP3 mü?

| Biçim | 60 sn | 120 sn | Not |
|---|---|---|---|
| WAV 44,1 kHz mono 16 bit | ≈ 5,3 MB | ≈ 10,6 MB | Dikişsiz döngü garantidir ama **boyut bütçeyi aşar** (tüm ses varlığı hedefi < 2 MB) |
| WAV 22,05 kHz mono 16 bit, kısa döngü (15–20 sn) | ≈ 0,7–0,9 MB | – | Boyut kabul edilebilir; doğa için kısa döngü tekrarı fark edilebilir |
| MP3 64 kbps mono | ≈ 0,5 MB | ≈ 1 MB | Boyut uygun; **dikiş uyarısı aşağıda** |

**Uyarı (MP3 ve dikişsiz döngü):** MP3 kodlayıcılar dosyanın başına ve sonuna kısa bir sessizlik (kodlayıcı gecikmesi ve dolgusu) ekler ve çözücüler bunu her zaman atmaz. Döngü her turda dikişte duyulabilir bir tık ya da boşluk bırakabilir. Önlemler: (1) kaynağı döngü noktasında kendi içine **birkaç saniye çapraz geçişle** (sonu başına doğru erir) hazırlayın; (2) MP3'ü dikiş gizlenecek şekilde (ses akışı sürekli, dikiş yerinde sessizlik yok) kodlayın; (3) **cihazda** uzun süre dinleyip dikişi doğrulayın. Dikiş duyuluyorsa WAV 22,05 kHz kısa döngüye geçin. Karar ses ekibindedir; uygulama her iki biçimi de çalar.

## Teknik gereksinimler

- **Efektler: WAV**, mono, 44,1 kHz, 16 bit.
- Başta ve sonda **2–10 ms fade** (tık/çıtırtı olmasın).
- Tepe **−1 dBTP**; efektler arası algılanan yükseklik eşitlenir (her dosya kendi içinde dengelidir).
- **Boyut:** efektlerin toplamı hedef **< 1 MB** (en uzun süreler toplamı ≈ 9,5 sn × 88 KB/sn ≈ 0,83 MB; bu yüzden süre sınırlarını aşmayın). Tüm ses varlığı (efektler + iki döngü) hedef **< 2 MB**.
- Sessizlikle başlayan/biten dosya olmasın (ölü sessizlik gecikme gibi algılanır): sesin ilk örneği hemen başlar.
- Döngüler: yukarıdaki tablo. Baş ve son 2,5 sn'de yumuşakça kısılır; dikiş bu sakin ana gelir.
- Dosya adları değiştirilmez; yeni ses eklemek için önce kod tarafı (`SoundEvent`, `SoundAssets`) ve bu tablo güncellenir.

## Lisans

Kullanılabilir kaynaklar:

- **Kenney** ses paketleri: CC0.
- **ChipTone** ile üretilen sesler: CC0.
- **Freesound**: yalnız **CC0** ya da atıflı **CC BY**; atıf gerekiyorsa `design/LISANSLAR.md`'ye yazılır.
- **NC (ticari olmayan) lisanslı ses ve BBC ses efektleri KULLANILMAZ.**
- Yapay zekâ eğitimini yasaklayan paketler (ör. Sonniss) için koşulları `design/LISANSLAR.md`'ye yazmadan eklemeyin.

Her dosya `design/LISANSLAR.md` ses tablosuna **kaynak, lisans ve atıf** bilgisiyle yazılır (tabloda her dosya için bir satır hazırdır, "bekliyor" durumundadır).

## Kontrol listesi (dosyayı koymadan önce)

- [ ] Dosya adı tablodakiyle aynı (küçük harf ASCII, `_`) ve uzantı doğru (efekt `.wav`; döngü `.mp3` ya da `.wav`).
- [ ] Süre, tablodaki "en uzun süre"yi aşmıyor.
- [ ] Mono, 44,1 kHz, 16 bit; başta/sonda 2–10 ms fade; tepe −1 dBTP.
- [ ] Yanlış ve süre doldu sesi cezalandırıcı değil (buzzer, alarm, gülme yok).
- [ ] Efektler arası algılanan yükseklik dengeli.
- [ ] Döngülerde dikiş duyulmuyor (cihazda uzun süre dinlendi).
- [ ] Kur'an, ezan, ilahi ya da çalgı ağırlıklı müzik yok.
- [ ] Lisans CC0 ya da atıflı CC BY; `design/LISANSLAR.md` satırı dolduruldu.
- [ ] Toplam boyut hedefi (< 2 MB) korundu.
