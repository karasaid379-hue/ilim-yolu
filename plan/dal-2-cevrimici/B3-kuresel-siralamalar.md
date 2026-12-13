# B3 · Küresel sıralamalar

**Amaç:** "Herkes" sekmesinin dolması: haftalık puan, en hızlı ve tüm zamanlar beceri tablosu; yaş bandı, konu, tarz ve genel filtreler.

**Önkoşul:** B2.

**Model ve efor (otomatik, `/asama-yurut`):** Plan `planlayici-opus` (Opus · high) · Uygulama `uygulayici-sonnet-orta` (Sonnet · medium).

**İlgili skill'ler:** `puanlama-motoru`, `cocuk-gizliligi`.

## Kapsam

1. **Haftalık puan:** hücre = (hafta, yaş bandı, konu veya "genel", zorluk: `easy` | `medium` | `hard` | `mixed`). Zorlukları birleştiren "tümü" tablosu yoktur (her soru 100 puan olduğundan kolay sorularla puan toplanmasın diye). Sunucu her geçerli turda ilgili hücrelerin toplamını (ham puan + seri bonusu) upsert eder. Hafta: `date_trunc('week', zaman, 'Europe/Istanbul')`.
2. **En hızlı:** yalnızca sunucu zamanlı hız turları, en az 8/10 doğru; ölçü doğru cevapların ortanca süresi. Önceki rekordan %25'ten fazla iyileşme yeniden doğrulama kuyruğuna gider.
3. **Tüm zamanlar (beceri):** ham toplam yerine temkinli beceri tahmini (soru bazlı Elo veya Wilson alt sınırı) ve en az veri eşiği (ör. 200 cevap).
4. Sorgular: `(tablo anahtarı, değer DESC)` indeksleri, `RANK()` ve `PERCENT_RANK()` ("ilk %X"); ilk 100 için önbellekli anlık görüntü (materialized view veya önbellek tablosu).
5. Uygulama: "Herkes" kaynağı (`leaderboardSources`), son anlık görüntü önbelleği, "son güncelleme" zamanı, çevrimdışıyken önbellekten gösterim. Görünenler: takma ad, hazır avatar, değer. Gerçek isim yok.
6. Yaş bantları: Fidan (yalnızca cihaz tablosu; küresel tablo yok), Filiz, Genç, Yetişkin.

## Kabul ölçütleri

- [ ] Sıralama SQL'i test verisiyle doğrulandı (eşitlik, yüzdelik, boş hücre).
- [ ] Fidan bandı küresel tabloda görünmüyor (test).
- [ ] 10.000 kullanıcılı sentetik veride ilk 100 sorgusu < 50 ms (ölçüm notu).
- [ ] Çevrimdışıyken önbellekten gösterim ve "son güncelleme" etiketi (widget testi).

## Kapı

`bash tool/kapi.sh` + sunucu testleri.

## Claude Code istemi

```
/asama-yurut B3
Ek not: Sıralama matematiğini docs/03-puanlama-ve-siralama.md ile birebir uygula; yaş bandına göre ayırmayı ve
minimum veri eşiklerini sabit değil yapılandırılabilir yap.
```
