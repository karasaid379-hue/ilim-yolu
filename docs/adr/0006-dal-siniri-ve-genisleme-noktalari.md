# 0006 · İki dalın ayrılması ve genişleme noktaları

- **Durum:** Kabul
- **Tarih:** 2026-12-12
- **Aşama:** A0 (Dal 1), B0 (Dal 2)

## Bağlam

Proje iki ana kısımdan oluşuyor: önce tamamen çevrimdışı çalışan uygulama (Dal 1), sonra çevrimiçi özellikler (Dal 2). İstek açık: iki kısım **birbirini etkilemeyecek**, Dal 1 tek başına eksiksiz bir ürün olacak, Dal 2 ise Dal 1'i değiştirmeden eklenecek.

## Karar

1. **Bağımlılık yönü tek:** Dal 2 paketleri Dal 1'e yalnızca üç kapıdan bağlanır; Dal 1 paketleri Dal 2'yi hiç bilmez:
   - `package:ilim_core/ilim_core.dart` (saf Dart arayüzler, modeller, puanlama, niyet sözleşmesi; sunucu da aynı kodu kullanır),
   - `package:ilim_features/module_api.dart` (Flutter genişleme yüzeyi; ADR 0009),
   - `package:ilim_ui/ilim_ui.dart` (tasarım sistemi barrel'ı: tema, tokenlar, bileşenler; Dal 2 ekranları Dal 1 ile aynı görünsün diye). `ilim_ui`'nin `src/` iç dosyaları import edilmez.
   Dal 2, `ilim_offline_data`, `ilim_audio` ve `ilim_l10n` paketlerini doğrudan import etmez; kendi metinleri kendi ARB dosyasındadır (`ilim_online_features/lib/l10n`). Ek (B5, 2026-12-19): `ilim_ui` barrel'ı bu listeye B5'te yazılı olarak eklendi; kullanım B0'dan beri vardı.
2. **Genişleme noktaları Dal 1'de baştan vardır:** `FeatureModule` (rota, ana ekran kartı, ayar bölümü, sıralama kaynağı, niyet ayrıştırıcı), `OutboxReader`, `ContentPackSource`, `IntentParser`, `Clock`.
3. **Outbox Dal 1'de kurulur:** her biten tur, cihazda `outbox` tablosuna yazılır. Dal 1 bunu kimseye göndermez; Dal 2 ancak kullanıcı izin verirse okur ve gönderir.
4. **İki giriş noktası:** `main_offline.dart` (Dal 1 mağaza yapısı, modül listesi boş) ve `main_online.dart` (Dal 2, `OnlineModule` kaydı). Mağazaya ilk çıkan sürüm çevrimdışı yapıdır.
5. **Denetim:** `tool/sinir_kontrol.sh` Dal 1 paketlerinde Dal 2 importunu, ağ/analitik/reklam paketlerini ve `main_online.dart` dışında çevrimiçi kodun bağlanmasını yakalar; `tool/kapi.sh` her aşama sonunda çalışır.

## Sonuçlar

- Dal 2 geliştirilirken Dal 1'in testleri ve golden görüntüleri değişmemelidir; değişirse bu bir sınır ihlalidir.
- Dal 2 kapatılsa veya hiç yapılmasa bile Dal 1 eksiksiz kalır.
- `FeatureModule` içindeki Flutter türleri (`RouteBase` vb.) `ilim_features` içindeki ince bir sarmalayıcıda tanımlanır; çekirdek arayüz saf Dart kalır (A0'da ayrıntı ADR'si).
