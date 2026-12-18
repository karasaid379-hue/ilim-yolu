# B2 · Tur yükleme ve sunucuda puanlama

**Amaç:** Dal 1'in outbox'a yazdığı turların güvenle sunucuya gönderilmesi ve sunucunun puanı kendisinin hesaplaması.

**Önkoşul:** B1.

**Model ve efor (otomatik, `/asama-yurut`):** Plan `planlayici-fable` (Fable · xhigh); kullanılamazsa `planlayici-opus-derin` (Opus · xhigh) · Uygulama `uygulayici-opus` (Opus · high). **Ultracode ve araştırma:** isteğe bağlı çok açılı plan; güvenlik denetimi, puanlama vektörleri (istemler `.claude/asama-ayarlari.json`).

**İlgili skill'ler:** `puanlama-motoru`, `cevrimdisi-sinir`, `cocuk-gizliligi`.

## Kapsam

1. **Outbox gönderici** (`ilim_online_data`): `OutboxReader` ile bekleyen turları okur, bağlantı varken toplu gönderir, başarılıları "gönderildi" işaretler. Her turun cihazda üretilmiş `run_id`'si (UUID) **idempotency anahtarıdır**; aynı tur iki kez sayılmaz.
2. **Sunucu hakemdir:** istemci puan göndermez; cevaplar (`idx`, soru id, seçim, süre ms; **okuma süresi gönderilmez**, ADR 0020) ve tur ayarı gönderilir (`RoundUploadDto`, ADR 0021 §11). Sunucu cevap anahtarıyla `ilim_core` formülünü çalıştırır.
3. **Akla yatkınlık kontrolleri:** cevap süresi alt sınırı (ör. < 250 ms rastgele dokunma şüphesi), tur toplam süresi, soru setinin paket sürümüyle uyumu, aynı hesaptan hız sınırı. Şüpheli turlar puan tablosuna girmez, `audit_log`'a düşer.
4. **Çevrimdışı turların uygunluğu:** puan tablosuna sayılır (haftanın bitiminden sonra en çok 48 saat tolerans, tur en çok 7 günlük); **en hızlı** tablosuna sayılmaz. Süresiz turlar ve yanlış tekrarı turları (`source: review`) puan tablosuna hiç girmez.
5. **Puanlama v2:** sunucu, ham puanı, seri bonusunu ve toplamı ayrı hesaplar (`docs/03-puanlama-ve-siralama.md`); tabloya toplam yazılır.
5. **Çevrimiçi hız turu:** sunucu soru setini nonce ile verir, süreyi sunucu ölçer; yalnızca bu turlar "En hızlı" küresel tablosuna girer.
6. Play Integrity / App Attest sinyalleri **yalnızca işaret** olarak kaydedilir, oyuncuyu engellemez.

## B0'dan devredilenler (ADR 0021, ADR 0020)

**Önkoşul (cevap anahtarı kaynağı).** B2, sunucunun cevap anahtarını güvenilir ve sürümlenmiş bir içerik kaynağından okuyabilmesine bağlıdır: `icerik_cli` ile üretilen, `packVersion` → soru → doğru şık ve konu grubu eşlemesi. B2'nin en küçük biçimi: sunucu tarafında **salt okunur içerik içe aktarma, `packVersion` başına**. B4 bunun çevrimiçi yayınını, imzasını ve sürüm yönetimini (`pack_releases`) üstlenir. **Bilinmeyen `packVersion` reddedilir**; pakette olmayan `questionId` reddedilir. Bu kaynak olmadan doğruluk hesaplanamaz.

- **Tablo sahipliği:** B2 `rounds_raw` ve `round_answers_raw` tablolarını kurar (kaynak tablolar; olağan akışta kayıtlar değiştirilmez, saklama süresi dolunca/hesap silinince silme ya da anonimleştirme ADR 0020'ye göre; saklama süresi yapılandırılabilir, ham cevap 90 gün ↔ 8 hafta çelişkisi danışmanda).
- **Yetki ilkesi:** istemcinin gönderdiği değerler yalnız doğrulamada kullanılır; hesaplama kuralını istemci belirlemez (ADR 0021 §2).
- **`ScoringVersionRegistry`:** sürüm → `ScoringPolicy` kurucusu ve kurallar (v2: seri adımı 3, tavan 5, garanti yüzdeleri 60 ve 80). Bilinmeyen `scoringVersion` reddedilir; eski sürüm geriye dönük korunur; her yeni sürüm kendi vektör dosyasıyla gelir ve eski vektörler her kapıda koşar (`scoring_v2_vectors.json` kalıcı referans).
- **Idempotency ve kanonik özet:** `runId` benzersiz kısıt; aynı `runId` + aynı içerik → önceki sonuç; aynı `runId` + farklı içerik → red; doğrulama ve kayıt tek transaction. Kanonik JSON özeti: anahtarlar sözlük sırasıyla; tarihler UTC ISO-8601, milisaniye, `Z`; `null` alanlar dahil ve açıkça `null`; tamsayılar ondalık noktasız; diziler sırayı korur (`answers`, `idx` sırasıyla); RFC 8785 (JCS) çizgisi; SHA-256.
- **Zaman kararı:** `receivedAtUtc` (sunucu kabul zamanı) ile `finishedAtUtc` (istemci bildirimi, bilgi amaçlı) ayrıdır. Haftalık sıralamanın hangisine göre hesaplanacağı **B2/B3'te seçilir:** (a) kabul zamanı ya da (b) güven sınırları içinde doğrulanmış istemci zamanı (kabul zamanından ileride olamaz; en çok N gün geride). `docs/03` §5 (7 gün, 48 saat toleransı) ile bu plandaki "sunucu zamanı esas" notu arasındaki gerilim burada giderilir. Hafta Dart'ta `IstanbulWeek.of(...)` ile hesaplanır.
- **Garanti bandı doğrulaması:** `guaranteePercent`, B1 oyuncu profilinin bandından türetilen değerle (ve sürümün izin verdiği kümeyle) karşılaştırılır. Uyuşmazlıkta **tur reddedilir mi, şüpheli mi işaretlenir** B2'de seçilir.
- **Konu doğrulaması:** `topicIds` yalnız tutarlılık içindir (`null` = kayıtlı ayar ya da karışık, `[]` geçersiz, liste = seçilen konular); gerçek konu paketten gelir. Paket konuları seçilen konulara uymuyorsa red ya da şüpheli (B2'de karar).
- **`answerMs` kuralları:** süreli modda mod sınırını aşan cevap reddedilmez, "süre doldu" sayılır; genel tavan 30 dk (`kAnswerMsHardCeiling`), süresizde de aynı; alt sınır şüphesi (< 250 ms) işaretlenir. 30 dk tavanının uygunluğu B2'de gözden geçirilir.
- **DTO'da `readingMs` yok:** çevrimiçi istemci bu alanı göndermez (Dal 1 yükünde yerelde kalır); `profile_id`, ceza ve ortalama süre gibi türev alanlar da yok.

## Kabul ölçütleri

- [ ] Aynı `run_id` ikinci kez gönderilince sunucu 200 döner ama tekrar saymaz (test).
- [ ] İstemcinin değiştirdiği puan alanı yok sayılıyor (sözleşmede alan yok; test).
- [ ] Sunucu ve uygulama aynı tur için aynı puanı üretiyor (paylaşılan test vektörleri: `scoring_v2_vectors.json` dosyasındaki **bütün** vektörler, ör. Örnek A 715, Örnek B 768, Örnek C 1.105; `ilim_core_bridge_test` B0'da koşuyor).
- [ ] Aynı `runId` farklı içerikle gelirse reddediliyor; kanonik özet kuralları testli (anahtar sırası, `null`, UTC ms `Z`, tamsayı yazımı).
- [ ] Bilinmeyen `scoringVersion` ve bilinmeyen `packVersion` reddediliyor.
- [ ] `guaranteePercent` bandla uyuşmazsa seçilen davranış (red ya da şüpheli) testli.
- [ ] 7 günden eski çevrimdışı tur puan tablosuna girmiyor (test).
- [ ] Hız sınırı ve şüpheli tur kuralları testli.

## Kapı

`bash tool/kapi.sh` + sunucu testleri.

## Claude Code istemi

```
/asama-yurut B2
Ek not: docs/03-puanlama-ve-siralama.md içindeki hile önleme ve senkron bölümünü uygula.
Idempotency için run_id'yi birincil anahtar veya benzersiz kısıt olarak kullan.
```

## Riskler

- Saat farkı: sunucu zamanı (`receivedAtUtc`) güvenilir tek zamandır; cihaz zamanı (`finishedAtUtc`) bilgi amaçlıdır. Hangisinin haftaya esas olacağı yukarıdaki zaman kararıyla seçilir.
- Cevap anahtarı içerik kaynağı yoksa B2 başlayamaz (önkoşul); B4 gelmeden en küçük içe aktarma biçimi yazılır.
- Hukuki maddeler (saklama süreleri, rıza) ADR 0020'de danışman onayı bekliyor; ham tablo tasarımı silme/anonimleştirmeye uygun kurulur.
- Giden kutusu ve red yolu (B0 kod incelemesinden): sunucu bir turu **kalıcı 4xx** ile reddederse istemcinin giden kutusu aynı kaydı sonsuza dek yeniden denememeli; kaydı düşürme ya da "reddedildi" diye işaretleme B2'de (ve istemci tarafı B5 öncesi) ele alınır. `answerMs` 30 dk tavanı ve `finishedBeforeStarted` kuralı yapısal red yerine **"şüpheli işareti"** olarak da kurulabilir; saat farkı olan meşru cihazlar yanlışlıkla reddedilmesin diye seçenek B2'de değerlendirilir (ADR 0021 §11).
