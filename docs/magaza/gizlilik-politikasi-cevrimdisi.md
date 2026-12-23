# İlim Yolu gizlilik politikası (çevrimdışı sürüm) · TASLAK

> **Ekip/danışman tarafından kontrol edilecek.** Bu metin hukuki görüş değildir ve yayımlanmamıştır. Köşeli ayraçlı "bekleniyor" alanları doldurulmadan yayımlanmaz.
>
> Kapsam: yalnız internetsiz çalışan sürüm. Çevrimiçi özellikler eklenirse onlar için ayrı bir politika yazılır (B7).

**Geliştirici:** [bekleniyor: geliştirici adı]
**İletişim:** [bekleniyor: gizlilik soruları için destek e-postası]
**Yayım adresi:** [bekleniyor: herkese açık gizlilik adresi]
**Yürürlük tarihi:** [bekleniyor]

## Kısaca

- Uygulama internetsiz çalışır. Android yayın yapısında internet izni yoktur.
- Yazdığınız ve uygulamayı kullanırken oluşan bilgiler cihazınızda kalır; geliştiriciye ya da başkasına gönderilmez.
- Hesap, reklam, satın alma, analitik ya da çökme raporlama aracı yoktur.
- **Yedek yoktur. Uygulama kaldırılırsa ya da uygulama verileri temizlenirse profiller ve puanlar kaybolur; geri getirilemez.**

## Cihazda tutulan bilgiler

| Bilgi | Neden |
|---|---|
| Profil adı (takma ad da olabilir), yaş, seviye | Seslenmek, uygun soru ve görünüm seçmek |
| Avatar seçimi (hazır avatar ya da parçalar: kişi türü, ten, saç, başlık, sakal, yüz) | Görünüm |
| Tema, yazı boyutu, erişilebilirlik, ses ve titreşim tercihleri | Uygulamayı tercihinize göre göstermek |
| Yarışma ayarları, tur sonuçları, verilen cevaplar, süreler, puanlar, rozetler | Geçmiş, istatistik, yanlışları tekrar etme, bu cihazdaki sıralama |
| Her tur için bir "giden kutusu" kaydı (tur ve cevap özeti; ad ve yaş yok, yaş aralığını dolaylı gösterebilen bir puanlama ayarı var) | İleride sunulabilecek çevrimiçi özellikler için hazırlık. Bu sürümde **gönderilmez** |
| Ebeveyn kapısındaki yanlış sayısı, görsel kalite ayarı gibi teknik bilgiler | Uygulamanın çalışması |

Bu bilgiler uygulamanın cihazdaki özel alanında tutulur. Uygulama gerçek ad, e-posta, telefon, konum, fotoğraf, ses kaydı, kişi listesi ya da reklam kimliği istemez. Aynı cihazı kullananlar, uygulama içinde birbirlerinin profil adlarını ve bu cihazdaki sıralamadaki puanlarını görebilir.

Akıllı Rehber'e yazdığınız istek cihazda işlenir ve saklanmaz. Sesli okuma, cihazın kendi metin okuma motorunu kullanır ve yalnız cihaz üstünde çalıştığını bildiren bir Türkçe ses varsa açılır; bu motor işletim sistemine ya da cihaz üreticisine aittir ve uygulamanın denetiminde değildir. Uygulama mikrofon kullanmaz.

## Paylaşım ve aktarım

Uygulama bilgileri cihaz dışına göndermez, satmaz ve paylaşmaz. Veri dışa aktarma özelliği yoktur. Uygulamaya giren üçüncü taraf yazılım bileşenleri bağımlılık raporunda listelenir ([`docs/arastirma/a7-bagimlilik.md`](../arastirma/a7-bagimlilik.md)).

Uygulama mağazası (Google Play, App Store) indirme ve kurulum sırasında kendi kurallarına göre bilgi işleyebilir; bu, bu politikanın kapsamı dışındadır.

## Yedekleme

- Android'de bulut yedeği ve cihazdan cihaza aktarım uygulama için kapalıdır.
- iOS'ta profil ve tur verisi klasörleri iCloud ve bilgisayar yedeğinden hariç işaretlenir. [iOS davranışı cihazda henüz doğrulanmadı; B7'de doğrulanmadan bu madde yayımlanmaz.]

Bu yüzden yeni telefona geçerken ya da uygulamayı yeniden kurarken profiller ve puanlar taşınmaz.

## Eski kayıt kopyası

Kayıt dosyası bozulur ve açılamazsa uygulama onu kendiliğinden silmez. Bir büyüğün onayıyla "Yeni başla" seçilirse eski dosya **silinmeden** bu cihazda, uygulamanın özel alanında saklanır. Bu kopya profil ve çocuk verisi içerebilir.

- En çok bir eski kopya tutulur.
- **Nasıl silinir:** Profil sekmesinde ya da Hakkında ekranında "Eski kayıt kopyasını kaldır" satırına dokunun; ebeveyn kapısını geçip onaylayın.
- Yeni profilden bir profili silmek eski kopyanın içindeki kayıtları silmez.
- Uygulama verilerini temizlemek ya da uygulamayı kaldırmak eski kopyayı da kaldırır.

## Verileri silme

| İstek | Yol | Ne silinir |
|---|---|---|
| Bir profili silmek | Profil düzenleme ekranında "Profili sil" (ebeveyn kapısı ve onay) | O profilin ayarları, turları, cevapları, rozetleri ve giden kutusu kayıtları |
| Eski kopyayı silmek | "Eski kayıt kopyasını kaldır" satırı (ebeveyn kapısı ve onay) | Eski kayıt dosyası |
| Kayıtlar okunamıyorsa | Kurtarma ekranında "Kayıtları bu cihazdan kaldır" (ebeveyn kapısı ve onay) | Okunamayan dosya ve varsa eski kopya |
| Her şeyi silmek | Cihaz ayarlarından uygulama verilerini temizlemek ya da uygulamayı kaldırmak | Uygulamanın cihazdaki bütün verileri |

Silinen kayıtlar uygulamanın veritabanından kaldırılır. Cihazın depolama donanımı eski parçaları bir süre tutabileceği için "kalıcı olarak geri getirilemez" güvencesi verilmez.

## Saklama süresi

Bilgiler siz silene, uygulama verilerini temizleyene ya da uygulamayı kaldırana kadar cihazda kalır. Uygulama eski turları kendiliğinden silmez. Geliştiricide kullanıcı verisi bulunmadığı için geliştiriciden silme istenecek bir kayıt yoktur; sorularınız için yukarıdaki adrese yazabilirsiniz.

## Çocukların gizliliği

Uygulama her yaştan kullanıcı içindir; çocuklar da kullanabilir.

- Çocuğun bilgileri de yalnız cihazda kalır. Gerçek adını yazmak gerekmez.
- Reklam, izleme, sohbet, serbest paylaşım, satın alma ve dış bağlantı yoktur.
- Yeni profil ekleme, profil silme, yaş değiştirme, profil değiştirme ve eski kayıtları kaldırma bir "ebeveyn kapısı" (yazıyla sorulan çarpma) arkasındadır. Bu kapı kimlik doğrulaması değildir; yalnızca yanlışlıkla değiştirmeyi zorlaştırır.
- Veli ya da vasi, yukarıdaki yollarla çocuğun verilerini istediği zaman silebilir.

## Değişiklikler

Politika değişirse yeni tarihle aynı adreste yayımlanır ve uygulama güncellemesiyle birlikte uygulama içindeki metin yenilenir.

---

## Yayımlamadan önce (metne girmez)

- [ ] Geliştirici adı, e-posta, adres, tarih yazıldı.
- [ ] Bağımlılık raporu bitti ve "gönderilmez" cümleleriyle tutarlı.
- [ ] iOS yedek davranışı doğrulandı (B7).
- [ ] KVKK aydınlatma metni gerekip gerekmediği ve veli onayı **[DANIŞMAN]**.
- [ ] **Uygulama içi metin eksik:** Play (Kullanıcı Verileri) ve App Store (5.1.1(i)) politikanın uygulama içinden de erişilebilmesini istiyor. Hakkında ekranında bugün yalnız üç cümlelik özet var; tam metin ya da bağlantı B7'den önce eklenmeli (dış bağlantı ebeveyn kapısı arkasında).

Kaynaklar (okuma 2026-12-22, resmî): https://support.google.com/googleplay/android-developer/answer/10144311?hl=en · https://developer.apple.com/app-store/review/guidelines/ (5.1.1, 5.1.4). Veri envanteri: [`veri-envanteri.yaml`](veri-envanteri.yaml).
