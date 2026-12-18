# Gizlilik ve mağaza

Bu belge hukuki görüş değildir. Yayından önce güncel Google Play ve App Store politikaları ile KVKK rehberleri yeniden okunmalı, gerekirse bir hukukçuya danışılmalıdır. Araştırma tarihli kaynaklar: `docs/arastirma/`.

## 1. Veri envanteri

| Veri | Dal | Nerede | Amaç | Saklama |
|---|---|---|---|---|
| Ad | 1 | Yalnızca cihaz (`user.db`) | Selamlama, profil ayrımı | Profil silinene kadar |
| Yaş | 1 | Cihaz (Dal 2'de yalnızca yaş bandı sunucuda) | Seviye, tema, puan ön ayarı, sıralama ligi | Profil silinene kadar |
| Avatar seçimi | 1 | Cihaz (Dal 2'de hazır avatar kimliği) | Görünüm | Profil silinene kadar |
| Tur sonuçları ve cevaplar | 1/2 | Cihaz; Dal 2'de onaylıysa sunucu | İstatistik, sıralama | Sunucuda ham cevaplar 90 gün, haftalık toplamlar 8 hafta |
| Turun puanlama ayarı (`scoring_version`, `guarantee_percent`, `penalty_enabled`, `streak_step`, `streak_cap`) ve bilgi amaçlı `penalty_points`, `average_response_ms` | 1/2 | Cihaz (`rounds`, şema v4; giden kutusu yükü v2); Dal 2'de onaylıysa sunucu | Sunucunun puanı yaş bandından değil turun kendi ayarından yeniden hesaplaması | Tur sonuçlarıyla aynı |
| Ses, sesli okuma, titreşim ve kontrast tercihleri (`sound_muted`, `sfx_*`, `sfx_volume`, `background_sound`, `background_volume`, `read_aloud`, `haptics`, `instrument_free`, `high_contrast`) | 1 | Yalnızca cihaz (`user.db`, `profiles`, şema v6); **giden kutusuna girmez, sunucuya gönderilmez** | Arayüz sesi, sesli okuma ve erişilebilirlik tercihleri | Profil silinene kadar |
| Takma ad | 2 | Sunucu | Herkese açık sıralama | Hesap silinene kadar |
| Kurulum/hesap kimliği | 2 | Cihaz + sunucu | Tur eşleme, tekilleştirme | Hesap silinene kadar |
| Ebeveyn onayı kaydı (küresel sıralama) | 2 | Sunucu | Kanıt | Onay geri alınana kadar + yasal süre |
| Akıllı Rehber komut metni | 1/2 | Dal 1: yalnızca cihazda işlenir, saklanmaz. Dal 2: "Çevrimiçi anlama" açıksa, `PiiScrubber`'dan geçmiş metin sunucu üzerinden yapay zekâ sağlayıcısına gider | Yarışma ayarını anlamak | Saklanmaz, loglanmaz; sağlayıcıda saklama/eğitim kapalı ayar seçilir |
| "Yanlış anladı" bildirimi | 2 | Sunucu | Rehber kalitesi | Niyet JSON'u, istem sürümü, model kimliği; metin yok; 90 gün |
| Sürüm politikası (`app_version_policy`: en düşük desteklenen ve son uygulama sürümü, bakım bayrağı) | 2 (B0) | Sunucu | Eski sürümü uyarmak, bakım bildirmek | **Kişisel veri yok**; süresiz |
| Serverpod oturum ve sorgu logları | 2 (B0) | Sunucu | Hata ayıklama | 30 gün (`sessionLogs`; öneri, ADR 0020 danışman onayı bekliyor). Log satırına, sorgu metnine ve hata iletisine kişisel veri yazılmaz; kalıcı sorgu logunu tek başına kapatan bir ayar yoktur, karar B1'de |

Toplanmayan: e-posta, telefon, konum, fotoğraf, ses kaydı, reklam kimliği, kişi listesi. Yapay zekâ sağlayıcısına ad, yaş, seviye, cevap geçmişi ve hesap kimliği gönderilmez.

**Not (B1 ve B2 çocuk gizliliği denetimi):** Tur kaydında ve giden kutusu yükünde yaş ve seviye yoktur; yalnızca garanti payı `c` (`guarantee_percent`) vardır. Ancak `guarantee_percent = 80` kullanıcının 10 yaş ve altında olduğunu ele verir (11 yaş ve üstünde 60). B1 ve B2 denetimi bu alanın gönderimini ve sunucuda saklanmasını bu bilgiyle değerlendirir. Uygulama bu değeri loglara yazmaz (`ScoringPolicy` ve `FinishedRound` metin çıktısında yoktur).

**Sunucu tarafı (B0, ADR 0020 ve ADR 0021):** Sunucuya giden tur yükünde `reading_ms` **gönderilmez** (yaşı ve ekran okuyucu kullanımını dolaylı ele verir; engellilik özel nitelikli veri sayılabilir). Yükte yerel profil kimliği, ad, yaş, seviye, puan, ceza ve ortalama süre de yoktur; sunucu puanı cevaplardan ve içerik paketinden kendisi hesaplar. Sunucuda tam doğum tarihi tutulmaz (yalnız yaş bandı), donanım cihaz kimliği alınmaz (yalnız kuruluma özel rastgele kimlik). Saklama süreleri (ham cevap 90 gün ↔ haftalık tablo 8 hafta çelişkisi dahil), hesap silme, yedekler, rıza ve yurt dışı aktarım maddeleri ADR 0020'de **"danışman onayı bekliyor"** olarak durur; üretime dağıtım o onaya kadar kapalıdır.

**A6 ses tercihleri:** `read_aloud` boşsa (NULL) yaş varsayılanı geçerlidir (1–6 yaş açık); yaş bu sütundan çıkarılamaz. Soru metni sesli okumada yalnız cihaz üstünde okunur; metin cihazdan çıkmaz.

**A5 yeni alanları (yalnız cihazda, `user.db`; giden kutusu yükü değişmez):** cevapta `topic_id`, `difficulty`, `answered_at`; turda `local_day` (cihazın yerel günü), `counts_toward_score`, `speed_eligible`; rozette `run_id`, `detail`. "Bu cihaz" sıralamasında profil adları yalnız cihazda görünür.

### Silme

- Profil silinince profilin satırları ve ona bağlı ayar, tur, cevap, rozet ve giden kutusu satırları zincirleme silinir. Silme `PRAGMA secure_delete = ON` ile yapılır, ardından `PRAGMA wal_checkpoint(TRUNCATE)` çalışır; test ana veritabanı dosyasında ve `-wal` dosyasında ad baytlarının kalmadığını denetler.
- Gizlilik metinleri ve arayüz "veriler bu cihazdaki veritabanından kaldırılır" der; **"kalıcı olarak" veya "kesin olarak silinir" denmez.** Nedeni: flash bellek yıpranma dengelemesi eski blokları bir süre tutabilir; işletim sistemi yedekleri ve dosya sistemi kopyaları uygulamanın denetiminde değildir.
- Yedekler: Android'de `allowBackup=false`; iOS'ta veritabanının yedekten hariç tutulması A7'de yapılır. Uygulamada veri dışa aktarma özelliği yoktur.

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
- Barındırma, saklama süreleri, rıza süreci ve aktarım mekanizması için bu belgedeki değerler öneridir; ayrıntı ve açık maddeler: `docs/adr/0020-barindirma-kvkk-ve-veri-yasam-dongusu.md` (danışman onayı bekliyor). Serverpod Cloud Frankfurt'ta (AB) çalışır; bu, verinin Türkiye'de tutulduğu anlamına gelmez.
- Yurt dışına aktarım (Dal 2 sunucusu veya yapay zekâ servisi yurt dışındaysa): 7499 sayılı Kanun'la değişen m. 9; standart sözleşme kullanılırsa imzadan sonra 5 iş günü içinde Kurul'a bildirim.
- KVKK'nın üretken yapay zekâ rehberi (Kasım 2025): yapay zekâ ile etkileşimde olunduğunun bildirilmesi, veri minimizasyonu, insan denetimi, ebeveynlere yönelik bölüm.

## 5. Ebeveyn kapısı

**Bu kapı kimlik doğrulaması değildir; çocukların ayarları yanlışlıkla değiştirmesini zorlaştırır.** Aynı cümle kodun açıklamasında da yazılıdır.

- Soru: yazıyla sorulan çarpma (iki basamaklı × tek basamaklı, ör. "on dört kere altı"); her açılışta rastgele üretilir.
- Üç yanlışta 30 sn bekleme. Yanlış sayacı ve bekleme `user.db` `app_meta` tablosunda kalıcı saklanır; uygulama yeniden açılınca bekleme süresi **tam baştan** başlar, böylece yeniden başlatmak kapıyı açmaz.
- Arkasında olanlar: yeni profil (ilk profil hariç), profil silme, yaş düzenleme, **profil değiştirme** (etkin profilden başka bir profile her geçiş; çocuk ↔ yetişkin dahil), dış bağlantılar, küresel sıralamaya katılım (13 yaş altı), hesap silme/veri dışa aktarma (Dal 2).
- Kapısız olanlar: ad, avatar, tema, görünüm ve görsel kalite.
- Kapısız kalan profil geçişleri (kapı ya hiç gerekmez ya da zaten geçilmiştir): uygulama açılışında son profilin kendiliğinden açılması (K2); yeni profil oluşturulunca o profile geçilmesi; silme sonrası kalan profile düşülmesi. Bunlar için bir kez daha soru sorulmaz. Kodda etkin profili değiştiren tek yol `ActiveProfile.select`'tir ve `ParentGateAction.switchProfile` kanıtı (`ParentGatePassed`) ister. Kanıtı yalnızca kapı üretir: `ParentGate.confirm` geçilince kanıtı, geçilmezse `null` döner; kanıtın kurucusu kapının kütüphanesine kapalıdır, test fabrikası (`ParentGatePassed.forTesting`) `lib/` altında yasaktır. Profil oluşturma rotası yalnızca `newProfile` kanıtıyla açılır. Tarama testi (`profile_switch_paths_test`) başka yol açılmasını (değişkene alınmış notifier üzerinden çağrı dahil) engeller.
- Profil değiştirmenin kapıda olmasının nedeni (kullanıcı kararı 2026-12-15): çocuk kendi profilinden başka bir profile (ör. yetişkinin profiline) istediği gibi geçip o profilin yaş kurallarını ve kayıtlarını kullanamasın. Kalıcı yanlış sayacı ve bekleme öteki kapılı işlemlerle ortaktır.
- Yeni profilin kapıda olmasının nedeni: çocuk yüksek bir yaşla profil açarak yaş kısıtlarını (eksi puan, seviye, sesli komut kuralı) aşamasın.
- Akıllı Rehber ebeveyn kapısı arkasında değildir (2026-12-13 kararı).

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

Karar kaydı: `docs/adr/0016-sesli-komut.md`.

- **Dal 1:** sesli komut yayında yoktur. Android manifestinde `INTERNET` ve `RECORD_AUDIO` yoktur (`tool/sinir_kontrol.sh` izin beyaz listesiyle denetler); iOS'ta mikrofon ve konuşma tanıma izin metinleri eklenmez. Veri beyanında ses ve konuşma tanıma yoktur.
- **Dal 2:** gömülü çevrimdışı motor (Sherpa-ONNX veya Vosk) eklenince izinler (iOS `NSMicrophoneUsageDescription`, Android `RECORD_AUDIO`; Türkçe, amaç açık) yalnızca mikrofon düğmesine ilk basışta istenir. Her yaşta yalnızca cihaz üstü tanıma; yoksa mikrofon gizli.
- Gizlilik metninde iki ayrı madde yazılır:
  1. "Uygulama sesi kaydetmez, saklamaz, göndermez."
  2. İşletim sisteminin konuşma tanıyıcısı uygulamanın denetiminde değildir ve sesi cihaz dışına gönderebilir; bu yüzden uygulama onu kullanmaz (Dal 1'de hiç tanıma yok, Dal 2'de gömülü motor).
- [ ] Dal 2: mağaza veri beyanında ses ve konuşma tanıma doğru beyan edildi; çocuk kategorisi şartları B7'de yeniden kontrol edildi.
