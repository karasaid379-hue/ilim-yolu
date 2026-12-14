# Lisanslar ve künye kayıtları

Uygulamaya giren her yazı tipi, görsel, ses ve içerik kaynağı buraya yazılır. Uygulama içindeki "Künye ve lisanslar" ekranı bu tablodan beslenir. Yeni bir varlık eklerken satırını da ekleyin; lisansı belirsiz varlık eklenmez.

## Yazı tipleri (uygulama paketine gömülür)

| Yazı tipi | Kullanıldığı tema | Lisans | Kaynak | Yol (`packages/ilim_ui/assets/fonts/`) |
|---|---|---|---|---|
| Sora | Cam (başlık) | SIL Open Font License 1.1 | Google Fonts | `Sora/` |
| Plus Jakarta Sans | Cam (gövde) | SIL Open Font License 1.1 | Google Fonts | `PlusJakartaSans/` |
| Amiri | Cam (Arapça ifadeler) | SIL Open Font License 1.1 | Google Fonts | `Amiri/` |
| Baloo 2 | Oyun (başlık) | SIL Open Font License 1.1 | Google Fonts | `Baloo2/` |
| Nunito | Oyun (gövde) | SIL Open Font License 1.1 | Google Fonts | `Nunito/` |
| Instrument Serif | Modern (başlık) | SIL Open Font License 1.1 | Google Fonts | `InstrumentSerif/` |
| Manrope | Modern (gövde) | SIL Open Font License 1.1 | Google Fonts | `Manrope/` |

OFL metni her yazı tipiyle birlikte `packages/ilim_ui/assets/fonts/<Aile>/OFL.txt` olarak pakete konur (statik TTF, Latin alt kümesi; Amiri Arapça dahil; üretim: `tool/yazi_tipi_uret.py`) ve `registerIlimUiLicenses()` ile `LicenseRegistry`ye eklenir (uygulama açılışında, `bootstrap.dart`). Lisanslar A2'de yazı tipinin kendi deposundan (google/fonts) doğrulandı; hiçbirinde "Reserved Font Name" yok, bu yüzden alt küme alınabildi.

## Görseller

| Varlık | Yol | Lisans / sahibi | Not |
|---|---|---|---|
| 10 karakter avatarı | `design/assets/avatars/{kiz-basortulu, kiz-sacli, erkek-cocuk, erkek-kivircik, genc-kiz, genc-erkek, kadin-basortulu, erkek-sakalli, dede, nine}.svg` | Avataaars tasarımı: Pablo Stanley; "Free for personal and commercial use". DiceBear (`@dicebear/collection` 9.x) ile üretildi | Künye ekranında "Avataaars – Pablo Stanley" atfı. Başörtüsü ve kıyafet seçimleri bu projede ayarlandı |
| 6 amblem | `design/assets/avatars/amblem-{kandil, lale, hilal, kitap, kubbe, hatem}.svg` | Projeye özgü (bu tasarım çalışmasında üretildi) | – |
| Oyun deseni | `design/assets/patterns/oyun-desen.svg` | Projeye özgü | 8 köşeli yıldız (hatem) tekrarı |
| Modern filigranı | `design/assets/patterns/modern-yildiz.svg` | Projeye özgü | – |
| Cam zemini (statik) | `design/assets/backgrounds/nur-gece.jpg`, `nur-gunduz.jpg` | Projeye özgü; "Nur Örgüsü" üretken sanat çalışmasından (tohum 12345) | Pil dostu kalitede canlı zeminin yerine |
| Üretken sanat kaynağı | `design/uretken-sanat/nur-orgusu.html` | Projeye özgü; p5.js (LGPL-2.1) çalışma anında CDN'den yüklenir | Uygulamaya girmez; yalnızca görsel referans |

DiceBear kütüphanesinin ve Avataaars stilinin güncel lisans sayfasını yayından önce tekrar kontrol edin.

## Sesler (A6'da doldurulacak)

| Olay | Dosya | Kaynak | Lisans | Atıf gerekli mi? |
|---|---|---|---|---|
| Başlat | – | Kenney veya ChipTone | CC0 | Hayır |
| Doğru / Yanlış / Süre doldu | – | – | – | – |
| Arka plan: Doğa | – | Freesound (yalnızca CC0 veya CC BY) | – | CC BY ise evet |

## İçerik kaynakları

| Kaynak | Kullanım | Koşul |
|---|---|---|
| Diyanet İşleri Başkanlığı / TDV yayınları (İlmihal, Kur'an Meali, Hadislerle İslam) | Soru ve açıklama yazarken başvuru | Telifli: kendi cümlelerimizle yazılır, kısa alıntı + kaynak |
| TDV İslâm Ansiklopedisi | Doğrulama | Kaynak gösterilir |
| Risale-i Nur Külliyatı | Risale-i Nur soruları | Baskı ve yayınevi kayıtta; toplu alıntıdan önce lisans netleştirilir |
| HadeethEnc, hadith-api (fawazahmed0) | Hadis verisi (taslak içe aktarma) | Sürüm ve kaynak bilgisi korunur; hadith-api Unlicense |

## Motifler

| Dosya | Kaynak | Lisans |
|---|---|---|
| `assets/motifs/nur-yildizi-16.svg`, `assets/motifs/yildiz-5-faset.svg` | İlim Yolu ekibi için özgün çizim | Proje lisansı |
| `referans/nur-yildizi-referans.png` | Ürün sahibinin verdiği yön görseli | Uygulamaya girmez; yalnızca referans |
