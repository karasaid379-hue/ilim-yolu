# 0001 · Tek depo, Dart pub workspace

- **Durum:** Kabul
- **Tarih:** 2026-12-12
- **Aşama:** A0

## Bağlam

Uygulama, saf Dart çekirdek, veri katmanı, arayüz kütüphanesi, ses servisi, içerik aracı ve (Dal 2'de) sunucu ile paylaşılan sözleşmelerden oluşuyor. Dört kişilik bir öğrenci ekibi bunları tek yerde, tek komutla test edebilmeli. Dal 1 ile Dal 2'nin birbirine sızmaması paket sınırlarıyla denetlenebilir olmalı.

## Seçenekler

| Seçenek | Artı | Eksi |
|---|---|---|
| Tek Flutter paketi, klasörlerle ayrım | Basit | Sınırlar denetlenemez; Dal 2 kodu Dal 1'e kolayca sızar |
| Çok depo | Kesin ayrım | Sürüm eşleme ve ortak değişiklik zahmetli |
| **Tek depo + Dart pub workspace** | Tek `pub get`, ortak kilit dosyası, paket sınırları gerçek | Workspace özelliğini ekip öğrenmeli |
| Tek depo + yalnızca Melos | Olgun betik desteği | Bağımlılık çözümü paket başına; workspace ile birlikte kullanılabilir |

## Karar

Kök `pubspec.yaml` içinde `workspace:` listesi; her paket `resolution: workspace`. Yapı: `apps/ilim_yolu`, `packages/ilim_core`, `packages/ilim_offline_data`, `packages/ilim_ui`, `packages/ilim_audio`, `packages/ilim_features`, `tools/icerik_cli`; Dal 2'de `packages/ilim_online_*` ve `backend/`. Görev betikleri `tool/` altında bash; Melos isteğe bağlıdır. Paket sürümleri pub.dev'den doğrulanır, tahmin edilmez.

## Sonuçlar

- `tool/sinir_kontrol.sh` paket importlarını tarayarak Dal sınırını denetler.
- Workspace'in gerektirdiği en düşük Dart SDK sürümü kök `pubspec.yaml`'da sabitlenir.
- Serverpod'un kendi proje yapısı (B0) workspace'e uymazsa `backend/` ayrı tutulur; paylaşılan tipler `ilim_online_contracts` paketiyle taşınır.
