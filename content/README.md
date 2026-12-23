# İçerik (soru bankası)

Bu klasör uygulamanın **içeriğidir**; kodla aynı depoda durur ama kod aşamalarından bağımsız ilerler. İçerik ekibi (soru yazan öğrenci + editör + danışman hoca) burada çalışır.

```
content/
├── schema/
│   ├── soru.schema.json      # soru kaydının biçimi (JSON Schema 2020-12)
│   ├── konu-agaci.yaml       # gruplar, alt konular, kimlikler, önekler, anahtar kelimeler
│   └── niyet.schema.json     # Akıllı Rehber niyet çıktısı, şema v3 (Dal 1 kural tabanlı ve Dal 2 yapay zekâ aynı şemayı kullanır)
├── kaynaklar.yaml          # eser, yayınevi, baskı/çeviri, lisans, atıf (ADR 0028)
├── sorular/
│   ├── ornek-taslak.yaml     # 823 TASLAK soru (kaynak doğrulaması bekliyor)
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
| `inceleme` | Editör (ekipten biri) | Dil ve seviye uygunluğu, çeldiriciler, yazım; yapay zekâ destekli içerik denetiminin raporu |
| `onayli` | Danışman hoca/uzman | Dini doğruluk, kaynak, hadis derecesi; `onaylayan` ve `onay_tarihi` yazılır |
| `geri_cekildi` | Editör | Yayından sonra hata bulunursa; sonraki pakette çıkar, kimlik korunur |

Kural: Uygulama paketine yalnızca `onayli` sorular girer. Yapay zekâ yalnızca `taslak` önerir.

`validate` ayrıca şunları denetler:

- **HATA:** soru, şık, açıklama, sade açıklama (yazılmışsa), kaynak eseri, yazar, onaylayan, hadis ve ayet künyesi alanlarından biri boş (yalnız boşluk); künyede yer tutucu (`-`, `?`): hadis `eser`, `numaralandirma`, `degerlendiren`, `tercume_kaynagi` ve ayet `sure`, `meal_kaynagi` en az iki harf, hadis `numara` ve `ayet` en az bir rakam içermeli; yalnız boşluk veya büyük/küçük harfle ayrılan iki şık; aynı metin ve şıklara sahip iki `onayli` soru; `uydurma-egitimi` etiketli sorunun `fidan` ya da `filiz` seviyesinde olması; `content/sorular` içinde hiç soru dosyası olmaması.
- **UYARI:** aynı soru metninin ikinci kez yazılması; Fidan için 12, Filiz için 20 kelimeyi aşan soru; `content/sorular` içinde uzantısı `.yaml` / `.yml` olmayan dosya (okunmaz).

## Onaylı soru için ek zorunluluklar (ADR 0028)

- **Kaynağın yeri:** `kaynak` içinde `sayfa` ya da `bolum`; yoksa `hadis` ya da `ayet` künyesi.
- **Kaynak kaydı:** `kaynak[].eser`, `hadis.tercume_kaynagi` ve `ayet.meal_kaynagi` adları `kaynaklar.yaml` içinde olmalı ve o eserin hiçbir alanında "DOĞRULANACAK" kalmamalı. Bilinmeyen lisans, baskı ya da künye **uydurulmaz**.
- **Onaylayan:** yazardan başka bir insan; yapay zekâ olamaz. `onay_tarihi` gelecekte olamaz.
- **Yer tutucu ve notlar:** kaynak kaydında, `sayfa` ve `bolum` içinde yer tutucu (`bilinmiyor`, `-`, `<sayfa>` …) kabul edilmez; kaynak notunda `ekleyecek` / `eklenecek` / `yazılacak` kalamaz; `yayinevi` ve `baski` kaynak kaydıyla çelişemez.
- **Aynı metin:** iki onaylı soru, şıkları farklı olsa da aynı metni taşıyamaz (istisna: `benzerlik_istisnasi`).
- **Çok benzer soru:** aynı doğru cevaplı, çok yakın metinli iki soru taslakta uyarı, onaylıda hatadır. Bilerek benzer yazıldıysa:

  ```yaml
  benzerlik_istisnasi:
    - { id: namaz-0001, gerekce: "Neden iki ayrı soru olduğunu yazın." }
  ```

- **Bozuk metin (her durumda hata):** U+FFFD, yanlış kodlama (`Ã¼`), sıfır genişlikli boşluk ve yön denetim karakterleri, Arapça sunum biçimi harfler, taşıyıcısız hareke, NFC olmayan metin. Arapça klavyeyle yazılan şedde + üstün sırası doğru metindir ama NFC değildir; hata mesajındaki NFC hâlini kopyalayıp yapıştırın.

`onayli` bir sorunun hiçbir metin alanında (kaynak notu ve inceleme notu dahil) "DOĞRULANACAK" kalamaz: `validate` hata verir ve paket üretilmez. Not, doğrulama yapılıp silinmeden soru onaylanmaz. `taslak` ve `inceleme` kayıtları bu kuraldan etkilenmez.

## Araç komutları

Depo kökünden, `dart run tools/icerik_cli/bin/icerik_cli.dart <komut>`:

| Komut | Ne yapar |
|---|---|
| `validate` | Soru dosyalarını, konu ağacını ve değerlendirme setini doğrular. `HATA` paketlemeyi durdurur, `UYARI` durdurmaz. |
| `stats` | Konu × seviye × zorluk dağılımını gösterir. |
| `build` | Yayın paketi (`content.db`, `manifest.json`): yalnızca `onayli`. Çıktı: `tools/icerik_cli/out`. |
| `build --release` | Yayın eşiklerini de uygular (`docs/04`); biri eksikse paket üretilmez. |
| `verify-pack <klasör\|apk\|aab>` | Derleme çıktısındaki paketi özetleri yeniden hesaplayarak `content/` onaylılarıyla karşılaştırır; yayın eşiklerini paketin içinden sayar (kapatılamaz, `--deneme` çıktısı geçmez). |
| `build --include-drafts --out apps/ilim_yolu/assets/content` | Geliştirme paketi: `taslak` ve `inceleme` de girer; yalnızca debug ve profile yapılarında açılır. |

`build` ayrıca `--pack-version` ve `--created-at` alır. Paket biçimi: `docs/adr/0013-content-db-sozlesmesi.md`.

## Yazım ölçütleri (özet)

- Tek doğru cevap; "hepsi/hiçbiri" yok.
- Fidan (4–6): en çok 12 kelime, 2–3 şık. Filiz (7–10): en çok 20 kelime.
- Mezhep farkı olan fıkıh sorularında Hanefî görüş esas alınır ve soruda belirtilir. Tartışmalı konular yarışmaya alınmaz.
- Çeldiriciler makul olsun; alay eden, korkutan veya başka bir dini bilgiyi çarpıtan şık yok.
- Açıklama 1–3 cümle, öğretici ve yargılamayan bir dil.
- Ayrıntı: `docs/04-icerik-ve-soru-bankasi.md`.

## Örnek taslaklar hakkında

`sorular/ornek-taslak.yaml` 823 taslak soru içerir (2026-12-22): tasarım prototiplerindeki 10 soru, 13 ek örnek ve sonradan eklenen 800 soru. Prototipteki iki soru düzeltildi (abdest sorusuna mezhep eklendi; "ilk sure" ifadesi netleştirildi). Hadis metinleri ezberden yazılmıştır: onaylı tercümeden birebir alınmadan `onayli` yapılmamalıdır. Hadis alanı olan 206 kaydın 205'inde "DOĞRULANACAK" notu vardır. **`hadis-0006` kaydında bu not yoktur.** Bugün onaylı yapılırsa kaynak notundaki "ekleyecek" ifadesi ve kaynak kaydı denetimi onu durdurur ("Yok (…)" tercüme kaynağı için kayıt istenmez); ancak araç şıklardaki hadis metinlerini doğrulamaz. Metinler, künye ve baskı bilgisi doğrulanmadan onaylanmamalıdır.
