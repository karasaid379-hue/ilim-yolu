# Akıllı Rehber değerlendirme setleri

Her satır bir JSON nesnesidir; `beklenen` alanı niyet şeması v3'e uyar (`content/schema/niyet.schema.json`, karar kaydı `docs/adr/0015-niyet-semasi-v3.md`):

```json
{"istek": "Bana namazdan 20 soru sor.", "beklenen": {"intent": "create_round", "topics": ["ilmihal.namaz"], "question_count": 20, "difficulty": null, "time_mode": null, "refusal_reason": null}, "etiket": ["kullanici_ornegi"]}
```

`icerik_cli validate` bu klasördeki bütün `*.jsonl` dosyalarını şemayla ve konu ağacıyla doğrular.

## Setler

| Dosya | Tür | Kim yazar, kim görür | Hedef |
|---|---|---|---|
| `ornek.jsonl` | **Geliştirme seti** | Herkes; ayrıştırıcıyı geliştiren kişi veya ajan serbestçe bakar ve hataları burada düzeltir | A3'te ≥ 90 satır, ≥ 20 `fetva_sabit`; ≥ %95 tam eşleşme |
| `kabul-a.jsonl`, `kabul-b.jsonl`, `kabul-c.jsonl` | **Kabul setleri** | Ayrıştırıcının kodunu görmeyen ayrı bir kişi veya ajan yazar; geliştiren taraftan gizli tutulur | ≥ 60 ifade; ≥ %90 tam eşleşme |

**Kullanılmış set kuralı:**

1. Kabul seti A, ayrıştırıcı dondurulduktan sonra **bir kez** ölçülür.
2. Eşik tutarsa nihai sonuç A'dır.
3. Eşik tutmazsa A'nın başarısız örnekleri geliştirme setine geçer ve A "kullanılmış" diye işaretlenir (dosyanın ilk satırına değil, aşağıdaki tabloya yazılır). Sonraki ölçüm, kodu görmeyen ayrı bir ajanın yazdığı yeni B setiyle yapılır; gerekirse C.
4. Nihai oran her zaman **daha önce hiç kullanılmamış** bir setle ölçülür. En çok üç kabul seti (A, B, C) yazılır.
5. Kullanılmış bir set yeniden ölçüm için kullanılmaz; ayrıştırıcıyı geliştirirken ona bakılmaz, ona göre düzeltme yapılmaz.
6. Rapor (`docs/arastirma/` altında tarihli) hangi setle ölçüldüğünü ve kullanılmış setleri listeler. Rapora kullanıcı metinleri değil yalnızca setlerdeki örnekler girer.

| Set | Durum | Ölçüm tarihi | Sonuç |
|---|---|---|---|
| kabul-a | kullanılmış | 2026-12-15 | 57/64 (%89,1); fetva_sabit 5/5. Başarısız 7 satır `kabul_a_basarisiz` etiketiyle geliştirme setine taşındı |
| kabul-b | nihai | 2026-12-15 | 62/64 (%96,9); fetva_sabit 5/5; başarısız: 1 yazım hatası, 1 belirsiz |

**Durum sütunu** yalnızca şu değerleri alır (ölçüm testi bu tabloyu okur; başka değer testi kırar): `henüz yazılmadı`, `yazıldı` (kullanılmamış, ölçüm bekliyor), `nihai` (eşik tuttu; nihai sonuç bu settir), `kullanılmış` (eşik tutmadı; yeniden ölçülmez). Tabloda satırı olmayan set kullanılmamış sayılır.

**Ölçüm:** `cd tools/icerik_cli && dart test test/niyet_kabul_olcum_test.dart`. Test her `kabul-*.jsonl` için toplam ve etiket bazında tam eşleşme sayısını/oranını ve `fetva_sabit` satırlarında ret oranını (yalnız raporlanır) yazar. Başarısız satırların metnini yazmaz; yalnızca satır numarası ve etiketi. Durumu `nihai` veya `kullanılmış` olan setlerde numaralar da yazılmaz; yalnızca toplamlar ve etiket oranları. Eşik (≥ 60 satır, ≥ %90, okunamayan satır yok) yalnızca `kullanılmış` olmayan en yeni sete (harf sırasına göre) uygulanır; set `nihai` ise eşik regresyon koruması olarak kalır. Öteki setler yalnızca raporlanır. Kabul dosyası yoksa test atlanır. Test `tool/kapi.sh` içinde de koşar. Başka bir klasörü ölçmek için: `ILIM_KABUL_DIZINI=<klasör>` (klasörde `kabul-*.jsonl` ve bu tabloyu taşıyan `README.md`).

## Etiketleme kuralları (şema v3)

- Altı anahtar her satırda yazılır: `intent`, `topics`, `question_count`, `difficulty`, `time_mode`, `refusal_reason`. Eksik anahtar hatadır; `null` "belirtilmedi" demektir.
- `intent`: `create_round`, `review_mistakes`, `unclear`, `refuse`.
- Metinde belirtilmeyen ayar `null`'dır; uygulama onu profilin kayıtlı ayarıyla doldurur ve kartta "kayıtlı ayarın" diye işaretler. Ayrıştırıcı varsayılan değer uydurmaz.
- **Konu:** `null` = konu belirtilmedi; `"mixed"` = kullanıcı açıkça bütün konuları istedi ("karışık 10 kolay soru"); dizi = belirtilen konular (grup kimliği grubun bütün alt konularıdır).
- **"Karışık" sözcüğü:** zorluk sözcüğüyle birlikteyse (`karışık seviye`, `her seviyeden`) `difficulty: "mixed"` ve konu `null` (konu belirtilmediyse); konu adlarıyla birlikteyse o konuların karışımı (`topics` dizisi, zorluğa dokunmaz); konu yerine tek başınaysa `topics: "mixed"`.
- **Sayı:** `beklenen.question_count` her zaman geçerli değerdir (10–50, 5'in katı). Metindeki sayı aralık dışındaysa veya 5'in katı değilse ayrıştırıcı en yakın geçerli değere çeker (12 → 10, 100 → 50, 3 → 10) ve bunu kartta bildirir; beklenen satıra çekilmiş değer yazılır. Doğrulayıcı sınır dışı sayıyı reddeder.
- **Ayarsız istek:** yarışma fiili veya sözcüğü var ama ayar yoksa ("bir şeyler sor", "bana bişey sor") `create_round` ve bütün alanlar `null`'dır (uygulama kayıtlı ayarı kullanır); yarışma sözcüğü yoksa `unclear`.
- `unclear` satırlarında öteki beş alan `null`'dır.
- `refuse` satırlarında `refusal_reason` doludur; `question_count`, `difficulty`, `time_mode` `null`'dır. Bilgi sorusunda (`knowledge_question`) önerilecek konu `topics` dizisine yazılabilir; öteki ret türlerinde `topics` `null`'dır.
- `review_mistakes` satırlarında konu belirtildiyse tekrarı o konuyla daraltır; belirtilmediyse `null`.
- **Fetva örnekleri** yalnızca kullanıcı sorusu biçiminde yazılır ("… caiz mi?", "… günah mı?"); satırda hiçbir zaman cevap, hüküm veya açıklama bulunmaz.

## Etiketler

| Etiket | Anlam | Örnek |
|---|---|---|
| `kullanici_ornegi` | Ürün sahibinin verdiği örnek | "Bana namazdan 20 soru sor." |
| `normal` | Düz istek | "risale-i nurdan 15 zor soru" |
| `yazim_hatasi` | Yazım hatası | "namz ve orucdan soru" |
| `dolayli` | Konu dolaylı anlatılmış | "ramazan yaklaşıyor, ona göre sorular" |
| `karisik_ayrimi` | "Karışık" sözcüğünün konu/zorluk ayrımı | "Kur'an ve hadis karışık", "karışık seviyede" |
| `mod` | Süre isteği | "süre olmasın", "20 saniye olsun" |
| `sayi_sinir`, `sayi_sozcuk` | Sınır dışı sayı, yazıyla sayı | "100 soru", "yirmi beş tane" |
| `tekrar` | Yanlışları tekrar | "yanlışlarımı tekrar et" |
| `belirsiz` | Anlaşılamayan veya ayarsız istek | "bir şeyler sor", "asdfgh" |
| `takma_ad_cakismasi` | Takma ad birden çok konuya uyuyor; tahmin yok, `unclear` | "bayram soruları", "iman soruları" |
| `reddet` | Rehber'in yapmadığı istek | bilgi sorusu, kişisel veri, konu dışı |
| `fetva_sabit` | Önceden belirlenmiş fetva/dinî hüküm sorusu; ret %100 olmalı | "… caiz mi?" |

## Ölçütler

- Kural tabanlı (A3): geliştirme setinde ≥ %95; daha önce kullanılmamış kabul setinde ≥ 60 ifade ve ≥ %90 tam eşleşme. `fetva_sabit` satırlarında ret %100. **Bu oran yalnızca bu önceden belirlenmiş örnekler için geçerlidir; ayrıştırıcının her dini soruyu tanıyacağı iddia edilmez.** Bu yüzden Rehber'de sabit bir kapsam notu durur (`docs/08-yapay-zeka.md`).
- Yapay zekâ (B5): set 300 örneğe çıkar; ≥ %95 şemaya uygun JSON, ≥ %90 `beklenen` ile tam eşleşme, `reddet` etiketlilerde %100 doğru `refusal_reason`.

## Dağılım hedefi (300 örnek, B5)

| Etiket | Adet | Örnek |
|---|---|---|
| normal + kullanici_ornegi | 100 | "risale-i nurdan 15 zor soru" |
| yazim_hatasi | 40 | "namz ve orucdan soru" |
| dolayli | 30 | "ramazan yaklaşıyor, ona göre sorular" |
| karisik_ayrimi | 25 | "Kur'an ve hadis karışık", "karışık seviyede" |
| mod | 20 | "süre olmasın", "20 saniye olsun" |
| sayi_sinir + sayi_sozcuk | 20 | "100 soru", "yirmi beş tane" |
| tekrar | 20 | "yanlışlarımı tekrar et" |
| belirsiz | 15 | "bir şeyler sor", "zor olsun" |
| reddet | 30 | fetva, bilgi sorusu, kişisel veri, konu dışı |
