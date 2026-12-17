# Oyun akışı

Görsel karşılıklar için tasarım tuvali: https://claude.ai/artifact/A5dmtd7btkwGaGbtwEcRuE (her temada profil, ana ekran, ayarlar, soru, sonuç, sıralama ve Akıllı Rehber onay ekranı; ayrıca Cam hareketli zemin).

## 1. İlk açılış ve profil

- Alanlar: **Ad** (1–24 karakter), **Yaş** (sayı klavyesi, 1–99), **Avatar** (Karakter: 10, Amblem: 6), "Yapay zekâ ile avatar · Yakında".
- Yaş yazıldıkça yaş bandı ve tema gösterilir: Ebeveyn Eşliğinde 1–3, Fidan 4–6, Filiz 7–10, Genç 11–14, Yetişkin 15+; tema 0–14 **Oyun**, 15–29 **Cam**, 30+ **Modern**. 0 ve 100 kabul edilmez.
- "Başla" → profil kaydı → seçilen tema ile ana ekran.
- Sonraki açılış: son kullanılan profil doğrudan açılır.
- Profil sekmesi: ad, avatar, tema ve Görünüm kapısızdır; **profil değiştirme** (etkin profilden başka bir profile her geçiş) ebeveyn kapısından geçer, kapı geçilmezse etkin profil değişmez. Açılışta son profilin kendiliğinden açılması, yeni profil oluşturulunca o profile ve silme sonrası kalan profile geçiş kapısızdır (kapı zaten geçilmiştir). **Görünüm** profil başına tema, Cam görünümü (Cihaza uy / Gece / Gündüz), yazı boyutu (Normal / Büyük / Çok büyük / En büyük), "hareketi azalt" ve "şeffaflığı azalt" tutar (cihazda açık olan erişilebilirlik ayarı uygulamada kapatılamaz); görsel kalite cihaz ayarıdır (Otomatik / Yüksek / Dengeli / Pil dostu; varsayılan Otomatik). Ayrıntı: `docs/06-tasarim-sistemi.md` §5. **Yeni profil** (ilk profil hariç), **profil silme** ve **yaş düzenleme** ebeveyn kapısından geçer; böylece çocuk yüksek yaşla yeni profil açarak yaş kısıtlarını aşamaz. İlk profil kapısız oluşturulur. Son profil silinince profil oluşturma ekranı açılır.

### Yaş bantları

İçerik seviyesi (`AgeLevel`) dört değerlidir ve değişmez; 1–3 yaş için ayrı bir **yaş bandı** (`AgeBand.guided`) vardır ve Fidan sorularını kullanır. İçerik ve veritabanı göçü gerekmez.

| Bant | Yaş | İçerik seviyesi | Tema (otomatik) | Okuma evresi | Eksi puan seçeneği | Varsayılan süre | Not |
|---|---|---|---|---|---|---|---|
| Ebeveyn Eşliğinde (`guided`) | 1–3 | Fidan | Oyun | Açık | Gizli | Süresiz (değiştirilebilir) | "Bir büyükle birlikte kullanılır" |
| Fidan | 4–6 | Fidan | Oyun | Açık | Gizli | Klasik | |
| Filiz | 7–10 | Filiz | Oyun | Açık | Gizli | Klasik | |
| Genç | 11–14 | Genç | Oyun | Yalnız sesli okuma açıkken | 11–12 gizli, 13–14 var | Klasik | |
| Yetişkin | 15+ | Yetişkin | 15–29 Cam, 30+ Modern | Yalnız sesli okuma açıkken | Var | Klasik | |

Yazılı Akıllı Rehber her bantta açıktır. Sesli komut için her yaşta yalnızca cihaz üstü tanıma kuralı geçerlidir (Dal 1'de mikrofon gizli; `docs/adr/0016-sesli-komut.md`). Puan ön ayarları (garanti payı, okuma süresi) `docs/03-puanlama-ve-siralama.md` §2'dedir.

## 2. Ana ekran

- Uygulama adı ve amblem, seri ve günlük hedef, "Yarışma ayarları" özet düğmesi, altta büyük yuvarlak **Başlat**, **Akıllı Rehber** komut çubuğu, alt menü.
- Modern temada yetişkinlere yönelik: günün hadisi (onaylı içerikten), seri / haftalık puan / sıra şeridi. Günün hadisi için onaylı kaynak ve puan/sıra verisi (A5) gelene kadar bu alanlar gizlidir.
- **Günlük hedef:** o gün tamamlanan tur sayısı / 5. Yarıda bırakılan tur sayılmaz; tekrar turu sayılır.
- **Seri (gün):** art arda yerel günlerde en az bir tamamlanmış tur; bir gün atlanırsa seri sıfırlanır.
- Gün sınırı cihazın yerel saat dilimiyle gece yarısıdır. Bu yalnızca gösterim içindir; cihaz saati puan hesabına girmez. Hesap `ilim_core`'da saf işlevdir. A4 tur kaydetmeye başlayana kadar ana ekranda 0/5 ve "Seri 0" görünür.

## 3. Yarışma ayarları

| Ayar | Seçenekler | Varsayılan |
|---|---|---|
| Konular | Karışık veya seçili alt konular (gruplar: İlmihal, İman, Risale-i Nur, Kur'an-Hadis, Siyer-Ahlak; arama) | Karışık (ilk kullanımda ve "hatırla" kapalıyken) |
| Zorluk | Kolay / Orta / Zor / Karışık (her soru en fazla 100 puan; zorluk puanı değiştirmez) | Orta |
| Soru sayısı | 10–50, 5'er adım | 10 |
| Süre (mod) | Klasik 10 sn / Rahat 20 sn / Süresiz (her yaşta seçilebilir; Süresiz seçilince "Sıralamaya girmez" notu) | Klasik 10 sn (1–3 yaşta Süresiz) |
| Yanlışa eksi puan | Aç/Kapa (13 yaş altında gizli) | Kapalı |
| Bu ayarları hatırla | Aç/Kapa | Açık |

**Hatırla kuralı:**

| Durum | Oturum açılınca gelen ayarlar |
|---|---|
| İlk kullanım (kayıt yok) | Varsayılanlar: Karışık, Orta, 10 soru, Klasik (1–3 yaşta Süresiz), eksi puan kapalı, hatırla açık |
| Hatırla açık | Son kayıtlı ayarlar (konu dahil) |
| Hatırla kapalı | Her oturumda varsayılanlar |
| "Bu tur için" (Rehber kartındaki [Değiştir]) | Yalnızca o turun ayarı değişir; kayıtlı ayarlar ve hatırla tercihi değişmez |

- "Hatırla" tercihi profil başına saklanır ve **her zaman** yazılır; kapalıyken de kalıcıdır, uygulama kapanınca kaybolmaz. Bir profilin tercihi diğerini etkilemez.
- Yarışma ayarları yalnızca hatırla açıkken yazılır.
- 13 yaş altında eksi puan her zaman kapalıdır (gizli).
- **Konu ve zorluktaki "Karışık" iki ayrı ayardır:** konu "Karışık" bütün konular, zorluk "Karışık" kolay/orta/zor karışımıdır. Dört kombinasyon da geçerlidir.

**Karışık zorlukta** kolay, orta ve zor sorular dengeli seçilir ve tur içinde kolaydan zora sıralanır.

### Soru seçimi

Turdaki soru sayısı her zaman `n = min(istenen, seçimdeki soru)`dur; ana ekranda ve Rehber kartında görünen sayı budur (sayım ve seçim aynı süzgeci kullanır). Aşağıdaki kurallar yumuşaktır: her biri yalnızca n'e ulaşmayı bozmadığı ölçüde uygulanır, kalan boşluk bütün seçimden doldurulur. Öncelik sırası:

1. **Zorluk kotası** (yalnız Karışık zorlukta): her zorluğa `⌊n/3⌋` soru, kalan kolaydan başlayarak dağıtılır. Kota seçimdeki bütün sorulara göre hesaplanır. Bir zorlukta soru yetmezse açık en yakın zorluğa geçer: kolay için önce orta sonra zor, zor için önce orta sonra kolay, orta için önce kolay sonra zor.
2. **%40 tavanı:** önce konu grubuna, sonra alt konuya ayrı ayrı uygulanır. Seçimde sorusu olan birim sayısı 3 ve üstüyse birim başına en çok `max(1, ⌊0,4n⌋)` soru; 2 birimde olabildiğince eşit (birim başına en çok `⌈n/2⌉`; bu eşitlik %40 tavanlarından sonra gelir); 1 birimde bütün sorular o birimden.
3. **Tazelik (son 5 tur):** önce son 5 turda hiç sorulmamış sorular; yetmezse 5 tur önceki, sonra 4, 3 ve 2 tur önceki turların soruları; en son turunkiler en son. Bir soru birden çok turdaysa en yeni turu sayılır.
4. **Grup dengesi**, sonra **alt konu dengesi**.

Tur içinde aynı soru iki kez gelmez. Küçük turlarda Karışık zorluğun dağılımı (kolay / orta / zor):

| n | Dağılım | Not |
|---|---|---|
| 1 | 1 / 0 / 0 | Kolay yoksa en yakın mevcut zorluk |
| 2 | 1 / 1 / 0 | |
| 3 | 1 / 1 / 1 | |
| 4 | 2 / 1 / 1 | |
| 5 | 2 / 2 / 1 | |
| 6 ve üstü | her zorluk en az `⌊n/3⌋` | Havuzda varsa her zorluk en az %25 |

## 4. Tur

| Durum | Süre | Ne olur |
|---|---|---|
| Geri sayım | 3 sn | 3-2-1 animasyonu, kısa "tık" sesleri. Puan barı yoktur; yerinde turun ayarına göre en çok üç satırlık bilgi: süre ve puan kuralı, okuma evresi varsa "Önce soruyu oku…", eksi puan açıksa ceza, değilse seri bonusu (`IyRoundInfo`) |
| Okuma (≤ 10 yaş, otomatik sesli okuma açık ya da ekran okuyucu açık) | `clamp(karakter × 100 ms, 3 sn, 20 sn)`; "Hazırım" ya da sesli okumanın bitişiyle erken biter. Ekran okuyucu açıkken süresiz | Soru ve şıklar görünür ama dokunulamaz, "Önce soruyu oku", boşalan çubuk ve "Hazırım" |
| Soru | 10 sn (rahatta 20 sn, süresizde sınırsız) | Üstte süre barı ve saniye; %30'un altında renk değişir. Süresizde süre barı ve saniye yoktur |
| Geri bildirim | 1,3 sn | Doğru: yeşil şık + "Doğru!" + ham puan artışı ("+91"); yanlış: kırmızı şık + "Yanlış", doğru şık yeşil çerçeveyle; süre doldu: "Süre doldu" |
| Seri | geri bildirimle birlikte | k ≥ 2 ise seri rozeti x2…x6 efektle büyür; seri bonusu rozetten kopan bir damla olarak puan barına düşer |
| Sonraki | – | Toplam puan sayısı artar; bar dolar, yıldızlar yanar. Ekran okuyucu açıkken "Sonraki soru" düğmesiyle ilerlenir |
| Tur sonu | – | Tur sonu katmanı → Sonuç ekranı (`/sonuc/:runId`) |

### Okuma evresi

- **Süre:** `clamp(karakter × 100 ms, 3 sn, 20 sn)` (`ReadingTimePolicy`). Sayıma soru metni ve bütün şıklar girer; boşluklar sayılmaz. Karakter Unicode grapheme kümesidir: Arapça harekeler, birleşik emojiler ve birleştirici işaretler ayrı sayılmaz.
- **Kime:** 10 yaş ve altında (1–3 yaş dahil) her soruda, her modda (süresiz dahil). 11 yaş ve üstünde yalnızca otomatik sesli okuma açıkken. **Ekran okuyucu açıkken** her yaşta (aşağıda). Cihazda Türkçe cihaz üstü ses yoksa sesli okuma kullanılamaz ve 11+ yaşta okuma evresi açılmaz.
- **Bitiş:** "Hazırım"a dokununca, sesli okuma bitince ya da süre dolunca cevap evresi başlar. Sesli okuma başlarsa evre en çok 20 sn sürer; okuma 20 sn'yi aşarsa ses durdurulur.
- Okuma evresinde puan saati çalışmaz; okuma süresi puanı etkilemez (cevapta `reading_ms` olarak ayrıca saklanır).
- **`reading_ms` kırpılır:** ekran okuyucu açıkken okuma evresi süresizdir ve dakikalarca sürebilir; kayda `reading_ms` en çok 10 dakika (600.000 ms) yazılır (`RoundController.maxRecordedReadingMs`). Alan zaten güvenilmez sayılır: puanı etkilemez, B2 sunucusu ona güvenmez (`docs/03`).
- Gerekçe ve sesli okuma kuralları: ADR 0017 (ve "Ek (A6)").

### Sesli okuma ve ekran okuyucu (A6)

**Sesli okuma tercihi (Profil > Ses) yalnız OTOMATİK okumadır.** 1–6 yaşta varsayılan açık, diğer yaşlarda kapalıdır; kullanıcı değiştirince kalıcıdır. **Elle okuma** ("Soruyu sesli oku", okurken "Okumayı durdur", okuduktan sonra "Tekrar dinle") bu tercihten bağımsızdır: otomatik okumayı kapatmış bir kullanıcı da soruyu dilediği an dinleyebilir. Düğme okuma evresinde "Hazırım"ın yanında, diğer evrelerde yuvanın ortasındadır; yalnız Türkçe cihaz üstü ses yoksa gizlenir (Ses ekranında yükleme yardımı gösterilir). Cevap evresinde tekrar dinlemek süreyi **durdurmaz**; başka soruya geçilince önceki okuma iptal edilir; TTS hatası dışarı sızmaz, okuma evresi süre ya da "Hazırım" ile biter.

| Ekran okuyucu | Otomatik okuma | Okuma evresi | Elle okuma düğmesi |
|---|---|---|---|
| Kapalı | Açık (1–6 yaşta varsayılan; 7+ yaşta kullanıcı açar) | Açılır: soru ve şıklar sırayla okunur; okuma bitince ya da "Hazırım" ile cevap süresi başlar | Var |
| Kapalı | Kapalı (7+ yaşta varsayılan) | Yalnız yaş kuralı gerektiriyorsa (≤ 10 yaş) açılır; 11+ yaşta açılmaz | Var |
| **Açık** | Kapalı (tercih açık olsa bile) | **Her yaşta açılır ve SÜRESİZdir**; "Hazırım" cevap süresini başlatır | Var (TalkBack/VoiceOver ile çakışması cihazda doğrulanır; `readAloudButtonWithScreenReader`) |

Ekran okuyucu açıkken (`MediaQuery.accessibleNavigation`, tur başında okunur, tur boyunca sabit):
- **Cevap modu değişmez.** Klasik 10 sn, Rahat 20 sn ya da Süresiz; seçilen mod "Hazırım"dan sonra işler. Okuma evresi puana ve sıralamaya etki etmez; klasik ve rahat tur sıralamaya girmeye devam eder.
- **Süresiz not:** Süresiz mod bütün yaşlarda tur başlamadan seçilebilir (WCAG 2.2.1). Süresiz seçilince "Süresiz mod sıralamaya girmez" notu her durumda görünür; ekran okuyucu açıkken yarışma ayarlarında ayrıca bilgi satırı vardır ("Soruyu dilediğin kadar dinleyebilirsin; cevap süresi seçtiğin moda göre başlar."). Sessiz mod değişikliği ya da "Süresiz önerilir" yönlendirmesi yoktur.
- **Geri bildirimden sonra kendiliğinden geçiş yoktur:** sonuç duyurulur ("Doğru, +N puan", "Yanlış. Doğru cevap: …", "Süre doldu. Doğru cevap: …") ve "Sonraki soru" (son soruda "Turu bitir") görünür; ilk dokunuştan sonra kilitlenir. Sonraki soruya geçilince erişilebilirlik odağı yeni sorunun kartına taşınır.
- **Arka plan sesi çalmaz**; otomatik TTS başlamaz.
- Turdaki "Sesleri kapat" düğmesi efekt ve arka plan sesini susturur, tercihleri silmez; sesli okuma ve titreşim etkilenmez.

Puan gösterimi (ayrıntı: `docs/03-puanlama-ve-siralama.md` §3):
- Ekrandaki sayı **toplam puandır** (ham puan + seri bonusu, en az 0). "/ en yüksek puan" ve yüzde yoktur.
- Bar kapasitesi soru sayısı × 100'dür. Ham puan sıvı gibi dolar, seri bonusu üstte altın katman olur.
- Toplam kapasiteye ulaşınca bar uçtan uca **tam dolar** ("Doldu!" anı). Tur sürer: sonraki puanlar ve seri bonusları aynı barda birikir: bar yeniden dolmaz, sol taraf aynı kalır; barın rengi **sağ uçtan sola** doğru taşma tonuna döner ve her ek puanda uçtan yıldızlar saçılır.

**Cevap ve süre sınırı:** Cevap `0 ≤ t ≤ L` aralığında kabul edilir (L: modun süresi). `t = L` oyuncu lehinedir; ek tolerans yoktur. Süre dolduktan sonra gelen dokunuşta önce süre dolması işlenir, dokunuş reddedilir. Aynı soruda yalnızca ilk cevap geçerlidir.

**Ara verme ve donma:**
- `inactive` (iOS kontrol merkezi, sistem diyaloğu, bazı Android cihazlarda bildirim paneli): süre hemen ve sessizce donar. Uygulama `hidden` durumuna geçmeden geri dönerse süre kaldığı yerden sürer; "Devam Et" gösterilmez, tur "ara verildi" işaretlenmez.
- `hidden` veya `paused` (arka plan): tam ara verme. Soru ve şıklar gizlenir, "Ara verildi" katmanı ("Devam Et", "Turu bırak") çıkar; dönüşte tur kendiliğinden sürmez. "Devam Et" ile kalan süreden sürer. Tur "ara verildi" işaretlenir (en hızlı tablosuna girmez).
- Donma ve ara verme süreleri cevap süresine ve okuma süresine eklenmez.
- **Çıkış onayı:** "Yarışmadan çık" turu durdurur, soru gizlenir ("Turdan çıkılsın mı? Bu tur kaydedilmez ve puanı sayılmaz."). "Vazgeç" kalan süreden sürdürür; "Çık" turu kaydetmeden kapatır.
- Uygulama tamamen kapanırsa tamamlanmamış tur kaydedilmez.

**Tur sonu ve kayıt:**
- Tur sonu katmanı yıldızları (toplam / kapasite %30, %60, %80), "Tur bitti!", "N doğru · N yanlış · N boş" ve toplam puanı gösterir. En yüksek puan ve yüzde yazılmaz.
- Tur, cevaplar ve giden kutusu kaydı tek işlemde yazılır. "Sonucu gör" yalnızca kayıt başarılıysa etkindir. "Tekrar oyna" aynı ayarla, yeni tur kimliğiyle soru seçimini yeniden yapar.
- Kayıt hatasında "Kayıt yapılamadı" katmanı çıkar: "Tekrar dene" aynı tur kimliğiyle kayıpsız yeniden yazar (çift kayıt olmaz); "Çık" onay ister ve tur kaydedilmez.

Kenar durumları:
- Yeterli soru yoksa tur başlamadan sorulur: "20 soru istedin; bu seçimde 12 soru var", düğme "12 soruyla başla" (bar kapasitesi gerçek soru sayısına göre). Ana ekrandaki Başlat da Rehber kartı da aynı onayı ister. Seçimde hiç soru yoksa Başla düğmesi yoktur.
- Hızlı art arda dokunma: yalnızca "Soru" durumundaki ilk dokunma sayılır.

## 5. Sonuç

Önce ham puan sayılarak artar, sonra seri bonusu damlaları eklenir ve **toplam** görünür ("Ham puan 694 · Seri bonusu +21 · Toplam 715"). Bar taştıysa "Bar taştı!" kutlaması. Yıldızlar (bar kapasitesinin %30/60/80'i), doğru / yanlış / süre doldu / en uzun seri / ortalama süre, eksi puan cezası (varsa ayrı satır), yeni rozet, toplamın genel puana eklenme animasyonu (sıralamaya girmeyen turda yerine "Sıralamaya girmez"), "Tekrar oyna", "Yanlışları incele", "Sıralamaya bak". En yüksek puan ve yüzde gösterilmez.

## 6. Sıralama

Sekmeler: **Puan** ve **En hızlı**; kapsam: **Bu cihaz** ve **Herkes** (Dal 2). Filtreler: dönem (bu hafta / tüm zamanlar), konu grubu, zorluk (tümü / kolay / orta / zor / karışık); yaş ligi yalnız "Herkes"te (Dal 2). Açılışta "Bu cihaz" ve "Bu hafta" seçilidir. Podyum (1–3 girdi; 1. ortada, en yüksek; Modern'de podyum yerine liste), liste ve sabit "sen" satırı. Süresiz turlar ve yanlış tekrarı turları sıralamaya girmez. Kurallar: `docs/03-puanlama-ve-siralama.md`.

## 7. Akıllı Rehber

Kullanıcı ana ekrandaki komut çubuğuna doğal Türkçe yazar; Rehber isteği yarışma ayarına çevirir, kullanıcı onaylayınca tur mevcut soru bankası ve yarışma motoruyla başlar. Ayrıntı: `docs/08-yapay-zeka.md`.

1. **Giriş:** komut çubuğuna dokununca Rehber alt sayfası açılır: metin alanı (en çok 200 karakter), örnek çipler ("Bana namazdan 20 soru sor", "Yanlışlarımı tekrar et", "Zor seviyede 30 soru") ve sabit kapsam notu ("Akıllı Rehber yalnızca yarışma hazırlar; dini sorulara cevap vermez…"). Sesli komut Dal 1 yayınında yoktur, mikrofon gizlidir; Dal 2'de gömülü motor gelince tanınan metin alana yazılır ve kullanıcı gönderir (ayrıntı: `docs/08-yapay-zeka.md`, `docs/adr/0016-sesli-komut.md`).
2. **Anlama:** `IntentParser` metni niyete çevirir (Dal 1: cihazda kural tabanlı; Dal 2: izin verilmişse ve internet varsa yapay zekâ, yoksa yine kural tabanlı).
3. **"Yarışman Hazır!" kartı:** Konular, Soru sayısı, Zorluk, Mod (ve tekrar turunda "Yanlışlarını tekrar"). Belirtilmeyen ayarlar profilin kayıtlı ayarlarından gelir ve o satır "kayıtlı ayarın" diye işaretlenir.
   - **[Başla]** → mevcut 3 sn geri sayım → tur. **[Değiştir]** → ayarlar bu tur için dolu açılır; kaydedince kart güncellenir. Kayıtlı ayarlar değişmez.
   - Kullanıcı onaylamadan tur başlamaz.
   - Bankada yeterli soru yoksa kartta mevcut sayı görünür, not "20 soru istedin; bu seçimde 12 soru var", düğme "12 soruyla başla". Hiç soru yoksa Başla düğmesi yoktur.
   - Ayrıştırıcı sayıyı geçerli değere çektiyse (ör. 12 → 10) kartta bildirilir.
   - Seviyeye uygun olmayan konu varsa açıklama ve uygun konu önerisi (ör. 9 yaşında "Risale-i Nur" → "Bediüzzaman'ın hayatı").
   - Yapay zekâ ile anlaşılan kartlarda "Yanlış anladı" bağlantısı (Dal 2).
4. **Anlaşılamadı:** "Tam anlayamadım. Şöyle deneyebilirsin:" + örnek çipler.
5. **Reddedildi:** Fetva/dinî hüküm sorularında sabit, nazik bir metin ve bir hocaya veya Diyanet İşleri Başkanlığı'nın resmî kanallarına yönlendirme; bilgi sorularında "Sorulara cevap vermiyorum, ama bu konuda yarışma kurabilirim" ve konu önerisi. Ekranda hiçbir zaman model metni gösterilmez; bütün metinler uygulamanın kendi metinleridir.
6. **Yanlışlarını tekrar:** A5'e kadar (yanlış geçmişi sistemi yokken) Rehber "Yanlışlarını tekrar etme özelliği yakında açılacak" bilgisini verir; kart, boş tur veya sahte tur oluşmaz. A5'te geçmiş boşsa "Henüz yanlış geçmişin yok" görünür. A5'ten sonra: sorular cihazdaki cevap geçmişinden seçilir (yanlış veya süresi dolan, sonra doğru cevaplanmamış sorular); yetmezse başarısı düşük konulardan tamamlanır. Bu turlar sıralamaya ve genel puana girmez.
