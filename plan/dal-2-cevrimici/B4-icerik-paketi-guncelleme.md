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

## B0'dan devredilenler (ADR 0021)

- **Tablo sahipliği:** B4 `pack_releases` tablosunu kurar. **`PackManifestDto`** bu aşamada eklenir (B0'da yok).
- **Cevap anahtarı yayını ve imza:** B2'nin en küçük biçimi sunucuda salt okunur içerik içe aktarmadır (`packVersion` → soru → doğru şık ve konu grubu; bilinmeyen `packVersion` reddedilir). B4 bunun **çevrimiçi yayınını, imzasını ve sürüm yönetimini** üstlenir; sunucunun cevap anahtarı kaynağı ile istemciye indirilen paket aynı `packVersion` ve aynı içerik özetine bağlanır. Dini içerik burada üretilmez: yalnız onaylı paket yayınlanır.
- Önkoşul B0'dır; ama B2 de bu aşamanın en küçük içe aktarma biçimine bağlıdır (B2 planına bakın).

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
