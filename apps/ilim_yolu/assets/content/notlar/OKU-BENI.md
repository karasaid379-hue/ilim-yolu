# İçerik paketi

Bir üst klasördeki (`assets/content/`) `content.db` ve `manifest.json` üretilen
dosyalardır; depoya girmez (git yok sayar). Dosyalar yokken uygulama derlenir ve
"içerik yok" durumunda açılır.

Bu belge `notlar/` alt klasöründedir: Flutter bir varlık klasörünün yalnız
doğrudan içindeki dosyaları pakete koyar, alt klasörleri koymaz. Böylece belge
uygulamaya girmez ve git `assets/content/` klasörünü temiz kopyada da tutar.
`assets/content/` içine paketten başka dosya koymayın.

Geliştirme paketi (taslak sorular dahil), depo kökünden:

```bash
dart run tools/icerik_cli/bin/icerik_cli.dart build --include-drafts --out apps/ilim_yolu/assets/content
```

Geliştirme paketini yalnızca debug ve profile yapıları kabul eder; release yapısı
reddeder. Yayın derlemesinden önce bu klasörde geliştirme paketi bırakmayın:
reddedilse de dosya uygulamanın içine girer.
