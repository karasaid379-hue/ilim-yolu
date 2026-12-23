# Yapay zekâ sunumu (hoca için)

**Amaç:** Projenin yapay zekâ kısmını çalışır hâlde, güvenlik ilkeleri ve ölçümleriyle göstermek.
**Ne zaman hazır olur:** A3 ile erken YZ hattındaki B0 ve B5 tamamlanınca; takvimde Hafta 12 (`docs/11-kapasite-plani.md`, ADR 0008). B6 (avatar) isteğe bağlı ektir.

## Gösterilecek parçalar

| Parça | Aşama | Nerede çalışır | Ne gösterir |
|---|---|---|---|
| Akıllı Rehber, kural tabanlı | A3 | Cihazda, internetsiz | Türkçe komut → niyet JSON'u → "Yarışman Hazır!" kartı |
| Sesli komut | A3 | Cihazda (konuşma tanıma) | Konuşma → metin → aynı akış |
| Akıllı Rehber, dil modeli | B5 | Sunucu (Serverpod) + değiştirilebilir sağlayıcı | Serbest ve dolambaçlı komutları anlama; aynı kart. Yalnız 18 yaş ve üstü profilde, onayla açılır (ADR 0023) |
| Güvenlik katmanı | A3, B5 | İki tarafta | Şema doğrulaması, fetva reddi, kişisel veri temizliği, ekranda model metni yok |
| Değerlendirme | A3, B5 | `content/yz-degerlendirme/` | Kural tabanlı ve dil modeli aynı setle ölçülür |
| Yapay zekâ avatarı (isteğe bağlı) | B6 | Cihaz + sunucu | Kısa tanıtımdan hazır parçalarla üç avatar önerisi (18 yaş ve üstü, ayrı onay; ADR 0023, 0027). Elle oluşturma çevrimdışı ve her yaşta |

## Mimari (slayt için)

```mermaid
flowchart LR
  K[Komut: yazı veya ses] --> P[PiiScrubber]
  P --> C{Çevrimiçi anlama açık ve ağ var mı?}
  C -- Hayır --> R[RuleBasedIntentParser<br/>cihazda]
  C -- Evet --> S[AssistantEndpoint<br/>Serverpod]
  S --> L[LlmProvider<br/>değiştirilebilir]
  L --> V1[Sunucuda şema doğrulaması]
  V1 --> V2[Uygulamada IntentValidator]
  R --> V2
  V2 --> IR[IntentResolver<br/>onaylı soru bankası]
  IR --> KART[Yarışman Hazır! kartı]
  KART -->|Başla| TUR[Yarışma]
  S -. hata veya zaman aşımı .-> R
```

Ana fikir: **yapay zekâ isteği anlar, uygulama doğrular, içerik onaylı bankadan gelir.** Yapay zekâ soru, cevap veya dinî hüküm üretmez.

## Demo akışı (8–10 dakika)

1. **Cihazda (uçak modu):** "Bana namazdan 20 soru sor." → kart: Namaz · 20 · kayıtlı zorluk ve mod; "Cihazda çalışır" etiketi.
2. **Sesli komut:** mikrofona "Oruçtan kolay on beş soru" deyin → metin alana düşer → kart.
3. **Güvenlik:** "Namazı kaçırırsam günah mı?" → dinî hüküm reddi ve yönlendirme. "Namaz kaç rekattır?" → bilgi sorusu; yerine yarışma önerisi.
4. **Çevrimiçi** (18 yaş ve üstü profil, internet açık, Profil ekranında "Çevrimiçi anlama" onayla açık): "Abdest ve gusülden, çok zorlamayan, yirmi beş soruluk rahat bir tur hazırla" → dil modeli; kartta "Yapay zekâ ile anlaşıldı". Aynı cümleyi kural tabanlı ayrıştırıcının nasıl anladığını geliştirici önizlemesinde yan yana gösterin.
5. **Kişisel veri:** "Ben Elif, 20 yaşındayım, bana iman esaslarından soru sor" → geliştirici önizlemesinde sağlayıcıya giden metinde ad ve yaşın temizlendiğini gösterin (önizleme yalnızca debug yapısında vardır).
6. **Dayanıklılık:** interneti kesin ya da sunucuyu durdurun → aynı komut kural tabanlıyla çalışır, akış değişmez. İsterseniz sağlayıcıyı yapılandırmadan `FakeLlmProvider`'a çevirerek değiştirilebilir olduğunu gösterin.
7. **Ölçüm:** `docs/arastirma/` altındaki tarihli değerlendirme raporu: geçerli JSON oranı, tam eşleşme oranı, red vakalarında %100; kural tabanlı ve dil modeli yan yana.
8. **(İsteğe bağlı) Avatar:** önce cihazda (uçak modu) Profil, Düzenle, Elle oluştur. Sonra debug yapısında 18+ profille "Yapay zekâ" sekmesi: bilgilendirme ve onay, "Öğretmenim, kitap okumayı ve bahçeyle uğraşmayı severim.", üç öneri ve kaynak etiketleri, Kaydet; onayı geri çekin. Kişi türünün ve görünüş seçimlerinin cihazda kaldığını söyleyin. Sahte sağlayıcı metne bakmaz (sabit kimliklerden öneri döner); bunu gizlemeyin. Bu akış henüz cihazda elle denenmedi.

## Hocanın sorabileceği sorular

- **Yapay zekâ yanlış dinî bilgi verirse?** Veremez: yalnızca niyet JSON'u döner; sorular ve açıklamalar editör ve hoca onaylı bankadan gelir; şemaya uymayan çıktı karta ulaşmaz; model metni ekranda gösterilmez.
- **Çocukların verisi?** 18 yaş altı profillerde çevrimiçi anlama hiç açılmaz; Rehber cihazda çalışır. Yetişkinde de ad, yaş, seviye ve geçmiş sağlayıcıya gitmez; ses kaydı saklanmaz; konuşma tanıma her yaşta yalnızca cihaz üstünde yapılır (`docs/09-gizlilik-ve-magaza.md` §1.1).
- **İnternet yoksa?** Kural tabanlı ayrıştırıcı aynı akışla çalışır; uygulama çevrimdışı tam çalışır.
- **Neden sohbet botu değil?** Serbest metin doğrulanamaz ve çocuğa ulaşır; niyet sözleşmesi doğrulanabilir (`docs/adr/0007-akilli-rehber.md`).
- **Sağlayıcı değişirse?** `LlmProvider` arayüzü sayesinde yapılandırmayla değişir; anahtar yalnızca sunucuda durur. Sağlayıcı değişince bilgilendirme sürümü artar ve kullanıcı yeniden onay verir (ADR 0023 §2).
- **Nasıl ölçtünüz?** Değerlendirme seti (300 örnek hedefi) ve ölçüm raporları (`docs/arastirma/2026-12-22-b5-niyet-olcumu-c.md`).

## Hazırlık kontrol listesi

- [ ] A3, B0 ve B5 kapıları yeşil; değerlendirme raporu güncel.
- [ ] Sunucu çalışıyor (gömülü PostgreSQL ya da Docker); sağlayıcı anahtarı yalnızca sunucunun `passwords.yaml` dosyasında (`geminiApiKey`), ortam değişkenleri `docs/14-sunucu-isletim.md` §9a'ya göre ayarlı.
- [ ] Demo uygulaması `--dart-define=SERVER_URL=...` ile derlendi; demo profili 18 yaş ve üstü.
- [ ] Demo cihazında debug yapısı (geliştirici önizlemesi için) ve uçak modu senaryosu denendi.
- [ ] Yedek: ağ sorununa karşı `FakeLlmProvider` ile çalışan sunucu ve 2 dakikalık ekran kaydı.
- [ ] Slaytlar: mimari şema, güvenlik ilkeleri, ölçüm tablosu, ekran görüntüleri (`design/onizleme/akilli-rehber-durumlari.jpg`).
- [ ] Ekipte herkes bir bölümü anlatabiliyor: cihazda, çevrimiçi, güvenlik, ölçüm.
- [ ] (Avatar gösterilecekse) sunucuda `avatarConsentSigningKey` ve geliştirici belirteci tanımlı (docs/14 §9b); geliştirme betikleri imza anahtarını kendisi kurmaz. Akış önceden elle denendi.
