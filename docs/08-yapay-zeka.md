# Yapay zekâ ve Akıllı Rehber

> **Takvim:** Çevrimiçi kısım (B0, B5; isteğe bağlı B6) erken YZ hattıyla A3'ten sonra, A4–A7 ile paralel yapılabilir (ADR 0008). Hoca sunumu için akış: `docs/13-yapay-zeka-sunumu.md`.

Kural özeti: `.claude/skills/yz-guvenligi/SKILL.md`. Kanıtlar: `docs/arastirma/` (yapay zekâ bölümü). Karar kaydı: `docs/adr/0007-akilli-rehber.md`.

## Neden temkinli?

Araştırmada, açık dil modellerinin hadis metinlerini kaynaksız hatırlama denemelerinde metni aslına sadık veremediği; fıkhın en riskli alan olduğu görüldü. Türkçe akademik çalışmalar da sohbet botlarının ikna edici ama uydurma hadis ve uydurma fıkıh kaynağı üretebildiğini gösteriyor. Bu nedenle yapay zekâ bu uygulamada **dini bilgi üretmez**; doğrulanmış içeriği seçer ve taşır.

**Temel ilke:** Yapay zekâ kullanıcının isteğini anlar, uygulama komutu doğrular, onaylı soru bankası içeriği sağlar.

## Üç katmanlı mimari

| Katman | Nerede | Ne yapar | Ne yapmaz |
|---|---|---|---|
| Seç (Akıllı Rehber) | Çalışma anı (her yaş) | İsteği yarışma niyetine çevirir; sorular onaylı bankadan seçilir | Soru, cevap, açıklama veya serbest metin üretmez |
| Sadeleştir | Arka ofis + önbellek | Onaylı açıklamayı seviyeye göre sadeleştirir; otomatik kontrol + editör onayı | Yeni olgu, sayı, isim, hadis eklemez |
| Taslak | Yalnızca arka ofis | Editöre yeni soru taslağı önerir (`durum: taslak`) | Onaysız pakete giremez |

## Akıllı Rehber

Kullanıcı ana ekrandaki komut çubuğuna doğal Türkçe yazar: "Bana namazdan 20 soru sor", "Risale-i Nur'dan kolay sorular hazırla", "Kur'an ve hadis karışık bir yarışma başlat", "Zor seviyede 30 soruluk yarışma oluştur", "Geçmişte yanlış yaptığım konulardan tekrar sorular hazırla". Kullanıcı akışı: `docs/02-oyun-akisi.md` §7.

### Niyet çıktısı (şema v3)

```json
{
  "intent": "create_round",
  "topics": ["ilmihal.namaz", "ilmihal.oruc"],
  "question_count": 20,
  "difficulty": "medium",
  "time_mode": "classic",
  "refusal_reason": null
}
```

| Alan | Değerler | Not |
|---|---|---|
| `intent` | `create_round`, `review_mistakes`, `unclear`, `refuse` | `null` olamaz. Dart modelinde `QuizIntent` yalnızca ilk ikisini taşır; `unclear` → `Unclear`, `refuse` → `Refused` sonucu |
| `topics` | `null`, `"mixed"` veya en az bir kimlikten oluşan dizi (en çok 12, yinelenmez) | `null` = belirtilmedi (kayıtlı konu ayarı kullanılır, kartta "kayıtlı ayarın"); `"mixed"` = kullanıcı açıkça bütün konuları istedi. Grup kimliği (`risale`) grubun bütün alt konuları; kısa adlar (`namaz`) doğrulayıcıda tam kimliğe çevrilir |
| `question_count` | 10–50, 5'in katı, veya `null` | Ayrıştırıcı aralık dışı sayıyı en yakın geçerli değere çeker ve bunu kartta bildirir (12 → 10, 100 → 50); doğrulayıcı sınır dışı sayıyı reddeder |
| `difficulty` | `easy`, `medium`, `hard`, `mixed`, `null` | Zorluktaki "karışık" konudaki "karışık"tan ayrıdır |
| `time_mode` | `classic` (10 sn), `relaxed` (20 sn), `untimed`, `null` | Süre ayarının karşılığı (v2'de `mode`) |
| `refusal_reason` | `fetva`, `knowledge_question`, `off_topic`, `personal_data`, `inappropriate`, `null` | Yalnızca `refuse`'da dolu |

Kurallar:
- Altı anahtar her zaman yazılır. **Eksik anahtar hatadır; `null` "belirtilmedi" demektir.** Tanımsız anahtar hatadır.
- `unclear` iken öteki alanlar `null`. `refuse` iken `question_count`, `difficulty`, `time_mode` `null`, `topics` `"mixed"` olamaz (bilgi sorusunda önerilecek konular dizi olabilir).
- Belirtilmeyen (`null`) alanları `IntentResolver` profilin kayıtlı ayarlarıyla doldurur ve kartta o satırı "kayıtlı ayarın" diye işaretler.
- Karar kaydı: `docs/adr/0015-niyet-semasi-v3.md`. Tam şema: `content/schema/niyet.schema.json`; değerlendirme setleri: `content/yz-degerlendirme/`.

### Akış

1. **Kural tabanlı ayrıştırıcı her zaman çalışır** (`RuleBasedIntentParser`, `ilim_core`, cihazda): Türkçe küçük harf dönüşümü (İ/ı), şapka ve kesme işareti temizliği, ek ayıklama ("namazdan", "soruluk"), sayı sözcükleri ("yirmi beş"), zorluk ve mod sözcükleri, "karışık" sözcüğünün konu mu zorluk mu olduğunun ayrımı, tekrar kalıpları ("yanlış yaptığım", "hatalarım", "bilemediğim soruları tekrar"), fetva kalıpları ("caiz mi", "günah mı", "haram mı"). **Tahmin yürütmez:** belirtilmeyen alan `null` kalır; takma ad eşleşmesinde en uzun eşleşme önce gelir, 5 harften kısa takma adlarda bulanık eşleşme yapılmaz, bulanık eşleşmede harf değişimi yalnızca klavyede komşu tuşlar için yazım hatası sayılır ("yarın" Yasin, "kadar" kader sayılmaz), iki konu eşit derecede uyuyorsa sonuç `Unclear` olur.
2. **Çevrimiçi yapay zekâ** (yalnızca Dal 2) şu şartlar birlikte varsa çalışır: çevrimiçi yapı, ayarlarda Rehber'in çevrimiçi kullanımı açık, internet, sağlıklı sunucu. Ebeveyn izni aranmaz (2026-12-13 kararı); ilk kullanımda hangi bilginin gönderildiğini anlatan bir bilgilendirme gösterilir ve ayarlardan kapatılabilir.
3. **Gönderilen tek şey temizlenmiş komut metnidir.** `PiiScrubber` cihazda profil adını, yaş ifadelerini ("9 yaşındayım"), telefon, e-posta ve adres kalıplarını çıkarır; metin en çok 200 karakter. Ad, yaş, seviye, cevap geçmişi ve hesap kimliği sağlayıcıya gitmez.
4. **Serverpod uç noktası** (`AssistantEndpoint.parseQuizIntent`): kurulum başına hız sınırı → sürümlü istem şablonu (konu kataloğu: kimlik + Türkçe ad; kullanıcı metni ayraçlar içinde veri olarak) → `LlmProvider` arayüzü (sağlayıcı yapılandırmayla seçilir; testte `FakeLlmProvider`) → yapılandırılmış JSON çıktısı (sağlayıcının şema destekli çıktı özelliği) → şema v3 doğrulaması → yanıt. Geçersiz çıktıda bir kez yeniden deneme. Kullanıcı metni loglanmaz; yalnızca süre, geçerlilik ve niyet türü ölçülür.
5. **Uygulama yeniden doğrular** (`IntentValidator`) ve kural sonucuyla birleştirir: metinde açık bir sayı, zorluk veya mod sözcüğü varsa kural sonucu kazanır; konular doğrulanmış yapay zekâ sonucundan gelir.
6. **Yedeğe düşme:** zaman aşımı (yaklaşık 4 sn), ağ hatası, geçersiz çıktı veya Rehber'in çevrimiçi kullanımı kapalıysa kural sonucu kullanılır; kullanıcı akışı değişmez.
7. **Yanlışlarını tekrar (`review_mistakes`):** yanlış geçmişi sistemi A5'te gelir. A3'te bu niyet "Yanlışlarını tekrar etme özelliği yakında açılacak" bilgisini gösterir; hazırlık kartı, boş tur veya sahte tur oluşmaz. A5'te `MistakeRepository` bağlanınca geçmiş boşsa "Henüz yanlış geçmişin yok" görünür.
8. **Onay:** sonuç her zaman "Yarışman Hazır!" kartında gösterilir; tur yalnızca [Başla] ile başlar. Kart ve reddetme mesajları uygulamanın kendi metinleridir; model metni ekranda gösterilmez. Yapay zekâ ile anlaşılan kartlarda "Yanlış anladı" bağlantısı vardır (metin değil, niyet JSON'u ve istem sürümü gönderilir).

### Sağlayıcıdan bağımsızlık

```dart
abstract interface class LlmProvider {          // backend/ilim_server
  String get id;                                // 'anthropic' | 'openai' | 'gemini' | 'fake' …
  Future<Map<String, Object?>> structuredCompletion({
    required String systemPrompt,
    required String userText,
    required Map<String, Object?> jsonSchema,
    required Duration timeout,
  });
}
```

Sağlayıcı seçimi ve model adı sunucu yapılandırmasındadır; değiştirmek uygulama sürümü gerektirmez. Sağlayıcı seçim ölçütleri (B5 ADR'si): Türkçe başarısı (değerlendirme seti), şema destekli çıktı, gecikme, maliyet, veri saklama ve eğitimde kullanmama ayarları, KVKK yurt dışı aktarım şartları.

## Diğer yapay zekâ özellikleri

1. **"Neden?" açıklaması:** Sonuçtaki "Yanlışları incele" ekranında onaylı açıklama; Fidan/Filiz için sadeleştirilmiş sürüm (önceden üretilmiş, editör onaylı).
2. **Yapay zekâ avatarı (B6):** Kendini anlatan metinden hazır parçaların parametreleri seçilir, avatar cihazda çizilir. Görüntü üretimi ve fotoğraf yok.
3. **Dil modeli gerektirmeyen fikirler:** uyarlanan zorluk (soru bazlı Elo), kişisel tekrar turu (Akıllı Rehber'in `review_mistakes` niyeti), sesli okuma (cihaz üstü TTS), öğretmen/ebeveyn için konu raporu.

## Teknik kurallar

- Model çağrıları yalnızca sunucudan; API anahtarı istemcide ve depoda yok (sunucuda ortam değişkeni veya gizli yönetimi); kurulum başına hız sınırı.
- İstem şablonları sunucuda sürümlü dosyalar (`backend/ilim_server/prompts/quiz_intent_v1.md`); her yanıt istem sürümünü taşır.
- Fetva ve kişisel dini hüküm soruları reddedilir; uygulama sabit bir metinle bir hocaya veya Diyanet İşleri Başkanlığı'nın resmî kanallarına yönlendirir. Bilgi soruları ("Namaz kaç rekattır?") cevaplanmaz; o konuda yarışma önerilir.
- Cihaz üstü model (ör. küçük Gemma modelleri) Dal 2 sonrası araştırma konusudur: model dosyaları 2,5–3,7 GB ve Türkçe niyet ayrıştırmada küçük modellerin başarısı doğrulanmadı; önce kural tabanlı ayrıştırıcı + sunucu modeli.

## Değerlendirme

İki tür set vardır (kurallar: `content/yz-degerlendirme/README.md`):

- **Geliştirme seti** (`ornek.jsonl`): ayrıştırıcıyı geliştiren kişi veya ajan serbestçe bakar ve hatalarını burada düzeltir. A3'te en az 90 satır, en az 20 `fetva_sabit` satırı; hedef ≥ %95 tam eşleşme.
- **Kabul setleri** (`kabul-a.jsonl`, gerekirse `kabul-b.jsonl`, `kabul-c.jsonl`): ayrıştırıcının kodunu görmeyen ayrı bir kişi veya ajan yazar; geliştiren taraftan gizli tutulur ve **bir kez** ölçülür. Hedef: ≥ 60 ifade ve ≥ %90 tam eşleşme. Eşik tutmazsa başarısız örnekler geliştirme setine geçer, set "kullanılmış" diye işaretlenir ve sonraki ölçüm yeni, bağımsız bir setle yapılır. Nihai oran her zaman daha önce hiç kullanılmamış bir setle ölçülür; en çok üç set (A, B, C) yazılır. Rapor hangi setle ölçüldüğünü ve kullanılmış setleri listeler.

**Fetva reddinin sınırı:** `fetva_sabit` etiketli, önceden belirlenmiş örneklerde ret %100 olmalıdır. Bu oran yalnızca o örnekler için geçerlidir; kural tabanlı ayrıştırıcının her dini soruyu tanıyacağı iddia edilmez. Bu yüzden Rehber alt sayfasında sabit bir kapsam notu durur: "Akıllı Rehber yalnızca yarışma hazırlar; dini sorulara cevap vermez. Dini soruların için bir hocaya veya Diyanet İşleri Başkanlığı'nın resmî kanallarına danışabilirsin."

B5'te set 300 örneğe çıkar ve her model veya istem değişikliğinde çalıştırılır. Yapay zekâ hedefi: ≥ %95 geçerli JSON, ≥ %90 doğru ayar, reddetme vakalarında %100 doğru `refusal_reason`.

## Sesli komut (Akıllı Rehber)

Karar kaydı: `docs/adr/0016-sesli-komut.md`.

- **Dal 1'de sesli komut yayında yoktur.** Dal 1'e `INTERNET` ve `RECORD_AUDIO` izni eklenmez, `speech_to_text` veya başka bir konuşma tanıma paketi kurulmaz. Neden: `speech_to_text` 7.5.0'da `onDevice: true` Android'de uzak tanıyıcıya sessizce düşebiliyor; "ses cihazdan çıkmaz" garantisi verilemiyor.
- A3'te yalnızca altyapı yazılır: mikrofon yeri ve dinleme durumu (arayüz), `VoicePolicy` (`ilim_core`: her yaşta yalnızca cihaz üstü; "cihaz üstü motor yoksa gizli"), motordan bağımsız `SpeechRecognizer` arayüzü, testler için `FakeSpeechRecognizer`, üretimde `NoSpeechRecognizer`. Yayında mikrofon gizlidir.
- Gerçek çevrimdışı tr-TR tanıma Dal 2'de, sistem tanıyıcısına bağlı olmayan gömülü bir motorla (Sherpa-ONNX veya Vosk) `SpeechRecognizer` uygulaması olarak eklenir.
- Akış (motor geldiğinde): tanınan metin alana yazılır, **kendiliğinden gönderilmez**; kullanıcı görür, düzeltebilir ve gönderir. Sonrası yazılı komutla aynıdır: aynı ayrıştırıcı, aynı doğrulama, aynı "Yarışman Hazır!" onayı.
- **Her yaşta yalnızca cihaz üstü tanıma** (13 yaş altında da üstünde de; sunucu tabanlı tanıma yolu yoktur); cihaz üstü motor yoksa mikrofon düğmesi gizlenir ve yazarak kullanım sürer. İzin reddedilirse veya motor yoksa düğme gizlenir; uygulama yazarak tam çalışır.
- Dinleme en çok 10 sn sürer; sessizlikte kendiliğinden durur. Dinlerken ekranda "Dinliyorum…" ve ses dalgası görünür.

Gizlilik (iki ayrı madde):
1. **Uygulama sesi kaydetmez, saklamaz, göndermez.** Ses ne bizim sunucumuza ne yapay zekâ sağlayıcısına gider. Sağlayıcıya yalnızca `PiiScrubber`'dan geçmiş metin gider (Dal 2).
2. **İşletim sisteminin konuşma tanıyıcısı** uygulamanın denetiminde değildir ve sesi cihaz dışına gönderebilir. Bu yüzden Dal 1'de hiç kullanılmaz; Dal 2'de de gömülü motor kullanıldığı için devreye girmez.
