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
   - Filtreler: dönem, konu (çoklu seçim: seçili grupların payları toplanır; boş seçim = Tümü), zorluk (kolay / orta / zor / karışık); yaş bandı yalnızca bilgi olarak gösterilir (cihazda aile profilleri karışık).
   - Podyum (1. ortada ve en yüksek) + liste + "sen" satırı.

## Kesinleşen kurallar (uygulamada; yukarıdaki maddelerle çelişirse bunlar geçerli)

- Sonuç ekranında "doğruluk" yüzdesi yoktur; eksi puan cezası ayrı satırdır.
- Genel ve haftalık puan: uygun turlar (klasik/rahat, tekrar değil, tamamlanmış). Filtreli puan tur başına `max(0, Σ (points + bonus))`; ceza iki kez çıkarılmaz. Hafta İstanbul haftasıdır.
- En hızlı: 10 soru, klasik, ara verilmemiş, en az 8 doğru; filtreye uyan en az 2 doğru; sıra doğru sayısı, ortanca süre, tarih, `runId`.
- Rozetler profil başına bir kez (Konu Ustası konu grubu başına); 7 Gün Serisi art arda 7 yerel takvim günü; Konu Ustası soru başına ilk cevap, en az 50 soru ve %80; Sabırlı Okuyucu 10 süresiz tur (≥ 10 soru).
- "Karışık" zorluk filtresi yalnız Karışık ayarlı turları sayar.

## Kapsam dışı

Küresel sıralama (B3), çevrimiçi rozet paylaşımı.

## Kabul ölçütleri

- [x] Haftalık kova hesabı testleri (Pazartesi sınırı, saat dilimi, yaz saati olmayan Türkiye).
- [x] En hızlı uygunluk ve ortanca testleri (çift/tek sayıda doğru cevap).
- [x] Rozet kuralları testleri.
- [x] `MistakeRepository` testleri: sonradan doğru cevaplanan soru listeden çıkıyor; yetmeyince zayıf konulardan tamamlanıyor; hiç yanlış yoksa boş sonuç ve "tekrar edilecek yanlışın yok" bilgisi.
- [x] Sonuç ekranı: ham puan, seri bonusu ve toplam doğru; "/" ile en yüksek puan veya "%" yok; taşma kutlaması yalnızca toplam > bar kapasitesi iken (widget + golden).
- [x] Süresiz ve tekrar turları sıralama sorgularına girmiyor.
- [x] Podyumda 1. sıra ortada ve en yüksek blokta (golden test; tuval sürümündeki hata tekrar etmesin).
- [x] Sonuç animasyonu "hareketi azalt"ta anlık.
- [ ] `offline_smoke_test`: tur → sonuç → sıralamada yeni tur görünüyor (yazıldı ve analiz edildi; cihazda koşulacak).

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
