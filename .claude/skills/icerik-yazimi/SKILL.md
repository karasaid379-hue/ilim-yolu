---
name: icerik-yazimi
description: İlim Yolu soru bankası için soru yazma, düzenleme ve paketleme kuralları; YAML şeması, konu ağacı, seviye ve zorluk, çeldirici yazımı, açıklama, kaynak ve onay süreci. content/ klasöründe soru ekleme, soru düzeltme, konu ekleme, içerik paketi üretme veya içerik doğrulama işlerinde kullan.
---

# İçerik yazımı

Şema: `content/schema/soru.schema.json`. Konu ağacı: `content/schema/konu-agaci.yaml`. Süreç: `content/README.md`. Ayrıntı: `docs/04-icerik-ve-soru-bankasi.md`.

## Bir soru kaydı

```yaml
- id: namaz-0001              # konu-önek + 4 hane, asla yeniden kullanılmaz
  konu: ilmihal.namaz         # konu-agaci.yaml içindeki kimlik
  seviye: [filiz, genc, yetiskin]
  zorluk: kolay               # kolay | orta | zor
  soru: "Günde kaç vakit namaz kılınır?"
  siklar: ["3", "4", "5", "6"]
  dogru: 2                    # sıfırdan başlayan indeks
  aciklama: "Günde beş vakit namaz farzdır: sabah, öğle, ikindi, akşam ve yatsı."
  kaynak: [{eser: "Diyanet İlmihal", cilt: 1, sayfa: null}]
  durum: taslak               # taslak | inceleme | onayli | geri_cekildi
  yazar: "ekip-uyesi-adi"
  onaylayan: null
  surum: 1
```

## Yazım kuralları

1. Tek doğru cevap olmalı; "hepsi", "hiçbiri" şıkları kullanılmaz.
2. Çeldiriciler makul olmalı ama yanıltıcı ya da alay eden ifadeler içermemeli.
3. Mezhep farkı olan fıkıh konularında Hanefî görüş esas alınır ve soru metninde bu belirtilir ("Hanefî mezhebine göre…"); tartışmalı konular yarışmaya alınmaz.
4. Fidan (4–6) için soru en çok 12 kelime, şıklar 1–3 kelime; resimli/sesli destek tercih edilir. Filiz (7–10) için en çok 20 kelime.
5. Ayet meali veya hadis içeren sorularda `hadis-kurallari` skill'i zorunludur. Ayet metni süs olarak kullanılmaz; meal kaynağı yazılır.
6. Risale-i Nur sorularında eser, bölüm (Söz/Mektup/Lem'a/Şuâ) ve baskı bilgisi kaynakta yazılır. Risale-i Nur metinlerinin hangi baskı ve çeviriyle kullanılabileceği lisans açısından netleştirilmeden toplu alıntı yapılmaz.
7. Açıklama 1–3 cümle, öğretici ve yargılamayan bir dille yazılır.
8. Claude veya yapay zekâ yeni soru taslağı yazabilir ama yalnızca `durum: taslak` ile; doğru cevap ve kaynak insan tarafından kontrol edilmeden `onayli` yapılmaz.

## Paketleme

`dart run tools/icerik_cli/bin/icerik_cli.dart build` yalnızca `onayli` soruları paketler, şemayı ve tekrarları denetler, `content.db` ve `manifest.json` (sürüm, soru sayısı, sha256) üretir. Paket sürümü her yayında artar.
