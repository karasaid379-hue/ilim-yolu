---
name: hadis-kurallari
description: İlim Yolu'nda hadis içeren her soru, açıklama veya metin için zorunlu kurallar; kaynak ve künye yazımı, sıhhat derecesi, uydurma sözleri ayıklama, tercüme kaynağı, lisans ve onay durumu. Hadis, sünnet, Peygamberimizin sözleri, Kütüb-i Sitte, Riyâzü's-Sâlihîn veya "Peygamberimiz buyurdu" geçen her içerik işinde kullan.
---

# Hadis kuralları

Ayrıntılı rehber ve örnek künyeler: `docs/05-hadis-rehberi.md`.

## Temel kurallar

1. **Kaynaksız hadis yok.** Soru kaydındaki `hadis` alanı şunları taşır (şema: `content/schema/soru.schema.json`): `eser`, `numara`, `numaralandirma` (ör. "sunnah.com" veya "Türkçe baskı: Zikir 38"), `derece` (sahih, hasen, zayıf, mevzu), `degerlendiren` (dereceyi veren âlim/eser), `tercume_kaynagi` (Türkçe metnin alındığı yer). Kaydın `durum` alanı onay akışını gösterir.
2. **Yalnızca makbul rivayet.** Yarışma sorusunda yalnızca sahih veya hasen hadis kullanılır. Zayıf olanlar soru metni olamaz; "uydurma hadis" konulu eğitici bir soruda ancak açıkça uydurma olduğu belirtilerek geçebilir.
3. **Model ezberinden hadis metni yazılmaz.** Yapay zekâ veya Claude bir hadis metnini hatırladığı biçimde yazmaz; metin yalnızca onaylı veri kaynağından (`content/` içindeki onaylı kayıt veya lisanslı veri seti) kopyalanır. Araştırmada dil modellerinin hadis metnini kaynaksız doğru hatırlayamadığı görüldü.
4. **Mana ile lafız ayrılır.** Soru "Peygamberimiz şöyle buyurdu" diyorsa tercüme metni kaynaktaki gibi verilir; kısaltma yapılırsa "…" ile gösterilir ve anlam değiştirilmez.
5. **Bilinen uydurmalar yasak.** Örnek: "Vatan sevgisi imandandır" (hadis olarak sabit değil; zayıf veya mevzû sayılmıştır), "İlim Çin'de de olsa…" (zayıf/uydurma değerlendirmesi var), "Patlıcan her derde devadır" (mevzu). Şüpheli bir sözü hadis diye kullanmadan önce `docs/05-hadis-rehberi.md` içindeki kontrol adımlarını uygula.
6. **Durum akışı:** `taslak` → `inceleme` → `onayli` → (gerekirse) `geri_cekildi`. Uygulama paketine yalnızca `onayli` girer. Onaylayanın adı ve tarihi kayda yazılır.
7. **Lisans:** Diyanet ve TDV metinleri telif kapsamındadır; toplu kopyalama yapılmaz, kısa alıntı ve kaynak gösterilir. HadeethEnc verisi kullanılırsa sürüm numarası ve kaynak bilgisi korunur. sunnah.com API anahtarı ister; anahtar istemciye konmaz.

## Soru yazarken kontrol listesi

- [ ] Kaynak, numara ve derece yazıldı mı?
- [ ] Türkçe metin bir kaynaktan mı alındı (Diyanet "Hadislerle İslam" gibi) ve atıf var mı?
- [ ] Çeldiriciler (yanlış şıklar) başka bir hadisi çarpıtmıyor mu?
- [ ] Çocuk seviyesindeyse dil sade mi, korku veya ceza vurgusu yok mu?
- [ ] `durum: taslak` olarak eklendi ve inceleme notu yazıldı mı?
