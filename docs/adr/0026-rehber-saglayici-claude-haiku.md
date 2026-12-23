# 0026 · Akıllı Rehber çevrimiçi anlama sağlayıcısı: Claude Haiku 5.5

- **Durum:** Kabul (geliştirme ve ölçüm; kullanıcı kararı 2026-12-22). **Canlı kullanım kilitli:** hukuk ve mağaza değerlendirmesi bitmeden staging ve production'da başlamaz (aşağıda "Yayın kilidi").
- **Tarih:** 2026-12-22
- **Aşama:** B5
- **Önceki kayıt:** Ölçüm yolu ve ana sağlayıcı olarak [0022](0022-rehber-llm-saglayicisi.md) (Gemini) ve [0025](0025-kendi-sunucumuzda-acik-model.md) (kendi sunucumuzda Qwen) kayıtlarının yerini alır; iki sağlayıcının kodu ve kilitleri durur. İlgili: [0020](0020-barindirma-kvkk-ve-veri-yasam-dongusu.md) (KVKK), [0023](0023-cevrimici-anlama-kapisi.md) (18+ kapısı ve bilgilendirme), [0024](0024-rehber-cevrimici-calisma-kurallari.md) (çalışma kuralları).

> **Bu kaydı kim yazdı, kararı kim verdi.** Bu belgeyi bir yapay zekâ aracı yazdı. Belgeyi yazan araç, seçilen sağlayıcının ürünüdür; okuyan bunu hesaba katmalıdır. Karar **kullanıcıya aittir** (2026-12-22). Bu kayıt hukuki görüş değildir.

## İşaretler

- **[REHBER]**: Claude API geliştirici rehberinden okundu (2026-12-22). Canlı çağrıyla denenmedi.
- **[YÖNETİCİ]**: Yönetici araştırması ve kullanıcı kararıyla geldi; belgeyi yazan araç resmî kaynağı kendisi okumadı. Yayın kilidi açılmadan önce resmî sayfadan yeniden okunur.
- **[ÖLÇÜLECEK]**: Değerlendirme setiyle ölçülecek.
- **[DANIŞMAN]**: Hukuki değerlendirme gerekir.

**Yönetici teyidi (2026-12-22):** [YÖNETİCİ] maddeleri için okunan resmî sayfalar aşağıdadır ("Kaynaklar"). Sayfalar bir okuma aracıyla özetlenip alıntılandı; kilit açılmadan önce yeniden okunur.

## Bağlam

Ücretsiz Gemini katmanı günde 20 istekle ölçümü bitiremedi, Google'ın koşulları da 18 yaş altının erişebileceği uygulamada kullanımı yasaklıyor (ADR 0022 §6). Kendi sunucumuzda Qwen için GPU kiralanmadı; Groq'taki ücretsiz Qwen günde yaklaşık 50 satır ölçüyor ve şema kipinde anahtarları bozuyor (ADR 0025 eki). B5'in kabul ölçümü bu yüzden bitmedi.

## Seçenekler

| Seçenek | Artı | Eksi |
|---|---|---|
| **Claude Haiku 5.5** (Anthropic Messages API) | Şema destekli çıktı [REHBER]; girdi 0,10, çıktı 0,50 USD/MTok [REHBER]; API verisi eğitimde kullanılmaz [YÖNETİCİ]; küçüklerin de kullandığı uygulamalar önlemlerle serbest [YÖNETİCİ] | Ücretli; metin yurt dışındaki bir yapay zekâ şirketine gider; küçükler kılavuzunun bizim durumumuza uygulanışı belirsiz |
| Gemini 4 Hydrogen (ADR 0022) | Kod hazır, ücretsiz katman var | 18 yaş altının erişebileceği uygulamada yasak; günde 20 istek |
| OpenAI GPT-6 Luna | Aynı fiyat düzeyi [YÖNETİCİ]; **yedek seçenek** | Bağdaştırıcı ve bilgilendirme sürümü yok |
| Qwen 3.8 27B, kendi sunucumuzda (ADR 0025) | Metin bir yapay zekâ şirketine gitmez | GPU kirası ve işletim; süre sınırı ölçülmedi |

## Karar

1. **Model:** `claude-haiku-5-5`. Koda sabit yazılıdır (`kAnthropicModelId`), ortamdan değiştirilmez.
2. **Arayüz:** `POST https://api.anthropic.com/v1/messages`, `anthropic-version: 2026-10-21`, `package:http`. Dart için resmî SDK yoktur. Bağdaştırıcı `AnthropicProvider` (`backend/ilim_server/lib/src/assistant/llm/anthropic_provider.dart`).
3. **Kimlik:** Anahtar yalnız sunucuda, `x-api-key` başlığında; Serverpod `getPassword('anthropicApiKey')` ile okunur.
4. **İstek:** sistem istemi `system`, ayraçlı kullanıcı metni `messages` içinde; `output_config.format` (`json_schema`), `output_config.effort: "low"`, `max_tokens: 1024` (düşünme dahil). Düşünme model varsayılanıyla açıktır; `ANTHROPIC_DISABLE_THINKING=true` kapatır. `temperature`, `top_p`, `top_k`, ön doldurma, `fallbacks`, `inference_geo` ve `metadata` gönderilmez. Sağlayıcı değişirken istem metni ve sürümü (`quiz_intent_v2`) değişmedi; güncel sürüm ADR 0024 "Niyet ölçümü" bölümündedir.
5. **Şema:** API sayı ve dizi sınırlarını desteklemez [REHBER]. `toAnthropicSchema` bu sınırları açıklamaya taşır, `null` içeren `enum` alanlarını `anyOf` ile yazar. `IntentOutputGate` ve `IntentValidator` değişmedi; bütün sınırlar orada denetlenir.
6. **İstem önbelleği:** Değişmeyen sistem istemi `cache_control: {"type": "ephemeral"}` ile işaretlidir (5 dakika). Rastgele ayraç yalnız kullanıcı bloğundadır.
7. **Bitiş nedeni ve hatalar:** yalnız `end_turn` ayrıştırılır. `max_tokens` ve öteki nedenler `invalidOutput` olur. `refusal` güvenlik reddidir (`invalidOutput`, yeniden denenmez). 500, 503 ve 529 bir kez yeniden denenir. 504 ve öteki 5xx geçici sayılır ama ADR 0024 §5 gereği aynı istekte denenmez. 429 kısa soğumadır; gövdedeki kod `enforced_spend_limit_reached` ise aylık harcama sınırıdır (`spendCap`, denenmez). 400, 401, 402, 403 ve 404 kalıcıdır.
8. **Maliyet:** sayaç katmanı `paid`; tavan 0 iken (varsayılan) çağrı yapılmaz. Dört sayı ayrı fiyatlanır: `input_tokens` 0,10, `cache_creation_input_tokens` 0,125, `cache_read_input_tokens` 0,01, `output_tokens` 0,50 USD/MTok. Düşünme `output_tokens` içindedir. Rezervasyon bütün girdiyi önbellek yazma fiyatıyla sayar. Fiyatlar 100.000 token'a kadar olan istemler içindir; istek gövdemiz bunun çok altındadır ve test bunu denetler.
9. **Ayar özeti:** `requestSettings` = `thinking=low;disableThinking=false;format=json_schema`. `thinking` çaba düzeyidir. İzin listesi değişmedi.
10. **Bilgilendirme (ADR 0023 §2):** sürüm **3**, görünen ad **"Anthropic Claude"**. Onay diyaloğu bir yapay zekâ şirketinin hizmeti için olan mevcut metni gösterir (saklama ve inceleme cümlesi dahil). Sürüm 1 ve 2 onayları eskir. Aynı sürümde sağlayıcı değişirse de ayar kapanır ve yeniden onay istenir.
11. **Kapsam değişmez:** özellik yalnız 18 yaş ve üstü profillerde, varsayılan kapalı ve açık onayladır (ADR 0023).

## Veri

- Giden: temizlenmiş komut metni, sistem istemi, konu kataloğu, şema. Ad, yaş, seviye, kurulum kimliği, IP ve hesap kimliği gitmez.
- API girdi ve çıktısı model eğitiminde kullanılmaz [YÖNETİCİ].
- Girdi ve çıktı 30 gün içinde silinir; kullanım politikası ihlali olarak işaretlenen içerik daha uzun saklanır [YÖNETİCİ].
- Sıfır veri saklama (ZDR) Anthropic satış ekibiyle ayrıca anlaşma ister [YÖNETİCİ]; bugün yoktur.
- Metin yurt dışına çıkar; KVKK m.9 aktarım yolu gerekir **[DANIŞMAN]**.

## Yayın kilidi

- `kAnthropicProductionCleared = false` (`assistant_config.dart`). Staging, production ve tanınmayan her kipte `ASSISTANT_PROVIDER=anthropic` ile sunucu başlamaz: `anthropic_production_blocked`. Gemini ve `selfhosted` kilitlerinden farklı olarak **staging de kapalıdır**. Test sabiti ve üç kipi denetler.
- Kilidi açmanın tek yolu, aşağıdaki açık konuları kapatan, bu kaydın durumunu güncelleyen ve sabiti değiştiren **ayrı bir değişikliktir**.

## Sonuçlar

- `ASSISTANT_PROVIDER` yeni değer alır: `anthropic`. Yeni ortam değişkeni `ANTHROPIC_DISABLE_THINKING`, yeni parola `anthropicApiKey` (docs/14 §9a).
- Ölçüm ücretlidir. Bir çağrının en kötü durum rezervasyonu bugünkü istemle yaklaşık 0,0018 USD'dir; 300 satırlık set yeniden denemesiz en çok yaklaşık 0,55 USD tutar.
- Geliştirme sunucusu: `tool/claude_gelistirme_sunucu.ps1` (günlük tavan 1 USD).
- Eski istemci (bilgilendirme sürüm 2) yeni sunucuyla ayarı açamaz; uygulama güncellemesi gerekir.
- Geri dönüş: sağlayıcı yapılandırmayla değişir; Gemini ve Qwen aynı bilgilendirme sürümünde kayıtlıdır.

## Açık konular

1. **Küçükler kılavuzu [DANIŞMAN]:** Anthropic, küçüklerin kullandığı uygulamalara önlemlerle izin verir [YÖNETİCİ]. Kılavuz, özelliğin yalnız yetişkin profillere açılmasının yeterli önlem olup olmadığını **söylemiyor**. Uygulama 4 yaştan yetişkine herkes içindir ve yaş beyana dayanır. Hukuk ve mağaza değerlendirmesi (ya da Anthropic'ten yazılı yanıt) olmadan kilit açılmaz.
2. **KVKK m.9 ve gizlilik metni [DANIŞMAN]:** aktarım yolu, veri işleme sözleşmesi, saklama süresinin metinde yazılması.
3. **Doğruluk [ÖLÇÜLECEK]:** B5 hedefleri `content/yz-degerlendirme/README.md` içindedir.
4. **Süre [ÖLÇÜLECEK]:** deneme başına 2,5 sn ve toplam 3,5 sn sınırı (ADR 0024 §5), `ASSISTANT_DEV_PROVIDER_TIMEOUT_MS` olmadan ölçülür. Yeni şemanın ilk isteğinde derleme gecikmesi olabilir [REHBER]. Sığmazsa düşünme kapatılarak yeniden ölçülür.
5. **Resmî kaynak teyidi:** [YÖNETİCİ] ve fiyat maddeleri kilit açılmadan önce Anthropic'in güncel sayfalarından okunur.

## Ek (B6, 2026-12-22): yapay zekâ avatarı görevi

Aynı `AnthropicProvider`, model ve anahtar avatar için de kullanılır ([ADR 0027](0027-yapay-zeka-avatari.md)); ikinci bağdaştırıcı yoktur.

- `forTask` görünümü yalnız `max_tokens` (1024) ve bağlantı zaman aşımını (1,5 sn) değiştirir; Akıllı Rehber'in istek gövdesi aynıdır.
- Yanıt okuma en çok 7 sn, sunucu toplamı 8,5 sn. Avatar hattında yeniden deneme yoktur.
- İstem `avatar_suggest_v1`; şemada serbest metin alanı yoktur.
- Harcama defteri (dolayısıyla günlük tavan) Akıllı Rehber'le ortaktır; avatarın ayrıca günlük çağrı ve token tavanı vardır.
- Giden: temizlenmiş tanıtım metni, sistem istemi, katalog kimlikleri, şema. Kişi türü, ten, saç, başlık, sakal, yüz, yaş, ad, kurulum kimliği ve IP gitmez.
- Avatarın kendi bilgilendirme sürümü vardır (`kAvatarDisclosureVersion = 1`, görünen ad "Anthropic Claude"); Rehber onayı avatar için geçmez.
- Gerçek trafik için `kAnthropicProductionCleared` ve `kAvatarRealTrafficCleared` birlikte açılmalıdır; ikisi de `false`'tur. Avatar için gerçek model ölçümü yapılmadı **[ÖLÇÜLECEK]**.

## Kaynaklar (2026-12-22)

- Fiyat ve önbellek: https://platform.claude.com/docs/en/about-claude/pricing
- Yapılandırılmış çıktı: https://platform.claude.com/docs/en/build-with-claude/structured-outputs
- Küçüklere hizmet verenler (16 Mart 2026): https://support.claude.com/en/articles/9307344-responsible-use-of-anthropic-s-models-guidelines-for-organizations-serving-minors
- Model eğitimi (18 Ağustos 2026): https://privacy.claude.com/en/articles/7996868-is-my-data-used-for-model-training
- Saklama süresi (1 Temmuz 2026): https://privacy.claude.com/en/articles/7996866-how-long-do-you-store-my-organization-s-data
- API ve veri saklama, ZDR: https://platform.claude.com/docs/en/manage-claude/api-and-data-retention
- OpenAI fiyatları (GPT-6 Luna): https://developers.openai.com/api/docs/pricing

Saklama notu: işaretlenen içerik 2 yıla kadar tutulabilir. Geri bildirim (beğen/beğenme, hata bildirimi) gönderilirse o içerik eğitimde kullanılabilir; sunucu geri bildirim göndermez.
