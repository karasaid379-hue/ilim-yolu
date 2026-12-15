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
| Genç | 11–14 | Genç | Oyun | Yok | 11–12 gizli, 13–14 var | Klasik | |
| Yetişkin | 15+ | Yetişkin | 15–29 Cam, 30+ Modern | Yok | Var | Klasik | |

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
| Süre (mod) | Klasik 10 sn / Rahat 20 sn / Süresiz | Klasik 10 sn (1–3 yaşta Süresiz) |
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

## 4. Tur

| Durum | Süre | Ne olur |
|---|---|---|
| Geri sayım | 3 sn | 3-2-1 animasyonu, kısa "tık" sesleri |
| Okuma (≤ 10 yaş veya sesli okuma açık) | 2,5 sn veya sesli okuma bitene kadar | Soru ve şıklar görünür ama dokunulamaz, "Önce soruyu oku" |
| Soru | 10 sn (rahatta 20 sn, süresizde sınırsız) | Üstte süre barı ve saniye; %30'un altında renk değişir |
| Geri bildirim | 1,3 sn | Doğru: yeşil şık + "Doğru!" + ham puan ("+91"); yanlış: kırmızı şık + "Yanlış", doğru şık yeşil çerçeveyle; süre doldu: "Süre doldu" |
| Seri | geri bildirimle birlikte | k ≥ 2 ise seri rozeti x2…x6 efektle büyür; seri bonusu rozetten kopan bir damla olarak puan barına düşer |
| Sonraki | – | Ham puan sayısı artar; bar dolar, yıldızlar yanar |
| Tur sonu | – | Özet katmanı → Sonuç ekranı |

Puan gösterimi (ayrıntı: `docs/03-puanlama-ve-siralama.md` §3):
- Sayı olarak yalnızca **ham puan** görünür. "/ en yüksek puan" ve yüzde yoktur.
- Bar kapasitesi soru sayısı × 100'dür. Ham puan sıvı gibi dolar, seri bonusu üstte altın katman olur.
- Toplam kapasiteye ulaşınca bar uçtan uca **tam dolar** ("Doldu!" anı). Tur sürer: sonraki puanlar ve seri bonusları aynı barda birikir: bar yeniden dolmaz, sol taraf aynı kalır; barın rengi **sağ uçtan sola** doğru taşma tonuna döner ve her ek puanda uçtan yıldızlar saçılır.

Kenar durumları:
- Uygulama arka plana geçerse süre durur, dönüşte "Devam" katmanı çıkar; tur "ara verildi" işaretlenir (en hızlı tablosuna girmez).
- Yeterli soru yoksa tur başlamadan sorulur: "20 soru istedin; bu seçimde 12 soru var", düğme "12 soruyla başla" (bar kapasitesi gerçek soru sayısına göre). Ana ekrandaki Başlat da Rehber kartı da aynı onayı ister. Seçimde hiç soru yoksa Başla düğmesi yoktur.
- Hızlı art arda dokunma: yalnızca "Soru" durumundaki ilk dokunma sayılır.

## 5. Sonuç

Önce ham puan sayılarak artar, sonra seri bonusu damlaları eklenir ve **toplam** görünür ("Ham puan 694 · Seri bonusu +21 · Toplam 715"). Bar taştıysa "Bar taştı!" kutlaması. Yıldızlar (bar kapasitesinin %30/60/80'i), doğru / yanlış / süre doldu / en uzun seri / ortalama süre / doğruluk, kazanılan rozet, toplamın genel puana eklenme animasyonu, "Tekrar oyna", "Yanlışları incele", "Sıralamaya bak". En yüksek puan ve yüzde gösterilmez.

## 6. Sıralama

Sekmeler: **Puan** ve **En hızlı**; kapsam: **Bu cihaz** ve **Herkes** (Dal 2). Filtreler: dönem (bu hafta / tüm zamanlar), yaş ligi, konu, zorluk (kolay / orta / zor / karışık). Podyum (1. ortada, en yüksek), liste ve sabit "sen" satırı. Süresiz turlar ve yanlış tekrarı turları sıralamaya girmez. Kurallar: `docs/03-puanlama-ve-siralama.md`.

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
