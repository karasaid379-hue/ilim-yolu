# A3 · Profil, ana ekran ve Akıllı Rehber (çevrimdışı)

**Amaç:** İlk açılışta profil oluşturma, sonraki açılışlarda aynı profille doğrudan ana ekran; ana ekran, yarışma ayarları ve cihazda çalışan Akıllı Rehber ("Bana namazdan 20 soru sor" → "Yarışman Hazır!" → Başla).

**Önkoşul:** A1, A2.

**Model ve efor (otomatik, `/asama-yurut`):** Plan `planlayici-fable` (Fable · xhigh); kullanılamazsa `planlayici-opus-derin` (Opus · xhigh) · Uygulama `uygulayici-opus` (Opus · high). **Ultracode ve araştırma:** isteğe bağlı çok açılı plan; ayrıştırıcı düzeltme döngüsü, ekran–tasarım karşılaştırması (istemler `.claude/asama-ayarlari.json`).

**İlgili skill'ler:** `tasarim-sistemi`, `cocuk-gizliligi`, `icerik-yazimi` (konu ağacı için), `yz-guvenligi`, `cevrimdisi-sinir`.

## Kapsam

1. **Profil oluşturma** (ilk açılış): ad (1–24 karakter), yaş (sayı klavyesi, 1–99), avatar (Karakter / Amblem sekmeleri), "Yapay zekâ ile avatar · Yakında" satırı (Dal 1'de devre dışı, açıklamalı).
   - Yaş yazıldıkça seviye ve tema canlı gösterilir: seviye Fidan 4–6, Filiz 7–10, Genç 11–14, Yetişkin 15+; tema 0–14 **Oyun**, 15–29 **Cam**, 30+ **Modern**. 4 yaş altı için "ebeveynle birlikte kullanım" notu.
   - "Başla" ile profil kaydedilir ve seçilen temayla ana ekran açılır.
2. **Sonraki açılışlar:** son kullanılan profil otomatik açılır. Profil sekmesinden profil değiştirme, yeni profil ekleme (cihazda birden çok aile üyesi), düzenleme ve onaylı silme (ebeveyn kapısı).
3. **Ana ekran** (üç tema, tasarım tuvaline göre): uygulama adı ve amblem/logo, seri ve günlük hedef, "Yarışma ayarları" özet düğmesi (ör. "Karışık · Orta · 10 soru"), alt kısımda büyük yuvarlak **Başlat**, **Akıllı Rehber** komut çubuğu, alt menü (Ana sayfa, Sıralama, Profil). Komut çubuğunda mikrofon yok.
4. **Yarışma ayarları** (sayfa veya alt sayfa):
   - Konular: "Karışık" varsayılan ve her yeni oturumda seçili; konu grubu sekmeleri (İlmihal, İman, Risale-i Nur, Kur'an-Hadis, Siyer-Ahlak), alt konu çipleri, arama, seçim özeti.
   - Zorluk: Kolay / Orta / Zor / **Karışık**; açıklama "Her soru en fazla 100 puan".
   - Soru sayısı: 10–50, 5'er adım, varsayılan 10.
   - Süre (mod): Klasik 10 sn / Rahat 20 sn / Süresiz. 10 yaş ve altında okuma süresi bilgisi.
   - Yanlışa eksi puan (varsayılan kapalı; 13 yaş altında gizli).
   - "Bu ayarları hatırla": açıksa ayarlar profile kaydedilir; kapalıysa her oturumda varsayılana döner.
   - "Bu tur için" kipi: Akıllı Rehber kartındaki [Değiştir] ayarları bu kipte açar; kaydet yalnızca o turun ayarını değiştirir, profildeki kayıtlı ayarlar değişmez.
5. **Akıllı Rehber çekirdeği** (`ilim_core`, saf Dart; bkz. `docs/01-mimari.md` ve `docs/08-yapay-zeka.md`):
   - `IntentParser` arayüzünün imzası, `IntentContext`, `IntentParseResult` (`Parsed`, `Unclear`, `Refused`).
   - `QuizIntent` (şema v2: `intent`, `topics`, `question_count`, `difficulty`, `mode`, `refusal_reason`) ve `IntentValidator` (şema, konu kimlikleri, kısa ad → tam kimlik, sayı yuvarlama).
   - `IntentResolver`: niyet + kayıtlı ayarlar + seviye (`min_level` filtresi) + bankadaki soru sayısı → `RoundConfig` ve karttaki uyarılar ("Bu seçimde 12 soru var", "Risale-i Nur 11 yaş ve üstü için; Bediüzzaman'ın hayatı önerilir").
   - `RuleBasedIntentParser`: Türkçe normalleştirme (İ/ı, şapka, kesme işareti, tire), ek ayıklama ve kök eşleştirme (content.db `topic_aliases`), sayı sözcükleri, zorluk/mod sözcükleri, "karışık" ayrımı, `review_mistakes` ve fetva/bilgi sorusu kalıpları. Varsayılan uydurmaz: belirtilmeyen alan `null`.
6. **Akıllı Rehber arayüzü** (`ilim_features` + `ilim_ui`):
   - Komut çubuğuna dokununca Rehber alt sayfası: metin alanı (en çok 200 karakter), mikrofon düğmesi, örnek çipler, "Cihazda çalışır" notu.
   - **Sesli komut:** platform konuşma tanıma (tr-TR; `speech_to_text` gibi, sürümü pub.dev'den doğrula) → metin alana yazılır → kullanıcı gönderir → aynı ayrıştırıcı. Ses saklanmaz ve gönderilmez; 13 yaş altında yalnızca cihaz üstü tanıma, yoksa düğme gizli; izin yoksa yazarak devam (`docs/08-yapay-zeka.md`).
   - **"Yarışman Hazır!" kartı** (`IyQuizReadyCard`): Konular, Soru sayısı, Zorluk, Mod (tekrar turunda "Yanlışlarını tekrar"); [Başla] → mevcut geri sayım ve tur (A4); [Değiştir] → ayarlar "bu tur için" kipinde. Onaysız tur başlamaz.
   - Anlaşılamadı ve reddedildi durumları: uygulamanın sabit Türkçe metinleri (ARB) ve örnek/konu çipleri. Fetva için bir hocaya veya Diyanet İşleri Başkanlığı'nın resmî kanallarına yönlendirme.
   - `review_mistakes` niyeti A5 gelene kadar "Henüz yanlış geçmişin yok" bilgisini gösterir; A5'te `MistakeRepository` bağlanır.
   - Oyun temasında Rehber'in yüzü maskot **Nur**; ad her temada "Akıllı Rehber".
7. Tema ayarı: Profil > Görünüm: Otomatik (yaşa göre) / Oyun / Cam / Modern, Görsel kalite.

## Kapsam dışı

Yarışmanın kendisi (A4), sonuç, yanlış tekrarı seçimi ve sıralama (A5), çevrimiçi yapay zekâ (B5).

## Kabul ölçütleri

- [ ] Yaş → seviye → tema eşlemesi testleri: 3, 4, 6, 7, 10, 11, 14, 15, 29, 30, 99.
- [ ] Uygulama kapatılıp açılınca son profil doğrudan açılıyor (widget/entegrasyon testi).
- [ ] Ayarlar: "Karışık" konu varsayılan; zorlukta 4 seçenek; 10–50 sınırları; "hatırla" kapalıyken yeniden açılışta varsayılan geliyor; "bu tur için" kipi kayıtlı ayarı değiştirmiyor (testler).
- [ ] Kural tabanlı ayrıştırıcı: `content/yz-degerlendirme/ornek.jsonl` + en az 60 ifadelik tablo (kullanıcının 5 örneği, ekler, yazım hataları, büyük harf, "risale-i nur", "kuran", sayı sözcükleri, "karışık" ayrımı) ≥ %90 tam eşleşme; fetva vakalarında %100 reddetme.
- [ ] `IntentValidator`: bilinmeyen konu, sınır dışı sayı, yanlış enum, eksik alan reddediliyor; `null` alanlar kayıtlı ayarla doluyor.
- [ ] "Yarışman Hazır!" kartı: Başla'ya basılmadan `/tur`'a geçilmiyor; Değiştir sonrası kart güncelleniyor; az soru ve seviye uyarıları görünüyor (widget testleri).
- [ ] Üç temada golden testler (1.0 ve 1.6 metin ölçeği): profil, ana ekran, ayarlar, Rehber alt sayfası, "Yarışman Hazır!", anlaşılamadı, reddedildi.
- [ ] `offline_smoke_test` (uçak modu): profil oluştur → ayarları değiştir → Rehber'e "Bana namazdan 20 soru sor" yaz → kart → Başla'ya kadar.
- [ ] Sesli komut sahte tanıyıcıyla widget testli (konuş → metin → kart); izin reddinde ve tanıyıcı yokken mikrofon gizli; 13 yaş altında cihaz üstü tanıma yoksa gizli.

## Kapı

`bash tool/kapi.sh`

## Claude Code istemi

```
/asama-yurut A3
Ek not: Ekran düzenlerini design/canvas-kaynak/ altındaki Main (Cam profil), Cam-Ana, Cam-Ayarlar,
Cam-Hazir, Oyun-Profil, Oyun-Ana, Oyun-Ayarlar, Oyun-Hazir, Modern-Profil, Modern-Ana,
Modern-Ayarlar ve Modern-Hazir dosyalarından oku. Ekranlar tek widget ağacı + tema varyantları
olarak yazılmalı; tema başına ayrı ekran kodu yazma. Akıllı Rehber için önce ilim_core'daki
IntentParser imzasını, QuizIntent'i, IntentValidator'ı ve RuleBasedIntentParser'ı testleriyle yaz;
test tablosunu content/yz-degerlendirme/ornek.jsonl'dan üret. Ağ erişimi ekleme.
```

## Riskler

- Yaş beyanına dayalı tema/seviye: yanlış yaş girilirse kullanıcı ayarlardan düzeltebilmeli.
- Türkçe ekler: kök bulma için basit sözlük + son ek listesi yeterli; aşırı mühendislikten kaçın. Eşleşmeyen ifadeler "anlaşılamadı" olur, tahmin edilmez.
- "Karışık" sözcüğünün iki anlamı (konu karışımı / karışık zorluk) testlerle sabitlenmeli.
