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

## Yerel koda gömülü üçüncü taraf kod

Paketlerin kök `LICENSE` dosyası (ve Flutter'ın `NOTICES` dosyası) bunları kapsamaz. Metinler `packages/ilim_ui/assets/licenses/` altında paket kaynağından birebir kopyadır ve `registerIlimUiLicenses()` ile lisans ekranına eklenir; `test/licenses/licenses_test.dart` farkı ve paket yükseltmesini yakalar.

| Ad | İçinde olduğu kitaplık | Lisans |
|---|---|---|
| Signalsmith Stretch | `libflutter_soloud_plugin.so` | MIT |
| Signalsmith Linear | `libflutter_soloud_plugin.so` | MIT |
| PFFFT / FFTPACK | `libflutter_soloud_plugin.so` | FFTPACK (BSD benzeri; ikili dağıtımda bildirim ister) |
| SoLoud | `libflutter_soloud_plugin.so` | zlib/libpng |
| Android JNI başlığı (jni) | `libdartjni.so` | Apache-2.0 (tam metin Flutter `NOTICES` içinde de bulunur) |

## Android bileşenleri (Apache-2.0)

AndroidX, Kotlin, kotlinx.coroutines, relinker, Guava `listenablefuture`, JetBrains annotations ve JSpecify. Bileşen listesi ve sürümler `docs/arastirma/a7-bagimlilik.md` Gradle tablosundadır; lisans ekranında tek "Android bileşenleri" kaydı olarak Apache-2.0 tam metniyle görünür. Metin `androidx.exifinterface` 1.4.1 AAR'ındaki `LICENSE.txt` kopyasıdır (`packages/ilim_ui/assets/licenses/apache-2.0.txt`). AAR/JAR'larda NOTICE dosyası yoktur.

## Görseller

| Varlık | Yol | Lisans / sahibi | Not |
|---|---|---|---|
| 10 karakter avatarı | `design/assets/avatars/{kiz-basortulu, kiz-sacli, erkek-cocuk, erkek-kivircik, genc-kiz, genc-erkek, kadin-basortulu, erkek-sakalli, dede, nine}.svg` | İlim Yolu projesi (özgün çizim); proje sahibine ait, tüm hakları saklıdır | B6 parça kümesinden kurulur (kaynak betiği: `design/assets/avatar-parts/kaynak/`); atıf gerekmez |
| 6 amblem | `design/assets/avatars/amblem-{kandil, lale, hilal, kitap, kubbe, hatem}.svg` | Projeye özgü (bu tasarım çalışmasında üretildi) | – |
| Oyun deseni | `design/assets/patterns/oyun-desen.svg` | Projeye özgü | 8 köşeli yıldız (hatem) tekrarı |
| Uygulama ikonu ve açılış amblemi | `design/ikon/` (üretici `uret.mjs`), Android `res/`, iOS `Assets.xcassets` | Projeye özgü | Kaynak: `amblem-kitap.svg` (seçenek A) ve Oyun ana ekran logosu (seçenek B); atıf gerekmez |
| Modern filigranı | `design/assets/patterns/modern-yildiz.svg` | Projeye özgü | – |
| Cam zemini (statik) | `design/assets/backgrounds/nur-gece.jpg`, `nur-gunduz.jpg` | Projeye özgü; "Nur Örgüsü" üretken sanat çalışmasından (tohum 12345) | Pil dostu kalitede canlı zeminin yerine |
| Üretken sanat kaynağı | `design/uretken-sanat/nur-orgusu.html` | Projeye özgü; p5.js (LGPL-2.1) çalışma anında CDN'den yüklenir | Uygulamaya girmez; yalnızca görsel referans |

## Sesler

Dosyalar `packages/ilim_audio/assets/sounds/` altındadır; adlar, süreler ve hazırlama kuralları `packages/ilim_audio/docs/OKU-BENI.md`'dedir. Hepsi `tool/ses_uret.py` ile üretilir (sentez, kırpma, perde değiştirme, katmanlama, düzey eşitleme; yeni dosyalar kaynaktan "üretilmiş"tir).

- **Kenney** = [Interface Sounds](https://opengameart.org/content/interface-sounds), Kenney (kenney.nl), CC0.
- **australwaves** = [CC0 Nature, Rain & Water Ambiences](https://opengameart.org/content/cc0-nature-rain-water-ambiences-11-long-field-recordings-%C2%B7-52-min), yükleyen: yörgen, saha kaydı, CC0.

İzin verilen lisanslar: CC0 (Kenney, ChipTone) ve CC0 / atıflı CC BY (Freesound). **NC (ticari olmayan) lisanslı ses ve BBC ses efektleri kullanılmaz.** Atıflı bir ses eklenirse atıf metni "Künye ve lisanslar" ekranına da eklenir.

| Dosya | Olay | Kaynak | Lisans | Atıf gerekli mi? | Durum |
|---|---|---|---|---|---|
| `start.wav` | Başlat | Kenney `confirmation_002` | CC0 1.0 | Hayır | eklendi (cihazda dinlenecek) |
| `countdown_tick.wav` | Geri sayım 3, 2 | Kenney `glass_002` | CC0 1.0 | Hayır | eklendi (cihazda dinlenecek) |
| `countdown_last.wav` | Geri sayım 1 | Kenney `glass_001` (perde yükseltilmiş) | CC0 1.0 | Hayır | eklendi (cihazda dinlenecek) |
| `correct.wav` | Doğru | Üretilmiş: `tool/ses_uret.py` sentezi (projeye özgü) | Projeye özgü (tüm hakları saklı) | Hayır | eklendi (cihazda dinlenecek) |
| `wrong.wav` | Yanlış | Kenney `bong_001` | CC0 1.0 | Hayır | eklendi (cihazda dinlenecek) |
| `time_up.wav` | Süre doldu | Kenney `question_004` | CC0 1.0 | Hayır | eklendi (cihazda dinlenecek) |
| `streak_x2.wav` | Seri x2 | Üretilmiş: `tool/ses_uret.py` sentezi (projeye özgü) | Projeye özgü (tüm hakları saklı) | Hayır | eklendi (cihazda dinlenecek) |
| `streak_x3.wav` | Seri x3 | Üretilmiş: `tool/ses_uret.py` sentezi (projeye özgü) | Projeye özgü (tüm hakları saklı) | Hayır | eklendi (cihazda dinlenecek) |
| `streak_x4.wav` | Seri x4 | Üretilmiş: `tool/ses_uret.py` sentezi (projeye özgü) | Projeye özgü (tüm hakları saklı) | Hayır | eklendi (cihazda dinlenecek) |
| `streak_x5.wav` | Seri x5 | Üretilmiş: `tool/ses_uret.py` sentezi (projeye özgü) | Projeye özgü (tüm hakları saklı) | Hayır | eklendi (cihazda dinlenecek) |
| `streak_x6.wav` | Seri x6 | Üretilmiş: `tool/ses_uret.py` sentezi (projeye özgü) | Projeye özgü (tüm hakları saklı) | Hayır | eklendi (cihazda dinlenecek) |
| `bonus_drop_landed.wav` | Bonus damlası bara indi | Üretilmiş: `tool/ses_uret.py` sentezi (projeye özgü) | Projeye özgü (tüm hakları saklı) | Hayır | eklendi (cihazda dinlenecek) |
| `bar_filled.wav` | Bar doldu | Üretilmiş: `tool/ses_uret.py` sentezi (projeye özgü) | Projeye özgü (tüm hakları saklı) | Hayır | eklendi (cihazda dinlenecek) |
| `bar_overflowed.wav` | Bar taştı | Üretilmiş: `tool/ses_uret.py` sentezi (projeye özgü) | Projeye özgü (tüm hakları saklı) | Hayır | eklendi (cihazda dinlenecek) |
| `star_lit.wav` | Yıldız yandı | Üretilmiş: `tool/ses_uret.py` sentezi (projeye özgü) | Projeye özgü (tüm hakları saklı) | Hayır | eklendi (cihazda dinlenecek) |
| `round_end.wav` | Tur sonu | Kenney `confirmation_001`, `_004` (üretilmiş: katmanlı) | CC0 1.0 | Hayır | eklendi (cihazda dinlenecek) |
| `button_tap.wav` | Düğme dokunuşu | Üretilmiş: `tool/ses_uret.py` sentezi (projeye özgü) | Projeye özgü (tüm hakları saklı) | Hayır | eklendi (cihazda dinlenecek) |
| `answer_select.wav` | Şık seçme | Üretilmiş: `tool/ses_uret.py` sentezi (projeye özgü) | Projeye özgü (tüm hakları saklı) | Hayır | eklendi (cihazda dinlenecek) |
| `badge_earned.wav` | Rozet kazanma | Kenney `confirmation_001`, `_004` (üretilmiş: katmanlı) | CC0 1.0 | Hayır | eklendi (cihazda dinlenecek) |
| `background_nature` (`.mp3` ya da `.wav`) | Arka plan: Doğa | australwaves `05_Ocean_Surf_Chuburna` + `08_Autumn_Forest_Morasko` (üretilmiş: karışım, döngü) | CC0 1.0 | Hayır | eklendi (cihazda dinlenecek) |
| `background_soft_tone` (`.mp3` ya da `.wav`) | Arka plan: Yumuşak ton | Üretilmiş: `tool/ses_uret.py` sentezi (projeye özgü) | Projeye özgü (tüm hakları saklı) | Hayır | eklendi (cihazda dinlenecek) |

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

## B6 avatar parçaları

| Varlık | Yol | Lisans / sahibi | Not |
|---|---|---|---|
| Avatar parçaları (taban gövde ve baş, yüz, saç, başlık, kıyafet, aksesuar, zemin, amblem çerçeve/desen/motif) | `design/assets/avatar-parts/<yuva>/<kimlik>.svg` | İlim Yolu projesi (özgün çizim); proje sahibine ait, tüm hakları saklıdır | Dış kaynaktan kopyalama yok, atıf gerekmez. Parça başına kayıt: `design/assets/avatar-parts/lisanslar.json` (`eserSahibi`, `lisans`, `atifSarti`, `atifMetni`, `degistirmeIzni`, `ticariKullanim`, `kaynak`). Çizimi olan her parçanın kaydı olduğunu `tools/svg_kod` testi zorunlu kılar |
| Parça kataloğu ve renk yer tutucuları | `design/assets/avatar-parts/parcalar.json` | Projeye özgü | Katalog v1'in tek kaynağı; ilim_core ve ilim_ui kodu buradan üretilir |

Parça çizimleri kullanıcı tarafından onaylanmıştır. Çizim kaynak betikleri `design/assets/avatar-parts/kaynak/` klasöründedir (bkz. oradaki `OKUBENI.md`). Yeni eklenen her çizim için `lisanslar.json` kaydı zorunludur (kayıtsız çizim testten geçmez).
