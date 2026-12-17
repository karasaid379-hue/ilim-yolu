# Kod inceleme kontrol listesi (İlim Yolu)

`/kod-inceleme` ve `kod-inceleyici` alt ajanı bu listeyi kullanır. Her madde "Kritik" (birleştirme engeli), "Önemli" veya "Küçük" olarak işaretlenir.

## Mimari ve sınır

- [ ] **Kritik:** Dal 1 paketinde Dal 2 importu veya ağ/analitik/reklam paketi yok (`tool/sinir_kontrol.sh`).
- [ ] Dal 2 yalnızca `FeatureModule`, `OutboxReader`, `ContentPackSource`, `IntentParser` üzerinden bağlanıyor.
- [ ] Yeni bağımlılık için gerekçe var; sürüm pub.dev'den doğrulanmış; lisansı uygun.

## Puanlama ve oyun mantığı

- [ ] **Kritik:** Puan yalnızca `ilim_core` içindeki fonksiyonla hesaplanıyor; arayüzde veya sunucuda kopya formül yok.
- [ ] **Kritik (Dal 2):** Sunucu istemcinin gönderdiği puana güvenmiyor; `run_id` ile tekilleştirme var.
- [ ] Zaman ölçümünde `Stopwatch`/`Clock`; `DateTime.now()` puana girmiyor.
- [ ] Durum makinesi geçişleri testli; `asking` dışında dokunma yok sayılıyor.
- [ ] **Kritik:** Tur içinde en yüksek puan ve yüzde gösterilmiyor; sayı `totalScore` (ham + seri bonusu, en az 0; karar 2026-12-15); bar ham puan + bonus katmanıyla çiziliyor (`visibleRaw + visibleBonus == totalScore`), kapasite soru sayısı × 100 (Puanlama v2).
- [ ] Seri rozeti yalnızca x2–x6 gösteriyor (yüzde yok); bonus `3 × min(k − 1, 5)` ile `ilim_core`'dan geliyor.
- [ ] Süresiz ve yanlış tekrarı turları sıralamaya ve genel puana yazılmıyor.
- [ ] Tur uygunluğu yalnız `RoundRules`'tan; filtreli puanda ceza ikinci kez çıkarılmıyor; yeni SQL toplulaştırmasının saf fonksiyonla eşdeğerlik testi var.

## Akıllı Rehber ve yapay zekâ

- [ ] **Kritik:** Yapay zekâ çıktısı yalnızca niyet JSON'u olarak kullanılıyor ve uygulamada `IntentValidator` ile doğrulanıyor (Dal 2'de sunucuda da); geçersiz çıktı karta ulaşmıyor.
- [ ] **Kritik:** Ekranda model metni gösterilmiyor; kart, red ve "anlaşılamadı" metinleri uygulamanın kendi ARB metinleri.
- [ ] **Kritik:** Yapay zekâ soru, cevap veya dinî hüküm üretmiyor; sorular yalnızca onaylı soru bankasından seçiliyor.
- [ ] **Kritik:** Sağlayıcıya yalnızca `PiiScrubber`'dan geçmiş komut metni gidiyor; ad, yaş, seviye, geçmiş veya cihaz kimliği gönderilmiyor.
- [ ] Kullanıcı [Başla]'ya basmadan tur başlamıyor; [Değiştir] kayıtlı ayarları değiştirmiyor.
- [ ] **Kritik:** Sesli komutta ses kaydı saklanmıyor ve gönderilmiyor; her yaşta yalnızca cihaz üstü tanıma (sunucu tanıma yolu yok); izin yoksa mikrofon gizli.
- [ ] Sağlayıcı yokken, zaman aşımında veya internet yokken kural tabanlı ayrıştırıcıya dönülüyor; uygulama çevrimdışı tam çalışıyor.
- [ ] Sağlayıcı `LlmProvider` arayüzünün arkasında; istem dosyası sürümlü (`backend/ilim_server/prompts/quiz_intent_v1.md`); anahtar yalnızca sunucu ortam değişkeninde.

## Gizlilik ve güvenlik

- [ ] **Kritik:** İstemci kodunda API anahtarı, gizli bilgi yok; `.env` commit edilmemiş.
- [ ] **Kritik:** Kişisel veri cihazdan izinsiz çıkmıyor; herkese açık alanda serbest metin yok.
- [ ] Hassas işlemler ebeveyn kapısı arkasında (Akıllı Rehber'in çevrimiçi anlaması bu kapının dışındadır; ilk kullanım bilgisi ve "Çevrimiçi anlama" anahtarı yeterli).
- [ ] Loglarda ad, yaş veya cevap içeriği yok.

## İçerik

- [ ] **Kritik:** Koda gömülü dini metin yok; içerik paketten geliyor.
- [ ] Yalnızca `onayli` sorular yayın paketinde; `dev: true` paket yayın yapısında reddediliyor.

## Dart / Flutter kalitesi

- [ ] Null güvenliği; `!` kullanımı gerekçeli.
- [ ] `async` hatalar yakalanıyor; kullanıcıya Türkçe ve anlaşılır mesaj.
- [ ] Denetleyiciler, zamanlayıcılar, akış abonelikleri `dispose` ediliyor; `mounted` kontrolleri.
- [ ] Riverpod: `ref.watch` yalnızca build'de; yan etkiler `Notifier` metotlarında; gereksiz yeniden çizim yok.
- [ ] drift: işlemler (transaction) doğru; göç ve göç testi var; gerekli indeksler.
- [ ] Widget'lar küçük; tema değerleri tokenlardan; sabit renk/ölçü yok.

## Performans

- [ ] Liste/ızgara öğelerinde ağır işlem yok; `const` yapıcılar.
- [ ] Gerçek `BackdropFilter` yalnız Yüksek kalitede ve `IyGlassScope` (gruplu) içinde; iç içe camda ikinci bulanıklık yok; gerçek camın altında `realUnderlay` (kontrast).
- [ ] Animasyonlar tek `Ticker`/`AnimationController` ile; arka planda duruyor; damla ve taşma efektleri hareketi azalt açıkken anlık duruma geçiyor.
- [ ] Görseller/SVG'ler önbellekli; büyük varlık eklenmemiş.

## Erişilebilirlik ve yerelleştirme

- [ ] Metinler ARB'de; Türkçe büyük/küçük harf dönüşümü doğru.
- [ ] `Semantics` etiketleri; ikon düğmelerinde etiket.
- [ ] Dokunma hedefi ≥ 44 dp; kontrast ≥ 4.5:1.
- [ ] Metin ölçeği 1.6'da taşma yok; "hareketi azalt" ve "şeffaflığı azalt" uyumu.

## Test

- [ ] Yeni mantık için birim testi; yeni ekran için widget + golden test (3 tema).
- [ ] Testler davranışı doğruluyor; zayıflatılmış veya atlanmış test yok.
- [ ] `bash tool/kapi.sh` yeşil.
