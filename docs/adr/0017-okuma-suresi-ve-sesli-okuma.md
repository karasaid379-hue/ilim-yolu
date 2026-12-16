# 0017 · Okuma süresi ve sesli okuma

- **Durum:** Kabul
- **Tarih:** 2026-12-15
- **Aşama:** A4 (okuma evresi, sesli okuma arayüzü), A6 (gerçek sesli okuma motoru)

## Bağlam

2026-12-12 kararıyla 10 yaş ve altında her sorudan önce sabit 2,5 sn okuma süresi vardı. Sabit süre uzun sorularda yetmez, kısa sorularda gereksiz bekletir. Araştırma belgesi (`docs/arastirma/Puanlama sıralama yapay zekâ ve ses.md`) okumayı puan saatinden ayırmayı ve okuma süresini soru uzunluğuna bağlamayı önerir: `clamp(karakter × ms_per_char, 3 s, 20 s)`; Kahoot'un varsayımları kabaca karakter başına 74 ms'ye denk gelir. Belge, gerçek değerin kendi soru bankasından ve oyun testinden kalibre edilmesini de önerir.

A4 planında ayrıca soru kartında "Soruyu sesli oku" düğmesi vardır. Dal 1'de metin okuma paketi yoktur ve bu özellik sesli komutla (ADR 0016) ya da arayüz sesleriyle (ADR 0005) karıştırılmamalıdır.

## Seçenekler

| Seçenek | Artı | Eksi |
|---|---|---|
| Sabit 2,5 sn | Basit | Uzun soruda yetmez, kısa soruda gereksiz |
| **Uzunluğa bağlı süre, "Hazırım" ile erken geçiş** | Soru uzunluğuna uyar; hızlı okuyan beklemez | Karakter sayım yöntemi gerekir |
| Sesli okumayı A4'te bir platform paketiyle açmak | Hemen çalışır | Yeni yerel eklenti; her platformda cihaz üstü ve ağsız çalıştığı doğrulanmadı |

## Karar

1. **Süre:** `clamp(karakter × 100 ms, 3 sn, 20 sn)` (`ReadingTimePolicy`; tokenlar `motion.readingMin` 3000, `motion.readingMax` 20000). 100 ms, araştırmadaki yaklaşık 74 ms'den daha cömert bir başlangıç değeridir (kullanıcı kararı 2026-12-15); oyun testiyle kalibre edilebilir.
2. **Sayım:** soru metni ve bütün şıklar; boşluklar sayılmaz. Karakter Unicode grapheme kümesidir: Arapça harekeler, birleşik emojiler ve birleştirici işaretler ayrı sayılmaz; Türkçe İ ve ı tek karakterdir.
3. **Kime:** 10 yaş ve altında (1–3 yaş dahil) her soruda ve her modda, süresiz dahil. 11 yaş ve üstünde yalnızca sesli okuma açıkken (`readAloudEnabled`).
4. **Bitiş:** "Hazırım"a dokununca, sesli okuma bitince ya da süre dolunca cevap evresi başlar. Sesli okuma başlarsa evre en çok 20 sn sürer; okuma 20 sn'yi aşarsa ses durdurulur. Okuma evresinde puan saati çalışmaz; okuma süresi cevapta `reading_ms` olarak ayrıca saklanır ve puanı etkilemez.
5. **Üç ayrı ses kavramı ortak tip paylaşmaz:**
   - "Sesli oku" (`QuestionReadAloud`: `capabilities`, `speak`, `stop`): soruyu ve şıkları okur.
   - Sesli komut (`SpeechRecognizer`, ADR 0016): kullanıcının konuşmasını metne çevirir.
   - Efekt sesleri (`AudioService`, `ilim_audio`, ADR 0005): arayüz sesleri.
6. **A4'te sesli okuma yoktur:** üretimde `NoQuestionReadAloud` bağlanır. "Soruyu sesli oku" düğmesi gizlidir ve 11 yaş ve üstünde okuma evresi açılmaz. Gerçek motor A6'da gelir ve yalnızca cihaz üstünde, ağsız ve `tr-TR` destekliyse açılır (`ReadAloudPolicy`: `available`, `onDevice` ve `tr-TR`). Bu koşullar sağlanmazsa düğme gizli kalır. Soru metni cihazdan çıkmaz.
7. **Görünüm:** okuma evresi tuvalde yalnızca Oyun'da vardır (`Oyun-Soru`, `isRead`: "Önce soruyu oku" hapı ve boşalan çubuk). Cam ve Modern görünümü Oyun'dan türetilir: aynı düzen o temanın yüzeyi ve vurgu rengiyle çizilir (`IyReadingPill`). "Hazırım" düğmesi tuvalde yoktur, türetildi. İkisi de tasarım onayı bekliyor.
8. **`characters` paketi:** grapheme sayımı için `ilim_core`'a doğrudan bağımlılık olarak eklendi. Paket saf Dart'tır ve Flutter SDK zaten getirir. Bu, A4'ün "yeni paket yok" kuralının tek istisnasıdır: yeni yerel eklenti, ağ izni ya da çalışma zamanı servisi eklenmez.

## Sonuçlar

- 2026-12-12'deki sabit 2,5 sn kararının yerini alır; `docs/02`, `docs/03`, `docs/06`, `docs/10` ve tokenlar buna göre güncellendi.
- Kısa sorularda en az 3 sn okuma evresi vardır; "Hazırım" ile geçilir.
- A4'te 11 yaş ve üstünde okuma evresi yoktur; A6'da cihaz üstü motor bağlanınca açılır. Seçilecek paket ve izinler o aşamada bu kurala göre değerlendirilir; manifest izinleri `tool/sinir_kontrol.sh` ile denetlenir.
- Okuma süresi puan formülüne girmez; süre değerlerini değiştirmek `scoring_version`'ı değiştirmez. Geri dönüş: `ReadingTimePolicy` parametreleri (`msPerChar`, `minMs`, `maxMs`).
