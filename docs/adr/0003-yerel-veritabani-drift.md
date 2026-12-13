# 0003 · Yerel veritabanı: drift + sqlite3, iki ayrı veritabanı

- **Durum:** Kabul
- **Tarih:** 2026-12-12
- **Aşama:** A1

## Bağlam

Uygulama tamamen çevrimdışı çalışmalı: binlerce soru, filtreli rastgele seçim, Türkçe arama, profil ve tur geçmişi. İçerik ekibi soru bankasını koddan bağımsız güncelleyebilmeli; Dal 2'de içerik paketleri indirilebilmeli. Kullanıcı verisi içerik güncellemelerinden etkilenmemeli.

## Seçenekler

| Seçenek | Artı | Eksi |
|---|---|---|
| **drift + sqlite3** | Tip güvenli SQL, göç araçları, FTS5, işlemler (transaction), test için bellek içi veritabanı | Kod üretimi adımı |
| Isar / Hive / ObjectBox | Hızlı anahtar-değer veya nesne deposu | Karmaşık filtre ve tam metin aramada zayıf; içerik paketini dışarıda üretmek zor |
| JSON dosyaları | Basit | Arama, filtre ve tutarlılık elle yazılır |

## Karar

drift + sqlite3. İki veritabanı:

- **content.db**: salt okunur, `tools/icerik_cli` tarafından YAML'dan deterministik üretilir, `manifest.json` (sürüm, sha256) ile gelir. Güncelleme = dosyayı değiştirmek (B4'te imzalı paket). Ayrıntı: [0013](0013-content-db-sozlesmesi.md).
- **user.db**: profiller, ayarlar, turlar, cevaplar, rozetler ve `outbox`. Göçler sürümlü ve testli.

Tur kaydı, cevaplar ve outbox kaydı **tek işlemde** yazılır. FTS5 araması Türkçe karakterlerle test edilir.

## Sonuçlar

- İçerik paketi değişince kullanıcı verisi korunur; soru kimlikleri değişmez olduğu için geçmiş turlar bozulmaz.
- Dal 2 outbox'ı yalnızca `OutboxReader` arayüzüyle okur; tabloya doğrudan erişmez.
- drift ve sqlite3 paketlerinin güncel sürümleri ve FTS5 için belgelenmiş yol A1'de doğrulanır.
