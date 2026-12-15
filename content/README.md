# İçerik (soru bankası)

Bu klasör uygulamanın **içeriğidir**; kodla aynı depoda durur ama kod aşamalarından bağımsız ilerler. İçerik ekibi (soru yazan öğrenci + editör + danışman hoca) burada çalışır.

```
content/
├── schema/
│   ├── soru.schema.json      # soru kaydının biçimi (JSON Schema 2020-12)
│   ├── konu-agaci.yaml       # gruplar, alt konular, kimlikler, önekler, anahtar kelimeler
│   └── niyet.schema.json     # Akıllı Rehber niyet çıktısı, şema v3 (Dal 1 kural tabanlı ve Dal 2 yapay zekâ aynı şemayı kullanır)
├── sorular/
│   ├── ornek-taslak.yaml     # 23 örnek TASLAK soru (Claude yazdı, onay bekliyor)
│   └── <konu>.yaml           # ekibin yazdığı sorular (ör. ilmihal-namaz.yaml)
├── takma-ad/                 # Dal 2 küresel sıralama takma adları (taslak listeler)
└── yz-degerlendirme/         # Akıllı Rehber değerlendirme setleri (geliştirme + kabul; A3 kural testleri ve B5 yapay zekâ ölçümü)
```

## Soru yazma adımları

1. Konu kimliğini `schema/konu-agaci.yaml`'dan seç (ör. `ilmihal.namaz`). Yeni bir alt konu gerekiyorsa önce ekipte karar verin; kimlikler sonradan değişmez.
2. İlgili dosyaya kaydı ekle. Kimlik `önek-0001` biçimindedir ve bir kez kullanıldıysa (silinse bile) tekrar kullanılmaz.
3. `durum: taslak`, `yazar: <adın>`, `surum: 1`.
4. Kaynak yaz: eser, mümkünse cilt/sayfa veya bölüm. Hadis içeriyorsa `hadis` alanı **zorunludur** (`docs/05-hadis-rehberi.md`).
5. Kontrol et: `dart run tools/icerik_cli/bin/icerik_cli.dart validate`.
6. Değişikliği bir dal (branch) ve birleştirme isteğiyle (PR) gönder; açıklamaya "içerik" etiketi koy.

## Onay akışı

| Durum | Kim | Ne kontrol edilir |
|---|---|---|
| `taslak` | Yazar | Şema, kaynak, dil |
| `inceleme` | Editör (ekipten biri) | Dil ve seviye uygunluğu, çeldiriciler, yazım; `icerik-denetcisi` alt ajanının raporu |
| `onayli` | Danışman hoca/uzman | Dini doğruluk, kaynak, hadis derecesi; `onaylayan` ve `onay_tarihi` yazılır |
| `geri_cekildi` | Editör | Yayından sonra hata bulunursa; sonraki pakette çıkar, kimlik korunur |

Kural: Uygulama paketine yalnızca `onayli` sorular girer. Claude veya yapay zekâ yalnızca `taslak` önerir.

`validate` ayrıca şunları denetler:

- **HATA:** soru, şık, açıklama, sade açıklama (yazılmışsa), kaynak eseri, yazar, onaylayan, hadis ve ayet künyesi alanlarından biri boş (yalnız boşluk); künyede yer tutucu (`-`, `?`): hadis `eser`, `numaralandirma`, `degerlendiren`, `tercume_kaynagi` ve ayet `sure`, `meal_kaynagi` en az iki harf, hadis `numara` ve `ayet` en az bir rakam içermeli; yalnız boşluk veya büyük/küçük harfle ayrılan iki şık; aynı metin ve şıklara sahip iki `onayli` soru; `content/sorular` içinde hiç soru dosyası olmaması.
- **UYARI:** aynı soru metninin ikinci kez yazılması; Fidan için 12, Filiz için 20 kelimeyi aşan soru; `content/sorular` içinde uzantısı `.yaml` / `.yml` olmayan dosya (okunmaz).

`onayli` bir sorunun hiçbir metin alanında (kaynak notu ve inceleme notu dahil) "DOĞRULANACAK" kalamaz: `validate` hata verir ve paket üretilmez. Not, doğrulama yapılıp silinmeden soru onaylanmaz. `taslak` ve `inceleme` kayıtları bu kuraldan etkilenmez.

## Araç komutları

Depo kökünden, `dart run tools/icerik_cli/bin/icerik_cli.dart <komut>`:

| Komut | Ne yapar |
|---|---|
| `validate` | Soru dosyalarını, konu ağacını ve değerlendirme setini doğrular. `HATA` paketlemeyi durdurur, `UYARI` durdurmaz. |
| `stats` | Konu × seviye × zorluk dağılımını gösterir. |
| `build` | Yayın paketi (`content.db`, `manifest.json`): yalnızca `onayli`. Çıktı: `tools/icerik_cli/out`. |
| `build --include-drafts --out apps/ilim_yolu/assets/content` | Geliştirme paketi: `taslak` ve `inceleme` de girer; yalnızca debug ve profile yapılarında açılır. |

`build` ayrıca `--pack-version` ve `--created-at` alır. Paket biçimi: `docs/adr/0013-content-db-sozlesmesi.md`.

## Yazım ölçütleri (özet)

- Tek doğru cevap; "hepsi/hiçbiri" yok.
- Fidan (4–6): en çok 12 kelime, 2–3 şık. Filiz (7–10): en çok 20 kelime.
- Mezhep farkı olan fıkıh sorularında Hanefî görüş esas alınır ve soruda belirtilir. Tartışmalı konular yarışmaya alınmaz.
- Çeldiriciler makul olsun; alay eden, korkutan veya başka bir dini bilgiyi çarpıtan şık yok.
- Açıklama 1–3 cümle, öğretici ve yargılamayan bir dil.
- Ayrıntı: `.claude/skills/icerik-yazimi/SKILL.md`, `docs/04-icerik-ve-soru-bankasi.md`.

## Örnek taslaklar hakkında

`sorular/ornek-taslak.yaml` tasarım prototiplerindeki 10 soruyu ve 13 ek örneği içerir. Prototipteki iki soru düzeltildi (abdest sorusuna mezhep eklendi; "ilk sure" ifadesi netleştirildi). Hadis metinleri ezberden yazılmıştır: onaylı tercümeden birebir alınmadan `onayli` yapılmamalıdır. `hadis-0001`–`hadis-0005` kayıtlarında "DOĞRULANACAK" notu vardır. **`hadis-0006` kaydında bu not yoktur**, bu yüzden yukarıdaki denetim onu durdurmaz; şıklarındaki hadis metinleri, künyesi ve baskı bilgisi doğrulanmadan onaylanmamalıdır.
