# A4 · Yarışma motoru

**Amaç:** Başlat'a (veya Akıllı Rehber kartındaki Başla'ya) basıldığı andan tur sonuna kadar bütün yarışma akışı: geri sayım, okuma süresi, süre barı, doğru/yanlış geri bildirimi, hız puanı, seri rozeti, bonus damlası, puan barı (taşma dahil) ve kayıt.

**Önkoşul:** A3.

**Model ve efor (otomatik, `/asama-yurut`):** Plan `planlayici-fable` (Fable · xhigh); kullanılamazsa `planlayici-opus-derin` (Opus · xhigh) · Uygulama `uygulayici-opus` (Opus · high). **Ultracode ve araştırma:** isteğe bağlı çok açılı plan; puanlama vektörleri döngüsü, ekran–tasarım karşılaştırması (istemler `.claude/asama-ayarlari.json`).

**İlgili skill'ler:** `puanlama-motoru`, `tasarim-sistemi`, `cevrimdisi-sinir`.

## Kapsam

1. **Saf durum makinesi** (`ilim_core`, Flutter'sız): `RoundEngine`
   - Durumlar: `countdown(3)` → [`reading` (yalnızca 10 yaş ve altı veya sesli okuma açıkken)] → `asking` → `feedback` (≈1,3 sn) → sonraki soru / `finished`. Ek: `paused` (uygulama arka plana geçince süre durur; tur "ara verildi" olarak işaretlenir).
   - Girdi: `RoundConfig` (A3'te tanımlanır: `topics` (`TopicSelection`: Karışık veya seçili konular), `difficulty` `easy|medium|hard|mixed`, `requestedCount`, `availableCount`, `questionCount = min(requestedCount, availableCount)`, `timeMode` `classic|relaxed|untimed`, `penalty` (13 yaş altında zorla kapalı), `level`, `agePreset`, `source` `standard|review`; ad, yaş ve profil kimliği taşımaz), `Clock` arayüzü (testte sahte saat). Ana ekrandaki Başlat da Akıllı Rehber de aynı `RoundConfig`'i üretir; puan sabitleri (`c`) `AgePreset` üzerine A4'te eklenir.
   - Çıktı: her cevap için `AnswerOutcome` (doğru/yanlış/süre doldu, süre ms, ham puan, seri bonusu, seri sayısı) ve sonda `RoundSummary` (ham puan, seri bonusu, toplam, bar kapasitesi, taşma).
   - Puanlama v2 `puanlama-motoru` skill'indeki formülle: her soru en fazla 100, seri bonusu 3 × min(k − 1, 5), hız ölçeği her modda 10 sn.
2. **Soru seçimi:** `QuestionRepository` ile; "Karışık" konularda konu dengesi, seçili konularda yalnızca o konular, seviye uygunluğu (`min_level`), son 5 turda sorulanlardan kaçınma. **Karışık zorlukta** kolay/orta/zor dengeli seçilir ve kolaydan zora sıralanır. Kaynak `review` ise sorular `MistakeRepository`'den gelir (A5). Yeterli soru yoksa onay tur başlamadan alınır (A3): "20 soru istedin; bu seçimde 12 soru var", düğme "12 soruyla başla"; 0 soruda Başla yok. Motor `RoundConfig.questionCount` kadar soru sorar ve bar kapasitesi bu sayıya göre hesaplanır.
3. **Arayüz** (üç tema, tuvaldeki Soru ekranlarına göre):
   - 3-2-1 geri sayım (Cam: dolan halka; Oyun: dönen yıldız; Modern: ince halka).
   - Üstte süre barı + saniye; %30'un altında renk değişimi.
   - Soru kartı (konu ve zorluk etiketi, "sesli oku" düğmesi).
   - Şıklar: boşta / doğru (yeşil + ikon + "Doğru!") / yanlış (kırmızı + ikon + "Yanlış") / doğruyu göster (yeşil çerçeve) / sönük.
   - Tam ekran hafif renk parlaması (doğru yeşil, yanlış kırmızı), ham puanın "+91" yükselme animasyonu.
   - **Seri rozeti** (`IyStreakBadge` v3): k ≥ 2'de x2…x6 seri madalyonu (ortada xN, arkada 16 köşeli Nur yıldızı, altında beş basamak noktası); her artışta temaya özgü efekt (Cam: ışık süpürmesi ve halka; Oyun: zıplama, alev, kıvılcım; Modern: sade geçiş); x6'da altın hâle ve dönen ışınlar; seri bozulunca yumuşakça söner. Yüzde yok.
   - **Bonus damlası:** seri bonusu rozetten kopan damla olarak (Cam: nur/su damlası; Oyun: altın damla; Modern: küçük nokta) bara düşer, değdiği yerde halka/sıçrama.
   - **Puan barı** (`IyScoreBar` v3): kapasite = soru sayısı × 100 ve barın tam boyudur; soru dilimleri, ham puan tema renginde akan parıltılı dolgu, seri bonusu üstte altın katman; %30/%60/%80'de küçük Nur yıldızları. Toplam kapasiteye ulaşınca bar uçtan uca dolar ("Doldu!" anı); tur sürer, aşan puan bar v4 kuralıyla gösterilir: bar yeniden dolmaz, renk sağ uçtan sola aşan puanla orantılı döner, uçtan yıldızlar saçılır (docs/03 §3). Sayı toplam puandır (ham puan + seri bonusu, en az 0; 2026-12-15 kararı, eski "yalnızca ham puan" kuralının yerine); "/ en yüksek" ve yüzde yok.
   - Tur sonu katmanı: doğru/yanlış/boş, "Sonucu gör", "Tekrar oyna".
   - Hareketi azalt açıkken: damla, titreme ve rozet zıplaması yok; değerler anında güncellenir.
4. **Kayıt:** Tur bitince `RoundRepository.saveFinished` (tur + cevaplar + outbox, tek işlem; `raw_score`, `streak_bonus`, `score`, `bar_capacity`, `mode`, `source`). Tur yarıda bırakılırsa kaydedilmez.
5. **Ses ve titreşim kancaları:** `AudioService` çağrıları (seri x2–x6 perde merdiveni, damla, taşma; A6'da gerçek ses; şimdilik sahte servis).

## Kapsam dışı

Sonuç ekranının ayrıntıları, yanlış tekrarı seçimi ve sıralama (A5), gerçek sesler (A6).

## Kabul ölçütleri

- [ ] `RoundEngine` ve puanlama testleri: Örnek A (ham 694 + seri 21 = 715), Örnek B (768), Örnek C (1.105, taşma), süre doldu, eksi puan, okuma süresi, ara verme, son soru; rahat modda 15. saniyedeki doğru cevap `c × 100`.
- [ ] Seri rozeti: k = 1…8 için –, x2…x6, x6, x6; bonus 0, 3, 6, 9, 12, 15, 15, 15.
- [ ] Sahte saatle süre sınırı milisaniye doğruluğunda; okuma süresi puana etki etmiyor.
- [ ] Sınır testleri: 0 ms doğru → 100; 1 sn tolerans (≤ 1000 ms → 100); 10 sn sınırı (`t = L` kabul, `t = L + 1` süre doldu); süre dolduktan sonraki dokunuşta önce süre dolması işlenir, dokunuş reddedilir; iki şıklı soruda ceza yok (3 şık −50, 4 şık −33).
- [ ] Okuma evresi: süre `clamp(karakter × 100 ms, 3 sn, 20 sn)` (grapheme sayımı: harekeli Arapça, birleşik emoji, Türkçe İ/ı); "Hazırım" erken geçirir; 1–3 yaş (Ebeveyn Eşliğinde) varsayılan ayarlarıyla (süresiz) okuma evresi görünür.
- [ ] Ara verme ve devam: arka plan (`hidden`/`paused`) → "Devam Et" katmanı, tur kendiliğinden sürmez; "Devam Et" kalan süreden sürer; `inactive` → sessiz donma, işaret yok.
- [ ] Kayıt hatası → "Tekrar dene" aynı tur kimliğiyle tek kayıt yazar; yarıda kapanan tur kaydedilmez.
- [ ] 7. ve 8. art arda doğruda bonus +15 ve rozet x6'da kalır.
- [ ] Ekrandaki sayı toplam puandır: ham −20 + seri bonusu 15 → 0.
- [ ] Aynı tur içinde soru tekrarı yok; tur her zaman `n = min(istenen, havuz)` soru alır (kurallar yumuşaktır, sayıyı düşürmez). %40 tavanı konu grubuna ve alt konuya ayrı ayrı uygulanır: uygun birim 3 ve üstüyse birim başına en çok `max(1, ⌊0,4n⌋)`, 2 birimde olabildiğince eşit, 1 birimde bütün sorular o birimden. Karışık zorlukta her zorluğa `⌊n/3⌋` kota, kalan kolaydan başlayarak (n ≥ 6'da havuzda varsa her zorluk en az %25); n = 1…5 dağılımı 1/0/0, 1/1/0, 1/1/1, 2/1/1, 2/2/1; eksik zorluğun payı en yakın zorluğa geçer. Öncelik: zorluk kotası > grup ve alt konu tavanı > tazelik (son 5 tur) > grup dengesi > alt konu dengesi. Sıralama kolaydan zora.
- [ ] Widget testleri: her şık durumu, geri bildirim, seri rozeti efekt tetiklenmesi, bonus damlasının bara inmesi, taşma hâli, yıldızların yanması; ekranda "/" ile en yüksek puan veya "%" görünmüyor.
- [ ] Golden testler: geri sayım, soru (boşta), doğru (x3 rozetiyle), yanlış, bar (normal, bonuslu, taşmış), tur sonu × üç tema; hareketi azalt açık.
- [ ] `offline_smoke_test`: 10 soruluk turu baştan sona oynuyor ve kayıt oluşuyor.

## Kapı

`bash tool/kapi.sh`

## Claude Code istemi

```
/asama-yurut A4
Ek not: Önce RoundEngine'i ve puanlama v2 testlerini yaz (test-yazari alt ajanını kullanabilirsin),
sonra arayüzü. Zaman ölçümünde DateTime.now kullanma; enjekte edilen Clock/Stopwatch kullan.
Tasarım tuvalindeki Cam-Soru, Oyun-Soru ve Modern-Soru dosyalarındaki zamanlamaları
(geri bildirim 1,3 sn, okuma evresi 3–20 sn = karakter × 100 ms (ADR 0017), damla ve rozet animasyonları) başlangıç değeri olarak al ve
ayarlanabilir sabitler yap. Damla ve taşma efektlerini tek Ticker/AnimationController ile çiz.
```

## Riskler

- Uygulama arka plana geçince zamanlayıcı kayması: yaşam döngüsü olaylarını test et.
- Çok hızlı art arda dokunma: `asking` dışındaki dokunmalar yok sayılmalı.
- Efekt yükü: düşük donanımda damla ve taşma efektleri "Pil dostu" kalitede sadeleşmeli.
