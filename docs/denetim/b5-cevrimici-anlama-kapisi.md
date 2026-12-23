# B5 denetim listesi: çevrimiçi anlama kapısı

Bu liste, Akıllı Rehber'in çevrimiçi anlamasının (B5) **gerçek kullanıcı trafiğine** açılmadan önce kapanması gereken maddeleri toplar. Kod testleriyle kanıtlanamayan işletim, hukuk ve mağaza adımları buradadır. Kararlar: [ADR 0022](../adr/0022-rehber-llm-saglayicisi.md), [ADR 0023](../adr/0023-cevrimici-anlama-kapisi.md), [ADR 0024](../adr/0024-rehber-cevrimici-calisma-kurallari.md).

> Hazırlanma tarihi: 2026-12-19. Hukuki maddeler danışman onayı olmadan kapanmış sayılmaz. Bir madde işaretlenirken tarih, kim ve kanıt (belge, ekran görüntüsü, yazışma) yazılır.

- **Durum:** Açık. Canlı kullanım **yayın engelli** (ADR 0022 §6).
- **Tarih:** 2026-12-19

## 1. Yayın engeli (en önce)

- [ ] **Google'dan yazılı uygunluk** (Gemini API ek koşulları "Age Requirements" ve Google Cloud §20(d): 18 yaş altının erişmesi muhtemel uygulamalarda kullanım yasağı) **ya da** farklı sağlayıcı kararı (yeni ADR). Kanıt: yazışma ya da imzalı ek. ADR 0022 durumu ve koddaki durum sabiti ayrı bir değişiklikle güncellenir.
- [ ] Koşullardaki "profesyonel veya ticari amaçla, tüketici kullanımı için değil" maddesinin son kullanıcıya sunulan bir uygulamaya etkisi değerlendirildi **[DANIŞMAN]**.

## 2. Hukuk görüşü [DANIŞMAN]

- [ ] KVKK m.6: gerçek kullanıcı komutlarının (dini konu seçimi) kişiyle ilişkilendirildiğinde özel nitelikli veri çıkarımı riski; hukuki dayanak (açık rıza mı) ve rıza metni (ADR 0022 §5).
- [ ] KVKK m.9: Gemini API yolunda konum taahhüdü olmadan yurt dışına aktarım; aktarım basamağı (yeterlilik, uygun güvenceler, arızi istisna), standart sözleşme ve Kurul bildirimi (ADR 0020 §5, ADR 0022 §7). AB'de işleme gerekirse Vertex AI `eu` seçeneği ayrı kararla.
- [ ] Sağlayıcı sözleşmesi: Google'ın veri işleyen olduğu ürünler için Veri İşleme Eki (ücretli katman) kabul edildi; alt işleyen listesi incelendi.
- [ ] `installId` ve IP adresinin (yalnız bellekte, HMAC'li, süreç ömrü) kişisel veri değerlendirmesi (ADR 0020 §1, ADR 0024 §4).
- [ ] "Yanlış anladı" günlük toplamlarının 12 ay saklanması (ADR 0024 §7).
- [ ] Yetişkin profilde açık onay metninin yeterliliği (Apple 5.1.2(i)); bilgilendirme metninin mutlak güvence vermediği doğrulandı.

## 3. Mağaza kategorisi (B7)

- [ ] Mağaza kategorisi ve yaş derecelendirmesi seçildi; Kids kategorisi (Apple 1.3) ya da 13 yaş altını hedefleyen Google Play ayarları ile çevrimiçi anlamanın birlikte durumu değerlendirildi.
- [ ] Apple App Privacy ve Google Play Veri güvenliği formları, Rehber'in gönderdiği veriye göre dolduruldu (docs/09).
- [ ] Mağaza notlarında "Yanlış anladı" bir kullanıcı deneyimi geri bildirimi olarak anlatıldı; Google Play yapay zekâ içerik politikası uyumu ayrıca değerlendirildi (ADR 0023 §8).

## 4. Veri envanteri (docs/09)

- [ ] Envantere eklendi: temizlenmiş komut metni (sağlayıcıya; yalnız 18+ ve onaylı), `installId` ve IP (yalnız sunucu belleği, HMAC'li, süreç ömrü), bilgilendirme onay sürümü (cihazda), "Yanlış anladı" günlük toplamları (sunucu, 12 ay), `assistant_daily_usage` toplamları ve `assistant_spend_watermark` harcama filigranı (kişisel veri yok, 12 ay).
- [ ] Gizlilik metni Google'ın kötüye kullanım izleme kaydını açıklıyor: Gemini API'de 55 gün, konum taahhüdü yok, işaretlenen içerikte yetkili çalışan incelemesi; `store: false` bu kaydı kaldırmaz (ADR 0022 §4.3).
- [ ] Onay diyaloğu sağlayıcının adını (Google, Gemini) ve aynı güvenlik incelemesini söylüyor.

## 5. Sağlayıcı projesi işletimi (ADR 0022)

- [ ] Gerçek trafik için **ücretli** katman: faturalandırması açık Cloud projesi. `GEMINI_TIER=free` staging ve production'da yok (sunucu başlamaz; test var).
- [ ] AI Studio > Logs > Settings: **generateContent proje kaydı kapalı** (kullanıcı kararı 2026-12-19). 2026-10-26 ve sonrası açılan projelerde varsayılan açıktır. Ekran görüntüsü kanıt olarak eklendi. Bu ayar istek düzeyindeki zorunlu `store: false`'un yerine geçmez, ona ek savunmadır.
- [ ] Hiçbir veri seti oluşturulmadı ve Google'la paylaşılmadı.
- [ ] Her generateContent isteğinde (yeniden deneme dahil) `store: false` gönderildiği yakalanan istek testiyle gövdede doğrulandı (görev 18).
- [ ] İstekte JSON çıktısı `responseMimeType: "application/json"` + `responseJsonSchema` ile isteniyor; `maxOutputTokens` = 1024.
- [ ] AI Studio'da proje düzeyi aylık harcama tavanı ayarlandı (ek savunma; deneysel, ~10 dk gecikme).
- [ ] `B5_DAILY_SPEND_LIMIT_USD` bilinçli olarak 0'dan farklı bir değere ayarlandı (varsayılan 0: ücretli çağrı yok).
- [ ] API anahtarı yalnız sunucuda (`passwords.yaml` ya da ortam değişkeni); depoda, istemcide, logda yok. Anahtar URL sorgu dizgisinde değil, `x-goog-api-key` başlığında.
- [ ] Ücretsiz katman kotası (Hydrogen RPM/RPD) AI Studio panelinden okunup docs/14'e yazıldı.
- [ ] Interactions API kullanılmıyor; kullanılırsa `store: false` zorunlu.

## 6. Sunucu tarafı yetişkin yetkisi (B1)

- [ ] Sunucu tarafında hesap ve profil yetkilendirmesi kuruldu.
- [ ] En az yetkili, imzalı "yetişkin" yetkisi tasarlandı ve uygulandı (doğum tarihi ya da yaş değil).
- [ ] Geliştirici erişim belirteci (`ASSISTANT_DEV_ACCESS_TOKEN`) staging ve production yapılandırmasında tanımlı değil (tanımlıysa sunucu başlamaz; test var). Belirteç gerçek kullanıcı kimlik doğrulaması sayılmadı.
- [ ] Yaşın sağlayıcıya hiçbir koşulda gitmediği yeniden doğrulandı.

## 7. Vekil ve hata izleme gövde kaydı (ADR 0024 §11)

- [ ] Ters vekil (nginx, Caddy, bulut yük dengeleyici vb.) istek ve yanıt gövdesini loglamıyor; erişim logunda sorgu dizgisi metin taşımıyor. Ayar docs/14'te.
- [ ] Hata izleme aracı (varsa, sunucu tarafında) istek ve yanıt gövdesi kaydetmiyor. İstemcide hata izleme SDK'sı yok (yasak paket testi).
- [ ] Serverpod oturum logları: `AssistantEndpoint` için `logSessions => false`; sızıntı testi yeşil (görev 21).

## 8. Geliştirme, değerlendirme ve hoca sunumu

- [ ] Ücretsiz katmana yalnız sentetik veri gitti (ADR 0022 §5 sınıf 1). Değerlendirme setindeki kişisel veri satırları uydurma (`0500 000 00 0N` biçimli numaralar, `example.com`, açıkça uydurma adresler).
- [ ] Sunumda yalnız önceden hazırlanmış ve denetlenmiş komut listesi kullanıldı; liste dosyası ve denetleyen kişi kayıtlı.
- [ ] Geliştiricinin serbest komutları istemci temizleyicisinden ve sunucu korumasından geçti.
- [ ] Sunum ortamı izole test ortamı; gerçek kullanıcı verisi yok.

## 9. Yaş kapısı (ADR 0023)

- [ ] 18 altı her profilde (1–3, 4–6, 7–10, 11–14, 15–17) ve yaşı bilinmeyen profilde sunucu hiç çağrılmıyor (politika ve widget testleri).
- [ ] Yetişkin profilde varsayılan kapalı; açmak bilgilendirme ve açık onay istiyor; onay sürümü saklanıyor.
- [ ] Yaş 18 altına düzenlenince ayar kapanıyor ve onay siliniyor.
- [ ] B6 kapsamı "18 altı elle avatar" kararına göre güncellendi.
