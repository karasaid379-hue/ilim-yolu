# Gizlilik ve mağaza

Bu belge hukuki görüş değildir. Yayından önce güncel Google Play ve App Store politikaları ile KVKK rehberleri yeniden okunmalı, gerekirse bir hukukçuya danışılmalıdır. Araştırma tarihli kaynaklar: `docs/arastirma/`.

## 1. Veri envanteri

Çevrimdışı sürümün sütun düzeyindeki envanteri `docs/magaza/veri-envanteri.yaml` dosyasındadır ve testle şemaya bağlıdır (`packages/ilim_offline_data/test/data_inventory_test.dart`). Aşağıdaki tablo özettir; Dal 1 verisinde çelişki olursa YAML geçerlidir. Mağaza taslakları: `docs/magaza/`.

| Veri | Dal | Nerede | Amaç | Saklama |
|---|---|---|---|---|
| Ad | 1 | Yalnızca cihaz (`user.db`) | Selamlama, profil ayrımı | Profil silinene kadar |
| Yaş | 1 | Cihaz (Dal 2'de yalnızca yaş bandı sunucuda) | Seviye, tema, puan ön ayarı, sıralama ligi | Profil silinene kadar |
| Avatar seçimi (hazır avatarın adı ya da parça kimlikleri; kişi türü, ten, saç, başlık, sakal, yüz dahil) | 1 | Yalnızca cihaz (`user.db`, `avatar_id`); sunucuya gönderilmez. Herkese açık gösterim B3'te ayrıca karara bağlanır ve ayrı izin ister | Görünüm | Profil silinene kadar |
| Tur sonuçları ve cevaplar | 1/2 | Cihaz; Dal 2'de onaylıysa sunucu | İstatistik, sıralama | Sunucuda ham cevaplar 90 gün, haftalık toplamlar 8 hafta |
| Turun puanlama ayarı (`scoring_version`, `guarantee_percent`, `penalty_enabled`, `streak_step`, `streak_cap`) ve bilgi amaçlı `penalty_points`, `average_response_ms` | 1/2 | Cihaz (`rounds`, şema v4; giden kutusu yükü v2); Dal 2'de onaylıysa sunucu | Sunucunun puanı yaş bandından değil turun kendi ayarından yeniden hesaplaması | Tur sonuçlarıyla aynı |
| Ses, sesli okuma, titreşim ve kontrast tercihleri (`sound_muted`, `sfx_*`, `sfx_volume`, `background_sound`, `background_volume`, `read_aloud`, `haptics`, `instrument_free`, `high_contrast`) | 1 | Yalnızca cihaz (`user.db`, `profiles`, şema v6); **giden kutusuna girmez, sunucuya gönderilmez** | Arayüz sesi, sesli okuma ve erişilebilirlik tercihleri | Profil silinene kadar |
| Takma ad | 2 | Sunucu | Herkese açık sıralama | Hesap silinene kadar |
| Kurulum/hesap kimliği | 2 | Cihaz + sunucu | Tur eşleme, tekilleştirme | Hesap silinene kadar |
| Ebeveyn onayı kaydı (küresel sıralama) | 2 | Sunucu | Kanıt | Onay geri alınana kadar + yasal süre |
| Akıllı Rehber komut metni | 1/2 | Dal 1: yalnızca cihazda işlenir, saklanmaz. Dal 2: yalnız **18 yaş ve üstü** profilde ve "Çevrimiçi anlama" açık onayla açıksa, istemci temizleyicisinden (`PiiScrubber`) ve sunucu korumasından geçmiş metin sunucu üzerinden yapay zekâ modeline gider. Cihazdaki kuralın bilgi sorusu ya da konu dışı diye reddettiği istekler de gider; fetva, kişisel veri ve uygunsuz diye reddettikleri cihazda kalır (ADR 0024 §8.10). **Ana sağlayıcı (ADR 0026):** Anthropic Claude Haiku 5.5; metin yurt dışındaki bir yapay zekâ şirketine gider. Staging ve production kilitlidir, bugün yalnız sentetik geliştirme verisi gider. **Kendi sunucumuzdaki Qwen (ADR 0025) ve Gemini (ADR 0022):** kodda durur, canlıda kullanılmaz | Yarışma ayarını anlamak | Bizde saklanmaz ve loglanmaz (yalnız süreç belleğinde, HMAC anahtarlı 24 saatlik niyet önbelleği; düz metin anahtarda yok). Anthropic: girdi ve çıktı eğitimde kullanılmaz, 30 gün içinde silinir, işaretlenen içerik daha uzun saklanır (aşağıda §1.1). Kendi model sunucumuzda istek/istem logu kapalı tutulur (docs/14 §9a). Gemini'de API kaydı kapalı (`store: false` + proje ayarı); **Google'ın kötüye kullanım izleme kaydı 55 gün, kapatılamaz** (aşağıda §1.1) |
| Rehber komut metni, kiralık GPU sunucusunda işlenirken | 2 (B5, ADR 0025) | Barındırma sağlayıcısının (kiralık GPU) altyapısı; **veri işleyen** olarak barındırma şirketi. Yer henüz kesin değil | Modelin niyeti çözmesi | Yalnız istek süresince bellekte; model sunucusunda istek logu kapalı. Barındırma şirketiyle veri işleme sözleşmesi ve KVKK m.9 (yurt dışıysa) **[DANIŞMAN]**; production kilidi bu konular kapanana kadar kapalı |
| Çevrimiçi anlama ayarı ve onayı | 2 (B5) | Yalnız cihaz (uygulama destek dizininde JSON dosyası) | Profil başına açık/kapalı ve onaylanan bilgilendirme sürümü | Kapatınca onay silinir; 18 altına düzenlenen profilde silinir; bilgilendirme eskirse ayar kapanır |
| Rehber kurulum kimliği (`installId`) | 2 (B5) | Cihaz (rastgele; ad, yaş, cihaz kimliği değil); sunucuda **yalnız bellek**, süreç ömrü gizli anahtarıyla HMAC'li | Sunucu hız sınırı | Sunucuda diske, veritabanına ve loga yazılmaz; sağlayıcıya gitmez. Ayar kapatılınca cihazda yenilenir |
| IP adresi (Rehber istekleri) | 2 (B5) | Sunucu, **yalnız bellek**, HMAC'li | IP başına hız sınırı | Diske, veritabanına ve loga yazılmaz; sağlayıcıya gitmez. **Politika isteğinde** (açma dokunuşunda, onaydan önce) de IP yalnız bağlantı süresince bellekte bulunur; IP hiçbir kayda ve hız sayacına yazılmaz (Serverpod oturum logu çağrının yapıldığını tutar, IP tutmaz) |
| Rehber günlük kullanım ve harcama toplamları (`assistant_daily_usage`, filigran) | 2 (B5) | Sunucu | Bütçe ve kota | **Kişisel veri, metin, `installId` ve IP yok**; 12 ay |
| "Yanlış anladı" bildirimi | 2 | Sunucu | Rehber kalitesi (kullanıcı deneyimi geri bildirimi) | Niyet JSON'u, istem ve şema sürümü, model kimliği; metin, profil ve kurulum bilgisi yok. Tekil kayıt tutulmaz; yalnız günlük toplam, 12 ay (ADR 0024 §7) |
| Sürüm politikası (`app_version_policy`: en düşük desteklenen ve son uygulama sürümü, bakım bayrağı) | 2 (B0) | Sunucu | Eski sürümü uyarmak, bakım bildirmek | **Kişisel veri yok**; süresiz |
| Serverpod oturum ve sorgu logları | 2 (B0) | Sunucu | Hata ayıklama | 30 gün (`sessionLogs`; öneri, ADR 0020 danışman onayı bekliyor). Log satırına, sorgu metnine ve hata iletisine kişisel veri yazılmaz; kalıcı sorgu logunu tek başına kapatan bir ayar yoktur, karar B1'de |
| Avatar tanıtım metni (en çok 200 karakter) | 2 (B6) | Cihazda yalnız ekran belleği; **18+ ve açık onayla** sunucu üzerinden yapay zekâ sağlayıcısına | Parça önerisi | Bizde saklanmaz ve loglanmaz. Sağlayıcıda §1.1'deki süreler |
| Avatar onayı ve kurulum kimliği (`yz_avatar.json`) | 2 (B6) | Yalnız cihaz | Profil başına onaylanan sürümler ve sağlayıcı | Geri çekilince kayıt silinir ve kimlik yenilenir |
| Avatar onay yetkisi ve iptal listesi | 2 (B6) | Yetki istemci belleğinde (loglanmaz); sunucuda yalnız iptal edilen `grantId`, bellekte | Sunucunun onayı doğrulaması | 15 dakika |

Toplanmayan: e-posta, telefon, konum, fotoğraf, ses kaydı, reklam kimliği, kişi listesi. Yapay zekâ sağlayıcısına ad, yaş, seviye, cevap geçmişi, kurulum kimliği, IP ve hesap kimliği gönderilmez; yaş bizim sunucumuza da gönderilmez (18+ kapısı istemcidedir).

### 1.1 Akıllı Rehber çevrimiçi anlama (B5; ADR 0022, 0023, 0024, 0025, 0026)

**Kimde:** yalnız profil yaşı 18 ve üstü olan profillerde, varsayılan kapalı, açık onayla. 18 altında ve yaşı bilinmeyen profilde kalıcı kapalıdır; ebeveyn izni ya da ebeveyn kapısı bunu açmaz (ADR 0023 §1).

**KVKK m.6 açısından dört veri sınıfı** (ADR 0022 §5) **[DANIŞMAN]**:

| Sınıf | Ne | Nereye gider |
|---|---|---|
| 1. Sentetik test metinleri | Kişisel veri içermeyen, uydurma değerlendirme ve sunum komutları (numaralar `0500 000 00 0N`, e-postalar `example.com`, adresler açıkça uydurma) | Ücretsiz katman dahil |
| 2. Gerçek kullanıcı komutları | 18+ kullanıcının yazdığı, temizlenmiş metin. Dinî konu seçimi tek başına inancı kanıtlamaz; ama metin kişiyle ilişkilendirilirse dinî inanca dair (özel nitelikli) çıkarım riski taşır | Yalnız ücretli katman, yalnız sağlayıcının yayın kilidi açıldıktan sonra (ADR 0026; Gemini için ADR 0022 §6) |
| 3. Geçici tanımlayıcılar | `installId` ve IP | Yalnız bizim sunucumuz, yalnız bellek, HMAC'li; sağlayıcıya gitmez |
| 4. Sağlayıcının güvenlik incelemeleri | Kötüye kullanım izleme kayıtları | Anthropic (Gemini kullanılırsa Google); bizim denetimimizde değil |

**Anthropic'in kayıtları (ADR 0026):** API girdi ve çıktısı model eğitiminde kullanılmaz ve 30 gün içinde silinir; kullanım politikası ihlali olarak işaretlenen içerik daha uzun saklanır. Sıfır veri saklama (ZDR) Anthropic satış ekibiyle ayrıca anlaşma ister, bugün yoktur. Bu bilgiler yönetici araştırmasından gelir; yayın kilidi açılmadan önce Anthropic'in güncel sayfalarından yeniden okunur. Gizlilik metni saklamayı açıkça söyler **[DANIŞMAN]**.

**Açık risk:** Anthropic küçüklerin kullandığı uygulamalara önlemlerle izin verir, ama kılavuzu özelliğin yalnız yetişkin profillere açılmasının yeterli olup olmadığını söylemiyor. Hukuk ve mağaza değerlendirmesi bitene kadar yayın kilidi kapalıdır (`kAnthropicProductionCleared = false`) **[DANIŞMAN]**.

**Google'ın kayıtları:** `store: false` (her istekte zorunlu, testle doğrulanır) ve proje düzeyi kaydın kapalı olması yalnız **geliştiriciye ait API kayıtlarını** kapatır. Google'ın **kötüye kullanım izleme kayıtlarını kaldırmaz**: Gemini API'de istem, bağlam ve çıktılar **55 gün** saklanabilir, yetkili çalışanlar inceleyebilir ve kayıt için konum taahhüdü yoktur (ADR 0022 §4.3). Gizlilik metni bunu açıkça söyler.

**Yurt dışına aktarım (KVKK m.9):** sağlayıcının sunucuları ve kötüye kullanım kayıtları yurt dışındadır; gerçek kullanıcı metni gönderilmeden önce m.9 aktarım mekanizması (standart sözleşme ve 5 iş günü içinde Kurul'a bildirim ya da başka bir yol) danışmanla belirlenir **[DANIŞMAN]**. B5'te gerçek kullanıcı trafiği yoktur (uç yalnız kontrollü geliştirme ortamında, ADR 0023 §5).

**Bilgilendirme ve onay metni** (onay diyaloğu; ARB `packages/ilim_online_features/lib/l10n/online_tr.arb`, sürüm `kAssistantDisclosureVersion` = **3**). Metin sağlayıcıya göre seçilir (`disclosureKindFor`). Kendi sunucumuzdaki açık model için (ADR 0025, görünen ad "İlim Yolu sunucusu (Qwen)"):

> **Çevrimiçi anlama açılsın mı?**
> Yazdığın metin, otomatik güvenlik kontrollerinden sonra İlim Yolu'nun kiraladığı bir sunucuda çalışan yapay zekâ modeline gönderilebilir; bir yapay zekâ şirketine gönderilmez. Kişisel veya hassas bilgilerini yazma.
> Yapay zekâ sağlayıcısı: İlim Yolu sunucusu (Qwen).
> Bu ayarı istediğin zaman Profil ekranından tek dokunuşla kapatabilirsin.
> [Onaylıyorum, aç] [Vazgeç]

Bir yapay zekâ şirketinin hizmeti için (görünen ad "Anthropic Claude", ADR 0026; "Google Gemini", ADR 0022):

> **Çevrimiçi anlama açılsın mı?**
> Yazdığın metin, otomatik güvenlik kontrollerinden sonra yapay zekâ sağlayıcısına gönderilebilir. Kişisel veya hassas bilgilerini yazma.
> Yapay zekâ sağlayıcısı: {sağlayıcı}.
> {sağlayıcı}, kötüye kullanımı önlemek için gönderilen metni bir süre saklayabilir; sağlayıcının yetkili çalışanları bu metni inceleyebilir.
> Bu ayarı istediğin zaman Profil ekranından tek dokunuşla kapatabilirsin.
> [Onaylıyorum, aç] [Vazgeç] (eşit ağırlıkta; varsayılan seçim yok, dışarı dokunmak Vazgeç sayılır)

- Mutlak güvence veren ifade ("adın gitmez" gibi) kullanılmaz (ADR 0023 §3).
- Sağlayıcı adı sunucudan gelir. Sağlayıcı ya da görünen adı değişirse bilgilendirme sürümü artar, eski onay geçersiz olur ve ayar kapanır (ADR 0023 §2; sunucu kayıtsız sağlayıcıyla başlamaz).
- Sürüm 2 (2026-12-20): kendi sunucumuzdaki model eklendi; sürüm 1 onayı eskir, ayar kapanır ve yeni metinle yeniden onay istenir. Barındırma şirketinin altyapı erişiminin metinde ayrıca anılması hukuk değerlendirmesine bağlıdır (ADR 0025 açık konu 6) **[DANIŞMAN]**.
- Sürüm 3 (2026-12-22): Anthropic Claude eklendi (ADR 0026); metin değişmedi, sağlayıcı listesi değişti. Sürüm 1 ve 2 onayları eskir, ayar kapanır ve yeniden onay istenir.
- Bölüm açıkken not: "Açık. Yazdığın komutlar, otomatik güvenlik kontrollerinden sonra yapay zekâ sağlayıcısına gönderilebilir. Kişisel veya hassas bilgilerini yazma." 

### 1.2 Yapay zekâ avatarı (B6; ADR 0027)

**Kimde:** yalnız 18 yaş ve üstü profillerde, varsayılan kapalı, Akıllı Rehber'inkinden **ayrı** açık onayla. Yaş beyana dayanır; sunucu tarafı yetişkin doğrulaması B1'e kadar yoktur ve gerçek kullanıcı trafiği kilitlidir.

**Sunucuya giden istek** yalnız: temizlenmiş metin, avatar türü, katalog ve onay sürümleri, onay yetkisi, kurulum kimliği. **Sağlayıcıya giden** yalnız: temizlenmiş metin, sistem istemi, katalog kimlikleri, şema.

**Cihazda kalan:** kişi türü, ten, saç, saç rengi, başlık, sakal, yüz; metinden çıkarılan görünüş, din pratiği, köken ve cinsiyet sözcükleri. Kişisel bilgi bulunursa metin gönderilmez. Uygunsuz ve konu dışı metin bizim sunucumuza ulaşabilir ama sağlayıcıya gitmez.

**Sunucuda:** metin, model yanıtı ve avatar saklanmaz. Kurulum kimliği ve IP hız sınırı için bellekte, HMAC'li; günlük çağrı ve token toplamları içeriksizdir. Onay yetkisi imzalıdır ama şifreli değildir; geliştirmede kurulum kimliğini okunur biçimde taşır. Loga yazılmaz.

**Bilgilendirme metni** (`online_tr.arb`, sürüm `kAvatarDisclosureVersion` = 1):

> **Yapay zekâ önerisi açılsın mı?**
> Hizmet: İlim Yolu.
> Yapay zekâ sağlayıcısı: {sağlayıcı}.
> Yazdığın metin, otomatik güvenlik kontrollerinden sonra yapay zekâ sağlayıcısına gönderilebilir. Kişisel veya hassas bilgilerini yazma.
> {sağlayıcı}, kötüye kullanımı önlemek için gönderilen metni bir süre saklayabilir; sağlayıcının yetkili çalışanları bu metni inceleyebilir.
> Metin yurt dışında işlenir.
> Kız/erkek, başörtüsü, takke, ten rengi gibi seçimler cihazında kalır.
> Otomatik kontroller her şeyi yakalayamayabilir.
> Veri işleme politikası sürümü: {sürüm}.
> Bu ayarı istediğin zaman Profil ekranından kapatabilirsin.
> [Onaylıyorum, aç] [Vazgeç]

**Açık konular:** yayımlanmış gizlilik metni adresi yoktur (yalnız sürüm numarası gösterilir); "yurt dışında işlenir" cümlesi ile KVKK m.6 ve m.9 değerlendirmesinin danışman teyidi yoktur **[DANIŞMAN]**; koruma kaçırabilir.

**Not (B1 ve B2 çocuk gizliliği denetimi):** Tur kaydında ve giden kutusu yükünde yaş ve seviye yoktur; yalnızca garanti payı `c` (`guarantee_percent`) vardır. Ancak `guarantee_percent = 80` kullanıcının 10 yaş ve altında olduğunu ele verir (11 yaş ve üstünde 60). B1 ve B2 denetimi bu alanın gönderimini ve sunucuda saklanmasını bu bilgiyle değerlendirir. Uygulama bu değeri loglara yazmaz (`ScoringPolicy` ve `FinishedRound` metin çıktısında yoktur).

**Sunucu tarafı (B0, ADR 0020 ve ADR 0021):** Sunucuya giden tur yükünde `reading_ms` **gönderilmez** (yaşı ve ekran okuyucu kullanımını dolaylı ele verir; engellilik özel nitelikli veri sayılabilir). Yükte yerel profil kimliği, ad, yaş, seviye, puan, ceza ve ortalama süre de yoktur; sunucu puanı cevaplardan ve içerik paketinden kendisi hesaplar. Sunucuda tam doğum tarihi tutulmaz (yalnız yaş bandı), donanım cihaz kimliği alınmaz (yalnız kuruluma özel rastgele kimlik). Saklama süreleri (ham cevap 90 gün ↔ haftalık tablo 8 hafta çelişkisi dahil), hesap silme, yedekler, rıza ve yurt dışı aktarım maddeleri ADR 0020'de **"danışman onayı bekliyor"** olarak durur; üretime dağıtım o onaya kadar kapalıdır.

**A6 ses tercihleri:** `read_aloud` boşsa (NULL) yaş varsayılanı geçerlidir (1–6 yaş açık); yaş bu sütundan çıkarılamaz. Soru metni sesli okumada yalnız cihaz üstünde okunur; metin cihazdan çıkmaz.

**A5 yeni alanları (yalnız cihazda, `user.db`; giden kutusu yükü değişmez):** cevapta `topic_id`, `difficulty`, `answered_at`; turda `local_day` (cihazın yerel günü), `counts_toward_score`, `speed_eligible`; rozette `run_id`, `detail`. "Bu cihaz" sıralamasında profil adları yalnız cihazda görünür.

### Silme

- Profil silinince profilin satırları ve ona bağlı ayar, tur, cevap, rozet ve giden kutusu satırları zincirleme silinir. Silme `PRAGMA secure_delete = ON` ile yapılır, ardından `PRAGMA wal_checkpoint(TRUNCATE)` çalışır; test ana veritabanı dosyasında ve `-wal` dosyasında ad baytlarının kalmadığını denetler.
- Gizlilik metinleri ve arayüz "veriler bu cihazdaki veritabanından kaldırılır" der; **"kalıcı olarak" veya "kesin olarak silinir" denmez.** Nedeni: flash bellek yıpranma dengelemesi eski blokları bir süre tutabilir; işletim sistemi yedekleri ve dosya sistemi kopyaları uygulamanın denetiminde değildir.
- Yedekler: Android'de `allowBackup=false`, `fullBackupContent=false` ve `data-extraction-rules` (bulut ve cihazdan cihaza dışlama). iOS'ta `content/`, `user/`, `user_old/` ve yarım kalan silmeden artan `user.deleting/` ile `user_old.deleting/` her açılışta yedekten hariç işaretlenir (`AppDelegate.swift`); macOS derlemesi ve cihaz doğrulaması B7'dedir. `recovery_gate.json` iOS'ta hariç tutulmaz (kişisel veri içermez). Uygulamada veri dışa aktarma özelliği yoktur.
- Açılamayan veritabanı silinmez, `user_old/` altında en çok bir kopya olarak durur. Profil silmek bu kopyadaki kayıtları silmez; kopya "Eski kayıt kopyasını kaldır" satırından ebeveyn kapısı ve onayla kaldırılır. Silinemeyip kalan `*.deleting` klasörü sonraki açılışta yeniden denenir ve aynı satırdan kaldırılabilir.
- `user.db` bugün geri alma günlüğüyle açılır (`journal_mode = delete`); WAL/SHM oluşmaz. Koruma, silme ve yedek kuralları yine de bu dosyaları kapsar.

## 2. Google Play

- Hedef kitlede 13 yaş altı olduğu için **Aileler politikası** geçerlidir: gizlilik politikası zorunlu; reklam yok (olsaydı yalnızca sertifikalı SDK ve kişiselleştirilmemiş); 26 Ağustos 2026'dan itibaren çocuklara yönelik anonim sohbet uygulamaları yasak (bizde sohbet yok).
- **Veri güvenliği formu** Dal 1 ve Dal 2 için ayrı ayrı güncellenir.
- Yapay zekâ içerik politikası (Dal 2): Rehber kartındaki "Yanlış anladı" yalnız bir **kullanıcı deneyimi geri bildirimidir**; bir politika uyumu iddiası taşımaz (ADR 0023 §8). Rehber model metnini ekranda hiç göstermez (yalnız niyet JSON'u, kart metinleri uygulamanındır). Politikanın Rehber'e nasıl uygulandığı B7'de mağaza kategorisiyle birlikte değerlendirilir **[DANIŞMAN]**.
- Takma adlı küresel sıralamanın "sosyal özellik" sayılıp sayılmadığı yayından önce kontrol edilir.

## 3. App Store

- **Kids kategorisi** (Yönerge 1.3): dış bağlantı ve satın alma ebeveyn kapısı arkasında; üçüncü taraf analitik ve reklam yok; kişisel veri üçüncü taraflara gönderilmez.
- Yönerge 5.1.4 (çocuklar) ve 5.1.2(i): kişisel verinin üçüncü taraf yapay zekâya paylaşılması için açık izin; Kids kategorisinde hiç paylaşılmaz.
- **Akıllı Rehber notu (ADR 0023):** çevrimiçi anlama yalnız 18 yaş ve üstü profilde, varsayılan kapalı ve **açık onayla** açılır (5.1.2(i)); çocuk ve genç profillerinde kullanıcı metni hiçbir koşulda üçüncü taraf yapay zekâya gitmez. Sağlayıcının koşulları uygulamaya baktığı için profil kapısı gerekli ama yeterli değildir (ADR 0023 §6, ADR 0022 §6 yayın engeli); Kids kategorisi kararı B7'de verilir **[DANIŞMAN]**.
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
- Akıllı Rehber'in cihazdaki (kural tabanlı) kısmı ebeveyn kapısı arkasında değildir. Çevrimiçi anlama ise 18 altında kalıcı kapalıdır ve ebeveyn kapısıyla da açılmaz (ADR 0023; 2026-12-13 "ebeveyn izni yok, her yaşta" kararının yerini aldı). Yetişkin profilde açmak açık onay ister; kapatmak tek dokunuştur.

## 6. Yayın kontrol listesi

- [ ] Gizlilik politikası (Türkçe) yayında ve uygulama içinden erişilebilir
- [ ] Veri güvenliği formu / App Privacy formu güncel
- [ ] Hedef yaş grubu ve içerik derecelendirmesi
- [ ] Ebeveyn kapısı tüm hassas işlemlerde
- [ ] Reklam/analitik SDK yok (`sinir_kontrol.sh` + bağımlılık listesi)
- [ ] Künye ve lisanslar ekranı (yazı tipleri, avatarlar, sesler, içerik kaynakları)
- [ ] Dal 2: "Çevrimiçi anlama" yalnız 18+ ve açık onayla; bilgilendirme metni §1.1 ile aynı; "Yanlış anladı" bildirimi; sağlayıcıya giden istekte kişisel veri olmadığının testi; onay ekranları; hesap silme
- [ ] Gizlilik metni Google'ın 55 günlük kötüye kullanım kaydını ve olası insan incelemesini söylüyor; KVKK m.6 ve m.9 değerlendirmesi yapıldı **[DANIŞMAN]**
- [ ] Mağaza kategorisi kararı 18+ kapısı ve ADR 0022 §6 yayın engeliyle uyumlu (bkz. §3)

### Sesli komut (Akıllı Rehber)

Karar kaydı: `docs/adr/0016-sesli-komut.md`.

- **Dal 1:** sesli komut yayında yoktur. Android manifestinde `INTERNET` ve `RECORD_AUDIO` yoktur (`tool/sinir_kontrol.sh` izin beyaz listesiyle denetler); iOS'ta mikrofon ve konuşma tanıma izin metinleri eklenmez. Veri beyanında ses ve konuşma tanıma yoktur.
- **Dal 2:** gömülü çevrimdışı motor (Sherpa-ONNX veya Vosk) eklenince izinler (iOS `NSMicrophoneUsageDescription`, Android `RECORD_AUDIO`; Türkçe, amaç açık) yalnızca mikrofon düğmesine ilk basışta istenir. Her yaşta yalnızca cihaz üstü tanıma; yoksa mikrofon gizli.
- Gizlilik metninde iki ayrı madde yazılır:
  1. "Uygulama sesi kaydetmez, saklamaz, göndermez."
  2. İşletim sisteminin konuşma tanıyıcısı uygulamanın denetiminde değildir ve sesi cihaz dışına gönderebilir; bu yüzden uygulama onu kullanmaz (Dal 1'de hiç tanıma yok, Dal 2'de gömülü motor).
- [ ] Dal 2: mağaza veri beyanında ses ve konuşma tanıma doğru beyan edildi; çocuk kategorisi şartları B7'de yeniden kontrol edildi.
