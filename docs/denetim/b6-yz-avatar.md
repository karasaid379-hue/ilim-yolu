# B6 denetim listesi: yapay zekâ avatarı

Bu liste, yapay zekâ avatarının **gerçek kullanıcı trafiğine** açılmadan önce kapanması gereken maddeleri toplar. Karar kaydı: [ADR 0027](../adr/0027-yapay-zeka-avatari.md). B5 listesi ([b5-cevrimici-anlama-kapisi.md](b5-cevrimici-anlama-kapisi.md)) ortak maddelerde (vekil logu, sağlayıcı anahtarı, mağaza) ayrıca geçerlidir.

> Hazırlanma tarihi: 2026-12-22. Hazırlayan araçla ilgili not: ADR 0027. Hukuki maddeler danışman onayı olmadan kapanmış sayılmaz. Bir madde işaretlenirken tarih, kim ve kanıt yazılır.

- **Durum:** Açık. İki kilit kapalı: `kAvatarRealTrafficCleared = false`, `kAnthropicProductionCleared = false`.
- **Tarih:** 2026-12-22

## 0. Kodda bulunanlar

Aşağıdakiler kodda ve test dosyalarında vardır. Bu belge testlerin yeşil olduğunu **iddia etmez**.

- Uzak kipte `ClosedAuthorizer`; `AVATAR_ENABLED=true` ile sunucu başlamaz (`avatar_config_test`, `avatar_components_test`).
- İmzalı onay yetkisi, anahtar değişimi, cihaz bağı, iptal (`consent_grant_test`, `consent_service_test`, `consent_admission_test`).
- Kişisel bilgi sınıfları için ayrı test dosyaları (`test/unit/avatar/guard/`) ve sentetik set `content/yz-degerlendirme/guvenlik/avatar-ornekleri.json` (169 satır, 19 kategori, her birinde en az 8).
- İstek izin listesi ve sızıntı testi (`avatar_contract_test`, `avatar_leak_test`).
- `sunucu_kontrol.sh` (e): politika, onay, öneri, geri çekme, ret; metin, yetki ve kurulum kimliği sunucu çıktısında aranır.

## 1. Kimlik, yaş ve onay

- [ ] B1: sunucu tarafında yetişkin yetkisi (`AdultEntitlementAuthorizer`); doğum tarihi ya da yaş değil, en az yetki.
- [ ] B1: hesap düzeyinde kalıcı onay kaydı; her `suggest` isteğinde onayın geçerliliği doğrulanıyor **ya da** bütün örneklerin paylaştığı iptal deposu var (bugün iptal yalnız bellekte).
- [ ] Yetki oturum kimliğine bağlanıyor.
- [ ] İmza anahtarı ayrı, en az 32 bayt, gizli yönetimde; değişim prosedürü (docs/14 §9b) bir kez denendi.
- [ ] Geliştirici belirteci staging ve production'da tanımlı değil.

## 2. Sağlayıcı ve ölçüm

- [ ] ADR 0026 açık konuları kapandı; `kAnthropicProductionCleared` ayrı bir değişiklikle açıldı.
- [ ] Anthropic'in saklama, bölge ve veri işleme koşulları güncel resmî sayfalardan okundu.
- [ ] Gerçek modelle avatar ölçümü yapıldı: geçerli öneri oranı, farklılık, süre, token ve maliyet (**bugün yapılmadı**).
- [ ] `max_tokens` (1024) ve süre sınırları (bağlantı 1,5 sn, okuma 7 sn, toplam 8,5 sn) ölçümle doğrulandı.
- [ ] Sağlayıcı dondurma kaydı yazıldı (docs/14 §9b).

## 3. Hukuk ve mağaza [DANIŞMAN]

- [ ] KVKK m.6: serbest metinde din, sağlık, köken çıkarımı riski; hukuki dayanak ve rıza metni.
- [ ] KVKK m.9: yurt dışına aktarım yolu, veri işleme sözleşmesi; "Metin yurt dışında işlenir" cümlesinin teyidi.
- [ ] Gizlilik metni **yayımlandı** ve bilgilendirmeden erişilebiliyor (bugün adres yok; yalnız sürüm numarası gösteriliyor).
- [ ] Bilgilendirme metni hukuk ve mağaza açısından değerlendirildi (Apple 5.1.2(i), B7).
- [ ] Apple App Privacy ve Google Play Veri güvenliği formları avatar metnini kapsıyor.

## 4. Metin korumaları

- [ ] İlçe adları listesi tamamlandı (bugün 81 il tam, ilçe listesi eksik).
- [ ] Sözlük tabanlı ad denetiminin kaçırma ve yanlış engelleme oranı bağımsız bir sette ölçüldü.
- [ ] Kalan risk (kaçırma olabilir) gizlilik metninde yazılı.

## 5. İşletim

- [ ] Dağıtık ve atomik günlük sayaçlar (`CounterStore`); bugün bellekte.
- [ ] `policy`, `grantConsent`, `revokeConsent` için hız sınırı gereği değerlendirildi (bugün yok).
- [ ] Log katmanları denetlendi (docs/14 §9b tablosu); ters vekil ve hata izleme gövde kaydetmiyor.
- [ ] Çevrimiçi release yapısı için flavor ya da source set ADR'si; çevrimdışı release'te INTERNET izni yok.

## 6. Lisans ve görsel

- [ ] Her çizimin lisans kaydı tam (`design/assets/avatar-parts/lisanslar.json`); künye ekranı güncel.
- [ ] Peygamber ve sahabe tasviri, süs olarak ayet yok; başörtüsünde boyun görünmüyor.

## 7. Elle deneme (yapılmadı)

- [ ] `flutter run -t lib/main_offline.dart`, cihazda: Profil, Düzenle, Elle oluştur ve yerel tercihler, Kaydet; uçak modunda da. Yalnız ad değişince avatar korunuyor.
- [ ] `main_online.dart`, debug yapısı, geliştirici belirteci, sahte sağlayıcıyla çalışan sunucu: 18+ profil, bilgilendirme ve onay, "Öğretmenim, kitap okumayı ve bahçeyle uğraşmayı severim.", üç öneri ve kaynak etiketleri, Kaydet; onayı geri çek, yeni istek reddediliyor.
- [ ] 18 altı profilde sekme ve bölüm görünmüyor.
