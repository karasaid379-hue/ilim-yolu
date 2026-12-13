# 0009 · `FeatureModule` çekirdeği ve Flutter sarmalayıcısı

- **Durum:** Kabul
- **Tarih:** 2026-12-13
- **Aşama:** A0

## Bağlam

ADR 0006 genişleme noktalarının Dal 1'de baştan bulunmasını ister. `FeatureModule`; rota, ana ekran kartı ve ayar bölümü gibi Flutter türleri taşır, ancak `ilim_core` saf Dart'tır ve Flutter'a bağımlı olamaz.

## Seçenekler

| Seçenek | Artı | Eksi |
|---|---|---|
| (a) Saf çekirdek `ilim_core`'da, Flutter sarmalayıcısı `ilim_features`'ta | Çekirdek saf kalır, tipler güvenli | Dal 2 arayüz paketi `ilim_features`'tan da bir şey import eder |
| (b) Her şey `ilim_core`'da, Flutter türleri yerine `Object` | Tek arayüz | Tip güvenliği kaybolur, her kullanımda dönüştürme gerekir |
| (c) Ayrı `ilim_module_api` paketi | Sınır paket düzeyinde görünür | Tek bir arayüz için fazladan paket |

## Karar

(a) seçildi.

- `ilim_core.FeatureModule`: `id`, `leaderboardSources`, `intentParser`, `init(ModuleContext)`.
- `ilim_features.UiFeatureModule implements FeatureModule`: `routes`, `homeCards`, `settingsSections`.
- `bootstrap` `List<UiFeatureModule>` alır.
- **Dal 2 istisnası:** `ilim_online_features`, `ilim_features` paketinden yalnızca `package:ilim_features/module_api.dart` dosyasını import eder. Bu kural B1'de `tool/sinir_kontrol.sh`'a eklenir.

ADR 0006'daki "Dal 2 yalnızca `ilim_core` arayüzlerine bağımlıdır" kuralı bu dar istisnayla birlikte okunur.

## Sonuçlar

- Çekirdek arayüz Flutter olmadan sınanabilir; sunucu tarafı da kullanabilir.
- `module_api.dart` dışa verdiği türlerle Dal 2'ye açık yüzeyi tanımlar; buradaki değişiklik Dal 2'yi etkiler.
- Gerekirse sarmalayıcı ileride ayrı pakete taşınabilir; yalnızca import yolu değişir.
