# 0011 · Material bileşenleri `material_ui` paketinden

- **Durum:** Kabul
- **Tarih:** 2026-12-13
- **Aşama:** A0

## Bağlam

Projede kullanılan Flutter 3.50.3'te `package:flutter/material.dart` kullanımdan kaldırılmış olarak işaretlidir; analiz uyarıları hata sayıldığı için kullanılamaz. Material kütüphanesi Flutter ekibinin `material_ui` paketine taşınmıştır. `flutter create` şablonu, `gen-l10n` ve go_router 18 bu paketi kullanır.

## Seçenekler

| Seçenek | Artı | Eksi |
|---|---|---|
| `material_ui` | Resmî ve güncel yol; go_router ile aynı türler | Sürümü Flutter'dan ayrı izlenir |
| `package:flutter/material.dart` + uyarıyı susturmak | Ek paket yok | Kaldırılacak API; go_router ile iki ayrı `Theme` türü oluşur |

## Karar

Bütün paketler `package:material_ui/material_ui.dart` import eder. Yerelleştirme temsilcileri de `material_ui`'den gelir (`AppLocalizations.localizationsDelegates`); `flutter_localizations` içindeki eski Material temsilcileri eklenmez. A2 tema sistemi (`ThemeData`, `ThemeExtension`) bu paket üzerine kurulur.

## Sonuçlar

- Eski `package:flutter/material.dart` kullanan bir üçüncü taraf paket eklenirse `MaterialUiCompatibilityBridge` gerekebilir; paket seçerken bu denetlenir.
- `material_ui` sürüm yükseltmeleri golden görüntüleri değiştirebilir; yükseltme bilinçli yapılır.
