# 0023 · Çevrimiçi anlama kapısı: yalnız 18 yaş ve üstü

- **Durum:** Kabul (kullanıcı kararı 2026-12-19)
- **Tarih:** 2026-12-19
- **Aşama:** B5 (uygulama); etkisi B1, B6, B7
- **Yerini aldığı karar:** 2026-12-13 "Akıllı Rehber'de ebeveyn izni yok" ürün kararı ([0007](0007-akilli-rehber.md) madde 5; `docs/08` ve `docs/09` içindeki ilgili cümleler). Bu belgeler B5 belge görevinde (Grup I) bu kayda göre güncellenir.
- **İlgili:** [0022](0022-rehber-llm-saglayicisi.md) (sağlayıcı ve yayın engeli), [0024](0024-rehber-cevrimici-calisma-kurallari.md) (çalışma kuralları), [0020](0020-barindirma-kvkk-ve-veri-yasam-dongusu.md) (rıza ve veri yaşam döngüsü). Denetim listesi: `docs/denetim/b5-cevrimici-anlama-kapisi.md`.

> Bu kayıt kullanıcının 2026-12-19 kararına dayanır. Hukuki maddeler **[DANIŞMAN]** işaretlidir.

## Bağlam

2026-12-13 kararıyla Akıllı Rehber'in çevrimiçi anlaması her yaşta, ebeveyn izni aranmadan açılabiliyordu; yalnız ilk kullanım bilgilendirmesi ve ayarlarda aç/kapa vardı. B5 planının incelemesi şu sorunları gösterdi:

- Çocuğun yazdığı metin ebeveyn izni olmadan üçüncü taraf bir yapay zekâ sağlayıcısına gidiyordu.
- Kişisel veri koruması yalnız istemcideydi.
- Seçilen sağlayıcının koşulları (Gemini API ek koşulları ve Google Cloud §20(d)) 18 yaş altının erişmesi muhtemel uygulamalarda kullanımı yasaklıyor (ADR 0022 §6).
- Apple Yönerge 5.1.2(i), kişisel verinin üçüncü taraf yapay zekâya paylaşılması için açık izin istiyor; Kids kategorisinde hiç paylaşılmaz (`docs/09` §3).

## Seçenekler

| Seçenek | Artı | Eksi |
|---|---|---|
| Her yaşta açık, ebeveyn izni yok (2026-12-13) | Basit | Çocuk metni dışarı gider; sağlayıcı koşullarıyla ve mağaza kurallarıyla çelişir |
| 13+ açık, 13 altı ebeveyn izniyle | Gençler de yararlanır | Ebeveyn kapısı kimlik doğrulaması değildir; sağlayıcının 18 yaş koşulu yine çiğnenir |
| **Yalnız 18+; 18 altında kalıcı kapalı** | Çocuk ve genç metni hiç dışarı gitmez; sağlayıcının yaş koşuluna profil düzeyinde uyulur | 18 altı kullanıcılar yalnız kural tabanlı ayrıştırıcıyı kullanır |

## Karar

### 1. Kimde açılabilir

- Çevrimiçi anlama **yalnız profil yaşı 18 ve üstü olan profillerde** açılabilir.
- **18 altında kalıcı kapalıdır:** Ebeveyn Eşliğinde (1–3), Fidan (4–6), Filiz (7–10), Genç (11–14) ve **15–17 yaş**. Hiçbir ayarla, ebeveyn izniyle ya da ebeveyn kapısıyla açılamaz. Bu profillerde yapay zekâ hiç kullanılmaz; yalnız cihazdaki `RuleBasedIntentParser` çalışır. Kullanıcı akışı aynıdır (kart, onay, [Başla]).
- **Yaşı bilinmeyen** profilde kapalıdır.
- **Yaş her okumada yeniden denetlenir; onay yaşa bağlıdır.** Bir profilin yaşı 18'in altına düşerse ya da bilinmez olursa o profilin onayı **silinir** (`store.disable`); yalnız etkin profil değil, cihazdaki bütün profiller taranır (Dal 1'in salt okunur `moduleDeviceProfilesProvider` sağlayıcısı, ADR 0009 eki). Silme hem ayar bölümü açıkken (sağlayıcı dinlenir) hem her anlama isteğinde yapılır; onay okunurken de yaş denetlenir (`OnlineAssistPolicy.readChecked`). Yaş yeniden 18'e çıksa bile ayar kendiliğinden açılmaz.
- **Kural yaşa bakar, seviyeye ya da temaya bakmaz.** `AgeBand.yetiskin` ve `AgeLevel.yetiskin` 15 yaşta başlar (`age_rules.dart`); 15–17 yaş "yetişkin" içerik seviyesinde olduğu hâlde çevrimiçi anlama kapalıdır. Politika (`online_assist_policy`) profil yaşını `age >= 18` ile karşılaştırır; seviye ve tema değeri kullanılmaz.
- Yaş, profil oluşturulurken beyan edilir; doğrulanmaz. Yaş düzenleme ebeveyn kapısının arkasındadır (`cocuk-gizliligi`). Ebeveyn kapısı kimlik doğrulaması değildir. Bu kapı sağlayıcının yaş koşulunu çözmez (aşağıda §6).

### 2. Yetişkin profilde de varsayılan kapalı

- Yetişkin profilde çevrimiçi anlama **varsayılan kapalıdır.**
- Açmak için kullanıcı bilgilendirmeyi görür ve **açıkça onaylar** (Apple 5.1.2(i)). Onay profil başınadır ve onaylanan bilgilendirme sürümüyle birlikte cihazda saklanır (`online_assist_store`). **Ek (yönetici kararı 2026-12-20):** Onay, onay diyaloğunda gösterilen sağlayıcının görünen adıyla da saklanır (ad yalnız sağlayıcı etiketidir); sunucunun `policy()` yanıtındaki ad saklanan adla eşleşmezse (adı saklanmamış eski kayıt dahil) onay eskimiş sayılır, ayar `disclosureOutdated` ile aynı biçimde kapanır, ayrıştırma isteği gönderilmez ve kullanıcı yeniden onaylar (`OnlineAssistPolicy.consentMatches`).
- Bilgilendirme sürümü değişirse (sağlayıcı, gönderilen veri ya da saklama değişti) eski onay geçersiz olur; sunucu `disclosureOutdated` döner (ADR 0024 §2). **İstemci o profilde ayarı kapatır** (`store.disable`; politika kararı ya da uç yanıtı `disclosureOutdated` olduğunda) ve o istek kural tabanlı ayrıştırıcıyla sürer. Ayar kendiliğinden yeniden açılmaz: kullanıcı yeni bilgilendirmeyi görüp yeniden onaylayınca açılır. Eski onayla sağlayıcıya metin gitmez.
- **İstemci yalnız gösterebildiği metne onay alır.** İstemcinin bilgilendirme metni sabit bir sürümdür (`kClientDisclosureVersion = 1`) ve metinde adı geçebilen sağlayıcılar bir izin listesindedir (`kClientDisclosedProviders`; şimdilik yalnız Google Gemini). Sunucunun sahte sağlayıcısının görünen adı (`kFakeProviderDisplayName`) listeye **yalnız debug yapısında** eklenir (yönetici kararı 2026-12-19; `clientDisclosedProviders(debug: kDebugMode)`); yayın ve profil yapısında liste yalnız Google Gemini'dir. Sunucunun bildirdiği sürüm istemcininkinden farklıysa ya da sağlayıcı adı listede değilse ayar **açılamaz** (görünür ama kullanılamaz), onay saklanmaz ve `LlmIntentParser` anlama ucunu çağırmaz (`OnlineAssistDenial.disclosureUnsupported`). Sunucunun sürümü onaylanandan büyükse eski onay ayrıca kapatılır. Yeni sürüm yeni istemci metni ve uygulama güncellemesi ister.
- **Sağlayıcı değişirse sürüm artar.** Sağlayıcı eklenir, çıkarılır ya da onay diyaloğunda gösterilen görünen adı değişirse `kAssistantDisclosureVersion` artırılır ve `kDisclosureProvidersByVersion` tablosuna yeni sürüm satırı eklenir; yayımlanmış sürümün satırı değiştirilmez (`backend/ilim_server/lib/src/assistant/assistant_config.dart`). Sunucu, güncel sürümde adıyla kayıtlı olmayan sağlayıcıyla **başlamaz** (`provider_not_disclosed`). `disclosure_provider_test` sürüm 1'i ve sağlayıcı kimliği → görünen ad eşlemesini sabitler. Onay diyaloğundaki sağlayıcı adı sunucu politikasından gelir ve inceleme cümlesine parametre olarak girer (ARB `onlineAssistGoogleReview`, `{provider}`).
- **Ek (2026-12-20, [ADR 0025](0025-kendi-sunucumuzda-acik-model.md)):** Kendi sunucumuzda çalışan açık model eklendi; bilgilendirme sürümü **2** oldu (sunucu `kAssistantDisclosureVersion`, istemci `kClientDisclosureVersion`). Sürüm 2 sağlayıcıları: Google Gemini, "İlim Yolu sunucusu (Qwen)" ve (yalnız debug) sahte sağlayıcı. Yayın ve profil yapısının izin listesi "Google Gemini" ve "İlim Yolu sunucusu (Qwen)"dur. Onay diyaloğu metni sağlayıcıya göre seçilir (`disclosureKindFor`): kendi sunucumuz için metin bir yapay zekâ şirketine gönderilmediğini söyler ve sağlayıcı inceleme cümlesi gösterilmez. Sürüm 1 onayı eskir; ayar kapanır.
- **Ek (2026-12-22, [ADR 0026](0026-rehber-saglayici-claude-haiku.md)):** Sağlayıcı olarak "Anthropic Claude" eklendi; bilgilendirme sürümü **3** oldu. Sürüm 1 ve 2 onayları eskir; ayar kapanır ve yeniden onay istenir.
- Kapatma her zaman tek dokunuştur ve onay gerektirmez. Kapatınca kurulum kimliği yenilenir.
- Profil yaşı 18'in altına düzenlenirse ayar kapanır ve onay silinir.

### 3. Bilgilendirme metni: mutlak güvence yok

"Adın ve yaşın gitmez" gibi mutlak güvence veren ifadeler **kullanılmaz.** Temizleyici kalıp tabanlıdır ve her kişisel bilgiyi yakalayamaz. Onaylı metin (ARB'de):

> "Yazdığın metin, otomatik güvenlik kontrollerinden sonra yapay zekâ sağlayıcısına gönderilebilir. Kişisel veya hassas bilgilerini yazma."

Diyalog ayrıca şunları söyler:

- Sağlayıcının adı (Google, Gemini).
- Google'ın kötüye kullanımı önlemek için metni bir süre saklayabileceği ve yetkili çalışanların inceleyebileceği (ADR 0022 §4.3).
- Ayarın her zaman kapatılabileceği.

Kesin metinler F grubunda ARB'ye yazılır ve docs/09 ile eşlenir.

### 4. Yaş sunucuya gitmez; kapı istemcide, ikinci anahtar sunucuda

- Yaş, ad, seviye ve profil anahtarı **sunucuya gönderilmez.** İstek yalnız izin listesindeki alanları taşır (ADR 0024 §1, sözleşme testi).
- Kapı istemcide uygulanır: 18 altında `LlmIntentParser` sunucuyu **hiç çağırmaz** (politika ve widget testleri).
- Sunucu `policy()` ucuyla ikinci anahtarı tutar: açık mı, izinli kitle (`adults18` sabiti), güncel bilgilendirme sürümü, sağlayıcının görünen adı, güncel katalog sürümü. İstemci kendi kuralıyla sunucunun politikasından **dar olanı** uygular.
- **Yaş, sağlayıcıya hiçbir koşulda gönderilmez.**

### 5. Sunucu tarafında yaş doğrulaması B1'e kadar yok: geliştirici erişim belirteci

`policy()` yalnız genel bir kapatma anahtarıdır. İsteği yapan profilin yetişkin olduğunu **doğrulamaz**. Değiştirilmiş bir istemci uca doğrudan çağrı yapabilir. Bu yüzden:

- **B5'te uç nokta yalnız kontrollü geliştirme ortamında açılır.**
- `AssistantEndpoint`, sunucu yapılandırmasındaki `ASSISTANT_DEV_ACCESS_TOKEN` ile eşleşen bir istek başlığı ister. Karşılaştırma **sabit zamanlıdır**.
- Belirteç istemciye yalnız **debug yapısında** `--dart-define` ile verilir. Depoda, ARB'de, logda yoktur.
- Belirteç sunucuda tanımlı değilse uç `disabled` döner.
- **Staging ve production'da bu yol yoktur.** `ASSISTANT_DEV_ACCESS_TOKEN` staging **ya da** production yapılandırmasında tanımlıysa sunucu **başlamaz** (kullanıcı kararı 2026-12-19; yapılandırma doğrulaması, test edilir). Bu ortamlarda uç nokta B1'deki yetkilendirme gelene kadar kapalıdır; ayrıca ADR 0022 §6 yayın engeli `gemini` sağlayıcısını production'da başlatmaz.
- **Geliştirme erişim mekanizması gerçek kullanıcı kimlik doğrulaması sayılmaz.** Belirteç, isteği kimin ve hangi profille yaptığını, profilin yetişkin olup olmadığını kanıtlamaz; yalnız kontrollü geliştirme ortamını dışarıya kapatır. Yaş kapısı yine istemcidedir (§4) ve gerçek kullanıcı trafiği için B1 şartı (aşağıda) yerinde durur.

**B1 şartı (gerçek trafikten önce zorunlu):**

- Sunucu tarafında hesap ve profil yetkilendirmesi kurulur.
- Sunucunun yetişkin profili doğrulayabilmesi için gereken **en az yetki bilgisi** ayrıca tasarlanır. Öneri: imzalı bir "yetişkin" yetkisi. Doğum tarihi ya da yaş değil.
- Bu iş sonraya kalan işler arasındadır.

### 6. Sağlayıcının yaş koşuluyla ilişkisi

Bu kapı profil düzeyindedir. Google'ın koşulları ise **uygulamaya** bakar: 18 yaş altının erişmesi muhtemel bir uygulamada kullanım yasaktır. İlim Yolu 4 yaştan yetişkine herkes içindir. Bu yüzden 18+ kapısı **gerekli ama yeterli değildir.** Canlı Gemini kullanımı ADR 0022 §6'daki yayın engeline bağlıdır (Google'dan yazılı uygunluk ya da farklı sağlayıcı).

18+ kapısı, sağlayıcı değişse de geçerli kalır. Çocuk ve genç profillerinde üçüncü taraf yapay zekâ kullanılmaması ürün kararıdır, yalnız Google koşulunun sonucu değildir.

### 7. B6'ya etkisi (yapay zekâ avatarı)

- 18 altındaki profiller avatarı **elle seçer** (Dal 1'deki hazır parça seçimi). **Yapay zekâ avatarı yoktur.**
- B6'nın yapay zekâ avatarı yalnız 18+ profillerde, aynı kapı (varsayılan kapalı, bilgilendirme, açık onay) ve aynı sağlayıcı kurallarıyla düşünülebilir. Sağlayıcı Gemini olursa ADR 0022 §6 yayın engeli B6 için de geçerlidir.
- Proje ilkeleri kullanıcı tarafından düzeltildi (2026-12-19: "18 yaş ve üstü; 18 altı YZ kullanmaz, ADR 0023"). ADR 0008 B5 belge görevinde 18'e çekildi. B6 kapsamı bu karara göre güncellenir ("Sonraya kalanlar").

### 8. "Yanlış anladı" bildirimi

"Yanlış anladı" bir kullanıcı deneyimi geri bildirimidir. Bildirimde kullanıcı metni yoktur (ADR 0024 §7). Önceki belgelerdeki "Google Play yapay zekâ içerik politikasındaki uygulama içi bildirim şartını karşılar" iddiası bu kayıtla **kaldırılır**. Mağaza uyumu B7'de ayrıca değerlendirilir **[DANIŞMAN]**.

### 9. Çocuk işareti (2026-12-20)

Kullanıcı kararı (2026-12-20). 18+ kapısı profil yaşına bakar; ama yetişkin profilde çevrimiçi anlama açıkken bir çocuk da yazabilir ("8 yaşındayım, imandan 10 soru sor"). Önceden temizleyici yaş ifadesini silip kalan metni gönderiyordu; bu "18 altı YZ kullanmaz" kuralıyla çelişir.

**Kural:**

- Komutta **çocuk işareti** varsa istek sunucuya **hiç gitmez**: politika çağrısı dahil hiçbir ağ çağrısı yapılmaz. Sonuç, `LlmIntentParser`'ın öteki `ok` dışı durumlarında olduğu gibi `RuleBasedIntentParser` sonucunun **birebir** aynısıdır. Kural reddi (fetva vb.) de aynen kalır.
- Kartın altında kısa bir not gösterilir: "Bu istek cihazında anlaşıldı. Çocuklar için ayrı bir profil açabilirsin." (Modern: "Bu istek cihazınızda anlaşıldı. Çocuklar için ayrı bir profil açabilirsiniz."). Not **her** çocuk işaretli istekte çıkar; yalnız yerel kapı açıkken (yetişkin profil ve onay) gösterilir, çünkü kapı kapalıyken zaten hiçbir şey gönderilmez. Metin Dal 1 ARB'sindedir (`assistantChildSignalNote`, `assistantChildSignalNoteFormal`).
- **Ayar açık kalır. Hiçbir şey kaydedilmez:** sayaç, log, profil işareti, sunucu bildirimi yok. Bir sonraki işaretsiz istek her zamanki gibi çalışır.

**Çocuk işareti sayılanlar** (yalnız kişinin **kendisinden** söz eden ifadeler):

- Birinci tekil (ve çoğul) şahıs yaş ifadesi + 1–17 arası değer: "8 yaşındayım", "ben on iki yaşındayım", "yaşım 9", "9 yaşımdayım", "on yedi yaşındayım", "biz 10 yaşındayız", bitişik "8yaşındayım". Rakam ve Türkçe sayı sözcükleri ("bir" … "on yedi", bitişik "onyedi"). **18 ve üstü** ("18 yaşındayım", "25 yaşındayım") çocuk işareti değildir: yaş silinir, kalan metin gider (önceki davranış).
- Birinci şahıs okul/sınıf ifadeleri ve ek çeşitlemeleri: "3. sınıftayım", "sınıftayım", "sınıfım", "sınıfımda(ki)", "sınıfımız", "okulum", "okulumda(ki)", "okulumuz", "öğretmenim", "öğretmenimiz", "öğretmenimle"; ayrıca "ilkokuldayım", "ortaokuldayım", "anaokulundayım", "lisedeyim" ve okul seviyesiyle birlikte öğrenci sözcüğü ("5. sınıf öğrencisiyim", "lise öğrencisiyim"). Metinde "üniversite", "fakülte" ya da "yüksek lisans" geçiyorsa okul/sınıf ifadesi çocuk işareti sayılmaz (yine silinir).

**Sayılmayanlar** (önceki davranış aynen): üçüncü şahıs ("oğlum 8 yaşında", "8 yaşındaki çocuk için", "kızım 3. sınıfta"), birinci şahıs olmayan seviye istekleri ("3. sınıf için 10 soru", "ilkokul seviyesinde sorular"), sayısız ifadeler ("yaşım küçük"), okul seviyesi olmadan öğrenci sözcüğü ("ilahiyat öğrencisiyim").

Türkçe harf katlama Dal 1'in `normalizeForSearch` işleviyle yapılır (i/İ, ı/I, şapkalı harfler); metin önce sunucuyla aynı kuralla normalleştirilir (`normalizeAssistantText`). Büyük harf ("8 YAŞINDAYIM") ve biçim karakteriyle bölünmüş yazım da yakalanır.

**Uygulama:**

- İstemci: `hasChildSignal` (`ilim_online_data`); `PiiScrubber` bunu temizlikten ve öteki engellerden **önce** denetler ve `ScrubBlockReason.childSignal` döndürür (sonuç türü eşleşen parçayı taşımaz). `LlmIntentParser` işareti yerel kapıdan hemen sonra görür; kural reddinde de not için yerel kapıya bakar (ağ yok).
- Dal 1 not kanalı (yalnız ekleme, ADR 0009 eki): `module_api.dart` üzerinden `AssistantNote` (`childSignal`), `NotedParseResult` ve isteğe bağlı `NoteAwareIntentParser` arayüzü. Rehber denetleyicisi ayrıştırıcı bu arayüzü uyguluyorsa `parseWithNotes`'u çağırır; notlar kart durumunda (`AssistantView.notes`) taşınır ve kartın altında gösterilir. `IntentParser`, `QuizIntent` ve `IntentValidator` değişmedi; modül yokken görünüm ve mevcut golden'lar aynıdır.
- Sunucu ikinci savunmadır: `ServerPiiGuard` birinci şahıs yaş ifadesini (her değerde, bitişik yazım dahil) ve birinci şahıs okul/sınıf ifadelerini zaten kişisel bilgi sayar ve sağlayıcıya göndermeden `rejectedPii` döner; ek çeşitlemeleri ("okulumdaki", "öğretmenimle", "ilkokuldayım") bu kayıtla eklendi. Sözleşme değişmedi.
- Ölçüm aracı (`niyet_olcum`) engeli `istemci:childSignal` olarak sayar; birleşik sonuç kural sonucudur.

**Mutlak güvence değildir.** Çocuk işareti kalıp tabanlıdır: kendini başka sözlerle anlatan ya da yaş/okul söylemeyen bir çocuğu tanımaz; "öğretmenim" diyen bir yetişkin öğretmen gibi yanlış pozitifler de olur (istek yalnız cihazda anlaşılır). Asıl kapı profil yaşıdır (§1); çocuklar için ayrı profil önerilir.

#### Ek (B6, 2026-12-22): çocuk işareti politikası sürüm 2 ve "öğretmenim" düzeltmesi

Yukarıdaki sürüm 1 listeleri bu ekle değişti ([ADR 0027](0027-yapay-zeka-avatari.md)). Kural artık tek kaynaktadır: `ilim_core` `hasAvatarChildSignal` (`kChildSignalPolicyVersion = 2`); Akıllı Rehber istemcisi (`hasChildSignal`), `ServerPiiGuard` ve avatar korumaları aynı işlevi çağırır.

- **İşaret sayılanlar:** birinci şahıs 1–17 yaş ("ben 12 yaşında", "12 yaşında bir kızım" biçimleri dahil), "ilkokuldayım", "ortaokuldayım", "anaokulundayım", birinci şahısla söylenen 1–12. sınıf öğrenciliği ("3. sınıf öğrencisiyim").
- **Artık işaret sayılmayanlar:** "öğretmenim", "öğretmenimiz" (meslek), tek başına "3. sınıftayım", "sınıfım", "okulum", "lisedeyim".
- **Yükseköğretim istisnası** yalnız sınıf ifadesinin yakınındaki bağlam için geçerlidir (aynı cümlecik ya da kendini anlatan bir önceki cümlecik); üniversite sınavı hazırlığı ve bir yakına ait bağlam istisna değildir.
- **Öğretmen adı:** "öğretmenim Ahmet" biçiminde ardından gelen ad üçüncü kişinin verisidir (`TeacherName`); istemci adı siler, sunucu reddeder. Ad yaygın ad sözlüğünden tanınır; kaçırma olabilir.
- **B5'e etkisi:** işaret olmaktan çıkan okul sözcükleri Akıllı Rehber istemcisinde gönderilen metinden yine silinir (veri en aza indirme), ama istek artık cihazda bırakılmaz. Sunucunun varsayılan koruması "okulum", "sınıfım", "öğrenciyim" sözcüklerini reddetmeyi sürdürür; "öğretmenim", "3. sınıftayım" ve "lisedeyim" reddedilmez. Sürüm 1 ile alınmış ölçümlerle karşılaştırırken politika sürümü yazılır.

## Sonuçlar

- `online_assist_policy` (istemci) yalnız `age >= 18` ve sunucu politikası birlikte izin verirse çağrıya izin verir. Yaşı bilinmeyen profil kapalıdır.
- Ayarlar ekranındaki "Çevrimiçi anlama" bölümü 18 altında hiç görünmez ya da kilitli bilgi gösterir. Widget ve golden testleri 3 tema × metin ölçeği 1.0 ve 1.6 ile yazılır.
- docs/08, docs/09 ile aşama dosyasının 4. maddesi (bilgilendirme metni) bu kayda göre güncellenir. Aşama dosyası değiştirilmez; düzeltme önerisi rapora yazılır.
- Mağaza kategorisi kararı (B7) bu kapıyla ve ADR 0022 §6 yayın engeliyle birlikte verilir **[DANIŞMAN]**.

## İzleme

- [ ] B5: politika, depo ve uç nokta testleri (18 altında çağrı yok; belirteç yoksa `disabled`; staging ya da production'da belirteç tanımlıysa sunucu başlamaz).
- [ ] B1: sunucu tarafı hesap ve profil yetkilendirmesi; en az yetkili "yetişkin" yetkisi.
- [ ] B6: kapsam "18 altı elle avatar" kararına göre güncellenir.
- [ ] B7: mağaza kategorisi, Apple 5.1.2(i) onayı, Google uygunluğu ya da sağlayıcı kararı.
