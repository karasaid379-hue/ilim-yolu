# İlerleme

Her aşama bitince bu dosyayı güncelle: durum, tarih, kısa özet, kapı sonucu. Durumlar: `bekliyor`, `sürüyor`, `tamam`, `ertelendi`.

## Dal 1 – Çevrimdışı

| Aşama | Başlık | Durum | Tarih | Kapı | Not |
|---|---|---|---|---|---|
| A0 | İskelet, araçlar ve kurallar | tamam | 2026-12-13 | yeşil | Workspace, sınır betiği, l10n, CI ve inceleme düzeltmeleri. Emülatörde açılış kullanıcı tarafından Android Studio'da doğrulandı. Plan: planlayici-opus, uygulama: uygulayici-sonnet-orta |
| A1 | İçerik şeması ve soru paketi hattı | tamam | 2026-12-13 | yeşil (emülatör testi dahil) | validate/stats/build, content.db (FTS5) + user.db, depolar, paket kurucu. Plan: planlayici-opus, uygulama: uygulayici-sonnet; inceleme ve içerik denetimi iş akışıyla |
| A2 | Tasarım sistemi ve üç tema | tamam | 2026-12-14 | yeşil (Windows golden ve emülatörde çevrimdışı gerileme dahil); **açık: 60 fps gerçek cihaz ölçümü (kabul ölçütü 9)** | 7 ThemeExtension, gömülü OFL yazı tipleri, 25 bileşen (rozet v3; puan barı v4: üç sekiz kollu yıldız eşiği, taşma sağdan sola, seri bonusu düşen yıldız), CamZemin v3, OyunDesen, ModernFiligran, VisualQuality, debug galerisi, SVG kod üretici; ekran denetiminde doğrulanan 65 fark düzeltildi. Plan: planlayici-opus, uygulama: uygulayici-sonnet-orta + uygulayici-opus (bar, rozet, damla, CamZemin, performans); denetim: tasarim-denetcisi, kod-inceleyici, ultracode ekran+test |
| A3 | Profil, ana ekran ve Akıllı Rehber (çevrimdışı) | tamam | 2026-12-15 | yeşil (Windows golden dahil); **açık: `offline_smoke_test` cihazda koşulmadı** | Yaş bandı (1–3 Ebeveyn Eşliğinde), profil oluşturma/sekmesi/düzenleme/silme, ebeveyn kapısı (kalıcı bekleme), ana ekran (günlük hedef/seri altyapısı), yarışma ayarları (hatırla tablosu, "bu tur için"), Görünüm; niyet şeması v3 (ADR 0015), IntentValidator/Resolver, RuleBasedIntentParser, RoundConfig sözleşmesi, az soru onayı; Rehber alt sayfası ve kartlar; Görünüm: tema, Cam gece/gündüz, yazı boyutu kaydırıcısı (%100–%200), hareketi/şeffaflığı azalt (profil başına, user.db şema v3, cihaz ayarını zayıflatmaz); sesli komut yalnız soyutlama + sahte tanıyıcı, yayında mikrofon yok (ADR 0016); izin beyaz listesi, STT paket yasağı, Dal 2 → `module_api` sınırı. Ölçüm: geliştirme 126/127, kabul-a 57/64 (kullanılmış), kabul-b 62/64 %96,9 nihai, fetva_sabit %100 (rapor: `docs/arastirma/2026-12-15-a3-rehber-kabul.md`). Plan: planlayici-fable, uygulama: uygulayici-opus; kabul setleri: ayrı general-purpose ajanlar; denetim: kod-inceleyici, tasarim-denetcisi, icerik-denetcisi (ultracode yok) |
| A4 | Yarışma motoru | tamam | 2026-12-16 | yeşil (Windows golden dahil); **açık: `offline_smoke_test` ve yaşam döngüsü (inactive/hidden) cihazda denenmedi** | Puanlama v2 düzeltmesi (`ScoringPolicy`, `StreakRules`, `RoundScorer.replay` tek çekirdek; vektörler `scoring_v2_vectors.json`), saf Dart `RoundEngine` (geri sayım, okuma evresi, cevap, süre, ara verme/dondurma, monotonik saat), okuma süresi formülü (ADR 0017), soru seçimi (zorluk kotası, grup/alt konu %40 tavanı, son 5 tur tazeliği, min-maliyet akışı, `availableCount` ile eşit), `RoundQuestionSource` (yanlış tekrarı A5'te), `FinishedRound.fromSummary` + user.db şema v4 (tur başına puanlama ayarları) + outbox yükü v2, sessiz ses/titreşim ve `QuestionReadAloud` kancaları, tur ekranı ve bileşenleri (soru kartı, okuma hapı, parlama, puan yükselişi, tur katmanları, Modern sonuç noktaları), `/tur` ve `/sonuc/:runId` yer tutucusu. Plan: planlayici-fable, uygulama: uygulayici-opus, testler: test-yazari; denetim: kod-inceleyici, tasarim-denetcisi, icerik-denetcisi, ultracode puan+ekran |
| A5 | Sonuç, geçmiş ve cihaz sıralaması | tamam | 2026-12-17 | yeşil (Windows golden dahil); **açık: `offline_smoke_test` cihazda koşulmadı; A4→A5 göçü ve geri tarama gerçek cihazda denenmedi** | `ilim_core/stats` (uygunluk, puan dökümü, İstanbul haftası, ortanca, Puan/En hızlı, rozetler, yanlış tekrarı); user.db şema v5 + tek seferlik geri tarama (konu/zorluk, yerel gün, rozetler); sonuç, yanlış inceleme, sıralama, geçmiş ve rozet ekranları (onaylı taslaklar `design/canvas-kaynak/A5-*`, üç tema zeminli, Cam gündüz türetildi). Plan: planlayici-opus-orta, uygulama ve taslaklar: uygulayici-sonnet-orta; inceleme: kod-inceleyici (tasarim-denetcisi atlandı: kullanıcı taslakları onayladı ve token tasarrufu istedi) |
| A6 | Ses ve erişilebilirlik | tamam | 2026-12-18 | yeşil (Windows golden dahil; birleşik release manifestinde INTERNET yok); **açık (cihaz): TalkBack/VoiceOver tam tur, ekran okuyucu + elle TTS çakışması, iOS sessiz anahtarı, uçak modunda TTS, kulaklık/arama kesintisi, gecikme <50 ms; `offline_smoke_test` koşulmadı; ses dosyaları henüz yok** | `EngineAudioService` (mevcut `AudioService`in gerçek uygulaması; portlar `SoundEngine`/`AudioSessionManager`/`TtsPort`, eklenti bağdaştırıcıları yalnız `ilim_audio/platform.dart`), flutter_soloud (WAV/MP3, `no_xiph_libs`), audio_session (iOS ambient, tek sahip; Android'de odak istenmez), Android kulaklık için yerel alıcı; `FlutterTtsQuestionReadAloud` (`ReadAloudResult`, Türkçe çevrimdışı ses seçimi, yardım kartı); user.db şema v6 (profil başına ses/okuma/yüksek kontrast); Profil > Ses ekranı; gerçek yüksek kontrast paleti (şeffaflığı azaltmadan ayrı); ekran okuyucuda süresiz okuma evresi, "Hazırım", "Sonraki soru" (`advance()`), doğru/yanlış duyurusu; tüm hedefler 48 dp; normal moddaki 4 kontrast açığı kapatıldı; ADR 0018, ADR 0017 eki. Plan: planlayici-opus-orta, uygulama: uygulayici-sonnet; denetim: kod-inceleyici, tasarim-denetcisi (ultracode yok) |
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

- A7: `ilim_ui/test/components/iy_surface_contrast_test.dart` tek başına ~5,7 dk sürüyor (50 test, döngülü kontrast); yük altında kapıda zaman aşımına düşebilir. Testi bölmek ya da döngüyü kısaltmak (zayıflatmadan) değerlendirilecek.
- A5 (cihaz): `offline_smoke_test` ve v4 verili cihazda göç + geri tarama denenmedi.
- A5 (tasarım): Cam podyum ve Modern sıralama satırları taslaktan küçük farklar taşıyor; Cam gündüz podyumunda 2. sıra bloğu zeminden zor ayrılıyor. A6 erişilebilirlik denetiminde bakılacak.
- A7: sıralama ve rozet hesaplarının büyük geçmişle performans ölçümü.
- B3: `LeaderboardSource` arayüzü küresel sıralama için genişletilecek.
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
- A2 (cihaz): orta segment Android cihazda galeri profil modunda 60 fps ölçümü; sonuç `docs/arastirma/a2-performans.md` (30 fps zemin sınırı, saveLayer, raster p95). Shader kararı bu ölçüme bağlı.
- A2: süre çubuğu dolgu/iz kontrastı (3 çift, `_knownGaps`) ve Modern `warning` simge / `border` süs çifti tasarımca değerlendirilmeli.
- A2: Cam gündüz paletinin bileşen renkleri (accent, success vb.) tuvalde yok, türetildi; tasarım onayı bekliyor.
- A6 (cihaz): TalkBack ve VoiceOver ile tam tur; ekran okuyucu + elle TTS çakışması (çakışırsa `readAloudButtonWithScreenReader` false); ekran okuyucu + arka plan sesi; iOS sessiz anahtarı (efekt, arka plan, TTS); uçak modunda TTS; Türkçe ses yokken davranış; kulaklık çıkarma (Android yerel alıcı dahil); telefon görüşmesi kesintisi; başka uygulamanın müziğiyle birlikte çalma; soloud + audio_session dinleyici çakışması; `no_xiph_libs` Android etkisi; MP3 döngü dikişi; gecikme <50 ms (cihaz başına tablo: `docs/arastirma/a6-ses-cihaz-olcumleri.md`); TTS iptal olayı sırası; `offline_smoke_test`; iOS `AppDelegate.swift` kanalının macOS'ta derlenmesi; Linux CI'da flutter_soloud hook derlemesi.
- A6 (içerik/ekip): ses dosyaları hazırlanacak (`packages/ilim_audio/assets/sounds/OKU-BENI.md`; `OKU-BENI.md` APK'ya giriyor, taşınmalı); sesler dinlenince enstrümansız mod kararı (veri alanı ve eşleme mekanizması var, arayüzde yok); Ses ekranında düzey önizleme sesi; slider adımları (arka plan 5, efekt 10).
- A6 (tasarım): yüksek kontrast değerleri tuvalde yok, tasarım onayı bekliyor (docs/06); Profil sekmesine istenmeden eklenen "Ses" özet satırı için karar bekliyor; Oyun zemini #1568BB oldu, `design/theme-factory/ilim-yolu-oyun.md` hâlâ #1673c9; Modern `border/bg` 1.25 (`_knownGaps`'te tek kalan); 320×568 ×2.0 uzun soruda şıklar alanı ~216 dp; Oyun geri bildirim hapı ≈1 dp yüksek; Ses ekranı "Ayrıntılar"a daraltılabilir.
- A6 (teknik borç): profil deposunda alan grubuna özel `updateSound/updateAppearance` (eski kopyayla ezme riski); `text_contrast.dart` yardımcısı ilim_features testi ile apps testi arasında paylaşılıyor, ortak yere taşınmalı; `contrast_probe` Oyun geri sayımında altın yıldızı zemin adımı sayıyor (yıldız CustomPaint); `ThemeData` önbelleği; flutter_tts KGP uyarısı; sessiz anahtarın iOS API'siyle okunamaması; `main_online.dart` yok (CLAUDE.md anıyor).
- A6 (temizlik, elle): `.claude/worktrees/agent-a49a3c5a24b70309e`, `packages/ilim_features/test/tmpdbg/`, `apps/ilim_yolu/test/failures/` kalıntıları; `.claude/agents/tasarim-denetcisi.md` ve `kod-inceleyici.md` hâlâ "44 dp" diyor (hedef artık 48 dp).
- B6: yapay zekâ avatarı `IyAvatarPicker.extraTabBuilder` yuvasına `UiFeatureModule` üzerinden bağlanacak.
- CI: golden testler yalnız Windows işinde koşuyor; Linux kapısı `--exclude-tags golden`.
- Temizlik: `packages/ilim_ui/test/*/failures/` golden hata çıktıları (git yok sayıyor) elle silinebilir.
- A7: yayın derleme betiği (önce paket, `--min-questions 300`), `assets/content` içindeki geliştirme paketi yayına girmemeli, `packVersion` düzeni.
- B1: `FeatureModule.init` için zaman aşımı (takılan modül açılışı bekletir).
- B4: imzalı soru paketi.

- Veri hatası ekranının metni ekipçe gözden geçirilmeli (A3'ten devreden).
- A3 (cihaz): `offline_smoke_test` (`KAPI_ENTEGRASYON=1`) uçak modunda gerçek cihazda koşulmadı.
- A3 (editör): fetva ile bilgi sorusu sınırı (`ornek.jsonl` 38, 39, 41, 48) editör/hoca onayı bekliyor; README'ye ayrım ölçütü yazılmalı.
- A3: bilinen ayrıştırıcı eksikleri: "fıkra anlat" → unclear (konu dışı yerine); tek başına "iman" → unclear (grup/alt konu çakışması; değişirse `konu-agaci.yaml` kararı).
- A3: ekranlardaki palete göre stil seçimleri (`palette == modern ? …`) `ilim_ui` bileşenlerine taşınmalı (değerler artık tokendan).
- A3: `dailyProgressProvider` gece yarısında yenilenmiyor ve tüm geçmişi okuyor (son N gün yeterli); "hatırla kapalı + profil değiştirme" oturum tanımı docs/02'de netleşmeli.
- Günün hadisi kartı için onaylı kaynak kararı (A5'te yapılmadı).
- A7: iOS `Info.plist` mikrofon/konuşma açıklaması denetimi (sesli komut Dal 2'de gelirse).
- Dal 2 (B5/B6 sonrası): gömülü çevrimdışı tr-TR ses motoru (Sherpa-ONNX veya Vosk) `SpeechRecognizer` uygulaması olarak; izin, mağaza ve model boyutu etkisi değerlendirilecek. Her yaşta yalnız cihaz üstü.
- B5: niyet şeması v3 ile çalışılacak; LLM sonuçları `checkParseResult` ile yeniden doğrulanıyor.
- A7 (cihaz): Otomatik görsel kalite eşiklerini gerçek cihazlarda doğrula (özellikle 120 Hz ekranda motor 60 fps çiziyorsa Yüksek'ten gereksiz iniş); BackdropGroup içinde üst üste binen iki üst düzey camın birbirini görmemesi.
- İçerik (editör): sonuç ekranı artık her hadis sorusunun künyesini gösteriyor (A5); hadis soruları yine editör onayı olmadan `onayli` olamaz. `hadis-0006`'da sahih şıkların künyesi eksik.
- A5: süresiz turlar genel puana da girmez (sıralamaya zaten girmiyor); `review` kaynağı `RoundQuestionSource`'a bağlanacak (`UnsupportedRoundSourceException` kalkar).
- A4 (cihaz): Android'de `inactive` (bildirim paneli) → sessiz dondurma, `hidden/paused` → Devam Et; `KAPI_ENTEGRASYON=1` ile `offline_smoke_test` (10 soruluk tur, kayıt). Sonuç buraya yazılacak.
- A4 (cihaz): Cam düğme gölgesinde (tintedGlow) golden'da görülen şerit cihazda kontrol edilecek; gölge çizicisine o zamana kadar dokunulmaz.
- B1/B2 (gizlilik): `guarantee_percent = 80` ve `reading_ms` kullanıcının 10 yaş ve altında olduğunu dolaylı ele verir; çocuk gizliliği denetiminde ele alınacak.
- B2: sunucu puanı yaştan değil, turun sakladığı ayarlardan (`scoring_version`, `guarantee_percent`, `penalty_enabled`, `streak_step`, `streak_cap`, `mode`) `RoundScorer.replay` ile yeniden hesaplar; `penalty_points` ve `average_response_ms` güvenilmez.
- A4: tokenlar üç yerde elle tutuluyor (tokens.json, `Iy*` sınıfları, `tokens_match_test`); üretici düşünülmeli. `IyScoreBar` "+N" yükselişi bar taşınca "Taştı!" etiketi belirirken bir kez sağa kayabilir.
- Temizlik: test-yazari'nın bıraktığı `C:\ilim_ref_tmp` klasörü elle silinmeli.

## Kararlar günlüğü

- 2026-12-18: A6 (kullanıcı kararları): TTS iOS sessiz anahtarına uyar; ekran okuyucu "tam destek" (okuma evresi süresiz, "Hazırım" cevap süresini başlatır, cevap modu değişmez, süresiz mod sıralama dışı notuyla bütün yaşlarda seçilebilir, otomatik geçiş yok); Android TTS yalnız cihaz üstü (çevrimdışı) ses; arka plan sesi yalnız tur ekranında ve ekran okuyucuda kapalı; "Sesleri kapat" = efekt + arka plan, alt tercihleri silmez; efekt %80 / arka plan %35 bağımsız, rastgele perde yok; düğme/şık sesi varsayılan kapalı; ses ayarları profil başına (user.db v6); yüksek kontrast = platform VEYA profil anahtarı, gövde ≥7:1; flutter_soloud için dar ADR istisnası (`flutter_soloud -> http`; ADR 0018) ve `no_xiph_libs` (WAV/MP3); Android'de ses odağı istenmez (kesinti/kulaklık yaşam döngüsü + yerel alıcı, cihazda doğrulanacak); kapıya birleşik manifest INTERNET denetimi; tüm etkileşimli hedefler 48 dp (CLAUDE.md'deki 44 dp'den bilinçli sapma, docs/06); Oyun zemini #1673C9→#1568BB ve normal moddaki 4 kontrast açığı düzeltildi; enstrümansız mod ertelendi (sesler dinlenince).

- 2026-12-17: A5 (cihaz geri bildirimi): sonuç başlığı oyuncu adıyla ("MAŞALLAH SAİD!"; Modern: "Tur sonucunuz, Said"), "Toplam puan" etiketi ve "N sorudan K doğru" satırı kaldırıldı (doğru sayısı Semantics'te); sıralamada konu filtresi çoklu (boş = Tümü); yanlış inceleme ve geçmiş yeniden vurgulandı; seçim satırları tek şekilde çerçeveli; sonuçta "Soru soru puan" bölümü (Modern-benzeri görünüm, dört temada) ve haftalık puan önceki → yeni akışı.
- 2026-12-16: A5 (kullanıcı kararları): genel puan = klasik ve rahat turların toplamı (süresiz, tekrar, yarım tur girmez); 7 Gün Serisi art arda 7 gün; Konu Ustası soru başına ilk cevapla, grup başına ayrı; En hızlı: çok doğru → düşük ortanca → eski tarih, filtrede en az 2 doğru; puan filtreleri soru bazında; sıralama ekranları yeni onaylı taslaklarla, her ekranda tema zemini. Ayrıntı: docs/02 ve docs/03.
- 2026-12-16: A4 (kullanıcı geri bildirimi, elle deneme): geri sayımda puan barı çizilmez; "Hızlı cevap daha çok puan getirir" gibi bütün ipuçları soru ekranından kalktı ve geri sayımda barın yerinde sade bir bilgi alanına (`IyRoundInfo`, en çok 3 satır: süre ve puan kuralı, okuma evresi, eksi puan ya da seri bonusu) taşındı; süre ve puan değerleri motordan gelir. Modern'de soru bölümü (etiket, soru metni, okuma hapı, geri bildirim) ortalı ve şık genişliğinde (tuvaldeki sola yaslı düzenden bilinçli sapma). Bilgi alanı tuvalde yok, türetildi; tasarım onayı bekliyor.

- 2026-12-16: A4 (ekran denetimi): okuma hapının altındaki "Hazırım" yanına alındı (`IyButtonSize.compact`, 44 dp), böylece 390×844'te dört şık kaydırmadan sığar; "+N" puan yükselişi sabit konum yerine puan sayısının hemen ardına yerleşir (`IyScoreBar.numberAccessory`), `roundRise*` tokenları kaldırıldı.
- 2026-12-15: A4 tasarım kararları: geri sayımda soru gizli kalır; `/tur` geçişsiz açılır; Modern sonuç noktaları A4'te, "Sesi kapat" A6'da; yıldızlar üç temada kalır (kontrast düzeltildi); "Hazırım" Cam ve Modern'de birincil düğme; okuma evresinin Cam/Modern görünümü Oyun'dan türetildi (tuvalde yalnız Oyun'da var).
- 2026-12-15: A4: **okuma süresi** `clamp(grapheme sayısı (soru + şıklar, boşluksuz) × 100 ms, 3–20 sn)`; 10 yaş ve altında her modda (süresiz dahil), 11+ yalnız sesli okuma açıkken; "Hazırım", sesli okumanın bitmesi veya süre dolması cevap evresine geçirir; puan saati okumada çalışmaz (ADR 0017). Sayım için saf Dart `characters` paketi (yeni paket yasağının tek istisnası).
- 2026-12-15: A4: **puanlama v2 düzeltmesi** (`scoring_version` 2 kalır; ilk kayıttan sonraki formül değişikliği v3): süresizde her doğru 100; rahat modda 20 sn süre, hız ölçeği 10 sn (10–20 sn arası `c × 100`); iki şıklı soruda ceza yok (3 şık 50, 4 şık 33); `rawScore` negatif olabilir, `totalScore = max(0, ham + bonus)`; en yüksek toplam `100n + Σ 3·min(k−1, 5)`; yıldızlar toplam/kapasite %30/60/80.
- 2026-12-15: A4: **tur sırasında ekrandaki sayı `totalScore`** (≥ 0, bar dolumuyla tutar); "+N" yalnız ham artışı gösterir; bar katmanları `visibleRaw = min(max(0, ham), toplam)`, `visibleBonus = toplam − visibleRaw`. Taşma rengi v4 kalır.
- 2026-12-15: A4: her tur kendi puanlama ayarını saklar (`scoring_version`, `guarantee_percent`, `penalty_enabled`, `streak_step`, `streak_cap`, `mode`; user.db v4, outbox v2); yaş/seviye yazılmaz.
- 2026-12-15: A4: soru seçimi önceliği: zorluk kotası ⌊n/3⌋ (kalan kolaydan; n = 1…5: K, K+O, 1/1/1, 2/1/1, 2/2/1) > grup ve alt konu %40 tavanı (2 birimde eşit, 1 birimde hepsi) > iki birimde eşitlik > tazelik (önce hiç sorulmamış, sonra en eski turdan en yeniye) > grup dengesi > alt konu dengesi; kurallar yumuşak, `n = min(istenen, havuz)` = `availableCount`.
- 2026-12-15: A4: yaşam döngüsü: `inactive` süreyi sessizce dondurur (işaret ve katman yok); `hidden`/`paused` ya da çıkış onayı tam ara verir (soru gizlenir, Devam Et, kendiliğinden sürmez); yarıda kapanan tur kaydedilmez. Cevap `t ≤ L` kabul, eşitlik oyuncu lehine; `t > L`'de önce süre doldu işlenir.
- 2026-12-15: A4: hadis künyesi tur sırasında gösterilmez, A5 sonuç/açıklama ekranında gelir. Yanlış tekrarı kaynağı A5'e kadar kapalı (`RoundQuestionSource` arayüzü A4'te).

- 2026-12-15: A3 (kullanıcı isteği): profil değiştirme de ebeveyn kapısında (`ParentGateAction.switchProfile`; kapı kanıtını yalnız kapı üretir). Kapısız: açılışta son profil, kapıdan geçilmiş oluşturma/silme sonrası geçiş; ad, avatar, tema/görünüm. Görsel kalite tercihi Otomatik/Yüksek/Dengeli/Pil dostu, yeni kurulumda Otomatik: kare süresi ölçümüyle (yalnız Cam ve opak değilken) Dengeli'den başlar, hızlıysa Yüksek'e çıkar, takılırsa iner; inilen kademe 7 gün kalıcı tavan (`app_meta`). Yüksek = azami kalite: bulanıklık bütçesi kalktı, her cam yüzey tuvaldeki kendi blur/saturate değeriyle; iç içe camda ikinci bulanıklık yok; gece kontrastı için `realUnderlay` (.62). Kalite değişince ağaç şekli sabit (odak/durum korunur). Kırılma efekti kararlı API olmadığı için yok. Dengeli/Pil dostu görünümü değişmedi.
- 2026-12-15: A3 (kullanıcı isteği): Görünüm sıkılaştırıldı (segmentli seçimler, yalnız seçilinin açıklaması); yazı boyutu %100–%200 kaydırıcı (0,1 adım, `IySlider`; user.db şema v3, `text_scale`). Gerçek bulanıklık yalnız üst düzey cam yüzeylere verilir, iç içe cam taklittir (bütçe sonradan Yüksek'te kaldırıldı, üstteki kayda bkz.).
- 2026-12-15: A3 (kullanıcı isteği): Görünüm ekranına Cam gece/gündüz, yazı boyutu, hareketi azalt ve şeffaflığı azalt eklendi (A6'dan öne alındı; profil başına). Uygulama ayarı cihaz erişilebilirlik ayarını kapatamaz (VEYA mantığı). Yazı ölçeği en çok ×2.0 (WCAG 1.4.4 %200; ekranlar 2.0'a kadar test edildi). Yüksek kontrast paleti A6'da. Sesli komut kararı değişmedi.
- 2026-12-15: A3: 1–3 yaş "Ebeveyn Eşliğinde" bandı (`AgeBand.guided`; Oyun, Fidan soruları, varsayılan Süresiz, eksi puan gizli); `AgeLevel` dört değerli kalır.
- 2026-12-15: A3: niyet şeması v3 (ADR 0015): `intent` (create_round/review_mistakes/unclear/refuse), `topics` null/"mixed"/dizi, `time_mode`; altı anahtar zorunlu, eksik anahtar ≠ null; konu belirtilmezse kayıtlı konu ayarı; ret türlerinde konu yalnız bilgi sorusunda.
- 2026-12-15: A3: sesli komut (ADR 0016): Dal 1'de `speech_to_text` yok, INTERNET/RECORD_AUDIO yok, mikrofon gizli; Dal 2'de gömülü çevrimdışı motor; her yaşta yalnız cihaz üstü, ayarla gevşetilemez.
- 2026-12-15: A3: hatırla tercihi profil başına ve kalıcı; ilk profil kapısız, yeni profil/silme/yaş düzenleme (sonradan profil değiştirme de) ebeveyn kapısında (kimlik doğrulama değil; bekleme yeniden açılışta tam baştan). Silmede "veritabanından kaldırılır" denir, kesin silme garantisi verilmez (secure_delete + WAL checkpoint).
- 2026-12-15: A3: az soruda sessiz düşürme yok; kartta gerçek sayı ve "N soruyla başla" onayı. `review_mistakes` A5'e kadar "yakında" bilgisi, kart yok. Günlük hedef 5 tamamlanmış tur, yerel gece yarısı, seri art arda günler.
- 2026-12-15: A3: Rehber kabul ölçümü geliştirme seti + bağımsız kabul setleri; kullanılmış set yeniden ölçülmez (A kullanıldı, B nihai). Fetva %100 yalnız sabit liste için geçerli.

- 2026-12-14: A2: SVG çizimi `flutter_svg` yerine `tools/svg_kod` kod üreticisiyle (flutter_svg `http` getiriyor; ADR 0014). Avatar: çevrimdışı elle seçim, çevrimiçi yapay zekâ avatarı için `extraTabBuilder` yuvası (B6). Bar ve seri rozeti v3 biçim, tuval ölçüleri. Okuma ve sönük şıklarda opaklık yalnız dolgu/çerçeveye, metin ≥4.5:1 (tuvalden bilinçli sapma). Varlıklar `packages/ilim_ui/assets`; tuval tokenla çelişirse tuval kazanır; varsayılan tema Cam gece, veri hatası ekranı Modern.
- 2026-12-14: A2 (ekran geri bildirimi): Cam yüzeyler tek cam reçetesi (dört kenarda eşit çerçeve, köşeyi izleyen üst ışık). Cam gündüz doğru/yanlış şık ve hap metni koyu lacivert. Cam zemini yıldızları yavaşlatıldı ve zemine karıştırıldı.
- 2026-12-14: A2 puan barı v4: eşik işareti üç tane sekiz kollu yıldız (uçta 4. işaret yok). Taşmada bar yeniden dolmaz; sol taraf aynı kalır, renk sağ uçtan sola aşan puanla orantılı değişir, uçtan yıldızlar saçılır. Seri bonusu damla yerine yıldız olarak düşer (`IyBonusDrop` adı korunur).
- 2026-12-14: A2: galeri debug yapısında ve profilde yalnız `--dart-define=ILIM_GALERI=true` ile açılır; release yapısında yoktur.

- 2026-12-12: Üç tema (Cam, Oyun, Modern) yapılacak; varsayılan tema yaşa göre: 0–14 Oyun, 15–29 Cam, 30+ Modern.
- 2026-12-12: 10 yaş ve altında soru okuma süresi (2,5 sn) 10 sn'lik süreden önce gelir. *(2026-12-15'te formüllü okuma süresiyle değişti; ADR 0017.)*
- 2026-12-12: Puanlama: garanti payı 10 yaş ve altında 0,8, üstünde 0,6; seri adımı %10, tavan 3/5; eksi puan varsayılan kapalı. *(2026-12-13'te v2 ile değişti.)*
- 2026-12-13: **Puanlama v2:** her soru en fazla 100 puan (zorluktan bağımsız); seri bonusu 3 × min(k − 1, 5), rozet x2–x6, yüzde gösterilmez; garanti payları aynı (0,8 / 0,6); hız ölçeği her modda 10 sn.
- 2026-12-13: Ekranda tur sırasında yalnızca ham puan *(2026-12-15'te değişti: ekranda `totalScore`)*; seri bonusu bara damla olarak iner; bar kapasitesi soru sayısı × 100, aşılırsa taşma efekti; toplam sonuç ekranında; en yüksek puan ve yüzde hiçbir yerde yok.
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
