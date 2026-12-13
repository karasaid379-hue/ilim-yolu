# 0002 · Durum yönetimi Riverpod 3, yönlendirme go_router

- **Durum:** Kabul
- **Tarih:** 2026-12-12
- **Aşama:** A0

## Bağlam

Ekranlar profile, temaya, ayarlara ve yarışma motorunun anlık durumuna (geri sayım, okuma, soru, geri bildirim) bağlı. Yarışma motoru saf Dart olmalı ki testleri hızlı ve deterministik olsun. Dal 2 modülleri çalışma anında yeni ekran ve kart ekleyebilmeli.

## Seçenekler

| Seçenek | Artı | Eksi |
|---|---|---|
| **Riverpod 3** | Derleme zamanı güvenli, test için kolay geçersiz kılma (override), Flutter'sız sağlayıcı testleri | Öğrenme eğrisi |
| Bloc | Açık olay/durum modeli | Daha çok şablon kod |
| Provider + ChangeNotifier | Basit | Büyüyen projede dağınıklık, test zorluğu |

Yönlendirme: **go_router** (bildirimsel, derin bağlantı, yönlendirme korumaları) ve Navigator 2.0'ı doğrudan kullanma seçenekleri karşılaştırıldı.

## Karar

Riverpod 3 + go_router. `RoundEngine` saf Dart sınıfıdır; Riverpod sağlayıcısı onu sarar, `Clock` ve `AudioService` enjekte edilir. Rotalar `FeatureModule.routes` ile genişletilebilir. Kod üretimi (riverpod_generator) ekip tercihine bırakılır, ama seçildiyse tüm pakette tutarlı kullanılır.

## Sonuçlar

- Widget testlerinde `ProviderScope(overrides: …)` ile sahte depolar ve sahte saat.
- Profil yoksa `/profil-olustur` yönlendirme koruması.
- Riverpod ve go_router'ın güncel ana sürümleri A0'da pub.dev'den doğrulanır; API değişiklikleri için resmî göç rehberleri okunur.
