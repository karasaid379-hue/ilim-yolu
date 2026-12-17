---
name: puanlama-motoru
description: İlim Yolu puanlama (v2), seri bonusu ve x2–x6 rozeti, eksi puan, bar kapasitesi, taşma, yıldız eşikleri, modlar ve okuma süresi kuralları; formüller, yaş ön ayarları ve birim test vakaları. Puan hesabı, Round/Score sınıfları, süre barı, puan barı, seri rozeti, sonuç ekranı, sıralama puanı veya sunucuda yeniden puanlama yazarken kullan.
---

# Puanlama motoru (v2)

Kaynak doküman: `docs/03-puanlama-ve-siralama.md` (araştırma: `docs/arastirma/`). Ortak test vektörleri (tek kaynak): `packages/ilim_core/test/fixtures/scoring_v2_vectors.json`. Kod: `ScoringPolicy`, `StreakRules`, `ScoreBarGeometry`, `RoundSummary` (`ilim_core`).

**v2 düzeltmesi (2026-12-15), `scoring_version` 2 kalır:** süresizde her doğru 100; iki şıklı soruda ceza 0; tur sırasında ekrandaki sayı toplam puan; okuma süresi `clamp(karakter × 100 ms, 3 sn, 20 sn)`. İlk puanlanmış kayıttan sonraki her formül değişikliği v3 olur.

## Formül

```
B = 100 (kolay, orta, zor, karışık hepsinde)   T = 10 sn hız ölçeği (her modda)   g = 1 sn tolerans
s = 0,03 seri adımı   K = 5 seri tavanı (tüm yaşlarda)
f(t)  = 1 − clamp((t − g) / (T − g), 0, 1)          hız çarpanı
P     = B × (c + (1 − c) × f(t)), yarım yukarı      klasik ve rahat modda doğru cevabın puanı
P     = 100                                          süresiz modda her doğru cevap
bonus = 3 × min(k − 1, 5)                            seri bonusu; k: bu cevap dahil art arda doğru
Yanlış: 0; eksi puan açıksa ceza 3 şıkta 50, 4 şıkta 33, 2 şıkta 0. Süre doldu: 0, ceza yok. İkisinde de seri sıfırlanır.
Ham puan = Σ P − Σ ceza (eksi olabilir)   penaltyPoints = Σ ceza (bilgi amaçlı, ikinci kez çıkarılmaz)
Toplam = max(0, ham puan + seri bonusu)   overflow = max(0, toplam − kapasite)
```

Tam sayı biçimi (uygulama ve Dal 2 sunucusu bunu kullanır; kayan nokta yok):

```
c = 80 veya 60 (yüzde)   x = clamp(t_ms − 1000, 0, 9000)
P = (c × 9000 + (100 − c) × (9000 − x) + 4500) ~/ 9000
ceza = (200 + (n − 1)) ~/ (2 × (n − 1)), n ≥ 3 şık; n = 2 → 0
```

| Ön ayar | c (garanti payı) | Okuma süresi |
|---|---|---|
| 10 yaş ve altı | 0,8 | her soruda, her modda (süresiz dahil) |
| 11 yaş ve üstü | 0,6 | yalnız sesli okuma açıkken (A4'te motor yok, açılmaz) |

Okuma süresi `clamp(karakter × 100 ms, 3 sn, 20 sn)` (`ReadingTimePolicy`, ADR 0017); "Hazırım" ya da sesli okumanın bitişi erken bitirir. Okuma puana girmez.

- Modlar: klasik (10 sn), rahat (20 sn), süresiz. Klasik ve rahatta hız ölçeği 10 sn; rahatta 10–20 sn arasındaki doğru cevap `c × 100` alır (bilinçli). Süresizde hız ölçeği yok, her doğru cevap 100 (`UntimedRule.flatBase`).
- t, cevap evresinin başından monotonik saatle (`MonotonicElapsed`) ölçülür; geri sayım, okuma evresi, ara verme ve donma t'ye dahil değildir. Cevap `0 ≤ t ≤ L` aralığında kabul edilir (`t = L` oyuncu lehine); `t > L` iken önce süre dolması işlenir, dokunuş reddedilir.
- Seri rozeti: k = 2…6 için x2…x6; k > 6'da x6 kalır. Yüzde hiçbir ekranda gösterilmez.
- **Bar kapasitesi** = soru sayısı × 100. Doluluk = toplam / kapasite; %100'ü geçerse taşma hâli. En yüksek toplam `100n + Σ 3·min(k − 1, 5)` (n ≥ 5 için `115n − 45`; n = 1…5: 100, 203, 309, 418, 530) yalnızca test içindir, ekranda gösterilmez.
- Tur sırasında ekrandaki sayı **toplam puandır** (her zaman ≥ 0); bonus damlası bara değince sayı da artar, "+91" yükselmesi yalnız ham puan artışıdır. Bar katmanları: `visibleRaw = min(max(0, ham), toplam)`, `visibleBonus = toplam − visibleRaw`. Kayıtta ham puan eksi saklanabilir.
- Yıldızlar: toplam / kapasite %30, %60, %80 (tam sayı karşılaştırması, `ScoreBarGeometry.stars`).
- Her tur kendi puanlama ayarını saklar (`scoring_version`, `guarantee_percent`, `penalty_enabled`, `streak_step`, `streak_cap`); Dal 2 sunucusu yaş bandından değil bu alanlardan yeniden puanlar.
- Sıralamaya klasik ve rahat turlar girer; süresiz ve yanlış tekrarı turları sıralamaya ve genel puana girmez. En hızlı: 10 soruluk, klasik, ara verilmemiş, en az 8 doğrulu tur (`RoundRules`).

## Zorunlu birim testleri

1. Örnek A (c = 0,6, cezasız): 3,0 sn doğru (91), 5,5 sn doğru x2 (80+3), 2,0 sn doğru x3 (96+6), yanlış (0), 8,0 sn doğru (69), 1,0 sn doğru x2 (100+3), 4,0 sn doğru x3 (87+6), süre doldu (0), 6,0 sn doğru (78), 2,5 sn doğru x2 (93+3) → **ham 694, seri 21, toplam 715**; bar %71,5.
2. Örnek B: aynı dizi c = 0,8 → ham 747, seri 21, toplam 768.
3. Örnek C: 10 soru hepsi ≤ 1 sn doğru → 1.000 + 105 = 1.105, taşma hâli açık.
4. t ≤ 1 sn → 100. t = 10 sn → 60 (c = 0,6) / 80 (c = 0,8). c = 0,8'de 1226 ms → 99. Rahat modda t = 15 sn doğru → 60 / 80; tam 20000 ms (L) kabul. Süresizde 30 sn doğru → 100.
5. Seri tablosu: k = 1…8 için bonus 0, 3, 6, 9, 12, 15, 15, 15; rozet –, x2…x6, x6, x6.
6. Kapasite ve en yüksek toplam tablosu: n = 1…5 ve 10–50 soru (`docs/03-puanlama-ve-siralama.md`).
7. Eksi puan: 4 şıkta −33, 3 şıkta −50, 2 şıkta 0; toplam negatife düşmez. Ham −20 + bonus 15 → ekranda 0 (katmanlar 0/0); ham −40 + bonus 60 → 0/20.
8. Aynı girdiyle uygulama ve sunucu (Dal 2) aynı puanı üretir (paylaşılan paket, ortak test vektörleri).

## Yapma

- Puanı arayüz katmanında hesaplama; `ilim_core` içindeki saf fonksiyonu çağır.
- Ekranda "/ en yüksek puan", yüzde veya seri yüzdesi gösterme.
- Sunucuya puan gönderme (Dal 2): yalnızca cevaplar ve süreler gider, puanı sunucu hesaplar.
