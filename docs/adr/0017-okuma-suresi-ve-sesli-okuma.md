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

## Ek (A6): ekran okuyucu ve gerçek sesli okuma

2026-12-17. A6 gerçek sesli okuma motorunu (ADR 0018) ve ekran okuyucu yardımını getirir. Yukarıdaki 1–8. maddeler geçerlidir; aşağıdakiler onlara eklenir ve 3., 4. ve 6. maddelerin A4'e özgü kısımlarını (motor yok, 11+ yaşta okuma evresi yok) A6'da geçersiz kılar.

1. **Ekran okuyucu açıkken (`MediaQuery.accessibleNavigation`) okuma evresi her yaşta açılır ve SÜRESİZdir.** Bayrak tur başında okunur ve tur boyunca sabit kalır (tur ortasında ekran okuyucu açılıp kapanınca evre değişmez). "Hazırım" düğmesi **cevap süresini başlatır**; süre bitimiyle ya da sesli okumanın bitişiyle kendiliğinden geçiş yoktur. Süre barı bu evrede çizilmez (yeri tutulur).
2. **Cevap modu DEĞİŞMEZ.** Klasik (10 sn), Rahat (20 sn) ve Süresiz seçimi kullanıcınındır; ekran okuyucu bunu sessizce değiştirmez ve "Süresiz önerilir" yönlendirmesi yapılmaz. Sıralama kuralı (A5) aynı kalır: yalnız Süresiz tur sıralama ve genel puan dışıdır; ekran okuyucu açıkken oynanan klasik ve rahat turlar sıralamaya girmeye devam eder, çünkü okuma evresi puana ve sıralamaya etki etmez. Yarışma ayarlarında ekran okuyucu açıkken bilgi satırı gösterilir ("Soruyu dilediğin kadar dinleyebilirsin; cevap süresi seçtiğin moda göre başlar. Süresiz mod sıralamaya girmez."); Süresiz seçilince "sıralamaya girmez" notu her durumda görünür. Süresiz mod bütün yaşlarda tur başlamadan önce seçilebilir (WCAG 2.2.1).
3. **Geri bildirimden sonra kendiliğinden geçiş yoktur.** Ekran okuyucu açıkken doğru/yanlış sonucu duyurulur ("Yanlış. Doğru cevap: …") ve "Sonraki soru" düğmesi görünür (son soruda "Turu bitir"); kullanıcı ona dokununca `RoundEngine.advance()` çağrılır. Cevap verilmeden (okuma ya da cevap evresinde) `advance()` soruyu atlamaz; art arda iki çağrıda yalnız bir soru ilerler ve düğme ilk dokunuştan sonra kilitlenir. Sonraki soruya geçilince erişilebilirlik odağı yeni sorunun kartına taşınır.
4. **Otomatik TTS kapalıdır** (sesli okuma tercihi açık olsa bile); ekran okuyucuyla iki sesin çakışmaması içindir. **Elle okuma düğmesi** ("Soruyu sesli oku" · "Okumayı durdur" · "Tekrar dinle") korunur ve otomatik okuma tercihinden bağımsızdır; düğme yalnız Türkçe cihaz üstü ses yoksa gizlenir. Düğmenin ekran okuyucuyla birlikte görünmesi tek bir bayrakla yönetilir (`readAloudButtonWithScreenReader`, varsayılan açık). TalkBack ve VoiceOver ile ses çakışması **gerçek cihazda doğrulanır** (`docs/arastirma/a6-ses-cihaz-olcumleri.md`); çakışma önlenemezse bayrak `false` yapılır ve ekran okuyucu açıkken uygulama TTS'i tamamen devre dışı kalır.
5. **`reading_ms` 10 dakikaya kırpılır** (`RoundController.maxRecordedReadingMs` = 600.000 ms): süresiz okuma dakikalarca sürebilir. Alan puanı etkilemez ve B2 sunucusu ona güvenmez.
6. **Puan formülü ve `scoring_version` değişmez.** Okuma süresi puana girmez; bu ek yalnız evrenin ne zaman açıldığını ve nasıl bittiğini belirler.
7. **İki ayrı koşul:** "otomatik sesli okuma" tercihi (Profil > Ses; 1–6 yaşta varsayılan açık, diğer yaşlarda kapalı; `read_aloud` NULL = yaş varsayılanı, kullanıcı değiştirince kalıcıdır) ile "erişilebilirlik için açılan okuma evresi" (ekran okuyucu) birbirinden bağımsızdır; biri diğerini açmaz ya da kapatmaz. Ekran okuyucu KAPALIYKEN: otomatik okuma etkinse okuma evresi açılır, soru ve şıklar sırayla okunur, okuma bitince ("Hazırım" ile de) cevap süresi başlar; otomatik okuma kapalıysa evre yalnız 3. maddedeki yaş kuralı gerektiriyorsa (10 yaş ve altı) açılır, 11+ yaşta açılmaz; her iki durumda elle okuma düğmesi vardır.
8. **Yaş farkı yoktur:** 7–10 yaş dahil bütün yaşlarda aynı kural geçerlidir; yaşa göre yalnız (a) ekran okuyucu kapalıyken okuma evresinin açılıp açılmayacağı ve (b) otomatik okumanın varsayılanı değişir.
9. **Okuma evresini yalnız doğal tamamlanma bitirir.** `QuestionReadAloud.speak` bir `ReadAloudResult` döndürür (`completed`, `cancelled`, `failed`); denetleyici `readAloudFinished()`'i YALNIZ `completed`'da çağırır. TTS hatası, ses kesintisi, kulaklığın çıkarılması ya da başka bir okumanın araya girmesi okuma evresini kendiliğinden bitirmez; evre "Hazırım" ya da süre ile sürer (cevap süresi kullanıcı fark etmeden başlamaz).
10. **Test:** `round_engine_assist_test` (okuma evresi ve `advance()`), `round_access_test` (gerçek okuyucu + denetleyici: hata, kesinti, geç iptal), `round_sound_screen_test`, `layout_test` ve `a11y_guidelines_test` (`docs/10-test-stratejisi.md`).
