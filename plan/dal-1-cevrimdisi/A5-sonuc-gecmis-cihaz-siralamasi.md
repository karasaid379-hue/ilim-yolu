# A5 · Sonuç, geçmiş ve cihaz sıralaması

**Amaç:** Tur özetinin, geçmişin, rozetlerin ve internetsiz "Bu cihaz" sıralamasının tamamlanması.

**Önkoşul:** A4 (A6 ile paralel yürüyebilir).

**Model ve efor (otomatik, `/asama-yurut`):** Plan `planlayici-opus-orta` (Opus · medium) · Uygulama `uygulayici-sonnet-orta` (Sonnet · medium).

**İlgili skill'ler:** `puanlama-motoru`, `tasarim-sistemi`, `cevrimdisi-sinir`.

## Kapsam

1. **Sonuç ekranı** (tuvaldeki Sonuç ekranları, puanlama v2): önce ham puan sayılarak artar, sonra seri bonusu damlaları eklenir ve toplam görünür ("Ham puan 694 · Seri bonusu +21 · Toplam 715"); bar kapasitesine göre yıldızlar; taştıysa "Bar taştı!" kutlaması; doğru / yanlış / süre doldu / en uzun seri / ortalama süre / doğruluk; "Tur puanı genel puana ekleniyor" animasyonu (tur barı boşalırken genel puan artar); kazanılan rozet; "Tekrar oyna", "Yanlışları incele", "Sıralamaya bak". En yüksek puan ve yüzde gösterilmez.
2. **Yanlışları incele ve tekrar:** her yanlış/boş soru için doğru cevap, açıklama ve kaynak; "bu soruları tekrar çöz" mini turu. `MistakeRepository` (`ilim_core` arayüzü, `ilim_offline_data` uygulaması): yanlış veya süresi dolan ve sonra doğru cevaplanmamış sorular (en yeniden eskiye); yetmezse son 30 günde başarısı %70'in altında olan konulardan tamamlama. Akıllı Rehber'in "yanlışlarını tekrar" niyeti (`review_mistakes`) aynı depoyu kullanır. Tekrar turları (`source: review`) sıralamaya ve genel puana girmez.
3. **Geçmiş:** profil başına tur listesi (tarih, ayar, puan, doğruluk), toplam ve haftalık puan, konu bazında başarı oranı.
4. **Rozetler** (çevrimdışı hesaplanır): ilk tur, 5'li/10'lu seri, 7 gün seri, konu ustası (bir konuda %80+ doğrulukla 50 soru), sabırlı okuyucu (süresiz modda 10 tur) gibi. Kurallar `ilim_core` içinde, testli.
5. **Bu cihaz sıralaması:**
   - Sekmeler: **Puan** ve **En hızlı**. Kapsam: "Bu cihaz" (gerçek); "Herkes" sekmesi Dal 1'de "Çevrimiçi sıralama yakında" bilgisi gösterir ve `FeatureModule.leaderboardSources` ile Dal 2'de dolar.
   - Puan: haftalık (Pazartesi 00:00 Europe/Istanbul'da sıfırlanır) ve tüm zamanlar; değer = toplam (ham puan + seri bonusu). Klasik ve rahat turlar girer; süresiz turlar ve tekrar turları girmez.
   - En hızlı: yalnızca standart turlar (10 soru, klasik mod, ara verilmemiş) ve en az 8/10 doğru; ölçü doğru cevapların **ortanca** süresi; eşitlikte doğru sayısı, sonra tarih.
   - Filtreler: dönem, konu, zorluk (kolay / orta / zor / karışık); yaş bandı yalnızca bilgi olarak gösterilir (cihazda aile profilleri karışık).
   - Podyum (1. ortada ve en yüksek) + liste + "sen" satırı.

## Kapsam dışı

Küresel sıralama (B3), çevrimiçi rozet paylaşımı.

## Kabul ölçütleri

- [ ] Haftalık kova hesabı testleri (Pazartesi sınırı, saat dilimi, yaz saati olmayan Türkiye).
- [ ] En hızlı uygunluk ve ortanca testleri (çift/tek sayıda doğru cevap).
- [ ] Rozet kuralları testleri.
- [ ] `MistakeRepository` testleri: sonradan doğru cevaplanan soru listeden çıkıyor; yetmeyince zayıf konulardan tamamlanıyor; hiç yanlış yoksa boş sonuç ve "tekrar edilecek yanlışın yok" bilgisi.
- [ ] Sonuç ekranı: ham puan, seri bonusu ve toplam doğru; "/" ile en yüksek puan veya "%" yok; taşma kutlaması yalnızca toplam > bar kapasitesi iken (widget + golden).
- [ ] Süresiz ve tekrar turları sıralama sorgularına girmiyor.
- [ ] Podyumda 1. sıra ortada ve en yüksek blokta (golden test; tuval sürümündeki hata tekrar etmesin).
- [ ] Sonuç animasyonu "hareketi azalt"ta anlık.
- [ ] `offline_smoke_test`: tur → sonuç → sıralamada yeni tur görünüyor.

## Kapı

`bash tool/kapi.sh`

## Claude Code istemi

```
/asama-yurut A5
Ek not: Sıralama hesaplarını ilim_core içinde saf fonksiyonlar olarak yaz (Dal 2'de sunucu da
aynı kuralları kullanacak). Sorgular için user.db'ye gerekli indeksleri ekle ve göç testini güncelle.
```

## Riskler

- Cihaz saatinin değiştirilmesi haftalık tabloyu bozabilir; Dal 1'de kabul edilebilir, Dal 2'de sunucu zamanı esastır.
