# Test stratejisi

## Katmanlar

| Katman | Araç | Kapsam hedefi | Örnek |
|---|---|---|---|
| Birim (saf Dart) | `package:test` | `ilim_core` ≥ %90 | Puanlama v2 vektörleri (Örnek A 694 + 21 = 715, Örnek B 747 + 21 = 768, kusursuz tur 1.000 + 105 = 1.105; en yüksek toplam 115n − 45), seri x2–x6 tavanı, mod kuralı (10 sn sonrası c × 100), yaş→tema, sıralama, rozetler |
| Akıllı Rehber (saf Dart) | `package:test` + tablo testleri | `IntentValidator`, `IntentResolver`, `RuleBasedIntentParser`, `PiiScrubber` %100 dal kapsamı | `content/yz-degerlendirme/ornek.jsonl` ve en az 60 ifadelik tablo (≥ %90 tam eşleşme, fetva ve dinî hüküm reddi %100); sayı yuvarlama (12 → 10, 100 → 50); "karışık" ayrımı; seviye filtresi; bankada az soru uyarısı |
| Sesli komut | `flutter_test` + sahte konuşma tanıyıcı | Mikrofon akışının tamamı | Konuş → metin alana → kart; izin reddi ve tanıyıcı yokken düğme gizli; 13 yaş altında cihaz üstü tanıma yoksa düğme gizli; ses verisi dışarı gitmiyor |
| Depo | drift `NativeDatabase.memory()` | ≥ %80 | Filtreli soru seçimi (karışık zorluk dahil), tek işlemde tur kaydı, `MistakeRepository` (yanlış veya süresi dolan, sonra doğru cevaplanmayan sorular), göçler |
| Widget | `flutter_test` | Her ekran ve bileşen | Şık durumları, ayarların sınırları, profil oluşturma, Rehber alt sayfası ve "Yarışman Hazır!" kartı (onaysız tur başlamaz) |
| Golden | `flutter_test` golden | Her ekran × 3 tema × metin ölçeği 1.0/1.6 | Ana ekran, Cam zemini (gece ve gündüz), soru (canlı, seri ve damla, tam dolum, taşma katmanı), sonuç, sıralama, Rehber kartı (hazır, tekrar turu, anlaşılamadı, reddedildi); referans görüntüler `design/onizleme/` (bar ve seri madalyonu için referans `docs/06-tasarim-sistemi.md` v3; bu ikisinde tuval görüntüleri eskidir) |
| Erişilebilirlik | `meetsGuideline` | Ana akış ekranları | Kontrast, dokunma hedefi, etiketli hedefler; seri rozeti ve bar taşması ekran okuyucuda metin olarak okunur |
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
3. Tur: geri sayım, okuma süresi (8 yaş), doğru/yanlış/süre doldu, seri rozeti x2–x6 (yüzde yok), bonus damlası, bar taşması; tur içinde en yüksek puan ve seri dahil toplam görünmüyor; arka plana alıp geri dönme.
4. Sonuç ve sıralama: ham puan → seri bonusu → toplam sırası, "Bar taştı!", puan aktarımı, en hızlı uygunluğu; süresiz ve tekrar turları sıralamada yok.
5. Akıllı Rehber (uçak modunda; yazarak ve mikrofonla): "Bana namazdan 20 soru sor", "Zor seviyede 30 soru", "Yanlışlarımı tekrar et", "namazı kaçırırsam günah mı?", "asdfgh" → doğru kart; [Değiştir] kayıtlı ayarları değiştirmiyor; 9 yaş profilinde "Risale-i Nur" isteği seviye uyarısıyla "Bediüzzaman'ın hayatı"na dönüyor.
6. Erişilebilirlik: TalkBack/VoiceOver ile tam tur ve Rehber akışı; metin ölçeği en büyük; hareketi azalt (zemin durur, damla ve taşma anlık); şeffaflığı azalt.
7. Ses: sessiz anahtarı (iOS), arka plan sesi kapalı varsayılan, enstrümansız mod; seri sesleri x2–x6 yükselen perde.
