# Puanlama, sıralama, hile önleme ve senkron

Kaynak: `docs/arastirma/Puanlama sıralama yapay zekâ ve ses.md` (kaynaklı araştırma raporu). Buradaki değerler deneme oyunlarıyla kalibre edilir; değişiklikler `PROGRESS.md` kararlar günlüğüne yazılır.

**Puanlama v2 (2026-12-13):** Her soru en fazla 100 puan (zorluktan bağımsız), seri bonusu adım başına %3 ve en çok 5 adım, x2…x6 seri rozeti, bar kapasitesi ve taşma. v1 değerleri (100/150/200 taban puan, %10 seri adımı, yaşa göre seri tavanı, "tam puan" göstergesi) kaldırıldı.

**v2 düzeltmesi (2026-12-15):** Henüz puanlanmış kayıt olmadığı için sürüm 2 kalır (`scoring_version = 2`).
- Süresiz modda her doğru cevap 100 puan alır; hız ölçeği yoktur.
- İki şıklı soruda ceza yoktur (3 şıkta −50, 4 şıkta −33).
- Tur sırasında ekrandaki sayı **toplam puandır** (ham puan + seri bonusu, en az 0). 2026-12-13'teki "tur sırasında yalnız ham puan" kuralının yerine geçer.
- Okuma süresi sabit 2,5 sn değildir: `clamp(karakter × 100 ms, 3 sn, 20 sn)` (`docs/02-oyun-akisi.md` §4, ADR 0017).

## 1. İlkeler

- Puanın çoğu **doğruluktan**, bir kısmı **hızdan** gelir. Hız ayrıca "En hızlı" tablosunda ödüllendirilir.
- Her soru en fazla **100 puan**; kolay, orta, zor ve karışık aynıdır. Zorluklar sıralamada ayrı tablolardır.
- Seri bonusu küçüktür (soru başına en çok +15) ve hızdan bağımsızdır.
- Ekranda yüzde ve "en yüksek puan" görünmez; seri yalnızca **x2, x3 … x6** rozetiyle ilerler.
- Çocuk asla negatif puan görmez; eksi puan varsayılan kapalıdır.
- Formül tek yerde (`ilim_core`) yaşar; uygulama ve sunucu aynı kodu çalıştırır.

## 2. Formül

```
B = 100 (her zorlukta)     T = 10 sn hız ölçeği (klasik ve rahat modda)     g = 1 sn tolerans
s = 0,03 seri adımı        K = 5 seri tavanı (tüm yaşlarda)
f(t)  = 1 − clamp((t − g) / (T − g), 0, 1)
P     = B × (c + (1 − c) × f(t)), yarım yukarı yuvarlanır     klasik ve rahat modda doğru cevabın puanı
P     = 100                                                  süresiz modda her doğru cevap (hız ölçeği yok)
bonus = round(B × s × min(k − 1, K)) = 3 × min(k − 1, 5)      seri bonusu; k = bu cevap dahil art arda doğru
Yanlış = 0; eksi puan açıksa ceza 3 şıkta 50, 4 şıkta 33, 2 şıkta 0  ·  Süre doldu = 0 (ceza yok)  ·  ikisinde seri sıfırlanır
Ham puan = Σ P − Σ ceza (eksi olabilir)     Seri bonusu = Σ bonus     Toplam = max(0, ham puan + seri bonusu)
```

**Tam sayı aritmetiği.** Hesap kayan nokta kullanmaz; uygulama ve Dal 2 sunucusu aynı girdiyle aynı puanı bu biçimle üretir (`ScoringPolicy`, `ilim_core`):

```
c    = garanti payı, yüzde (80 veya 60)        x = clamp(t_ms − 1000, 0, 9000)
P    = (c × 9000 + (100 − c) × (9000 − x) + 4500) ~/ 9000        ~/ tam sayı bölmesi; + 4500 yarım yukarı yuvarlar
ceza = (200 + (n − 1)) ~/ (2 × (n − 1))   n = şık sayısı ≥ 3 (3 şık 50, 4 şık 33); n = 2 → 0
```

Ortak test vektörleri tek kaynaktır: `packages/ilim_core/test/fixtures/scoring_v2_vectors.json`. Dal 2 sunucusu aynı dosyayı kullanır.

| Ön ayar | c (garanti payı) | Okuma süresi | Eksi puan seçeneği |
|---|---|---|---|
| 10 yaş ve altı | 0,8 | her soruda, her modda (süresiz dahil) | gizli |
| 11–12 yaş | 0,6 | yalnız sesli okuma açıkken | gizli |
| 13 yaş ve üstü | 0,6 | yalnız sesli okuma açıkken | var (varsayılan kapalı, "pas" düğmesiyle) |

Okuma süresi `clamp(karakter × 100 ms, 3 sn, 20 sn)`dir (`ReadingTimePolicy`). Okuma evresinde puan saati çalışmaz. A4'te sesli okuma motoru yoktur; bu yüzden 11 yaş ve üstünde okuma evresi açılmaz. Ayrıntı: `docs/02-oyun-akisi.md` §4, ADR 0017.

`t`, cevap evresinin başından (şıklar dokunulabilir olunca) monotonik saatle ölçülür; geri sayım, okuma evresi, ara verme ve donma süreleri sayılmaz. Cevap `0 ≤ t ≤ L` aralığında kabul edilir (L: modun süresi; `t = L` oyuncu lehine).

**Modlar ve süre:** Klasik 10 sn, Rahat 20 sn, Süresiz. Klasik ve rahat modda hız puanı 10 saniyelik ölçeğe göre hesaplanır. Rahat modda 10. ile 20. saniye arasında verilen doğru cevap `c × 100` alır; bu bilinçli bir karardır: rahat mod düşünmeye süre verir, daha uzun süre seçmek ek hız puanı kazandırmaz. Süresiz modda hız ölçeği yoktur; her doğru cevap 100 alır (`UntimedRule.flatBase`). Süresiz turlar sıralamaya ve genel puana girmez (§3, §4).

### Seri

| Art arda doğru (k) | 1 | 2 | 3 | 4 | 5 | 6 ve sonrası |
|---|---|---|---|---|---|---|
| Rozet | – | x2 | x3 | x4 | x5 | x6 |
| Bonus | 0 | +3 | +6 | +9 | +12 | +15 |

Rozet x6'da kalır (seri sürse de bonus artmaz, rozet "en yüksek seri" efektiyle parlar). Yanlış veya süre dolunca rozet söner. Yüzde değeri hiçbir ekranda gösterilmez.

### Hız tablosu (B = 100)

| Cevap süresi | c = 0,6 | c = 0,8 |
|---|---|---|
| ≤ 1 sn | 100 | 100 |
| 2 sn | 96 | 98 |
| 3 sn | 91 | 96 |
| 5 sn | 82 | 91 |
| 8 sn | 69 | 84 |
| 10 sn ve sonrası (rahat modda) | 60 | 80 |
| Yanlış / süre doldu | 0 | 0 |

### Birim test örnekleri (zorunlu)

- **Örnek A** (11 yaş ve üstü, c = 0,6, 10 soru, cezasız): 3,0 sn doğru → 91 · 5,5 sn doğru (x2) → 80 + 3 · 2,0 sn doğru (x3) → 96 + 6 · yanlış → 0 · 8,0 sn doğru → 69 · 1,0 sn doğru (x2) → 100 + 3 · 4,0 sn doğru (x3) → 87 + 6 · süre doldu → 0 · 6,0 sn doğru → 78 · 2,5 sn doğru (x2) → 93 + 3. **Ham puan 694, seri bonusu 21, toplam 715**; 8 doğru, 1 yanlış, 1 boş, en uzun seri 3; bar %71,5 dolu (2 yıldız).
- **Örnek B** (10 yaş ve altı, c = 0,8, aynı dizi): ham puan 747, seri bonusu 21, toplam 768.
- **Örnek C** (taşma): 10 soru, hepsi ≤ 1 sn doğru → ham puan 1.000 + seri bonusu 105 = **1.105**; bar %110,5 (taşma hâli).

## 3. Bar kapasitesi ve gösterim

- **Bar kapasitesi = soru sayısı × 100** (tur, bankada yeterli soru olmadığı için daha az soruyla başladıysa gerçek soru sayısı). 10 soruda 1.000.
- **Doluluk = toplam / kapasite** (toplam = `max(0, ham puan + seri bonusu)`). Ham puan tema renginde sıvı gibi dolar; seri bonusu, seri rozetinden kopan bir damla olarak bara düşer ve sıvının üstünde altın bir katman oluşturur.
- **Görünen katmanlar:** `visibleRaw = min(max(0, ham puan), toplam)`, `visibleBonus = toplam − visibleRaw` (her zaman ≥ 0); ikisinin toplamı her durumda toplama eşittir. Ham −20 + bonus 15 → toplam 0, iki katman da 0; ham −40 + bonus 60 → 0 / 20 (`ScoreBarGeometry`).
- **Tam dolum ve taşma:** Toplam kapasiteye ulaşınca bar uçtan uca dolar (barda boşluk ya da ayrılmış taşma payı bırakılmaz). Tur sürer; kapasiteyi aşan puan ve seri bonusları aynı barda birikir; bar yeniden dolmaz, dönüşen bölüm aşan puanın kapasiteye oranı kadardır (10 soruda en çok %10,5). Barın rengi sağ uçtan sola orantılı dönüşür (sol taraf aynı kalır), her ek puanda uçtan yıldızlar saçılır ve bar parlar; hareketi azalt açıkken durağan ışıma ve "Taştı" etiketi.
- **Tur sırasında** ekrandaki sayı **toplam puandır** (her zaman ≥ 0); böylece sayı ile barın dolumu tutar. Bonus damlası bara değince sayı da artar. Doğru cevaptaki "+91" yükselmesi yalnızca ham puan artışını gösterir. "/ en yüksek puan" ve yüzde yoktur. Kayıtta ham puan eksi olarak saklanabilir.
- **Sonuç ekranında** önce ham puan sayılır, sonra seri bonusu damlaları eklenir ve **toplam** gösterilir (ör. "Ham puan 694 · Seri bonusu +21 · Toplam 715"). Taştıysa "Bar taştı!" kutlaması. Yüzde ve en yüksek puan burada da gösterilmez.
- **Yıldızlar:** `toplam / kapasite` oranı %30, %60 ve %80'e ulaşınca 1, 2 ve 3 yıldız. Tam sayıyla karşılaştırılır (`ScoreBarGeometry.stars`); `RoundSummary.stars` buradan gelir.
- **Genel puan:** Tur toplamı genel puana eklenir (sonuç ekranında animasyonla). Süresiz turlar ve yanlış tekrarı turları genel puana ve sıralamaya eklenmez.

En yüksek toplam (bilgi ve test için; ekranda gösterilmez): `100n + Σ 3 · min(k − 1, 5)` (k = 1…n). n ≥ 5 için bu `115n − 45`'e eşittir; daha küçük turlarda n = 1…5 için 100, 203, 309, 418, 530.

| Soru sayısı | 10 | 15 | 20 | 30 | 40 | 50 |
|---|---|---|---|---|---|---|
| Bar kapasitesi | 1.000 | 1.500 | 2.000 | 3.000 | 4.000 | 5.000 |
| En yüksek toplam | 1.105 | 1.680 | 2.255 | 3.405 | 4.555 | 5.705 |
| En büyük taşma | %10,5 | %12,0 | %12,8 | %13,5 | %13,9 | %14,1 |

## 4. Sıralamalar

### 4.1 Bu cihaz (Dal 1)

Kuralların tek yeri `ilim_core`'daki `RoundRules`, `ScoreBoard` ve `FastestBoard`'dur; depo SQL'i aynı sonucu verir (eşdeğerlik testleri).

- **Genel ve haftalık puan:** uygun turların (`countsTowardScore`: klasik ya da rahat, tekrar değil) `totalScore` toplamı. Süresiz turlar, yanlış tekrarı turları ve yarım turlar girmez; geçmiş bütün tamamlanmış turları gösterir.
- **Puan tablosu:** profil başına toplam; eşit puan aynı sırayı paylaşır. Hafta İstanbul haftasıdır (Pazartesi 00:00, sabit UTC+3).
- **Filtreler:** dönem, konu grubu (çoklu seçim: seçili gruplardan herhangi birine ait cevapların payları toplanır, "En hızlı"da seçili gruplardaki doğruların ortancası alınır; boş seçim = Tümü), zorluk (tümü, kolay, orta, zor, karışık). Konu ve kolay/orta/zor **cevap** bazlıdır: tur başına `max(0, Σ answerShare)`, `answerShare = points + bonus` (`points` zaten nettir, ceza ikinci kez çıkarılmaz). "Karışık" yalnız zorluk ayarı Karışık olan turları sayar. Sıfırlama tur başına olduğundan konu tablolarının toplamı genel puanı aşabilir.
- **En hızlı:** uygunluk turun tamamına bakar: 10 soru, klasik mod, ara verilmemiş, tekrar değil, en az 8 doğru. Ölçüler filtreye uyan doğru cevaplardan gelir; **en az 2** yoksa tur o tabloda yoktur. Sıra: doğru sayısı çok olan, sonra doğru cevapların **ortanca** süresi düşük olan, sonra daha eski tarih, sonra `runId`. Profil başına en iyi tur gösterilir.

### 4.2 Herkes (Dal 2)

- **Haftalık puan tablosu (ana tablo):** hücre = (hafta, yaş bandı, konu veya "genel", zorluk: kolay | orta | zor | karışık). Zorlukların birleştirildiği bir "tümü" tablosu yoktur: her soru aynı puanı verdiği için kolay sorularla puan toplamak avantaj sağlamasın. Fidan bandı küresel tabloya girmez.
- **En hızlı:** yalnızca sunucunun soru setini verdiği ve süreyi ölçtüğü çevrimiçi "hız turları"; ≥ 8/10 doğru; ortanca süre. Önceki rekordan %25'ten fazla iyileşme yeniden doğrulama kuyruğuna gider. Soru ortalama süresinin %10'undan kısa cevaplar "tahmin" sayılır ve turu uygunsuz yapar.
- **Tüm zamanlar (beceri):** ham toplam zamanı ödüllendirir; onun yerine temkinli beceri:
  - Seçenek A (önerilen): soru bazlı Elo. Oyuncu θ ve soru zorluğu β; beklenen başarı `E = 1 / (1 + 10^((β − θ)/400))`; cevap sonrası `θ ← θ + K_o (S − E)`, `β ← β − K_s (S − E)`. Görüntülenen değer güven aralığının alt sınırı.
  - Seçenek B (basit): doğruluk için Wilson alt sınırı `(p̂ + z²/2n − z√(p̂(1−p̂)/n + z²/4n²)) / (1 + z²/n)`, z = 1,96; en az 200 cevap şartı.
- Sorgular: `(tablo anahtarı, değer DESC)` indeksi; `RANK()` ve `PERCENT_RANK()` ile "ilk %X" (yalnızca sıralama ekranında konum bilgisi; puan yüzdesi değildir); ilk 100 için önbellekli anlık görüntü.
- Görünen: otomatik takma ad, hazır avatar, değer. Gerçek isim, serbest metin yok.

## 5. Hile önleme (Dal 2)

| Tehdit | Önlem |
|---|---|
| İstemcinin puanı değiştirmesi | İstemci puan göndermez; sunucu cevap anahtarı, süreler ve turun kayıtlı puanlama ayarıyla (yaş bandından değil) yeniden puanlar |
| Aynı turu tekrar gönderme | Cihazda üretilen `run_id` (UUID) idempotency anahtarı, benzersiz kısıt |
| Soru setini önceden bilme | Hız turunda sunucu soru setini nonce ile verir, süreyi sunucu ölçer |
| Otomatik dokunma | Alt süre sınırı, tutarlılık kontrolleri, hız sınırı |
| Değiştirilmiş uygulama | Play Integrity / App Attest yalnızca sinyal; tek başına engelleme yok |
| Uzun süre çevrimdışı biriktirme | Çevrimdışı tur en çok 7 günlük ve hafta bitiminden sonra en çok 48 saat içinde gelirse haftalık puana sayılır; hız tablosuna hiç sayılmaz |
| Süresiz modda cevap arama | Süresiz ve tekrar turları sıralamaya girmez |

## 6. Senkron (Dal 1 → Dal 2)

1. Dal 1: tur bitince `rounds`, `round_answers` ve `outbox` kaydı tek işlemde yazılır. Aynı `run_id` ile yeniden yazmak yeni kayıt oluşturmaz; kayıt hatasında "Tekrar dene" aynı kimlikle yazar. `outbox.payload` sürüm numaralı JSON'dur (yük sürümü 2):
   - `run_id`, profil yerel kimliği, ayar (`config`: konular, zorluk, soru sayısı, `penalty`), `mode`, `source` (standard/review), `pack_version`, `started_at`, `finished_at`, `paused`;
   - turun puanlama ayarı: `scoring_version`, `guarantee_percent` (`c`), `penalty_enabled`, `streak_step` (3), `streak_cap` (5);
   - bilgi amaçlı `penalty_points` ve `average_response_ms`;
   - cevaplar: `idx`, `question_id`, `choice`, `reading_ms`, `answer_ms`.

   Yükte ad, yaş, seviye ve puan (ham, bonus, toplam) yoktur. Her tur kendi puanlama ayarını sakladığı için B2 sunucusu puanı yaş bandından değil bu alanlardan yeniden hesaplar. Yaş yerine yalnızca `c` yazılır; `guarantee_percent = 80` kullanıcının 10 yaş ve altında olduğunu ele verir (B1 ve B2 çocuk gizliliği denetimine not; `docs/09-gizlilik-ve-magaza.md` §1). Cevaplardaki `reading_ms` de yaşı dolaylı ele verir (10 yaş ve altında her soruda > 0). `penalty_points` ve `average_response_ms` istemcinin türettiği değerlerdir; sunucu bunlara güvenmez, cevaplardan yeniden hesaplar.

   **`scoring_version` kuralı:** 2026-12-15 düzeltmesi henüz puanlanmış kayıt yokken yapıldığı için sürüm 2 kaldı. İlk kayıttan sonraki her formül değişikliği yeni sürümdür (v3); sürüm her turla saklanır.
2. Dal 2: `OutboxReader` bekleyenleri okur → toplu gönderim → sunucu 200 döndürürse `sent_at` işaretlenir. Hata durumunda üstel geri çekilme.
3. "Herkes" tablosu: son indirilen anlık görüntü yerelde önbelleklenir, "son güncelleme" zamanıyla gösterilir.

## 7. SQL taslağı (PostgreSQL, Dal 2)

**Notlar (ADR 0021):**

- `week_start` sütununu veritabanı değil **sunucu kodu yazar:** hafta Dart'ta `IstanbulWeek.of(an)` ile (sabit UTC+3, Pazartesi 00:00; istemcideki A5 hesabıyla aynı kod) hesaplanıp sütuna yazılır (`date` sütununa Pazartesi'nin İstanbul takvim tarihi, yani `start + 3 sa` yazılır). SQL `date_trunc` ile hafta hesaplanmaz; okuma sorgusunda "bu hafta" da sunucunun hesapladığı değer **parametre** olarak verilir (`$3`).
- `weekly_scores` ve `fastest_runs` **türev tablolardır:** kaynak `rounds_raw` ve `round_answers_raw`'dır (B2); tabloları yalnız sunucu hesaplar ve yazar, istemci yazamaz, senkron modu yoktur. Hangi zamanın (`receivedAtUtc` ya da doğrulanmış `finishedAtUtc`) haftaya esas olacağı B2/B3'te seçilir (ADR 0021 §5).
- Aşağıdaki taslak biçimi gösterir; kesin şema B3'tedir. `account_id` yerine `playerId` (hesap içinde profil başına) kullanılıp kullanılmayacağı B1'de karara bağlanır (ADR 0021 §9).

```sql
CREATE TABLE weekly_scores (
  week_start date NOT NULL,
  age_band text NOT NULL,          -- filiz | genc | yetiskin
  topic text NOT NULL,             -- konu kimliği veya 'genel'
  difficulty text NOT NULL,        -- easy | medium | hard | mixed
  account_id uuid NOT NULL,
  points integer NOT NULL DEFAULT 0,  -- ham puan + seri bonusu
  rounds integer NOT NULL DEFAULT 0,
  PRIMARY KEY (week_start, age_band, topic, difficulty, account_id)
);
CREATE INDEX weekly_rank_idx ON weekly_scores (week_start, age_band, topic, difficulty, points DESC);

SELECT account_id, points,
       RANK() OVER w AS sira,
       PERCENT_RANK() OVER w AS yuzdelik
FROM weekly_scores
WHERE week_start = $3::date   -- sunucu IstanbulWeek.of(...) ile hesaplar (date_trunc kullanılmaz)
  AND age_band = $1 AND topic = 'genel' AND difficulty = $2
WINDOW w AS (ORDER BY points DESC)
ORDER BY points DESC
LIMIT 100;
```
