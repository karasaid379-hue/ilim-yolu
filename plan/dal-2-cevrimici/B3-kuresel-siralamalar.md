# B3 · Küresel sıralamalar

**Amaç:** "Herkes" sekmesinin dolması: haftalık puan, en hızlı ve tüm zamanlar beceri tablosu; yaş bandı, konu, tarz ve genel filtreler.

**Önkoşul:** B2.

**Model ve efor (otomatik, `/asama-yurut`):** Plan `planlayici-opus` (Opus · high) · Uygulama `uygulayici-sonnet-orta` (Sonnet · medium).

**İlgili skill'ler:** `puanlama-motoru`, `cocuk-gizliligi`.

## Kapsam

1. **Haftalık puan:** hücre = (hafta, yaş bandı, konu veya "genel", zorluk: `easy` | `medium` | `hard` | `mixed`). Zorlukları birleştiren "tümü" tablosu yoktur (her soru 100 puan olduğundan kolay sorularla puan toplanmasın diye). Sunucu her geçerli turda ilgili hücrelerin toplamını (ham puan + seri bonusu) upsert eder. Hafta: sunucu kodu Dart'ta `IstanbulWeek.of(...)` ile hesaplar ve `week_start` sütununa **yazar**; SQL `date_trunc` ile hesaplanmaz (ADR 0021 §5; `docs/03` §7 notu). Okuma sorgularında "bu hafta" da aynı hesapla **parametre** olarak verilir.
2. **En hızlı:** yalnızca sunucu zamanlı hız turları, en az 8/10 doğru; ölçü doğru cevapların ortanca süresi. Önceki rekordan %25'ten fazla iyileşme yeniden doğrulama kuyruğuna gider.
3. **Tüm zamanlar (beceri):** ham toplam yerine temkinli beceri tahmini (soru bazlı Elo veya Wilson alt sınırı) ve en az veri eşiği (ör. 200 cevap).
4. Sorgular: `(tablo anahtarı, değer DESC)` indeksleri, `RANK()` ve `PERCENT_RANK()` ("ilk %X"); ilk 100 için önbellekli anlık görüntü (materialized view veya önbellek tablosu).
5. Uygulama: "Herkes" kaynağı (`leaderboardSources`), son anlık görüntü önbelleği, "son güncelleme" zamanı, çevrimdışıyken önbellekten gösterim. Görünenler: takma ad, hazır avatar, değer. Gerçek isim yok.
6. Yaş bantları: Fidan (yalnızca cihaz tablosu; küresel tablo yok), Filiz, Genç, Yetişkin.

## B0'dan devredilenler (ADR 0021)

- **Tablo sahipliği:** B3 `weekly_scores` ve `fastest_runs` tablolarını kurar. İkisi de **sunucunun hesapladığı türev tablolardır:** kaynak `rounds_raw` ve `round_answers_raw`'dır (B2); istemci yazamaz, senkron modu yoktur, tablolar ham kayıttan yeniden üretilebilir olmalıdır. Uygunluk kuralları `ilim_core/stats` `RoundRules` ile A5 kurallarıyla aynıdır (tekrar ve süresiz tur girmez; En hızlı için 10 soruluk, ara verilmemiş klasik tur, en az 8 doğru). Küresel En hızlı'ya yalnız sunucu zamanlı çevrimiçi hız turları girer (`docs/03` §4.2); outbox'tan gelen çevrimdışı turlar girmez.
- **`LeaderboardPageDto`** bu aşamada eklenir (B0'da yok); `contracts` paketine eklenirken çalışma zamanı bağımlılığı kuralı (yalnız `serverpod_serialization`) korunur.
- **Zaman seçeneği:** haftalık puanın `receivedAtUtc` (a) ya da güven sınırları içinde doğrulanmış `finishedAtUtc` (b) zamanına göre hesaplanması B2'de seçilir; B3 bu kararı uygular. `week_start` sütununa Pazartesi'nin İstanbul takvim tarihi yazılır.
- **Oyuncu kimliği:** tablolardaki `account_id` yerine B1'in `playerId` kararı geçerlidir (hesap mı profil mi yarışır).
- **Saklama:** haftalık tablolar önerilen 8 hafta; ADR 0020'de danışman onayı bekliyor, süre yapılandırılabilir olmalı. Hesap silinince hesaba ait satırlar silinir.

## Kabul ölçütleri

- [ ] Sıralama SQL'i test verisiyle doğrulandı (eşitlik, yüzdelik, boş hücre).
- [ ] Fidan bandı küresel tabloda görünmüyor (test).
- [ ] `weekly_scores` ve `fastest_runs` istemci tarafından yazılamıyor; ham tablodan yeniden üretilebiliyor (test).
- [ ] `week_start` `IstanbulWeek` ile yazılıyor; hafta sınırında (Pazar 20:59:59Z / 21:00:00Z) doğru haftaya düşüyor (test).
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
