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
| Küçük ekran ve büyük metin | `flutter_test` yerleşim testi (golden değil) | Profil, ana ekran, ayarlar, Rehber alt sayfası ve kartı | 320×568 ve 360×640 ekranda metin ölçeği 2.0: taşma yok, içerik kaydırılabilir, birincil düğmeler erişilebilir |
| Erişilebilirlik | `meetsGuideline` | Ana akış ekranları | Kontrast, dokunma hedefi, etiketli hedefler; seri rozeti ve bar taşması ekran okuyucuda metin olarak okunur. `textContrastGuideline` piksel örneklemesinin yanıldığı yerde (ince kenarlıklı hap, filigran üstünde kısa metin) oran tema renklerinden ölçülür |
| Entegrasyon | `integration_test` | Çevrimdışı tam akış | Profil → ayar → tur → sonuç → sıralama (uçak modunda); Rehber komutu → kart → Başla → tur (uçak modunda) |
| Sunucu (Dal 2) | Serverpod test araçları + Docker PostgreSQL | Uç noktaların tamamı | Idempotency, yeniden puanlama, sıralama SQL'i (zorluk hücreleri, "tümü" yok; süresiz ve tekrar turları hariç) |
| Sözleşme (Dal 2) | Paylaşılan test vektörleri | Puan formülü, niyet şeması | Uygulama ve sunucu aynı puanı üretir; `niyet.schema.json` iki tarafta aynı sonucu verir |
| Yapay zekâ (Dal 2) | `FakeLlmProvider` + kayıtlı cevaplar | `AssistantEndpoint.parseQuizIntent`, `LlmIntentParser` | Geçersiz JSON, şema dışı konu, zaman aşımı (~4 sn) ve sağlayıcı yokken kurala dönüş; açık sayı/zorluk/mod sözcüklerinde kuralların önceliği; sağlayıcıya giden metinde ad, yaş ve iletişim bilgisi bulunmaması |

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
6. Erişilebilirlik: TalkBack/VoiceOver ile tam tur ve Rehber akışı; metin ölçeği en büyük; hareketi azalt (zemin durur, damla ve taşma anlık); şeffaflığı azalt.
7. Ses: sessiz anahtarı (iOS), arka plan sesi kapalı varsayılan, enstrümansız mod; seri sesleri x2–x6 yükselen perde.
