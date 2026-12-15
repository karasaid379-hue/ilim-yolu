# B5 · Akıllı Rehber (çevrimiçi) ve açıklamalar

**Amaç:** Dal 1'de cihazda çalışan Akıllı Rehber'e, Serverpod üzerinden değiştirilebilir bir yapay zekâ sağlayıcısıyla daha iyi anlama yeteneği eklemek; yaşa göre sadeleştirilmiş "Neden?" açıklamalarını arka ofiste hazırlamak. Yapay zekâ isteği anlar, uygulama doğrular, sorular onaylı bankadan gelir.

**Önkoşul:** A3 ve B0 (erken YZ hattı, ADR 0008). B1 gelene kadar cihazda üretilen geçici kurulum kimliği ve sunucuda kurulum ve IP başına hız sınırı kullanılır; B1 tamamlanınca hesap kimliğine geçilir. Yanlış tekrarı kartı A5'ten önce de gösterilir; turu başlatma A5 ile gelir.

**Model ve efor (otomatik, `/asama-yurut`):** Plan `planlayici-fable` (Fable · xhigh); kullanılamazsa `planlayici-opus-derin` (Opus · xhigh) · Uygulama `uygulayici-opus` (Opus · high). **Ultracode ve araştırma:** isteğe bağlı çok açılı plan; değerlendirme setini 300 örneğe çıkarma, YZ güvenlik denetimi (istemler `.claude/asama-ayarlari.json`). **Erken YZ hattı:** A3 tamam olunca başlayabilir.

**İlgili skill'ler:** `yz-guvenligi`, `cocuk-gizliligi`, `cevrimdisi-sinir`, `hadis-kurallari`.

## Kapsam

1. **Sağlayıcı katmanı** (`backend/ilim_server`): `LlmProvider` arayüzü (`docs/08-yapay-zeka.md`), en az bir gerçek sağlayıcı uygulaması ve testler için `FakeLlmProvider`. Sağlayıcı ve model adı yapılandırmadan seçilir; API anahtarı yalnızca sunucuda (ortam değişkeni / gizli yönetimi), depoda ve uygulamada yok. Sağlayıcı seçimi `docs/adr/0007-akilli-rehber.md`'nin devamı olarak yeni bir ADR'ye yazılır.
2. **Uç nokta** `AssistantEndpoint.parseQuizIntent(text, catalogVersion)`: kurulum başına hız sınırı; sürümlü istem şablonu `backend/ilim_server/prompts/quiz_intent_v1.md` (konu kataloğu kimlik + Türkçe ad; kullanıcı metni ayraçlar içinde veri olarak; örnekler); sağlayıcının şema destekli yapılandırılmış çıktısı; şema v3 doğrulaması (ADR 0015; `ilim_core` `IntentValidator`, sunucu da aynı paketi kullanır); geçersiz çıktıda bir kez yeniden deneme; yanıtta istem sürümü. Kullanıcı metni loglanmaz ve saklanmaz; yalnızca süre, geçerlilik ve niyet türü ölçülür.
3. **İstemci** (`ilim_online_features`, `ilim_online_data`): `LlmIntentParser implements IntentParser` ( `OnlineModule.intentParser` ile takılır; içinde `RuleBasedIntentParser` yedeği), `PiiScrubber` (profil adı, yaş ifadeleri, telefon, e-posta, adres kalıpları; 200 karakter sınırı), `AssistantApi` (yaklaşık 4 sn zaman aşımı). Birleştirme kuralı: metinde açık sayı, zorluk veya mod sözcüğü varsa kural sonucu kazanır. Uygulama sunucu yanıtını yeniden doğrular.
4. **Kullanım ayarı:** ebeveyn izni yok (2026-12-13 kararı). İlk kullanımda kısa bilgilendirme ("Yazdığın komut, daha iyi anlamak için sunucumuz üzerinden bir yapay zekâ servisine gider; adın ve yaşın gitmez") ve Profil > Akıllı Rehber > "Çevrimiçi anlama" aç/kapa (`SettingsSectionBuilder`). Kapalıyken yalnızca cihazdaki ayrıştırıcı çalışır.
5. **Reddetme politikası:** fetva ve kişisel dini hüküm, bilgi soruları, konu dışı, kişisel veri ve uygunsuz istekler `refuse` niyetiyle döner; uygulama sabit metinlerini gösterir (Dal 1 ile aynı). Model metni ekranda gösterilmez.
6. **"Yanlış anladı" bildirimi:** yapay zekâ ile anlaşılan kartlarda (`Parsed.reportMisunderstanding`); sunucuya niyet JSON'u, istem sürümü ve model kimliği gider, kullanıcı metni gitmez. Google Play yapay zekâ içerik politikasındaki uygulama içi bildirim şartını karşılar.
7. **"Neden?" açıklamaları (arka ofis):** editör aracı onaylı açıklamayı seviyeye göre sadeleştirir; otomatik kontrol (yeni sayı, isim, olgu eklenmemiş mi) + editör onayı; sonuç içerik paketine girer. Çalışma anında çocuğa doğrudan model çıktısı gösterilmez.
8. **Değerlendirme:** `content/yz-degerlendirme/` seti 300 örneğe çıkarılır; kural tabanlı ve yapay zekâ ayrıştırıcıları aynı setle ölçülür; tarihli rapor `docs/arastirma/` altına.
9. **Gizlilik belgeleri:** `docs/09-gizlilik-ve-magaza.md` veri envanteri ve mağaza formları (Veri güvenliği, App Privacy) Rehber'in gönderdiği veriye göre güncellenir.
10. **Sunum desteği:** yalnızca debug yapısında görünen geliştirici önizlemesi: sağlayıcıya gidecek temizlenmiş metin, dönen niyet JSON'u, doğrulama sonucu ve kullanılan ayrıştırıcı (`kDebugMode`; yayın yapısında yok). Erken hatta 7. maddenin çıktısı editör onayıyla doğrudan `content/` YAML'ına yazılır; paketle dağıtım B4'te. Sunum akışı: `docs/13-yapay-zeka-sunumu.md`.

## Kabul ölçütleri

- [ ] Değerlendirme setinde yapay zekâ ayrıştırıcısı ≥ %95 geçerli JSON, ≥ %90 tam eşleşme, reddetme vakalarında %100.
- [ ] Şemaya uymayan veya bilinmeyen konu içeren çıktı asla karta ulaşmıyor (sunucu ve istemci testleri).
- [ ] Sağlayıcıya giden istekte ad, yaş, seviye, hesap kimliği ve cevap geçmişi yok; loglarda kullanıcı metni yok (yakalanan istek ve log testleri).
- [ ] Zaman aşımı, ağ hatası, bozuk JSON, hız sınırı ve "Çevrimiçi anlama" kapalıyken kural tabanlı sonuca düşülüyor; kullanıcı akışı aynı (testler).
- [ ] Sağlayıcı yapılandırmayla değiştirilebiliyor; `FakeLlmProvider` ile uçtan uca test geçiyor.
- [ ] `main_offline` yapısı değişmeden çalışıyor (çevrimdışı gerileme testi); Dal 1 paketlerine import yok (`tool/sinir_kontrol.sh`).

## Kapı

`bash tool/kapi.sh` + sunucu testleri + değerlendirme raporu.

## Claude Code istemi

```
/asama-yurut B5
Ek not: Sağlayıcının yapılandırılmış çıktı (JSON şeması) özelliğini ve veri saklama ayarlarını güncel
belgelerden doğrula; istem şablonlarını sunucuda sürümlü dosyalar olarak tut. IntentParser,
QuizIntent ve IntentValidator Dal 1'de yazıldı: bunları değiştirme, yalnızca kullan. Dal 1 paketinde
değişiklik gerekirse dur ve bana sor. Değerlendirme setini content/yz-degerlendirme/ altında büyüt.
```

## Riskler

- Modeller hadis ve fıkıhta güvenilmez: bu aşamada model hiçbir dini bilgi üretmez; yalnızca niyet döndürür ve onaylı metni (arka ofiste) sadeleştirir.
- Mağaza: uygulama Apple Kids kategorisinde veya Google Play'de 13 yaş altını hedefleyerek yayınlanırsa, ebeveyn izni olmadan çocuk metninin yapay zekâ servisine gitmesi incelemede sorun çıkarabilir. B7'de mağaza kategorisiyle birlikte yeniden değerlendirilir; gerekirse çocuk profillerinde "Çevrimiçi anlama" kapalı başlar.
- Maliyet ve kötüye kullanım: hız sınırı ve yanıt önbelleği (aynı temizlenmiş metin için) ile sınırlandırılır.
