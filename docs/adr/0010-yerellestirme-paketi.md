# 0010 · Yerelleştirme ayrı pakette: `ilim_l10n`

- **Durum:** Kabul
- **Tarih:** 2026-12-13
- **Aşama:** A0

## Bağlam

Kullanıcıya görünen metinler ARB dosyalarında tutulur. Ekranlar `ilim_features` paketindedir ve bir paket uygulamayı (`apps/ilim_yolu`) import edemez; ARB uygulamada kalırsa ekranlar üretilen `AppLocalizations` sınıfına erişemez.

## Seçenekler

| Seçenek | Artı | Eksi |
|---|---|---|
| Ayrı `packages/ilim_l10n` | Hem uygulama hem ekranlar erişir; tek kaynak | Fazladan bir paket |
| ARB `ilim_features` içinde | Paket eklenmez | Metinler ekranlara bağlanır, başka paket onlara ulaşmak için ekranları da alır |
| ARB uygulamada, metinler parametreyle aşağı taşınır | Flutter'ın varsayılan düzeni | Her ekran için uzun parametre zinciri |

## Karar

ARB dosyaları ve üretilen `AppLocalizations` `packages/ilim_l10n` içindedir (`lib/l10n`, üretilen dosyalar `lib/l10n/gen` altında ve depoda). `ilim_features` ve uygulama bu pakete bağımlıdır. `ilim_ui` bileşenleri metni parametre olarak alır.

Dal 2 kendi metinleri için kendi ARB dosyasını kullanır; ortak bir metinde düzeltme gerekirse `ilim_l10n`'a Dal 1 değişikliği olarak eklenir.

## Sonuçlar

- `tool/kapi.sh` analizden önce `flutter gen-l10n` çalıştırır.
- `ilim_l10n` bir Dal 1 paketidir ve sınır kontrolüne dahildir.
