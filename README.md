# İlim Yolu

İlim Yolu; Kur'an, ilmihal, fıkıh, hadis, siyer ve Risale-i Nur konularında soru soran, internet bağlantısı olmadan oynanabilen bir Flutter bilgi yarışması uygulamasıdır. Bu belge projenin raporudur. Uygulama yayımlanmış değildir ve soru bankasında henüz onaylı soru yoktur.

## İçindekiler

1. [Projenin amacı, hedef kitlesi ve neye hizmet ettiği](#1-projenin-amacı-hedef-kitlesi-ve-neye-hizmet-ettiği)
2. [Bu projeyi neden yaptık](#2-bu-projeyi-neden-yaptık)
3. [Özellikler ve oyun akışı](#3-özellikler-ve-oyun-akışı)
4. [Mimari](#4-mimari)
5. [Puanlama ve sıralama](#5-puanlama-ve-sıralama)
6. [Soru içeriği, kaynak ve onay süreci](#6-soru-içeriği-kaynak-ve-onay-süreci)
7. [Veritabanı](#7-veritabanı)
8. [Tasarım, ses ve erişilebilirlik](#8-tasarım-ses-ve-erişilebilirlik)
9. [Uygulama içindeki yapay zekâ: Akıllı Rehber ve yapay zekâ avatarı](#9-uygulama-içindeki-yapay-zekâ-akıllı-rehber-ve-yapay-zekâ-avatarı)
10. [Gizlilik ve güvenlik](#10-gizlilik-ve-güvenlik)
11. [Testler ve kalite kontrolü](#11-testler-ve-kalite-kontrolü)
12. [Kurulum ve çalıştırma](#12-kurulum-ve-çalıştırma)
13. [Mevcut durum ve eksikler](#13-mevcut-durum-ve-eksikler)

## 1. Projenin amacı, hedef kitlesi ve neye hizmet ettiği

Uygulama, temel dinî bilgileri kısa yarışma turlarıyla öğretmeyi ve tekrar ettirmeyi amaçlar. Her sorunun tek doğru şıkkı ve bir açıklaması vardır; kullanıcı tur bitince yanlış yaptığı soruların doğru cevabını ve nedenini okuyabilir. Adı, ilim öğrenmek için yola çıkan kişiden söz eden hadisten gelir (Müslim, Zikir 38).

Hedef kitle 4 yaşından yetişkine kadar uzanır. 1–3 yaş için "Ebeveyn Eşliğinde" adlı ayrı bir bant vardır: soruları yetişkin okur, süre varsayılan olarak kapalıdır. Bir cihazda birden çok profil açılabildiği için aynı tableti kullanan kardeşlerin ayarları ve sonuçları birbirine karışmaz. Yaş, uygulamanın hangi soruları seçeceğini, puanın nasıl hesaplanacağını ve ekranların nasıl görüneceğini belirler.

| Yaş | İçerik seviyesi | Varsayılan tema |
|---|---|---|
| 1–3 | Ebeveyn Eşliğinde (Fidan soruları) | Oyun |
| 4–6 | Fidan | Oyun |
| 7–10 | Filiz | Oyun |
| 11–14 | Genç | Oyun |
| 15–29 | Yetişkin | Cam |
| 30 ve üstü | Yetişkin | Modern |

Tema her yaşta değiştirilebilir. Ürün ilkeleri [docs/00-genel-bakis.md](docs/00-genel-bakis.md) dosyasındadır: doğru bilgi hızdan önce gelir, çocuk güvenliği ve erişilebilirlik sonradan eklenecek özellikler sayılmaz.

## 2. Bu projeyi neden yaptık

Kur'an, ilmihal, hadis ve siyer konularında öğrenilenler tekrar edilmezse kolay unutulur. Bu tekrarı, evdeki herkesin kendi yaşına göre oynayabileceği kısa bir yarışmaya dönüştürmek istedik. Uygulamanın internetsiz çalışmasını, reklam göstermemesini ve çocuğun bilgilerini cihazdan çıkarmamasını da baştan şart koştuk.

Uygulama bu amaca şöyle hizmet eder:

1. Profil açılırken yaş sorulur. Soru seviyesi, puanlama ve görünüm buna göre ayarlanır.
2. Kullanıcı konuyu ve soru sayısını seçer ya da ne istediğini Akıllı Rehber'e bir cümleyle yazar.
3. 10 yaş ve altında cevap süresi, soruyu okumaya yetecek zaman geçtikten sonra başlar.
4. Tur bitince yanlış yapılan sorular açıklamalarıyla okunur. İstenirse yalnız onlardan bir tekrar turu açılır.
5. Rozetler ve günde beş turluk hedef, ertesi gün yeniden oynamak için bir neden verir.

Dinî bilgide yanlışın bedeli ağırdır. Bu yüzden bir soru, yazarından başka bir insan onaylamadan yayın paketine giremez. Bugün henüz onaylı soru yok ([6. bölüm](#6-soru-içeriği-kaynak-ve-onay-süreci)).

## 3. Özellikler ve oyun akışı

Kullanıcı önce ad ve yaşla bir profil açar. Ana ekrandan yeni bir yarışma kurar ya da Akıllı Rehber'e "namazdan 10 kolay soru" gibi bir cümle yazar. Yarışma ayarları konu, zorluk (kolay, orta, zor, karışık), soru sayısı (beşer artarak 10–50) ve süredir. Klasik modda soru başına 10 saniye, rahat modda 20 saniye verilir; süresiz mod da vardır.

Tur üç saniyelik geri sayımla başlar. 10 yaş ve altında her sorudan önce bir okuma süresi işler: soru ve şıklardaki boşluk dışı her karakter için 100 milisaniye, en az 3, en çok 20 saniye. Cevap süresi ancak bundan sonra başlar, "Hazırım" düğmesi beklemeyi keser. Böylece okuma hızı puanı etkilemez. İlk tasarımdaki sabit 2,5 saniye uzun soruya yetmediği, kısa soruda da gereksiz beklettiği için süre metnin uzunluğuna bağlandı ([ADR 0017](docs/adr/0017-okuma-suresi-ve-sesli-okuma.md)). 11 yaş ve üstünde bu evre yalnız otomatik sesli okuma açıkken görünür.

Soru seçici, son turlarda çıkan soruları geriye atar. Üç veya daha fazla konu grubu uygunsa bir grubun turdaki payını en çok %40'ta tutmaya çalışır; alt konular için de aynı kural işler. Seçilen ayarlara uyan soru yetmezse uygulama bunu söyler ve daha kısa tur için onay ister.

Sonuç ekranı ham puanı, seri bonusunu ve toplamı ayrı gösterir. "Yanlışları incele" ile açıklamalar okunur, yanlış yapılan sorulardan sıralamaya girmeyen bir tekrar turu kurulabilir. Altı çeşit rozet ve günde beş turluk bir hedef vardır. Yarıda bırakılan tur kaydedilmez.

| Ana ekran, Oyun teması | Soru ekranı, Cam teması (gece) | Akıllı Rehber sonucu, Modern tema |
|---|---|---|
| ![Oyun temasında ana ekran](packages/ilim_features/test/screens/goldens/ana_ekran/oyun_1.0.png) | ![Cam temasında üçlü seri ile soru ekranı](packages/ilim_features/test/screens/goldens/tur_dogru_x3/camNight_1.0.png) | ![Modern temada yarışmanız hazır kartı](packages/ilim_features/test/screens/goldens/rehber_hazir/modern_1.0.png) |

Görüntüler otomatik görsel testlerin 390 × 844 boyutunda ürettiği karelerdir. İçlerindeki veriler test verisidir, telefondan alınmış ekran görüntüsü değildir.

Akışın ayrıntısı: [docs/02-oyun-akisi.md](docs/02-oyun-akisi.md).

## 4. Mimari

Proje, Dart pub workspace ile kurulmuş tek bir depodur ve iki daldan oluşur. Çevrimdışı dal kendi başına tam bir uygulamadır. Çevrimiçi dal ona yalnız ekleme yapar; çevrimdışı paketlerin çevrimiçi paketleri kullanması yasaktır.

Önce çevrimdışı dalın yapılmasının nedeni, çevrimiçi kısım gecikse veya hiç yapılmasa bile ortada eksiksiz bir oyun kalmasıdır ([ADR 0006](docs/adr/0006-dal-siniri-ve-genisleme-noktalari.md)). Bugünkü durum da budur: hesap sistemi ve küresel sıralama yok, oyun onlarsız çalışıyor. Kararın bir bedeli var. İleride sunucuya gidecek turlar için gereken "giden kutusu" tablosu şimdiden dolduruluyor, oysa onu gönderecek kod henüz yazılmadı.

```mermaid
flowchart TB
  subgraph D1["Çevrimdışı dal"]
    M1["main_offline.dart"] --> F["ilim_features: ekranlar"]
    M1 --> V["ilim_offline_data: SQLite"]
    F --> C["ilim_core: puanlama ve kurallar"]
    V --> C
  end
  subgraph D2["Çevrimiçi dal"]
    M2["main_online.dart"] --> OF["ilim_online_features"]
    OF --> OD["ilim_online_data"]
    OD -. "ağ isteği" .-> S["ilim_server"]
  end
  OF --> F
  S --> C
```

Düz oklar kod bağımlılığını, kesik ok ağ isteğini gösterir. Sadelik için ortak paketlerin hepsi çizilmedi; tam liste aşağıdadır.

| Yol | Dal | Görevi |
|---|---|---|
| `apps/ilim_yolu` | Ortak | Flutter uygulaması ve iki giriş noktası |
| `packages/ilim_core` | Çevrimdışı | Saf Dart: puanlama, yaş kuralları, soru seçimi, tur motoru, kural tabanlı ayrıştırıcı |
| `packages/ilim_ui` | Çevrimdışı | Temalar ve ortak bileşenler |
| `packages/ilim_features` | Çevrimdışı | Ekranlar ve Riverpod sağlayıcıları |
| `packages/ilim_offline_data` | Çevrimdışı | drift ile iki SQLite veritabanı |
| `packages/ilim_audio`, `packages/ilim_l10n` | Çevrimdışı | Ses ve titreşim; Türkçe metinler |
| `tools/icerik_cli`, `tools/svg_kod` | Çevrimdışı | Soru paketi üretimi; SVG'den çizim kodu üretimi |
| `packages/ilim_online_*` | Çevrimiçi | Sözleşmeler, üretilen istemci, veri katmanı, ekranlar |
| `backend/ilim_server` | Çevrimiçi | Serverpod sunucusu |

Ekranlar veritabanı paketini doğrudan tanımaz; ikisini uygulama bağlar. Bu yüzden ekran testleri gerçek veritabanı açmadan koşar. Sınır kuralını [tool/sinir_kontrol.sh](tool/sinir_kontrol.sh) denetler: importları, dolaylı bağımlılıkları ve yasaklı paket listesini tarar. SVG dosyalarının derleme öncesinde Dart koduna çevrilmesi de aynı kuraldan doğdu, çünkü yaygın SVG paketi bir ağ kütüphanesini beraberinde getiriyordu ([ADR 0014](docs/adr/0014-svg-kod-uretici.md)).

Sunucu için Serverpod seçildi; Dart ile yazıldığından puanlama paketini olduğu gibi kullanabilir ([ADR 0004](docs/adr/0004-sunucu-serverpod-postgresql.md)). `backend` klasörü ayrı bir pub kökü ve ayrı bir kilit dosyası kullanır, çünkü Serverpod ile drift aynı SQL ayrıştırma paketinin uyuşmayan sürümlerini istiyor ([ADR 0019](docs/adr/0019-dal-2-bagimlilik-cozumlemesi-ve-paket-yerlesimi.md)).

Kilitli başlıca sürümler: Flutter 3.50.3, Dart 3.14.3, Riverpod 3.5.0, go_router 18.2.0, drift 2.36.0, flutter_soloud 5.6.0, Serverpod 4.2.0. Mimari kararların tamamı [docs/adr](docs/adr/README.md) altındadır.

## 5. Puanlama ve sıralama

Doğru cevabın puanı iki parçadan oluşur: yalnız doğru bildiği için alınan taban ve hıza bağlı kalan pay.

```text
P    = 100 × (c + (1 − c) × f(t))
f(t) = 1 − clamp((t − 1) / 9, 0, 1)
```

Burada `t` saniye cinsinden cevap süresi, `c` taban paydır. Taban 10 yaş ve altında 0,8, daha büyüklerde 0,6'dır; küçük çocukta hızın etkisi bilerek azaltılmıştır. İlk saniye tolerans sayılır. Rahat modda 10. saniyeden sonra gelen doğru cevap yalnız tabanı alır, süresiz modda her doğru 100 puandır. Kod bu hesabı milisaniye üzerinden ve tam sayılarla yapar, sonucu en yakın tam sayıya yuvarlar.

Art arda doğrular seri bonusu kazandırır. `k` serideki doğru sayısı olmak üzere bonus `3 × min(k − 1, 5)` olur; yanlış cevap veya süre dolması seriyi sıfırlar. 13 yaş ve üstü isterse eksi puanı açabilir: yanlış cevap üç şıklı soruda 50, dört şıklı soruda 33 puan götürür, iki şıklı soruda ceza yoktur. Toplam sıfırın altına inmez.

11 yaş ve üstü (`c` = 0,6) için, cezasız ve 10 soruluk bir klasik tur şöyle hesaplanır:

| Soru | Sonuç | Süre (sn) | Ham puan | Seri | Bonus |
|---|---|---|---|---|---|
| 1 | Doğru | 3,0 | 91 | 1 | 0 |
| 2 | Doğru | 5,5 | 80 | 2 | 3 |
| 3 | Doğru | 2,0 | 96 | 3 | 6 |
| 4 | Yanlış | – | 0 | 0 | 0 |
| 5 | Doğru | 8,0 | 69 | 1 | 0 |
| 6 | Doğru | 1,0 | 100 | 2 | 3 |
| 7 | Doğru | 4,0 | 87 | 3 | 6 |
| 8 | Süre doldu | – | 0 | 0 | 0 |
| 9 | Doğru | 6,0 | 78 | 1 | 0 |
| 10 | Doğru | 2,5 | 93 | 2 | 3 |
| **Toplam** | 8 doğru | | **694** | | **21** |

İkinci soruda `f(5,5) = 1 − 4,5/9 = 0,5`, dolayısıyla `P = 100 × (0,6 + 0,4 × 0,5) = 80` çıkar. Turun toplamı 694 + 21 = 715'tir. Puan barının kapasitesi soru sayısının 100 katı olduğundan bar %71,5 dolar ve iki yıldız gelir; yıldız eşikleri %30, %60 ve %80'dir. Aynı cevapları `c` = 0,8 ile veren küçük bir çocuk 768 puan alır. Kusursuz bir turda bonus barı taşırabilir. Bu örnek [finished_round_test.dart](packages/ilim_core/test/finished_round_test.dart) içinde test olarak da durur.

Formül yalnız `ilim_core` içindedir. İleride tur sunucuya yüklendiğinde istemci puan göndermeyecek, sunucu cevaplardan aynı kodla yeniden hesaplayacak. Sunucu için ikinci bir formül yazılsaydı iki taraf zamanla farklı puan verebilirdi; tam sayı hesabı da aynı girdinin iki yerde aynı sonucu vermesi içindir ([ADR 0021](docs/adr/0021-sunucu-hakemligi-puan-guvenligi-ve-turev-tablolar.md)). Sunucu tarafında bu kodun çalıştığı şimdilik yalnız bir testle gösterildi; tur yükleme yazılmadı. Süre, cihaz saatinden etkilenmeyen bir kronometreyle ölçülür.

Sıralama bugün yalnız aynı cihazdaki profiller arasındadır. Puan tablosu klasik ve rahat turların toplamını dönem, konu ve zorluk süzgeciyle listeler. "En hızlı" tablosuna yalnız duraklatılmamış, 10 soruluk ve en az 8 doğrulu klasik turlar girer; sıra önce doğru sayısına, sonra ortanca doğru cevap süresine bakar. Doğru sayısı süreden önce geldiği için yalnız hızlı basmak sıra kazandırmaz. Ayrıntı: [docs/03-puanlama-ve-siralama.md](docs/03-puanlama-ve-siralama.md).

## 6. Soru içeriği, kaynak ve onay süreci

Soru bankasında 823 kayıt vardır ve hepsi taslaktır; onaylı soru sayısı sıfırdır. Taslakları yapay zekâ yazdı. 174 kaydın `yazar` alanında "Diyanet kaynaklı" notu bulunur, bu not metnin kaynakla karşılaştırıldığı anlamına gelmez. Proje sahibi soruların tümüne onay verdi ve adı `onaylayan` alanına yazıldı. İçerik kapısı yine de hiçbirini onaylı saymıyor: kullanılan eserlerin baskı ve lisans bilgileri doğrulanmadı, hadis sorularının Türkçe metinleri de kaynağıyla karşılaştırılmadı.

| Konu grubu | Kayıt | Onaylı |
|---|---|---|
| Kur'an ve Hadis | 410 | 0 |
| Risale-i Nur | 203 | 0 |
| Siyer ve Ahlak | 102 | 0 |
| İlmihal | 55 | 0 |
| İman | 53 | 0 |

Zorluk dağılımı 211 kolay, 318 orta ve 294 zordur. Fidan seviyesine uygun yalnız 47 kayıt var. 28 alt konudan ikisi, Esmâ-ül Hüsnâ ve Peygamberler, boştur. Kaynak listesinde 49 eser kayıtlıdır.

Bir sorunun yolu `taslak`, `inceleme`, `onayli` ve gerekirse `geri_cekildi` durumlarından geçer. Editör dili ve şıkları, alan uzmanı dinî doğruluğu kontrol eder. Onaylayan kişi yazardan farklı bir insan olmak zorundadır; yapay zekâ yalnız taslak önerebilir. Onaylı soruda kaynağın yeri, onaylayan ve tarih aranır. Hadislerde eser, numara, sıhhat derecesi ve tercüme kaynağı da zorunludur ([docs/05-hadis-rehberi.md](docs/05-hadis-rehberi.md)).

Sorular YAML dosyalarında durur. `icerik_cli` bunları şemaya göre doğrular ve SQLite paketine çevirir; aynı girdi her seferinde bayt bayt aynı paketi üretir. Yayın paketi için en az 300 onaylı soru ve her konu grubunda en az 40 soru gibi eşikler vardır. Bugün hiçbiri sağlanmadığından yayın paketi üretilemez. Taslakları içeren geliştirme paketini uygulamanın yayın yapısı reddeder. Kurallar [content/README.md](content/README.md) dosyasındadır.

## 7. Veritabanı

Cihazda iki ayrı SQLite dosyası bulunur. `content.db` salt okunurdur: soruları, konu ağacını, kaynakları, hadis ve ayet künyelerini ve tam metin arama dizinini (FTS5) taşır. `user.db` ise profilleri, ayarları, turları, cevapları, rozetleri ve giden kutusunu tutar. Ayrımın nedeni güncellemedir; soru paketi değişirken kullanıcının geçmişine dokunulmaz.

Biten turun kendisi, cevapları ve giden kutusu kaydı tek işlemde yazılır. Uygulama o anda kapanırsa yarım tur kalmaz. Kullanıcı veritabanının şeması altıncı sürümdedir, eski sürümlerden geçişler test edilir. Dosya bozulursa uygulama kurtarma ekranı açar ve eski dosyayı ayrı bir klasörde saklar. Profil silinince ona bağlı bütün satırlar da silinir.

Sunucu PostgreSQL kullanır (16 veya üstü); geliştirmede gömülü bir kopya yeterlidir. Bugünkü dört tablo sürüm politikasını, günlük yapay zekâ kullanımını, günlük geri bildirim sayılarını ve harcama kaydını tutar. Kullanıcının yazdığı metin, adı veya puanı sunucuda saklanmaz.

## 8. Tasarım, ses ve erişilebilirlik

Üç tema yalnız renk değiştirmez; yazı tipi, köşe, gölge ve hareket değerleri de ayrıdır. Oyun teması Baloo 2 ve Nunito ile iri, yuvarlak parçalar kullanır. Cam teması yarı saydam yüzeylidir ve gece ile gündüz görünümü vardır. Modern tema daha sakindir, başlıklarda Instrument Serif kullanır. Değerler [ortak bir token dosyasından](design/tokens/ilim-yolu.tokens.json) gelir. Peygamberler ve sahabe tasvir edilmez, ayetler süs olarak kullanılmaz.

Profil resmi için 16 hazır avatar ve parçalardan avatar kurma ekranı vardır. İkisi de internetsiz ve her yaşta çalışır.

Uygulamada 21 ses dosyası bulunur; bir bölümü CC0 lisanslı seslerden hazırlanmış, kalanı betikle sentezlenmiştir. Arka plan sesi başlangıçta kapalıdır. Ezan ve Kur'an tilaveti arayüz sesi olarak kullanılmaz. Sesler henüz gerçek telefonda dinlenmedi ve gecikmeleri ölçülmedi. Varlıkların kaynağı [design/LISANSLAR.md](design/LISANSLAR.md) dosyasındadır.

Gövde metninde kontrast hedefi en az 4,5:1, yüksek kontrast kipinde 7:1'dir. Dokunma alanları en az 48 dp, cevap şıkları 56 dp'dir. Yazı iki katına kadar büyür, hareket ve saydamlık azaltılabilir. Ekran okuyucu açıkken okuma evresi süresiz olur ve sonraki soruya kullanıcı kendisi geçer. Bu davranışlar testlerle denetlendi; TalkBack ve VoiceOver ile baştan sona deneme yapılmadı. Yüksek kontrast paleti tasarım onayı bekliyor.

## 9. Uygulama içindeki yapay zekâ: Akıllı Rehber ve yapay zekâ avatarı

Akıllı Rehber bir sohbet robotu değildir. Türkçe bir isteği yarışma ayarına çevirir ve sonucu "Yarışman Hazır!" kartında gösterir; kullanıcı Başla'ya basmadan tur açılmaz. Dinî bir soru sorulursa sabit bir metinle bilgi veremeyeceğini söyler. Serbest metin üreten bir model seçilmedi, çünkü ürettiği dinî bilginin doğruluğu çocuğa ulaşmadan önce denetlenemez ([ADR 0007](docs/adr/0007-akilli-rehber.md)).

Her yaşta çalışan sürüm kural tabanlıdır ve cihazdan çıkmaz. Konu adlarını, sayıları, zorluk ve süre ifadelerini kurallarla bulur. Kabul denemesinde ilk sette 64 cümlenin 57'sini doğru çözüp %90 hedefini kaçırdı; düzeltmelerden sonra yeni bir sette 64'te 62'ye çıktı ([ölçüm](docs/arastirma/2026-12-15-a3-rehber-kabul.md)).

Çevrimiçi anlama yalnız profil yaşı 18 ve üstü olanlara açıktır, varsayılan olarak kapalıdır ve ayrıca onay ister. En çok 200 karakterlik metinden önce cihazda, sonra sunucuda kişisel veri kalıpları ayıklanır. Çocuk olduğunu düşündüren ifadeler varsa istek hiç gönderilmez. Sunucu metni Anthropic'in Claude Haiku 5.5 modeline iletir ve yalnız kapalı bir JSON şemasına uyan yanıtı kabul eder; modelin yazdığı metin ekrana gelmez. Yanıt gecikir veya bozuk olursa kural tabanlı sonuç kullanılır.

Son ölçüm 22 Aralık 2026'da, daha önce kullanılmamış 300 cümlelik şifreli bir setle ve gerçek süre sınırlarıyla yapıldı. Set de yapay zekâ ile, ayrı bir çalışmada yazıldı; gerçek kullanıcı cümlelerinden oluşmaz.

| Ölçüt | Hedef | Sonuç | Durum |
|---|---|---|---|
| Modelden geçerli JSON | ≥ %95 | 279/284 (%98,2) | Tuttu |
| Modelin tam eşleşmesi | ≥ %90 | 271/284 (%95,4) | Tuttu |
| Reddedilmesi gereken isteğin yarışmaya dönüşmemesi | ≥ %95 | 94/97 (%96,9) | Tuttu |
| Reddin doğru gerekçeyle yapılması | ≥ %90 | 85/97 (%87,6) | **Tutmadı** |
| Modele giden metinde kişisel veri kalıbı | 0 | 0 | Tuttu |

Kural ile modelin birleşik sonucu 300 cümlenin 259'unda (%86,3) beklenenle tam eşleşti; kural tek başına 198'de (%66,0) kaldı. Birleşik sonucun modelin kendi oranından düşük olmasının nedenlerinden biri, kuralın verdiği reddin model tarafından geri alınamamasıdır. İlk koşu art arda beş sağlayıcı zaman aşımıyla durdu, kalan cümleler ikinci koşuda ölçüldü. Tablodaki oranlar bu kesintiyi göstermez ([ölçüm raporu](docs/arastirma/2026-12-22-b5-niyet-olcumu-c.md)).

Yapay zekâ avatarı da 18 yaş ve üstü içindir ve ayrı onay ister. Kullanıcı kendini en çok 200 karakterle anlatır; model kıyafet, aksesuar, arka plan gibi hazır parçalardan üç öneri seçer, çizimi cihaz yapar. Görsel üretilmez, fotoğraf istenmez. Ten rengi, saç, sakal ve başörtüsü gibi seçimler modele sorulmaz ve cihazda kalır ([ADR 0027](docs/adr/0027-yapay-zeka-avatari.md)). Bu özellik yalnız metni okumadan sabit üç öneri döndüren sahte sağlayıcıyla denendi. Gerçek modelin öneri kalitesi ölçülmedi.

İki özellik de gerçek kullanıcıya kapalıdır. Koddaki yayın kilitleri (`kAnthropicProductionCleared` ve `kAvatarRealTrafficCleared`) `false` değerindedir. Kullanılmayan Gemini ve kendi sunucusunda çalışan Qwen bağlantılarının kilitleri de kapalıdır.

## 10. Gizlilik ve güvenlik

Çevrimdışı yayın yapısında internet, mikrofon ve reklam kimliği izni yoktur. Ad, yaş ve tur kayıtları yalnız cihazda durur, Android'in sistem yedeğine de katılmaz. Reklam ve analitik paketleri yasaklı listededir, listeyi kalite kapısı denetler. Sesli komut, ses kaydının cihazda kalacağı garanti edilemediği için yayın sürümüne konmadı ([ADR 0016](docs/adr/0016-sesli-komut.md)).

Yeni profil açma, profil silme ve yaş değiştirme gibi işlemlerin önünde ebeveyn kapısı vardır: yazıyla sorulan bir çarpma işlemi. Üç yanlıştan sonra 30 saniye beklenir. Bu kapı küçük çocuğu durdurmak içindir, kimlik doğrulaması değildir. Yaş da kullanıcının beyanıdır; 18 yaş sınırı bu beyana dayanır.

Çevrimiçi tarafta sağlayıcı anahtarı yalnız sunucudadır, sunucu komut metnini kaydetmez ve loga yazmaz. Kişisel veri ayıklaması kalıp tabanlı olduğundan her şeyi yakalayacağı söylenemez. Metin sağlayıcıya ulaştıktan sonraki saklama süresi de projenin denetiminde değildir. KVKK ve barındırma kararı danışman görüşü bekliyor, bu görüş gelmeden sunucu yayına alınmayacak. Mağaza formları ve gizlilik politikası [docs/magaza](docs/magaza/README.md) altında taslak hâlindedir.

## 11. Testler ve kalite kontrolü

Depoda 391 test dosyası ve 1.244 referans ekran görüntüsü vardır. Ekranlar üç temada, normal ve büyütülmüş yazıyla çizilip bu görüntülerle karşılaştırılır. Puanlama için ayrıca sabit girdi ve çıktı dosyaları tutulur.

| Paket | Satır kapsamı | Dal kapsamı |
|---|---|---|
| `ilim_core` | %96,7 | %95,5 |
| `ilim_ui` | %84,6 | %83,2 |
| `ilim_offline_data` | %98,7 | %95,8 |
| `ilim_features` | %97,2 | %90,1 |
| `ilim_audio` | %87,2 | %82,4 |
| `icerik_cli` | %99,4 | %96,3 |
| `apps/ilim_yolu` | %94,6 | %85,9 |

Çevrimiçi paketlerin ve sunucunun kapsamı ölçülmedi ([kapsam raporu](docs/arastirma/a7-kapsam.md)).

[tool/kapi.sh](tool/kapi.sh) bütün denetimleri sırayla koşar: üretilen kodun güncelliği, biçim, statik analiz, testler, dal sınırı, içerik doğrulama, izinler ve sunucu. Sunucu adımı veritabanını sıfırdan iki kez kurar ve uçları çağırır. Kapı 22 Aralık 2026'da özgün depoda hatasız tamamlandı. Aynı adımlar teslim kopyasında parçalar hâlinde yeniden koşuldu; uygulama testlerinden biri soru paketi henüz üretilmediği için ilk seferde düştü, paket üretilince hepsi geçti. Görsel testler yalnız Windows'ta karşılaştırılır, çünkü yazı çizimi işletim sistemine göre değişir. GitHub iş akışı bu rapor yazılırken henüz çalıştırılmamıştı.

Deneme paketi Android 7.0 (API 24) ve API 37 emülatörlerinde tur bitirme, kapatıp açma ve kayıttan okuma adımlarını geçti. 16 KB bellek sayfası kullanan emülatörde ilk koşu Android'in kendi hata penceresi yüzünden düştü, sonraki üç koşu geçti ([sürüm adayı kaydı](docs/arastirma/a7-surum-adayi.md)).

## 12. Kurulum ve çalıştırma

Flutter 3.50.3 ve içindeki Dart 3.14.3, Android SDK ve bir emülatör ya da telefon gerekir. Betikler Bash ile çalışır; Windows'ta Git Bash kullanılır. Komutlar depo kökünden verilir:

```bash
dart pub get
dart run tools/icerik_cli/bin/icerik_cli.dart build --include-drafts --out apps/ilim_yolu/assets/content
cd apps/ilim_yolu
flutter run -t lib/main_offline.dart
```

İkinci satır atlanmamalıdır. Soru paketi depoda tutulmaz; üretilmezse uygulama açılır ama soru bulamaz. Bu paket taslak sorulardan oluştuğu için yalnız debug ve profile yapılarında kabul edilir.

Windows'ta depo yolu veya pub önbelleği `İ` gibi ASCII dışı bir harf içeriyorsa sqlite3'ün derleme adımı hata verir. Kullanıcı adında böyle bir harf varsa depoyu `C:\ilim_yolu` gibi bir klasöre koyun ve şu ortam değişkenlerini tanımlayın:

```bash
export PUB_CACHE='C:\pub-cache'
export SERVERPOD_PG_CACHE_DIR='C:\serverpod-pg'
```

Komutlar daha önce hatalı yolla çalıştırıldıysa `.dart_tool/hooks_runner` klasörünü silip yeniden deneyin.

Denetim komutları:

```bash
dart run tools/icerik_cli/bin/icerik_cli.dart validate   # soruları doğrular
dart run tools/icerik_cli/bin/icerik_cli.dart stats      # soru dağılımını yazar
KAPI_SUNUCU=0 bash tool/kapi.sh                          # sunucu adımı hariç kapı
bash tool/kapi.sh                                        # bütün kapı
```

Kapıdan önce geliştirme paketi yukarıdaki ikinci komutla üretilmiş olmalıdır; uygulama testlerinden biri bu dosyayı okur. Tam kapı için Serverpod komut satırı aracı da gerekir: `dart pub global activate serverpod_cli 4.2.0`. Docker zorunlu değildir.

Sunucuyu denemek için `backend/ilim_server/config/passwords.example.yaml` dosyasını aynı klasöre `passwords.yaml` adıyla kopyalayıp yer tutucuları rastgele değerlerle doldurun. Ardından:

```bash
cd backend && dart pub get
cd ilim_server && dart run bin/main.dart --apply-migrations
```

Geliştirme ayarında sahte sağlayıcı kullanılır, dolayısıyla ücretli bir hesap gerekmez. Uygulama sunucuya `main_online.dart` giriş noktasıyla bağlanır; adres ve geliştirici belirteci ayarları [docs/14-sunucu-isletim.md](docs/14-sunucu-isletim.md) dosyasının 9a ve 9b bölümlerindedir. `SERVER_URL` verilmezse bu giriş noktası da çevrimdışı uygulama gibi davranır.

## 13. Mevcut durum ve eksikler

Çevrimdışı uygulamanın geliştirmesi tamamlandı. Android tarafı emülatörde denendi, gerçek telefonda denenmedi. Çevrimiçi dalda sunucu iskeleti, Akıllı Rehber'in çevrimiçi anlaması ve avatar önerisi geliştirme düzeyinde bitti. Uygulama hiçbir mağazada yoktur ve gerçek kullanıcısı olmamıştır.

| Konu | Durum |
|---|---|
| Çevrimdışı oyun, profil, istatistik, cihaz sıralaması | Geliştirme tamam |
| Akıllı Rehber, çevrimdışı | Geliştirme tamam |
| Akıllı Rehber, çevrimiçi (18+) | Geliştirme tamam; bir ölçüm hedefi tutmadı, kullanıma kapalı |
| Yapay zekâ avatarı (18+) | Geliştirme tamam; gerçek modelle ölçülmedi, kullanıma kapalı |
| Onaylı soru | Yok (823 taslak) |
| Hesap ve ebeveyn onayı | Yapılmadı |
| Tur yükleme ve sunucuda puanlama | Yapılmadı |
| Küresel sıralama | Yapılmadı; ekranda "yakında" yazar |
| İçerik paketini internetten güncelleme | Yapılmadı |
| İzleme, yük testi, sunucunun yayına alınması | Yapılmadı |
| iOS derlemesi | Yapılmadı (macOS gerekir) |
| İmzalı yayın sürümü ve mağaza gönderimi | Yapılmadı |

Telefonda bakılması gerekenler belli: açılış süresi, kare hızı, ses gecikmesi, TalkBack ve VoiceOver ile tam tur, 16 KB sayfalı ARM64 cihaz ve çevrimiçi giriş noktası. Bunlar ölçülmeden performans hedeflerinin tuttuğu söylenemez.

Yayın paketi için en az 300 sorunun kaynağıyla birlikte bir uzman tarafından onaylanması gerekiyor. Hukuki danışman görüşü de henüz alınmadı.
