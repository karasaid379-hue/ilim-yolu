# 0021 · Sunucu hakemliği, puan güvenliği ve türev sıralama tabloları

- **Durum:** Kabul (B2 öncesi zorunlu tasarım; kod B1–B3'te yazılır, B0'da yalnız sözleşme ve doğrulama vardır)
- **Tarih:** 2026-12-18
- **Aşama:** B0 (tasarım); uygulama B1, B2, B3, B4

## Bağlam

Dal 1 her biten turu cihazda `outbox` tablosuna yazar (yük sürümü 2, `docs/03` §6). Dal 2 sunucusu bu turları alır, puanı **kendisi** hesaplar ve sıralamaları üretir. İstemci güvenilmez bir ortamdır: değiştirilmiş uygulama, tekrar gönderim, saat oynatma, sahte cevap. Bu kayıt, sunucunun hakemlik akışını, hangi değere kimin yetkili olduğunu, idempotency'yi, zaman kararını ve sıralama tablolarının türev olduğunu yazar. ADR 0004 "sunucu istemcinin puanına güvenmez" der; bu kayıt onun ayrıntısıdır.

B0 kapsamı: `RoundUploadDto`, `AnswerDto` ve enum'lar (`packages/ilim_online_contracts`), yapısal doğrulama (`round_upload_rules.dart`), Dal 1 yüküyle uyum testi, `ilim_core_bridge_test` (bütün puanlama vektörleri). Tablolar ve uç noktalar sahip aşamalardadır (aşağıda).

## 1. Akış

```text
istemci cevap kayıtları (RoundUploadDto)
  → yapısal doğrulama (round_upload_rules; B0)
  → puanlama sürümü ve politika kaydı (ScoringVersionRegistry; B2)
  → paket ve soru doğrulaması (packVersion → soru → doğru şık, konu grubu; B2/B4)
  → doğruluk (istemcinin doğru/yanlış bildirimi yoktur; sunucu şıkkı paketle karşılaştırır)
  → RoundScorer.replay (ilim_core; tek puan hesabı)
  → rounds_raw + round_answers_raw (tek transaction, idempotency; B2)
  → weekly_scores, fastest_runs (sunucunun hesapladığı türevler; B3)
  → sıralama sorguları ve anlık görüntü (B3)
```

Puanın hesaplandığı tek yer `ilim_core` içindeki `RoundScorer.replay` ve `ScoringPolicy`'dir; sunucuda ikinci bir formül yazılmaz. Sunucu, istemcinin verdiği hiçbir puan alanına dayanmaz (DTO'da puan alanı yoktur).

## 2. Yetki ilkesi: istemcinin değerleri yalnız doğrulamada kullanılır

**Hesaplama kuralını hiçbir zaman istemci belirlemez.** İstemcinin gönderdiği politika değerleri sunucunun kendi değerleriyle karşılaştırılır; fark varsa tur reddedilir ya da şüpheli işaretlenir.

| Alan | Sunucunun davranışı |
|---|---|
| `scoringVersion` | Politikayı `ScoringVersionRegistry`'den bulur; bilinmeyen sürüm **reddedilir** |
| `guaranteePercent` | Oyuncunun (B1) garanti bandından türetilen değerle ve sürümün izin verdiği kümeyle karşılaştırır; uyuşmazlıkta red ya da şüpheli (B2'de karar) |
| `streakStep`, `streakCap` | Kayıttaki sürüm değerleriyle karşılaştırır (v2: 3 ve 5) |
| `timeLimitMs` | Moddan kendisi türetir (klasik 10 000, rahat 20 000, süresiz `null`); DTO değerini yalnız **karşılaştırır**, uyuşmazlıkta red |
| `mode`, `source`, `wasPaused` | Sıralama uygunluğunu `ilim_core/stats` `RoundRules` ile hesaplar; istemci "uygun" demez |
| doğruluk (`isCorrect`) | İçerik paketinden okur; istemci bildirmez (DTO'da yok) |
| konu | Sorunun gerçek konu grubu pakettendir; `topicIds` yalnız tutarlılık denetimi içindir |
| `penaltyEnabled` | Politika parametresi olarak kullanılır; cezalı puan yalnız `RoundScorer.replay` içinde uygulanır |

B0'da yalnız yapısal tutarlılık denetlenir (`timeLimitMs` ↔ mod, değer aralıkları, cevap dizisinin biçimi). Politika karşılaştırması ve içerik doğrulaması B2'dir.

## 3. Puanlama sürüm kaydı (`ScoringVersionRegistry`)

B2'de sunucu desteklenen sürümleri bir kayıtta tutar. Bugün yalnız **v2** vardır.

- Kayıt: sürüm → `ScoringPolicy` kurucusu ve sürümün sabit kuralları (v2: seri adımı 3, seri tavanı 5, izin verilen garanti yüzdeleri 60 ve 80).
- **Bilinmeyen `scoringVersion` reddedilir.** Eski sürümün hesabı kaldırılmaz, geriye dönük korunur.
- Formül değişirse **yeni sürüm** açılır (v3); eski turlar yeni formülle yeniden hesaplanmaz (`docs/03` §6 `scoring_version` kuralı).
- `packages/ilim_core/test/fixtures/scoring_v2_vectors.json` **kalıcı referanstır.** Her yeni sürüm kendi vektör dosyasıyla gelir; eski sürümlerin vektörleri her kapıda koşmaya devam eder.
- B0'da kod yoktur: yalnız `ilim_core_bridge_test` v2 vektörlerinin **bütün** bölümlerini sunucu paketinden koşar (`doc_speed_table`, `correct_points`, `untimed_points`, `streak`, `penalty`, `max_total`, `examples` ve `stars`, `bar_layers`; her bölüm için sayı denetimiyle). Kayıt yapısı B2 planına yazılmıştır.

## 4. Idempotency ve kanonik özet (B2)

- `runId` (küçük harfli UUID v4, cihazda üretilir) üzerinde **benzersiz kısıt** vardır (`rounds_raw`).
- **Aynı `runId` + aynı içerik** (kanonik özet eşleşir): önceki sonuç döner (başarı; tekrar sayılmaz).
- **Aynı `runId` + farklı içerik:** istek **reddedilir** (ayrıntı sızdırmayan genel hata kodu).
- Doğrulama, hesaplama ve kayıt **tek transaction** içindedir. Eşzamanlı iki istek aynı `runId` ile gelirse benzersiz kısıt ihlali yakalanır ve kayıt yeniden okunarak yukarıdaki iki kuraldan biri uygulanır.
- Özet saklanır (`rounds_raw` içinde bir `content_hash` sütunu önerilir; adı B2'de belirlenir).

**Kanonik JSON özeti kuralları** (RFC 8785, JSON Canonicalization Scheme çizgisinde):

1. Nesne anahtarları **sözlük (kod noktası) sırasına** göre dizilir; dizilerin sırası korunur (`answers`, `idx` sırasıyla).
2. Tarihler **UTC**, ISO-8601, **milisaniye** hassasiyetiyle ve **`Z`** sonekiyle yazılır (`2026-12-18T09:30:00.000Z`).
3. **`null` alanlar dahil edilir** ve açıkça `null` yazılır; eksik anahtar ile `null` farklı özet verir.
4. Tamsayılar **ondalık noktasız** yazılır (`10000`, `10000.0` değil).
5. Boşluk yoktur; metin UTF-8, kaçışlar JCS'ye göre.
6. Özet **SHA-256**'dır (küçük harfli onaltılık).

Özetin girdisi sunucunun doğruladığı DTO'dur (istemcinin ham gövdesi değil); böylece ek bilinmeyen alanlar özeti değiştirmez.

## 5. Zaman

- `receivedAtUtc`: sunucunun kaydı kabul ettiği an (sunucu saati). Güvenilir tek zamandır.
- `finishedAtUtc`: istemcinin bildirdiği bitiş zamanı; saat oynatılmış olabilir, **bilgi amaçlıdır**. `startedAtUtc` de öyle.
- Haftalık sıralamanın hangi zamana göre hesaplanacağı **açıkça seçilir** (B2/B3'te karar):
  - **(a) `receivedAtUtc`:** basit ve güvenilir; ama çevrimdışı oynanan turlar gelene kadar bekler, hafta sonu oynanan tur pazartesi gelirse yeni haftaya yazılır.
  - **(b) Sınırlar içinde doğrulanmış `finishedAtUtc`:** kullanıcı lehine; güven sınırları tanımlanır: `finishedAtUtc`, `receivedAtUtc`'den ileride olamaz; en çok N gün geride olabilir (`docs/03` §5: tur en çok 7 günlük, hafta bitiminden sonra en çok 48 saat içinde gelirse haftalık puana sayılır).
  - Not: `docs/03` §5 kuralı (b)'ye yakındır; B2 planındaki "sunucu zamanı esas; cihaz zamanı yalnızca bilgi" notu (a)'ya yakındır. Bu gerilim B2/B3'te giderilir.
- **Hafta, Dart'ta `IstanbulWeek.of(an)` ile hesaplanır ve `week_start` sütununa yazılır;** SQL `date_trunc` ile hesaplanmaz. Neden: A5'te istemcinin hesabı ile aynı kod (tek kaynak, sabit UTC+3, Pazartesi 00:00); veritabanının saat dilimi veritabanı sürümüne ve ayarına bağlı olmasın; testlenebilir. Okuma sorgusundaki "bu hafta" da sunucunun hesapladığı `week_start` değeri **parametre** olarak verilir (SQL taslağındaki `now()` ve `date_trunc` kullanımının yerine; bkz. `docs/03` §7 notu ve B3 planı).

## 6. Türev tablolar

- **Kaynak (tek doğruluk kaynağı):** `rounds_raw` ve `round_answers_raw` (B2). Olağan akışta kayıtlar değiştirilmez (yalnız eklenir); saklama süresi dolunca ya da hesap silinince silme/anonimleştirme ADR 0020'ye göredir.
- **Türev:** `weekly_scores` ve `fastest_runs` (B3), **sunucunun hesapladığı** tablolardır. İstemci bu tablolara **yazamaz**; Serverpod'un istemcinin yazabildiği senkron modları (`sync` benzeri) kullanılmaz (`cevrimdisi-sinir` kural 6). Tablolar kaynak ham tablodan yeniden üretilebilir olmalıdır.
- Sıralama uygunluğu `ilim_core/stats` içindeki `RoundRules` ile hesaplanır ve A5 kurallarıyla aynıdır: tekrar turu ve süresiz tur genel puana girmez; klasik ve rahat tur girer; En hızlı için 10 soruluk, ara verilmemiş, tekrar olmayan klasik tur ve en az 8 doğru gerekir. Küresel "En hızlı" tablosuna yalnız sunucu zamanlı çevrimiçi hız turları girer (`docs/03` §4.2); outbox'tan gelen çevrimdışı turlar girmez (`docs/03` §5). Hangi kaynağın `fastest_runs`'a yazacağı B3'te kesinleşir.
- Fidan bandı küresel tabloya girmez (`docs/03` §4.2).

## 7. Cevap anahtarı kaynağı (B2 önkoşulu)

Sunucu cevap anahtarını **güvenilir ve sürümlenmiş bir içerik kaynağından** okur: `icerik_cli` ile üretilen, `packVersion` → soru → doğru şık ve konu grubu eşlemesi.

- B2'nin en küçük biçimi: sunucu tarafında **salt okunur içerik içe aktarma**, `packVersion` başına.
- B4 bunun çevrimiçi yayınını, imzasını ve sürüm yönetimini (`pack_releases`, `PackManifestDto`) üstlenir.
- **Bilinmeyen `packVersion` reddedilir.** Pakette olmayan `questionId` reddedilir.
- Bu içerik kaynağı olmadan B2 doğruluk hesaplayamaz; bu yüzden B2 planına **önkoşul** olarak yazılmıştır. Dini içerik burada üretilmez; kaynak yalnız onaylı içerik paketidir.

## 8. `topicIds` anlamı

- `null`: kayıtlı ayar ya da karışık (kullanıcı konu seçmedi).
- `[]` (boş liste): **geçersiz**, reddedilir.
- Liste: seçilen konu (grup ya da alt konu) kimlikleri; boş olmayan, tekrarsız, en çok 64.
- Yalnız **tutarlılık** denetimi içindir: turdaki soruların pakettaki konu grupları seçilen konulara uymuyorsa tur reddedilir ya da şüpheli işaretlenir (B2'de karar). Sorunun gerçek konusu paketten gelir; istemcinin bildirdiği konu haftalık konu hücresine **yazılmaz**.

## 9. Çevrimiçi profil (B1)

- Sunucu bir **`playerId`** üretir (hesap içinde profil başına). Yerel `profile_id` ile `playerId` eşlemesi **yalnız cihazda** tutulur; yerel profil kimliği sunucuya gitmez (DTO'da yok).
- Sıralamada **kimin yarıştığı** (hesap mı, hesap içindeki profil mi) **B1'de karara bağlanır.**
- Sunucudaki oyuncu profili yaş yerine **yaş bandını / garanti bandını** tutar (ADR 0020). `guaranteePercent` bu bandla doğrulanır; uyuşmazlıkta **red mi şüpheli mi** B2'de seçilir.

## 10. `answerMs` kuralları

- **Yapısal:** negatif değer ve tamsayı olmayan değer reddedilir. Üst sınır her modda **genel tavandır:** `kAnswerMsHardCeiling` = **30 dakika** (1 800 000 ms); aşan değer ölçülemez ya da bozuk veridir ve reddedilir. Tavan yalnız açıkça bozuk veriyi ayıklar, kullanıcıyı cezalandırmaz.
- **Süreli modda** mod sınırını (klasik 10 sn, rahat 20 sn) aşan ama tavanın altındaki cevap **reddedilmez**; `RoundScorer` onu "süre doldu" sayar (A4 kuralı: `t > L` ise süre doldu işlenir).
- **Süresiz modda** aynı genel tavan geçerlidir.
- `choice` dolu ve `answerMs` boşsa red (`choiceWithoutAnswerTime`); süre dolduysa `choice` da `null` olmalıdır.
- **B2'de ek (şüpheli işareti, red değil):** cevap süresi alt sınırı (ör. < 250 ms rastgele dokunma şüphesi), tutarlılık kontrolleri, hız sınırı.
- 30 dk tavanı kullanıcıdan gelmiş bir sayı değildir; B2'de değerlendirilir (PROGRESS açık konular).

## 11. DTO alan tablosu (`packages/ilim_online_contracts`)

Kaynak: Dal 1 giden kutusu yükü v2 (`ilim_core/lib/src/user/outbox_payload.dart`). `outbox_payload_compat_test` her alanın karşılığını denetler.

| DTO alanı | Yükteki karşılığı | Neden gerekli / doğrulama |
|---|---|---|
| `uploadSchemaVersion` | `v` | Desteklenen sürümler kümesinde olmalı (şimdi `{2}`) |
| `runId` | `run_id` | Küçük harfli UUID v4; idempotency (B2) |
| `packVersion` | `pack_version` | Soru ve paket doğrulaması (B2); bilinmeyen sürüm reddedilir |
| `scoringVersion` | `scoring_version` | Hangi formülle yeniden hesaplanacağı (`ScoringVersionRegistry`) |
| `questionCount` | `config.question_count` | Cevap sayısına eşit; 1 ≤ n ≤ 50 (`kMaxAnswersPerRound`) |
| `mode` | `mode` | `classic`, `relaxed`, `untimed`. Süresiz tur puan sıralamasına girmez |
| `source` | `source` | `standard` ya da `review`. Tekrar turu genel puana ve sıralamaya girmez |
| `difficulty` | `config.difficulty` | `easy`, `medium`, `hard`, `mixed` |
| `topicIds` | `config.topics` | Konu filtreleri (bkz. 8) |
| `penaltyEnabled` | `penalty_enabled` | Cezalı puanı yeniden hesaplamak |
| `wasPaused` | `paused` | En hızlı uygunluğu: ara verilmiş klasik tur En hızlı'ya girmez |
| `timeLimitMs` | (yükte yok; moddan türetilir) | Nullable, süresizde `null`. Yalnız çapraz doğrulama: moddan türetilen sınıra eşit değilse red |
| `guaranteePercent` | `guarantee_percent` | `RoundScorer.replay` politikası; sunucu körü körüne kabul etmez |
| `streakStep`, `streakCap` | `streak_step`, `streak_cap` | Politika; sunucu sürüm değerleriyle karşılaştırır |
| `startedAtUtc`, `finishedAtUtc` | `started_at`, `finished_at` | Yalnız bilgi amaçlı (bkz. 5) |
| `answers[]` | `answers[]` | `AnswerDto`: `idx`, `questionId`, `choice?`, `answerMs?` |

`AnswerDto` alanları: `idx` (0'dan başlar, tekrarsız, kesintisiz, sıralı), `questionId` (turda tekrarsız), `choice` (0–3; süre dolduysa `null`), `answerMs` (süre dolduysa `null` **ya da** ölçülen/sınır süre olabilir: Dal 1 süre dolan cevapta sınır değerini yazar; sunucu ikisini de geçerli sayar ve `RoundScorer` `t > L` kuralıyla "süre doldu" işler).

Diğer sözleşmeler: `VersionInfo` (`apiVersion`, `minimumSupportedAppVersion`, `latestAppVersion`, `maintenance`), enum'lar `QuizModeDto`, `RoundSourceDto`, `DifficultyDto` (Dal 1 değerleriyle birebir aynı), `ApiUnavailableException` (sunucu modelinde; yalnız genel kod `service_unavailable`).

## 12. DTO'da olmayan alanlar

| Alan | Neden yok |
|---|---|
| `profile_id` (yerel) | Cihazdan çıkmaz (çocuk gizliliği) |
| `penalty_points`, `average_response_ms` | İstemcinin türevi; sunucu cevaplardan yeniden hesaplar |
| `totalScore`, `rawScore`, `streakBonus` | Puanı yalnız sunucu hesaplar |
| `correctCount`, `isCorrect` | Doğruluk sunucuda içerik paketinden gelir |
| `readingMs` / `reading_ms` | Puanda kullanılmaz; yaşı ve ekran okuyucu kullanımını dolaylı ele verir (ADR 0020, kullanıcı kararı) |
| ad, yaş, seviye | Sunucu yaş bandını/garanti bandını hesap profilinden bilir (B1) |

Birim testleri (`round_upload_dto_test`) bu anahtarların `toJson` çıktısında bulunmadığını denetler; `outbox_payload_compat_test` `reading_ms`'i bilinçli olarak gönderilmeyenler listesine koyar.

## Sonuçlar

- Puan güvenliği tek ilkeye bağlanır: istemci değerleri yalnız doğrulamadır. B2 uygulayıcısı bu tabloya göre yazar.
- B2'nin cevap anahtarı önkoşulu (içerik içe aktarma) bir bağımlılıktır; B4 gelmeden B2 en küçük biçimiyle bunu çözmek zorundadır.
- Hafta hesabı Dart'ta olduğu için SQL taslağındaki `date_trunc` kullanımı güncellenir (`docs/03` §7 notu).
- Sözleşmeye yeni alan eklemek yeni `uploadSchemaVersion` ve gizlilik değerlendirmesi ister (ADR 0020).

## İzleme

- [ ] B1: `playerId` ve hesap/profil kararı; garanti bandı; `audit_log`.
- [ ] B2: `ScoringVersionRegistry`, idempotency ve kanonik özet, cevap anahtarı içe aktarma, zaman kararı (a/b), konu doğrulaması, garanti uyuşmazlığında red/şüpheli, 30 dk tavanı gözden geçirme.
- [ ] B3: `weekly_scores` ve `fastest_runs` türev tabloları; hafta `IstanbulWeek` ile yazılır; `LeaderboardPageDto`.
- [ ] B4: `pack_releases`, `PackManifestDto`, imza ve sürüm yönetimi.
