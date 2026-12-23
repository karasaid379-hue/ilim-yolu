# A7: test kapsamı ölçümü

- **Tarih:** 2026-12-22
- **Kod:** A7'nin son hâli (Parça 0–7, inceleme düzeltmeleri dahil), son tam kapı koşusu
- **Ortam:** Windows 11, Git Bash, Flutter 3.50.3 / Dart 3.14.3
- **Komut:** `bash tool/kapi.sh` (ya da yalnız kapsam: `dart tool/kapsam.dart`); birleşik lcov `coverage/lcov.info`, tablo `coverage/kapsam-ozet.md`

## Yöntem

1. Her Dal 1 paketinin **kendi** testleri kapsam ve dal kapsamıyla koşar (`flutter test --coverage --branch-coverage`; saf Dart paketlerinde `dart test --coverage-path --branch-coverage --concurrency=1`). Bir paketin testleri başka paketin satırlarını saydırmaz.
2. **Hiç yüklenmeyen dosya:** ilk koşunun lcov'unda görünmeyen her `lib/` dosyasını (`part of` dosyaları dışında) import eden geçici bir test üretilir ve ayrıca koşturulur. Çalıştırılabilir satır ve dal listesi Dart VM'in bu koşuda bildirdiği listedir (tahmin ya da metin sayımı yok); isabetler sıfırlanarak paydaya %0 olarak eklenir. Geçici test silinir.
3. Bu koşuda da satır bildirmeyen dosyada çalıştırılabilir kod yoktur (yalnız dışa aktarım, soyut arayüz, sabit): 20 dosya.
4. **Ham** oran `lib/` altındaki her şeyi sayar. **Net** oran yalnız üretilmiş kodu düşer: `*.g.dart`, `*.steps.dart`, `l10n/gen/`. SVG ve avatar çizim dosyaları `*.g.dart` olduğu için bu kuralın içindedir. Eşikler net orana uygulanır.
5. `// coverage:ignore` yorumu kapıda hatadır.

Sınırlar:

- Dal oranı VM'in blok sayımıdır (işlev girişi, `if`/`switch` kolları, `?:`, `??`, döngü gövdesi); "iki yönlü karar" sayımı değildir.
- Saf Dart paketleri eşzamanlı koşturulunca kapsam toplama VM servis bağlantısını düşürdü ("Connection closed before full header was received"); bu yüzden tek tek koşar.
- İsabet sayıları koşudan koşuya çok az oynayabiliyor (`content_pack_writer.dart`: 132 ya da 133 / 135).
- Windows dışında golden etiketli testler koşmaz; eşikler bu durumda da sağlanıyor (aşağıda).

## Paketler

| Paket | Ham satır | Net satır | Net dal | Hiç yüklenmeyen dosya | Eşik | Durum |
|---|---|---|---|---|---|---|
| `packages/ilim_core` | %96,7 (5049/5221) | %96,7 (5048/5220) | %95,5 (2182/2285) | 0 | %90 | geçti |
| `packages/ilim_ui` | %91,7 (19990/21788) | %84,6 (9898/11696) | %83,2 (2006/2411) | 0 | %70 | geçti |
| `packages/ilim_offline_data` | %39,8 (3436/8638) | %98,7 (1334/1352) | %95,8 (409/427) | 0 | %70 | geçti |
| `packages/ilim_features` | %97,2 (7360/7574) | %97,2 (7360/7574) | %90,1 (2087/2317) | 0 | %70 | geçti |
| `packages/ilim_audio` | %87,2 (594/681) | %87,2 (594/681) | %82,4 (350/425) | 0 | %70 | geçti |
| `packages/ilim_l10n` | %1,3 (15/1199) | — | — | 0 | — | muaf |
| `tools/icerik_cli` | %99,4 (1499/1508) | %99,4 (1499/1508) | %96,3 (539/560) | 0 | %70 | geçti |
| `apps/ilim_yolu` | %94,6 (842/890) | %94,6 (842/890) | %85,9 (207/241) | 1 | %70 | geçti |

Golden testleri atlanarak (Linux kapısındaki durum, Parça 1 ölçümü): `ilim_ui` net %83,6, `ilim_features` %96,9; ötekiler aynı.

## Kritik dosyalar (satır ≥ %95, dal ≥ %90)

Liste: `tool/kapsam_kritik.txt`. Listedeki dosya bulunamaz ya da verisi olmazsa kapı düşer.

| Kritik dosya | Satır (≥ %95) | Dal (≥ %90) | Durum |
|---|---|---|---|
| `packages/ilim_core/lib/src/scoring/scoring_policy.dart` | %100,0 (47/47) | %100,0 (17/17) | geçti |
| `packages/ilim_core/lib/src/scoring/streak_rules.dart` | %100,0 (4/4) | %100,0 (2/2) | geçti |
| `packages/ilim_core/lib/src/round/round_scorer.dart` | %100,0 (68/68) | %100,0 (22/22) | geçti |
| `packages/ilim_core/lib/src/stats/score_breakdown.dart` | %100,0 (23/23) | %100,0 (8/8) | geçti |
| `packages/ilim_core/lib/src/round/round_engine.dart` | %100,0 (159/159) | %95,8 (69/72) | geçti |
| `packages/ilim_core/lib/src/content/question_selection.dart` | %97,6 (207/212) | %95,0 (76/80) | geçti |
| `packages/ilim_core/lib/src/round/review_round_question_source.dart` | %100,0 (41/41) | %100,0 (17/17) | geçti |
| `packages/ilim_offline_data/lib/src/content/drift_question_repository.dart` | %100,0 (112/112) | %100,0 (17/17) | geçti |
| `tools/icerik_cli/lib/src/validate/soru_kurallari.dart` | %100,0 (431/431) | %95,6 (152/159) | geçti |
| `tools/icerik_cli/lib/src/validate/metin_kurallari.dart` | %100,0 (68/68) | %100,0 (29/29) | geçti |
| `tools/icerik_cli/lib/src/validate/benzerlik.dart` | %100,0 (33/33) | %100,0 (13/13) | geçti |
| `tools/icerik_cli/lib/src/validate/onay_kurallari.dart` | %100,0 (18/18) | %100,0 (6/6) | geçti |
| `tools/icerik_cli/lib/src/kaynak_kaydi.dart` | %100,0 (123/123) | %95,7 (45/47) | geçti |
| `packages/ilim_offline_data/lib/src/user/drift_profile_repository.dart` | %100,0 (137/137) | %100,0 (27/27) | geçti |
| `packages/ilim_offline_data/lib/src/user/drift_round_repository.dart` | %99,6 (282/283) | %98,2 (56/57) | geçti |
| `packages/ilim_offline_data/lib/src/user/user_database.dart` | %100,0 (105/105) | %100,0 (30/30) | geçti |
| `packages/ilim_offline_data/lib/src/user/a5_backfill.dart` | %100,0 (78/78) | %96,6 (28/29) | geçti |
| `tools/icerik_cli/lib/src/pack/pack_builder.dart` | %100,0 (84/84) | %100,0 (23/23) | geçti |
| `tools/icerik_cli/lib/src/pack/release_gate.dart` | %100,0 (44/44) | %100,0 (17/17) | geçti |
| `tools/icerik_cli/lib/src/verify/verify_pack.dart` | %97,6 (161/165) | %94,4 (51/54) | geçti |
| `tools/icerik_cli/lib/src/verify/zip_reader.dart` | %100,0 (51/51) | %100,0 (18/18) | geçti |
| `packages/ilim_offline_data/lib/src/content/content_hash.dart` | %100,0 (13/13) | %100,0 (2/2) | geçti |
| `packages/ilim_offline_data/lib/content_pack_writer.dart` | %97,8 (135/138) | %92,6 (25/27) | geçti |
| `packages/ilim_offline_data/lib/src/pack/content_pack_installer.dart` | %100,0 (56/56) | %100,0 (25/25) | geçti |
| `packages/ilim_offline_data/lib/src/user/user_db_health.dart` | %98,1 (53/54) | %94,3 (33/35) | geçti |
| `packages/ilim_offline_data/lib/src/user/user_data_vault.dart` | %100,0 (47/47) | %100,0 (26/26) | geçti |
| `packages/ilim_offline_data/lib/src/user/file_parent_gate_store.dart` | %100,0 (23/23) | %100,0 (16/16) | geçti |

İlk ölçümde iki dosya eşik altındaydı ve davranış testi eklendi:

- `streak_rules.dart` (satır %50): `bonusFor`'un politikanın v2 bonusuyla aynı sonucu verdiği. `bonusFor` üretim kodunda hiçbir yerden çağrılmıyor.
- `round_scorer.dart` (satır %80,9): `AnswerInput` değer eşitliği ve hata iletisi.

## Ölçüm dışı ve gerekçe

| Ne | Gerekçe |
|---|---|
| `*.g.dart`, `*.steps.dart`, `l10n/gen/` (yalnız net orandan) | Üretilmiş kod; güncelliği `drift_kontrol.sh`, `svg_kontrol.sh`, `l10n_kontrol.sh` ile denetlenir |
| `ilim_l10n` eşiği | Elle yazılmış çalıştırılabilir kod yok |
| `ilim_online_*`, `backend/`, `apps/ilim_yolu/lib/main_online.dart`, `apps/ilim_yolu/lib/online/` | Dal 2; A7 kapsamı değil |
| `tools/svg_kod` | Yayınlanan uygulamaya girmeyen üretim aracı; testleri kapıda kapsamsız koşar |
| `bin/` klasörleri | Ölçüm `lib/` üzerindedir |

## Süre (bu bilgisayar)

Kapsam ölçülen sekiz paket: kapsamla yaklaşık 371 sn, kapsamsız 323 sn (golden dahil). Testler kapıda bir kez koşar; kapsamın ek maliyeti yaklaşık 50 sn'dir. Tam `bash tool/kapi.sh` (sunucu ve birleşik manifest dahil) 1.154 sn sürdü.
