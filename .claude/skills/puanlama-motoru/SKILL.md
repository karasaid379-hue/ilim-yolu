---
name: puanlama-motoru
description: İlim Yolu puanlama (v2), seri bonusu ve x2–x6 rozeti, eksi puan, bar kapasitesi, taşma, yıldız eşikleri, modlar ve okuma süresi kuralları; formüller, yaş ön ayarları ve birim test vakaları. Puan hesabı, Round/Score sınıfları, süre barı, puan barı, seri rozeti, sonuç ekranı, sıralama puanı veya sunucuda yeniden puanlama yazarken kullan.
---

# Puanlama motoru (v2)

Kaynak doküman: `docs/03-puanlama-ve-siralama.md` (araştırma: `docs/arastirma/`).

## Formül

```
B = 100 (kolay, orta, zor, karışık hepsinde)   T = 10 sn hız ölçeği (her modda)   g = 1 sn tolerans
s = 0,03 seri adımı   K = 5 seri tavanı (tüm yaşlarda)
f(t)  = 1 − clamp((t − g) / (T − g), 0, 1)          hız çarpanı
P     = round(B × (c + (1 − c) × f(t)))              doğru cevabın ham puanı
bonus = 3 × min(k − 1, 5)                            seri bonusu; k: bu cevap dahil art arda doğru
Yanlış: 0; eksi puan açıksa −round(B / (şık sayısı − 1)). Süre doldu: 0. İkisinde de seri sıfırlanır.
Toplam = max(0, ham puan + seri bonusu)
```

| Ön ayar | c (garanti payı) | Okuma süresi |
|---|---|---|
| 10 yaş ve altı | 0,8 | 2,5 sn (sesli okuma açıksa okuma bitene kadar) |
| 11 yaş ve üstü | 0,6 | yok |

- Modlar: klasik (10 sn), rahat (20 sn), süresiz. Mod yalnızca cevap süresini değiştirir; 10. saniyeden sonraki doğru cevap `c × 100` alır.
- t, şıkların dokunulabilir olduğu kareden itibaren `Stopwatch` ile ölçülür. Giriş animasyonu ve okuma süresi t'ye dahil değildir.
- Seri rozeti: k = 2…6 için x2…x6; k > 6'da x6 kalır. Yüzde hiçbir ekranda gösterilmez.
- **Bar kapasitesi** = soru sayısı × 100. Doluluk = toplam / kapasite; %100'ü geçerse taşma hâli. En yüksek toplam `115 × n − 45` (n ≥ 5) yalnızca test içindir, ekranda gösterilmez.
- Tur sırasında sayı olarak yalnızca **ham puan** görünür; seri bonusu bara damla olarak iner. Toplam sonuç ekranında açıklanır.
- Yıldızlar: toplam / kapasite %30, %60, %80.
- Sıralamaya klasik ve rahat turlar girer; süresiz ve yanlış tekrarı turları girmez. En hızlı: yalnızca 10 soruluk klasik tur.

## Zorunlu birim testleri

1. Örnek A (c = 0,6, cezasız): 3,0 sn doğru (91), 5,5 sn doğru x2 (80+3), 2,0 sn doğru x3 (96+6), yanlış (0), 8,0 sn doğru (69), 1,0 sn doğru x2 (100+3), 4,0 sn doğru x3 (87+6), süre doldu (0), 6,0 sn doğru (78), 2,5 sn doğru x2 (93+3) → **ham 694, seri 21, toplam 715**; bar %71,5.
2. Örnek B: aynı dizi c = 0,8 → ham 747, seri 21, toplam 768.
3. Örnek C: 10 soru hepsi ≤ 1 sn doğru → 1.000 + 105 = 1.105, taşma hâli açık.
4. t ≤ 1 sn → 100. t = 10 sn → 60 (c = 0,6) / 80 (c = 0,8). Rahat modda t = 15 sn doğru → 60 / 80.
5. Seri tablosu: k = 1…8 için bonus 0, 3, 6, 9, 12, 15, 15, 15; rozet –, x2…x6, x6, x6.
6. Kapasite ve en yüksek toplam tablosu: 10–50 soru (`docs/03-puanlama-ve-siralama.md`).
7. Eksi puan: 4 şıkta −33; toplam negatife düşmez.
8. Aynı girdiyle uygulama ve sunucu (Dal 2) aynı puanı üretir (paylaşılan paket, ortak test vektörleri).

## Yapma

- Puanı arayüz katmanında hesaplama; `ilim_core` içindeki saf fonksiyonu çağır.
- Ekranda "/ en yüksek puan", yüzde veya seri yüzdesi gösterme.
- Sunucuya puan gönderme (Dal 2): yalnızca cevaplar ve süreler gider, puanı sunucu hesaplar.
