# 0029 · Karma kitle, Families denetimi, yaş derecelendirme ve Kids Category

- **Durum:** Önerildi (Kids Category kararı B7'de; danışman görüşü bekliyor)
- **Tarih:** 2026-12-22
- **Aşama:** A7

> **Ekip/danışman tarafından kontrol edilecek.** Hukuki görüş değildir. Mağaza kuralları değişebilir; B7'de resmî sayfalar yeniden okunur.

## Bağlam

İlim Yolu 4 yaştan yetişkine herkes için hazırlanmıştır. Dört yaş altı için "Ebeveyn Eşliğinde" bandı da vardır (fidan içeriği). Tasarımda 0–14 yaşa Oyun teması, büyük düğmeler, avatar parçaları ve sesli okuma bulunur. Play'de kitle beyanı gerçek tasarım, içerik ve görsellerle değerlendirilir; metinde "çocuklar için" dememek yetmez (`docs/arastirma/2026-12-22-a7-magaza-politikalari.md` §5). Bu nedenle çocuklar hedef kitlededir; fiilî çocuk kullanımı beklenir.

## Seçenekler

### Play: hedef kitle

| Seçenek | Sonuç |
|---|---|
| Yalnız 13+ ya da 18+ beyan etmek | Gerçek tasarım ve içerikle çelişir; reddedilme ve yanlış beyan riski. Seçilmez |
| **Karma kitle: çocukları da içeren yaş grupları** | Aileler politikası bütünüyle uygulanır. Seçilen |

Hangi yaş grubu kutularının işaretleneceği (5 ve altı, 6–8, 9–12, 13–15, 16–17, 18+ öneri: hepsi) B7'de konsoldaki güncel seçeneklerle kesinleşir.

### App Store: Kids Category (karar B7)

| Konu | A: Kids Category dışında | B: "Made for Kids" (Kids Category) |
|---|---|---|
| Kitle | 4 yaştan yetişkine bütün kitle tek uygulamada | Bir yaş bandı seçilir (5 ve altı, 6–8 ya da 9–11); uygulamanın kitlesi bir banda sığmaz |
| Keşif | Eğitim kategorisi | Kids'e ek olarak başka bir ana kategori de seçilebilir |
| Metadata | Ad, alt başlık, ikon, ekran görüntüsü ve açıklama ana kitlenin çocuklar olduğunu **ima edemez** (2.3.8, 5.1.4) | "Çocuklar için" denebilir (2.3.8) |
| Dış bağlantı, satın alma | 5.1 kuralları; çocuk verisi için yine özen | Yalnız ebeveyn kapısı arkasında (1.3) |
| Analitik, reklam | Bugün zaten yok; çocuklara yönelik uygulamada yine kullanılmamalı (5.1.4) | Üçüncü taraf analitik ve reklam olmamalı; kişisel ve cihaz bilgisi üçüncü tarafa gitmez (1.3) |
| Çevrimiçi sürüm (Dal 2) | 18+ yapay zekâ özelliği açık onayla mümkün (5.1.2(i)) | Üçüncü tarafa kişisel veri gönderen özellikler ciddi biçimde kısıtlanır; yapay zekâ özelliği büyük olasılıkla çıkarılmalı **[DANIŞMAN]** |
| Geri dönüş | Sonradan Kids'e girilebilir | Kullanıcılar bekler hâle gelince, kategori seçimi kaldırılsa da kurallara sonraki güncellemelerde uymak gerekir (1.3) |
| İnceleme | Olağan | Ek Kids incelemesi |

Kaynaklar (okuma 2026-12-22, resmî): https://developer.apple.com/app-store/review/guidelines/ (1.3, 2.3.8, 5.1.4) · https://developer.apple.com/app-store/categories/

B7'de yanıtlanacak sorular: A seçeneğinde Apple, tasarımı nedeniyle uygulamayı çocuklara yönelik sayar mı **[DANIŞMAN]**? Dal 2'nin yetişkin özellikleri korunmak isteniyor mu? Fiilî kullanımda çocuk payı ne bekleniyor?

## Karar

1. Play'de karma kitle beyan edilir ve Aileler politikası uygulanır.
2. Kids Category kararı B7'ye bırakılır; karar verilene kadar App Store metinleri A seçeneğine uygun yazılır (çocuk ima eden ifade yok). B seçilirse metinler güncellenir.

## Families denetimi (çevrimdışı sürüm)

| Gereklilik | Durum | Kanıt / açık |
|---|---|---|
| Gizlilik politikası (konsolda ve uygulama içinde) | **Eksik** | Taslak: `docs/magaza/gizlilik-politikasi-cevrimdisi.md`; adres bekleniyor; uygulama içinde yalnız özet var |
| Çocuktan ya da yaşı bilinmeyenden cihaz tanımlayıcısı aktarılmaması | Aktarım yok | `INTERNET` yok; bağımlılık raporu bitince teyit edilecek |
| Konum izni ve konum toplama yok | Uygun görünüyor | İzin listesi (`tool/izinli_android_izinleri.txt`) |
| Reklam yok (olsaydı yalnız Families onaylı SDK) | Reklam yok | `tool/sinir_kontrol.sh` |
| Bütün SDK'ların çocuklara uygunluğunun belgelenmesi | **Android ve Dart tamam; iOS bekliyor (B7)** | `docs/arastirma/a7-bagimlilik.md`: veri, tanımlayıcı ya da ağ kullanan bileşen görülmedi. Bu bir Google/Apple onayı değildir; Play SDK Index kaydı bakılmadı |
| Tarafsız yaş ekranı | Gerekmediği öngörülüyor: reklam ve veri toplayan SDK yok; yaş yine profil için sorulur | SDK teyidine bağlı **[DANIŞMAN]**. Yaş beyana dayanır |
| İçeriğin çocuklara uygunluğu | **Bekliyor** | Onaylı içerik yok; onaydan sonra korku, şiddet (ör. siyer savaşları), ceza anlatımı açısından yaş seviyesine göre gözden geçirilir **[İ]** |
| Mağaza metin ve görsellerinin doğru olması | Taslak hazır | `docs/magaza/magaza-metinleri.md` |
| Sosyal özellik, sohbet, kullanıcı içeriği paylaşımı yok | Uygun | Profil adları yalnız cihazda görünür |
| Ebeveyn kapısı | Var | `docs/09` §5; kimlik doğrulaması değildir |

## Yaş derecelendirme anketi ve IARC yanıt taslağı

Kesin soru metinleri yalnız mağaza konsollarında görülür; **doğrulanamadı**. Aşağıdakiler konu başlıklarına göre taslaktır; gönderimde her soru tek tek okunur.

| Konu | Taslak yanıt | Not |
|---|---|---|
| Uygulama türü / kategorisi (IARC) | Bilgi yarışması ya da eğitim; konsoldaki seçeneklere göre | |
| Şiddet, kan | Yok | Onaylı içerikte tarihî olay anlatımı varsa yeniden değerlendirilir |
| Korkutucu öğeler | Yok | Aynı not |
| Cinsellik, çıplaklık | Yok | |
| Kaba dil | Yok | |
| Uyuşturucu, alkol, tütün | Teşvik ya da kullanım tasviri yok | Sorularda haramlar bilgi olarak geçebilir; içerik onayından sonra yanıt gözden geçirilir |
| Kumar, benzetilmiş kumar, şans ödülü | Yok | Puan beceriye dayanır; para ya da ödül yok |
| Dinî içerik | Sorulursa **Evet**: İslam dinine dair eğitim içeriği | |
| Kullanıcılar arası etkileşim, mesajlaşma | Yok | |
| Kullanıcı içeriği paylaşımı | Yok | |
| Konum paylaşımı | Yok | |
| Kişisel bilgiyi üçüncü tarafla paylaşma | Yok | |
| Uygulama içi satın alma, reklam | Yok | |
| Sınırsız web erişimi | Yok | |
| Yapay zekâ / sohbet robotu | Yok (çevrimdışı sürümde Akıllı Rehber kural tabanlıdır) | Dal 2'de yeniden yanıtlanır |
| Apple "Parental Controls" | Hayır (öneri) | Ebeveyn kapısı içerik kısıtlayan bir veli denetimi değildir **[DANIŞMAN]** |
| Apple "Age Assurance" | Hayır | Yaş yalnız beyan edilir |

Beklenti (güvence değildir): içerikte hassas konu yoksa en düşük derecelendirme kademesi (ör. PEGI 3, Apple 4+). Sonucu IARC ve Apple hesaplar.

Kaynaklar (okuma 2026-12-22, resmî): https://support.google.com/googleplay/android-developer/answer/9859655?hl=en · https://developer.apple.com/help/app-store-connect/reference/app-information/age-ratings-values-and-definitions

## Sonuçlar

- Dal 1'e reklam, analitik, dış bağlantı ya da yeni SDK eklenirse bu kayıt yeniden değerlendirilir.
- Kids seçilirse Dal 2'nin kapsamı ve uygulama içi bağlantılar yeniden ele alınır.
