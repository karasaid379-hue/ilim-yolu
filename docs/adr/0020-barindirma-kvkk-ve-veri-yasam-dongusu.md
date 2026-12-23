# 0020 · Barındırma, KVKK ve veri yaşam döngüsü

- **Durum:** Önerildi, **danışman onayı bekliyor**. Bu kayıttaki hukuki maddeler kesin hüküm değildir; üretime dağıtım danışman onayına kadar **kapalıdır**.
- **Tarih:** 2026-12-18
- **Aşama:** B0 (kayıt); uygulama B1, B2, B3, B7

## Bu belgenin sınırı ve işaretler

Bu kayıt hukuki görüş değildir (`docs/09-gizlilik-ve-magaza.md` §başlık). Teknik tasarım kararları (hangi veri tutulur, hangisi tutulmaz, hangi tablo ne zaman silinir) mühendislik önerisidir. Hukuki dayanak, süre ve aktarım mekanizması maddeleri bir hukuk danışmanı tarafından onaylanmadan kesinleşmez. İki işaret kullanılır:

- **[DANIŞMAN]** danışman onayı bekliyor (hukuki hüküm yok; öneri ve seçenek var).
- **[ARAŞTIRILACAK]** Barındırma ve KVKK araştırması henüz yapılmadı; bilgi ya da fiyat doğrulanmadı, uydurulmadı.

Bilinen tek fiyat verisi Serverpod Cloud'a aittir (aşağıda, kaynak ve tarihle, "tahmin" etiketiyle).

## Bağlam

B0 yalnız `app_version_policy` tablosunu kurar; kişisel veri tutmaz. Ama B1 (hesap), B2 (tur yükleme) ve B3 (sıralama) çocuk verisi işleyecektir. Veri yaşam döngüsü (neyi tutarız, ne kadar tutarız, nasıl sileriz, yedekte ne olur, kimden rıza alırız, nerede barındırırız) tablo tasarımından önce karara bağlanmalıdır: sonradan eklenen silme ve rıza mekanizması pahalıdır. Barındırma seçimi de buna bağlıdır, çünkü verinin yurt dışına gitmesi KVKK m.9 aktarım rejimini devreye sokabilir.

## 1. Veri en aza indirme (tasarım ilkesi)

| Konu | Karar | Gerekçe |
|---|---|---|
| Kimlik | Herkese açık yerde yalnız otomatik **takma ad** (B1, küratörlü liste) ve hazır avatar. Gerçek ad, e-posta, telefon, serbest metin yok | Çocuk gizliliği (`cocuk-gizliligi`) |
| Doğum tarihi | **İstenmez, saklanmaz.** Sunucuda yalnız **yaş bandı** (ya da "garanti bandı", aşağıda) tutulur | Veri en aza indirme; tam doğum tarihi sıralama için gereksiz |
| Cihaz kimliği | Donanım cihaz kimliği (IMEI, reklam kimliği, Android ID vb.) **alınmaz**. Yalnız kuruluma özel, rastgele üretilmiş kimlik | Kalıcı kişi/cihaz izlemesi olmasın |
| Tur kayıtları | Yerel `profile_id`, ad, yaş, seviye, ham/toplam puan, ceza puanı, ortalama süre **yok**; `RoundUploadDto` bu alanları taşımaz (ADR 0021 DTO tablosu) | Yük yalnız hesaplamaya yetecek kadar |
| `readingMs` | **Sözleşmede bilerek yok** | Aşağıdaki not |
| Konum, fotoğraf, ses kaydı, kişi listesi, reklam kimliği | Toplanmaz (docs/09) | — |

**`readingMs` neden gönderilmez (2026-12-18, kullanıcı kararı).**

- Puanda kullanılmaz: puan saati okuma evresinde durur (ADR 0017).
- Ekran okuyucuda okuma evresi süresiz olduğundan (A6) her üst sınır erişilebilirlikle çelişir.
- Değer dolaylı olarak yaşı (10 yaş ve altında her soruda > 0) ve ekran okuyucu ya da sesli okuma kullanımını ele verir. Engellilik durumuna işaret eden veri KVKK'da **özel nitelikli kişisel veri** sayılabilir **[DANIŞMAN]**; özel nitelikli veri için daha sıkı koşullar gerekebilir ve bu riske hiç girmemek en güvenli yoldur.
- Dal 1 giden kutusu yükü v2 değişmez (yerelde `reading_ms` vardır); çevrimiçi istemci bu alanı **göndermez** (B2). Gerekirse ileride yeni bir `uploadSchemaVersion` ile ve gizlilik değerlendirmesinden sonra eklenir.

**`guarantee_percent` yaşı dolaylı ele verir (B1/B2 kararı).** `guarantee_percent = 80` kullanıcının 10 yaş ve altında olduğunu gösterir (11 yaş ve üstünde 60). Puanı yeniden hesaplamak için gerekli bir politika parametresidir, bu yüzden DTO'da kalır; ama sunucunun bu bilgiyi başka yoldan zaten bilmemesi gerekir. Karar B1/B2'de: sunucudaki oyuncu profili yaş yerine yalnız **garanti bandını** (ya da yaş bandını) tutar; `guaranteePercent` bu bandın değeriyle doğrulanır; uyuşmazlıkta tur reddedilir ya da şüpheli işaretlenir (ADR 0021). Çocuk gizliliği denetimi bu alanın saklanmasını ve loglanmamasını ayrıca değerlendirir. `docs/09` §1 notu ve `docs/03` §6 bu riski zaten yazar.

**IP adresi.** Sunucu isteklerin IP adresini görür (B5'te kurulum ve IP başına hız sınırı için kullanılacak). IP adresinin kişisel veri sayılması olasıdır **[DANIŞMAN]**. B0'da hiçbir tabloda IP tutulmaz; oturum loglarında IP kaydı yapılıp yapılmadığı B1'de doğrulanır; hız sınırı için IP'nin saklanması gerekirse süresi ve biçimi (ör. kısa ömürlü, özetlenmiş) B5/B7'de karara bağlanır.

## 2. Saklama ve silme tablosu

Süreler **öneridir** **[DANIŞMAN]**. "Mevcut belge değeri", `docs/09`'da yazan değerdir.

| Veri (tablo, sahip aşama) | Önerilen saklama | Hesap silinince | Not |
|---|---|---|---|
| `accounts`, `devices`, `nicknames` (B1) | Hesap silinene kadar | Silinir | Takma ad havuzuna geri verilmesi B1 kararı |
| `consents` (B1) | Rıza geri alınana kadar + yasal süre **[DANIŞMAN]** | Kanıt değeri taşıyan kayıt yasal süre dolana dek tutulup sonra silinir ya da kimliksizleştirilir **[DANIŞMAN]** | Rıza kanıtı ile silme hakkı çatışabilir; yasal süre danışmana sorulacak |
| `rounds_raw`, `round_answers_raw` (B2) | Mevcut belge değeri: ham cevaplar **90 gün**. Aşağıdaki çelişkiye bakın | Silinir ya da kişiyle bağı koparılarak anonimleştirilir; hangisi danışmanla | Tablo "olağan akışta **değiştirilmez**" (kayıt sonradan düzenlenmez). Bu, süre dolunca ya da hesap silinince silmeyi/anonimleştirmeyi engellemez |
| `weekly_scores` (B3, türev) | Mevcut belge değeri: **8 hafta** | Hesaba ait satırlar silinir | Türev tablo; kaynak ham tablodan yeniden üretilebilir (ADR 0021) |
| `fastest_runs` (B3, türev) | `weekly_scores` ile aynı ya da daha kısa (B3'te karar) | Hesaba ait satırlar silinir | |
| `audit_log` (B1 ilk yazan) | **Süresi danışman karar verir** **[DANIŞMAN]** | Hesap kimliği silinir/kimliksizleştirilir; olay kaydı (güvenlik, şüpheli tur) süreyle sınırlı | Denetim izi ile silme hakkı dengesi |
| `app_version_policy` (B0) | Süresiz | — | Kişisel veri yok |
| Serverpod oturum ve sorgu logları (`serverpod_*` log tabloları) | **30 gün** (`sessionLogs`: `cleanupInterval 1d`, `retentionPeriod 30d`, `retentionCount 100000`; dört yapılandırma dosyasında ve testte uygulanır) **[DANIŞMAN]** | Hesaba bağlı alan tutulmaz (hedef) | Aşağıdaki sorgu logu bulgusu |
| Yedekler | Cloud'da süre bilinmiyor [DOĞRULANMADI: kaynak sayfada yok, Serverpod'a sorulacak]; barındırıcı seçilince yazılı süre alınır (aşağıda) | Yedekte kalan veri süre dolana dek yaşar | Geri yüklemeden sonra silme listesi yeniden uygulanır |
| "Yanlış anladı" bildirimi (B5) | Mevcut belge değeri: 90 gün; metin yok | B5'te karar | |

**Ham cevap saklama süresi çelişkisi.** `docs/09` §1 ve `docs/11` (90 gün ≈ 9 GB) ham cevaplar için 90 gün, haftalık toplamlar için 8 hafta der. Bir ön notta ham cevap için "8 hafta" da anıldı; araştırma raporunda böyle bir saklama ifadesi doğrulanamadı (raporda geçen "8 haftalık" bir yarı deneyin süresidir). Ayrıca türev tablonun (8 hafta) ham tablodan (90 gün) kısa ömürlü olması tutarlıdır, ama ham verinin 90 gün tutulmasının amacı (yeniden doğrulama? itiraz? hile incelemesi?) yazılı değildir. **Danışmana sorulacak tek soru:** ham cevaplar için hangi süre, hangi amaçla **[DANIŞMAN]**. Karar gelene kadar şema süreyi sabit kodlamaz; saklama süresi yapılandırılabilir olur (B2/B7).

**Oturum logları ve sorgu logu bulgusu.** Serverpod 4.2.0'da kalıcı **sorgu** logunu (başarısız ve yavaş sorgular, sorgu metniyle) yalnız kapatan ayrı bir yapılandırma anahtarı yoktur; hangi sorguların kaydedileceği çalışma zamanı ayarındadır (`logAllQueries` varsayılan `false`). Bu yüzden `sessionLogs.persistentEnabled: true` bırakılmıştır (kalıcı log kapatılırsa hata ayıklama de kapanır); saklama üç değerle birlikte 30 güne bağlanmıştır (bu üç değer birlikte yazılmazsa temizlik kapalı kalır). Kural: **sorgu metnine, sorgu hata iletisine ve log satırına kişisel veri (takma ad, hesap kimliği, IP, garanti bandı) yazılmaz**. Sorgu logu için asıl karar B1'de verilir; seçenekler: (i) `persistentEnabled: false`, (ii) `true` + 30 gün + kişisel veri yazmama kuralı + kod incelemede denetim, (iii) çalışma zamanı ayarının üretimde sıkılaştırılması (Serverpod belgesinden doğrulanarak).

## 3. Yedekler ve geri yükleme

- **Serverpod Cloud:** yedeğin hangi planla geldiği, saklama süresi ve Starter'da olup olmadığı bilinmiyor [DOĞRULANMADI: kaynak sayfada yok, Serverpod'a sorulacak]. Fiyat sayfasında yalnız "Backup storage 0,56 $/GB" ek kullanım kalemi görünür (`docs/arastirma/2026-12-18-b0-surum-dogrulama.md` §6). Yedek süresi dolmadan silinen bir hesabın verisi yedekte yaşamaya devam eder; bu hukuki açıdan nasıl değerlendirileceği **[DANIŞMAN]**.
- **Kendi VPS** seçilirse yedek stratejisi (sıklık, şifreleme, süre) bizim işimizdir.
- **Geri yükleme sonrası silme listesinin yeniden uygulanması (zorunlu kural):** yedekten geri yükleme, silinmiş hesapları geri getirebilir. Bu yüzden hesap silmelerinin bir **silme listesi** tutulur (silinen hesap kimlikleri ya da anahtarlı özetleri, silme tarihi); geri yüklemeden **hemen sonra** liste yeniden uygulanır ve ancak ondan sonra sunucu trafiğe açılır. Listenin kendisi de bir kişisel veri izi olabileceğinden ham kimlik yerine **anahtarlı özet** (ör. HMAC) önerilir ve saklama süresi yedeklerin en uzun ömründen kısa olamaz (Cloud'da yedek süresi bilinmiyor [DOĞRULANMADI: kaynak sayfada yok, Serverpod'a sorulacak]); süre ve biçim **[DANIŞMAN]**.
- **Geri yükleme denemesi (zorunlu, henüz yapılmadı):** canlıya çıkmadan önce yedek alınır, boş bir veritabanına geri yüklenir ve `--apply-migrations` ile şemanın hedefle eşleştiği doğrulanır. Göç `NOT.md` dosyaları bu denemenin yapılıp yapılmadığını kaydeder (b0-v1: "Hayır"). Yedek tatbikatı B7'de de vardır.
- Runbook: `docs/14-sunucu-isletim.md`.

## 4. Ayrıştırılmış rıza (B1 tablosu)

Tek bir genel kabul kutusu yerine her işleme **ayrı ve geri alınabilir** rıza alınır. `consents` tablosu (B1) en az şu alanları taşır: rıza **konusu**, gösterilen **metin sürümü**, **tarih**, **veren** (ebeveyn/vasi ya da yetişkin kullanıcı; hangi hesap), **geri alma** (tarih) ve işleme geçerlilik. Olası konu listesi (B1'de kesinleşir): küresel sıralamaya katılım (takma ad ve puanın herkese açık gösterimi), turların sunucuya yüklenmesi, "Çevrimiçi anlama" (Akıllı Rehber metninin sunucudan yapay zekâya gitmesi; B5), ileride avatar (B6). Ebeveyn kapısı kimlik doğrulaması değildir (docs/09 §5); 13 yaş altında rıza sürecinin (kim, nasıl doğrulanır) yeterliliği ayrıca **[DANIŞMAN]**.

**[DANIŞMAN]** Hukuki dayanak (açık rıza mı, başka bir işleme şartı mı), çocuk için veli/vasi rızasının alınma ve kanıtlanma süreci, rızanın geri alınmasının sonuçları (verinin silinmesi mi, işlemenin durması mı) danışmana bırakılmıştır. Mevcut ürün kararı olarak Akıllı Rehber'de ebeveyn izni aranmaz (2026-12-13); bu kararın hukuki yeterliliği de danışmana sorulur ve B7'de mağaza kategorisiyle birlikte yeniden değerlendirilir.

## 5. Yurt dışı aktarım (KVKK m.9) ve ilgili yükümlülükler

Her madde **[DANIŞMAN]**; araştırma gerektirenler **[ARAŞTIRILACAK]**.

- **Serverpod Cloud Frankfurt'ta (AB) çalışır** (docs.serverpod.dev/cloud). Bu, verinin **Türkiye'de tutulduğu anlamına gelmez**; Cloud seçilirse sunucu ve veritabanı Türkiye dışındadır ve **yurt dışına aktarım** değerlendirmesi gerekir. Türkiye'de tutulduğu varsayılmaz.
- **m.9 çerçevesi** (7499 sayılı Kanun'la değişen m.9 ve ilgili aktarım yönetmeliği; metin ve yürürlük tarihleri **[ARAŞTIRILACAK]**): aktarım için basamaklar yaklaşık şöyledir: (1) yeterlilik kararı; (2) yeterlilik kararı yoksa **uygun güvenceler** (standart sözleşme, bağlayıcı şirket kuralları vb.); (3) ikisi de yoksa yalnız **arızi** istisnalar. Standart sözleşme kullanılırsa imzadan sonra Kurul'a bildirim (docs/09'a göre 5 iş günü) gerekir. Frankfurt'taki bir sağlayıcıya aktarımın hangi basamağa girdiği ve Türkiye'nin AB/AEA ülkeleri için bir yeterlilik kararı verip vermediği **[ARAŞTIRILACAK]**; yerine "verdi" ya da "vermedi" varsayımı yazılmaz.
- **Veri işleme sözleşmesi (DPA)** ve **alt işleyen listesi**: barındırma sağlayıcısı veri işleyen konumundaysa DPA imzalanır; alt işleyenler (yedek, izleme, e-posta vb.) listelenir **[DANIŞMAN]**.
- **VERBİS:** veri sorumluları siciline kayıt yükümlülüğü ve muafiyet eşikleri (çalışan sayısı, bilanço) bu projenin hukuki yapısına göre değişir; yükümlü olup olmadığımız **[ARAŞTIRILACAK, DANIŞMAN]**.
- Yapay zekâ sağlayıcısına aktarım B5 ADR'sinde ayrıca ele alınır (docs/08). Bkz. [0022](0022-rehber-llm-saglayicisi.md) §5 (KVKK m.6, dört veri sınıfı) ve §7 (veri konumu, m.9); yaş kapısı ve 2026-12-13 rıza kararının yerini alan karar: [0023](0023-cevrimici-anlama-kapisi.md); "Yanlış anladı" saklaması: [0024](0024-rehber-cevrimici-calisma-kurallari.md) §7.
- İlgili kişi hakları (erişim, düzeltme, silme, itiraz): hesap silme ve veri dışa aktarma B1 kapsamındadır; süreç ve yanıt süreleri **[DANIŞMAN]**.

## 6. Barındırma seçenekleri

| Seçenek | Veri yerleşimi | Yedek | İşletim yükü | Maliyet |
|---|---|---|---|---|
| Türkiye'deki yerel sağlayıcılar (bulut/VPS) | Türkiye (sağlayıcıya göre doğrulanmalı) **[ARAŞTIRILACAK]** | Sağlayıcıya göre; yönetilen PostgreSQL sunuyor mu **[ARAŞTIRILACAK]** | Orta ile yüksek (yönetilen PG yoksa kendi işletimimiz) | **[ARAŞTIRILACAK]** |
| AB'deki yönetilen sağlayıcılar (yönetilen PostgreSQL + konteyner) | AB; yurt dışı aktarım değerlendirmesi gerekir **[DANIŞMAN]** | Yönetilen yedek (süre ve kapsam sağlayıcıya göre) **[ARAŞTIRILACAK]** | Düşük ile orta | **[ARAŞTIRILACAK]** |
| Serverpod Cloud | **Frankfurt (AB)**; yurt dışı aktarım değerlendirmesi gerekir **[DANIŞMAN]** | Plan ve süre bilinmiyor [DOĞRULANMADI: kaynak sayfada yok, Serverpod'a sorulacak] | Düşük (Serverpod için hazır). Cloud'da `ilim_core` ve `ilim_online_contracts` path bağımlılığıyla dağıtımın çalıştığı doğrulanmadı (B7, ADR 0019) | Bilinen veri aşağıda (tahmin) |
| Kendi VPS (TR ya da AB bölgesi) | Seçilen bölgeye göre | Bizim sorumluluğumuz (sıklık, şifreleme, süre) | Yüksek (işletim sistemi güvenliği, PostgreSQL güncelleme/yedek/izleme, TLS) | **[ARAŞTIRILACAK]** |

**Serverpod Cloud fiyat verisi (kaynak: serverpod.dev/pricing ve docs.serverpod.dev/cloud, 2026-12-18 okuması, sayfalarda tarih yok; ayrıntı ve alıntılar: `docs/arastirma/2026-12-18-b0-surum-dogrulama.md` §6; fiyatlar değişebilir, bütçeye girmeden önce yeniden okunur).**

- Starter: **5 $/ay** (1 küçük podlet, 1 küçük veritabanı, 5 $ kullanım kredisi, Future call yok). Starter'da yedek olup olmadığı bilinmiyor [DOĞRULANMADI: kaynak sayfada yok, Serverpod'a sorulacak].
- Growth: **20 $/ay + kullanım**. Yedeğin Growth'a özel olup olmadığı ve süresi bilinmiyor [DOĞRULANMADI: kaynak sayfada yok, Serverpod'a sorulacak]; fiyat sayfasında "Backup storage" **0,56 $/GB/ay** ek kullanım kalemi olarak listelidir.
- Kullanım birim fiyatları: podlet S **0,026 $/saat**, veritabanı S **0,043 $/saat**, veritabanı depolama **0,56 $/GB/ay** (başlatılan GB bloğu başına).

**Kaba bütçe örneği (tahmin; Growth planına dahil kota bilinmiyor, bu yüzden üst sınır niteliğindedir; vergiler ve kur hariç).** Bir ay ≈ 730 saat. Bir podlet S + bir veritabanı S sürekli açık varsayılırsa: 20 + (0,026 × 730 ≈ 18,98) + (0,043 × 730 ≈ 31,39) ≈ 70,4 $/ay. `docs/11` tahminine göre ham veri ≈ 100 MB/gün, 90 gün saklamada ≈ 9 GB: 9 × 0,56 ≈ 5,04 $/ay. Toplam ≈ **75 $/ay (tahmin; yedek ve Growth'a dahil kota dahil değil)**; birim fiyatların kaynağı yukarıdaki araştırma belgesidir. S boyutunun `docs/11` yük hedefini (2.000 eşzamanlı kullanıcı, dakikada 6.000 tur) karşılayıp karşılamadığı bilinmiyor; B7 yük testi ölçer, boyut ve maliyet o zaman değişebilir.

**Bütçe karşılaştırması.** `docs/11-kapasite-plani.md` bütçeyi "küçük bir VPS + yönetilen PostgreSQL; aylık maliyet ve KVKK uygunluğu B0'da ADR ile belirlenir" diye bırakmıştır; öğrenci bütçesinin **sayısal tavanı belgelerde yoktur** (kullanıcıdan alınacak). Türkiye ve AB sağlayıcı fiyatları **[ARAŞTIRILACAK]**. Bu yüzden bu tablo bütçeye uygunluk hükmü vermez.

## 7. Karar durumu

- **Kesin barındırma seçimi kullanıcıda ve danışmandadır;** bu kayıt seçim yapmaz. Seçim, `[DANIŞMAN]` ve `[ARAŞTIRILACAK]` maddeleri kapandıktan sonra bu kayıt "Kabul" olarak güncellenir ya da yerini yeni bir kayıt alır.
- **Üretime dağıtım danışman onayına kadar kapalıdır.** `config/staging.yaml` ve `config/production.yaml` adresleri bilerek yer tutucudur (`.invalid`). Geliştirme ve staging ortamlarında **gerçek çocuk verisi kullanılmaz** (yalnız sentetik veri; öneri).
- B0 ADR'si olarak ADR 0004'ün "kesinleşecekler" listesindeki barındırma ve maliyet maddeleri bu kayda devredilmiştir.

## Sonuçlar

- B1 tabloları (`consents`, `audit_log`, `accounts`, `devices`, `nicknames`) bu kayıttaki saklama ve silme tablosuna göre tasarlanır; hesap silme bu tablodaki her satırı ele alır.
- B2'de ham tablolar süre dolunca/hesap silinince silme ya da anonimleştirmeye uygun tasarlanır (sütun ve indeks düzeyinde `account_id` ile ayrılabilirlik).
- Silme listesinin yeniden uygulanması `docs/14-sunucu-isletim.md` runbook'una yazılıdır.
- Kayıt "Önerildi" kaldıkça B0 tamam sayılabilir ama üretim kapalıdır (kullanıcı kararı 2026-12-18).

## Ek (B6, 2026-12-22): yapay zekâ avatarı

Bu ek hukuki görüş değildir ([ADR 0027](0027-yapay-zeka-avatari.md); veri envanteri `docs/09` §1.2).

- **m.6:** 18+ kullanıcının serbest metni din, sağlık, köken ya da görünüş bilgisi içerebilir. Korumalar bunların bir kısmını cihazda çıkarır, bir kısmında isteği reddeder; kalıp ve sözlük tabanlıdır, kaçırabilir. Özel nitelikli veri riski ve açık rızanın yeterliliği **[DANIŞMAN]**.
- **m.9:** metin yurt dışındaki sağlayıcıya gider; bilgilendirme bunu söyler. Aktarım yolu, veri işleme sözleşmesi ve cümlenin yeterliliği **[DANIŞMAN]**.
- **Onay kanıtı:** imzalı yetki sunucunun onay beyanını kabul ettiğini gösterir, kullanıcının metni okuduğunu kanıtlamaz. Kalıcı onay kaydı B1'dedir.
- Yayımlanmış gizlilik metni adresi henüz yoktur. Kayıt "Önerildi" kaldığı sürece gerçek trafik de kapalıdır.

## Danışmana soru listesi (özet)

1. Ham cevap, haftalık tablo, audit ve oturum logu saklama süreleri (90 gün ↔ 8 hafta çelişkisi dahil).
2. Hukuki dayanak ve çocuk için veli/vasi rızası süreci; geri alma sonuçları.
3. Yurt dışı aktarım: Frankfurt/AB barındırma için m.9 basamağı, standart sözleşme ve Kurul bildirimi.
4. DPA, alt işleyen listesi, VERBİS yükümlülüğü.
5. `rounds_raw` için silme mi anonimleştirme mi; yedekteki verinin yedek süresi boyunca yaşaması (Cloud'da süre bilinmiyor [DOĞRULANMADI: kaynak sayfada yok, Serverpod'a sorulacak]); silme listesi biçimi ve süresi.
6. IP adresi ve cihaz kimliği (kuruluma özel rastgele kimlik) kişisel veri sayılır mı; engellilik çıkarımı riski.

## İzleme

- [ ] Barındırma ve KVKK araştırması yapılır: Türkiye/AB sağlayıcı seçenekleri ve fiyatları, m.9 ve aktarım yönetmeliği metni, VERBİS eşikleri.
- [ ] Danışman görüşü alınır; bu kayıt güncellenir.
- [ ] B1: sorgu logu kararı; `consents` ve `audit_log` tabloları; IP kaydı doğrulaması.
- [ ] B2: ham tablo silme/anonimleştirme tasarımı; saklama süresinin yapılandırılabilir olması.
- [ ] B7: yedek ve geri yükleme tatbikatı; bütçe ve boyut (yük testi sonrası).
