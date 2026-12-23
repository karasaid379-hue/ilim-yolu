# 0025 · Akıllı Rehber canlı sağlayıcısı: kendi sunucumuzda açık model (Qwen 3.8 27B)

- **Durum:** Önerildi (kullanıcı kararı 2026-12-20; production kilidi açık değil, aşağıda §6)
- **Not (2026-12-22):** Ölçüm ve ana yol olarak yerini [ADR 0026](0026-rehber-saglayici-claude-haiku.md) aldı (Claude Haiku 5.5; kullanıcı kararı). Qwen kodu, `selfhosted` ayarları ve production kilidi durur.
- **Tarih:** 2026-12-20
- **Aşama:** B5
- **Önceki kayıt:** [0022](0022-rehber-llm-saglayicisi.md) §6 (Gemini yayın engeli: "farklı sağlayıcı kararı"). İlgili: [0007](0007-akilli-rehber.md) madde 6, [0020](0020-barindirma-kvkk-ve-veri-yasam-dongusu.md) (barındırma, KVKK), [0023](0023-cevrimici-anlama-kapisi.md) (18+ kapısı ve bilgilendirme), [0024](0024-rehber-cevrimici-calisma-kurallari.md) (çalışma kuralları).

> **Kararı kim verdi.** Sağlayıcı kararı **kullanıcıya aittir** (2026-12-20). Belge yazılırken internetten kaynak okunmadı: model kartı, lisans ve çalışma zamanı davranışıyla ilgili her bilgi **[DOĞRULANACAK]** işaretlidir. **Doğrulama notları (2026-12-20):** lisans, vLLM tarifi ve RunPod vekili maddeleri yönetici araştırmasıyla güncellendi (okuma tarihi 2026-12-20; kaynak adresleri maddelerde ve "Kaynaklar" tablosunda). Belge yazılırken bu kaynaklar ayrıca okunmadı; işaretler yönetici araştırmasına dayanır. Bu kayıt hukuki görüş değildir; KVKK ve mağaza maddeleri **[DANIŞMAN]** işaretlidir.

## İşaretler

- **[DOĞRULANACAK]**: Kullanıcının bildirdiği ya da genel bilgiye dayanan, bu kayıt yazılırken resmî kaynaktan okunmamış bilgi. Production kilidi açılmadan önce kaynaktan okunur ve işaret "[DOĞRULANDI tarih]" olur.
- **[İKİNCİL KAYNAK tarih]**: Resmî kaynağa atıf yapan ikincil kaynaklarla doğrulandı; resmî kaynaktan teyit ayrıca yapılır (madde içinde ne zaman yapılacağı yazar).
- **[ÖLÇÜLECEK]**: Kiralık GPU üzerinde ölçülecek değer.
- **[DANIŞMAN]**: Hukuki değerlendirme gerekir.

## Bağlam

ADR 0022 §6: Gemini API ek koşulları ve Google Cloud §20(d), 18 yaş altının erişmesi muhtemel uygulamalarda kullanımı yasaklıyor. İlim Yolu 4 yaştan yetişkine herkes içindir; 18+ kapısı (ADR 0023) uygulamanın hedef kitlesini değiştirmez. Bu yüzden canlı Gemini yayın engellidir. Engel ya Google'ın yazılı uygunluğuyla ya da **farklı sağlayıcı kararıyla** kalkar.

Kullanıcı 2026-12-20'de ikinci yolu seçti: model, kendi kiraladığımız sunucuda çalışan **açık ağırlıklı** bir modeldir. Metin bir yapay zekâ şirketine gitmez.

## Karar

1. **Canlı sağlayıcı:** Qwen 3.8 27B (`Qwen/Qwen3.8-27B`), Apache 2.0 lisanslı açık ağırlık, yayın 2026-08-14 **[İKİNCİL KAYNAK 2026-12-20]**: ikincil kaynakla doğrulandı; HF kartından teyit ölçüm günü (Hugging Face kartına atıf yapan haberler: <https://techjacksolutions.com/ai-brief/qwen3-8-27b-open-source-apache-2-multimodal-release/>, <https://www.morphllm.com/qwen-3-8>). Model kendi kiraladığımız GPU sunucusunda **vLLM** ya da **llama.cpp `llama-server`** ile sunulur.
2. **Arayüz:** İkisi de OpenAI uyumlu `POST /v1/chat/completions` ucu ve JSON şemasına bağlı çıktı (`response_format: {"type": "json_schema", ...}`) sunar **[DOĞRULANACAK]**. vLLM tarifinin Docker imajı OpenAI uyumlu sunucu imajıdır (`vllm/vllm-openai:qwen38`) **[DOĞRULANDI 2026-12-20]** (<https://recipes.vllm.ai/Qwen/Qwen3.8-27B>); `response_format` `json_schema` desteği ve llama.cpp tarafı doğrulanacak maddelerdir. Bağdaştırıcı `OpenAiCompatibleProvider` (`backend/ilim_server/lib/src/assistant/llm/openai_compatible_provider.dart`) `LlmProvider` arayüzünü uygular; `package:http`, SDK yok.
3. **İstek:** `model`, `messages` (sistem istemi + ayraçlı kullanıcı bloğu), `response_format` (`json_schema`, ad `quiz_intent`, şema `provider_schema.dart`, `strict: true`), `max_tokens: 1024` (`kMaxOutputTokens`), `temperature: 0`, düşünme kapalı: `chat_template_kwargs: {"enable_thinking": false}` (yapılandırmayla kapatılabilir). vLLM tarifine göre Qwen 3.8'de düşünme istek başına `chat_template_kwargs: {"enable_thinking": false}` ile ya da sunucu genelinde `--default-chat-template-kwargs` ile kapatılır **[DOĞRULANDI 2026-12-20]** (<https://recipes.vllm.ai/Qwen/Qwen3.8-27B>); bağdaştırıcı istek başına yolu kullanır. Gövdede ad, yaş, kurulum kimliği, IP ve profil yoktur; kullanıcı metni URL'de taşınmaz; yönlendirme izlenmez.
4. **Kimlik:** İsteğe bağlı `Authorization: Bearer <anahtar>` (vLLM `--api-key`). Anahtar Serverpod `getPassword` ile `selfhostedApiKey` anahtarından okunur; yoksa başlık gönderilmez. **RunPod vekiliyle dağıtımda anahtar zorunludur:** vekil adresi herkese açıktır (aşağıda "Dağıtım notları"), bu yüzden model sunucusu `--api-key` ile başlatılır ve sunucumuzda `selfhostedApiKey` tanımlanır. Kod bugün anahtarı zorunlu tutmaz (geliştirmede SSH tüneli için isteğe bağlı); dağıtım denetim listesinde elle denetlenir.
5. **Hata sınıflandırma:** 429 → `rateLimited` (kısa soğuma; günlük kota kavramı yok), 500 → `internalError`, 503 → `unavailable`, 504 → `gatewayTimeout`, 502 ve öteki 5xx → `serverError`, öteki 4xx (402 dahil) → `clientError`; zaman aşımı ve bağlantı hataları Gemini bağdaştırıcısıyla aynı türler. `finish_reason: length` → `MAX_TOKENS` (çıktı kapısı reddeder: `invalidOutput`); bozuk zarf → `malformedJson`. Kullanım: `usage.prompt_tokens`, `usage.completion_tokens`. Hata iletileri gövde ve metin taşımaz.
6. **Maliyet sayacı:** Token fiyatı 0 (`ModelPricing.selfHosted`; `ModelPricing.forProvider`). Sayaç katmanı `none`: USD tavanı uygulanmaz; sunucu geneli günlük istek/token sınırı da yoktur (yönetici kararı 2026-12-20, açık konu 9). Kurulum ve IP başına hız sınırları, eşzamanlılık, devre kesici ve süre sınırları (ADR 0024 §4, §5) aynen geçerlidir.
7. **Bilgilendirme (ADR 0023 §2):** Sağlayıcı eklendiği için bilgilendirme sürümü **2** oldu. Görünen ad: **"İlim Yolu sunucusu (Qwen)"**. Onay diyaloğu bu sağlayıcı için ayrı metin gösterir (ARB `onlineAssistDisclosureSelfHosted`): "Yazdığın metin, otomatik güvenlik kontrollerinden sonra İlim Yolu'nun kiraladığı bir sunucuda çalışan yapay zekâ modeline gönderilebilir; bir yapay zekâ şirketine gönderilmez. Kişisel veya hassas bilgilerini yazma." Gemini'nin saklama ve inceleme cümlesi bu sağlayıcıda gösterilmez. Sürüm 1 ile onay veren profilin ayarı kapanır ve yeniden onay istenir.
8. **Model ailesi bilgilendirmeye bağlı:** Görünen ad "Qwen" dediği için `SELFHOSTED_MODEL` Qwen ailesinden olmalıdır (`selfhosted_model_not_disclosed`). Başka model ailesi yeni bilgilendirme sürümü ister.
9. **Gemini:** Yalnız geliştirme ve karşılaştırma için kalır; kod silinmez. ADR 0022 §6 kilidi (`kGeminiProductionCleared = false`) değişmez.

## Gerekçe

- ADR 0022 §6 yayın engelinin kalkma yollarından biri "farklı sağlayıcı kararı"dır.
- Apache 2.0 lisansı kullanım yaşı koşulu koymaz **[DOĞRULANACAK]**. (Modelin Apache 2.0 lisanslı olduğu ikincil kaynakla doğrulandı, Karar 1; lisans metninin yaş koşulu içermediği HF kartıyla birlikte ölçüm günü teyit edilir.) Yaş koşulu üçüncü taraf hizmet sözleşmesinden geliyordu; kendi sunucumuzda böyle bir hizmet sözleşmesi yoktur.
- Metin bir yapay zekâ şirketine gitmez. Saklama ve eğitim kararları bizdedir.
- 18+ kapısı (ADR 0023) değişmez: çocuk ve genç profillerinde yapay zekâ kullanılmaması ürün kararıdır, yalnız Google koşulunun sonucu değildir (ADR 0023 §6).

## Ölçütler (ADR 0007 madde 6)

| Ölçüt | Qwen 3.8 27B, kendi sunucumuzda | Durum |
|---|---|---|
| Lisans ve yaş koşulu | Apache 2.0 (yayın 2026-08-14); yaş koşulu yok | Lisans: [İKİNCİL KAYNAK 2026-12-20], HF kartından teyit ölçüm günü; yaş koşulu: [DOĞRULANACAK] |
| Şema destekli çıktı | Çalışma zamanının kısıtlı çözümlemesi (vLLM guided decoding / llama.cpp JSON şeması → dilbilgisi). `anyOf`, tür dizisi, `enum` içinde `null`, `minimum`/`maximum` desteği çalışma zamanına göre değişebilir; çıktı kapısı her durumda ayrıca doğrular | [DOĞRULANACAK]; [ÖLÇÜLECEK] |
| Türkçe başarısı | Değerlendirme setiyle ölçülür (yz-test-a; hedef ≥ %95 geçerli JSON, ≥ %90 tam eşleşme; birleşik ret hedefleri ADR 0024 "Niyet ölçümü": ≥ %95 yarışmaya dönüşmez, ≥ %90 doğru neden) | [ÖLÇÜLECEK] |
| Saklama ve eğitim | Bizde. Sunucu metni loglamaz ve saklamaz (ADR 0024 §11); model sunucusunun istek logu kapatılır (docs/14 §9a denetim listesi). Eğitimde kullanılmaz | Kural; dağıtımda elle denetlenir |
| Veri konumu | Barındırma yerine bağlı. Yurt dışında barındırılırsa KVKK m.9 aktarım değerlendirmesi gerekir; Türkiye'de veri merkezi seçeneği araştırılır | [DANIŞMAN] |
| Maliyet | GPU kirası (sabit); token başına ücret yok. Sayaçta token fiyatı 0 | [ÖLÇÜLECEK] (aylık kira) |
| Gecikme | Sunucu toplam bütçesi 3,5 sn, deneme başına 2,5 sn (ADR 0024 §5). Düşünme kapalıyken bu sınırın tutup tutmadığı kiralık GPU'da ölçülür | [ÖLÇÜLECEK] |
| İçerik güvenliği | Sunucu korumaları (kişisel bilgi, uygunsuz sözcük, uzunluk), istem ayraçları, yalnız niyet döndüren şema ve çıktı kapısı. Model metni ekranda gösterilmez | Kodda |

## Kaynaklar

| Kaynak | Adres | Durum |
|---|---|---|
| Qwen3.8-27B Hugging Face model kartı (Apache 2.0, yayın 2026-08-14) | <https://huggingface.co/Qwen/Qwen3.8-27B> | Kartın kendisi henüz okunmadı; HF kartından teyit ölçüm günü |
| Karta atıf yapan haberler (lisans Apache 2.0, yayın 2026-08-14) | <https://techjacksolutions.com/ai-brief/qwen3-8-27b-open-source-apache-2-multimodal-release/>, <https://www.morphllm.com/qwen-3-8> | [İKİNCİL KAYNAK 2026-12-20]: ikincil kaynakla doğrulandı (yönetici araştırması, okuma 2026-12-20) |
| vLLM tarifi: Qwen3.8-27B ve FP8 çeşidi (sürümler, Docker imajı, FP8 denetim noktası, `--reasoning-parser qwen3`, düşünmeyi kapatma, bellek) | <https://recipes.vllm.ai/Qwen/Qwen3.8-27B>, <https://recipes.vllm.ai/Qwen/Qwen3.8-27B?variant=fp8> | [DOĞRULANDI 2026-12-20] (yönetici araştırması) |
| vLLM yapılandırılmış çıktı (`response_format` `json_schema`, `strict`) ve şema anahtarları | vLLM belgeleri | [DOĞRULANACAK] |
| RunPod bağlantı noktası açma ve HTTP vekili | <https://docs.runpod.io/pods/configuration/expose-ports> | [DOĞRULANDI 2026-12-20] (yönetici araştırması) |
| llama.cpp `llama-server` OpenAI uyumlu uç, `response_format` JSON şeması | llama.cpp deposu `tools/server` belgesi | [DOĞRULANACAK] |

## Dağıtım notları (doğrulama 2026-12-20)

Yönetici araştırması, okuma tarihi 2026-12-20. Bunlar dağıtım bilgisidir; kod değişmedi.

**vLLM tarifi** **[DOĞRULANDI 2026-12-20]** (<https://recipes.vllm.ai/Qwen/Qwen3.8-27B>, <https://recipes.vllm.ai/Qwen/Qwen3.8-27B?variant=fp8>):

- Gereken sürümler: vLLM **>= 0.17.0**, transformers **>= 5.8.0**.
- Docker imajı: `vllm/vllm-openai:qwen38` (OpenAI uyumlu sunucu).
- FP8 denetim noktası: `Qwen/Qwen3.8-27B-FP8`. FP8 ağırlıkları yaklaşık **28,5 GiB** (TP2'de GPU başına 14,28 GiB); tek GPU'da **48 GB sınıfı** kart gerekir.
- Düşünme ayrıştırıcısı: `--reasoning-parser qwen3`.
- Düşünmeyi kapatma: istek başına `chat_template_kwargs: {"enable_thinking": false}` ya da sunucu genelinde `--default-chat-template-kwargs`. Bağdaştırıcı istek başına yolu kullanır (`SELFHOSTED_DISABLE_THINKING=true`, varsayılan).
- FP8 denetim noktası sunulursa istekteki `model` değeri sunulan modelin adıyla eşleşmelidir: `SELFHOSTED_MODEL=Qwen/Qwen3.8-27B-FP8` verilir (Qwen ailesi denetiminden geçer) ya da model sunucusu `--served-model-name Qwen/Qwen3.8-27B` ile başlatılır.

**RunPod HTTP vekili** **[DOĞRULANDI 2026-12-20]** (<https://docs.runpod.io/pods/configuration/expose-ports>):

- Vekil adresi: `https://[POD_ID]-[PORT].proxy.runpod.net` (`SELFHOSTED_BASE_URL` için kök adres, `/v1` olmadan).
- Yalnız HTTPS; staging ve production'daki `https` şartıyla (`selfhosted_base_url_insecure`) uyumludur.
- Cloudflare zaman aşımı **100 sn**. Bizim deneme başına 2,5 sn ve toplam 3,5 sn sınırımız (ADR 0024 §5) bunun çok altındadır; sınırı bu zaman aşımı belirlemez.
- Vekil adresi **herkese açıktır**. Bu yüzden model sunucusunda kimlik doğrulama şarttır: vLLM `--api-key` ile başlatılır ve sunucumuzda `selfhostedApiKey` parolası tanımlanır (Karar 4).

## Production kilidi

- `kSelfHostedProductionCleared = false` (`assistant_config.dart`). Production'da (ve tanınmayan her uzak kipte) `ASSISTANT_PROVIDER=selfhosted` ile sunucu **başlamaz**: `selfhosted_production_blocked`. Kilit, adres denetiminden önce uygulanır ve testle korunur (`assistant_config_test`).
- Staging'e izin verilir; staging ve production'da model adresi yalnız `https` olabilir (`selfhosted_base_url_insecure`). Geliştirme ve testte `http` yalnız `localhost` ve `127.0.0.1` için kabul edilir.
- Kilidi açmanın tek yolu, bu kaydın durumunu "Kabul" yapan ve sabiti değiştiren **ayrı bir değişikliktir**. Ön koşullar aşağıdaki açık konulardır.

## Sonuçlar

- `ASSISTANT_PROVIDER` yeni değer alır: `selfhosted`. Yeni ortam değişkenleri: `SELFHOSTED_BASE_URL` (zorunlu), `SELFHOSTED_MODEL` (varsayılan `Qwen/Qwen3.8-27B`), `SELFHOSTED_DISABLE_THINKING` (varsayılan `true`). İsteğe bağlı parola: `selfhostedApiKey`. Ayrıntı: docs/14 §9a.
- Model kimliği yanıtta (`modelId`), "Yanlış anladı" günlük toplamında, kullanım sayacında ve ölçüm aracının dondurma kaydında görünür.
- İstek biçimi ayarları (`SELFHOSTED_THINKING_STYLE`, `SELFHOSTED_DISABLE_THINKING`, `SELFHOSTED_STRICT_SCHEMA`, `SELFHOSTED_RESPONSE_FORMAT`) `ok` yanıtında `requestSettings` olarak taşınır (ör. `thinking=reasoning_effort;disableThinking=true;strict=false;format=json_object`; anahtar ve adres girmez; ADR 0024 §1, sözleşme 0.2.0). Ölçüm aracı bunu ayar özetine katar (`istek_ayarlari`): ölçümün ortasında biri değişirse ölçüm durur. Değer niyet önbelleği kapsamındadır (ADR 0024 §12).
- Bilgilendirme sürümü 2: sunucu `kAssistantDisclosureVersion = 2`, istemci `kClientDisclosureVersion = 2`; istemci izin listesi "Google Gemini" ve "İlim Yolu sunucusu (Qwen)". Eski istemci (sürüm 1) yeni sunucuyla açma yapamaz; uygulama güncellemesi gerekir.
- Geliştirici yardımcısı: `tool/qwen_gelistirme_sunucu.ps1` (kiralık GPU adresi parametre; anahtar ekranda görünmeden sorulur, dosyaya yazılmaz).
- Geri dönüş yolu: sağlayıcı yapılandırmayla değişir (`ASSISTANT_PROVIDER`); uygulama sürümü gerekmez (görünen ad bilgilendirmede kayıtlı olduğu sürece).

## Ek: Groq ölçüm yolu (yalnız sentetik değerlendirme verisi, 2026-12-21)

- B5 niyet ölçümü (`niyet_olcum`) Groq'taki ücretsiz `qwen/qwen3.8-27b` ile de yapılabilir. Bu yol **yalnız sentetik değerlendirme verisi** içindir (`content/yz-degerlendirme` setleri); gerçek kullanıcı metni asla gitmez. **Canlı sağlayıcı kararı değildir**; bu kaydın kararı (kendi sunucumuzda açık model) değişmez.
- Groq, "Inference APIs" için girdi ve çıktıyı (ZDR anahtarı kapalıyken) 30 güne kadar saklayabilir; kullanıcı 2026-12-21'de "Inference APIs ZDR" anahtarını açtı (beyan), gönderilen metin yine yalnız sentetiktir.
- Ücretsiz sınırlar: dakikada 10 istek, günde 100 istek, dakikada 8K ve günde 200K token. Bu sınırlarla katman günde ~50 satır ölçer; ölçüm aracı bu yüzden günlere yayılan ölçümü destekler (`--devam`, `content/yz-degerlendirme/README.md`).
- Sunucu `tool/groq_gelistirme_sunucu.ps1` ile başlatılır: `ASSISTANT_PROVIDER=selfhosted`, Groq'un OpenAI uyumlu ucu, `SELFHOSTED_THINKING_STYLE=reasoning_effort` (Groq düşünmeyi `reasoning_effort` ile kapatır).

## Açık konular

1. **Barındırma yeri:** kiralık GPU sağlayıcısı ve bölgesi kesin değil. Barındırma şirketi veri işleyen olarak sözleşmeye bağlanır **[DANIŞMAN]**.
2. **Türkiye veri merkezi seçeneği:** GPU kiralanabilen Türkiye içi seçenekler araştırılır; yurt dışı ise KVKK m.9 aktarım yolu belirlenir **[DANIŞMAN]**.
3. **Süre sınırı:** 3,5 sn toplam bütçe kiralık GPU'da ölçülür **[ÖLÇÜLECEK]**. Uyumsuzsa ADR 0024 §5 kullanıcı kararıyla güncellenir.
4. **Düşünme kapatma doğrulaması:** `chat_template_kwargs.enable_thinking: false` Qwen 3.8'de düşünmeyi kapatır **[DOĞRULANDI 2026-12-20]** (vLLM tarifi, "Dağıtım notları"). Açık kalan: kısıtlı çözümlemenin `--reasoning-parser qwen3` ile birlikte düşünme kapalıyken nasıl davrandığı **[ÖLÇÜLECEK]**. Gerekirse `SELFHOSTED_DISABLE_THINKING=false` ile kapatılır.
5. **Şema desteği:** çalışma zamanının `provider_schema.dart` anahtarlarını (özellikle `anyOf`, `enum` içinde `null`) kısıtlı çözümlemede desteklediği doğrulanır **[DOĞRULANACAK]**.
6. **Hukuk ve mağaza değerlendirmesi:** bilgilendirme metni, gizlilik metni ve mağaza beyanları (Apple 5.1.2(i), Google Play) bu sağlayıcıya göre yeniden değerlendirilir **[DANIŞMAN]**. Barındırma şirketinin altyapı erişiminin bilgilendirmede ayrıca anılıp anılmayacağı bu değerlendirmeye bağlıdır.
7. **Model sunucusunun logları:** vLLM/llama-server istek ve istem logunun kapalı olduğu dağıtımda elle denetlenir (docs/14 §9a).
8. **Onayın sağlayıcıya bağlanması:** bilgilendirme sürümü tek sayıdır; sürüm 2 hem Gemini'yi hem kendi sunucumuzu kapsar. Aynı sürüm içinde sunucu sağlayıcısı değiştirilirse (ör. staging'de Qwen'den Gemini'ye) cihazdaki onay yenilenmez. Production'da Gemini kilitli olduğu için bugün risk yoktur; kalıcı çözüm (onayın sağlayıcı adıyla saklanması ya da sağlayıcı başına sürüm) kullanıcı kararı bekler. **Karar verildi (yönetici kararı 2026-12-20):** onay, onaylanan sağlayıcının görünen adıyla profil başına saklanır; sunucunun `policy()` yanıtındaki ad eşleşmezse (adı saklanmamış eski kayıt dahil) ayar kapanır ve yeniden onay istenir (ADR 0023 §2 eki).
9. **Günlük sınır (yönetici kararı 2026-12-20):** şimdilik sunucu geneli günlük istek ya da token sınırı **yoktur**: GPU kirası sabittir, token başına ücret yoktur. Kurulum ve IP hız sınırları (kurulum 6/dk ve 60/gün, IP 30/dk ve 600/gün; ADR 0024 §4), eşzamanlılık sınırı ve devre kesici yeterli sayılır. Barındırma kesinleşince (açık konu 1) yeniden değerlendirilir.
