# Oyun akışı

Görsel karşılıklar için tasarım tuvali: https://claude.ai/artifact/A5dmtd7btkwGaGbtwEcRuE (her temada profil, ana ekran, ayarlar, soru, sonuç, sıralama ve Akıllı Rehber onay ekranı; ayrıca Cam hareketli zemin).

## 1. İlk açılış ve profil

- Alanlar: **Ad** (1–24 karakter), **Yaş** (sayı klavyesi, 1–99), **Avatar** (Karakter: 10, Amblem: 6), "Yapay zekâ ile avatar · Yakında".
- Yaş yazıldıkça: seviye (Fidan 4–6, Filiz 7–10, Genç 11–14, Yetişkin 15+) ve tema (0–14 Oyun, 15–29 Cam, 30+ Modern) gösterilir. 4 yaş altında "ebeveynle kullanım" notu.
- "Başla" → profil kaydı → seçilen tema ile ana ekran.
- Sonraki açılış: son kullanılan profil doğrudan açılır. Profil sekmesinden değiştir/ekle/düzenle/sil (silme ebeveyn kapısı arkasında).

## 2. Ana ekran

- Uygulama adı ve amblem, seri ve günlük hedef, "Yarışma ayarları" özet düğmesi, altta büyük yuvarlak **Başlat**, **Akıllı Rehber** komut çubuğu, alt menü.
- Modern temada yetişkinlere yönelik: günün hadisi (onaylı içerikten), seri / haftalık puan / sıra şeridi.

## 3. Yarışma ayarları

| Ayar | Seçenekler | Varsayılan |
|---|---|---|
| Konular | Karışık veya seçili alt konular (gruplar: İlmihal, İman, Risale-i Nur, Kur'an-Hadis, Siyer-Ahlak; arama) | Karışık (her oturumda) |
| Zorluk | Kolay / Orta / Zor / Karışık (her soru en fazla 100 puan; zorluk puanı değiştirmez) | Orta |
| Soru sayısı | 10–50, 5'er adım | 10 |
| Süre (mod) | Klasik 10 sn / Rahat 20 sn / Süresiz | Klasik 10 sn |
| Yanlışa eksi puan | Aç/Kapa (13 yaş altında gizli) | Kapalı |
| Bu ayarları hatırla | Aç/Kapa | Açık |

"Hatırla" açıksa ayarlar profile kaydedilir; konu seçimi için kullanıcı isteği "ilk girildiğinde her zaman karışık" olduğundan, uygulama her yeni oturumda konuyu Karışık'a döndürür, diğer ayarları korur. **Karışık zorlukta** kolay, orta ve zor sorular dengeli seçilir ve tur içinde kolaydan zora sıralanır.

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
- Yeterli soru yoksa: "Bu seçimde 7 soru var. 7 soruyla başlayalım mı?" (bar kapasitesi gerçek soru sayısına göre).
- Hızlı art arda dokunma: yalnızca "Soru" durumundaki ilk dokunma sayılır.

## 5. Sonuç

Önce ham puan sayılarak artar, sonra seri bonusu damlaları eklenir ve **toplam** görünür ("Ham puan 694 · Seri bonusu +21 · Toplam 715"). Bar taştıysa "Bar taştı!" kutlaması. Yıldızlar (bar kapasitesinin %30/60/80'i), doğru / yanlış / süre doldu / en uzun seri / ortalama süre / doğruluk, kazanılan rozet, toplamın genel puana eklenme animasyonu, "Tekrar oyna", "Yanlışları incele", "Sıralamaya bak". En yüksek puan ve yüzde gösterilmez.

## 6. Sıralama

Sekmeler: **Puan** ve **En hızlı**; kapsam: **Bu cihaz** ve **Herkes** (Dal 2). Filtreler: dönem (bu hafta / tüm zamanlar), yaş ligi, konu, zorluk (kolay / orta / zor / karışık). Podyum (1. ortada, en yüksek), liste ve sabit "sen" satırı. Süresiz turlar ve yanlış tekrarı turları sıralamaya girmez. Kurallar: `docs/03-puanlama-ve-siralama.md`.

## 7. Akıllı Rehber

Kullanıcı ana ekrandaki komut çubuğuna doğal Türkçe yazar; Rehber isteği yarışma ayarına çevirir, kullanıcı onaylayınca tur mevcut soru bankası ve yarışma motoruyla başlar. Ayrıntı: `docs/08-yapay-zeka.md`.

1. **Giriş:** komut çubuğuna dokununca Rehber alt sayfası açılır: metin alanı (en çok 200 karakter) ve örnek çipler ("Bana namazdan 20 soru sor", "Yanlışlarımı tekrar et", "Zor seviyede 30 soru"). Mikrofon düğmesiyle sesli komut da verilebilir: tanınan metin alana yazılır, kullanıcı görür ve gönderir (ayrıntı: `docs/08-yapay-zeka.md`).
2. **Anlama:** `IntentParser` metni niyete çevirir (Dal 1: cihazda kural tabanlı; Dal 2: izin verilmişse ve internet varsa yapay zekâ, yoksa yine kural tabanlı).
3. **"Yarışman Hazır!" kartı:** Konular, Soru sayısı, Zorluk, Mod (ve tekrar turunda "Yanlışlarını tekrar"). Belirtilmeyen ayarlar profilin kayıtlı ayarlarından gelir.
   - **[Başla]** → mevcut 3 sn geri sayım → tur. **[Değiştir]** → ayarlar bu tur için dolu açılır; kaydedince kart güncellenir. Kayıtlı ayarlar değişmez.
   - Kullanıcı onaylamadan tur başlamaz.
   - Bankada yeterli soru yoksa: "Bu seçimde 12 soru var" ve mevcut sayıyla başlama seçeneği.
   - Seviyeye uygun olmayan konu varsa açıklama ve uygun konu önerisi (ör. 9 yaşında "Risale-i Nur" → "Bediüzzaman'ın hayatı").
   - Yapay zekâ ile anlaşılan kartlarda "Yanlış anladı" bağlantısı (Dal 2).
4. **Anlaşılamadı:** "Tam anlayamadım. Şöyle deneyebilirsin:" + örnek çipler.
5. **Reddedildi:** Fetva/dinî hüküm sorularında sabit, nazik bir metin ve bir hocaya veya Diyanet İşleri Başkanlığı'nın resmî kanallarına yönlendirme; bilgi sorularında "Sorulara cevap vermiyorum, ama bu konuda yarışma kurabilirim" ve konu önerisi. Ekranda hiçbir zaman model metni gösterilmez; bütün metinler uygulamanın kendi metinleridir.
6. **Yanlışlarını tekrar:** sorular cihazdaki cevap geçmişinden seçilir (yanlış veya süresi dolan, sonra doğru cevaplanmamış sorular); yetmezse başarısı düşük konulardan tamamlanır. Bu turlar sıralamaya ve genel puana girmez.
