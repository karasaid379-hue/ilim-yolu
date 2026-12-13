# İçerik (soru bankası)

Bu klasör uygulamanın **içeriğidir**; kodla aynı depoda durur ama kod aşamalarından bağımsız ilerler. İçerik ekibi (soru yazan öğrenci + editör + danışman hoca) burada çalışır.

```
content/
├── schema/
│   ├── soru.schema.json      # soru kaydının biçimi (JSON Schema 2020-12)
│   ├── konu-agaci.yaml       # gruplar, alt konular, kimlikler, önekler, anahtar kelimeler
│   └── niyet.schema.json     # Akıllı Rehber niyet çıktısı, şema v2 (Dal 1 kural tabanlı ve Dal 2 yapay zekâ aynı şemayı kullanır)
├── sorular/
│   ├── ornek-taslak.yaml     # 23 örnek TASLAK soru (Claude yazdı, onay bekliyor)
│   └── <konu>.yaml           # ekibin yazdığı sorular (ör. ilmihal-namaz.yaml)
├── takma-ad/                 # Dal 2 küresel sıralama takma adları (taslak listeler)
└── yz-degerlendirme/         # Akıllı Rehber değerlendirme seti (tohum örnekler; A3 kural testleri ve B5 yapay zekâ ölçümü)
```

## Soru yazma adımları

1. Konu kimliğini `schema/konu-agaci.yaml`'dan seç (ör. `ilmihal.namaz`). Yeni bir alt konu gerekiyorsa önce ekipte karar verin; kimlikler sonradan değişmez.
2. İlgili dosyaya kaydı ekle. Kimlik `önek-0001` biçimindedir ve bir kez kullanıldıysa (silinse bile) tekrar kullanılmaz.
3. `durum: taslak`, `yazar: <adın>`, `surum: 1`.
4. Kaynak yaz: eser, mümkünse cilt/sayfa veya bölüm. Hadis içeriyorsa `hadis` alanı **zorunludur** (`docs/05-hadis-rehberi.md`).
5. Kontrol et: `dart run tools/icerik_cli/bin/icerik_cli.dart validate` (A1 aşamasından sonra çalışır).
6. Değişikliği bir dal (branch) ve birleştirme isteğiyle (PR) gönder; açıklamaya "içerik" etiketi koy.

## Onay akışı

| Durum | Kim | Ne kontrol edilir |
|---|---|---|
| `taslak` | Yazar | Şema, kaynak, dil |
| `inceleme` | Editör (ekipten biri) | Dil ve seviye uygunluğu, çeldiriciler, yazım; `icerik-denetcisi` alt ajanının raporu |
| `onayli` | Danışman hoca/uzman | Dini doğruluk, kaynak, hadis derecesi; `onaylayan` ve `onay_tarihi` yazılır |
| `geri_cekildi` | Editör | Yayından sonra hata bulunursa; sonraki pakette çıkar, kimlik korunur |

Kural: Uygulama paketine yalnızca `onayli` sorular girer. Claude veya yapay zekâ yalnızca `taslak` önerir.

## Yazım ölçütleri (özet)

- Tek doğru cevap; "hepsi/hiçbiri" yok.
- Fidan (4–6): en çok 12 kelime, 2–3 şık. Filiz (7–10): en çok 20 kelime.
- Mezhep farkı olan fıkıh sorularında Hanefî görüş esas alınır ve soruda belirtilir. Tartışmalı konular yarışmaya alınmaz.
- Çeldiriciler makul olsun; alay eden, korkutan veya başka bir dini bilgiyi çarpıtan şık yok.
- Açıklama 1–3 cümle, öğretici ve yargılamayan bir dil.
- Ayrıntı: `.claude/skills/icerik-yazimi/SKILL.md`, `docs/04-icerik-ve-soru-bankasi.md`.

## Örnek taslaklar hakkında

`sorular/ornek-taslak.yaml` tasarım prototiplerindeki 10 soruyu ve 13 ek örneği içerir. Prototipteki iki soru düzeltildi (abdest sorusuna mezhep eklendi; "ilk sure" ifadesi netleştirildi). Hadis metinleri ezberden yazıldığı için hepsinde "DOĞRULANACAK" notu vardır: onaylı tercümeden birebir alınmadan `onayli` yapılmamalıdır.
