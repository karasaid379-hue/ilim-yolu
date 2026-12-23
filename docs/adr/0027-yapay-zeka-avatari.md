# 0027 · Yapay zekâ avatarı: cihazda parça, sunucuda yalnız kimlik önerisi

- **Durum:** Kabul (geliştirme; kullanıcı kararları 2026-12-21 ve 2026-12-22). **Gerçek kullanıcı trafiği kilitli** (aşağıda "Gerçek trafik şartları").
- **Tarih:** 2026-12-22
- **Aşama:** B6
- **İlgili:** [0008](0008-erken-yz-hatti.md) (erken YZ hattı, Dal 1 istisnası), [0009](0009-feature-module-sarmalayici.md) (`AvatarTabModule`), [0014](0014-svg-kod-uretici.md) (parça hattı ve SVG güvenliği), [0020](0020-barindirma-kvkk-ve-veri-yasam-dongusu.md) (KVKK), [0023](0023-cevrimici-anlama-kapisi.md) (18+ kapısı, çocuk işareti), [0026](0026-rehber-saglayici-claude-haiku.md) (sağlayıcı). Denetim listesi: [`docs/denetim/b6-yz-avatar.md`](../denetim/b6-yz-avatar.md).

> **Bu kaydı kim yazdı, kararı kim verdi.** Bu belgeyi bir yapay zekâ aracı yazdı. Belgeyi yazan araç, seçili sağlayıcının ürünüdür; okuyan bunu hesaba katmalıdır. Kararlar **kullanıcıya aittir**. Bu kayıt hukuki görüş değildir; hukuki maddeler **[DANIŞMAN]** işaretlidir.

Bu kayıt koddaki davranışı anlatır. Onaylı B6 planından ayrılan noktalar sondaki "Plandan farklar" bölümündedir.

## Bağlam

İlk B6 taslağı "13 yaş ve üstü" ve "B1 veya B0" diyordu; ikisi de geçersizdir. 13 yaş hiçbir yerde kural değildir. Bağlayan kararlar: çevrimiçi yapay zekâ yalnız 18 yaş ve üstü profillerde (ADR 0023), sağlayıcı Claude Haiku 5.5 (ADR 0026), B1 gelmeden gerçek kullanıcı trafiği yoktur.

Avatar, görüntü üretimiyle ya da fotoğrafla değil, projeye ait vektör parçalardan cihazda çizilir. Soru, hassas tercihlerin (kişi türü, görünüş) ve serbest metnin nereye gittiğidir.

## Seçenekler

| Seçenek | Artı | Eksi |
|---|---|---|
| Görüntü üretimi ya da fotoğraftan avatar | Zengin sonuç | Yüz verisi ve çocuk gizliliği; tasvir denetlenemez |
| Modelin tam avatarı (ten, saç, başlık, cinsiyet dahil) seçmesi | Basit birleştirme | Model kimlik tahmini yapar; hassas tercih cihazdan çıkar |
| **Modelin yalnız kıyafet, aksesuar, zemin, palet ya da amblem kimliklerini seçmesi; gerisi cihazda** | Şema kimlik tahminine yer bırakmaz; serbest metin dönmez; yapay zekâ olmadan da çalışır | İki aşamalı birleştirme; metin yine de üçüncü tarafa gider |

## Karar

### 1. Kullanıcı kararları

| # | Karar |
|---|---|
| K1 | Tam bir Dal 1 ek yaması yapılır (parçalar, elle oluşturma, yerel öneri); ayrı commit, ayrı kapı. ADR 0008'e B6 istisnası eklendi. A7 ile aynı anda yürütülmez |
| K2 | Girdi: kimliksiz, en çok 200 karakterlik kendini tanıtma metni (meslek, uğraş, sevilen etkinlik) |
| K3 | Çizimler özgün geometrik vektörlerdir; lisans proje sahibinindir |
| K4 | Hassas tercihler (başörtüsü, takke, ten, sakal, saç, yüz) cihazda kalır ve modele sorulmaz |
| K5 | Yerel öneri yapılandırılmış seçicilerle (`AvatarPreferences`) ve kurallarla çalışır; her yaşta ve çevrimdışı |
| K6 | Avatar onayı B5 onayından ayrıdır ve sunucuda doğrulanır |
| K7 | Kişi türünü kullanıcı seçer (`figure.kiz`, `figure.erkek_cocuk`, `figure.kadin`, `figure.erkek`). Varsayılan ve tahmin yoktur; cihazda kalır. "Cinsiyetten bağımsız" ilkesi sunucuya giden alanlarda sürer |
| K8 | Saç rengi cihazda kalan yeni alandır (`haircolor.*`). Katalog v1 yeni çizim diliyle kuruldu (133 parça, 247 çizim); 16 hazır figür yenilendi |
| K9 | Kulaklık kasket ve hasır şapkayla, atkı başörtüleriyle birlikte takılmaz. Başörtüsünde boyun görünmez (test) |

### 2. Yapı

| Katman | Yer | İş |
|---|---|---|
| Model, codec, doğrulayıcı, farklılık, birleştirme, yerel öneri, metin kuralları | `ilim_core/lib/src/avatar/` | Saf Dart; istemci ve sunucu aynı kodu çağırır |
| Çizim | `ilim_ui` (`ComposedAvatarPlan`, üretilen parçalar) | Çalışma zamanında SVG paketi yok |
| Elle oluşturma, kayıt | `ilim_features` (Dal 1) | Ağsız, her yaşta |
| Uçlar | `avatar.policy`, `avatar.grantConsent`, `avatar.revokeConsent`, `avatar.suggest` | `logSessions = false`; sorgu dizgili istek reddedilir |
| İstemci | `ilim_online_data` (`AvatarSuggestService`, `AvatarConsentManager`, `AvatarInputGuard`) | Tek 10 sn bütçe; kalan süre 1,5 sn'nin altındaysa çağrı yapılmaz |
| Arayüz | `ilim_online_features` (`OnlineAvatarModule`) | "Yapay zekâ" sekmesi ve Profil ekranı bölümü; yalnız 18+ |

Sözleşme paketi `ilim_online_contracts` 0.3.0'dır. İstek yalnız yedi alan taşır: `text`, `kind`, `catalogVersion`, `disclosureVersion`, `processingPolicyVersion`, `consentGrant`, `installId`. Yanıt yalnız durum kodu ve en çok üç kanonik `AvatarDraft` taşır. `AvatarDraft` cihazda kalan alanları **tanımlamaz**; çözücü böyle bir anahtar görürse taslağı reddeder.

### 3. Yaş, yetki ve onay

- **Yaş uygunluğu** yalnız sunucu yetkilendirmesinden (`CallerAuthorizer`) gelir. B1 gelene kadar geliştirme ve testte geliştirici belirteci (`DevTokenAuthorizer`), uzak kipte herkesi reddeden `ClosedAuthorizer` vardır. Geliştirici belirteci kimlik doğrulaması ya da yaş doğrulaması **değildir**.
- İstemci ayrıca profil yaşına bakar: 18 altında ve yaşı bilinmeyen profilde sekme ve bölüm yoktur, politika sorgusu dahil hiçbir ağ çağrısı yapılmaz. Yaş beyana dayanır.
- **`ConsentGrant`:** açık kabul işlemi (`AvatarConsentAcceptance`), yetkili çağıran ve açık politika birlikteyse sunucu 15 dakikalık yetki üretir. HMAC-SHA256; ayrı anahtar (en az 32 bayt), `keyId`, etkin ve isteğe bağlı önceki anahtar; cihaz (B1'de oturum) bağı `bindingId`. Alanlar: `grantId`, `subjectId`, `disclosureVersion`, `processingPolicyVersion`, `providerId`, `issuedAt`, `expiresAt`, `audience` (`avatar.suggest`), `keyId`, `bindingId`.
- Yetki imzalıdır, **şifreli değildir**: alanlar yetkiyi elinde tutan tarafça okunabilir.
- **İmzalı yetki neyi kanıtlar:** sunucunun belirli bir bilgilendirme ve politika sürümüne ait onay beyanını kabul ettiğini. Kullanıcının bilgilendirmeyi okuduğunu kriptografik olarak **kanıtlamaz**.
- **Geri çekme sırası (istemci):** yeni istekler kesilir, bellekteki metin ve öneriler temizlenir, yerel kayıt silinir, `revokeConsent` çağrılır (yalnız bellekte geçerli yetki varsa), kurulum kimliği yenilenir. Sunucu çağrısı başarısız olursa yerel iptal geçerlidir; yetki en geç 15 dakikada düşer.
- `revokeConsent` güncel çağıran yetkisi aramaz; yetkinin imzasına ve cihaz bağına bakar. İptal listesi metin içermez ve **bellektedir**; yalnız tek sunucu örneği için yeterlidir.

### 4. Metin korumaları

Üç katman: cihazda `AvatarInputGuard`, sunucuda bağımsız olarak `AvatarTextGuard` (`AvatarPiiRules` + `ServerPiiGuard`), sağlayıcıdan hemen önce `PreSendCheck` (istem kurulduktan sonraki kullanıcı bloğu yeniden denetlenir). Riskli metin ayıklanıp gönderilmez, reddedilir. Görünüş, din pratiği, köken ve cinsiyet beyanı sözcükleri cihazda metinden çıkarılır; görünüşle ilgili olanlar cihazda uygulanır. Cinsiyet beyanı kişi türüne çevrilmez.

Denetim kalıp ve sözlük tabanlıdır; bir model kullanılmaz. **Kaçırma olabilir; hiçbir belgede tam koruma iddia edilmez.** İlçe adları listesi eksiktir (81 il tam).

### 5. Sunucu hattı

Sıra: çağıran yetkisi, onay yetkisi, özellik açık mı, istek biçimi, bilgilendirme ve sağlayıcı eşleşmesi, normalleştirme, uzunluk, çocuk işareti, kişisel bilgi, hassas terim, anlamsız metin, uygunsuz içerik, konu dışı (fetva, tur isteği, istem enjeksiyonu), hız sınırı ve günlük çağrı sayacı, katalog sürümü, devre kesici ve eşzamanlılık, token tavanı ve harcama rezervasyonu, `PreSendCheck`, sağlayıcı (yeniden deneme yok, son süre 8,5 sn), çıktı kapısı.

- Sağlayıcı çağrılmadan çıkılırsa harcama rezervasyonu, token rezervasyonu ve günlük çağrı sayacı geri verilir. Kurulum ve IP hız sınırı iade edilmez.
- Çıktı kapısı: zarf geçersizse `invalidOutput`; `relevant:false` ise `rejectedOffTopic`; geçerli zarfta her öneri ayrı doğrulanır, geçersiz ve yeterince farklı olmayan öğe atılır.
- Önbellek yoktur. Kullanıcı metni, model yanıtı ve avatar sunucuda saklanmaz. Hata ve güvenlik olayları yalnız sınıf koduyla sayılır (`avatar_error`, `avatar_security`).

### 6. Sağlayıcı ve sınırlar

Sağlayıcı örneği ve harcama defteri Akıllı Rehber'le paylaşılır; hız sınırı, IP çözücü, eşzamanlılık kapısı ve devre kesici ayrıdır. Claude yapılandırması ADR 0026 eki'ndedir; istem `avatar_suggest_v1`. Sınırlar ve ortam değişkenleri: `docs/14-sunucu-isletim.md` §9b.

### 7. Cihazda saklama

Şema göçü yoktur. `profiles.avatar_id` yerleşik avatarın kısa adını ya da en çok 512 karakterlik kanonik JSON'u tutar. Okuma ve gösterim hiçbir zaman yazmaz; güncelleme beklenen eski değerle yapılır. Avatar yalnız kullanıcı Kaydet deyince değişir. Onay kaydı ve kurulum kimliği ayrı bir dosyadadır (`yz_avatar.json`); sunucu için kanıt değildir.

## Gerçek trafik şartları

Gerçek model trafiği için **iki kilit** de açılmalıdır: `kAvatarRealTrafficCleared` (`avatar_config.dart`) ve `kAnthropicProductionCleared` (`assistant_config.dart`). İkisi de `false`'tur. Uzak kipte `AVATAR_ENABLED=true` verilirse sunucu başlamaz. Kilit ancak aşağıdakilerin **hepsi** sağlanınca, ayrı bir değişiklikle açılır:

1. B1 yetişkin yetkisi ve hesap düzeyinde kalıcı onay kaydı; her `suggest` isteğinde onayın hâlâ geçerli olduğu doğrulanır ya da paylaşılan bir iptal deposu kullanılır; yetki oturum kimliğine bağlanır.
2. İmza anahtarının yönetimi: değişim prosedürü yazılı (docs/14 §9b) ve bir kez denenmiş.
3. Anthropic'in saklama, bölge ve veri işleme koşulları güncel resmî sayfalardan teyit edilmiş (ADR 0026 açık konu 2 ve 5).
4. Çevrimiçi release yapısı için flavor ya da source set ADR'si.
5. `kAnthropicProductionCleared` açılmış, ADR 0026 açık konuları kapanmış ve avatar ölçümleri yapılmış.
6. Dağıtık ve atomik sayaçlar.
7. Sağlayıcı dondurma kaydı (docs/14 §9b).
8. Kendi log katmanlarımızın denetimi.
9. ADR 0020 danışman onayı (KVKK m.6 ve m.9) **[DANIŞMAN]**.
10. Bilgilendirme metni için hukuk ve mağaza değerlendirmesi **[DANIŞMAN]**.
11. Lisans kayıtlarının tamamlanması.
12. Hız sınırı `installId` yerine doğrulanmış hesap kimliğine bağlanır: bugün sayaç istemcinin ürettiği kimliktedir ve onayı kapatıp açmak kurulum sınırını sıfırlar (geriye IP sınırı ve günlük toplam kalır).
13. `avatar.policy`, `grantConsent` ve `revokeConsent` uçlarına IP sınırı, `grantConsent` ucuna ayrıca hesap sınırı; `revokeConsent` yetki aramadığından bozuk yetkiyle günlük şişirilebilir ve bellekteki iptal listesi büyütülebilir.
14. İlçe adları listesinin doğrulanmış kaynaktan tamamlanması (81 il tamdır) ve gizlilik metninin yayımlanmış adresinin bilgilendirmeye eklenmesi.

## Açık konular

- Yayımlanmış bir gizlilik metni adresi yoktur; bilgilendirme yalnız politika sürüm numarasını gösterir.
- Metin "yurt dışında işlenir" deniyor; bu cümlenin ve KVKK m.6 ile m.9 değerlendirmesinin danışman teyidi yoktur **[DANIŞMAN]**.
- Sözlük tabanlı denetim kaçırabilir; ilçe adları listesi eksiktir.
- Sunucuda iptal yalnız bellektedir; yeniden başlatma listeyi siler (yetki yine 15 dakikada düşer).
- Yaş beyana dayanır; B1 yoktur.
- Gerçek modelle ölçüm yapılmadı; cihazda ve çalışan sunucuya karşı elle deneme yapılmadı.
- `avatar.policy`, `grantConsent` ve `revokeConsent` uçlarında hız sınırı yoktur (hız sınırı yalnız `suggest`'tedir).
- Silinen profilin `yz_avatar.json` kaydı dosyada kalır (metin ve ad içermez; profil anahtarı yeniden kullanılmaz).

## Plandan farklar

| Konu | Plan | Kod |
|---|---|---|
| Anlamsız metin | En az 2 anlamlı sözcük | 2 anlamlı sözcük **ya da** tek bir meslek/uğraş sözcüğü ("Öğretmenim.") |
| Yükseköğretim istisnası | Metnin herhangi bir yerinde | Yalnız sınıf ifadesinin yakınında; "ben 12 yaşında", "12 yaşında bir kızım" biçimleri de işarettir |
| Günlük çağrı sayacı | Rezervasyonla birlikte (adım 17) | Hız sınırıyla birlikte (adım 14) ayrılır; çağrı yapılmazsa geri verilir |
| İstek alanları (§5.3) | Metin, tür, katalog sürümü, yetki | Yedi alan (yukarıda) |
| Eksik önerilerin tamamlanması | Sunucu hattında anlatılıyor | İstemci tamamlar; sunucu yalnız geçerli yapay zekâ taslaklarını döndürür |
| Uyumsuz aksesuar | Belirtilmemiş | Cihazdaki parçayla uyuşmayan aksesuar düşürülür, taslak korunur |
| Yapay zekâ sekmesinde hassas seçiciler | Ten, saç, başlık, sakal, yüz | Yalnız kişi türü; ötekiler "Elle oluştur" sekmesinde |
| Gizlilik metni bağlantısı | Bağlantı gösterilir | Yalnız politika sürüm numarası |
| Katman tablosu | `outfit.back` yok | `outfit.back` (25) var |

## Sonuçlar

- Yapay zekâ kapalıyken, 18 altında ve çevrimdışı avatar özelliği elle oluşturma ve yerel öneriyle eksiksiz çalışır.
- Cihazda kalan alanlar herkese açık sıralamada (B3) gösterilecekse ayrıca paylaşım izni gerekir; varsayılan paylaşmamaktır.
- Katalog v1 dondurulmuştur (`catalog_v1_ids.txt`); sonraki değişiklik v2'dir. Kaldırılan parçanın çizimi silinmez.
- Geri dönüş: `OnlineAvatarModule` kurulmazsa Dal 1 davranışı aynen kalır; sunucuda `AVATAR_ENABLED=false`.
