# B2 · Tur yükleme ve sunucuda puanlama

**Amaç:** Dal 1'in outbox'a yazdığı turların güvenle sunucuya gönderilmesi ve sunucunun puanı kendisinin hesaplaması.

**Önkoşul:** B1.

**Model ve efor (otomatik, `/asama-yurut`):** Plan `planlayici-fable` (Fable · xhigh); kullanılamazsa `planlayici-opus-derin` (Opus · xhigh) · Uygulama `uygulayici-opus` (Opus · high). **Ultracode ve araştırma:** isteğe bağlı çok açılı plan; güvenlik denetimi, puanlama vektörleri (istemler `.claude/asama-ayarlari.json`).

**İlgili skill'ler:** `puanlama-motoru`, `cevrimdisi-sinir`, `cocuk-gizliligi`.

## Kapsam

1. **Outbox gönderici** (`ilim_online_data`): `OutboxReader` ile bekleyen turları okur, bağlantı varken toplu gönderir, başarılıları "gönderildi" işaretler. Her turun cihazda üretilmiş `run_id`'si (UUID) **idempotency anahtarıdır**; aynı tur iki kez sayılmaz.
2. **Sunucu hakemdir:** istemci puan göndermez; cevaplar (soru id, seçim, süre ms, okuma süresi) ve tur ayarı gönderilir. Sunucu cevap anahtarıyla `ilim_core` formülünü çalıştırır.
3. **Akla yatkınlık kontrolleri:** cevap süresi alt sınırı (ör. < 250 ms rastgele dokunma şüphesi), tur toplam süresi, soru setinin paket sürümüyle uyumu, aynı hesaptan hız sınırı. Şüpheli turlar puan tablosuna girmez, `audit_log`'a düşer.
4. **Çevrimdışı turların uygunluğu:** puan tablosuna sayılır (haftanın bitiminden sonra en çok 48 saat tolerans, tur en çok 7 günlük); **en hızlı** tablosuna sayılmaz. Süresiz turlar ve yanlış tekrarı turları (`source: review`) puan tablosuna hiç girmez.
5. **Puanlama v2:** sunucu, ham puanı, seri bonusunu ve toplamı ayrı hesaplar (`docs/03-puanlama-ve-siralama.md`); tabloya toplam yazılır.
5. **Çevrimiçi hız turu:** sunucu soru setini nonce ile verir, süreyi sunucu ölçer; yalnızca bu turlar "En hızlı" küresel tablosuna girer.
6. Play Integrity / App Attest sinyalleri **yalnızca işaret** olarak kaydedilir, oyuncuyu engellemez.

## Kabul ölçütleri

- [ ] Aynı `run_id` ikinci kez gönderilince sunucu 200 döner ama tekrar saymaz (test).
- [ ] İstemcinin değiştirdiği puan alanı yok sayılıyor (sözleşmede alan yok; test).
- [ ] Sunucu ve uygulama aynı tur için aynı puanı üretiyor (paylaşılan test vektörleri: Örnek A 715, Örnek B 768, Örnek C 1.105).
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

- Saat farkı: sunucu zamanı esas; cihaz zamanı yalnızca bilgi.
