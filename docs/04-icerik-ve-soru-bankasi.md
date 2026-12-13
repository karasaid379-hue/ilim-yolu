# İçerik ve soru bankası

## Konu ağacı

Tam liste ve kimlikler: `content/schema/konu-agaci.yaml`. Ana gruplar ve alt konular:

| Grup (kimlik) | Alt konular |
|---|---|
| İlmihal (`ilmihal`) | namaz, oruç, abdest ve temizlik, zekât, hac ve umre, kurban |
| İman (`iman`) | iman esasları, Allah'ın isimleri (Esmâ-ül Hüsnâ), melekler, kitaplar, peygamberler, ahiret, kader |
| Risale-i Nur (`risale`) | Sözler, Mektubat, Lem'alar, Şuâlar, Asâ-yı Mûsâ, Bediüzzaman'ın hayatı |
| Kur'an-Hadis (`kuran_hadis`) | Kur'an bilgisi, sureler, hadis, dualar |
| Siyer-Ahlak (`siyer_ahlak`) | Peygamberimizin hayatı, peygamberler tarihi, ahlak ve adap, dini günler ve geceler |

## Seviye ve zorluk

- **Seviye** sorunun dil ve kavram düzeyidir (Fidan, Filiz, Genç, Yetişkin); bir soru birden çok seviyeye uygun olabilir.
- **Zorluk** aynı seviye içindeki bilgi derinliğidir: kolay (temel, sık bilinen), orta (bilinmesi beklenen ayrıntı), zor (ayrıntı, sayı, isim, kaynak bilgisi).
- Fidan: en çok 12 kelime, 2–3 şık, sesli okuma, mümkünse görsel destek. Filiz: en çok 20 kelime.

## Soru türleri

Sürüm 1: tek doğru cevaplı çoktan seçmeli (2–4 şık). Sonraki sürümler için not: doğru/yanlış, eşleştirme, sıralama (aynı şema, `tur` alanıyla).

## İş akışı

```mermaid
flowchart LR
  Y[Yazar: taslak] --> E[Editör: dil, şema, kaynak]
  E --> H[Hoca/uzman: dini doğruluk]
  H -->|onaylı| P[Paket]
  H -->|düzeltme| Y
  P -->|hata bildirimi| G[geri_cekildi]
```

1. Yazar YAML'a `durum: taslak` ile ekler, kaynak gösterir.
2. Editör `icerik_cli validate` + `icerik-denetcisi` raporu ile dil ve biçimi kontrol eder → `inceleme`.
3. Hoca/uzman dini doğruluğu onaylar → `onayli` (onaylayan ve tarih yazılır).
4. Yayından sonra hata bildirilirse soru `geri_cekildi` yapılır, sonraki pakette çıkar.

Yapay zekâ yalnızca taslak önerebilir (bkz. `docs/08-yapay-zeka.md`).

## Kaynaklar (editörler için)

- Kur'an meali: Diyanet İşleri Başkanlığı Kur'an-ı Kerim Meali (meal kaynağı soru kaydında belirtilir).
- İlmihal: Diyanet İşleri Başkanlığı / TDV İlmihal (Hanefî esaslı).
- Hadis: Diyanet "Hadislerle İslam" ve Kütüb-i Sitte tercümeleri; künye için Buhârî, Müslim vb. asıl eserlerin numaralandırması (bkz. `docs/05-hadis-rehberi.md`).
- Ansiklopedik doğrulama: TDV İslâm Ansiklopedisi.
- Risale-i Nur Külliyatı: kullanılan baskı ve yayınevi kayıtta yazılır; toplu alıntı yapılmadan önce baskı/çeviri lisansı netleştirilir.

Telif: Bu kaynaklardan toplu metin kopyalanmaz; soru ve açıklama kendi cümlelerimizle yazılır, kısa alıntılar kaynak gösterilerek yapılır.

## Hedefler

| Aşama | Onaylı soru | Dağılım şartı |
|---|---|---|
| A4 sonu (geliştirme) | taslaklarla çalışılabilir | – |
| A7 (Dal 1 yayını) | ≥ 300 | Her ana grupta ≥ 40; Fidan/Filiz için ≥ 120 |
| Dal 2 yayını | ≥ 800 | Her alt konuda her zorlukta ≥ 10 |

`icerik_cli stats` boş hücreleri gösterir; içerik planı bu tabloya göre yapılır.
