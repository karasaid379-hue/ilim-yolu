# B4 · Soru paketi güncelleme

**Amaç:** Yeni onaylı soruların uygulama güncellemesi beklemeden indirilmesi; indirme başarısız olsa bile eski paketle çalışmaya devam.

**Önkoşul:** B0 (B1–B3 ile paralel yürüyebilir).

**Model ve efor (otomatik, `/asama-yurut`):** Plan `planlayici-opus-orta` (Opus · medium) · Uygulama `uygulayici-sonnet-orta` (Sonnet · medium).

**İlgili skill'ler:** `icerik-yazimi`, `cevrimdisi-sinir`.

## Kapsam

1. Sunucuda paket yayını: `icerik_cli build` çıktısı (`content.db` + `manifest.json`) imzalanır (Ed25519; özel anahtar yalnızca yayın makinesinde) ve `pack_releases` tablosuna kaydedilir.
2. Uygulama (`ContentPackSource` uygulaması): manifest kontrolü → indirme → sha256 ve imza doğrulama → geçici dosya → **atomik değiştirme** → eski paketi bir sürüm geri tutma (geri alma).
3. Şema sürümü uyumsuzsa indirme yapılmaz, kullanıcıya "uygulamayı güncelleyin" bilgisi verilir.
4. Mobil veri ayarı: yalnızca Wi-Fi'de indir (varsayılan açık).
5. Geri çekilen sorular (`geri_cekildi`) yeni pakette yoktur; cihaz geçmişindeki kayıtlar bozulmaz.

## Kabul ölçütleri

- [ ] Bozuk indirme, yanlış imza, yarım dosya senaryolarında eski paket kullanılmaya devam ediyor (testler).
- [ ] Paket değişimi sırasında yarışma oynanıyorsa değişim tur bitince yapılıyor.
- [ ] `main_offline` yapısı paketle birlikte gelen sürümle çalışıyor (gerileme testi).

## Kapı

`bash tool/kapi.sh` + sunucu testleri.

## Claude Code istemi

```
/asama-yurut B4
```
