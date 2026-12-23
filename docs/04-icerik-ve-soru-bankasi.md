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
2. Editör `icerik_cli validate` + yapay zekâ destekli içerik denetimi raporu ile dil ve biçimi kontrol eder → `inceleme`.
3. Hoca/uzman dini doğruluğu onaylar → `onayli` (onaylayan ve tarih yazılır).
4. Yayından sonra hata bildirilirse soru `geri_cekildi` yapılır, sonraki pakette çıkar.

Yapay zekâ yalnızca taslak önerebilir (bkz. `docs/08-yapay-zeka.md`).

Onaylı soruda zorunlu olanlar (ADR 0028): kaynağın yeri (`sayfa` ya da `bolum`, yoksa `hadis`/`ayet` künyesi), `onaylayan` (yazardan başka bir insan) ve `onay_tarihi` (gelecekte olamaz); kullanılan her eser `content/kaynaklar.yaml` içinde kayıtlı ve doğrulanmış olmalıdır.

Ayrıca (ADR 0028):

- `onaylayan`, `yazar`, `hadis` ve `ayet` künyesi, `kaynaklar.yaml`, `sayfa` ve `bolum` içinde yer tutucu (`-`, `?`, `bilinmiyor`, `<sayfa>`, `eklenecek` …) doğrulanmış sayılmaz; kaynak notunda `ekleyecek` / `eklenecek` / `yazılacak` kalamaz.
- Sorudaki `yayinevi` ve `baski`, kaynak kaydıyla çelişemez.
- İki onaylı soru aynı metni taşıyamaz (şıklar farklı olsa da); çok benzer metin ama farklı cevap uyarıdır. Bilerek yazıldıysa `benzerlik_istisnasi` ve gerekçesi.
- `uydurma-egitimi` soruları `fidan` ve `filiz` seviyesinde olamaz.
- Soru ya da açıklama "buyurdu", "hadis" diyor ve `hadis` alanı yoksa uyarı.
- Yanlış kodlanmış metin (`Ã¼`, `Ø§`), sıfır genişlikli boşluk ve yön denetim karakterleri hatadır.

**İnsan denetim listesi** (araç denetlemez, editör ve hoca bakar): zorluğun seviyeye uygunluğu; yazım ve noktalama; çeldiricilerin makullüğü; eş anlamlılarla yeniden yazılmış tekrar sorular.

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
| A7 (Dal 1 yayını) | ≥ 300 | Aşağıdaki "Yayın eşikleri" |
| Dal 2 yayını | ≥ 800 | Her alt konuda her zorlukta ≥ 10 |

`icerik_cli stats` boş hücreleri gösterir; içerik planı bu tabloya göre yapılır.

## Yayın eşikleri ve sayım kuralları

`icerik_cli build --release` uygular; biri eksikse her eksik ayrı satırda yazılır ve paket üretilmez.

| Koşul | En az |
|---|---|
| Toplam onaylı soru | 300 |
| Her ana grup (İlmihal, İman, Risale-i Nur, Kur'an-Hadis, Siyer-Ahlak) | 40 |
| Kolay / orta / zor | 90 / 90 / 60 |
| Her grup × zorluk hücresi (15 hücre) | 8 |
| `fidan` seviyesine uygun soru | 40 |
| `filiz` seviyesine uygun soru | 40 |
| `fidan` ya da `filiz` seviyesine uygun benzersiz soru | 120 |

Sayım kuralları:

1. Yalnız `onayli` sorular sayılır; `taslak`, `inceleme` ve `geri_cekildi` sayılmaz.
2. Her sorunun tek `konu` alanı vardır; soru yalnız o konunun ana grubuna sayılır.
3. İki seviyeye de uygun soru hem Fidan hem Filiz sayımına girer; birleşimde (120) bir kez sayılır.
4. **Fidan sınırı:** `seviye` içinde `fidan` olan her onaylı soru en çok 12 sözcük ve 2–3 şık taşır; uymayan yayını engeller.
5. **Sözcük sayımı:** soru metni boşluklardan bölünür; en az bir harf ya da rakam içeren her parça bir sözcüktür. Tek başına duran `?`, `+`, `…` sayılmaz; `Kur'an-ı` tek sözcüktür. Aynı sayım `validate` uyarılarında da kullanılır.

Yayın paketi ayrıca `icerik_cli verify-pack <klasör|apk|aab>` ile derleme çıktısından doğrulanır (ADR 0028).
