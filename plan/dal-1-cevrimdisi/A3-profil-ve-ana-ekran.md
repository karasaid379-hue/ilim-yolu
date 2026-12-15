# A3 · Profil, ana ekran ve Akıllı Rehber (çevrimdışı)

**Amaç:** İlk açılışta profil oluşturma, sonraki açılışlarda aynı profille doğrudan ana ekran; ana ekran, yarışma ayarları ve cihazda çalışan Akıllı Rehber ("Bana namazdan 20 soru sor" → "Yarışman Hazır!" → Başla).

**Önkoşul:** A1, A2.

**Model ve efor (otomatik, `/asama-yurut`):** Plan `planlayici-fable` (Fable · xhigh); kullanılamazsa `planlayici-opus-derin` (Opus · xhigh) · Uygulama `uygulayici-opus` (Opus · high). **Ultracode ve araştırma:** isteğe bağlı çok açılı plan; ayrıştırıcı düzeltme döngüsü (yalnızca geliştirme setinde), ekran–tasarım karşılaştırması (istemler `.claude/asama-ayarlari.json`).

**İlgili skill'ler:** `tasarim-sistemi`, `cocuk-gizliligi`, `icerik-yazimi` (konu ağacı için), `yz-guvenligi`, `cevrimdisi-sinir`.

**Kararlar (2026-12-14):** niyet şeması v3 (`docs/adr/0015-niyet-semasi-v3.md`), sesli komut Dal 1'de paketsiz (`docs/adr/0016-sesli-komut.md`), 1–3 yaş "Ebeveyn Eşliğinde" bandı, hatırla tablosu, ebeveyn kapısı ve silme kuralları (aşağıda).

## Kapsam

1. **Profil oluşturma** (ilk açılış): ad (1–24 karakter), yaş (sayı klavyesi, 1–99; 0 ve 100 reddedilir), avatar (Karakter / Amblem sekmeleri), "Yapay zekâ ile avatar · Yakında" satırı (Dal 1'de devre dışı, açıklamalı).
   - Yaş yazıldıkça yaş bandı ve tema canlı gösterilir: **Ebeveyn Eşliğinde 1–3**, Fidan 4–6, Filiz 7–10, Genç 11–14, Yetişkin 15+; tema ≤14 **Oyun**, 15–29 **Cam**, 30+ **Modern**. 1–3 yaş Fidan sorularını kullanır.
   - **Ebeveyn Eşliğinde (`AgeBand.guided`, 1–3 yaş):** Oyun teması, Fidan soruları; varsayılan süre Süresiz ve okuma evresi açık (kullanıcı değiştirebilir); eksi puan gizli; yazılı Rehber açık, mikrofon için cihaz üstü kuralı (her yaşta) geçerli; "Bir büyükle birlikte kullanılır" notu. `AgeLevel` dört değerli kalır; içerik ve veritabanı göçü yok.
   - Bütün yaş kuralları tek yerde: `AgeRules.forAge` (`ilim_core`); davranış tablosu `docs/02-oyun-akisi.md` §1.
   - "Başla" ile profil kaydedilir ve seçilen temayla ana ekran açılır.
2. **Sonraki açılışlar ve profil sekmesi:** son kullanılan profil otomatik açılır. Profil sekmesinde profil değiştirme, yeni profil ekleme (cihazda birden çok aile üyesi), düzenleme ve silme.
   - **Ebeveyn kapısı:** ilk profil kapısız oluşturulur. Sonraki her yeni profil, profil silme, yaş düzenleme ve profil değiştirme (etkin profilden başka bir profile her geçiş; kullanıcı kararı 2026-12-15) kapıdan geçer (çocuk yüksek yaşla profil açarak ya da başka profile geçerek yaş kısıtlarını aşamasın). Kapısız: ad, avatar, tema, görsel kalite; açılışta son profilin açılması, yeni profil oluşturulunca o profile ve silme sonrası kalan profile geçiş.
   - Kapı: yazıyla sorulan çarpma (iki basamaklı × tek basamaklı), her açılışta rastgele; 3 yanlışta 30 sn bekleme. Yanlış sayacı ve bekleme `app_meta`'da kalıcı; uygulama yeniden açılınca bekleme tam baştan başlar. Kodda ve `docs/09-gizlilik-ve-magaza.md`'de: "Bu kapı kimlik doğrulaması değildir; çocukların ayarları yanlışlıkla değiştirmesini zorlaştırır."
   - **Veri:** ad ve yaş yalnızca `user.db`'de; silme zincirleme, `PRAGMA secure_delete = ON` ve ardından `PRAGMA wal_checkpoint(TRUNCATE)`. Arayüz ve belgeler "veriler bu cihazdaki veritabanından kaldırılır" der; "kalıcı/kesin olarak silinir" denmez. Android `allowBackup=false`; iOS yedekten hariç tutma A7'de. Dışa aktarma yok. Son profil silinince profil oluşturma ekranı açılır. Yaş düzenlenince `level` güncellenir.
3. **Ana ekran** (üç tema, tasarım tuvaline göre): uygulama adı ve amblem/logo, seri ve günlük hedef, "Yarışma ayarları" özet düğmesi (ör. "Karışık · Orta · 10 soru"), alt kısımda büyük yuvarlak **Başlat**, **Akıllı Rehber** komut çubuğu, alt menü (Ana sayfa, Sıralama, Profil). Komut çubuğunda mikrofon yok.
   - **Günlük hedef:** o gün tamamlanan tur sayısı / 5 (tuvaldeki değer); yarıda bırakılan tur sayılmaz, tekrar turu sayılır. **Seri:** art arda yerel günlerde en az bir tamamlanmış tur; bir gün atlanırsa sıfırlanır. Gün sınırı cihazın yerel saat dilimiyle gece yarısıdır; yalnızca gösterim içindir, cihaz saati puana girmez. Hesap `ilim_core`'da saf işlev; A4 tur kaydetmeye başlayana kadar 0/5 ve "Seri 0".
   - Modern ana ekrandaki günün hadisi kartı (onaylı kaynak yok) ve haftalık puan/sıra alanları (A5) gizli kalır.
   - Az soru: Başlat da Rehber kartıyla aynı onayı ister (madde 4).
4. **Yarışma ayarları** (sayfa veya alt sayfa):
   - Konular: "Karışık" ilk kullanımda varsayılan; konu grubu sekmeleri (İlmihal, İman, Risale-i Nur, Kur'an-Hadis, Siyer-Ahlak), alt konu çipleri, arama, seçim özeti.
   - Zorluk: Kolay / Orta / Zor / **Karışık**; açıklama "Her soru en fazla 100 puan".
   - **Karışık iki ayrı alandır:** konu `TopicSelection { MixedTopics | SelectedTopics }`, zorluk `Difficulty.mixed`. Seçili kipte konu listesi boş olamaz. Dört kombinasyon da geçerli ve testlidir.
   - Soru sayısı: 10–50, 5'er adım, varsayılan 10.
   - Süre (mod): Klasik 10 sn / Rahat 20 sn / Süresiz. 10 yaş ve altında okuma süresi bilgisi.
   - Yanlışa eksi puan (varsayılan kapalı; 13 yaş altında gizli ve zorla kapalı).
   - **Hatırla tablosu:**

     | Durum | Oturumda gelen ayarlar |
     |---|---|
     | İlk kullanım | Varsayılanlar: Karışık, Orta, 10, Klasik (1–3 yaşta Süresiz), eksi kapalı, hatırla açık |
     | Hatırla açık | Son kayıtlı ayarlar |
     | Hatırla kapalı | Her oturumda varsayılanlar |
     | "Bu tur için" | Yalnızca o tur değişir |

   - `remember` bayrağı profil başına ve **her zaman** yazılır; kapalıyken de kalıcıdır. Yarışma ayarları yalnızca `remember = true` iken yazılır. Bir profilin tercihi diğerini etkilemez.
   - "Bu tur için" kipi: Akıllı Rehber kartındaki [Değiştir] ayarları bu kipte açar; kaydet yalnızca o turun ayarını değiştirir, profildeki kayıtlı ayarlar değişmez.
   - **Az soru:** 20 istenip 12 varsa kartta 12 görünür, not "20 soru istedin; bu seçimde 12 soru var", düğme "12 soruyla başla". 0 soruda Başla yok.
5. **Akıllı Rehber çekirdeği** (`ilim_core`, saf Dart; bkz. `docs/01-mimari.md` ve `docs/08-yapay-zeka.md`):
   - `IntentParser` arayüzünün imzası, `IntentContext` (seviye, kayıtlı ayar, katalog), `IntentParseResult` (`Parsed`, `Unclear`, `Refused`).
   - **Niyet şeması v3** (ADR 0015): `intent` (`create_round | review_mistakes | unclear | refuse`), `topics` (`null`, `"mixed"` veya en az bir kimlik), `question_count`, `difficulty`, `time_mode`, `refusal_reason`. Altı anahtar zorunlu; `intent` dışındakiler `null` olabilir. Eksik anahtar hatadır; `null` "belirtilmedi" demektir. Dart'ta `QuizIntent` yalnızca `createRound`/`reviewMistakes` taşır; `unclear`/`refuse` → `Unclear`/`Refused`.
   - `IntentValidator`: tipli hata kodları (`missingField`, `unknownField`, `nullNotAllowed`, `invalidEnum`, `invalidType`, `outOfRange`, `unknownTopic`, `inconsistent`), konu kimlikleri, kısa ad → tam kimlik. **Sınır dışı sayıyı reddeder**; sayıyı yuvarlayan ayrıştırıcıdır ve bunu kartta bildirir.
   - `IntentResolver`: niyet + kayıtlı ayarlar + seviye (`min_level` filtresi) + bankadaki soru sayısı → `RoundConfig` ve karttaki notlar (`FewQuestions` "20 soru istedin; bu seçimde 12 soru var", `LevelFiltered` "Risale-i Nur 11 yaş ve üstü için; Bediüzzaman'ın hayatı önerilir", `CountAdjusted`, `FromSavedSetting` "kayıtlı ayarın"). Konu belirtilmezse kayıtlı konu ayarı kullanılır ve kartta işaretlenir.
   - **`RoundConfig` (A3→A4 sözleşmesi):** `topics`, `difficulty`, `requestedCount`, `availableCount`, `questionCount = min`, `timeMode`, `penalty` (13 yaş altında zorla kapalı), `level`, `agePreset`, `source`. Ad, yaş ve profil kimliği taşımaz.
   - `RuleBasedIntentParser`: Türkçe normalleştirme (İ/ı, şapka, kesme işareti, tire), ek ayıklama ve kök eşleştirme (content.db `topic_aliases`; konu sözlüğü koda gömülmez), sayı sözcükleri, zorluk/mod sözcükleri, "karışık" ayrımı, `review_mistakes` ve fetva/bilgi sorusu kalıpları.
   - **Tahmin yürütmeme:** belirtilmeyen alan `null`; takma adlarda en uzun eşleşme önce; 5 harften kısa takma adda bulanık eşleşme yok; iki konu eşit uyuyorsa `Unclear`; soru biçimli ama yarışma sözcüğü olmayan metin yarışmaya çevrilmez.
6. **Akıllı Rehber arayüzü** (`ilim_features` + `ilim_ui`):
   - Komut çubuğuna dokununca Rehber alt sayfası: metin alanı (en çok 200 karakter), örnek çipler, "Cihazda çalışır" notu ve sabit kapsam notu: "Akıllı Rehber yalnızca yarışma hazırlar; dini sorulara cevap vermez. Dini soruların için bir hocaya veya Diyanet İşleri Başkanlığı'nın resmî kanallarına danışabilirsin."
   - **Sesli komut (ADR 0016):** Dal 1'e `INTERNET` ve `RECORD_AUDIO` izni eklenmez, `speech_to_text` kurulmaz. A3'te yalnızca arayüz, gizlilik politikası (`VoicePolicy`: her yaşta yalnızca cihaz üstü motor; cihaz üstü motor yoksa gizli), motordan bağımsız `SpeechRecognizer` soyutlaması, `FakeSpeechRecognizer` (test) ve `NoSpeechRecognizer` (üretim). Yayında mikrofon gizli. Tanınan metin alana yazılır, kendiliğinden gönderilmez. Gerçek çevrimdışı tr-TR tanıma Dal 2'de gömülü motorla (Sherpa-ONNX veya Vosk). `sinir_kontrol.sh` izin beyaz listesi: `INTERNET` ve `RECORD_AUDIO` yok.
   - **"Yarışman Hazır!" kartı** (`IyQuizReadyCard`): Konular, Soru sayısı, Zorluk, Mod; kayıtlı ayardan gelen satırlarda "kayıtlı ayarın"; [Başla] → mevcut geri sayım ve tur (A4); [Değiştir] → ayarlar "bu tur için" kipinde. Onaysız tur başlamaz.
   - Kart durumları: hazır, tekrar, anlaşılamadı, iki ret türü (fetva; bilgi sorusu + konu önerisi), az soru, 0 soru; seviye notu ve sabit kapsam notu. Metinler uygulamanın sabit Türkçe metinleri (ARB). Fetva için bir hocaya veya Diyanet İşleri Başkanlığı'nın resmî kanallarına yönlendirme.
   - **`review_mistakes`:** yanlış geçmişi sistemi A5'e kadar yok. Rehber'e "yanlışlarımı tekrar sor" yazılınca "Yanlışlarını tekrar etme özelliği yakında açılacak" bilgisi görünür (ARB); hazırlık kartı, boş tur ya da sahte tur oluşmaz. A5'te `MistakeRepository` bağlanınca geçmiş boşsa "Henüz yanlış geçmişin yok" gösterilir; iki durumun da widget testi var.
   - Oyun temasında Rehber'in yüzü maskot **Nur**; ad her temada "Akıllı Rehber".
7. **Görünüm:** Profil > Görünüm: tema Otomatik (yaşa göre) / Oyun / Cam / Modern ve görsel kalite. Görsel kalite adları koddaki gibi Yüksek / Dengeli / Pil dostu: Yüksek = gerçek cam; Dengeli = taklit cam; Pil dostu = taklit cam, sabit zemin, döngüler kapalı (tablo `docs/06-tasarim-sistemi.md`). Görsel kalite cihaz ayarıdır (`app_meta`), kalıcıdır. **Ek (kullanıcı isteği 2026-12-15, A6'dan öne alındı):** profil başına görünüm tercihleri: Cam görünümü Cihaza uy / Gece / Gündüz (yalnızca etkin tema Cam iken görünür); Yazı boyutu kaydırıcı 1.0–2.0, 0,1 adım (değer "%130", ekran okuyucuda "yüzde 130"; sürüklerken önizleme anında değişir, kayıt sürükleme bitince), etkin ölçek = en büyük(platform, seçim), üst sınır 2.0, ekranda önizleme satırı; "Hareketi azalt" ve "Şeffaflığı azalt" anahtarları (cihazda açıksa açık kalır, kapatılamaz, "Cihaz ayarı açık" notu ve ekran okuyucu nedeni). Uygulama tercihi platform ayarını zayıflatmaz (VEYA). Kök `IlimAppearanceRoot` hepsini `MediaQuery` (textScaler, disableAnimations) ve `IyVisualSettings` ile uygular. Saklama: `user.db` `profiles` tablosu (şema v2; v3'te `text_size` metni yerine sürekli `text_scale REAL`, eski değerler göçte eşlenir; göç testleri); profil silinince birlikte silinir. Yüksek kontrast paleti yok (A6). Ekran sıkı düzendedir (kullanıcı isteği 2026-12-15): Tema, Cam görünümü ve Görsel kalite segmentli seçim + yalnızca seçili seçeneğin açıklaması; segmentler sığmazsa alt alta; 390 × 844 ×1.0'da bütün ayarlar en çok ~1,5 ekran kaydırmayla erişilir.

## Kapsam dışı

Yarışmanın kendisi ve puan formülü (A4), sonuç, yanlış tekrarı seçimi (`MistakeRepository`) ve sıralama (A5), çevrimiçi yapay zekâ (B5), gerçek sesli komut motoru (Dal 2).

## Kabul ölçütleri

- [ ] **K1:** Yaş testleri: 1, 2, 3, 4, 6, 7, 10, 11, 12, 13, 14, 15, 29, 30, 99 (bant, içerik seviyesi, tema, ön ayar, okuma evresi, eksi puan görünürlüğü, varsayılan süre); 0 ve 100 reddedilir.
- [ ] **K2:** Uygulama kapatılıp açılınca son profil doğrudan açılıyor (widget/entegrasyon testi).
- [ ] **K3:** Hatırla tablosunun dört satırı testli.
- [ ] **K4:** Geliştirme setinde (`ornek.jsonl`, ≥ 90 satır, ≥ 20 `fetva_sabit`) ≥ %95 tam eşleşme; daha önce kullanılmamış kabul setinde ≥ 60 ifade ve ≥ %90 tam eşleşme.
- [ ] **K5:** `fetva_sabit` listesinde %100 ret. Bu oran yalnızca bu önceden belirlenmiş örnekler için geçerlidir; ayrıştırıcının her dini soruyu tanıyacağı iddia edilmez. Testte, `docs/08-yapay-zeka.md`'de ve ARB'deki kapsam notunda bu sınır yazılır.
- [ ] **K6:** Eksik anahtar ile `null` ayrı işlenir; geçersiz değerler reddedilir (tipli hata kodlarıyla).
- [ ] **K7:** Konu ve zorluktaki "karışık"ın dört kombinasyonu testli.
- [ ] **K8:** Başla'ya basılmadan `/tur`'a geçilmiyor; 20/12 vakası; 0 soru (Başla yok).
- [ ] **K9:** Tahmin yürütmeme tablosu (belirtilmeyen alan `null`, eşit uyumda `Unclear`, kısa takma adda bulanık eşleşme yok).
- [ ] **K10:** Golden testler (3 tema, 1.0 ve 1.6): profil, ana ekran, ayarlar, Rehber alt sayfası, "Yarışman Hazır!", anlaşılamadı, reddedildi.
- [ ] **K11:** 320×568 ve 360×640 ekranda 2.0 metin ölçeğinde yerleşim testleri.
- [ ] **K12:** `offline_smoke_test` (uçak modu): profil oluştur → ayarları değiştir → Rehber'e "Bana namazdan 20 soru sor" yaz → kart → Başla'ya kadar.
- [ ] **K13:** Sahte tanıyıcıyla akış (konuş → metin alana → kendiliğinden gönderilmez); üretimde mikrofon gizli; cihaz üstü motor yoksa her yaşta gizli; manifestte `INTERNET` ve `RECORD_AUDIO` yok.
- [ ] **K14:** Ebeveyn kapısı: rastgele soru; yeni profil, silme ve yaş düzenleme kapıda; bekleme yeniden başlatmadan sonra sürüyor. Silmeden sonra ana dosyada ve `-wal` dosyasında ad kalmıyor.
- [ ] **K15:** Görünüm (tema, görsel kalite, Cam görünümü, yazı boyutu, hareketi/şeffaflığı azalt) kalıcı; görünüm tercihleri profil başına, profille silinir.
- [ ] **K16:** `remember` tercihi profil başına ve kapalıyken de kalıcı; iki profil birbirini etkilemiyor.
- [ ] **K17:** `review_mistakes` A3'te "yakında" bilgisi veriyor, kart oluşmuyor.
- [ ] **K18:** Günlük hedef ve seri saf işlev testleri (gün sınırı, atlanan gün, yarıda bırakılan tur); boş veride 0/5 (golden dahil).
- [ ] **K19:** Nihai kabul oranı daha önce kullanılmamış bir kabul setiyle ölçülüyor; rapor kullanılan setleri listeliyor (`content/yz-degerlendirme/README.md`).

## Kapı

`bash tool/kapi.sh`

## Claude Code istemi

```
/asama-yurut A3
Ek not: Ekran düzenlerini design/canvas-kaynak/ altındaki Main (Cam profil), Cam-Ana, Cam-Ayarlar,
Cam-Hazir, Oyun-Profil, Oyun-Ana, Oyun-Ayarlar, Oyun-Hazir, Modern-Profil, Modern-Ana,
Modern-Ayarlar ve Modern-Hazir dosyalarından oku. Ekranlar tek widget ağacı + tema varyantları
olarak yazılmalı; tema başına ayrı ekran kodu yazma. Akıllı Rehber için önce ilim_core'daki
IntentParser imzasını, QuizIntent'i (şema v3, ADR 0015), IntentValidator'ı ve RuleBasedIntentParser'ı
testleriyle yaz; test tablosunu geliştirme setinden (content/yz-degerlendirme/ornek.jsonl) üret,
kabul setlerine bakma. Ağ erişimi ve konuşma tanıma paketi ekleme (ADR 0016).
```

## Riskler

- Yaş beyanına dayalı tema/seviye: yanlış yaş girilirse ebeveyn kapısından geçerek ayarlardan düzeltilebilmeli.
- Türkçe ekler: kök bulma için basit sözlük + son ek listesi yeterli; aşırı mühendislikten kaçın. Eşleşmeyen ifadeler "anlaşılamadı" olur, tahmin edilmez.
- "Karışık" sözcüğünün iki anlamı (konu karışımı / karışık zorluk) iki ayrı alanla ve testlerle sabitlenmeli.
- Takma ad çakışmaları (`bayram` iki konuda, `hayat`, `iman` grup ve alt konu; `söz`, `kitap`, `isim`, `şart`, `vakit` gündelik sözcükler): eşit uyumda `Unclear`; gerekirse `konu-agaci.yaml` düzeltilir.
- Kabul setinin geliştirme sırasında görülmesi oranı şişirir: kabul setleri ayrı ajanla yazılır, bir kez ölçülür.
