# 0015 · Akıllı Rehber niyet şeması v3

- **Durum:** Kabul
- **Tarih:** 2026-12-14
- **Aşama:** A3 (çevrimdışı), B5 (çevrimiçi)

## Bağlam

ADR 0007'deki niyet sözleşmesi (şema v2) A3 planlanırken dört sorun gösterdi:

- `topics: []` iki anlama geliyordu: "kullanıcı açıkça karışık istedi" ve "konu belirtmedi". Değerlendirme setinde ikisi de aynı biçimde yazılmıştı.
- `mode` adı belirsizdi: oyun modu mu, cevap süresi mi?
- Sayı kuralı üç yerde farklıydı: plan "ayrıştırıcı yuvarlar", şema "10–50 dışı geçersiz", doğrulayıcı açıklaması "yuvarlama".
- Eksik alan ile `null` alan ayrılmıyordu.

Dal 2'de `QuizIntent` veya `RoundConfig` kullanan kod henüz yok; bu yüzden geriye uyumluluk katmanı gerekmez.

## Seçenekler

| Seçenek | Artı | Eksi |
|---|---|---|
| v2'yi korumak, anlamları belgede açıklamak | Değişiklik yok | `[]` belirsizliği testte de belirsiz kalır; "kayıtlı ayarın" işareti doğru konamaz |
| `topics` için ayrı `mixed: bool` alanı | Açık | İki alan çelişebilir (`mixed: true` + dolu liste) |
| **`topics`: `null` / `"mixed"` / dolu dizi** | Üç durum tek alanda, çelişki imkânsız | Alan türü birden çok (dizi, metin, boş) |

## Karar

1. **Altı anahtar zorunludur:** `intent`, `topics`, `question_count`, `difficulty`, `time_mode`, `refusal_reason`. Eksik anahtar hatadır; `null` "belirtilmedi" demektir. Tanımsız anahtar hatadır.
2. **`intent`:** `create_round`, `review_mistakes`, `unclear`, `refuse`. `intent` `null` olamaz.
3. **`topics`:** `null` (belirtilmedi), `"mixed"` (açıkça bütün konular) ya da en az bir, en çok 12 kimlikten oluşan, yinelenmeyen dizi. Kimlik grup (`risale`), alt konu (`ilmihal.namaz`) veya kısa ad (`namaz`) olabilir; doğrulayıcı kısa adı tam kimliğe çevirir, bilinmeyen ya da birden çok konuya uyan kimliği reddeder.
4. **`question_count`:** `null` ya da 10–50 arası 5'in katı. Aralık dışı veya 5'in katı olmayan sayıyı **ayrıştırıcı** en yakın geçerli değere çeker ve bunu sonuçta bildirir (kartta "20 soruya çevrildi" türü not). **Doğrulayıcı** sınır dışı sayıyı reddeder; yuvarlamaz.
5. **`difficulty`:** `easy`, `medium`, `hard`, `mixed` veya `null`. **`time_mode`:** `classic` (10 sn), `relaxed` (20 sn), `untimed` veya `null` (v2'deki `mode`).
6. **`refusal_reason`:** yalnızca `refuse` iken dolu: `fetva`, `knowledge_question`, `off_topic`, `personal_data`, `inappropriate`.
7. **Tutarlılık:** `unclear` iken öteki beş alan `null`; `refuse` iken `question_count`, `difficulty`, `time_mode` `null` ve `topics` `"mixed"` olamaz (bilgi sorusunda önerilecek konu dizisi olabilir).
8. **Dart modeli:** `QuizIntent` yalnızca kurulabilir niyetleri taşır (`createRound`, `reviewMistakes`). `unclear` ve `refuse` JSON değerleri `Unclear` ve `Refused` sonuçlarına eşlenir; böylece geçersiz bir niyetle tur kurulamaz.
9. **Doğrulayıcı tipli hata kodları verir:** `missingField`, `unknownField`, `nullNotAllowed`, `invalidEnum`, `invalidType`, `outOfRange`, `unknownTopic`, `inconsistent`. Şema dosyası (`content/schema/niyet.schema.json`) ile `IntentValidator` aynı örneklerde aynı kararı verir (test).
10. **Belirtilmeyen alan:** `IntentResolver` kayıtlı ayarı kullanır ve kartta o satırı "kayıtlı ayarın" diye işaretler.
11. Saf Dart JSON Schema doğrulayıcısı (`json_schema_lite`) `tools/icerik_cli`'den `ilim_core`'a taşınır; içerik aracı, uygulama testleri ve Dal 2 sunucusu aynı kodu kullanır.

## Sonuçlar

- Değerlendirme seti (`content/yz-degerlendirme/ornek.jsonl`) v3'e göre yeniden etiketlendi: açıkça karışık istek `"mixed"`, belirtilmemiş konu `null`.
- B5'teki yapay zekâ ayrıştırıcısı ve sunucu doğrulaması v3'ü kullanır; istem şablonu v3 alan adlarıyla yazılır.
- ADR 0007'nin şema maddesi (Karar 1) bu kayıtla güncellenmiştir; 0007'nin geri kalanı geçerlidir.
- Geri dönüş: v3 alanları v2'ye birebir çevrilebilir (`"mixed"` ve `null` → `[]`, `time_mode` → `mode`, `create_round` → `start_quiz`), ama bilgi kaybıyla.
