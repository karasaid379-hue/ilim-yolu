# Kapasite planı: İlim Yolu (öğrenci ekibi)

**Dönem:** Bahar dönemi, 14 hafta (Dal 1) + yaz/sonraki dönem (Dal 2) | **Ekip:** 4 kişi (varsayım; kendi sayınıza göre güncelleyin)

> Varsayımlar: Her öğrenci derse haftada ortalama 10 saat ayırıyor; bunun %75'i proje işine gidiyor (ders, sınav ve toplantı payı %25). Yapay zekâ aracı kod yazımını hızlandırır ama gözden geçirme, test, içerik onayı ve cihaz testleri insan zamanı ister. Değerleri ilk iki haftadan sonra gerçek verilerle güncelleyin.

## Mevcut kullanım (planlanan)

| Kişi / rol | Kapasite (saat/hafta) | Ayrılan | Boşta | Kullanım |
|---|---|---|---|---|
| Ekip üyesi 1: mobil/çekirdek (ilim_core, motor) | 10 | 7,5 | 2,5 | %75 |
| Ekip üyesi 2: arayüz/tasarım sistemi (ilim_ui, ekranlar) | 10 | 7,5 | 2,5 | %75 |
| Ekip üyesi 3: veri/içerik hattı + test (drift, icerik_cli) | 10 | 7,5 | 2,5 | %75 |
| Ekip üyesi 4: içerik ve kalite (soru yazımı, onay koordinasyonu, erişilebilirlik testleri) | 10 | 8 | 2 | %80 |
| Danışman hoca / editör (dış) | 2 | 2 | 0 | %100 |

## Kapasite özeti

- **Toplam kapasite:** 40 saat/hafta (ekip) + 2 saat/hafta (editör)
- **Ayrılan:** 30,5 saat/hafta (%76)
- **Boşta:** 9,5 saat/hafta (%24): sürprizler, sınav haftaları, cihaz sorunları için tampon
- **Aşırı yüklü:** Editör (%100), içerik onayı darboğaz riski

## Yaklaşan iş

| Aşama | Başlangıç | Bitiş | Gereken kaynak | Açık |
|---|---|---|---|---|
| A0 İskelet | Hafta 1 | Hafta 1 | 1 kişi | Karşılanıyor |
| A1 İçerik hattı | Hafta 2 | Hafta 3 | 1 kişi | Karşılanıyor |
| A2 Tasarım sistemi | Hafta 2 | Hafta 4 | 1,5 kişi | Karşılanıyor |
| A3 Profil + ana ekran | Hafta 4 | Hafta 6 | 2 kişi | Karşılanıyor |
| A4 Yarışma motoru | Hafta 6 | Hafta 8 | 2 kişi | Karşılanıyor |
| B0 Sunucu (erken YZ hattı) | Hafta 7 | Hafta 8 | 1 kişi | A5/A6'dan kayma |
| B5 Akıllı Rehber çevrimiçi (erken YZ hattı) | Hafta 8 | Hafta 11 | 1 kişi | Sunum için kritik |
| B6 YZ avatarı (isteğe bağlı; yapay zekâ kısmı 18+) | Hafta 11 | Hafta 12 | 0,5 kişi | Sığmazsa ertelenir |
| Yapay zekâ sunumu | Hafta 12 | Hafta 12 | Ekip | `docs/13-yapay-zeka-sunumu.md` |
| A5 Sonuç + sıralama | Hafta 9 | Hafta 10 | 1,5 kişi | Sınav haftasıyla çakışabilir |
| A6 Ses + erişilebilirlik | Hafta 9 | Hafta 11 | 1 kişi | Karşılanıyor |
| A7 Test + mağaza | Hafta 12 | Hafta 14 | 4 kişi | 300 onaylı soru şartı: **açık** |
| İçerik (sürekli) | Hafta 1 | Hafta 14 | 1 kişi + editör | Haftada ~25 onaylı soru gerekir |

## Darboğazlar

- **İçerik onayı:** 300 onaylı soru / 12 hafta ≈ haftada 25 soru; editörün haftalık 2 saati ile sınırda (soru başına ~5 dk inceleme).
- **Cihaz testleri:** iOS cihaz ve Mac erişimi kısıtlıysa A6/A7 gecikebilir.
- **Ara sınav ve final haftaları:** kapasite %50'ye düşer.

## Öneriler

1. İçerik onayını erken başlatın: A1 bittiğinde editörle haftalık 30 dakikalık sabit bir inceleme saati.
2. Dal 1 yayın hedefini "300 onaylı soru"ya bağlayın; yoksa yayını 2 hafta kaydırın, kapsamı kısmayın.
3. A5 ile A6'yı paralel yürütün (farklı kişiler).
4. Erken YZ hattı (B0, B5, isteğe bağlı B6) Hafta 7–12'de A5–A7 ile paralel yürür ve kullanım oranını yaklaşık %95'e çıkarır: A6 bir hafta kayabilir, sığmazsa B6 ertelenir. Dal 2'nin geri kalanını dönem sonrasına planlayın; B0–B3 için 2 kişi × 6 hafta, B4–B7 için 2 kişi × 6 hafta.

## Senaryolar

| Senaryo | Sonuç |
|---|---|
| Hiçbir şey değişmezse | Dal 1 kod tarafı 14 haftada biter; onaylı soru sayısı muhtemelen 200–250'de kalır |
| İkinci bir editör eklenirse | Haftada ~45 onaylı soru; 300 hedefine Hafta 9'da ulaşılır |
| Oyun teması ertelenirse (yalnızca Cam + Modern) | A2–A4'te ~%20 zaman kazanılır; çocuk kitlesi için çekicilik azalır |
| Dal 2 sunucu ve yapay zekâ maliyeti | Küçük bir VPS + yönetilen PostgreSQL ya da Serverpod Cloud; seçenekler, KVKK uygunluğu ve maliyet ADR 0020'de (Önerildi, danışman onayı bekliyor); Türkiye/AB sağlayıcı fiyatları **araştırılacak** (henüz yapılmadı) |

## Dal 2 sunucu kapasitesi (B7 yük testi hedefleri)

- 2.000 eşzamanlı aktif kullanıcı, dakikada 6.000 tur yükleme, sıralama sorgusu p95 < 200 ms.
- Tur yükleme boyutu ~2–5 KB; günde 20.000 tur ≈ 100 MB/gün ham veri (90 gün saklama ≈ 9 GB).

## Dal 2 barındırma bütçe notu (B0, ADR 0020)

Bilinen tek fiyat verisi Serverpod Cloud'a aittir (kaynak: serverpod.dev/pricing ve docs.serverpod.dev/cloud, 2026-12-18 okuması, sayfalarda tarih yok; ayrıntı ve alıntılar: `docs/arastirma/2026-12-18-b0-surum-dogrulama.md` §6; fiyatlar değişebilir, bütçeye girmeden önce yeniden okunur):

- **Starter** 5 $/ay (1 küçük podlet, 1 küçük veritabanı, 5 $ kullanım kredisi, Future call yok). **Growth** 20 $/ay + kullanım. Yedeğin hangi planda olduğu, süresi ve Starter'da olup olmadığı bilinmiyor [DOĞRULANMADI: kaynak sayfada yok, Serverpod'a sorulacak]; fiyat sayfasında yalnız "Backup storage 0,56 $/GB" ek kalemi var.
- Kullanım: podlet S 0,026 $/saat, veritabanı S 0,043 $/saat, veritabanı depolama 0,56 $/GB/ay (başlatılan GB bloğu başına).
- Kaba üst sınır örneği (tahmin; yedek ve Growth'a dahil kota dahil değil, kur ve vergi hariç): Growth + sürekli açık bir podlet S + bir veritabanı S ≈ 70 $/ay; ham veri için 90 günde ≈ 9 GB × 0,56 ≈ 5 $/ay; toplam ≈ **75 $/ay (tahmin; yedek ve kota dahil değil)**. S boyutunun yukarıdaki yük hedeflerini (2.000 eşzamanlı kullanıcı, dakikada 6.000 tur) karşılayıp karşılamadığı bilinmiyor; B7 yük testi ölçer.
- Serverpod Cloud Frankfurt'ta (AB) çalışır; bu, Türkiye'de tutulduğu anlamına gelmez, KVKK m.9 aktarım değerlendirmesi gerekir (ADR 0020, danışman onayı bekliyor).
- Türkiye yerel sağlayıcıları, AB yönetilen sağlayıcıları ve kendi VPS için maliyet **araştırılacak**. Öğrenci bütçesinin sayısal tavanı bu belgede yok; kullanıcıdan alınacak.
