# Avatar çizim kaynak betikleri

Onaylı avatar çizimleri bu Node betikleriyle üretilir (Node 20+; ek paket yok). Uygulama ve testler bu klasörü kullanmaz; tek kaynak olarak `../<yuva>/*.svg`, `../parcalar.json` ve `../../avatars/*.svg` dosyaları okunur.

| Dosya | İçerik |
|---|---|
| `lib.mjs` | Ortak yol yardımcıları, katman tablosu, çocuk yerleşimleri, gövde eşlemeleri, `add` kaydı |
| `renk.mjs` | Ten, saç, palet ve sabit renkler |
| `taban.mjs`, `yuz.mjs` | Gövde, baş, yüz ifadeleri |
| `sac.mjs`, `baslik.mjs`, `sakal.mjs` | Saç (başlık altı dahil), başörtüsü ve şapkalar, sakal |
| `kiyafet.mjs`, `aksesuar.mjs` | Kıyafetler, aksesuarlar |
| `zemin.mjs`, `amblem.mjs` | Zeminler; amblem motif, çerçeve, desen |
| `kur.mjs` | Parçaları birleştirme; `emit()` SVG, `manifest.json` ve `renkler.json` yazar |
| `tablo.mjs` | `emit()` çağırır ve gözle denetim sayfaları (HTML) üretir |
| `figur.mjs` | 16 hazır figür (10 karakter, 6 amblem) |
| `mantik.mjs` | Saç × başlık çizim seçimi denetimi |

## Üretim

```bash
cd design/assets/avatar-parts/kaynak
node tablo.mjs && node figur.mjs && node mantik.mjs   # çıktı: kaynak/cikti/ (depoya girmez)
```

Başka bir klasöre yazmak için `CIKTI=<klasör>`. Sonra:

1. `cikti/svg/<yuva>/` dosyaları `../<yuva>/` altına, `cikti/figures/` dosyaları `../../avatars/` altına kopyalanır.
2. Yeni parça ya da çizim varsa `cikti/manifest.json`'daki bilgi `../parcalar.json`'a işlenir (kişi adları `figure.` önekiyle; `covers` parça düzeyinde; `incompatibleWith` yalnız `parcalar.json`'dadır) ve `../lisanslar.json`'a kayıt eklenir. Kimlikler yeniden kullanılmaz; `packages/ilim_core/test/avatar/catalog_v1_ids.txt` sırası `parcalar.json` ile aynıdır.
3. Renk değiştiyse `design/tokens/ilim-yolu.tokens.json` ve `IyAvatarColors` birlikte güncellenir. Uygulamanın renk kaynağı tokenlardır; `renk.mjs` onlarla aynı tutulur.
4. Depo kökünde üreticiler çalıştırılır (komutlar `tool/svg_kontrol.sh` başlığında) ve `bash tool/kapi.sh`.
