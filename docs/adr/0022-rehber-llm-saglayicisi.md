# 0022 · Akıllı Rehber için yapay zekâ sağlayıcısı: Gemini 4 Hydrogen

- **Durum:** Kabul (geliştirme); **canlı kullanım yayın engelli.** Yayın engeli: Google'dan yazılı uygunluk ya da farklı sağlayıcı kararı (aşağıda §6).
- **Not (2026-12-20):** Canlı sağlayıcı [ADR 0025](0025-kendi-sunucumuzda-acik-model.md)'e geçti (kendi sunucumuzda açık model, Qwen 3.8 27B; kullanıcı kararı). Gemini **yalnız geliştirme ve karşılaştırma** için kalır; kod silinmez, §6 kilidi değişmez.
- **Not (2026-12-22):** Ölçüm ve ana yol olarak yerini [ADR 0026](0026-rehber-saglayici-claude-haiku.md) aldı (Claude Haiku 5.5; kullanıcı kararı). Gemini kodu ve §6 kilidi durur.
- **Tarih:** 2026-12-19
- **Aşama:** B5
- **Önceki kayıt:** [0007](0007-akilli-rehber.md) madde 6 ("sağlayıcı B5'te ayrı bir ADR'de seçilir"). İlgili: [0020](0020-barindirma-kvkk-ve-veri-yasam-dongusu.md) (KVKK, veri yaşam döngüsü), [0023](0023-cevrimici-anlama-kapisi.md) (18+ kapısı), [0024](0024-rehber-cevrimici-calisma-kurallari.md) (çalışma kuralları).

> **Kararı kim verdi.** Sağlayıcı ve katman kararı **kullanıcıya aittir** (2026-12-19). Bilgiler Google'ın resmî sayfalarından 2026-12-19'da okunarak doğrulandı. Bu kayıt hukuki görüş değildir; KVKK ve sözleşme maddeleri **[DANIŞMAN]** işaretlidir ve hukuk danışmanı onayı olmadan kesinleşmez (ADR 0020 ile aynı işaretler).

## İşaretler

- **[DOĞRULANDI 2026-12-19]**: Bilgi, aşağıdaki kaynak tablosundaki resmî sayfadan o gün okundu. Sayfalar değişebilir; yayından önce yeniden okunur.
- **[DOĞRULANMADI]**: Resmî kaynakta bulunamadı ya da çelişkili. Uydurulmadı; açık konu olarak duruyor.
- **[DANIŞMAN]**: Hukuki değerlendirme gerekir.

## Bağlam

Akıllı Rehber, Dal 1'de cihazdaki `RuleBasedIntentParser` ile çalışır. B5, Serverpod üzerinden bir dil modeliyle daha iyi anlama ekler (ADR 0007). Model yalnız niyet JSON'u döndürür (şema v3, ADR 0015). Soru, cevap, açıklama ya da dini bilgi üretmez. Model metni ekranda gösterilmez.

Sağlayıcı seçiminin ölçütleri ADR 0007 ve `docs/08` içinde yazılıdır: şema destekli çıktı, Türkçe başarısı, gecikme, maliyet, saklama ve eğitimde kullanmama, KVKK yurt dışı aktarım.

Kullanıcı 2026-12-19'da **Gemini 4 Hydrogen** modelini seçti. Gerekçe: şema destekli çıktı, düşük gecikme sınıfı, ücretsiz katmanla geliştirme ve hoca sunumu yapılabilmesi.

## 1. Karar özeti

| Konu | Karar |
|---|---|
| Model | `gemini-4-hydrogen` (kararlı sürüm) **[DOĞRULANDI 2026-12-19]** |
| API yüzeyi | **generateContent** (`generativelanguage.googleapis.com/v1beta/models/gemini-4-hydrogen:generateContent`), REST, `package:http`. SDK yok. Tek istek, tek yanıt |
| Kimlik doğrulama | Gemini API anahtarı, `x-goog-api-key` başlığında. Anahtar yalnız sunucuda; Serverpod `getPassword` ile okunur. Depoda, istemcide ve loglarda yok |
| Düşünme | `generationConfig.thinkingConfig.thinkingLevel = LOW` (§3) |
| JSON | Yapılandırılmış çıktı: `generationConfig.responseMimeType: "application/json"` + `generationConfig.responseJsonSchema` (kullanıcı kararı 2026-12-19; §3) |
| Örnekleme | `temperature`, `topP`, `topK`, `candidateCount` **gönderilmez** |
| Saklama | **Zorunlu:** her generateContent isteğinin gövdesinde **`store: false`**; yakalanan istek testi gövdede doğrular. AI Studio'da proje düzeyi generateContent kaydı **kapalı** (denetim listesi maddesi). Kullanıcı kararı 2026-12-19 (§4.2) |
| Katman | Geliştirme, değerlendirme, hoca sunumu: **ücretsiz katman**, yalnız sentetik veri. Gerçek kullanıcı trafiği: yalnız **ücretli katman** (§2) |
| Yayın | Canlı Gemini entegrasyonu **yayın engelli** (§6) |
| Interactions API | Kullanılmaz. İleride kullanılırsa `store: false` her istekte zorunlu olur ve test yakalanan gövdede doğrular |

## 2. Katman ve ortam eşlemesi

| Ortam | Katman | Veri | Kilit |
|---|---|---|---|
| Geliştirme (yerel, `FakeLlmProvider`) | Sağlayıcı çağrısı yok | Sentetik | Serbest |
| Geliştirici test ortamı (Gemini ile değerlendirme) | Ücretsiz (AI Studio anahtarı) | Yalnız sentetik ve geliştiricinin kendi komutları | Ayrı test ortamı; komutlar istemci temizleyicisinden ve sunucu korumasından geçer |
| Hoca sunumu | Ücretsiz | Yalnız önceden hazırlanmış ve denetlenmiş komut listesi | İzole test ortamı |
| Staging / production | **Yalnız ücretli** | Gerçek kullanıcı | `GEMINI_TIER=free` staging ve production'da sunucuyu **başlatmaz** (test edilir) |

**Neden ücretsiz katman gerçek trafiğe kapalı.** Gemini API ek koşulları ücretsiz hizmetler için şunu söyler **[DOĞRULANDI 2026-12-19]**:

- Google, gönderilen içeriği ve yanıtları ürünlerini ve makine öğrenimi teknolojilerini geliştirmek için kullanır.
- İnsan değerlendiriciler girdi ve çıktıları okuyabilir, etiketleyebilir.
- Koşullar açıkça der: "Do not submit sensitive, confidential, or personal information to the Unpaid Services."

Dini konudaki komutlar, kişiyle ilişkilendirilirse dini inanca dair çıkarım riski taşır. Dini inanç KVKK m.6'da özel nitelikli kişisel veridir **[DANIŞMAN]**. Bu yüzden ücretsiz katmana yalnız kişisel veri içermeyen sentetik metin gider (§5, sınıf 1).

**Ücretli katmanın tanımı [DOĞRULANDI 2026-12-19].** Gemini API, yalnız etkin bir faturalandırma hesabına bağlı Cloud projesi üzerinden kullanıldığında "Paid Service" sayılır. Kullanıcının Google AI Pro ya da benzeri tüketici aboneliğinin API'yi kapsamadığı bilgisi faturalandırma sayfasında açıkça geçmiyor **[DOĞRULANMADI]**. Bağlayıcı olan, koşullardaki "Cloud Project associated with an active billing account" tanımıdır.

**Başka koşul maddeleri [DOĞRULANDI 2026-12-19]:**

- AEA, İsviçre ve Birleşik Krallık'taki kullanıcılara sunulan istemcilerde yalnız ücretli hizmet kullanılabilir.
- Koşullar Gemini API'yi "profesyonel veya ticari amaçla geliştirenler için, tüketici kullanımı için değil" diye tanımlar. Uygulamanın son kullanıcıya sunulması bu maddenin anlamına girer mi **[DANIŞMAN]**.
- Türkiye, Gemini API'nin kullanılabildiği bölgeler listesinde yer alır.

## 3. Teknik ayrıntılar (generateContent)

| Konu | Bilgi | Durum |
|---|---|---|
| Uç adres | `POST https://generativelanguage.googleapis.com/v1beta/models/gemini-4-hydrogen:generateContent` | [DOĞRULANDI 2026-12-19] |
| Kimlik | `x-goog-api-key: <anahtar>` başlığı. Anahtar URL sorgu dizgisine **konmaz** (vekil loglarına düşmesin) | [DOĞRULANDI 2026-12-19] (başlık örneği belgede) |
| Düşünme düzeyleri | `low`, `medium`, `high` (varsayılan), `xhigh`. `minimal` Hydrogen'de hata verir. API başvurusunda enum değerleri `LOW` … `XHIGH` | [DOĞRULANDI 2026-12-19] |
| `LOW` seçimi | Belgeler `low` düzeyini "maliyet ve gecikmeye duyarlı, yüksek hacimli işler" için öneriyor. "Sınıflandırma gibi kolay işlerde düşünme gerekmez" ve "`xhigh` JSON çıkarımı gibi basit istemlerde aşırı düşünüp `max_output_tokens`'ı tüketebilir" diyor. "Sınıflandırma ve yapılandırılmış çıkarım için `low` önerilir" cümlesi **birebir bulunmadı**. `LOW`, Hydrogen'in desteklediği en düşük düzey olduğu için seçildi. Değerlendirme setinde `low` ve `medium` karşılaştırılır | Kısmen doğrulandı |
| Örnekleme parametreleri | `temperature`, `top_p`, `top_k`, `candidate_count` gönderilmemeli. Aralık içi değer yok sayılır, aralık dışı değer `400` döner | [DOĞRULANDI 2026-12-19] |
| Yapılandırılmış çıktı | Hydrogen destekliyor. API başvurusu `generationConfig.responseMimeType` (`application/json`) ve `generationConfig.responseJsonSchema` alanlarını listeliyor. Yapılandırılmış çıktı kılavuzunun REST örneği yeni `generationConfig.responseFormat.text` (`mimeType: APPLICATION_JSON` + `schema`) biçimini kullanıyor. Plandaki eski `responseSchema` alanı başvuruda ayrı alan olarak **bulunamadı**. **Karar (kullanıcı, 2026-12-19):** `responseMimeType: "application/json"` + `responseJsonSchema`. `responseSchema` ve `responseFormat` gönderilmez | [DOĞRULANDI 2026-12-19] |
| Şema alt kümesi | `type` (`null` tür dizisi dahil), `properties`, `required`, `additionalProperties`, `enum`, `minimum`/`maximum`, `items`, `minItems`/`maxItems`, `anyOf` (yanında `type` olmadan). `allOf` yok sayılır; `type` ile yan yana `anyOf`/`oneOf` yok sayılır; desteklenmeyen anahtarlar yok sayılır. Çok büyük şema `400` ile reddedilir | [DOĞRULANDI 2026-12-19] |
| Anlamsal doğrulama | Belge açıkça "yapılandırılmış çıktı sözdizimini garanti eder, değerlerin doğruluğunu garanti etmez; uygulamada doğrulayın" diyor. Bizde sunucu `IntentValidator` ve istemci yeniden doğrulaması bunu karşılar | [DOĞRULANDI 2026-12-19] |
| Çıktı sınırı | `maxOutputTokens` düşünme ve yanıt token'larının **toplamını** sınırlar. Sınıra ulaşılırsa `finishReason: MAX_TOKENS` döner. Google düşük sınırlar yerine düşük düşünme düzeyini öneriyor. Bizde sınır harcama rezervasyonu için gereklidir (ADR 0024 §6); `MAX_TOKENS` sonucu `invalidOutput` sayılır | [DOĞRULANDI 2026-12-19] |
| Önbellek | Hydrogen açık önbelleği (`cachedContents`) desteklemez. Örtük önbellek en az 4.096 token'lık istemlerde kendiliğinden çalışır | [DOĞRULANDI 2026-12-19] |
| Zaman aşımı önerisi | Google Hydrogen için "HTTP istemci zaman aşımını çağrı başına en az 20 dakika yapın" diyor (uzun işler için). Bizim bütçemiz deneme başına 2,5 sn (ADR 0024). Bu bilinçli bir sapmadır: zaman aşımı kural sonucuna düşer. `low` düzeyinde p50/p95 gecikme Google tarafından yayımlanmıyor; değerlendirmede ölçülür | [DOĞRULANDI 2026-12-19] (öneri); gecikme [DOĞRULANMADI] |
| API yüzeyinin geleceği | Belge dizini generateContent'i "eski (legacy), mevcut entegrasyonlar için destekleniyor" diye etiketliyor; varsayılan Interactions API. Kaldırma tarihi yazılı değil. generateContent'in kaldırılması bir sağlayıcı riski olarak izlenir | [DOĞRULANDI 2026-12-19] |
| Güvenlik engeli | Yanıtta `promptFeedback.blockReason` (ör. `SAFETY`) ya da aday `finishReason` güvenlik nedeni dönerse sonuç `invalidOutput` olur ve yeniden denenmez | Alan adları [DOĞRULANDI 2026-12-19]; eşleme bu kaydın kararı |

**Hata kodları [DOĞRULANDI 2026-12-19]:**

| Kod | Anlam | Bizdeki karşılık |
|---|---|---|
| `429 RESOURCE_EXHAUSTED` | Hız (RPM/TPM), günlük istek (RPD) ya da harcama sınırı | **Yeniden denenmez** (karar, yönetici 2026-12-19). Hata ayrıntısındaki `QuotaFailure.violations[].quotaId` **açıkça `PerDay` içeriyorsa** günlük kota: `providerUnavailable` ve bir sonraki Pasifik gece yarısına dek çağrı yok (kilit). **Dakikalık ya da ayırt edilemeyen 429** (gövde bozuk, ayrıntı yok, bilinmeyen kota kimliği): kısa soğuma, devre kesici **60 sn** açılır (`providerUnavailable`; soğuma süresince sonraki istekler `busy`), günlük kilit kurulmaz (ADR 0024 §5) |
| `500 INTERNAL` | Sağlayıcı iç hatası | Geçici (karar, yönetici 2026-12-19); süre bütçesi izin verirse bir kez yeniden deneme (ADR 0024 §5) |
| `503 UNAVAILABLE` | Geçici kapasite sorunu | Geçici; kurala göre bir kez yeniden deneme |
| Öteki 5xx | — | Yeniden deneme yok; `providerUnavailable` |
| `504 DEADLINE_EXCEEDED` | Sağlayıcı süreyi aştı | Yeniden deneme yok (süre bütçesi zaten dar) |
| `402` | Ön ödemeli kredi bitti | `providerUnavailable`, yeniden deneme yok |
| `400`, `403` ve diğer 4xx | İstek ya da yetki hatası | `providerUnavailable`, yeniden deneme yok; ayrıntı loglanmaz (gövde yok) |

Günlük istek kotası (RPD) **Pasifik saatiyle gece yarısı** sıfırlanır **[DOĞRULANDI 2026-12-19]**. Bu yalnız **sağlayıcı kotası** için bir nottur: günlük kota hatası alınınca sağlayıcı çağrısı bir sonraki Pasifik gece yarısına dek kapanır. Bizim kendi istek ve harcama sayaçlarımız **UTC 00.00**'da sıfırlanır (ADR 0024 §4). 429 yanıtında günlük kota yalnız hata ayrıntısındaki kota kimliğinde (`quotaId`) açıkça `PerDay` geçiyorsa kabul edilir (karar, yönetici 2026-12-19). Belgeler kota kimliği biçimlerini listelemez **[DOĞRULANAMADI 2026-12-19]**; bu yüzden ayırt edilemeyen 429 günlük kilide değil, 60 sn'lik kısa soğumaya gider: yanlışlıkla bütün günü kapatmak yerine bir dakika beklenir. Gerçek günlük kota ise soğumadan sonraki ilk denemede yine 429 döner ve yine soğuma olur; sağlayıcıya dakikada en çok bir deneme gider.

## 4. Saklama, eğitim ve Google'ın güvenlik kayıtları

### 4.1 Eğitim

| Katman | İçerik eğitimde kullanılır mı | İnsan incelemesi |
|---|---|---|
| Ücretsiz | **Evet** | **Evet**, hesap, anahtar ve projeden ayrılarak |
| Ücretli | **Hayır**; istem ve yanıtlar "Google'ın veri işleyen olduğu ürünler" için Veri İşleme Ek'ine göre işlenir | Yalnız kötüye kullanım incelemesi (§4.3) |

Kaynak: Gemini API ek koşulları ve fiyat sayfası ("Used to improve our products: Free Yes / Paid No") **[DOĞRULANDI 2026-12-19]**.

### 4.2 API kayıtları (`store`) ve proje düzeyi kayıt

Bu bulgu plandaki "generateContent'te sunucuda geçmiş oluşmaz" varsayımını **düzeltir** **[DOĞRULANDI 2026-12-19]**:

- **2026-10-26 ve sonrasında oluşturulan projelerde generateContent istekleri varsayılan olarak saklanır** (`store=true`). Daha eski projelerde varsayılan kapalıdır.
- İstek düzeyindeki `store` alanı proje ayarından önce gelir. `store`, `GenerateContentRequest` gövdesinin üst düzey alanıdır.
- Saklanan kayıtlar yalnız ücretli projelerde tutulur, varsayılan 55 gün (7, 14, 28 ya da 55 gün seçilebilir). Veri setine eklenen kayıtların süresi dolmaz. Veri seti Google'la paylaşılırsa ücretsiz hizmet koşulları uygulanır (eğitim ve insan incelemesi).

**Karar (kullanıcı, 2026-12-19):**

1. **Zorunlu:** her generateContent isteğinin gövdesinde `"store": false` bulunur; istisna yoktur (yeniden deneme dahil). Yakalanan istek testi gövdede bunu doğrular; alan yoksa ya da `true` ise test kırılır.
2. Sağlayıcı projesinde AI Studio > Logs > Settings altında generateContent kaydı kapalı tutulur. Bu, docs/14'e ve denetim listesine işletim adımı olarak girer.
3. Veri seti oluşturulmaz, Google'la paylaşılmaz.

### 4.3 Kötüye kullanım izleme kayıtları (`store: false` bunları kaldırmaz)

**`store: false` yalnız geliştiriciye ait API kayıtlarını kapatır. Google'ın kötüye kullanım izleme kayıtlarını kaldırmaz.** Kayıt politikası sayfası bu iki kaydın ayrı olduğunu açıkça yazar **[DOĞRULANDI 2026-12-19]**.

| Yol | Ne tutulur | Süre | Konum | Eğitim | Kaynak |
|---|---|---|---|---|---|
| **Gemini API** (seçilen yol) | İstemler, bağlam bilgisi ve çıktılar | **55 gün** | Ücretli hizmette: "Google'ın ya da temsilcilerinin tesisi bulunan herhangi bir ülkede geçici olarak saklanabilir ya da önbelleğe alınabilir". **Konum taahhüdü yok** | Hayır; yalnız politika uygulaması. İşaretlenen içeriği yetkili Google çalışanları inceleyebilir | Kötüye kullanım izleme sayfası ve ek koşullar **[DOĞRULANDI 2026-12-19]** |
| Vertex AI (seçilmedi; karşılaştırma) | Otomatik sınıflandırıcıların şüpheli bulduğu istemler | **En çok 90 gün** | Müşterinin seçtiği bölge ya da çoklu bölge | Hayır. Cloud Master Agreement'lı müşteriler varsayılan olarak muaf | Vertex kötüye kullanım izleme sayfası **[DOĞRULANDI 2026-12-19]** (Hydrogen "Frontier" modeller listesinde değil, bu yüzden 90 gün kuralı geçerli) |

Plan notundaki "seçilen bölgede 90 güne kadar" bilgisi **Vertex AI için doğrudur, seçilen Gemini API yolu için değil.** Gemini API yolunda süre 55 gündür ve konum taahhüdü yoktur.

Bu bilgi gizlilik açıklamasına (docs/09) ve onay diyaloğuna girer: "Google, kötüye kullanımı önlemek için gönderilen metni bir süre saklayabilir ve gerekirse yetkili çalışanları inceleyebilir."

## 5. KVKK m.6: dört veri sınıfı

| Sınıf | Nedir | Nereye gider | Kural |
|---|---|---|---|
| 1. Sentetik test metinleri | Kişisel veri içermeyen, uydurma değerlendirme ve sunum komutları. Kişisel veri satırlarında ad, numara ve adres tamamen uydurmadır (ör. `0500 000 00 0N` biçimli Türk numaraları, uluslararası yalnız `+1 xxx 555 01xx`, `example.com`, `Kurgu Mahallesi`) | Ücretsiz katman dahil | Serbest. Geliştiricinin serbest komutları da temizleyiciden ve sunucu korumasından geçmeden gönderilmez |
| 2. Gerçek kullanıcı komutları | Yetişkin (18+) kullanıcının yazdığı, temizlenmiş metin | Yalnız ücretli katman, yalnız yayın engeli kalktıktan sonra | Dini konu seçimi tek başına inancı kanıtlamaz. Ama metin kişiyle ilişkilendirilirse hassas çıkarım riski taşır **[DANIŞMAN]**. Sağlayıcıya kimlik, `installId`, kullanıcı IP'si ve yaş gitmez. İstek sunucumuzdan çıktığı için Google yalnız sunucunun IP adresini görür |
| 3. Geçici tanımlayıcılar | `installId` ve IP adresi | Yalnız bizim sunucumuz, yalnız bellek | Süreç ömrü gizli anahtarıyla HMAC'lenir; diskte ve veritabanında tutulmaz; sağlayıcıya gitmez (ADR 0024 §4) |
| 4. Google'ın güvenlik incelemeleri | Kötüye kullanım izleme kayıtları (§4.3) | Google | Bizim denetimimizde değil; `store: false` kaldırmaz. Gizlilik metninde açıklanır |

**Ek (2026-12-20): "Neden?" editör aracı.** Arka ofis sadeleştirme aracı bu sınıflara girmez: sağlayıcıya yalnız projenin kendi yazdığı, kişisel veri içermeyen ve uygulamada zaten yayımlanacak onaylı açıklama gider; alıntı (tırnak içi) ya da Arapça harf içeren açıklama hiçbir katmanda gönderilmez. Bu metin için ücretsiz katman kullanıcı kararıyla serbesttir (eğitimde kullanım ve insan incelemesi kabul edildi). Ayrıntı: ADR 0024 "Ek (2026-12-20)" ve `content/aciklama-onaylari/README.md`. Akıllı Rehber katman kuralları (§2) değişmez.

**Bilgilendirme metni mutlak güvence vermez.** "Adın ve yaşın gitmez" ifadesi kullanılmaz. Onaylı metin (ARB'ye girer):

> "Yazdığın metin, otomatik güvenlik kontrollerinden sonra yapay zekâ sağlayıcısına gönderilebilir. Kişisel veya hassas bilgilerini yazma."

## 6. Yaş koşulu: yayın engeli

**Bu bir risk maddesi değil, yayın engelidir.**

İki koşul metni de aynı yasağı koyar:

- **Gemini API ek koşulları** (yürürlük 2026-03-23) **[DOĞRULANDI 2026-12-19]:** "You must be 18 years of age or older to use the APIs. You also will not use the Services as part of a website, application, or other service (collectively, "API Clients") that is directed towards or is likely to be accessed by individuals under the age of 18."
- **Google Cloud Hizmete Özgü Koşullar §20(d) "Age Restrictions"** (son değişiklik 2026-12-11) **[DOĞRULANDI 2026-12-19]:** "Customer will not, and will not allow End Users to, use a Generative AI Service as part of a website, Customer Application, or other online service that is directed towards or is likely to be accessed by individuals under the age of 18."

İlim Yolu 4 yaştan yetişkine herkes içindir. Uygulama **18 yaş altının erişmesi muhtemel** bir uygulamadır. Sonuçlar:

- Uygulama içindeki 18+ kapısı (ADR 0023) uygulamanın hedef kitlesini değiştirmez. Koşul uygulamaya bakar, profile değil.
- Ücretli katman ya da Vertex AI bu yasağı kaldırmaz; iki koşul metninde de aynı madde vardır.
- Bu yüzden **canlı Gemini entegrasyonu yayın engellidir.** Engel iki yoldan biriyle kalkar: (a) Google'dan bu kullanım için **yazılı uygunluk**, (b) **farklı sağlayıcı kararı** (yeni ADR). Hukuk ve mağaza değerlendirmesi buna bağlıdır **[DANIŞMAN]**.
- **2026-12-20:** (b) yolu seçildi: [ADR 0025](0025-kendi-sunucumuzda-acik-model.md) (kendi sunucumuzda açık model). Gemini yalnız geliştirme ve karşılaştırma içindir.

**Kullanım tablosu:**

| Kullanım | Karar |
|---|---|
| `FakeLlmProvider` ile geliştirme | Serbest |
| Gemini ile sentetik değerlendirme | Ayrı geliştirici test ortamında |
| Hoca sunumu | Yalnız sentetik veri, izole test ortamı |
| Çocuk ve genç profillerinde Gemini | **Asla** (ADR 0023) |
| Yetişkin profillerinde canlı Gemini | Yazılı uygunluk gelene kadar **kapalı** |
| Gerçek kullanıcı trafiği | Uygunluk ya da başka sağlayıcı kararı beklenir |

**Kod düzeyinde kilit:** `production` kipinde `providerId=gemini` yapılandırması doğrulamadan geçmez ve sunucu başlamaz. Kilidi açmanın tek yolu, bu kaydın durumunu "uygunluk alındı" yapan ve koddaki durum sabitini değiştiren **ayrı bir değişikliktir**. Kilit testle korunur (görev 5).

B5'in geri kalanı (sunucu katmanı, istemci, değerlendirme, "Neden?" aracı) bu engelden etkilenmez. Sağlayıcı `LlmProvider` arayüzünün arkasındadır; başka sağlayıcıya geçiş uygulama sürümü gerektirmez (ADR 0007).

## 7. Veri konumu ve KVKK m.9

| Yol | ML işleme konumu | Saklama konumu |
|---|---|---|
| **Gemini API** (seçilen) | Konum taahhüdü yok | Kötüye kullanım kayıtları "herhangi bir ülkede" geçici saklanabilir (§4.3) |
| Vertex AI küresel uç | Her yerde işlenebilir, veri yerleşimi güvencesi yok | — |
| Vertex AI AB çoklu bölge (`eu`) | Hydrogen için **AB çoklu bölgesi destekleniyor** (ABD çoklu bölgesi de). Tek ülke düzeyinde işleme yok. `eu` uç noktası yalnız AB üye devletlerini kapsar (BK ve İsviçre hariç) | Müşterinin seçtiği bölge; kötüye kullanım kayıtları da aynı bölgede (en çok 90 gün) |

Kaynak: Vertex veri yerleşimi sayfası (son güncelleme 2026-12-18) **[DOĞRULANDI 2026-12-19]**.

**KVKK m.9 notu [DANIŞMAN].** Seçilen Gemini API yolunda kullanıcı metni Türkiye dışına aktarılır ve aktarımın gideceği ülke belirsizdir. ADR 0020 §5'teki aktarım basamakları (yeterlilik kararı, uygun güvenceler, arızi istisnalar) bu aktarım için ayrıca değerlendirilir. Konumu belli olmayan bir aktarımın hangi basamağa girebileceği danışmana sorulur. AB'de işleme gerekirse seçenek Vertex AI `eu` çoklu bölgesidir. Bu durumda kimlik doğrulama değişir (aşağıda), fiyat "küresel olmayan" satırından okunur ve veri yerleşimi taahhütleri yeniden doğrulanır. **Vertex'e geçiş bu kaydın kapsamında değildir;** gerekirse yeni bir karar kaydı açılır.

**Kimlik doğrulama yolları:**

| Yol | Kimlik doğrulama |
|---|---|
| Gemini API (`generativelanguage`) | API anahtarı, `x-goog-api-key` başlığı, Serverpod `getPassword`. Ücretsiz katman yalnız bu yolda çalışır |
| Vertex AI | ADC/OAuth taşıyıcı belirteci (Bearer). Servis hesabı yalnız sunucuda. API anahtarı kullanılmaz |

## 8. Fiyat ve maliyet formülü

| Yol / katman | Girdi (USD / 1M token) | Çıktı, düşünme dahil (USD / 1M token) | Kaynak |
|---|---|---|---|
| Gemini API ücretsiz | Ücretsiz | Ücretsiz | Hydrogen ve fiyat sayfası **[DOĞRULANDI 2026-12-19]** |
| Gemini API ücretli, Standard | **1,50** | **7,50** | Aynı **[DOĞRULANDI 2026-12-19]** |
| Gemini API ücretli, Batch / Flex | 0,75 | 3,75 | Aynı (kullanılmaz: eşzamanlı değil) |
| Gemini API ücretli, Priority | 2,70 | 13,50 | Aynı (kullanılmaz) |
| Gemini API örtük önbellek okuma | 0,075 | — | Aynı |
| Vertex AI küresel | 1,50 | 7,50 | Vertex fiyat sayfası **[DOĞRULANDI 2026-12-19]** |
| Vertex AI küresel olmayan | 1,65 | 8,25 | Aynı **[DOĞRULANDI 2026-12-19]** |

- Vertex fiyat sayfasında yalnız "Global" ve "Non-global" satırları var; AB çoklu bölgesinin "Non-global" satırından faturalandığı **varsayılıyor**, ayrı bir AB SKU'su **[DOĞRULANMADI]**.
- Seçilen yol (Gemini API, Standard) için sayaç fiyatı: girdi 1,50, çıktı 7,50 USD/MTok. Fiyat yapılandırmada sabitlenir ve gerçek uç adresle eşleşmelidir.
- Fiyat değişiklikleri yayımlandıktan 30 gün sonra yürürlüğe girer (ücretli hizmet koşulları) **[DOĞRULANDI 2026-12-19]**.
- Ek savunma: AI Studio'da proje düzeyi aylık harcama tavanı var. Deneysel bir özelliktir ve yaklaşık 10 dakikalık gecikmeyle aşım olabilir **[DOĞRULANDI 2026-12-19]**. Sunucu tarafındaki günlük tavan (ADR 0024 §6) asıl korumadır.

**Token alanları [DOĞRULANDI 2026-12-19]** (`usageMetadata`):

- `promptTokenCount`: istemdeki token'lar (önbelleğe alınan kısım dahil).
- `cachedContentTokenCount`: istemin önbellekten gelen kısmı.
- `candidatesTokenCount`: yanıt token'ları.
- `thoughtsTokenCount`: düşünme token'ları.
- `toolUsePromptTokenCount`: araç kullanımı istemi (bizde araç yok, 0 beklenir).
- `totalTokenCount` = istem + araç istemi + düşünme + yanıt.

Belge: "Düşünme açıkken yanıt fiyatı çıktı ve düşünme token'larının toplamıdır."

**Maliyet formülü (sayacın kullandığı tek formül):**

```text
maliyet_usd = promptTokenCount × girdi_fiyatı / 1e6
            + (candidatesTokenCount + thoughtsTokenCount) × çıktı_fiyatı / 1e6
```

- `totalTokenCount` **ayrıca toplanmaz**; düşünme token'ları iki kez sayılmaz.
- Önbellek indirimi sayaçta uygulanmaz: bütün `promptTokenCount` tam fiyattan sayılır (tutucu tahmin; gerçek fatura eşit ya da düşüktür).
- `toolUsePromptTokenCount` sıfırdan büyük gelirse girdi fiyatıyla eklenir ve bir uyarı sayacı artar (araç tanımlamadığımız için beklenmez).
- Birim testi: düşünme token'ı içeren örnek `usageMetadata` için beklenen maliyet hesaplanır; `totalTokenCount` ile çift sayım olmadığı doğrulanır (görev 15).

**Örnek (yalnız açıklama; değerler değerlendirmede ölçülür).** İstem 3.000, yanıt 80, düşünme 400 token: 3.000 × 1,50 / 1e6 + 480 × 7,50 / 1e6 = 0,0045 + 0,0036 = **0,0081 USD**. Bu bir tahmin değil, formülün gösterimidir.

## 9. Ölçüt tablosu (ADR 0007 madde 6)

| Ölçüt | Hydrogen (Gemini API) | Durum |
|---|---|---|
| Şema destekli çıktı | Var; JSON Schema alt kümesi, sözdizimi garantili, değer doğrulaması uygulamada | [DOĞRULANDI 2026-12-19] |
| Türkçe başarısı | Değerlendirme setiyle ölçülür (yz-test-a; hedef ≥ %95 geçerli JSON, ≥ %90 tam eşleşme, ret: yarışmaya dönüşmeyen ≥ %95 ve doğru nedenle ≥ %90, ADR 0024; 2026-12-22 öncesi hedef %100 idi) | Ölçülmedi |
| Gecikme | Google p50/p95 yayımlamıyor; bütçe deneme başına 2,5 sn | [DOĞRULANMADI]; ölçülecek |
| Maliyet | 1,50 / 7,50 USD/MTok (ücretli Standard); ücretsiz katman kotalı | [DOĞRULANDI 2026-12-19] |
| Eğitimde kullanmama | Ücretli: kullanılmaz. Ücretsiz: kullanılır | [DOĞRULANDI 2026-12-19] |
| Saklama | API kaydı: `store:false` + proje ayarı ile kapalı. Kötüye kullanım kaydı: 55 gün, kapatılamaz | [DOĞRULANDI 2026-12-19] |
| Veri konumu | Gemini API'de taahhüt yok; Vertex `eu` seçeneği var | [DOĞRULANDI 2026-12-19]; m.9 [DANIŞMAN] |
| İçerik güvenliği | Ayarlanabilir güvenlik filtreleri ve çocuk güvenliği gibi temel zararlara karşı yerleşik koruma. Bizim modelimiz zaten yalnız niyet döndürür; güvenlik engeli `invalidOutput` olur | [DOĞRULANDI 2026-12-19] |
| Yaş koşulu | 18 yaş altının erişmesi muhtemel uygulamada yasak | **Yayın engeli** (§6) |

## 10. Ücretsiz katman kotası

Hydrogen'in ücretsiz katman istek ve gün kotası rate-limits sayfasında model bazında **yazılı değil**; sayfa "etkin sınırlarınızı AI Studio'da görün" diyor **[DOĞRULANMADI]**. Bilinenler **[DOĞRULANDI 2026-12-19]**:

- Sınırlar proje başınadır, anahtar başına değildir.
- RPD Pasifik saatiyle gece yarısı sıfırlanır.
- Belirtilen sınırlar garanti değildir.

Kota aşımı `providerUnavailable` sayılır ve istek kural sonucuna düşer. Geliştirici, kotayı sunucuya anahtarı koyduğunda AI Studio panelinden okuyup docs/14'e yazar.

## 11. Kaynaklar (okuma tarihi 2026-12-19)

| Kaynak | Adres | Sayfadaki tarih |
|---|---|---|
| Gemini API ek hizmet koşulları | <https://aistudio.google.com/docs/terms> (eski adres `ai.google.dev/gemini-api/terms` buraya yönleniyor) | Yürürlük 2026-03-23 |
| Gemini 4 Hydrogen yenilikleri (generateContent) | <https://aistudio.google.com/docs/whats-new-gemini-4-hydrogen?generate-content=true> | — |
| Gemini 4 Hydrogen model kartı | <https://aistudio.google.com/docs/models/gemini-4-hydrogen> | — |
| Fiyatlandırma | <https://aistudio.google.com/docs/pricing> | — |
| Düşünme kılavuzu | <https://aistudio.google.com/docs/thinking?generate-content=true> | — |
| Yapılandırılmış çıktı | <https://aistudio.google.com/docs/structured-output?generate-content=true> | — |
| Token sayımı | <https://aistudio.google.com/docs/tokens?generate-content=true> | — |
| generateContent API başvurusu | <https://aistudio.google.com/api-reference/generate-content/generate-content> | — |
| API hataları | <https://aistudio.google.com/docs/api-errors?generate-content=true> | — |
| Hız sınırları | <https://aistudio.google.com/docs/rate-limits> | — |
| Faturalandırma | <https://aistudio.google.com/docs/billing> | — |
| Kayıtlar (`store`) | <https://aistudio.google.com/docs/logs-datasets> | — |
| Kayıt ve paylaşım politikası | <https://aistudio.google.com/docs/logs-policy> | — |
| Kötüye kullanım izleme (Gemini API) | <https://aistudio.google.com/docs/usage-policies> | — |
| Kullanılabilir bölgeler | <https://aistudio.google.com/docs/available-regions> | — |
| Google Cloud Hizmete Özgü Koşullar §20(d) | <https://cloud.google.com/terms/service-terms> | Son değişiklik 2026-12-11 |
| Vertex veri yerleşimi | <https://docs.cloud.google.com/gemini/platform/resources/data-residency> | Son güncelleme 2026-12-18 |
| Vertex sıfır veri saklama | <https://docs.cloud.google.com/gemini/platform/resources/zero-data-retention> | Son güncelleme 2026-12-18 |
| Vertex kötüye kullanım izleme | <https://docs.cloud.google.com/gemini/platform/models/safety/abuse-monitoring> | Son güncelleme 2026-12-18 |
| Vertex fiyatları | <https://cloud.google.com/vertex-ai/generative-ai/pricing> (`cloud.google.com/model-garden/pricing` adresine yönleniyor) | — |

## Sonuçlar

- Sunucu katmanı (`LlmProvider`, `GeminiProvider`, `FakeLlmProvider`) bu kayda göre yazılır. Gemini isteğinde: model ayarı, `thinkingLevel: LOW`, `responseMimeType: "application/json"` + `responseJsonSchema`, `maxOutputTokens: 1024` (sabit üst sınır, ADR 0024 §6), zorunlu `store: false`; örnekleme parametresi yok; kimlik, `installId`, IP, yaş yok.
- Yapılandırma doğrulaması üç kilit taşır: staging/production'da `GEMINI_TIER=free` yok; staging/production'da `fake` yok; production'da `gemini` yok (yayın engeli durum sabiti değişmedikçe).
- Gizlilik metni (docs/09) ve onay diyaloğu: sağlayıcı adı (Google), mutlak güvence yok, Google'ın 55 günlük güvenlik kaydı ve olası insan incelemesi.
- Geri dönüş yolu: sağlayıcı yapılandırmayla değişir. İkinci sağlayıcı bağdaştırıcısı "Sonraya kalanlar"dadır.

## Açık konular

Kapanan (kullanıcı kararı 2026-12-19):

- Yanıt şeması alanı: `responseMimeType: "application/json"` + `responseJsonSchema` (§1, §3).
- `store: false` generateContent'te de zorunlu; AI Studio proje kaydı kapalı (§4.2; denetim listesi §5).

Açık:

1. **Kötüye kullanım kaydı süresi** bilgi olarak korunur: Gemini API'de 55 gün, konum taahhüdü yok. Plan notundaki "90 gün, seçilen bölgede" Vertex'e aittir (§4.3).
2. Hydrogen ücretsiz katman kotası, tüketici aboneliğinin API'yi kapsamadığı bilgisi ve AB SKU'su **[DOĞRULANMADI]**.
3. `low` düşünme düzeyinde gecikme, 2,5 sn deneme bütçesiyle uyumlu mu: değerlendirmede ölçülür. Uyumsuzsa ADR 0024 §5 sınırları kullanıcı kararıyla güncellenir.
4. **Yayın engeli** (§6) ve KVKK m.6/m.9 değerlendirmesi **[DANIŞMAN]**.
