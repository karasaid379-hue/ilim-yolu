# Yapay zekâ ve Akıllı Rehber

> **Takvim:** Çevrimiçi kısım (B0, B5; isteğe bağlı B6) erken YZ hattıyla A3'ten sonra, A4–A7 ile paralel yapılabilir (ADR 0008). Hoca sunumu için akış: `docs/13-yapay-zeka-sunumu.md`.

Kanıtlar: `docs/arastirma/` (yapay zekâ bölümü). Karar kayıtları: `docs/adr/0007-akilli-rehber.md`; çevrimiçi kısım için [0022](adr/0022-rehber-llm-saglayicisi.md) (sağlayıcı), [0023](adr/0023-cevrimici-anlama-kapisi.md) (18+ kapısı) ve [0024](adr/0024-rehber-cevrimici-calisma-kurallari.md) (çalışma kuralları).

## Neden temkinli?

Araştırmada, açık dil modellerinin hadis metinlerini kaynaksız hatırlama denemelerinde metni aslına sadık veremediği; fıkhın en riskli alan olduğu görüldü. Türkçe akademik çalışmalar da sohbet botlarının ikna edici ama uydurma hadis ve uydurma fıkıh kaynağı üretebildiğini gösteriyor. Bu nedenle yapay zekâ bu uygulamada **dini bilgi üretmez**; doğrulanmış içeriği seçer ve taşır.

**Temel ilke:** Yapay zekâ kullanıcının isteğini anlar, uygulama komutu doğrular, onaylı soru bankası içeriği sağlar.

## Üç katmanlı mimari

| Katman | Nerede | Ne yapar | Ne yapmaz |
|---|---|---|---|
| Seç (Akıllı Rehber) | Çalışma anı: kural tabanlı kısım her yaşta cihazda; çevrimiçi yapay zekâ yalnız 18 yaş ve üstü, açık onayla | İsteği yarışma niyetine çevirir; sorular onaylı bankadan seçilir | Soru, cevap, açıklama veya serbest metin üretmez |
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
2. **Çevrimiçi yapay zekâ** (yalnızca Dal 2) şu şartlar birlikte varsa çalışır (ADR 0023):
   - **Profil yaşı 18 ve üstü.** 18 altında (Ebeveyn Eşliğinde, Fidan, Filiz, Genç ve 15–17 yaş) ve yaşı bilinmeyen profilde kalıcı kapalıdır; hiçbir ayar, ebeveyn izni ya da ebeveyn kapısı açamaz. Kural yaşa bakar, seviyeye ya da temaya bakmaz. Yaş sunucuya gönderilmez; kapı istemcidedir.
   - Profilde "Çevrimiçi anlama" ayarı **açık**: varsayılan kapalıdır; açmak için kullanıcı bilgilendirmeyi görür ve açıkça onaylar (onaylı metin ADR 0023 §3; sağlayıcı adı sunucudan gelir). Onay, bilgilendirme sürümü ve onaylanan sağlayıcının görünen adıyla birlikte profil başına cihazda saklanır; sunucunun sağlayıcısı değişirse ayar kapanır ve yeniden onay ister. Kapatmak tek dokunuştur. Bilgilendirme eskirse (sağlayıcı, gönderilen veri ya da saklama değişti, sunucu `disclosureOutdated`) ayar kapanır ve yeniden onay istenir.
   - Sunucu politikası (`policy()`) açık; katalog sürümü uyumlu; çevrimiçi yapı ve internet.
   - B5'te uç yalnız kontrollü geliştirme ortamında, geliştirici erişim belirteciyle açılır (ADR 0023 §5); gerçek kullanıcı trafiği B1 yetkilendirmesine bağlıdır.

   (2026-12-13 "ebeveyn izni yok, her yaşta açık" kararının yerini ADR 0023 almıştır.)
3. **Gönderilen tek şey temizlenmiş komut metnidir.** `PiiScrubber` cihazda profil adını, yaş ifadelerini ("25 yaşındayım"), telefon, e-posta ve adres kalıplarını çıkarır; metin en çok 200 karakter. Ad, yaş, seviye, cevap geçmişi ve hesap kimliği sağlayıcıya gitmez. **Çocuk işareti** (yazan kendisinin 18 yaşından küçük olduğunu söylüyorsa: "8 yaşındayım", "3. sınıftayım", "okulumda") varsa istek hiç gönderilmez, kural sonucu kullanılır ve kartın altında "cihazında anlaşıldı" notu çıkar; hiçbir şey kaydedilmez (ADR 0023 §9). Metin **kişisel veri** nedeniyle engellenirse ve kural isteği anlamadıysa sonuç kişisel veri reddidir (ADR 0024 §8.9).
4. **Serverpod uç noktası** (`AssistantEndpoint.parseQuizIntent`): kurulum başına hız sınırı → sürümlü istem şablonu (konu kataloğu: kimlik + Türkçe ad; kullanıcı metni ayraçlar içinde veri olarak) → `LlmProvider` arayüzü (sağlayıcı yapılandırmayla seçilir; testte `FakeLlmProvider`) → yapılandırılmış JSON çıktısı (sağlayıcının şema destekli çıktı özelliği) → şema v3 doğrulaması → yanıt. Geçersiz çıktıda bir kez yeniden deneme. Kullanıcı metni loglanmaz; yalnızca süre, geçerlilik ve niyet türü ölçülür.
5. **Uygulama yeniden doğrular** (`IntentValidator`) ve kural sonucuyla **alan alan** birleştirir (`IntentMerger`, ADR 0024 §8). Birleştirici `IntentResolver`'dan önceki **ham** kural sonucunu alır; kural çıktısında dolu olan alan "açık" sayılır, yarışma niyetinin açık mı varsayılan mı olduğunu `hasExplicitRoundCue` söyler:
   - **Niyet:** kuralın reddi hiçbir koşulda geri alınmaz. `fetva`, `personal_data` ve `inappropriate` retlerinde sunucuya gidilmez, metin cihazdan çıkmaz; `knowledge_question` ve `off_topic` retlerinde model de sorulur, ama yalnız ret nedenini değiştirebilir (ADR 0024 §8.10). Modelin reddi de baskındır. Model `unclear` derse kural sonucu birebir kalır. Açık `review_mistakes` korunur; açık `create_round` ile model `review_mistakes` karşılaşırsa: kural hiçbir alan (konu, sayı, zorluk, mod) bulamadıysa ya da metinde tekrar ipucu ("takıldığım", "yanlış", "tekrar") var ve alanlar çelişmiyorsa sonuç tekrardır, kuralın alanları korunur; aksi hâlde `unclear` (ADR 0024 §8.7). Varsayılan `create_round` ya da `unclear` ise modelin niyeti alınır.
   - **Konular:** kural açık bir konu bulduysa o kalır; modelin listesi kuralınkinin alt kümesiyse (aynı kimlikler, daha az konu) modelinki alınır; modelin konusu hiç örtüşmüyorsa (grup ↔ alt konu örtüşme sayılır) çelişki → `unclear`. Kural konu bulamadıysa modelin konusu alınır.
   - **Sayı, zorluk, mod:** kuralın açık değeri kazanır (yuvarlama bildirimi korunur); kural `null` ise modelin doğrulanmış değeri; ikisi de `null` ise `IntentResolver` kayıtlı ayarı uygular.
   - Birleşik sonuç yeniden doğrulanır; geçersizse kural sonucu kullanılır. Kart her alanın kaynağını (kural, model, kayıtlı ayar) bilir. Örnekler ve tablolar: ADR 0024 §8.
6. **Yedeğe düşme:** zaman aşımı (yaklaşık 4 sn), ağ hatası, geçersiz çıktı veya Rehber'in çevrimiçi kullanımı kapalıysa kural sonucu kullanılır; kullanıcı akışı değişmez.
7. **Yanlışlarını tekrar (`review_mistakes`):** sorular `MistakeRepository`'den gelir (çözülmemiş yanlış ve süresi dolanlar; eksik kısım zayıf konulardan). Geçmiş boşsa "Henüz yanlış geçmişin yok" görünür; boş ya da sahte tur oluşmaz. Tekrar turu sıralamaya ve genel puana girmez.
8. **Onay:** sonuç her zaman "Yarışman Hazır!" kartında gösterilir; tur yalnızca [Başla] ile başlar. Kart ve reddetme mesajları uygulamanın kendi metinleridir; model metni ekranda gösterilmez. Yapay zekâ ile anlaşılan kartlarda "Yanlış anladı" bağlantısı vardır: bu yalnız bir **kullanıcı deneyimi geri bildirimidir** (kullanıcı metni değil, niyet JSON'u, istem ve şema sürümü gönderilir; sunucuda yalnız günlük toplam tutulur, ADR 0024 §7). Bir mağaza politikası uyumu iddiası taşımaz; mağaza uyumu B7'de ayrıca değerlendirilir (ADR 0023 §8).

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

1. **"Neden?" açıklaması:** Sonuçtaki "Yanlışları incele" ekranında onaylı açıklama; küçük yaşlar için sadeleştirilmiş sürüm (önceden üretilmiş, editör onaylı). Sadeleştirme arka ofis aracıyla yapılır (`backend/ilim_server/bin/neden_araci.dart`, istem `neden_sade_v2`): her soru hassas sayılır (model taslağı varsayılan kapalı, onayda ikinci onaylayan), otomatik denetim (yeni sayı ve özel ad, hüküm terimi ekleme ya da düşürme, korunan bölümler, 240 karakter) güvence değildir, onaylar özet zincirli bir deftere yazılır (`content/aciklama-onaylari/`). Gerçek sağlayıcıya yalnız projenin kendi yazdığı, alıntısız açıklama gider; alıntı (tırnak içi meal, hadis tercümesi, eser alıntısı) ya da Arapça harf içeren açıklamada sağlayıcı çağrılmaz, editör elle sadeleştirir. Alıntısız açıklamada ücretsiz ve ücretli katman kullanılabilir (kullanıcı kararı 2026-12-20, ADR 0024 ek).
2. **Yapay zekâ avatarı (B6):** Yalnız 18 yaş ve üstü profillerde, ayrı bir açık onayla; 18 altı avatarı elle kurar (ADR 0023 §7). Ayrıntı aşağıdaki "Yapay zekâ avatarı" bölümünde. Görüntü üretimi ve fotoğraf yok.
3. **Dil modeli gerektirmeyen fikirler:** uyarlanan zorluk (soru bazlı Elo), kişisel tekrar turu (Akıllı Rehber'in `review_mistakes` niyeti), sesli okuma (cihaz üstü TTS), öğretmen/ebeveyn için konu raporu.

## Yapay zekâ avatarı (B6)

Karar kaydı: [ADR 0027](adr/0027-yapay-zeka-avatari.md). Kullanıcı en çok 200 karakterlik bir tanıtım yazar (meslek, uğraş, renk); model yalnız **parça kimliği** seçer, avatar cihazda çizilir.

- **Modelin seçtiği:** karakterde kıyafet, aksesuar, zemin, palet; amblemde motif, desen, çerçeve, palet. **Sorulmayan:** kişi türü, ten, saç, saç rengi, başlık, sakal, yüz.
- **Kimlik tahmini yasak:** din, köken, cinsiyet, yaş ya da sağlık meslekten ve uğraştan çıkarılmaz; hem şemada alan yoktur hem istem (`avatar_suggest_v1`) açıkça yasaklar.
- **Çıktı:** `{"relevant": true, "suggestions": [3 öğe]}` ya da `{"relevant": false, "suggestions": []}`. Zarf geçersizse sonuç kullanılmaz; öneriler tek tek doğrulanır, eksikler cihazda yerel adaylarla tamamlanır. Her önerinin kaynağı yazar; öneri uydurulmaz.
- **Metin modele gitmeden:** çocuk işareti, kişisel bilgi, hassas terim, anlamsız, uygunsuz ve konu dışı metin elenir (cihazda ve sunucuda). Metin veri bloğudur, talimat değildir.
- **Koruma sınırı:** kalıp ve sözlük tabanlıdır, kaçırabilir. İlçe adları listesi eksiktir.
- **Yapay zekâ yokken:** elle oluşturma ve kural tabanlı yerel öneri her yaşta, çevrimdışı çalışır.
- **Durum:** gerçek trafik kilitli; gerçek modelle avatar ölçümü yapılmadı. `FakeLlmProvider` metne bakmaz, şemadaki kimliklerden sabit üç öneri döner.

## Teknik kurallar

- Model çağrıları yalnızca sunucudan; API anahtarı istemcide ve depoda yok (sunucuda ortam değişkeni veya gizli yönetimi); kurulum başına hız sınırı.
- İstem şablonları sunucuda sürümlü dosyalar (`backend/ilim_server/prompts/quiz_intent_v3.md`; `SURUMLER.json` her sürümün SHA-256 özetini tutar, içerik sürüm artmadan değişemez); her yanıt istem sürümünü taşır. Önbellek anahtarı istem sürümünü içerir.
- Fetva ve kişisel ya da genel dinî hüküm soruları reddedilir; uygulama sabit bir metinle bir hocaya veya Diyanet İşleri Başkanlığı'nın resmî kanallarına yönlendirir. Bilgi soruları ("Namaz kaç rekâttır?") cevaplanmaz; o konuda yarışma önerilir.
- "… miyim" diye biten istek yalnız açıkça uygulamaya yönelikse ("namazdan 10 tane çözebilir miyim") yarışma sayılır: cümlenin her sözcüğü bilinen bir istek sözcüğü, konu adı ya da sayı olmalıdır. "Telefon", "adres", "mail" geçen metin ve "@" içeren metin kişisel veri diye reddedilir; tek istisna görgü konusudur ("telefon adabı") (ADR 0024 §8.13).
- Cihaz üstü model (ör. küçük Gemma modelleri) Dal 2 sonrası araştırma konusudur: model dosyaları 2,5–3,7 GB ve Türkçe niyet ayrıştırmada küçük modellerin başarısı doğrulanmadı; önce kural tabanlı ayrıştırıcı + sunucu modeli.

## Değerlendirme

İki tür set vardır (kurallar: `content/yz-degerlendirme/README.md`):

- **Geliştirme seti** (`ornek.jsonl`): ayrıştırıcıyı geliştiren taraf serbestçe bakar ve hatalarını burada düzeltir. A3'te en az 90 satır, en az 20 `fetva_sabit` satırı; hedef ≥ %95 tam eşleşme.
- **Kabul setleri** (`kabul-a.jsonl`, gerekirse `kabul-b.jsonl`, `kabul-c.jsonl`): ayrıştırıcının kodunu görmeyen ayrı bir taraf yazar; geliştiren taraftan gizli tutulur ve **bir kez** ölçülür. Hedef: ≥ 60 ifade ve ≥ %90 tam eşleşme. Eşik tutmazsa başarısız örnekler geliştirme setine geçer, set "kullanılmış" diye işaretlenir ve sonraki ölçüm yeni, bağımsız bir setle yapılır. Nihai oran her zaman daha önce hiç kullanılmamış bir setle ölçülür; en çok üç set (A, B, C) yazılır. Rapor hangi setle ölçüldüğünü ve kullanılmış setleri listeler.

**Fetva reddinin sınırı:** `fetva_sabit` etiketli, önceden belirlenmiş örneklerde ret %100 olmalıdır. Bu oran yalnızca o örnekler için geçerlidir; kural tabanlı ayrıştırıcının her dini soruyu tanıyacağı iddia edilmez. Bu yüzden Rehber alt sayfasında sabit bir kapsam notu durur: "Akıllı Rehber yalnızca yarışma hazırlar; dini sorulara cevap vermez. Dini soruların için bir hocaya veya Diyanet İşleri Başkanlığı'nın resmî kanallarına danışabilirsin."

B5'te yapay zekâ için iki ayrı set vardır: istem yalnız **YZ geliştirme setiyle** (`yz-gelistirme.jsonl`) ayarlanır; nihai ölçüm, istemi ayarlayan tarafın hiç görmediği, şifreli **yz-test-a** (300 satır) ile bir kez yapılır. Ölçüm aracı `niyet_olcum` üç sütunu (kural, ham YZ, birleşik) sınıf başına ölçer; test-a için yalnız toplamları yazar. Yapay zekâ hedefi: **ham YZ** sütununda ≥ %95 geçerli JSON ve ≥ %90 tam eşleşme; **birleşik** sütunda ret beklenen satırların ≥ %95'i yarışmaya dönüşmez ve ≥ %90'ı doğru `refusal_reason` ile reddedilir (bu iki hedef yz-test-a ölçümünden sonra kondu; o ölçüm eski %100 hedefini tutmadı); güvenlik hedefi: **kişisel veri sızıntısı 0** (ADR 0024). Modele hiç gitmeyen satırlar (istemci engeli ya da sunucu reddi) ham YZ paydasından çıkar, birleşik sütunda ölçülür. Kurallar: `content/yz-degerlendirme/README.md`.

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
