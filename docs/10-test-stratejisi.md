# Test stratejisi

## Katmanlar

| Katman | Araç | Kapsam hedefi | Örnek |
|---|---|---|---|
| Birim (saf Dart) | `package:test` | `ilim_core` ≥ %90 | Puanlama v2 vektörleri: tek kaynak `packages/ilim_core/test/fixtures/scoring_v2_vectors.json` (Örnek A 694 + 21 = 715, Örnek B 747 + 21 = 768, kusursuz tur 1.000 + 105 = 1.105; en yüksek toplam `100n + Σ 3·min(k − 1, 5)`, n = 1…5 için 100, 203, 309, 418, 530; Dal 2 sunucusu da bu dosyayı okur), seri x2–x6 tavanı, mod kuralı (klasik ve rahatta 10 sn sonrası c × 100, rahatta tam 20 sn kabul; süresizde her doğru 100, 30 sn → 100), ceza (2 şık 0, 3 şık 50, 4 şık 33), okuma süresi (`clamp(karakter × 100 ms, 3 sn, 20 sn)`, grapheme sayımı), `RoundEngine` sınırları (t = 0, L − 1, L, L + 1), yaş→tema, sıralama, rozetler |
| Akıllı Rehber (saf Dart) | `package:test` + tablo testleri | `IntentValidator`, `IntentResolver`, `RuleBasedIntentParser`, `PiiScrubber` %100 dal kapsamı | Geliştirme seti `content/yz-degerlendirme/ornek.jsonl` (≥ %95) ve daha önce kullanılmamış kabul seti (≥ 60 ifade, ≥ %90 tam eşleşme; `content/yz-degerlendirme/README.md`); `fetva_sabit` örneklerinde %100 ret (yalnızca o örnekler için); şema v3 (eksik anahtar ≠ `null`); sayı yuvarlama (12 → 10, 100 → 50) ayrıştırıcıda, doğrulayıcıda ret; konu/zorluk "karışık" ayrımı (dört kombinasyon); tahmin yürütmeme tablosu; seviye filtresi; bankada az soru uyarısı; `AgeRules` yaş tablosu (1–99; 0 ve 100 ret); hatırla tablosu; günlük hedef ve gün serisi |
| Sesli komut | `flutter_test` + `FakeSpeechRecognizer`; `sinir_kontrol.sh` izin beyaz listesi | Mikrofon akışının tamamı | Konuş → metin alana (kendiliğinden gönderilmez) → kart; izin reddi ve tanıyıcı yokken düğme gizli; cihaz üstü tanıma yoksa her yaşta düğme gizli; üretimde (`NoSpeechRecognizer`) mikrofon gizli; manifestte `INTERNET` ve `RECORD_AUDIO` yok (ADR 0016) |
| Depo | drift `NativeDatabase.memory()` | ≥ %80 | Filtreli soru seçimi (karışık zorluk dahil), tek işlemde tur kaydı, `MistakeRepository` (yanlış veya süresi dolan, sonra doğru cevaplanmayan sorular), göçler |
| Widget | `flutter_test` | Her ekran ve bileşen | Şık durumları, ayarların sınırları, profil oluşturma, Rehber alt sayfası ve "Yarışman Hazır!" kartı (onaysız tur başlamaz) |
| Golden | `flutter_test` golden | Her ekran × 3 tema × metin ölçeği 1.0/1.6 | Ana ekran, Cam zemini (gece ve gündüz), soru (canlı, seri ve damla, tam dolum, taşma katmanı), sonuç (cezalı, taşma), yanlış inceleme, sıralama (Puan, En hızlı), geçmiş, rozetler (bu A5 ekranları dört palette: Cam gece ve gündüz ayrı), Rehber kartı (hazır, tekrar turu, anlaşılamadı, reddedildi); referans görüntüler `design/onizleme/` (bar ve seri madalyonu için referans `docs/06-tasarim-sistemi.md` v3; bu ikisinde tuval görüntüleri eskidir) |
| Küçük ekran ve büyük metin | `flutter_test` yerleşim testi (golden değil) | Profil, ana ekran, ayarlar, Ses, Görünüm, Rehber alt sayfası ve kartı, soru (okuma, cevap, geri bildirim, ekran okuyucu "Sonraki soru"), sonuç, yanlış inceleme, geçmiş, sıralama, rozetler | 320×568 ve 360×640 ekranda metin ölçeği 2.0: taşma yok, içerik kaydırılabilir (sayfa sonuna ulaşılır), birincil düğmeler erişilebilir, hedefler ≥ 48 dp (`layout_test.dart`, `result_screen_test.dart`, `board_history_test.dart`) |
| Erişilebilirlik | `meetsGuideline` | Bütün ekranlar × 4 palet × normal ve yüksek kontrast | Dört yönerge (aşağıdaki "Erişilebilirlik matrisi"); seri rozeti ve bar taşması ekran okuyucuda metin olarak okunur. `textContrastGuideline` piksel örneklemesinin yanıldığı yerde (ince kenarlıklı hap, filigran üstünde kısa metin, gradyan zemin) önce yönerge, geçmezse gerçek metin rengi ve zemin ölçümü, aynı eşikle (`test/support/text_contrast.dart`) |
| Ses ve metin okuma (A6) | `flutter_test` / `package:test` + sahte portlar | `ilim_audio`, `SoundRules`, depo ve göç | Olay → ayar eşlemesinin tam olması, sıklık sınırı, tek geri bildirim kanalı, susturmada tercihlerin korunması, yaşam döngüsü, kesinti ve kulaklık, eksik dosya uyarısı ve yeniden yükleme olmaması, iOS ambient politikası ve flutter_tts çağrılarının yalnız merkezi politikadan yapılması, Android çevrimdışı Türkçe ses seçimi (tablo testi), TTS yokken/hatada/iptalde davranış, user.db v1 → v6 göç zinciri, ağdan yükleme API'si ve `package:http` yasağı (`dependency_rules_test`). Gerçek motor, gerçek TTS ve gecikme birim testte DEĞİL, cihazda ölçülür |
| Entegrasyon | `integration_test` | Çevrimdışı tam akış | Profil → ayar → tur → sonuç → sıralama (uçak modunda); Rehber komutu → kart → Başla → tur (uçak modunda) |
| Sunucu (Dal 2) | Serverpod `withServerpod` (`serverpod_test`) + **gömülü PostgreSQL** (Docker gerekmez; Compose isteğe bağlı); `bash tool/sunucu_kontrol.sh` | Uç noktaların tamamı | B0: `VersionEndpoint` ve `app_version_policy` (tek kayıt kısıtı, eksik kayıt, latest < minimum, bozuk SemVer, ayrıntı sızmaması); **sıfırdan göç iki ayrı boş veritabanında + ikinci koşu** (mükerrer tohum yok); tohum bekçisi ve `NOT.md` varlığı; test veritabanı yalıtımı; yapılandırma testi (`config_test`: dört mod, gizli bilgi taraması). B2 ve sonrası: idempotency, yeniden puanlama, sıralama SQL'i (zorluk hücreleri, "tümü" yok; süresiz ve tekrar turları hariç) |
| Sunucu kapısı (Dal 2) | `tool/sunucu_kontrol.sh` (`tool/kapi.sh` "Sunucu" adımı; `KAPI_SUNUCU=0` atlar) | Beş adım | (a) sürüm tutarlılığı, (b) üretilen kod güncel mi (`serverpod generate` öncesi/sonrası) + tohum, (c) analiz ve testler, (d) sıfırdan göç ×2, (e) `/livez` `/readyz` `/startupz` ve `POST /version` duman testi (`--mode test`). CI'da ayrı `sunucu` işi; `sunucu-pg17` yalnız elle |
| Sözleşme (Dal 2) | Paylaşılan test vektörleri | Puan formülü, niyet şeması, tur yükü | Uygulama ve sunucu aynı puanı üretir: **köprü testi** (`backend/ilim_server/test/unit/ilim_core_bridge_test.dart`) `scoring_v2_vectors.json` dosyasının **bütün** bölümlerini koşar (sayı denetimiyle) ve `IstanbulWeek` sınırlarını denetler; `niyet.schema.json` iki tarafta aynı sonucu verir. `ilim_online_contracts`: `outbox_payload_compat_test` (Dal 1 yükü v2 ile DTO uyumu; `reading_ms` bilerek gönderilmez), `round_upload_dto_test` (alan izin listesi, puan alanlarının yokluğu), `round_upload_rules_test` (her kural için olumlu ve olumsuz), `dependency_rules_test` (çalışma zamanı bağımlılığı yalnız `serverpod_serialization`) |
| Yapay zekâ (Dal 2) | `FakeLlmProvider` + kayıtlı cevaplar | `AssistantEndpoint.parseQuizIntent`, `LlmIntentParser` | Geçersiz JSON, şema dışı konu, zaman aşımı (~4 sn) ve sağlayıcı yokken kurala dönüş; açık sayı/zorluk/mod sözcüklerinde kuralların önceliği; sağlayıcıya giden metinde ad, yaş ve iletişim bilgisi bulunmaması |

## Erişilebilirlik matrisi (A6)

Matris: ekran × palet (Oyun, Cam gece, Cam gündüz, Modern) × {normal, yüksek kontrast} için dört yönerge: `textContrastGuideline`, `androidTapTargetGuideline` (48 dp), `iOSTapTargetGuideline` (44 dp), `labeledTapTargetGuideline`. Her hücre tek bir testte sınanır; golden gerektirmez ve Linux kapısında da koşar. `packages/ilim_features/test/screens/a11y_guidelines_test.dart` dosyasının başlığı hücre → test haritasıdır.

| Ekran | Normal | Yüksek kontrast |
|---|---|---|
| Ana ekran, Profil, Görünüm, Ses, Yarışma ayarları, Profil düzenleme ve oluşturma (ekran okuyucu varyantları ve kaydırılan dilimler dahil) | `tap_target_guidelines_test.dart` | `tap_target_guidelines_test.dart` |
| Soru: okuma evresi (okuma düğmesiyle) | `round_sound_screen_test.dart` | `round_sound_screen_test.dart` |
| Soru: ekran okuyucu, geri bildirim ve "Sonraki soru" | `round_sound_screen_test.dart` | `round_sound_screen_test.dart` |
| Soru: cevap evresi | `round_screen_test.dart` | `a11y_guidelines_test.dart` |
| Soru: okuma evresi (ekran okuyucu) ve cevap evresi (ekran okuyucu) | `a11y_guidelines_test.dart` | `a11y_guidelines_test.dart` |
| Soru: geri bildirim (doğru, yanlış) | `a11y_guidelines_test.dart` | `a11y_guidelines_test.dart` |
| Sonuç (cezalı, taşma), yanlış inceleme, geçmiş, sıralama (Puan, En hızlı), rozetler | `stats_golden_test.dart` | `a11y_guidelines_test.dart` |

- **Yüksek kontrast** ayrı bir palettir (platform `MediaQuery.highContrast` VEYA profildeki uygulama anahtarı); şeffaflığı azaltmaktan bağımsızdır. Token düzeyi: gövde metni ≥ 7:1, büyük metin ≥ 4.5:1, kenar ≥ 3:1 (`ilim_ui/test/tokens/high_contrast_test.dart`, `high_contrast_widgets_test.dart`); ekran düzeyi: yukarıdaki matris.
- **Ölçek 2.0** yerleşim testleri küçük ekran satırında yukarıdadır; ayrıca "En büyük" yazı boyutu (Görünüm) ve cihaz ölçeği iki ayrı yoldan 2.0 verir ve ikisi de sınanır.
- **Ses ve TTS testleri:** `ilim_audio/test` (`engine_audio_service_test`, `audio_session_policy_test`, `flutter_tts_read_aloud_test`, `tts_voice_selection_test`, `sound_category_test`, `dependency_rules_test`), `ilim_core/test` (`sound_prefs_test`, `read_aloud_test`, `round_engine_assist_test`), `ilim_offline_data/test` (v1 → v6 göçü), `ilim_features/test` (`sound_screen_test`, `round_sound_screen_test`, `round_access_test`, `audio_root_test`, `high_contrast_root_test`).
- **Bilinen normal mod kontrast açıkları** (tasarım kararı bekliyor; `PROGRESS.md`): Oyun'da desen üstünde küçük beyaz metin (~3,9:1), süre çubuğunun izi, Modern uyarı ikonu, Cam gündüz podyumunda 2. sıra. Matris bunları gizlemez; yüksek kontrast paleti bu açıkları kapatır.

## Erişilebilirlik kontrol listesi

Otomatik testle karşılananlar işaretlidir (test adıyla); cihaz gerektirenler "açık (cihaz)" olarak kalır ve `docs/arastirma/a6-ses-cihaz-olcumleri.md` ile kapatılır.

- [x] Dokunma hedefi ≥ 48 dp, etiketli hedefler, metin kontrastı: matris (yukarıda), dört palet, normal ve yüksek kontrast.
- [x] Tüm etkileşimli öğelerde Türkçe `Semantics` etiketi: `labeledTapTargetGuideline` (matris); şık, süre ve puan ekran okuyucuda metin: `round_screen_test` "şık etiketi, süre ve puan ekran okuyucuda metin olarak okunur".
- [x] Doğru/yanlış sonucu ekran okuyucuya duyurulur, hap iki kez okunmaz: `round_sound_screen_test` "sonuç duyurulur; geri bildirim hapı canlı bölge değildir".
- [x] Ekran okuyucu açıkken okuma süresizdir, "Hazırım" cevap süresini başlatır, "Sonraki soru" ile ilerlenir, çift dokunuşta tek soru ilerler, cevapsız atlama olmaz: `round_engine_assist_test`, `round_access_test`, `round_sound_screen_test`.
- [x] Ekran okuyucu açıkken cevap modu değişmez ve klasik tur sıralamaya girer; Süresiz seçilince sıralama notu: `round_access_test`, `quiz_settings_screen_test`.
- [x] Renk körlüğü: doğru/yanlış ikon + metin + renk (yüksek kontrastta da): `ilim_ui` `high_contrast_widgets_test` ("doğru ve yanlış renk + ikon + metinle verilir"), `iy_feedback_pill_test`; ekran hücreleri `a11y_guidelines_test` (geri bildirim).
- [x] Metin ölçeği 1.6'ya kadar taşma yok, 2.0'da kaydırılabilir (320×568 ve 360×640): `layout_test`, `result_screen_test`, `board_history_test`, `round_screen_test`.
- [x] Hareketi azalt, şeffaflığı azalt ve yüksek kontrast uygulama içi anahtarları ve platform ayarıyla VEYA: `appearance_screen_test`, `high_contrast_root_test`, `ilim_ui` `visual_settings_test`.
- [x] Süre modları (10/20 sn, süresiz) WCAG 2.2.1: Süresiz mod her yaşta tur başlamadan seçilebilir (`quiz_settings_screen_test`).
- [x] Arka plan sesi ekran okuyucu açıkken çalmaz, sesli okuma kendiliğinden başlamaz: `round_access_test` (arka plan sesi grubu), `audio_root_test`, `sound_screen_test` (ekran okuyucu notu).
- [ ] **açık (cihaz):** TalkBack ve VoiceOver ile tam tur ve Rehber akışı (odak sırası, duyurular, odak taşıma).
- [ ] **açık (cihaz):** ekran okuyucu + elle TTS düğmesi çakışması; ekran okuyucu + arka plan sesi.
- [ ] **açık (cihaz):** iOS "şeffaflığı azalt" kanalı (`MethodChannel`; Windows'ta derlenemez).
- [ ] **açık (cihaz):** gerçek cihazda 2.0 yazı ölçeği (sistem ayarı).

## Cihazda yapılacaklar (A6)

Birim ve widget testiyle kanıtlanamayanlar; sonuçlar `docs/arastirma/a6-ses-cihaz-olcumleri.md` tablosuna yazılır, yapılamayanlar `PROGRESS.md`'de "açık (cihaz)" kalır.

1. Android TalkBack ile tam tur; iOS VoiceOver ile tam tur.
2. Ekran okuyucu + elle TTS düğmesi çakışması (çakışma önlenemezse `readAloudButtonWithScreenReader` = `false`, ADR 0017 Ek).
3. Ekran okuyucu + arka plan sesi (çalmamalı).
4. iOS sessiz anahtarı: efektler, arka plan sesi ve sesli okuma susmalı.
5. Uçak modunda TTS (çevrimdışı Türkçe ses).
6. Türkçe ses yokken davranış: düğme gizli, Ses ekranında yardım kartı.
7. Kulaklığı çıkarma: arka plan sesi ve TTS durur, kendiliğinden sürmez.
8. Telefon görüşmesi kesintisi (Android ve iOS).
9. Başka uygulamanın müziğiyle birlikte çalma (karışmalı, onu kesmemeli).
10. 2.0 yazı ölçeği (sistem ayarı) ile tam tur.
11. flutter_soloud ve audio_session dinleyicilerinin çakışması.
12. `no_xiph_libs` kapalıyken Android derlemesi ve çalışması.
13. MP3 arka plan döngüsü dikişi (tık/boşluk).
14. Ses gecikmesi < 50 ms (cihaz başına tablo; yöntem şablonda).

## Kurallar

- Zaman: `Clock` arayüzü ve `fake_async`; gerçek bekleme yok.
- Rastgelelik: tohumlu `Random`; testte sabit tohum.
- Golden testlerde yazı tipleri yüklenir; platform farkı için tek bir CI ortamında üretilir.
- Bir hata düzeltilirken önce hatayı yeniden üreten test yazılır.
- Gerçek yapay zekâ sağlayıcısı CI'da çağrılmaz; değerlendirme koşusu (`content/yz-degerlendirme/`) elle ve yalnızca sağlayıcı anahtarının bulunduğu sunucu ortamında yapılır.
- Model metni hiçbir testte ekranda beklenmez: kartın bütün metinleri uygulamanın kendi metinleridir.

## Elle test protokolü (her A aşaması sonunda kısa, A7'de tam)

1. Yeni kurulum, uçak modu: profil oluştur (yaş 8, 20, 40) → doğru tema açılıyor mu?
2. Ayarlar: Karışık varsayılan, zorlukta dört seçenek (Kolay/Orta/Zor/Karışık), 10–50 sınırı, süre modları ("Süresiz" seçilince "Sıralamaya girmez" notu), eksi puan görünürlüğü (12 ve 13 yaş).
3. Tur: geri sayım, okuma evresi (8 yaş; süre soru uzunluğuna göre 3–20 sn, "Hazırım" ile erken geçiş), doğru/yanlış/süre doldu, seri rozeti x2–x6 (yüzde yok), bonus damlası, bar taşması; tur içinde sayı toplam puan, en yüksek puan ve yüzde görünmüyor; arka plana alıp geri dönme ("Devam Et"), bildirim paneli veya kontrol merkezi açıp kapama (sessiz donma, "Devam Et" yok).
4. Sonuç ve sıralama: ham puan → seri bonusu → toplam sırası, "Bar taştı!", puan aktarımı, en hızlı uygunluğu; süresiz ve tekrar turları sıralamada yok.
5. Akıllı Rehber (uçak modunda; yazarak ve mikrofonla): "Bana namazdan 20 soru sor", "Zor seviyede 30 soru", "Yanlışlarımı tekrar et", "namazı kaçırırsam günah mı?", "asdfgh" → doğru kart; [Değiştir] kayıtlı ayarları değiştirmiyor; 9 yaş profilinde "Risale-i Nur" isteği seviye uyarısıyla "Bediüzzaman'ın hayatı"na dönüyor.
6. Erişilebilirlik: TalkBack/VoiceOver ile tam tur ve Rehber akışı (ekran okuyucuda okuma evresi süresiz, "Hazırım", "Sonraki soru"); metin ölçeği en büyük; hareketi azalt (zemin durur, damla ve taşma anlık); şeffaflığı azalt; yüksek kontrast (Görünüm anahtarı ve sistem ayarı).
7. Ses: sessiz anahtarı (iOS), arka plan sesi kapalı varsayılan; seri sesleri x2–x6 yükselen perde (sabit dosyalar, perde oynaması yok); "Sesleri kapat" ve geri açınca tercihlerin korunması; sesli okuma (otomatik ve elle), kulaklık ve telefon görüşmesi. Enstrümansız mod arayüzde yoktur (karar bekliyor). Tam liste: "Cihazda yapılacaklar (A6)".
