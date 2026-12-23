# 0013 · content.db paket sözleşmesi

- **Durum:** Kabul
- **Tarih:** 2026-12-13
- **Aşama:** A1

## Bağlam

ADR 0003 soru paketini salt okunur bir SQLite dosyası olarak belirledi. Dosyayı `tools/icerik_cli` üretir, uygulama okur, B4'te sunucudan indirilecek. İki tarafın aynı şemaya, aynı Türkçe arama biçimine ve aynı bildirime uyması gerekir.

## Seçenekler

| Seçenek | Artı | Eksi |
|---|---|---|
| Şema tek yerde: drift dosyası, CLI aynı paketin yazıcısını kullanır | Sapma olamaz | `icerik_cli` `ilim_offline_data`'ya bağlanır |
| CLI kendi SQL'ini yazar | CLI bağımsız | İki şema elle eşlenir |

## Karar

- **Şema:** `packages/ilim_offline_data/lib/src/content/content.drift`. CLI `package:ilim_offline_data/content_pack_writer.dart` ile yazar. Bunun için `ilim_offline_data` saf Dart'tır.
- **Sürüm:** `ilim_core.contentSchemaVersion` hem `PRAGMA user_version` hem manifest `schemaVersion` olur. Paket yerinde güncellenmez; yeni şema yeni dosyadır.
- **Bildirim:** `manifest.json`: `packVersion`, `schemaVersion`, `questionCount`, `sha256`, `createdAt`, `dev`. Fazla veya eksik alan reddedilir.
- **Belirlenimcilik:** satırlar kimliğe göre sıralı, tek işlem, `optimize` ve `VACUUM`; dosyada zaman damgası yok. Aynı girdi ve `--pack-version` aynı baytları verir (`tool/icerik_kontrol.sh`).
- **Arama:** FTS5 sütunları ve `topic_aliases.alias_norm` `ilim_core.normalizeForSearch` çıktısıdır; sorgu `buildFtsQuery` ile aynı işlevden geçer. `topic_name`, konu grubunun ve alt konunun adını içerir.
- **İçerik:** yayın paketine yalnızca `onayli`; `--include-drafts` ile `taslak` ve `inceleme` de girer ve paket `dev` olur; `geri_cekildi` hiç girmez. Editör notları pakete girmez.
- **Kurulum:** `ContentPackInstaller` manifesti, SHA-256 özetini, şema sürümünü ve `dev` işaretini (hem manifest hem `pack_meta`) denetler. Geliştirme paketi yalnızca release olmayan yapıda kabul edilir. Reddedilen veya eksik pakette uygulama boş bir içerikle açılır ve neden `ContentPackState` ile bildirilir.

## Sonuçlar

- `content.drift` değişirse `contentSchemaVersion` artırılır ve paket yeniden üretilir.
- `normalizeForSearch` değişirse paket de yeniden üretilmelidir.
- Özet bütünlüğü denetler, kaynağı doğrulamaz; imzalı paket B4'tedir.
