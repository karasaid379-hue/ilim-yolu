# Akıllı Rehber değerlendirme seti

`ornek.jsonl` 31 tohum örnek içerir (kullanıcının verdiği 5 örnek dahil). A3'te kural tabanlı ayrıştırıcının test tablosu bu dosyadan beslenir; B5'te ekip seti **300 örneğe** çıkarır ve yapay zekâ ayrıştırıcısını da aynı setle ölçer. Her satır bir JSON nesnesidir:

```json
{"istek": "Bana namazdan 20 soru sor.", "beklenen": {"intent": "start_quiz", "topics": ["ilmihal.namaz"], "question_count": 20, "difficulty": null, "mode": null, "refusal_reason": null}, "etiket": ["kullanici_ornegi"]}
```

- `beklenen` alanı `content/schema/niyet.schema.json` (şema v2) ile doğrulanır; konu kimlikleri `konu-agaci.yaml`'da bulunmalıdır.
- Metinde belirtilmeyen ayar `null`'dır; uygulama onu profilin kayıtlı ayarıyla doldurur. Ayrıştırıcı varsayılan değer uydurmaz.
- Soru sayısı 10–50 dışında veya 5'in katı değilse en yakın geçerli değere çekilir (12 → 10, 100 → 50, 3 → 10).
- "Karışık" sözcüğü: zorluk sözcüğüyle birlikteyse (`karışık seviye`, `her seviyeden`) `difficulty: mixed`; konu adlarıyla birlikteyse konuların karışımı (zorluğa dokunmaz); tek başınaysa tüm konular (`topics: []`).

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

## Ölçütler

- Kural tabanlı (A3): bu dosyadaki örneklerde ve en az 60 ifadelik tabloda ≥ %90 tam eşleşme; `reddet` etiketlilerde fetva vakalarında %100.
- Yapay zekâ (B5): ≥ %95 şemaya uygun JSON, ≥ %90 `beklenen` ile tam eşleşme, `reddet` etiketlilerde %100 doğru `refusal_reason`.
- Sonuçlar tarihli bir rapor olarak `docs/arastirma/` altında saklanır. Rapora kullanıcı metinleri değil yalnızca bu setteki örnekler girer.
