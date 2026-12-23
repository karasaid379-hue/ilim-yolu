# A7: sürüm adayı kaydı

- **Tarih:** 2026-12-22
- **Commit:** `7be2106171b0ef257ed0cac6782c65f6a9bd11bf` (çalışma ağacında yalnız izlenmeyen, uygulamaya girmeyen üç B6 tasarım dosyası vardı)
- **Yapı:** `bash tool/yayin_derle.sh --deneme`, release, Flutter 3.50.3
- **Yayına girmez:** içerik yapay, imza deneme anahtarı, kimlik `.deneme`. Gerçek yayın paketi onaylı içerik ve upload key gelince üretilir.

| Paket | Bayt | SHA-256 |
|---|---|---|
| `ilim_yolu-deneme.apk` | 86.637.081 | `b3037531c026826ec24c17744294d47135527cc48f95841f0605c6e06d4ae3c5` |
| `ilim_yolu-deneme.aab` | 78.542.465 | `ad5acb76f6e6081de6835a33a6665527297bbc11d1581a891b988b9e4a90239a` |

Cihaza indirme tahmini (bundletool): arm64-v8a 14,87 MB, x86_64 15,23 MB, armeabi-v7a 14,63 MB. Tek mimarili arm64 APK yaklaşık 31,3 MB (hedef ≤ 35 MB).

## Bu adayda koşanlar

| Denetim | Sonuç |
|---|---|
| Yayın denetimi (hedef API, izinler, debug/galeri/Dal 2 izi, imza, içerik paketi, 21 ses) | geçti |
| 16 KB statik denetim (15 `.so`, zipalign, AAB, bundletool paketleri) | geçti |
| Bağımlılık raporu (APK ve AAB; 131 paket, her `.so` raporda) | geçti |
| Alt boyut bütçeleri (ses, yazı tipi, görsel, içerik) | geçti |
| Emülatör akışı, API 37 (4 KB sayfa) | geçti |
| Emülatör akışı, API 37 (**16 KB** sayfa, uyumluluk kipi kapalı) | geçti: art arda 3 temiz kurulum (ayrıntı aşağıda) |
| Emülatör akışı, API 24 (`minSdk`) | geçti |

## 16 KB emülatör koşuları

İmaj: `system-images;android-37.0;google_apis_playstore_ps16k;x86_64` (sürüm 8). `getconf PAGE_SIZE` = 16384, `bionic.linker.16kb.app_compat.enabled=false`, `pm.16kb.app_compat.disabled=true`.

| Koşu | Sonuç |
|---|---|
| 1 | **Düştü:** tur sırasında Android'in kendi "Process system isn't responding" penceresi ekranı kapattı. Uygulama hatası görülmedi; bilgisayarda ~1,2 GB boş bellek vardı ve ikinci bir emülatör çalışıyordu (olası neden) |
| 2, 3, 4 | Geçti: profil, 10/10 cevaplı tur, sonuç, ses motoru, kapat/aç, veritabanından okuma; günlükte çökme ya da kütüphane bağlama hatası yok |

## Aynı commit'in başka yapıları

- `offline_smoke_test` (debug, geliştirme paketi): API 37, API 37 (16 KB) ve API 24'te 3/3 geçti.
- Tam kapı (`KAPI_MANIFEST=1 bash tool/kapi.sh`): commit'ten hemen önce aynı kodla yeşil; kapıdan sonra yalnız belgeler değişti.
- Sorgu ölçümü (`a7-performans.md`, koşu 4): commit'ten önce; sonra uygulamada yalnız tur ekranının kaydırma anahtarı değişti, veri katmanı değişmedi.

## Koşmayanlar (B7)

ARM64 16 KB, üç telefon, cihazda açılış ve kare ölçümü, iOS.
