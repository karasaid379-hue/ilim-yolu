# İlerleme

Her aşama bitince bu dosyayı güncelle: durum, tarih, kısa özet, kapı sonucu. Durumlar: `bekliyor`, `sürüyor`, `tamam`, `ertelendi`.

## Dal 1 – Çevrimdışı

| Aşama | Başlık | Durum | Tarih | Kapı | Not |
|---|---|---|---|---|---|
| A0 | İskelet, araçlar ve kurallar | tamam | 2026-12-13 | yeşil | Workspace, sınır betiği, l10n, CI ve inceleme düzeltmeleri. Emülatörde açılış kullanıcı tarafından Android Studio'da doğrulandı. Plan: planlayici-opus, uygulama: uygulayici-sonnet-orta |
| A1 | İçerik şeması ve soru paketi hattı | tamam | 2026-12-13 | yeşil (emülatör testi dahil) | validate/stats/build, content.db (FTS5) + user.db, depolar, paket kurucu. Plan: planlayici-opus, uygulama: uygulayici-sonnet; inceleme ve içerik denetimi iş akışıyla |
| A2 | Tasarım sistemi ve üç tema | tamam | 2026-12-14 | yeşil (Windows golden ve emülatörde çevrimdışı gerileme dahil); **açık: 60 fps gerçek cihaz ölçümü (kabul ölçütü 9)** | 7 ThemeExtension, gömülü OFL yazı tipleri, 25 bileşen (rozet v3; puan barı v4: üç sekiz kollu yıldız eşiği, taşma sağdan sola, seri bonusu düşen yıldız), CamZemin v3, OyunDesen, ModernFiligran, VisualQuality, debug galerisi, SVG kod üretici; ekran denetiminde doğrulanan 65 fark düzeltildi. Plan: planlayici-opus, uygulama: uygulayici-sonnet-orta + uygulayici-opus (bar, rozet, damla, CamZemin, performans); denetim: tasarim-denetcisi, kod-inceleyici, ultracode ekran+test |
| A3 | Profil, ana ekran ve Akıllı Rehber (çevrimdışı) | bekliyor | | | |
| A4 | Yarışma motoru | bekliyor | | | |
| A5 | Sonuç, geçmiş ve cihaz sıralaması | bekliyor | | | |
| A6 | Ses ve erişilebilirlik | bekliyor | | | |
| A7 | Test, performans ve mağaza hazırlığı | bekliyor | | | |

Dal 1 tamam mı? **Hayır** (A0–A7 "tamam" ve son kapı yeşil olunca "Evet" yap).

## Dal 2 – Çevrimiçi

Erken YZ hattı (hoca sunumu için): B0, B5 ve isteğe bağlı B6 (13 yaş ve üstü), A3 "tamam" olunca başlayabilir (ADR 0008). Sunum rehberi: `docs/13-yapay-zeka-sunumu.md`.

| Aşama | Başlık | Durum | Tarih | Kapı | Not |
|---|---|---|---|---|---|
| B0 | Sunucu ve veritabanı | bekliyor | | | |
| B1 | Anonim hesap ve ebeveyn onayı | bekliyor | | | |
| B2 | Tur yükleme ve sunucuda puanlama | bekliyor | | | |
| B3 | Küresel sıralamalar | bekliyor | | | |
| B4 | Soru paketi güncelleme | bekliyor | | | |
| B5 | Akıllı Rehber (çevrimiçi) ve açıklamalar | bekliyor | | | |
| B6 | Yapay zekâ avatarı | bekliyor | | | |
| B7 | İzleme, yük testi ve yayın | bekliyor | | | |

## Sonraya kalanlar

- A2 incelemesi (2026-12-14): metin ölçeği 1.6'da "Taştı" etiketi alt satıra sarılırsa bar kayabilir; yerini baştan ayır.
- A2 incelemesi (2026-12-14): sağ uçtaki taşma parıltısı cam kartın kenarında kırpılabilir; cihazda bak.
- A2 incelemesi (2026-12-14): cam kenarı her boyamada yeniden hesaplanıyor (`iy_glass_rim.dart`, süre barı); 60 fps ölçümüyle birlikte ele al.
- A7: iOS yedekten hariç tutma kodu (`AppDelegate.swift`) Windows'ta derlenemedi; macOS'ta derle ve cihazda doğrula.
- A7: birleşik release manifestinde izin denetimi (kaynak manifest taraması eklenti izinlerini görmez); yayın imzası.
- B1'den önce karar: çevrimdışı ve çevrimiçi yapı flavor ile mi, ayrı uygulama klasörüyle mi ayrılacak (Dal 2 eklentileri çevrimdışı APK'ya girmemeli).
- B1: Dal 2'nin yalnızca `package:ilim_features/module_api.dart` import etmesi kuralı betiğe eklenecek; uygulama `test/` altında çevrimiçi testler için muafiyet.
- `jq` kurulu değil: biçimlendirme hook'u çalışmıyor.
- CI henüz GitHub'da çalışmadı.
- İçerik (editör): `hadis-0006`'da "DOĞRULANACAK" notu yok, onay koruması bu kayıtta çalışmaz; açıklama ve derecesi docs/05'teki ihtilafı yansıtmıyor.
- İçerik (editör): `hadis-0001..0005` tercümeleri doğrulanmadı; çoğu kaynakta cilt/sayfa eksik; Fidan için 3 soru 4 şıklı.
- İçerik (politika): künye alanları en az iki harf / numara en az bir rakam ister (`kunye-eksik`); `kaynak.eser` için `--` gibi yer tutucular hâlâ geçiyor.
- A3: veri hatası ekranının metni ekipçe gözden geçirilmeli.
- A2 (cihaz): orta segment Android cihazda galeri profil modunda 60 fps ölçümü; sonuç `docs/arastirma/a2-performans.md` (30 fps zemin sınırı, saveLayer, raster p95). Shader kararı bu ölçüme bağlı.
- A2: süre çubuğu dolgu/iz kontrastı (3 çift, `_knownGaps`) ve Modern `warning` simge / `border` süs çifti tasarımca değerlendirilmeli.
- A2: Cam gündüz paletinin bileşen renkleri (accent, success vb.) tuvalde yok, türetildi; tasarım onayı bekliyor.
- A3: `VisualQuality` ve tema seçiminin `user.db`ye kaydı, Görünüm ayarı; `themeDataProvider` profile bağlanacak. Seri seviyesi kuralı (`IyStreakBadge.levelFor`) puanlamayla `ilim_core`a taşınacak.
- A6: iOS "şeffaflığı azalt" için platform kanalı (şimdilik uygulama ayarı + highContrast vekil).
- B6: yapay zekâ avatarı `IyAvatarPicker.extraTabBuilder` yuvasına `UiFeatureModule` üzerinden bağlanacak.
- CI: golden testler yalnız Windows işinde koşuyor; Linux kapısı `--exclude-tags golden`.
- Temizlik: `packages/ilim_ui/test/*/failures/` golden hata çıktıları (git yok sayıyor) elle silinebilir.
- A3: `json_schema_lite` `IntentValidator` için `ilim_core`'a taşınacak; `user.db` için `PRAGMA secure_delete = ON` profil silme ekranıyla değerlendirilecek.
- A7: yayın derleme betiği (önce paket, `--min-questions 300`), `assets/content` içindeki geliştirme paketi yayına girmemeli, `packVersion` düzeni.
- B1: `FeatureModule.init` için zaman aşımı (takılan modül açılışı bekletir).
- B4: imzalı soru paketi.

## Kararlar günlüğü

- 2026-12-14: A2: SVG çizimi `flutter_svg` yerine `tools/svg_kod` kod üreticisiyle (flutter_svg `http` getiriyor; ADR 0014). Avatar: çevrimdışı elle seçim, çevrimiçi yapay zekâ avatarı için `extraTabBuilder` yuvası (B6). Bar ve seri rozeti v3 biçim, tuval ölçüleri. Okuma ve sönük şıklarda opaklık yalnız dolgu/çerçeveye, metin ≥4.5:1 (tuvalden bilinçli sapma). Varlıklar `packages/ilim_ui/assets`; tuval tokenla çelişirse tuval kazanır; varsayılan tema Cam gece, veri hatası ekranı Modern.
- 2026-12-14: A2 (ekran geri bildirimi): Cam yüzeyler tek cam reçetesi (dört kenarda eşit çerçeve, köşeyi izleyen üst ışık). Cam gündüz doğru/yanlış şık ve hap metni koyu lacivert. Cam zemini yıldızları yavaşlatıldı ve zemine karıştırıldı.
- 2026-12-14: A2 puan barı v4: eşik işareti üç tane sekiz kollu yıldız (uçta 4. işaret yok). Taşmada bar yeniden dolmaz; sol taraf aynı kalır, renk sağ uçtan sola aşan puanla orantılı değişir, uçtan yıldızlar saçılır. Seri bonusu damla yerine yıldız olarak düşer (`IyBonusDrop` adı korunur).
- 2026-12-14: A2: galeri debug yapısında ve profilde yalnız `--dart-define=ILIM_GALERI=true` ile açılır; release yapısında yoktur.

- 2026-12-12: Üç tema (Cam, Oyun, Modern) yapılacak; varsayılan tema yaşa göre: 0–14 Oyun, 15–29 Cam, 30+ Modern.
- 2026-12-12: 10 yaş ve altında soru okuma süresi (2,5 sn) 10 sn'lik süreden önce gelir.
- 2026-12-12: Puanlama: garanti payı 10 yaş ve altında 0,8, üstünde 0,6; seri adımı %10, tavan 3/5; eksi puan varsayılan kapalı. *(2026-12-13'te v2 ile değişti.)*
- 2026-12-13: **Puanlama v2:** her soru en fazla 100 puan (zorluktan bağımsız); seri bonusu 3 × min(k − 1, 5), rozet x2–x6, yüzde gösterilmez; garanti payları aynı (0,8 / 0,6); hız ölçeği her modda 10 sn.
- 2026-12-13: Ekranda tur sırasında yalnızca ham puan; seri bonusu bara damla olarak iner; bar kapasitesi soru sayısı × 100, aşılırsa taşma efekti; toplam sonuç ekranında; en yüksek puan ve yüzde hiçbir yerde yok.
- 2026-12-13: Zorluğa "Karışık" eklendi. Çevrimiçi "tümü" puan tablosu kaldırıldı (zorluklar ayrı). Süresiz turlar ve yanlış tekrarı turları sıralamaya girmez.
- 2026-12-13: **Akıllı Rehber:** doğal Türkçe komut → niyet JSON'u (şema v2, İngilizce anahtarlar) → doğrulama → "Yarışman Hazır!" kartı → onayla başlar. Dal 1: cihazda kural tabanlı; Dal 2: Serverpod üzerinden değiştirilebilir yapay zekâ sağlayıcısı, yoksa kural tabanlı yedek. Yapay zekâ soru/cevap üretmez, ekranda model metni gösterilmez.
- 2026-12-13: Akıllı Rehber'de ebeveyn izni yok (ürün sahibinin kararı); ilk kullanımda bilgilendirme ve ayarlarda açma/kapama. Ad, yaş ve seviye sağlayıcıya gönderilmez. Mikrofon kararı aynı gün değişti (aşağıya bakın). Rehber her temada "Akıllı Rehber"; Oyun temasında yüzü maskot Nur.
- 2026-12-13: Cam zemini: zerreler yerine süzülen hilal ve beş köşeli yıldızlar. (Aynı gün iptal edildi.)
- 2026-12-13: Cam zemini v3: Nur Örgüsü kafesi, kafeste yayılan ışıklar (dört yayılma biçimi), 16 köşeli faset Nur yıldızları; gece ve gündüz paleti.
- 2026-12-13: Akıllı Rehber'e sesli komut eklendi (platform tanıyıcısı; ses saklanmaz ve gönderilmez; 13 yaş altında yalnızca cihaz üstü tanıma).
- 2026-12-13: Aşama başına model ve efor otomatik: `/asama-yurut` planı `planlayici-*`, uygulamayı `uygulayici-*` alt ajanlarına yaptırır (`.claude/asama-ayarlari.json`); ultracode denetimleri aşama sonunda seçmeli.
- 2026-12-13: Erken YZ hattı: hoca sunumu için B0, B5 ve isteğe bağlı B6, A3'ten sonra A4–A7 ile paralel (ADR 0008).
- 2026-12-13: Puan barı kapasitede uçtan uca dolar; tur sürer ve fazlası aynı barda taşma katmanında birikir. Bar ve seri rozeti görünümü v3 (soru dilimleri, Nur yıldızlı eşikler, seri madalyonu).
- 2026-12-13: A0: Türkçe ARB ayrı `ilim_l10n` paketinde (ADR 0010); `FeatureModule` saf çekirdek + `UiFeatureModule` sarmalayıcı (ADR 0009); `material_ui` paketi (ADR 0011); Dart alt sınırı ^3.14.0; GitHub Actions eklendi.
- 2026-12-13: Android otomatik yedekleme kapalı (`allowBackup=false`): çocuk verisi cihazdan çıkmaz; bedeli, telefon değişiminde profil ve skorların taşınmaması.
- 2026-12-13: A1: şema doğrulaması yerleşik (ADR 0012; `json_schema` paketi `http` getiriyor); content.db sözleşmesi ADR 0013.
- 2026-12-13: Geliştirme paketi debug/profile'da kabul edilir ve etiketlenir, release reddeder.
- 2026-12-13: `onayli` soruda "DOĞRULANACAK" notu, boş zorunlu alan veya yer tutucu künye yayın paketini durdurur.
- 2026-12-13: Ortam: Windows kullanıcı yolundaki `İ` sqlite3 build hook'unu bozuyor; kullanıcı değişkeni `PUB_CACHE=C:\pub-cache` (depo yolu da ASCII olmalı).
