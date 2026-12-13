# 0004 · Dal 2 sunucusu: Serverpod + PostgreSQL

- **Durum:** Önerildi (B0'da kesinleşir)
- **Tarih:** 2026-12-12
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

## Karar (öneri)

Serverpod'un güncel kararlı 4.x sürümü + PostgreSQL, Docker ile yerel geliştirme. Sunucu, istemcinin gönderdiği puana güvenmez: cevapları ve süreleri alır, `ilim_core` ile yeniden puanlar, `run_id` ile tekilleştirir.

B0'da kesinleşecekler: barındırma sağlayıcısı ve konumu (KVKK yurt dışı aktarım şartları), yedekleme/geri yükleme, aylık maliyet tahmini, Serverpod sürümünün ve workspace uyumunun doğrulanması.

## Sonuçlar

- Puan formülü tek yerde: istemci ve sunucu aynı test vektörlerini geçer (sözleşme testi).
- Barındırma Türkiye dışında olursa veri aktarım belgeleri ve aydınlatma metni buna göre hazırlanır (`docs/09-gizlilik-ve-magaza.md`).
- Geri dönüş: sunucu yalnızca Dal 2'de olduğundan, seçim değişirse Dal 1 etkilenmez.
