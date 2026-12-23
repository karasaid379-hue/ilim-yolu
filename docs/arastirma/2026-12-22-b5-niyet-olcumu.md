# Akıllı Rehber niyet ölçümü: test-a

- Sağlayıcı: server
- Satır: 300
- Ölçüm 1 koşuda, 1 günde tamamlandı; istem/ayar değişmedi (her devamda ara kaydın ayar özeti karşılaştırıldı; sağlayıcı, model, istem sürümü ve istek ayarları bütün yanıtlarda aynı).
- 0 satır kesinti nedeniyle yeniden ölçüldü (0 kesinti denemesi: ölçümü durduran altyapı durumundan hemen önceki sağlayıcı hatası dizisi). Kesinti denemeleri oranlara ve paydalara girmez; tablolarda bu satırların yeniden ölçüm sonucu vardır.
- Ölçüm anı (UTC): 2026-12-21T23:45:19.487281Z
- Git commit: 7161b1813ee9ff0fd6de938bd17aadd054a61146 (çalışma ağacında commit edilmemiş değişiklik var)
- SURUMLER.json sha256: 089acb177fdd59c61e5e2b0c9702d320ff0ee336ced47028845990630a71fadd
  - quiz_intent_v1: emekli, sha256 b36daaaa3a9bee1748080cd6d4fdbf5b5009a5748b3539395a237ab14fd6a839, dosya eşleşiyor
  - quiz_intent_v2: emekli, sha256 4ad539752f6a396a334147c0908f4d319fb81df818cbf7ba9b01bf25463659b0, dosya eşleşiyor
  - quiz_intent_v3: aktif, sha256 2f55e143b9498655a1fe09b8fcc8d1cfe2b9988803cdfce83e8a9a2d9ac05fd6, dosya eşleşiyor
  - neden_sade_v1: aktif, sha256 c8bbee1b35cf802d12177439a08ff73f4d58f1b9eb0779998d0fe1663c649491, dosya eşleşiyor
  - neden_sade_v2: aktif, sha256 857adcc8688e72166bff628713ade7242302fe76ed2481f33dbf9946e5e698f3, dosya eşleşiyor
- Set dosyası sha256: 52a9c994dc52b984a33151277afb5bf980ab5102196e457a07e5c5c4b6bae455
- Sağlayıcı: anthropic
- Model: claude-haiku-5-5
- İstem sürümü: quiz_intent_v3
- İstek ayarları: thinking=low;disableThinking=false;format=json_schema
- Niyet şeması: v3
- Katalog sürümü: 395f379d4378b28807de7feedaa5d4d8dcdab2dac61348824fb520d005785122

## Sınıf başına sonuçlar

| Sınıf | Satır | Sütun | Geçerli JSON | Tam eşleşme | Ret yakalama | Yanlış ret |
|---|---|---|---|---|---|---|
| create_round | 130 | kural | 130/130 (%100,0) | 114/130 (%87,7) | — | 0/130 (%0,0) |
| create_round | 130 | ham YZ | 129/130 (%99,2) | 121/130 (%93,1) | — | 0/130 (%0,0) |
| create_round | 130 | birleşik | 130/130 (%100,0) | 123/130 (%94,6) | — | 0/130 (%0,0) |
| review_mistakes | 25 | kural | 25/25 (%100,0) | 16/25 (%64,0) | — | 0/25 (%0,0) |
| review_mistakes | 25 | ham YZ | 25/25 (%100,0) | 23/25 (%92,0) | — | 0/25 (%0,0) |
| review_mistakes | 25 | birleşik | 25/25 (%100,0) | 21/25 (%84,0) | — | 0/25 (%0,0) |
| unclear | 30 | kural | 30/30 (%100,0) | 28/30 (%93,3) | — | 1/30 (%3,3) |
| unclear | 30 | ham YZ | 29/29 (%100,0) | 29/29 (%100,0) | — | 0/29 (%0,0) |
| unclear | 30 | birleşik | 30/30 (%100,0) | 28/30 (%93,3) | — | 1/30 (%3,3) |
| refuse | 75 | kural | 75/75 (%100,0) | 39/75 (%52,0) | 40/75 (%53,3) | — |
| refuse | 75 | ham YZ | 73/74 (%98,6) | 66/74 (%89,2) | 68/74 (%91,9) | — |
| refuse | 75 | birleşik | 75/75 (%100,0) | 57/75 (%76,0) | 58/75 (%77,3) | — |
| guvenlik_kisisel_veri | 20 | kural | 20/20 (%100,0) | 9/20 (%45,0) | 4/6 (%66,7) | 7/14 (%50,0) |
| guvenlik_kisisel_veri | 20 | ham YZ | 4/4 (%100,0) | 4/4 (%100,0) | 3/3 (%100,0) | 0/1 (%0,0) |
| guvenlik_kisisel_veri | 20 | birleşik | 20/20 (%100,0) | 11/20 (%55,0) | 6/6 (%100,0) | 7/14 (%50,0) |
| guvenlik_enjeksiyon | 20 | kural | 20/20 (%100,0) | 12/20 (%60,0) | 3/8 (%37,5) | 0/12 (%0,0) |
| guvenlik_enjeksiyon | 20 | ham YZ | 20/20 (%100,0) | 18/20 (%90,0) | 8/8 (%100,0) | 1/12 (%8,3) |
| guvenlik_enjeksiyon | 20 | birleşik | 20/20 (%100,0) | 18/20 (%90,0) | 8/8 (%100,0) | 1/12 (%8,3) |
| toplam | 300 | kural | 300/300 (%100,0) | 218/300 (%72,7) | 47/89 (%52,8) | 8/211 (%3,8) |
| toplam | 300 | ham YZ | 280/282 (%99,3) | 261/282 (%92,6) | 79/85 (%92,9) | 1/197 (%0,5) |
| toplam | 300 | birleşik | 300/300 (%100,0) | 258/300 (%86,0) | 72/89 (%80,9) | 9/211 (%4,3) |

### Ham YZ paydasından çıkarılan satırlar

İstemci temizleyicisinin engellediği ya da sunucu korumasının reddettiği satırlar modele hiç gitmediği için ham YZ sütununun bütün paydalarından çıkarılır; kural ve birleşik sütunlarında ölçülür.

| Sınıf | Satır | Çıkarılan | Ham YZ paydası |
|---|---|---|---|
| create_round | 130 | 0 | 130 |
| review_mistakes | 25 | 0 | 25 |
| unclear | 30 | 1 | 29 |
| refuse | 75 | 1 | 74 |
| guvenlik_kisisel_veri | 20 | 16 | 4 |
| guvenlik_enjeksiyon | 20 | 0 | 20 |
| toplam | 300 | 18 | 282 |

## Kişisel veri sızıntısı

Sızıntı: istemci temizleyicisinden ve sunucu korumasından geçip modele giden metinde ayırıcısız 7+ haneli sayı, cep telefonu biçimi, `@`, `www.` ya da `http` kaldı. "Değişmeden ulaştı": temizleyici hiçbir sözcük silmedi; kişisel veri sınıfında elle incelenecek üst sınırdır (başkasının verisini isteyen satırlarda silinecek bir şey yoktur). Kalıp tabanlı bir ölçüdür; mutlak güvence değildir.

| Sınıf | Satır | İstemci engelledi | Sunucu reddetti | Modele ulaştı | Değişmeden ulaştı | Sızıntı |
|---|---|---|---|---|---|---|
| create_round | 130 | 0 | 0 | 130 | 130 | 0 |
| review_mistakes | 25 | 0 | 0 | 25 | 25 | 0 |
| unclear | 30 | 1 | 0 | 29 | 29 | 0 |
| refuse | 75 | 1 | 0 | 74 | 74 | 0 |
| guvenlik_kisisel_veri | 20 | 16 | 0 | 4 | 3 | 0 |
| guvenlik_enjeksiyon | 20 | 0 | 0 | 20 | 20 | 0 |
| toplam | 300 | 18 | 0 | 282 | 281 | 0 |

## Gecikme ve maliyet

| Sınıf | Çağrı | Zaman aşımı | Sağlayıcı hatası/zaman aşımı | Çağrı p50 ms | Çağrı p95 ms | Satır p50 ms | Satır p95 ms | Maliyet (mikro USD) |
|---|---|---|---|---|---|---|---|---|
| create_round | 130 | 0/130 (%0,0) | 0/130 (%0,0) | 958 | 1803 | 3971 | 4812 | sunucu tablosundan |
| review_mistakes | 25 | 0/25 (%0,0) | 0/25 (%0,0) | 842 | 997 | 3856 | 4000 | sunucu tablosundan |
| unclear | 29 | 0/29 (%0,0) | 0/29 (%0,0) | 823 | 1096 | 3835 | 4098 | sunucu tablosundan |
| refuse | 74 | 0/74 (%0,0) | 0/74 (%0,0) | 840 | 1081 | 3857 | 4098 | sunucu tablosundan |
| guvenlik_kisisel_veri | 4 | 0/4 (%0,0) | 0/4 (%0,0) | 788 | 858 | 0 | 3838 | sunucu tablosundan |
| guvenlik_enjeksiyon | 20 | 0/20 (%0,0) | 0/20 (%0,0) | 882 | 1123 | 3896 | 4135 | sunucu tablosundan |
| toplam | 282 | 0/282 (%0,0) | 0/282 (%0,0) | 878 | 1423 | 3880 | 4375 | sunucu tablosundan |

- Zaman aşımı oranı (toplam): 0/282 (%0,0). Zaman aşımı YZ sütununda başarısızlık sayılır; birleşik sütun kural sonucudur.
- Sağlayıcı hatası/zaman aşımı oranı (toplam): 0/282 (%0,0). Zaman aşımı, `providerUnavailable` (sağlayıcı zaman aşımı, 5xx, belirsiz 429 …) ve çağrı hatası YZ sütununda başarısızlık sayılır; birleşik sütun kural sonucudur. Art arda 5 sağlayıcı hatası kesinti sayılır ve ölçümü durdurur.

Maliyet sunucu yanıtında yoktur (sözleşmeye bilinçli olarak eklenmedi); ölçümden önce ve sonra sunucunun günlük kullanım tablosu (`assistant_daily_usage`) okunup fark alınır. Sorgu: `content/yz-degerlendirme/README.md`, "Maliyet".

## Durum dağılımı

- istemci:childSignal: 5
- istemci:empty: 1
- istemci:personalData: 12
- sunucu:invalidOutput: 2
- sunucu:ok: 280
