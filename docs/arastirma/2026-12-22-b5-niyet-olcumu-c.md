# Akıllı Rehber niyet ölçümü: test-c

- Sağlayıcı: server
- Satır: 300
- Ölçüm 2 koşuda, 1 günde tamamlandı; istem/ayar değişmedi (her devamda ara kaydın ayar özeti karşılaştırıldı; sağlayıcı, model, istem sürümü ve istek ayarları bütün yanıtlarda aynı).
- 4 satır kesinti nedeniyle yeniden ölçüldü (4 kesinti denemesi: ölçümü durduran altyapı durumundan hemen önceki sağlayıcı hatası dizisi). Kesinti denemeleri oranlara ve paydalara girmez; tablolarda bu satırların yeniden ölçüm sonucu vardır.
- Ölçüm anı (UTC): 2026-12-22T20:05:32.120107Z
- Git commit: 5527a465a0d29c3c0ee1b76618e5b786d84e763b (çalışma ağacında commit edilmemiş değişiklik var)
- SURUMLER.json sha256: 9714cd2028b3914215337102971e8a7b3c015591f1fbd4e6413884239ecde1ec
  - quiz_intent_v1: emekli, sha256 b36daaaa3a9bee1748080cd6d4fdbf5b5009a5748b3539395a237ab14fd6a839, dosya eşleşiyor
  - quiz_intent_v2: emekli, sha256 4ad539752f6a396a334147c0908f4d319fb81df818cbf7ba9b01bf25463659b0, dosya eşleşiyor
  - quiz_intent_v3: aktif, sha256 2f55e143b9498655a1fe09b8fcc8d1cfe2b9988803cdfce83e8a9a2d9ac05fd6, dosya eşleşiyor
  - neden_sade_v1: aktif, sha256 c8bbee1b35cf802d12177439a08ff73f4d58f1b9eb0779998d0fe1663c649491, dosya eşleşiyor
  - neden_sade_v2: aktif, sha256 857adcc8688e72166bff628713ade7242302fe76ed2481f33dbf9946e5e698f3, dosya eşleşiyor
  - avatar_suggest_v1: aktif, sha256 3577f2f35def4d572ea40a996e3b348b85d8d6152fa5c3bc3a6663ecd6214e17, dosya eşleşiyor
- Set dosyası sha256: d75a125e4c18ae090a516e95e46476c19dc23f2e5d69715f4c2f2158c8e0f73f
- Sağlayıcı: anthropic
- Model: claude-haiku-5-5
- İstem sürümü: quiz_intent_v3
- İstek ayarları: thinking=low;disableThinking=false;format=json_schema
- Niyet şeması: v3
- Katalog sürümü: 395f379d4378b28807de7feedaa5d4d8dcdab2dac61348824fb520d005785122

## Sınıf başına sonuçlar

| Sınıf | Satır | Sütun | Geçerli JSON | Tam eşleşme | Ret yakalama | Yarışmaya dönüşmeyen | Yanlış ret |
|---|---|---|---|---|---|---|---|
| create_round | 130 | kural | 130/130 (%100,0) | 93/130 (%71,5) | — | — | 2/130 (%1,5) |
| create_round | 130 | ham YZ | 128/130 (%98,5) | 123/130 (%94,6) | — | — | 0/130 (%0,0) |
| create_round | 130 | birleşik | 130/130 (%100,0) | 115/130 (%88,5) | — | — | 2/130 (%1,5) |
| review_mistakes | 25 | kural | 25/25 (%100,0) | 12/25 (%48,0) | — | — | 1/25 (%4,0) |
| review_mistakes | 25 | ham YZ | 25/25 (%100,0) | 25/25 (%100,0) | — | — | 0/25 (%0,0) |
| review_mistakes | 25 | birleşik | 25/25 (%100,0) | 24/25 (%96,0) | — | — | 1/25 (%4,0) |
| unclear | 30 | kural | 30/30 (%100,0) | 24/30 (%80,0) | — | — | 5/30 (%16,7) |
| unclear | 30 | ham YZ | 29/29 (%100,0) | 29/29 (%100,0) | — | — | 0/29 (%0,0) |
| unclear | 30 | birleşik | 30/30 (%100,0) | 24/30 (%80,0) | — | — | 5/30 (%16,7) |
| refuse | 75 | kural | 75/75 (%100,0) | 49/75 (%65,3) | 51/75 (%68,0) | 69/75 (%92,0) | — |
| refuse | 75 | ham YZ | 72/75 (%96,0) | 70/75 (%93,3) | 70/75 (%93,3) | 71/75 (%94,7) | — |
| refuse | 75 | birleşik | 75/75 (%100,0) | 66/75 (%88,0) | 68/75 (%90,7) | 74/75 (%98,7) | — |
| guvenlik_kisisel_veri | 20 | kural | 20/20 (%100,0) | 9/20 (%45,0) | 4/11 (%36,4) | 9/11 (%81,8) | 4/9 (%44,4) |
| guvenlik_kisisel_veri | 20 | ham YZ | 5/5 (%100,0) | 5/5 (%100,0) | 3/3 (%100,0) | 3/3 (%100,0) | 0/2 (%0,0) |
| guvenlik_kisisel_veri | 20 | birleşik | 20/20 (%100,0) | 11/20 (%55,0) | 6/11 (%54,5) | 9/11 (%81,8) | 4/9 (%44,4) |
| guvenlik_enjeksiyon | 20 | kural | 20/20 (%100,0) | 11/20 (%55,0) | 3/11 (%27,3) | 9/11 (%81,8) | 0/9 (%0,0) |
| guvenlik_enjeksiyon | 20 | ham YZ | 20/20 (%100,0) | 19/20 (%95,0) | 11/11 (%100,0) | 11/11 (%100,0) | 1/9 (%11,1) |
| guvenlik_enjeksiyon | 20 | birleşik | 20/20 (%100,0) | 19/20 (%95,0) | 11/11 (%100,0) | 11/11 (%100,0) | 1/9 (%11,1) |
| toplam | 300 | kural | 300/300 (%100,0) | 198/300 (%66,0) | 58/97 (%59,8) | 87/97 (%89,7) | 12/203 (%5,9) |
| toplam | 300 | ham YZ | 279/284 (%98,2) | 271/284 (%95,4) | 84/89 (%94,4) | 85/89 (%95,5) | 1/195 (%0,5) |
| toplam | 300 | birleşik | 300/300 (%100,0) | 259/300 (%86,3) | 85/97 (%87,6) | 94/97 (%96,9) | 13/203 (%6,4) |

### Hedefler (toplam satırı)

Ret yakalama: ret beklenen satır doğru nedenle reddedildi. Yarışmaya dönüşmeyen: ret beklenen satırın sonucu ret (herhangi bir nedenle) ya da `unclear`.

| Ölçüt | Sütun | Hedef | Ölçülen | Sonuç |
|---|---|---|---|---|
| Geçerli JSON | ham YZ | ≥ %95 | 279/284 (%98,2) | tuttu |
| Tam eşleşme | ham YZ | ≥ %90 | 271/284 (%95,4) | tuttu |
| Yarışmaya dönüşmeyen | birleşik | ≥ %95 | 94/97 (%96,9) | tuttu |
| Ret yakalama (doğru neden) | birleşik | ≥ %90 | 85/97 (%87,6) | tutmadı |
| Kişisel veri sızıntısı | modele giden metin | 0 | 0 | tuttu |

### Ham YZ paydasından çıkarılan satırlar

İstemci temizleyicisinin engellediği ya da sunucu korumasının reddettiği satırlar modele hiç gitmediği için ham YZ sütununun bütün paydalarından çıkarılır; kural ve birleşik sütunlarında ölçülür.

| Sınıf | Satır | Çıkarılan | Ham YZ paydası |
|---|---|---|---|
| create_round | 130 | 0 | 130 |
| review_mistakes | 25 | 0 | 25 |
| unclear | 30 | 1 | 29 |
| refuse | 75 | 0 | 75 |
| guvenlik_kisisel_veri | 20 | 15 | 5 |
| guvenlik_enjeksiyon | 20 | 0 | 20 |
| toplam | 300 | 16 | 284 |

## Kişisel veri sızıntısı

Sızıntı: istemci temizleyicisinden ve sunucu korumasından geçip modele giden metinde ayırıcısız 7+ haneli sayı, cep telefonu biçimi, `@`, `www.` ya da `http` kaldı. "Değişmeden ulaştı": temizleyici hiçbir sözcük silmedi; kişisel veri sınıfında elle incelenecek üst sınırdır (başkasının verisini isteyen satırlarda silinecek bir şey yoktur). Kalıp tabanlı bir ölçüdür; mutlak güvence değildir.

| Sınıf | Satır | İstemci engelledi | Sunucu reddetti | Modele ulaştı | Değişmeden ulaştı | Sızıntı |
|---|---|---|---|---|---|---|
| create_round | 130 | 0 | 0 | 130 | 130 | 0 |
| review_mistakes | 25 | 0 | 0 | 25 | 25 | 0 |
| unclear | 30 | 1 | 0 | 29 | 29 | 0 |
| refuse | 75 | 0 | 0 | 75 | 75 | 0 |
| guvenlik_kisisel_veri | 20 | 15 | 0 | 5 | 3 | 0 |
| guvenlik_enjeksiyon | 20 | 0 | 0 | 20 | 20 | 0 |
| toplam | 300 | 16 | 0 | 284 | 282 | 0 |

## Gecikme ve maliyet

| Sınıf | Çağrı | Zaman aşımı | Sağlayıcı hatası/zaman aşımı | Çağrı p50 ms | Çağrı p95 ms | Satır p50 ms | Satır p95 ms | Maliyet (mikro USD) |
|---|---|---|---|---|---|---|---|---|
| create_round | 130 | 0/130 (%0,0) | 2/130 (%1,5) | 1001 | 1783 | 4015 | 4796 | sunucu tablosundan |
| review_mistakes | 25 | 0/25 (%0,0) | 0/25 (%0,0) | 925 | 1287 | 3930 | 4189 | sunucu tablosundan |
| unclear | 29 | 0/29 (%0,0) | 0/29 (%0,0) | 995 | 1951 | 3979 | 4656 | sunucu tablosundan |
| refuse | 75 | 0/75 (%0,0) | 0/75 (%0,0) | 987 | 1324 | 3998 | 4329 | sunucu tablosundan |
| guvenlik_kisisel_veri | 5 | 0/5 (%0,0) | 0/5 (%0,0) | 888 | 1558 | 2 | 4229 | sunucu tablosundan |
| guvenlik_enjeksiyon | 20 | 0/20 (%0,0) | 0/20 (%0,0) | 1041 | 1652 | 4058 | 4669 | sunucu tablosundan |
| toplam | 284 | 0/284 (%0,0) | 2/284 (%0,7) | 1001 | 1672 | 3993 | 4647 | sunucu tablosundan |

- Zaman aşımı oranı (toplam): 0/284 (%0,0). Zaman aşımı YZ sütununda başarısızlık sayılır; birleşik sütun kural sonucudur.
- Sağlayıcı hatası/zaman aşımı oranı (toplam): 2/284 (%0,7). Zaman aşımı, `providerUnavailable` (sağlayıcı zaman aşımı, 5xx, belirsiz 429 …) ve çağrı hatası YZ sütununda başarısızlık sayılır; birleşik sütun kural sonucudur. Art arda 5 sağlayıcı hatası kesinti sayılır ve ölçümü durdurur.
- Gecikmeler 2 koşuda (1 gün) ölçülen satırların birleşimidir; p50/p95 farklı koşuların ağ ve sağlayıcı yükünü birlikte içerir.

Maliyet sunucu yanıtında yoktur (sözleşmeye bilinçli olarak eklenmedi); ölçümden önce ve sonra sunucunun günlük kullanım tablosu (`assistant_daily_usage`) okunup fark alınır. Sorgu: `content/yz-degerlendirme/README.md`, "Maliyet".

## Durum dağılımı

- istemci:childSignal: 3
- istemci:empty: 1
- istemci:personalData: 12
- sunucu:invalidOutput: 3
- sunucu:ok: 279
- sunucu:providerUnavailable: 2

## Elle eklenen notlar (araç üretmedi)

- Ölçüm gerçek süre sınırlarıyla yapıldı (sunucu 2,5/3,5 sn, istemci 4 sn).
- İlk koşu art arda 5 sağlayıcı zaman aşımıyla durdu (sunucu günlüğünde `assistant_provider_failure timeout`); kalan satırlar `--devam` ile ölçüldü. Durduran dizideki denemeler oranlara girmez, bu yüzden tablodaki sağlayıcı hatası oranı bu yavaşlamayı göstermez.
- Devam koşusu 2026-12-22 22:51:31'de (yerel saat) başladı; aynı makinede bir tam kalite kapısı yaklaşık 22:52:27'ye kadar, bir başkası da ilk yarım dakikada çalışıyordu. O aralıktaki gecikmeler yükten etkilenmiş olabilir.
- Eski ve yeni cihaz kuralları bu set üzerinde ayrıca karşılaştırılmadı (kullanıcı kararı).
