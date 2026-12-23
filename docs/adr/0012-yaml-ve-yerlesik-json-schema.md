# 0012 · YAML soru kaynağı ve yerleşik JSON Schema doğrulayıcı

- **Durum:** Kabul
- **Tarih:** 2026-12-13
- **Aşama:** A1

## Bağlam

Sorular `content/sorular/*.yaml` dosyalarında yazılır; biçim `content/schema/soru.schema.json` (JSON Schema 2020-12) ile tanımlıdır. `tools/icerik_cli` bir Dal 1 paketidir: ağ bağımlılığı alamaz (`tool/yasak_paketler.txt`, geçişli denetim dahil).

## Seçenekler

| Seçenek | Artı | Eksi |
|---|---|---|
| `json_schema` paketi | Standardın büyük bölümü hazır | `http` paketine bağlı; Dal 1 sınırını bozar |
| Yerleşik alt küme doğrulayıcı | Bağımlılık yok, hata iletileri Türkçe ve alan yoluyla | Yalnızca kullanılan sözcükler; bakımı bizde |
| Kuralların tamamı Dart'ta | Tek yer | Şema dosyası belge olarak kalır, koddan ayrışır |

## Karar

Yerleşik alt küme doğrulayıcı: `tools/icerik_cli/lib/src/schema/json_schema_lite.dart`. İki gerçek şemanın (`soru`, `niyet`) kullandığı sözcükler desteklenir. Desteklenmeyen sözcük veya biçim sessizce geçilmez: araç hata verir, testler gerçek şemalarda böyle bir sözcük olmadığını denetler. Şemanın ifade edemediği kurallar (doğru şık aralığı, benzersiz kimlik, konu ağacı, onay alanları, `DOĞRULANACAK` notu) `validate/soru_kurallari.dart` içindedir.

## Sonuçlar

- Şemaya yeni bir sözcük eklemek doğrulayıcıya da eklemeyi gerektirir.
- Doğrulayıcı saf Dart'tır; A3'te niyet doğrulaması (`IntentValidator`) için `ilim_core`'a taşınabilir.
- YAML hataları `dosya:satır:sütun: HATA|UYARI [kod] mesaj` biçiminde raporlanır.
