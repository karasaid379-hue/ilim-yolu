---
name: yz-guvenligi
description: İlim Yolu'nda yapay zekâ özelliklerinin güvenli tasarımı; Akıllı Rehber (doğal Türkçe komut → niyet JSON'u → doğrulama → "Yarışman Hazır!" onayı), IntentParser, kural tabanlı Türkçe ayrıştırıcı, Serverpod üzerinden değiştirilebilir sağlayıcı, kişisel veri temizliği, "Neden?" açıklamaları, parametrik avatar, arka ofiste soru taslağı, fetva reddi ve bildirme kuralları. Yapay zekâ, LLM, Rehber, bot, niyet, istem (prompt), açıklama üretimi veya avatar üretimi işlerinde kullan.
---

# Yapay zekâ güvenliği

Ayrıntı: `docs/08-yapay-zeka.md`, karar kaydı: `docs/adr/0007-akilli-rehber.md`. Temel ilke: **yapay zekâ isteği anlar, uygulama doğrular, sorular onaylı bankadan gelir.**

## Üç katman

1. **Seç (Akıllı Rehber, çalışma anında):** Yapay zekâ yalnızca yarışma niyeti döndürür; soru, cevap, açıklama veya serbest metin üretmez.
2. **Sadeleştir (önbellekli):** Onaylı açıklama metnini yaşa göre sadeleştirir; çıktı otomatik kontrol edilir (yeni olgu, sayı, isim eklenmemiş mi), editör onayından sonra pakete girer. Çalışma anında çocuğa doğrudan model çıktısı gösterilmez.
3. **Taslak (yalnızca arka ofis):** Editör aracı yeni soru taslağı önerebilir; `durum: taslak` olur, insan onayı olmadan pakete girmez.

## Akıllı Rehber

- Sohbet değil **komut çubuğu**: "Bana namazdan 20 soru sor" → niyet (şema v3, ADR 0015):

```json
{ "intent": "create_round", "topics": ["ilmihal.namaz"], "question_count": 20, "difficulty": null, "time_mode": null, "refusal_reason": null }
```

- `intent`: `create_round` | `review_mistakes` | `unclear` | `refuse`. `topics`: `null` (belirtilmedi) | `"mixed"` (açıkça bütün konular) | en az bir kimlik. `difficulty`: `easy` | `medium` | `hard` | `mixed`. `time_mode`: `classic` | `relaxed` | `untimed`. Altı anahtar her zaman yazılır; eksik anahtar hatadır, `null` "belirtilmedi" demektir. Uygulama `null` alanı kayıtlı ayarla doldurur ve kartta "kayıtlı ayarın" diye işaretler; ayrıştırıcı varsayılan uydurmaz, tahmin yürütmez (eşit uyumda `Unclear`).
- Şema katıdır (`content/schema/niyet.schema.json`): konular yalnızca konu ağacı kimlikleri, soru sayısı 10–50 arası 5'in katı. Sayıyı yuvarlayan ayrıştırıcıdır ve bunu kartta bildirir; doğrulayıcı sınır dışı sayıyı reddeder. Sunucu **ve** uygulama `IntentValidator` ile (tipli hata kodlarıyla) doğrular; geçersiz çıktı karta ulaşmaz.
- Sonuç her zaman **"Yarışman Hazır!"** kartında gösterilir; tur yalnızca [Başla] ile başlar. Kart, "anlaşılamadı" ve reddetme metinleri uygulamanın sabit metinleridir (ARB); model metni ekranda gösterilmez.
- Çevrimdışı/yedek: `RuleBasedIntentParser` (`ilim_core`) aynı şemayı üretir. Çevrimiçi sonuçla birleştirmede metinde açık sayı, zorluk veya mod sözcüğü varsa kural sonucu kazanır. Zaman aşımı, hata veya geçersiz çıktıda kural sonucu kullanılır.
- Reddetme: fetva ve "caiz mi, günah mı" gibi kişisel dini hüküm soruları (`fetva`) bir hocaya veya Diyanet İşleri Başkanlığı'nın resmî kanallarına yönlendirilir; bilgi soruları (`knowledge_question`) cevaplanmaz, o konuda yarışma önerilir; `off_topic`, `personal_data`, `inappropriate`.
- **Fetva kapsamı:** önceden belirlenmiş `fetva_sabit` örneklerinde ret %100 olmalıdır; bu oran yalnızca o örnekler için geçerlidir, ayrıştırıcının her dini soruyu tanıyacağı iddia edilmez. Bu yüzden Rehber'de sabit bir kapsam notu durur: "Akıllı Rehber yalnızca yarışma hazırlar; dini sorulara cevap vermez. Dini soruların için bir hocaya veya Diyanet İşleri Başkanlığı'nın resmî kanallarına danışabilirsin." Fetva örnekleri yalnızca kullanıcı sorusu biçiminde yazılır; cevap veya hüküm yazılmaz.
- Yanlış tekrarı (`review_mistakes`): sorular cihazdaki geçmişten seçilir; geçmiş sunucuya veya sağlayıcıya gitmez. A5'e kadar Rehber "yakında" bilgisi verir, kart oluşmaz.
- Değerlendirme setleri: `content/yz-degerlendirme/`. Ayrıştırıcı geliştirme setinde düzeltilir; kabul setlerine bakılmaz, her kabul seti bir kez ölçülür.

## Gizlilik ve istem güvenliği

- Sağlayıcıya yalnızca `PiiScrubber`'dan geçmiş komut metni (en çok 200 karakter) ve konu kataloğu gider. Ad, yaş, **seviye**, cevap geçmişi ve hesap kimliği gitmez.
- Kullanıcı metni istemde ayraçlar içinde veri olarak işaretlenir; sistem talimatı değiştirilemez. İstem şablonları sunucuda sürümlüdür.
- API anahtarı istemcide ve depoda olmaz; çağrılar Serverpod üzerinden, kurulum başına hız sınırıyla yapılır. Sağlayıcı `LlmProvider` arayüzünün arkasındadır ve yapılandırmayla değişir.
- Kullanıcı metni sunucuda loglanmaz ve saklanmaz.
- Ebeveyn izni aranmaz (2026-12-13 kararı); ilk kullanımda bilgilendirme yapılır ve "Çevrimiçi anlama" ayarlardan kapatılabilir.
- Yapay zekâ ile anlaşılan kartlarda "Yanlış anladı" bildirimi bulunur (metin değil, niyet JSON'u ve istem sürümü gönderilir).

## Avatar

Görüntü üretimi yok. Kullanıcının kendini anlattığı metinden model yalnızca hazır parçaların parametrelerini seçer (`{"tur":"karakter","bas":"hijab","renk":"turkuaz",...}`); avatar cihazda vektör olarak çizilir. Fotoğraf istenmez.

## Sesli komut

ADR 0016: Dal 1'e `INTERNET` ve `RECORD_AUDIO` izni eklenmez, `speech_to_text` veya başka konuşma tanıma paketi kurulmaz; yayında mikrofon gizlidir. A3'te yalnızca `VoicePolicy`, motordan bağımsız `SpeechRecognizer`, `FakeSpeechRecognizer` (test) ve `NoSpeechRecognizer` (üretim) yazılır. Gerçek çevrimdışı tr-TR tanıma Dal 2'de, sistem tanıyıcısına bağlı olmayan gömülü motorla (Sherpa-ONNX veya Vosk) gelir. Tanınan metin alana yazılır, kendiliğinden gönderilmez; sonrası yazılı komutla aynıdır. Uygulama sesi kaydetmez, saklamaz, göndermez; işletim sisteminin tanıyıcısı sesi cihaz dışına gönderebileceği için kullanılmaz. Her yaşta yalnızca cihaz üstü motor (yoksa mikrofon gizli); ayarla gevşetilemez.
