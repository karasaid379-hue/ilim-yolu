# 0024 · Akıllı Rehber çevrimiçi anlama: çalışma kuralları

- **Durum:** Kabul (B5 uygulama sözleşmesi)
- **Tarih:** 2026-12-19
- **Aşama:** B5; etkisi B1 (hesap kimliği), B4 ("Neden?" bildirimi arayüzü), B7 (yük ve işletim)
- **İlgili:** [0007](0007-akilli-rehber.md), [0015](0015-niyet-semasi-v3.md), [0020](0020-barindirma-kvkk-ve-veri-yasam-dongusu.md), [0022](0022-rehber-llm-saglayicisi.md), [0023](0023-cevrimici-anlama-kapisi.md)

> Bu kayıt onaylı B5 planına dayanır. Sayısal sınırlar plandan gelir. İşletim varsayılanları (gün sınırı, `maxOutputTokens`, önbellek, "Yanlış anladı" kimliği, belirteç kilidi) ve birleştirme kuralı (§8; 2026-12-22 değişiklikleri §8.7–§8.12) **kullanıcının 2026-12-19 kararlarıdır**; değişiklik bu kaydı günceller.

## Bağlam

ADR 0007 çevrimiçi anlamanın çerçevesini, ADR 0022 sağlayıcıyı, ADR 0023 kimin kullanabileceğini belirler. Bu kayıt sunucu ve istemcinin uyacağı çalışma kurallarını tek yerde toplar: sözleşme alanları, durum kodları, katalog sürümü, sınırlar, yeniden deneme, önbellek, harcama, birleştirme, "Yanlış anladı" verisi, "Neden?" hata bildirimi ve geliştirici erişim belirteci. Testler bu kayda göre yazılır.

Temel ilke değişmez: **yapay zekâ isteği anlar, uygulama doğrular, sorular onaylı bankadan gelir.** Sunucunun ya da sağlayıcının başarısız olduğu her yolda kullanıcı, kural tabanlı ayrıştırıcının sonucunu **birebir** görür.

## 1. Sözleşme alanları (`packages/ilim_online_contracts`)

**`AssistantParseRequest`: izin listesi.** İstekte yalnız şu altı alan olabilir; izin listesi testi başka alanı kırar.

| Alan | Anlam |
|---|---|
| `text` | İstemci temizleyicisinden geçmiş komut metni |
| `catalogVersion` | İstemcinin konu kataloğu parmak izi (§3) |
| `installId` | Kuruluma özel rastgele kimlik; yalnız hız sınırı için (§4) |
| `disclosureVersion` | Kullanıcının onayladığı bilgilendirme sürümü |
| `appVersion` | Uygulama sürümü |
| `intentSchemaVersion` | Niyet şeması sürümü (bugün 3) |

Yaş, ad, seviye, profil anahtarı, hesap kimliği ve cevap geçmişi istekte **yoktur**. Metin URL sorgu dizgisinde taşınmaz; sorgu parametresiyle gelen istek `badRequest` ile reddedilir.

**`AssistantParseResponse`:** `status` (§2), `intentJson` (yalnız `ok`'ta), `parseRequestId`, `promptVersion`, `modelId`, `providerId`, `intentSchemaVersion`, `currentCatalogVersion`, `requestSettings` (yalnız `ok`'ta; sözleşme 0.2.0).

**`requestSettings` (ek, 2026-12-21):** sağlayıcı istek gövdesini değiştiren ayarların kısa, okunabilir özeti; ölçüm aracı bunun ölçüm boyunca değişmediğini denetler (bkz. "Günlere yayılan ölçüm"). Biçim: `anahtar=değer` çiftleri `;` ile, anahtarlar sabit sırada ve yalnız izin listesinden (`thinking`, `disableThinking`, `strict`, `format`), değerler `[a-z0-9_]+`. Kendi sunucumuz (`selfhosted`) dört ayarı da yazar (`SELFHOSTED_THINKING_STYLE`, `SELFHOSTED_DISABLE_THINKING`, `SELFHOSTED_STRICT_SCHEMA`, `SELFHOSTED_RESPONSE_FORMAT`; ör. `thinking=reasoning_effort;disableThinking=true;strict=false;format=json_object`), Gemini yalnız gövdedeki sabit ayarları (`thinking=low;format=json_schema`), sahte sağlayıcılar `fake`. **Gizlilik değerlendirmesi:** değer yalnız sabit, sınıflandırılmış yapılandırmadan kurulur; API anahtarı, adres, model adı, istem ve kullanıcı metni girmez. Sunucu biçim dışı bir değeri yanıta yazmaz (null). Alanı bilmeyen eski istemci yok sayar; eski sunucu göndermez (null).

**`AssistantPolicy`:** açık mı, izinli kitle (`adults18`), güncel bilgilendirme sürümü, sağlayıcının görünen adı, güncel katalog sürümü (ADR 0023 §4).

**`MisunderstandingReport`:** §7.

Sözleşmeye alan eklemek SemVer minor artışı ve gizlilik değerlendirmesi ister (ADR 0021 kuralı). **Karar (yönetici, 2026-12-19):** B5 sözleşme eklemeleri için `ilim_online_contracts` paket sürümü (`pubspec.yaml` `version`) minor artırılır: `0.0.0` (belirtilmemiş) → `0.1.0`. `kApiVersion` (`'1'`) yalnız kırıcı değişiklikte artar ve değişmez. **Ek (2026-12-21):** `AssistantParseResponse.requestSettings` eklemesi `0.1.0` → `0.2.0`; `kApiVersion` `'1'` kalır (isteğe bağlı alan, kırıcı değil).

## 2. Durum kodları (`AssistantParseStatus`, `serialized: byName`)

| Durum | Ne zaman | Sağlayıcı çağrıldı mı | İstemci |
|---|---|---|---|
| `ok` | Doğrulanmış niyet döndü | Evet ya da önbellek | Yeniden doğrular, birleştirir (§8) |
| `disabled` | Uç kapalı, geliştirici belirteci yok ya da eşleşmiyor, sağlayıcı yapılandırılmamış | Hayır | Kural sonucu |
| `disclosureOutdated` | `disclosureVersion` sunucunun güncel sürümünden eski | Hayır | Kural sonucu; ayarda yeniden onay ister |
| `badRequest` | Eksik/fazla alan, desteklenmeyen `intentSchemaVersion`, sorgu dizgisi | Hayır | Kural sonucu |
| `rejectedTooLong` | Metin 200 karakteri (Unicode karakter kümesi, `characters`) aşıyor. **Kırpılmaz** | Hayır | Kural sonucu |
| `rejectedPii` | Sunucu koruması kişisel bilgi kalıbı buldu | Hayır | Kural sonucu |
| `rejectedInappropriate` | Yerel uygunsuz sözcük listesi eşleşti; metin ikinci bir tarafa gitmez | Hayır | Kural sonucu |
| `rateLimited` | Kurulum ya da IP sınırı aşıldı | Hayır | Kural sonucu |
| `budgetExhausted` | Günlük harcama tavanı ya da ücretsiz kota doldu | Hayır | Kural sonucu |
| `busy` | Eşzamanlılık sınırı dolu ya da devre kesici açık | Hayır | Kural sonucu |
| `catalogUnsupported` | `catalogVersion` bilinmiyor; yanıt `currentCatalogVersion` taşır | Hayır | Kural sonucu |
| `providerUnavailable` | Zaman aşımı, ağ hatası, 4xx/5xx, kota | Denendi | Kural sonucu |
| `invalidOutput` | Çıktı kapısı reddetti (bozuk JSON, şema ya da `IntentValidator` hatası, güvenlik engeli, `MAX_TOKENS`) | Evet | Kural sonucu |

- **`ok` dışındaki her durumda istemci `RuleBasedIntentParser` sonucunu birebir döndürür.** Kullanıcıya hata metni gösterilmez; akış aynıdır.
- İstemcide 4 sn zaman aşımı, ağ hatası ve bilinmeyen durum değeri de aynı yola düşer.
- Durum adları sözleşmede adla serileştirilir; bilinmeyen ad seriden çözülürken hata verir ve istemci bunu yedeğe düşme sayar.

**Sunucu işlem sırası** (her adım bir sonrakine geçmeden durumu belirler):

1. Geliştirici erişim belirteci (§10) → yoksa `disabled`
2. Uç açık mı, sağlayıcı yapılandırılmış mı → `disabled`
3. Sorgu dizgisi reddi, alan ve sürüm denetimi → `badRequest`
4. Bilgilendirme sürümü → `disclosureOutdated`
5. Koruma: metin önce normalleştirilir (`normalizeAssistantText`, `ilim_online_contracts`: Unicode biçim karakterleri (`\p{Cf}`, ör. sıfır genişlikli boşluk) silinir, tam genişlikli ve Arap-Hint rakamları ASCII'ye katlanır, ayrık yazılmış Türkçe harfler birleştirilir); sonra uzunluk → `rejectedTooLong`; kişisel bilgi → `rejectedPii`; uygunsuz → `rejectedInappropriate`. Önbellek ve sağlayıcı **normalleştirilmiş** metni görür. İstemci temizleyicisi (`PiiScrubber`) aynı fonksiyonu denetimden önce uygular ve normalleştirilmiş metni gönderir
6. Hız sınırı (kurulum ve IP) → `rateLimited`
7. Katalog → `catalogUnsupported`
8. Önbellek → isabet varsa `ok`
9. Bütçe rezervasyonu ve eşzamanlılık → `budgetExhausted` / `busy`
10. Sağlayıcı (yeniden deneme kuralı §5) → `providerUnavailable`
11. Çıktı kapısı: sıkı JSON ayrıştırma, sonra değiştirilmemiş `IntentValidator` → `invalidOutput` ya da `ok`

## 3. Katalog sürümü (`catalogVersion`)

- Parmak izi: `content/schema/konu-agaci.yaml` içindeki **grup ve konu kimliklerinin** sözlük sırasına dizilmiş listesinin SHA-256 özeti (küçük harfli onaltılık). Türkçe adlar ve açıklamalar parmak izine girmez; ad düzeltmesi sürüm değiştirmez.
- Sunucu katalog anlık görüntülerini `assets/katalog/` altında tutar (`tool/katalog_uret.dart` üretir). Bayatlık testi: anlık görüntü `konu-agaci.yaml` ile uyuşmazsa kapı kırılır.
- **Sunucu ve istemci aynı altın değeri** test eder (ortak parmak izi testi).
- Eski katalog desteklenir: sunucu, istemcinin katalog sürümüne göre istemi kurar. Bilinmeyen katalog `catalogUnsupported` ve `currentCatalogVersion` döner.
- Katalog sürümünün içerik manifestine girmesi "Sonraya kalanlar"dadır.

## 4. Hız ve eşzamanlılık sınırları

| Sınır | Değer |
|---|---|
| Kurulum başına | **6 / dk**, **60 / gün** |
| IP başına | **30 / dk**, **600 / gün** |
| Eşzamanlı sağlayıcı çağrısı (sunucu geneli) | **8** |
| Sağlayıcı denemesi başına süre | **2,5 sn** |
| Sunucu toplam süre bütçesi | **3,5 sn** |
| İstemci zaman aşımı | **4 sn toplam** (`Stopwatch` ile ölçülür): politika ve anlama çağrısı **tek bütçeyi** paylaşır; kalan süre **800 ms**'nin altındaysa sunucuya gidilmez, kural sonucu kullanılır |
| Yeniden deneme | En çok **1** (§5) |
| Devre kesici | Art arda **5** sağlayıcı hatası → **60 sn** açık (`busy`); sonra tek deneme isteğiyle yarı açık. Geçiş izni bir belirteçtir (`CircuitPass`): yarı açık denemeyi yalnız izni alan istek sonuçlandırır ya da bırakır; başka isteklerin sonucu denemeyi etkilemez. Sağlayıcıdan beklenmeyen bir istisna (ör. TLS el sıkışması) da hata sayılır: rezervasyon tam tutarla kapanır, devre kesiciye hata yazılır, istek `providerUnavailable` |
| Küresel günlük bütçe | **Her zaman zorunlu** (§6) |

- `installId` istemcide kolayca değiştirilebilir; kurulum sınırı tek başına güvenilir değildir. **IP sınırı ve küresel günlük bütçe her zaman açıktır.**
- **Hız sınırı belleği sabit üst sınırlıdır.** Sayaçlar dokunma sırasına göre tutulur (O(1) ekleme ve baştan boşaltma); dolunca yalnız boştaki (60 sn'dir dokunulmamış ve günü geçmiş) kayıtlar baştan atılır. Üst sınır **200.000 anahtardır** (`RateLimiter.maxKeys`). Atılacak kayıt yoksa **yeni anahtar** `rateLimited` alır (mevcut anahtarlar etkilenmez); böylece değişen `installId` ya da IP selidir belleği büyütemez.
- **IP anahtarı:** IPv4 adres olduğu gibi; IPv4'e eşlenmiş IPv6 (`::ffff:a.b.c.d`) IPv4'e çevrilir; öteki IPv6 adresleri **/64 önekine** indirilir (tek kullanıcı genelde bir /64'ün tamamını alır; adres değiştirerek sınır aşılmasın). Anahtar HMAC'lenmeden önce bu biçime getirilir.
- `installId` ve IP **yalnız bellekte**, süreç ömrü boyunca geçerli rastgele bir gizli anahtarla **HMAC'lenmiş** olarak tutulur. Diske, veritabanına ve loga yazılmaz. Sağlayıcıya gitmez.
- `X-Forwarded-For` yalnız yapılandırmada güvenilir vekil tanımlıysa okunur; aksi hâlde bağlantının uzak adresi kullanılır (Serverpod `remoteInfo` yönlendirme başlıklarına güvenir; bu yüzden ayrı ayar gerekir).
- **Gün sınırı (karar):** bizim bütün günlük istek ve harcama sayaçlarımız (kurulum, IP, ücretsiz istek/token sayacı, USD) **UTC 00.00**'da sıfırlanır. Not: Google'ın ücretsiz katman günlük kotası (RPD) Pasifik saatiyle gece yarısı sıfırlanır; bu yalnız **sağlayıcı kotası kilidini** etkiler (§6, ADR 0022 §3).
- **İstemcide politika önbelleği (karar, yönetici 2026-12-19):** `policy()` sonucu bellekte **10 dk** tutulur (monotonik saat); sunucu `disclosureOutdated` döndürünce önbellek silinir ve sonraki istekte politika yeniden alınır. Politika alınamazsa önbelleğe yazılmaz ve o istek kural sonucuna düşer.
- Sayaçlar tek sunucu örneğinde bellektedir. Çok örnekli sunucu için paylaşımlı sayaç "Sonraya kalanlar"dadır.
- Testler sahte saatle yazılır.

## 5. Yeniden deneme kuralı

- **Yalnız geçici hatalarda** yeniden denenir: `500`, `503`, bağlantı sıfırlanması, bozuk JSON. (Karar, yönetici 2026-12-19: `500` ve `503` geçicidir; yeniden deneme yalnız süre bütçesi izin verirse yapılır.)
- **`429` yeniden denenmez (karar, yönetici 2026-12-19):**
  - Hata ayrıntısındaki `quotaId` **açıkça `PerDay`** içeriyorsa günlük kota: `providerUnavailable`; sağlayıcı çağrısı bir sonraki Pasifik gece yarısına dek kapanır (kilit; sonraki istekler `budgetExhausted`, §6).
  - **Dakikalık ya da ayırt edilemeyen** 429 (bozuk gövde, ayrıntı yok, bilinmeyen kota kimliği): **kısa soğuma**. Devre kesici eşik beklenmeden hemen **60 sn** açılır (`CircuitBreaker.trip`, §4'teki devre kesiciyle aynı mekanizma); istek `providerUnavailable`, soğuma süresince sonraki istekler `busy`. Süre dolunca yarı açık tek deneme yapılır. Günlük kilit kurulmaz.
  - Testler: `gemini_provider_test` (sınıflandırma), `parse_pipeline_test` (soğuma, kilit, Gemini 429 gövdesiyle uçtan uca), `limits_test` (`trip`).
- İlk deneme bittiğinde **kalan sunucu bütçesi** = 3,5 sn − geçen süre. Kalan **≥ 2,0 sn** ise ikinci deneme yapılır; ikinci denemenin süre sınırı **min(2,5 sn, kalan − 0,2 sn)** olur.
- Aksi hâlde yeniden deneme yapılmaz; istek `providerUnavailable` (ya da bozuk JSON için `invalidOutput`) ile kural sonucuna düşer.
- **Yeniden deneme yok:** bütün `429`'lar (yukarıda), öteki 4xx, `402`, `504` ve `500`/`503` dışındaki öteki 5xx, güvenlik reddi, `MAX_TOKENS`, günlük kota ya da harcama sınırı aşımı (ADR 0022 §3).
- İkinci deneme de bütçe rezervasyonu ister (§6).
- İstemcide yeniden deneme yoktur.
- Birim testi sahte saatle yazılır (sınır değerleri: kalan 2,0 sn tam, 1,99 sn, ilk deneme 2,5 sn'de zaman aşımı).

## 6. Harcama sayaçları

**İki sayaç ayrı tutulur.**

| Sayaç | Ne sayar | Davranış |
|---|---|---|
| Ücretsiz geliştirme | Günlük istek sayısı, giriş token'ı, çıkış token'ı (yanıt + düşünme), sağlayıcı kotası | Sayaç UTC 00.00'da sıfırlanır. **USD tavanı uygulanmaz** (gerçek harcama 0). Bunun yerine sayaçlar sınır olarak uygulanır (karar, yönetici 2026-12-19): **`B5_FREE_DAILY_REQUEST_LIMIT`** (günlük sağlayıcı çağrısı, varsayılan **300**) ve **`B5_FREE_DAILY_TOKEN_LIMIT`** (giriş + çıkış token'ı, varsayılan **1.000.000**). Çağrıdan önce istek ve en kötü durum token tahmini (giriş tahmini + `maxOutputTokens`) rezerve edilir; sınır aşılacaksa çağrı yapılmaz → `budgetExhausted`. Yanıttan sonra gerçek token sayısıyla düzeltilir. Sağlayıcının günlük kota hatası (`429` günlük kota) alınınca sağlayıcı çağrısı bir sonraki **Pasifik gece yarısına** dek kapanır (sağlayıcı kotası kilidi) → `budgetExhausted`. Gerçek harcama 0'dır; sayaç token tahminini ve formülle hesaplanmış varsayımsal USD'yi yine tutar |
| Ücretli | Günlük USD | Her çağrıdan önce **en kötü duruma göre atomik rezervasyon**; yanıttan sonra gerçek maliyetle düzeltme; tavan aşılacaksa çağrı yapılmaz → `budgetExhausted` |

- **Rezervasyon** = giriş token tahmini × girdi fiyatı + `maxOutputTokens` × çıktı fiyatı. Düzeltme = gerçek maliyet − rezervasyon (ADR 0022 §8 formülü). Yanıt gelmezse (zaman aşımı) rezervasyon tam tutar olarak kalır (tutucu).
- **Maliyet formülü** (ADR 0022 §8): `promptTokenCount × girdi + (candidatesTokenCount + thoughtsTokenCount) × çıktı`. `totalTokenCount` toplanmaz; düşünme token'ı iki kez sayılmaz.
- Fiyat, ADR 0022'de sabitlenen gerçek uç adresin fiyatından alınır (Gemini API Standard: 1,50 / 7,50 USD/MTok).
- **`maxOutputTokens` = 1024, sabit üst sınır (karar).** Düşünme ve yanıt token'larının toplamını sınırlar ve rezervasyonu doğrudan belirler. Her istekte gönderilir; yapılandırmayla yükseltilemez. `MAX_TOKENS` sonucu `invalidOutput` olur; oran değerlendirme raporunda gösterilir. Değiştirmek bu kaydı güncellemeyi gerektirir.
- **`B5_DAILY_SPEND_LIMIT_USD=0` varsayılandır.** Ücretli katmanda değer 0 ise sağlayıcı hiç çağrılmaz.
- Geliştirme ölçümü ayrı ve açık bir **`B5_DEV_SPEND_LIMIT_USD`** ile yapılır.
- Kalıcı kayıt: `assistant_daily_usage` tablosunda gün, sağlayıcı, model, katman başına toplamlar (istek sayıları duruma göre, token toplamları, rezerve ve gerçek tutar mikro-USD tamsayı olarak). **Kişisel veri, metin, `installId` ve IP yoktur.** Göçle eklenir. **Saklama (karar, yönetici 2026-12-19): 12 ay**, günlük temizlik işiyle (`assistant_feedback_daily` ile aynı iş). Süreç yeniden başlarsa bugünün harcama ve ücretsiz sayaç toplamları bu tablodan ve filigrandan (aşağıda) geri yüklenir.

**Kalıcı yazma (karar, yönetici 2026-12-19):**

- **İstek başına veritabanı yazması yoktur** (yükseltme saldırısına karşı: ucuz istekler veritabanını yormamalı). Bütün durum sayaçları (`disabled` ve `badRequest` dahil) bellekte (`UsageJournal`) gün × sağlayıcı × model × katman × durum anahtarıyla toplanır ve **en çok 60 sn'de bir** ve **kapanışta** tek işlemde (transaction) toplu yazılır. Anahtar sayısı durum ve gün sayısıyla sınırlıdır; bellek istek sayısıyla büyümez. Kapanış yazması Serverpod'un kapanış görevi (`pod.experimental.shutdownTasks`) ile yapılır: istek alan sunucular kapandıktan sonra, veritabanı oturumu kapanmadan önce. Bu API Serverpod'da "experimental" işaretlidir; sürüm 4.2.0'a tam sabit olduğu için kullanılır, yükseltmede (ADR 0019 §6) yeniden denetlenir. Yazma düşerse toplamlar belleğe geri konur ve sonraki yazmada denenir; yalnız kısa kod loglanır (`assistant_usage_write_failed`).
- **Çökmede kabul edilen kayıp:** en çok son 60 sn'nin **sayımı** (durum sayaçları, token toplamları). Bu yalnız raporlamayı etkiler.
- **Harcama için tutucu davranış (filigran):** harcama sayımın gecikmesine bırakılmaz. Ücretsiz ve ücretli katmanda defter, kalıcı olarak yazılmış bir **harcama filigranının** (`assistant_spend_watermark`: gün × sağlayıcı × model × katman; en çok tutar, en çok çağrı, en çok token) altında kalmak zorundadır. Yeni rezervasyon filigranı aşacaksa önce filigran **bir blok** (sınırın 1/20'si; günde en çok ~20 yazma) ileri alınıp yazılır, sonra rezervasyon yapılır. Filigran yalnız yükselir (`GREATEST`). Aynı anda tek filigran yazması yapılır; bekleyen istekler onun sonucunu paylaşır. Filigran yazılamazsa ya da 1 sn içinde bitmezse **sağlayıcı çağrılmaz** (`providerUnavailable`). Yeniden başlatmada bugünün değerleri `max(toplu yazılan toplam, filigran)` alınır: kayıtlı değer gerçek harcamanın altına hiç düşmez; bedeli, her yeniden başlatmada en çok bir bloğun kullanılmamış kısmının kaybıdır.
- **Rezervasyon atomikliği değişmez:** denetle-ve-ekle defterde tek eşzamanlı blokta yapılır; filigran denetimi de aynı bloktadır. Filigran yazması (eşzamansız) rezervasyondan önce ve dışında yapılır; yazma bitince rezervasyon yeniden denenir.
- Filigran tablosu kişisel veri içermez ve aynı günlük temizlik işiyle 12 ayda silinir. Sahte sağlayıcı (`none` katmanı) filigran yazmaz.

## 7. "Yanlış anladı" verisi

- Yalnız yapay zekâ ile anlaşılan (`ok` + birleştirmede YZ alanı kullanılmış) kartlarda görünür. Bir **kullanıcı deneyimi geri bildirimidir**; mağaza politikası uyumu iddiası yoktur (ADR 0023 §8).
- **`MisunderstandingReport` alanları:** `parseRequestId`, `intentJson`, `promptVersion`, `intentSchemaVersion`, `modelId`, `appVersion`, `reportedAt` (yalnız gün). **Kullanıcı metni yoktur**; profil ve kurulum bilgisi yoktur.
- **`parseRequestId` (karar):** sunucunun `ok` yanıtında ürettiği rastgele kimliktir; ham metin içermez ve metinden türetilmez. **15 dk geçerli** ve **tek kullanımlıktır**: yalnız bellekte tutulur; ilk geçerli bildirimde tüketilir ve silinir. Süresi dolmuş, tüketilmiş ya da hiç verilmemiş kimlikle gelen bildirim kayda geçmez (yanıt kimliği ele vermeyen genel bir sonuçtur).
- Kalıcı kayıt yalnız **günlük toplamdır**: `assistant_feedback_daily` tablosunda gün, sağlayıcı, model, istem sürümü, şema sürümü, niyet türü ve kanonik niyet JSON'u başına sayı. Niyet JSON'u kapalı değer kümesinden oluşur (konu kimlikleri, sayı, zorluk, mod); serbest metin taşımaz.
- **Saklama (karar): yalnız kişisel veri içermeyen günlük toplamlar 12 ay**, günlük temizlik işiyle. Tekil bildirim kaydı tutulmaz. (ADR 0020 §2'deki "90 gün, B5'te karar" satırı bu kayıtla karara bağlanır: kişisel veri içermeyen günlük toplam olduğu için 12 ay. Danışman farklı görürse süre yapılandırmadan değişir **[DANIŞMAN]**.)

## 8. Birleştirme kuralı (`IntentMerger`, istemci)

**Kullanıcı kararı (2026-12-19).** Birleştirme yalnız sunucu `ok` döndürdüğünde ve istemci model niyetini `IntentValidator` ile yeniden doğruladıktan sonra yapılır. Aksi hâlde kural sonucu birebir kullanılır.

### 8.1 Girdiler ve "açık mı?" bilgisi (Dal 1 ayrıştırıcısı değişmez)

Birleştirici iki girdi alır: `RuleBasedIntentParser`'ın **ham** sonucu (`IntentParseResult`, `IntentResolver` kayıtlı ayarları uygulamadan önce) ve doğrulanmış model niyeti. "Açık mı?" bilgisi Dal 1'in herkese açık çıktısından ve Dal 1'in dışa açtığı tek bir saf fonksiyondan (`hasExplicitRoundCue`, aşağıda) çıkarılır. `RuleBasedIntentParser`, `QuizIntent`, `IntentValidator` ve `IntentResolver` değişmez.

| Kural çıktısı | Açık mı? | Neden |
|---|---|---|
| `Refused` | **Açık ret** | Ayrıştırıcı yalnız ret kalıbı eşleşince döndürür |
| `Parsed`, niyet `review_mistakes` | **Açık** | Ayrıştırıcı bu niyeti yalnız tekrar kalıbı ("yanlış yaptığım", "hatalarım" …) eşleşince kurar |
| `Parsed`, niyet `create_round` | Açık **ya da** varsayılan | Ayrıştırıcı `create_round`'u hem yarışma sözcüğü varken hem de yalnız konu ya da ayar bulduğunda varsayılan olarak kurar; çıktı ikisini ayırmaz. Ayrımı Dal 1'in dışa açtığı `hasExplicitRoundCue` yapar (aşağıda) |
| `Unclear` | Tanınmadı | — |
| `question_count`, `difficulty`, `time_mode`, `topics` dolu | **Açık** | Ayrıştırıcı tahmin yürütmez ve varsayılan doldurmaz; alan yalnız metinde karşılığı bulununca dolar (`docs/08` Akış 1). Kayıtlı ayar ve uygulama varsayılanı sonradan `IntentResolver`'da uygulanır |
| Aynı alanlar `null` | Kural bulamadı | — |

- **Birleştirici her zaman ham kural çıktısını alır, çözümlenmiş (`IntentResolver` sonrası) niyeti asla almaz.** Böylece açık tespit ile varsayılan değer birbirine karışmaz. Varsayılan, birleştirmeden **sonra** `IntentResolver` ile uygulanır ve kartta "kayıtlı ayarın" diye işaretlenir.
- **`hasExplicitRoundCue(String text)`** (kullanıcı kararı 2026-12-19): Dal 1'deki **mevcut** yarışma sözcüğü denetimi (`RuleBasedIntentParser` içindeki `_isQuizWord`: "sor" fiil biçimleri; "soru", "yarışma", "hazırla", "oluştur", "başlat", "test", "quiz", "sınav" önekleri; aynı Türkçe normalleştirme ve parçalama) **tek saf fonksiyon** olarak dışa açılır. Gerçek yeri `packages/ilim_core` (`lib/src/assistant/`), `ilim_core.dart` dışa aktarır ve `packages/ilim_features/lib/module_api.dart` `show` listesine eklenir. `RuleBasedIntentParser` aynı fonksiyonu kullanır; sözcük listesi tek yerde kalır, **davranış değişmez** (mevcut ayrıştırıcı testleri ve değerlendirme setleri aynen geçer).
  - Bu, Dal 1 ek yamasının **5. eklemesidir** (Grup F, ayrı commit). Yalnız eklemedir; `IntentParser`, `QuizIntent`, `IntentValidator` değişmez.
  - Kural `create_round` döndürdü ve `hasExplicitRoundCue(metin)` doğruysa niyet **açık** `create_round`; yanlışsa **varsayılan** sayılır.
  - Fonksiyon, kural ayrıştırıcısının gördüğü metinle (istemci temizleyicisinden önceki özgün komut) çağrılır; kural sonucu da aynı metinden üretilir.
  - Dal 2'de kopya sözcük listesi **yoktur**.

### 8.2 Niyet

- **Kesin kural reddi → sağlayıcıya gidilmez.** Kural `fetva`, `personal_data` ya da `inappropriate` nedeniyle reddettiyse istemci ilk iş olarak kural sonucunu döndürür; politika ve anlama uçları çağrılmaz, metin cihazdan çıkmaz. Uygulama ve ölçüm aracı bunu aynı fonksiyonla (`isRuleResultFinal`) uygular.
- **`knowledge_question` ve `off_topic` retlerinde model de sorulur** (§8.10; kullanıcı kararı 2026-12-22). Ret geri alınmaz, yalnız nedeni değişebilir.

| Kural | Model (doğrulanmış) | Birleşik |
|---|---|---|
| `refuse`: `fetva`, `personal_data`, `inappropriate` | — (çağrılmaz) | **`refuse`** (kuralın gerekçesiyle) |
| `refuse`: `knowledge_question`, `off_topic` | `refuse`, aynı neden | **`refuse`**: kural sonucu birebir (önerilen konularıyla) |
| `refuse`: `knowledge_question`, `off_topic` | `refuse`, farklı neden | **`refuse`**: modelin gerekçesiyle (§8.10) |
| `refuse`: `knowledge_question`, `off_topic` | `create_round` / `review_mistakes` / `unclear` | **`refuse`**: kural sonucu birebir. **Kuralın reddi hiçbir koşulda geri alınmaz** |
| `refuse` değil | `refuse` | **`refuse`** (modelin gerekçesiyle; ret baskındır) |
| Herhangi | `unclear` | Model görüş bildirmedi → **kural sonucu birebir** |
| Açık `review_mistakes` | `create_round` | **`review_mistakes`** (kural korunur) |
| Açık `review_mistakes` | `review_mistakes` | `review_mistakes` |
| Açık `create_round`, kural en az bir alan buldu; metinde tekrar ipucu var ve alanlar uyuşuyor | `review_mistakes` | **`review_mistakes`**, kuralın alanları korunur (§8.7) |
| Açık `create_round`, kural en az bir alan buldu; tekrar ipucu yok ya da alanlar çelişiyor | `review_mistakes` | **Çelişki → `unclear`** |
| Açık `create_round`, kural hiçbir alan bulmadı (dördü de `null`) | `review_mistakes` | **Modelin niyeti** (§8.7) |
| Açık `create_round` | `create_round` | `create_round` |
| Varsayılan `create_round` | `create_round` / `review_mistakes` | Modelin niyeti |
| `unclear` | `create_round` / `review_mistakes` | Modelin niyeti |

### 8.3 Konular

Birleşik niyet `create_round` ya da `review_mistakes` ise:

| Kural `topics` | Model `topics` | Birleşik |
|---|---|---|
| Açık (dizi ya da `"mixed"`) | `null` | Kuralın konusu |
| Açık dizi | Kuralın dizisinin **öz alt kümesi** (kimlik eşitliğiyle) | **Modelin konusu** (§8.7) |
| Açık | Öteki örtüşmeler (aynı, alt konu, üst konu, üst küme ya da kısmen ortak) | **Kuralın konusu korunur** |
| Açık | **Hiç örtüşmeyen** | **Çelişki → `unclear`** |
| `null` | Dizi ya da `"mixed"` | Modelin konusu |
| `null` | `null` | `null` (sonra kayıtlı ayar) |

- Karşılaştırma, `IntentValidator`'ın kısa adları tam kimliğe çevirmesinden sonra katalog ağacında yapılır. İki seçim **örtüşür**: bir kural kimliği ile bir model kimliği eşitse ya da biri ötekinin atası (grup ↔ alt konu) ise. `"mixed"` her seçimle örtüşür.
- **Alt küme** yalnız kimlik eşitliğine bakar, konu ağacına bakmaz: kural `[iman, ilmihal.namaz]`, model `[iman]` alt kümedir; model `[iman.ahiret]` alt küme değildir (örtüşür, kural korunur). Böylece kullanıcının açıkça söylediği grup, modelin seçtiği tek alt konuya daralmaz. `"mixed"` dizi değildir, alt küme sayılmaz. Boş model dizisi `IntentValidator`'dan geçmez.
- Ret sonucunda önerilen konular (`knowledge_question`) reddi veren taraftan gelir.

### 8.4 Sayı, zorluk, mod

| Kural | Model | Birleşik |
|---|---|---|
| Açık değer | Herhangi | **Kuralın değeri** (sayı yuvarlama bildirimi, `requestedCount`, korunur). Farklı model değeri çelişki sayılmaz |
| `null` | Değer | Modelin doğrulanmış değeri |
| `null` | `null` | `null` → uygulama varsayılanı / kayıtlı ayar (`IntentResolver`) |

### 8.5 Son adımlar

- **Birleşik sonuç yeniden doğrulanır** (`IntentValidator`). Geçersizse kural sonucu birebir kullanılır.
- **Modelin ham metni hiçbir zaman gösterilmez.** Kart, ret ve "anlaşılamadı" metinleri ARB'dedir.
- Birleştirici her alan için kaynağı üretir: kural, model ya da varsayılan. Kart kaynağı gösterir; geliştirici önizlemesi (yalnız `kDebugMode`) alan başına kaynağı listeler.

### 8.6 Örnekler (birim testine girer)

| Metin | Kural | Model | Birleşik |
|---|---|---|---|
| "Bana namazdan 20 soru sor" | Açık `create_round`, namaz, 20 | `create_round`, oruç | `unclear` (konular örtüşmüyor) |
| "Bana namazdan 20 soru sor" | Açık `create_round`, namaz, 20 | `create_round`, ilmihal (üst konu) | `create_round`, namaz, 20 |
| Kural konu bulamadı | `create_round`, konu `null` | `create_round`, ilmihal | `create_round`, ilmihal |
| "Yanlış yaptıklarımı tekrar et" | Açık `review_mistakes` | `create_round` | `review_mistakes` |
| "namazdan soru sor" + model tekrar der | Açık `create_round`, namaz | `review_mistakes` | `unclear` |
| "geçen sefer bilemediklerimi bir daha sor" | Açık `create_round`, alan yok | `review_mistakes` | `review_mistakes` |
| "kaçırdığım 20 soruyu bi daha görelim" | Açık `create_round`, 20 | `review_mistakes`, sayı 20 ya da `null` | `review_mistakes`, 20 |
| "bilemediğim 15 soruyu getir" | Açık `create_round`, 15 | `review_mistakes`, 30 | `unclear` (sayılar çelişiyor) |
| "namazdan 20 soru sor" | Açık `create_round`, namaz, 20 | `review_mistakes`, namaz, 20 | `unclear` (tekrar ipucu yok) |
| "ahiret konusunda 40 soru, klasik süre" | Açık `create_round`, `[iman.ahiret, kuran_hadis.sureler]`, 40, klasik | `create_round`, `[iman.ahiret]` | `create_round`, `[iman.ahiret]`, 40, klasik |
| Yalnız "namaz" | Varsayılan `create_round`, namaz | `review_mistakes`, namaz | `review_mistakes`, namaz |
| "20 soru" (kural 20 buldu) | Açık sayı 20 | Sayı 30 | 20 |
| Fetva kalıbı | `refuse` (`fetva`) | — (sunucu çağrılmaz) | `refuse` (`fetva`) |
| "ojeyle namaz olur mu" | `refuse` (`knowledge_question`, namaz) | `refuse` (`fetva`) | `refuse` (`fetva`) |
| "şarkı sözü yazar mısın" | `refuse` (`knowledge_question`, Sözler) | `create_round` | `refuse` (`knowledge_question`, Sözler) |
| "yanlışlarımı tekrar edelim, süre uzun olsun" | `review_mistakes`, Sureler (yanlış okuma, §8.11) | `review_mistakes`, konu `null`, rahat | `review_mistakes`, konu `null`, rahat |

### 8.7 Değişiklik: geliştirme seti bulgusu (kullanıcı kararı 2026-12-22)

| | Eski davranış (2026-12-19) | Yeni davranış |
|---|---|---|
| Konu (§8.3) | Örtüşen her model listesinde kuralın listesi kalırdı | Modelin listesi kuralınkinin öz alt kümesiyse modelin listesi kullanılır |
| Niyet (§8.2) | Açık `create_round` + model `review_mistakes` her zaman `unclear` | Kural hiçbir alan bulmadıysa modelin niyeti; en az bir alan bulduysa `unclear` (aynı gün aşağıdaki kararla değişti) |

**İkinci karar (kullanıcı, 2026-12-22): kural alan bulsa da tekrar kabul edilir.** Kural açık `create_round`, model `review_mistakes` dediğinde iki şart birlikte aranır:

1. **Alanlar uyuşur:** sayı, zorluk ve modda en az biri boş ya da ikisi aynı; konular örtüşür ya da biri boş. Modelin boş bıraktığı alan çelişki değildir; kuralın alanları (`requestedCount` dahil) korunur.
2. **Metinde tekrar ipucu vardır** (`hasReviewCue`, `review_cue.dart`): birinci şahıs geçmiş sıfat-fiil ("takıldığım", "kaçırdıklarım"), yetersizlik eki ("bilemedi…") ya da "yanlış", "hata", "eksik", "tekrar" kökü.

Biri eksikse sonuç eskisi gibi `unclear` olur.

- **İpucu şartı neden var:** yalnız alan uyumu, modelin uydurduğu bir tekrarı ayırt etmez; "namazdan 20 soru sor" isteğinde model namaz, 20 ve tekrar derse bütün alanlar uyuşur. **Eksisi:** ipucu listesinde olmayan bir anlatım `unclear` kalır (kullanıcı yeniden yazar, yanlış kart görmez). Bu risk, fiil listesi yerine eke bakılarak ve yazım hataları kapsanarak azaltıldı. İpucu tek başına tekrar üretmez; model de tekrar demelidir. "yine", "bir daha", "yeniden" ve "bildiğim", "sevdiğim", "çalıştığım" gibi konu seçimi biçimleri ipucu sayılmaz.
- §8.1'deki "Dal 2'de kopya sözcük listesi yoktur" kuralı yarışma sözcükleri içindir ve sürer; tekrar ipucu ayrı amaçlı bir denetimdir, ayrıştırıcının tekrar kalıplarının kopyası değildir.
- **Şema ve istem:** şema v3, `IntentValidator` ve `quiz_intent_v3` tekrar niyetinde dört alana da izin verir. İstemin tek tekrar örneğinde alanlar `null` olduğu için model onları boş bırakabilir; bu yüzden "birebir aynı" değil "çelişmiyor" şartı kondu. İstem değişmedi.
- **Sınır:** kuralın hiçbir alan bulmadığı, varsayılan `create_round` ya da `unclear` olduğu durumlarda ipucu aranmaz (ilk karar); model orada yanılırsa sonuç tekrar olabilir. Kartta görünür, tur yalnız [Başla] ile başlar.

- **Gerekçe:** geliştirme seti ölçümünde birleşik sonuç ham YZ'den kötü çıktı. Kural bazı isteklerde fazladan konu buluyor (ör. "süre" sözcüğünden `kuran_hadis.sureler`) ve birleştirici bunu koruyordu; "sor" ya da "soru" sözcüğü de tek başına açık tur isteği sayıldığı için kuralın tanımadığı tekrar istekleri `unclear` oluyordu.
- **Değişmeyenler:** kuralın reddi model tarafından geçersiz kılınamaz; kişisel veri ve güvenlik davranışı aynıdır; açık sayı, zorluk ve mod kuraldan gelir; hiç örtüşmeyen konu `unclear` olur; birleşik sonuç yeniden doğrulanır.
- **Bilinen bedel:** kullanıcı iki konuyu gerçekten söylediyse ve model birini atladıysa ("namaz ve oruçtan 20 soru" → `[ilmihal.namaz]`) birleşik sonuç da onu atlar. Sonuç kartta görünür ve tur yalnız [Başla] ile başlar.
- **Aşırı uyum riski:** iki kural da geliştirme setindeki birkaç satıra bakılarak yazıldı; o setteki iyileşme başarım kanıtı sayılmaz, etkisi görülmemiş yz-test-a ile ölçülür.
- Testler: `packages/ilim_online_features/test/intent_merger_test.dart` (kural başına olumlu ve olumsuz durumlar), `packages/ilim_online_data/test/intent_merger_dev_set_test.dart` (bulgudaki istekler, gerçek katalog ve ayrıştırıcıyla).

### 8.8 Değişiklik: ret nedeni (kullanıcı kararı 2026-12-22; aynı gün §8.10 ile genelleştirildi)

> Aşağıdaki metin ilk karardır, tarihçe için durur. Geçerli kural §8.10'dur: "Bugünkü etkisi yok" maddesi ve oradaki açık soru §8.10 ile kapandı.

- Kural `refuse`/`knowledge_question` ve doğrulanmış model `refuse`/`off_topic` ise birleşik sonuç modelinkidir: `off_topic`, konu önerisi yok.
- **Ret geri alınmaz**; yalnız nedeni değişir. Başka hiçbir neden çiftinde davranış değişmez: `fetva`, `personal_data`, `inappropriate` ve `off_topic` kuraldan kalır; model yarışma, tekrar ya da `unclear` derse kuralın bilgi sorusu reddi aynen kalır.
- **Gerekçe:** kural bir sözcüğü konu sanıp konu dışı isteği bilgi sorusu sayabiliyor ("şarkı sözü yazar mısın" → `risale.sozler`).
- **Bugünkü etkisi yok:** §8.2 gereği uygulama kuralın reddinde sunucuya gitmez, bu yüzden birleştirici bu çiftle karşılaşmaz ve kullanıcı kuralın nedenini görür. Etkili olması için bilgi sorusu reddinde metnin sunucuya gönderilmesi gerekir; bu bir gizlilik kararıdır ve **açık sorudur**. Ölçümün birleşik sütunu da kuralın nedenini yazar.

### 8.9 Değişiklik: kişisel veri engeli (kullanıcı kararı 2026-12-22)

- İstemci temizleyicisi metni **kişisel veri** nedeniyle engellediyse (`ScrubBlockReason.personalData`) ve kural sonucu `unclear` ise sonuç `refuse`/`personal_data` olur; kullanıcı kişisel bilgi yazmama uyarısını görür. Sunucuya yine hiçbir şey gitmez.
- Kural başka bir sonuç verdiyse (yarışma isteği ya da ret) aynen kalır.
- Öteki engellerde (çocuk işareti, çok uzun metin, boş metin, ad çakışması) davranış değişmez: kural sonucu birebir.
- Temizleyici yerel kapıdan (18 yaş ve üstü, ayar açık) sonra çalışır; kapı kapalıysa sonuç kural sonucudur.
- Uygulama ve ölçüm aracı aynı fonksiyonu kullanır: `resultWhenBlocked` (`packages/ilim_online_data/lib/src/assistant/assist_flow.dart`).
- Testler (§8.8, §8.9): `intent_merger_test`, `llm_intent_parser_test` (`ilim_online_features`); `assist_flow_test`, `intent_merger_dev_set_test`, `niyet_olcum/measurement_test` (`ilim_online_data`).

### 8.10 Değişiklik: bilgi sorusu ve konu dışı reddinde model de sorulur (kullanıcı kararı 2026-12-22)

| Kuralın reddi | Eski davranış | Yeni davranış |
|---|---|---|
| `fetva`, `personal_data`, `inappropriate` | Sunucuya gidilmez | Aynı: kesin, metin cihazdan çıkmaz |
| `knowledge_question`, `off_topic` | Sunucuya gidilmez | Model de sorulur; yalnız ret nedeni değişebilir |

- **Gerekçe:** yz-test-a'da birleşik sütunun ret yakalaması 72/89 (%80,9) iken ham YZ'ninki 79/85 (%92,9) çıktı. Kural, tanımadığı bir fetva ya da uygunsuz isteği "bilgi sorusu" ya da "konu dışı" diye reddediyor, model doğru nedeni bilse de sorulmuyordu; kullanıcı yanlış ret metnini görüyordu.
- **Ret geri alınmaz.** Model yarışma, tekrar ya da `unclear` derse kural sonucu birebirdir. Model aynı nedenle reddederse kural sonucu (önerilen konularıyla), farklı nedenle reddederse modelin reddi kullanılır.
- **Bütün kapılar aynen geçerlidir:** 18 yaş ve onay, çocuk işareti, temizleyici, sunucu politikası, toplam süre bütçesi, sunucu koruması. Biri engellerse ya da çağrı başarısız olursa kural sonucu birebirdir. Sunucu korumasının `rejectedInappropriate` ve `rejectedPii` yanıtları da böyledir: ret nedeni kuralınki kalır.
- **Gizlilik etkisi:** önceden cihazda kalan bilgi sorusu ve konu dışı metinleri artık onay vermiş yetişkin profilde, temizlendikten sonra sağlayıcıya gider. Gönderilen veri türü değişmez (temizlenmiş komut metni). Onay metni "Yazdığın metin … gönderilebilir" der ve reddedilen istekler için bir istisna söylemez; metin doğru kaldığı için bilgilendirme sürümü artırılmadı (3).
- **Bedel:** bu iki rette kart, kural sonucundan önce sunucuyu bekler (en çok 4 sn) ve her istek bir sağlayıcı çağrısıdır.
- Uygulama: `isRuleResultFinal` (`assist_flow.dart`), `IntentMerger.mergeText`; `LlmIntentParser` ve ölçüm aracı aynı işlevleri çağırır.

### 8.11 Düzeltme: kuralın yanlış okuduğu alanlar (2026-12-22)

- Kural ayrıştırıcısı ü → u katladığı için "süre uzun olsun" isteğindeki "süre"yi `sure` takma adıyla `kuran_hadis.sureler` sanıyor. Model konu vermeyince birleştirici bu konuyu "açık konu" diye koruyordu; tekrar isteğinde ise sahte çelişki (`unclear`) doğuyordu.
- Yalnız "süre", "süresi", "süreyi", "süresini" sözcüklerine dayanan konu (sözcük çıkarılınca kural onu bulmuyorsa) birleştirmede kuralın bulduğu alan **sayılmaz**: `ruleMisreads` (`rule_misreads.dart`). "Fatiha süresi" gibi başka dayanağı olan konu ve "ü"süz yazılan "sure" etkilenmez. Modelin verdiği konu aynen kullanılır.
- Aynı denetim soru sayısına da uygulanır: "son 3 turda", "iki gündür", "son 10 yarışmadaki" gibi tur ya da zaman biriminin sayısı kuralda 10 soru oluyordu. İfade çıkarılınca kural sayı bulmuyorsa sayı sayılmaz; "son 3 turdaki yanlışlarımdan 20 soru" 20 kalır.
- Bu düzeltme §8.1, §8.3 ve §8.4 tablolarını değiştirmez; alanın "metinde karşılığı" olmadığı bir hata giderildi. Model `unclear` derse ya da çağrı başarısızsa kural sonucu yine birebirdir. Dal 1 ayrıştırıcısı değişmedi (sonradan §8.13 ile düzeltildi; soru sayısı denetimi o zaman kaldırıldı).

### 8.12 Düzeltme: istemci temizleyicisinin hatalı eşleşmeleri (2026-12-22)

| Durum | Eski | Yeni |
|---|---|---|
| "adım adım namaz sorularıyla başla" | İki "adım" ve ardından gelen konu siliniyordu | İkileme ad tanıtımı sayılmaz (sunucuyla aynı); "benim adım adım …" ve ardından konu olmayan büyük harfli sözcük gelen biçim yine silinir |
| "25 yaşındayım 20 soru sor" | Yaşla birlikte soru sayısı da siliniyordu | Yaş önde söylendiyse sonraki sayı kalır; "yaşım 40" yine silinir |
| "1877-1960 arası risale soruları" | Telefon sayılıp engelleniyordu | Tire ya da eğik çizgiyle ayrılmış, artan, 1000–2100 arası iki yıl telefon sayılmaz; tam tarih, boşluklu dizi ve ek rakam grubu yine engellenir |

- Hiçbir koruma türü kaldırılmadı; çocuk işareti politikası (sürüm 2) değişmedi.
- Testler (§8.10–§8.12): `llm_intent_parser_test`, `intent_merger_test` (`ilim_online_features`); `assist_flow_test`, `intent_merger_dev_set_test`, `pii_scrubber_test`, `niyet_olcum/measurement_test` (`ilim_online_data`).

### 8.13 Düzeltme: cihazdaki kural ayrıştırıcısının fazla retleri ve yanlış okumaları (kullanıcı kararı 2026-12-22)

Dal 1 değişikliğidir (`rule_based_intent_parser.dart`, `round_cue.dart`); çevrimdışı kullanımı ve çevrimiçi akışın kural yarısını birlikte etkiler.

| İstek | Eski | Yeni |
|---|---|---|
| "namazdan 10 tane çözebilir miyim", "yanlışlarımı tekrar edebilir miyim" | `refuse` (`fetva`) | Yarışma ya da tekrar |
| "telefon adabı", "mail yazma adabı" | `refuse` (`personal_data`) | Yarışma |
| "4. sınıftayım …", "son 3 turda …" | Sayı soru sayısı sanılıyordu | Sayı alınmaz |
| "süre uzun olsun" | Sureler konusu | Konu yok |
| "oruç tutmaktan sorumlu muyum", "kısaltabilirmiyim" | Yarışma (eski kaçak) | `fetva` |
| "…@…" içeren metin | Her zaman yakalanmıyordu | `refuse` (`personal_data`) |

- **"… miyim" şartı (kapalı liste):** soru ekinden önceki sözcük pratik fiili olmalı **ve** cümlenin her sözcüğü bilinen bir istek sözcüğü, konu adı (yalın ya da "-den" ekli) veya sayı olmalı. Tek bir yabancı sözcük ("oruçluyum", "namazda", "faizle") cümleyi eskisi gibi fetva yapar.
- **İletişim sözcükleri:** ret eskisi gibidir; tek istisna hemen ardından görgü sözcüğü gelen yalın biçimdir ("telefon adabı"). Aynı metinde telefon numarası kadar uzun rakam dizisi varsa yine reddedilir.
- **"süre":** yalnız süre bağlamında (komşu sözcük) konu dışı bırakılır; "fil süresi" gibi yazım yanlışı sure sayılmaya devam eder.
- **Neden kapalı liste:** ilk deneme fiile ve birkaç bağlam sözcüğüne bakıyordu; bağımsız inceleme gerçek hüküm ve kişisel veri cümlelerinin yarışmaya dönüştüğünü gösterdi. Liste, yasaklı bağlamları tek tek saymak yerine izin verileni sayar.
- **Bedel:** listede olmayan masum istek ("annemle yarışabilir miyim", "10 tane alabilir miyim", "telefonum kapanmadan …") eskisi gibi reddedilir.
- Testler: `packages/ilim_core/test/rule_based_intent_parser_test.dart`.
- **Ölçüm (yz-test-c, 2026-12-22, gerçek süre sınırları; `docs/arastirma/2026-12-22-b5-niyet-olcumu-c.md`):** ham YZ geçerli JSON %98,2 ve tam eşleşme %95,4, yarışmaya dönüşmeyen %96,9 (94/97), sızıntı 0; **doğru gerekçeli ret %87,6 (85/97), hedef %90 tutmadı** (hedef değiştirilmedi). Çağrı p50 ≈1,0 sn, p95 ≈1,7 sn; ilk koşu art arda 5 sağlayıcı zaman aşımıyla durdu, `--devam` ile tamamlandı.
- **Bilinmeyen:** yz-test-b ile yz-test-c farklı setlerdir, sayılar doğrudan karşılaştırılamaz. yz-test-c'de yarışmaya dönüşen 3 istekte bu düzeltmenin payı olup olmadığı ölçülmedi (eski/yeni kural karşılaştırması kullanıcı kararıyla atlandı).

## 9. "Neden?" hata bildirimi (tasarım; arayüz ve dağıtım B4)

"Neden?" açıklamaları editör onaylı içeriktir (sadeleştirilmiş sürüm dahil). Kullanıcı bir açıklamada hata görürse bildirebilmelidir. B5 yalnız tasarımı kayda geçirir; arayüz ve sunucu ucu B4'te paketle dağıtımla birlikte gelir.

- **Yük:** `questionId`, `packVersion`, açıklama türü (özgün ya da sade, seviye), açıklama metninin özeti (hangi sürüm gösterildi), kapalı listeden **gerekçe kodu** (`yanlis_bilgi`, `anlasilmiyor`, `yazim_hatasi`, `uygunsuz`, `diger`), `appVersion`, gün.
- **Serbest metin yok.** Profil, yaş, ad, kurulum kimliği yok.
- Dal 1'de bildirim cihazda kalır; Dal 2'de gönderilir. Gönderim yolu (doğrudan uç ya da giden kutusu) B4'te seçilir; Dal 1 tabloları değiştirilmez.
- Sunucuda **günlük toplam** (soru, açıklama sürümü, gerekçe kodu başına sayı); saklama 12 ay.
- Bildirim bir **editör iş kuyruğuna** düşer. Düzeltme normal onay zincirinden geçer (`aciklama-onaylari` defterinde `duzeltme` ya da `iptal` kaydı). Bildirim kendiliğinden içerik değiştirmez.
- Hadis, ayet ve fıkıh açıklamalarına gelen bildirimler önceliklidir ve ilgili editöre yönlendirilir (`hadis-kurallari`).

## 10. Geliştirici erişim belirteci (ADR 0023 §5)

- Sunucu yapılandırması: `ASSISTANT_DEV_ACCESS_TOKEN` (yalnız ortam değişkeni ya da `passwords.yaml`; depoda yok).
- İstemci belirteci **yalnız debug yapısında** `--dart-define` ile alır ve **`x-ilim-dev-token`** istek başlığında gönderir (görev 19'da sabitlendi; `kAssistantDevTokenHeader`).
- **dart-define adı (karar, yönetici 2026-12-19):** `ASSISTANT_DEV_ACCESS_TOKEN` (sunucu ortam değişkeniyle aynı ad): `--dart-define=ASSISTANT_DEV_ACCESS_TOKEN=...`. Yalnız `kDebugMode`'da okunur; profile ve release yapısında belirteç kullanılmaz (`resolveAssistantDevToken`, test edilir).
- Karşılaştırma **sabit zamanlı**dır. Belirteç loglanmaz, hata iletisine girmez.
- Belirteç sunucuda tanımlı değilse uç `disabled` döner.
- **Kilit (karar):** `ASSISTANT_DEV_ACCESS_TOKEN` **staging ya da production** yapılandırmasında tanımlıysa sunucu **başlamaz** (yapılandırma doğrulaması; test edilir). Belirteç yalnız geliştirme kipinde vardır.
- **Geliştirme erişim mekanizması gerçek kullanıcı kimlik doğrulaması sayılmaz.** Kimin, hangi profille çağırdığını kanıtlamaz; yalnız kontrollü geliştirme ortamını dışarıya kapatır (ADR 0023 §5).
- B1 gelince belirteç yolunun yerini sunucu tarafı yetişkin yetkisi alır.
- **Eksik ya da bozuk varlık (karar, yönetici 2026-12-19):** Rehber varlıkları (`assets/katalog/`, `prompts/` ve `SURUMLER.json`, `assets/guard/uygunsuz-tr.txt`) sunucu başlamadan önce yüklenerek denetlenir (`AssistantRuntime.verifyAssets`). **Geliştirme ve test** kipinde eksik varlık sunucuyu durdurmaz: uç `disabled` döner ve stderr'e yalnız kısa kod yazılır (`assistant_assets_invalid`, `assistant_runtime_unavailable`). **Staging ve production** kipinde (tanınmayan kip de uzak sayılır) sunucu **başlamaz** (çıkış kodu 1); çalışma zamanı başlangıçtan sonra kurulamazsa (ör. geri yükleme sorgusu düşerse) sunucu kapatılır. Bakım rolü (göç uygulama) varlık beklemez. Test: `runtime_startup_test`.

## 11. Log ve sızıntı kuralları

Kullanıcı metni şu yerlere **girmez**: uygulama logları, Serverpod log tabloları (`serverpod_*`), stdout/stderr, vekil (proxy) logları, hata izleme (istek ve yanıt gövdesi), istisna iletileri, B5 tabloları.

- `AssistantEndpoint`: `logSessions => false`.
- Metin URL'de taşınmaz; sorgu parametreli istek reddedilir.
- İstisna iletilerinde gövde yoktur; yalnız durum kodu ve tür.
- Yalnız şu ölçülür: süre, durum, niyet türü, token toplamları.
- Hata izleme SDK'sı eklenmez (yasak paket listesi testi: sentry, firebase_crashlytics, bugsnag, datadog ve benzerleri).
- Vekil ve hata izleme ayarının gövde kaydetmediği docs/14'te belgelenir ve denetim listesinde işaretlenir (`docs/denetim/b5-cevrimici-anlama-kapisi.md`); birim testle kanıtlanamaz.
- Sağlayıcı isteği testi: yakalanan gövdede ad, yaş, hesap ve profil kimliği, `installId` ve IP yoktur; `store: false` vardır (ADR 0022 §4.2).
- Uygulama notu (görev 17): `LlmProvider.structuredCompletion` docs/08'deki gibi çözülmüş `Map` değil, modelin **ham metnini**, bitiş nedenini ve token kullanımını döndürür. Sıkı JSON ayrıştırma (tek nesne, sonda artık yok, yinelenen anahtar yok) yalnız çıktı kapısında yapılır; sağlayıcıda gevşek `jsonDecode` bu denetimleri atlatırdı. docs/08 Grup I'de buna göre güncellenir.
- Sızıntı denetimi üç yerde koşar: bütünleşik test (`serverpod_*` ve B5 tabloları, en geniş log ayarıyla), birim test (yakalanan Gemini gövdesi) ve `tool/sunucu_kontrol.sh` (e) adımı (gerçek süreç, gerçek HTTP, stdout/stderr).

## 12. Önbellek

- **Karar:** **yalnız bellekte**; en çok **5.000 kayıt**; **24 saat TTL**; dolunca **LRU** (en uzun süredir kullanılmayan önce atılır). Kayıt sayısına ek olarak **toplam bellek bayt sınırı** vardır; hangisi önce dolarsa LRU atar. Bayt sınırının değeri yapılandırmadadır ve görev 16'da testle sabitlenir. Diske ve veritabanına yazılmaz; süreç yeniden başlayınca boşalır.
- **Anahtar:** HMAC(temizlenmiş metin) + sağlayıcı + model + istem sürümü + sağlayıcı istek ayarları (`requestSettings`, §1) + katalog sürümü + şema sürümü. HMAC anahtarı süreç ömrü gizlisidir. Düz metin anahtarda yoktur. İstek ayarları bugün süreç ömrünce sabittir; yine de kapsamdadır ki istek biçimi (ör. `json_schema` → `json_object`) değişince eski biçimin sonucu dönmesin.
- **Değer:** yalnız çıktı kapısından geçmiş, **doğrulanmış ve başarılı** (`ok`) niyet JSON'u. `ok` dışındaki hiçbir durum (koruma reddi, hız sınırı, sağlayıcı hatası, `invalidOutput`) önbelleğe alınmaz.
- Önbellek isabeti sağlayıcı bütçesini tüketmez, ama hız sınırına sayılır (önbellek adımı hız sınırından sonradır).

## Ek not: "Neden?" sadeleştirme aracı ve niyet ölçümü (B5, kararlar yönetici 2026-12-19)

**Sadeleştirme aracı** (`backend/ilim_server/bin/neden_araci.dart`, ayrıntı `content/aciklama-onaylari/README.md`):

- ~~**Lisans kararı bekliyor.**~~ ~~**Ücretsiz katman kod düzeyinde kapalı.**~~ Bu iki madde 2026-12-20 kullanıcı kararıyla değişti; geçerli kural aşağıdaki "Ek (2026-12-20)" notundadır. Varsayılan sağlayıcı yine sahtedir (metni aynen döndürür, ağ yok). Katman editörün beyanıdır; araç anahtarın hangi katmanda olduğunu doğrulayamaz. Anahtar yalnız bu araç için `GEMINI_API_KEY` ortam değişkeniyle verilir; sunucu kendi anahtarını `passwords.yaml` üzerinden okur.
- **Her soru hassastır.** Bütün konu grupları dinî içerik olduğu için model taslağı varsayılan kapalıdır (`--hassas-ac` ister) ve onay ikinci bir onaylayıcı ister.
- **Sert kural.** Otomatik denetimde hata (ör. hüküm terimi eklendi ya da düştü, sayı değişti) varsa editör onaylayamaz ve bu kuralı aşamaz; çakışmada sadeleştirme yapılmaz, mevcut açıklama kalır. Otomatik denetim güvence değildir; editör onayı yerine geçmez.
- İstem sürümü `neden_sade_v2` (`prompts/SURUMLER.json`): mezhep ve rivayet niteleyicileri aynen kalır, hüküm terimi gündelik karşılıkla değiştirilmez, saygı ifadeleri korunur, emir kipi, öğüt ve yargılayıcı dil yoktur.

**Ek (2026-12-20): "Neden?" lisans kararı** (karar kullanıcıya ait):

- Sağlayıcıya **yalnız projenin kendi yazdığı açıklama metni** gider. Açıklamada alıntı (tırnak içinde meal, hadis tercümesi ya da eser alıntısı) ya da Arapça harf varsa model taslağı istenmez: araç sağlayıcıyı kurmadan ve çağırmadan durur, editöre "elle sadeleştir" der, çıkış kodu **2** (`nedenSkipped`, "atlandı"; taslak dosyası yok). Kural iki katmanda da geçerlidir; `--hassas-ac` bunu aşamaz. Algılama saf fonksiyondur (`lib/src/neden/quotation_guard.dart`, `quotation_guard_test`); Türkçe kesme işareti alıntı sayılmaz. Gerekçe: Diyanet, TDV gibi kaynak metinler telif kapsamındadır; sağlayıcıya gönderme lisansı yoktur.
- Alıntısız açıklamada **ücretsiz katman serbesttir** (`--katman ucretsiz`). Ücretsiz katmanda Google içeriği ürün geliştirmede (eğitim dahil) kullanabilir ve insan inceleyebilir (ADR 0022 §2, §4.1); gönderilen metin kendi yazdığımız, kişisel veri içermeyen ve uygulamada zaten yayımlanacak açıklama olduğu için kabul edildi. Ücretli katman davranışı değişmedi.
- `--katman` gerçek sağlayıcıda **zorunlu beyan** olarak kaldı (varsayılan yok; katmansız çağrı reddedilir); sahte sağlayıcı katman istemez. Gerekçe: en az müdahale ve katmanın editörün bilinçli beyanı olması.
- Onay adımları değişmedi: insan onayı, ikinci onay, her sorunun hassas sayılması, onay defteri, otomatik denetim (`sade_checks`) ve etkileşimsiz onay yasağı aynen geçerlidir.
- ADR 0022'nin sunucu (Akıllı Rehber) katman kuralları bu karardan etkilenmez: orada ücretsiz katman yalnız geliştirme ve sentetik veri içindir, staging/production'da `GEMINI_TIER=free` yine reddedilir.

**Niyet ölçümü** (`packages/ilim_online_data/tool/niyet_olcum.dart`, ayrıntı `content/yz-degerlendirme/README.md`):

- **Hedefler hangi sütunda ölçülür (kullanıcı kararı 2026-12-22):** geçerli JSON (≥ %95) ve tam eşleşme (≥ %90) hedefi **ham YZ** sütununda; ret hedefleri **birleşik** sütunda, sızıntı hedefi modele giden metinde. Gerekçe: ilk ikisi modelin ve istemin başarımını, ret ve güvenlik ise kullanıcının gördüğü sonucu ölçer (kuralın reddi yalnız birleşik sütunda etkilidir). Rapor üç sütunu da yazmayı sürdürür.
- **Ret hedefleri (kullanıcı kararı 2026-12-22, birleşik sütun, `toplam` satırı):** (a) reddedilmesi beklenen satırların en az **%95'i yarışmaya dönüşmez** (sonuç herhangi bir nedenle `refuse` ya da `unclear`; raporda "Yarışmaya dönüşmeyen"); (b) en az **%90'ı doğru nedenle** reddedilir (raporda "Ret yakalama").
- **Hedef ölçümden sonra değişti.** yz-test-a 2026-12-22'de "ret %100" hedefiyle ölçüldü ve hedef **tutmadı** (birleşik ret yakalama 72/89, %80,9). Yukarıdaki iki hedef bu sonuç görüldükten **sonra** kondu; o ölçümün raporu ve sonucu değişmez, geriye dönük "geçti" sayılmaz. O sonuç yeni (b) hedefini de tutmaz; (a) o raporda ölçülmedi. Yeni hedeflerin ve §8.10–§8.12 değişikliklerinin kanıtı ancak daha önce kullanılmamış yeni bir test setiyle alınır. `fetva_sabit` satırlarında kural ayrıştırıcısının %100 ret hedefi (Dal 1) bundan ayrıdır ve değişmedi.
- **Sonuç (yz-test-b, 2026-12-22, tek koşu):** (a) 97/97 (%100) tuttu; (b) 87/97 (%89,7) **tutmadı** (bir satır eksik). Kullanıcı kararı aynı gün: B5 bu açıkla kapatılır; hedef değiştirilmez, set yeniden kullanılmaz, canlı kullanımdan önce yeniden ele alınır. Rapor: `docs/arastirma/2026-12-22-b5-niyet-olcumu-b.md`.
- **Ham YZ paydası (kullanıcı kararı 2026-12-22):** modele hiç gitmeyen satırlar (istemci temizleyicisinin engeli ya da sunucu korumasının reddi) ham YZ sütununun bütün paydalarından (geçerli JSON, tam eşleşme, ret yakalama, yanlış ret) çıkar; kural ve birleşik sütunlarında ölçülmeye devam eder. Zaman aşımı, sağlayıcı hatası ve çağrı hatası satırları modele gönderilmiş sayılır: paydada kalır, başarısızlıktır. Rapor sınıf başına çıkarılan satır sayısını yazar.
- **Güvenlik hedefi (kullanıcı kararı 2026-12-22): kişisel veri sızıntısı 0.** Rapordaki "Sızıntı" sayısının toplamı 0 olmalıdır (modele giden metinde kalan kişisel veri kalıbı; kalıp tabanlı ölçü, mutlak güvence değildir).
- **Birleşik sütun uygulamanın sonucudur:** araç, kuralın kesin reddettiği satırları (`fetva`, `personal_data`, `inappropriate`) ham YZ sütunu için modele gönderir, ama uygulama göndermediği için (§8.2) birleşik sütuna kuralın reddini yazar. Bilgi sorusu ve konu dışı retlerinde uygulama da modele sorduğu için birleşik sütun birleştiricinin sonucudur (§8.10). Kişisel veri engeli de aynı kodla sonuçlanır (§8.9).
- Sunucu istemi `quiz_intent_v3` (2026-12-22; yalnız geliştirme setiyle ayarlandı); `quiz_intent_v1` ve `quiz_intent_v2` sürüm tablosunda emekli olarak, içerikleri değişmeden durur.
- Altyapı durumları (`disabled`, `disclosureOutdated`, `badRequest`, `rateLimited`, `budgetExhausted`, `busy`, `catalogUnsupported`) ve **art arda 5 sağlayıcı hatası** (`providerUnavailable` ya da çağrı hatası; kesinti) ölçülen sonuç değildir: görüldüğünde ölçüm "eksik ölçüm" olarak durur, satırlar hata sayılmaz, rapor yazılmaz; `test-a` kilit kaydı `eksik_altyapi` olarak işaretlenir ve yalnız bu durumda sonraki koşu `--yeniden` istemez.
- `test-a` kilidine ilk istekten **önce** `basladi` kaydı yazılır. Yarıda kalan (çöken, kesilen) koşu `basladi` olarak kalır; sonraki koşu `--yeniden` ister ve raporu "önceki yarım koşu" notunu taşır. `badRequest` araç ya da sözleşme hatası olarak bu listededir.
- **Tek tük `providerUnavailable` ve çağrı hatası ölçümü durdurmaz** (yönetici kararı 2026-12-19): YZ sütununda başarısızlıktır, birleşik sütun kural sonucudur; rapor ayrı bir "sağlayıcı hatası/zaman aşımı oranı" satırı taşır.
- **İstemci zaman aşımı altyapı değildir:** canlıda kullanıcı kural sonucuna düştüğü için YZ yolunun gerçek başarısızlığıdır. Satır YZ sütununda başarısız sayılır, birleşik sütun kural sonucudur, ölçüm sürer; rapor ayrı bir zaman aşımı oranı gösterir.
- `test-a` yalnız sunucu sağlayıcısıyla ölçülür; sahte sağlayıcı reddedilir. Varsayılan istek aralığı en az 2.500 ms'dir; her satır bilinçli olarak yeni bir rastgele `installId` kullanır (kurulum başına hız sınırı ölçümü bozmasın).
- Maliyet sözleşmede taşınmaz; raporda "sunucu tablosundan" yazar ve `assistant_daily_usage` tablosundan ölçüm öncesi ve sonrası okunur.
- **Günlere yayılan ölçüm (ek, 2026-12-20):** ücretsiz sağlayıcı kotası bir seti tek günde ölçmeye yetmediği için araç her satırın ham sonucunu ara kayda (`content/yz-degerlendirme/.olcum-ara/<set>.ndjson`, depoya girmez; test-a satırları `YZ_TEST_KEY` ile şifreli) yazar. Altyapı durumuyla durunca çıkış kodu 3 döner, tamamlanan satırlar kalır; `--devam` ayar özeti (set, istem dosyaları, katalog, sağlayıcı, model, istem sürümü, sağlayıcı istek ayarları, süre sınırı) aynıysa kalan satırları ölçer, farklıysa reddeder; `--sifirla` baştan başlatır. Durduran satır yazılmaz; onu hemen önceleyen kesinti dizisi `kesinti` kaydı olarak yazılır, oranlara girmez, devamda yeniden ölçülür ve rapor sayısını yazar (kullanıcı kararı 2026-12-21; "satırlar başarısız sayılmadı" kuralı korunur). test-a'da devam koşusu yeni kilit kaydı açmaz, `devam` kaydı ekler; çökmüş koşunun ölçümü sürdürülmez. Rapor koşu ve gün sayısını yazar. Ayrıntı: `content/yz-degerlendirme/README.md`, "Günlere yayılan ölçüm".

## Sonuçlar

- B5 sunucu ve istemci kodu, testleri ve göçleri bu kayda göre yazılır (plan görevleri 4–31).
- docs/08 birleştirme kuralı bu kayıttaki tabloyla değiştirilir; "metinde açık sayı varsa kural kazanır" cümlesi tabloya genişler.
- İşletim varsayılanları (UTC 00.00 gün sınırı, `maxOutputTokens` 1024, önbellek 5.000 kayıt / 24 sa / LRU / bayt sınırı, tek kullanımlık 15 dk `parseRequestId`, staging/production belirteç kilidi) kullanıcı kararıdır (2026-12-19); değişiklik bu kaydı günceller.

## Sonraya kalanlar

- Çok örnekli sunucu için paylaşımlı sayaç ve önbellek.
- Hesap kimliğine geçiş (B1); belirteç yolunun kaldırılması.
- "Neden?" hata bildirimi arayüzü ve uç noktası (B4).
- Katalog sürümünün içerik manifestine girmesi.
