# Google Play Veri güvenliği (Data Safety) taslağı · çevrimdışı sürüm

> **Ekip/danışman tarafından kontrol edilecek.** Hukuki görüş değildir. Form B7'de gönderilir; soru metinleri Play Console'da yeniden okunur.

## Dayanak

- Play'e göre yalnız cihazda işlenen ve cihaz dışına gönderilmeyen kullanıcı verisinin formda bildirilmesi gerekmez; form ve gizlilik politikası bağlantısı yine zorunludur. https://support.google.com/googleplay/android-developer/answer/10787469?hl=en · okuma 2026-12-22 · resmî
- Envanter: [`veri-envanteri.yaml`](veri-envanteri.yaml) (her satırda `disari_aktarim: Yok`).
- Bağımlılık raporu: [`docs/arastirma/a7-bagimlilik.md`](../arastirma/a7-bagimlilik.md). Rapora göre teyit edildi (2026-12-22); kilit dosyası değişirse yeniden bakılır. Aşağıdaki "Hayır" yanıtları bu rapora dayanır. Açık nokta: sesli okumada soru metni cihazın metin okuma motoruna verilir; motor üçüncü taraf olabilir ve davranışı doğrulanamadı **[DANIŞMAN]**.

## Yanıtlar

| Soru | Taslak yanıt | Dayanak |
|---|---|---|
| Uygulama gerekli kullanıcı verisi türlerinden birini topluyor ya da paylaşıyor mu? | **Hayır** | Envanter: hiçbir veri cihaz dışına gönderilmiyor. Android yayın manifestinde `INTERNET` yok (`tool/manifest_kontrol.sh`, `tool/sinir_kontrol.sh`). Bağımlılık raporunda veri toplayan ya da gönderen bileşen görülmedi |
| Toplanan veri aktarım sırasında şifreleniyor mu? | Toplama "Hayır" olduğu için uygulanmaz | Aktarım yok |
| Kullanıcı veri silme isteyebiliyor mu (silme isteği mekanizması)? | Toplama "Hayır" olunca sorulup sorulmadığı **doğrulanamadı**; sorulursa: geliştiricide veri yok, kullanıcı cihazda kendisi siler | Envanter; gizlilik politikası "Verileri silme" |
| Hesap oluşturma var mı? | Hayır. Profil yalnız cihazdadır; sunucu hesabı ya da kimlik doğrulama yoktur | `profiles` tablosu; ağ yok. Profilin Play'in "uygulama hesabı" tanımına girmediği değerlendirmesi **[DANIŞMAN]**: https://support.google.com/googleplay/android-developer/answer/13327111?hl=en (okuma 2026-12-22, resmî) |
| Gizlilik politikası adresi | **bekleniyor** | Zorunlu |

## Veri türü bazında denetim

Her biri "toplanmıyor, paylaşılmıyor" yanıtının gerekçesidir.

| Play veri türü | Uygulamada | Cihazda | Cihaz dışına |
|---|---|---|---|
| Ad | Profil adı (takma ad olabilir) | `profiles.name` | Hayır |
| Yaş (diğer kişisel bilgi) | Var | `profiles.age`, `profiles.level` | Hayır |
| Uygulama etkinliği | Tur, cevap, rozet | `rounds`, `round_answers`, `badges`, `outbox` | Hayır (giden kutusu gönderilmez) |
| Kullanıcının oluşturduğu başka içerik | Avatar seçimi, ayarlar | `profiles.avatar_id`, `profile_settings` | Hayır |
| Dinî inanç | Ayrı alan yok; konu seçimi ve cevaplar dinî konulara aittir | `profile_settings.topic_ids_json`, `round_answers.topic_id` | Hayır |
| Cihaz ya da başka kimlikler | Okunmuyor (bağımlılık raporu) | – | Hayır |
| Konum, fotoğraf, ses, rehber, mesaj, finans, sağlık, web geçmişi, dosya | Yok | – | – |
| Çökme günlüğü, tanılama | Uygulama ya da SDK toplamıyor | – | Hayır (bağımlılık raporu). Play Console'un kendi "Android vitals" ölçümleri uygulamanın topladığı veri değildir **[DANIŞMAN]** |

## Yanıtı değiştirecek durumlar

Aşağıdakilerden biri olursa form yeniden doldurulur: ağ izni, yeni SDK, giden kutusunun gönderilmesi, çevrimiçi sıralama, yapay zekâ özelliği, dışa aktarma ya da paylaşma düğmesi, yedeklemenin açılması.

## Formla birlikte Play Console "Uygulama içeriği" yanıtları (taslak)

| Başlık | Taslak |
|---|---|
| Reklam | Uygulama reklam içermiyor |
| Uygulama erişimi | Giriş gerektirmiyor; inceleyici için özel talimat yok |
| Hedef kitle ve içerik | Karma kitle; [ADR 0029](../adr/0029-karma-kitle-yas-derecelendirme-ve-kids.md) |
| İçerik derecelendirmesi (IARC) | ADR 0029'daki taslak |
