# 0004 · Dal 2 sunucusu: Serverpod + PostgreSQL

- **Durum:** Kabul (2026-12-18, B0). Barındırma ve KVKK maddeleri bu kayıttan ayrıldı: [0020](0020-barindirma-kvkk-ve-veri-yasam-dongusu.md) (Önerildi, danışman onayı bekliyor).
- **Tarih:** 2026-12-12 (öneri), 2026-12-18 (B0'da kesinleşti)
- **Aşama:** B0

## Bağlam

Dal 2 şunları gerektirir: takma adlı hesap ve ebeveyn onayı, tur yükleme ve sunucuda yeniden puanlama, haftalık ve tüm zamanlar sıralamaları (pencere fonksiyonları), içerik paketi dağıtımı, yapay zekâ çağrılarının sunucudan yapılması. Ekip Dart biliyor; istemci ile sunucunun aynı puanlama kodunu (`ilim_core`) paylaşması hile önleme için önemli.

## Seçenekler

| Seçenek | Artı | Eksi |
|---|---|---|
| **Serverpod + PostgreSQL** | Dart uçtan uca; `ilim_core` sunucuda aynen kullanılır; üretilen istemci; PostgreSQL'in `RANK`, `PERCENT_RANK` gibi pencere fonksiyonları | Kendi barındırma ve işletim yükü |
| Firebase (Auth + Firestore + Functions) | Hızlı başlangıç, yönetilen | Sıralama sorguları ve sunucu puanlaması için ek iş; Functions'ta Dart yok; çocuk verisi ve KVKK aktarım değerlendirmesi |
| Supabase (PostgreSQL) | SQL + yönetilen kimlik | Sunucu mantığı TypeScript/SQL; puanlama kodu ikiye bölünür |
| Dart Frog / Shelf + PostgreSQL | Hafif, esnek | ORM, göç, istemci üretimi elle |

## Karar

Serverpod **4.2.0** + PostgreSQL. B0'da doğrulananlar (kaynak: `docs/arastirma/2026-12-18-b0-surum-dogrulama.md`):

- **Sürüm sabitleme:** bütün `serverpod*` paketleri ve `serverpod_cli` tam olarak 4.2.0'dır (caret yok). Sürüm tutarlılığını `tool/sunucu_kontrol.sh` (a) adımı denetler; yükseltme prosedürü [ADR 0019](0019-dal-2-bagimlilik-cozumlemesi-ve-paket-yerlesimi.md)'dadır. 4.2.0, pub.dev'in 2026-12-18'deki en güncel kararlı sürümüdür.
- **Flutter ve Dart yükseltilmez.** Serverpod 4.2.0 Dart `^3.12.2` ister; projenin Dart 3.14.3 ve Flutter 3.50.3 sürümleri bunu karşılar.
- **PostgreSQL en az 16** (Serverpod 4.2.0 gereği). Geliştirme ve test, Serverpod'un **gömülü PostgreSQL**'ini (16.13) kullanır: Docker gerekmez. `docker-compose.yaml` (`postgres:17`) yalnız isteğe bağlı bir alternatiftir. `staging` ve `production` **harici** PostgreSQL kullanır (`dataPath` yoktur, `requireSsl: true`).
- **PostgreSQL 17 notu:** B0'da testler PG 16.13 üzerinde koşar. **Üretimde PG 17 seçilirse** (ya da 16'dan farklı bir ana sürüm kullanılacaksa) **dağıtımdan önce** CI'daki elle tetiklenen `sunucu-pg17` işi yeşil olmak zorundadır; bu iş B0'da yalnız yazıldı ve ilk gerçek koşusu yapılmadı. Serverpod Cloud'un PostgreSQL sürümü bilinmiyor [DOĞRULANMADI: kaynak sayfada yok, Serverpod'a sorulacak] (Cloud belgesinde sürüm geçmiyor; bkz. `docs/arastirma/2026-12-18-b0-surum-dogrulama.md` §6): Cloud seçilirse sürüm Serverpod'a sorulur ve test edilen sürümle karşılaştırılır.
- **Sunucu istemcinin puanına güvenmez:** cevapları ve süreleri alır, `ilim_core` ile yeniden puanlar, `runId` ile tekilleştirir. Ayrıntı ve güvenlik ilkeleri: [ADR 0021](0021-sunucu-hakemligi-puan-guvenligi-ve-turev-tablolar.md).
- **Paket yerleşimi:** `backend/` ayrı bir pub workspace kökü ve ayrı kilittir; sözleşme (`ilim_online_contracts`) bir Serverpod shared package'tır. Gerekçe ve kanıt: ADR 0019.

Önceki metindeki "Docker ile yerel geliştirme" ifadesi **düzeltildi**: yerel geliştirme gömülü PostgreSQL iledir, Docker isteğe bağlıdır.

### B0'da kesinleşecek denilen konular: durumları

| Konu | Durum |
|---|---|
| Serverpod sürümü ve workspace uyumu | Kesinleşti (4.2.0; ayrı workspace kökü, ADR 0019) |
| Barındırma sağlayıcısı ve konumu (KVKK yurt dışı aktarım) | **Kesinleşmedi**; ADR 0020, danışman onayı bekliyor |
| Yedekleme ve geri yükleme | Plan ADR 0020 ve `docs/14-sunucu-isletim.md` içinde; geri yükleme henüz denenmedi |
| Aylık maliyet tahmini | **Kesinleşmedi**; ADR 0020 (bilinmeyenler "araştırılacak") |

## Sonuçlar

- Puan formülü tek yerde: istemci ve sunucu aynı test vektörlerini geçer (`ilim_core_bridge_test` bütün vektörleri koşar).
- Barındırma Türkiye dışında olursa veri aktarım belgeleri ve aydınlatma metni buna göre hazırlanır (`docs/09-gizlilik-ve-magaza.md`, ADR 0020). Üretime dağıtım ADR 0020'nin danışman onayına kadar kapalıdır.
- Geri dönüş: sunucu yalnızca Dal 2'de olduğundan, seçim değişirse Dal 1 etkilenmez.
- Gömülü PostgreSQL yalnız geliştirme ve testtir; üretimle aynı ana sürüm olmayabilir (16 ↔ 17). Bu fark `sunucu-pg17` işi ve göç testleriyle yönetilir.

## İzleme

- [ ] `sunucu` ve `sunucu-pg17` CI işlerinin ilk gerçek koşusu (GitHub'da CI henüz çalışmadı).
- [ ] Üretim PostgreSQL ana sürümü seçilince bu kayıttaki PG 17 notu güncellenir.
