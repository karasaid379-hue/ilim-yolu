# Gizlilik ve mağaza

Bu belge hukuki görüş değildir. Yayından önce güncel Google Play ve App Store politikaları ile KVKK rehberleri yeniden okunmalı, gerekirse bir hukukçuya danışılmalıdır. Araştırma tarihli kaynaklar: `docs/arastirma/`.

## 1. Veri envanteri

| Veri | Dal | Nerede | Amaç | Saklama |
|---|---|---|---|---|
| Ad | 1 | Yalnızca cihaz | Selamlama, profil ayrımı | Profil silinene kadar |
| Yaş | 1 | Cihaz (Dal 2'de yalnızca yaş bandı sunucuda) | Seviye, tema, puan ön ayarı, sıralama ligi | Profil silinene kadar |
| Avatar seçimi | 1 | Cihaz (Dal 2'de hazır avatar kimliği) | Görünüm | Profil silinene kadar |
| Tur sonuçları ve cevaplar | 1/2 | Cihaz; Dal 2'de onaylıysa sunucu | İstatistik, sıralama | Sunucuda ham cevaplar 90 gün, haftalık toplamlar 8 hafta |
| Takma ad | 2 | Sunucu | Herkese açık sıralama | Hesap silinene kadar |
| Kurulum/hesap kimliği | 2 | Cihaz + sunucu | Tur eşleme, tekilleştirme | Hesap silinene kadar |
| Ebeveyn onayı kaydı (küresel sıralama) | 2 | Sunucu | Kanıt | Onay geri alınana kadar + yasal süre |
| Akıllı Rehber komut metni | 1/2 | Dal 1: yalnızca cihazda işlenir, saklanmaz. Dal 2: "Çevrimiçi anlama" açıksa, `PiiScrubber`'dan geçmiş metin sunucu üzerinden yapay zekâ sağlayıcısına gider | Yarışma ayarını anlamak | Saklanmaz, loglanmaz; sağlayıcıda saklama/eğitim kapalı ayar seçilir |
| "Yanlış anladı" bildirimi | 2 | Sunucu | Rehber kalitesi | Niyet JSON'u, istem sürümü, model kimliği; metin yok; 90 gün |

Toplanmayan: e-posta, telefon, konum, fotoğraf, reklam kimliği, kişi listesi. Yapay zekâ sağlayıcısına ad, yaş, seviye, cevap geçmişi ve hesap kimliği gönderilmez.

## 2. Google Play

- Hedef kitlede 13 yaş altı olduğu için **Aileler politikası** geçerlidir: gizlilik politikası zorunlu; reklam yok (olsaydı yalnızca sertifikalı SDK ve kişiselleştirilmemiş); 26 Ağustos 2026'dan itibaren çocuklara yönelik anonim sohbet uygulamaları yasak (bizde sohbet yok).
- **Veri güvenliği formu** Dal 1 ve Dal 2 için ayrı ayrı güncellenir.
- Yapay zekâ içerik politikası (Dal 2): kullanıcının yapay zekâ çıktısını **uygulamadan çıkmadan** bildirebilmesi gerekir.
- Takma adlı küresel sıralamanın "sosyal özellik" sayılıp sayılmadığı yayından önce kontrol edilir.

## 3. App Store

- **Kids kategorisi** (Yönerge 1.3): dış bağlantı ve satın alma ebeveyn kapısı arkasında; üçüncü taraf analitik ve reklam yok; kişisel veri üçüncü taraflara gönderilmez.
- Yönerge 5.1.4 (çocuklar) ve 5.1.2(i): kişisel verinin üçüncü taraf yapay zekâya paylaşılması için açık izin; Kids kategorisinde hiç paylaşılmaz.
- **Akıllı Rehber notu:** Rehber kişisel veri göndermez ve ebeveyn izni aramaz (2026-12-13 kararı). Uygulama Kids kategorisinde yayınlanacaksa, çocuk profillerinde kullanıcı metninin üçüncü taraf yapay zekâya gitmesi incelemede sorun çıkarabilir; B7'de mağaza kategorisiyle birlikte yeniden değerlendirilir (gerekirse çocuk profillerinde "Çevrimiçi anlama" kapalı başlar).
- Yönerge 1.2: yapay zekâ ile içerik oluşturan uygulamalarda filtreleme, bildirme ve engelleme mekanizmaları.
- Gizlilik etiketi (App Privacy) formu.

## 4. KVKK

- Açık rıza ve aydınlatma: çocuklar için veli/vasi üzerinden; aydınlatma metni sade Türkçe.
- Veri minimizasyonu ve amaçla sınırlılık (KVKK m. 4).
- Yurt dışına aktarım (Dal 2 sunucusu veya yapay zekâ servisi yurt dışındaysa): 7499 sayılı Kanun'la değişen m. 9; standart sözleşme kullanılırsa imzadan sonra 5 iş günü içinde Kurul'a bildirim.
- KVKK'nın üretken yapay zekâ rehberi (Kasım 2025): yapay zekâ ile etkileşimde olunduğunun bildirilmesi, veri minimizasyonu, insan denetimi, ebeveynlere yönelik bölüm.

## 5. Ebeveyn kapısı

Çocukların kolayca geçemeyeceği bir işlem (ör. yazıyla verilen iki basamaklı çarpma). Arkasında olanlar: dış bağlantılar, profil silme, küresel sıralamaya katılım (13 yaş altı), hesap silme/veri dışa aktarma. Akıllı Rehber ebeveyn kapısı arkasında değildir (2026-12-13 kararı).

## 6. Yayın kontrol listesi

- [ ] Gizlilik politikası (Türkçe) yayında ve uygulama içinden erişilebilir
- [ ] Veri güvenliği formu / App Privacy formu güncel
- [ ] Hedef yaş grubu ve içerik derecelendirmesi
- [ ] Ebeveyn kapısı tüm hassas işlemlerde
- [ ] Reklam/analitik SDK yok (`sinir_kontrol.sh` + bağımlılık listesi)
- [ ] Künye ve lisanslar ekranı (yazı tipleri, avatarlar, sesler, içerik kaynakları)
- [ ] Dal 2: Akıllı Rehber bilgilendirmesi ve "Çevrimiçi anlama" ayarı, "Yanlış anladı" bildirimi, sağlayıcıya giden istekte kişisel veri olmadığının testi, onay ekranları, hesap silme
- [ ] Mağaza kategorisi kararı Akıllı Rehber'in ebeveyn izni olmadan çalışmasıyla uyumlu mu (bkz. §3)

### Sesli komut (Akıllı Rehber)

- İzinler: iOS `NSMicrophoneUsageDescription` ve `NSSpeechRecognitionUsageDescription` (Türkçe, amaç açık); Android `RECORD_AUDIO`. İzin yalnızca mikrofon düğmesine ilk basışta istenir.
- Ses kaydı saklanmaz ve uygulamadan dışarı gönderilmez; 13 yaş altında yalnızca cihaz üstü tanıma (desteklenmiyorsa mikrofon gizli). Gizlilik metninde ve mağaza veri beyanlarında bu yazılır.
- [ ] Mağaza veri beyanında ses ve konuşma tanıma doğru beyan edildi; çocuk kategorisi şartları B7'de yeniden kontrol edildi.
