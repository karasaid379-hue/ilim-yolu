# 0028 · İçerik kapısı, kaynak kaydı ve manifest v2

- **Durum:** Kabul
- **Tarih:** 2026-12-22
- **Aşama:** A7

## Bağlam

Yayın paketine yalnız doğrulanmış, kaynağı belli ve insan onaylı içerik girmelidir. ADR 0013'teki altı alanlı manifest ve `dev` bayrağı bunu kanıtlamaz: elle değiştirilmiş bir paket, yanlış bir derleme ya da doğrulanmamış bir kaynak fark edilmeyebilir.

## Seçenekler

| Seçenek | Artı | Eksi |
|---|---|---|
| Yalnız `dev` bayrağı ve dosya özeti | Basit | Özet yazıldıktan sonraki oynamayı ve eksik içeriği görmez |
| İmzalı paket | Kaynağı kanıtlar | Anahtar yönetimi; B4'e bırakıldı |
| Derleme çıktısını `content/` ile karşılaştırmak | Anahtarsız, yerelde çalışır | Depodaki içeriğe güvenir |

## Karar

Üçüncü seçenek.

### Kaynak kaydı

`content/kaynaklar.yaml`: eser, yayınevi, baskı/çeviri, lisans, atıf. Bilinmeyen değer `DOĞRULANACAK` kalır; uydurulmaz. Onaylı sorunun `kaynak[].eser`, `hadis.tercume_kaynagi` ve `ayet.meal_kaynagi` adlarının hepsi kayıtlı ve bütün alanları doğrulanmış olmalıdır. `hadis.eser` künyedir, metin alınan eser sayılmaz; `kaynak` listesine de yazılırsa o da denetlenir. Taslak ve inceleme kayıtları etkilenmez.

**Yer tutucu** kayıt değeri doğrulanmamış sayılır: harf ya da rakam içermeyen değer (`-`, `?`), `<…>`, bütün değer olarak `bilinmiyor`, `yok`, `belirsiz`, `belli değil`, `todo`, `tbd`, `n/a` ve benzerleri, sonu editör notu olan değer (`… yazılacak`, `… eklenecek`, `… ekleyecek` vb.). Büyük/küçük harf ve aksan farkı sayılmaz. Sözcüğün yalnız geçmesi yetmez (`Yokuş Yayınları` kabul edilir).

**Künye çelişkisi:** onaylı sorunun `kaynak[].yayinevi` ya da `baski` alanı kayıttaki doğrulanmış değerden farklıysa hata (harf, boşluk, noktalama ve aksan farkı sayılmaz). Boş (`null`) alan serbesttir.

**Uydurma eğitimi muafiyeti:** `uydurma-egitimi` etiketli, derecesi `zayif` ya da `mevzu` olan soruda `tercume_kaynagi` `Yok` sözcüğüyle başlıyorsa (ör. `Yok (söz halk biçimiyle verildi)`) eser sayılmaz; kayıt istenmez, pakete künye yazılmaz. Amaç, uydurma bir eser kaydı açtırmamaktır. Başka her ad yine kayıtlı ve doğrulanmış olmalıdır.

### Onaylı soru kuralları

- Kaynağın yeri: bir `kaynak` öğesinde `sayfa` ya da `bolum`, yoksa `hadis` ya da `ayet` künyesi. `cilt` tek başına yetmez.
- `onaylayan` yazarla aynı kişi olamaz (Türkçe harf katlamalı, boşluksuz karşılaştırma) ve yapay zekâ adı olamaz. Ayırt edici adlar sözcük başında aranır (`claude…`, `chatgpt…`, `gpt…`, `gemini…`, `copilot…`, `llama…`, `qwen…`, `mistral…`, `deepseek…`, `anthropic…`, `openai…`, `grok…`, `perplexity…`); `ai`, `yz`, `llm`, `opus`, `sonnet`, `haiku`, `bard`, `bot`, bitişik `A.I.` yalnız bütün sözcük olarak; ayrıca `yapay zeka`, `dil modeli`. Boşluklu `A. İ.` ya da `A. I.` ad kısaltması sayılır. Bu bir ad denetimidir; kimliği kanıtlamaz, insan sorumluluğu sürer. İzinli onaylayan listesi yoktur (kullanıcı kararı bekliyor).
- Onaylı kayıtta `onaylayan` ve `yazar` en az iki harf taşır ve yer tutucu olamaz; `hadis` (`eser`, `numara`, `numaralandirma`, `degerlendiren`, `tercume_kaynagi`), `ayet` (`sure`, `ayet`, `meal_kaynagi`) ve `kaynak[]` (`eser`, `sayfa`, `bolum`) alanları da yer tutucu olamaz; numara `0` olamaz (`yer-tutucu`, `kaynak-yer-tutucu`). `sayfa` sayı ise en az 1 (şema, her durumda). Uydurma eğitimi muafiyetindeki `Yok (…)` korunur.
- `sayfa` ya da `bolum` yer tutucu olamaz; `kaynak[].not` içinde `ekleyecek`, `eklenecek`, `yazılacak` kalamaz.
- `soru`, `aciklama` ya da `aciklama_sade` içinde `buyur…` ya da `hadis…` (`hadise` değil) geçip `hadis` alanı yoksa uyarı.
- `onay_tarihi` bugünden sonra olamaz.

### Uydurma eğitimi soruları

`uydurma-egitimi` etiketli soru `fidan` ya da `filiz` seviyesinde olamaz (her durumda hata). `docs/05` ve `hadis-kurallari` böyle bir soruda sözün açıkça uydurma olduğunun belirtilmesini ister; küçük yaşta uydurma sözü tanıtmak sözün kendisini öğretme riski taşır.

### Bozuk metin (her durumda hata)

Kurallar soru dosyalarına ve `content/kaynaklar.yaml` değerlerine uygulanır.

- **Yanlış kodlama:** `Ã Ä Å Ø Ù` ardından UTF-8 devam baytının Latin-1/Windows-1252 görünümü, `Â` ardından U+0080–00BF (`«Â»` hariç), `â€`. Meşru Türkçe (`Âdem`, `Â’mâ`) etkilenmez.
- **Görünmez karakter:** U+200B, U+202A–202E, U+2066–2069; U+FEFF sunum biçimi kuralıyla bildirilir.
- **ZWNJ/ZWJ (U+200C/D) ve LRM/RLM serbesttir:** Arapça bitişme ve karışık yönlü metinde meşrudur. Karşılaştırmalarda (yinelenen şık, aynı metin, benzerlik, ad) bütün görünmez karakterler yok sayılır; metin değiştirilmez.

U+FFFD; Arapça sunum biçimleri U+FB50–FDFF ve U+FE70–FEFF (metin içi U+FEFF dahil); taşıyıcı Arapça harfi olmayan hareke; NFC olmayan metin (`unorm_dart`, yalnız `icerik_cli`). İstisnalar: süslü ayraçlar ve saygı/kalıp bitişikleri U+FD3E–FD4F, U+FDF2, U+FDFA, U+FDFB, U+FDFD–FDFF. Vakıf işaretleri U+06D6–06DC boşluktan sonra da yazılabilir. NFC, şedde + üstün gibi sırayı da kurala bağlar (kanonik sıra: önce hareke, sonra şedde); görünüm aynıdır. Arapça klavyeler çoğunlukla şedde + üstün yazdığı için NFC hatası metnin yanlış olmadığını söyler ve kopyalanacak NFC hâlini gösterir; araç metni kendiliğinden değiştirmez.

### Aynı ve çelişen soru

İki onaylı kaydın soru metni aynıysa (Türkçe küçük harf; boşluk, noktalama, kesme işareti, düzeltme imi ve görünmez karakter farkı sayılmaz; `+`, `=` gibi simgeler sayılır) şıklara ve cevaba bakılmadan hata: `ayni-soru` (şıklar aynı) ya da `ayni-soru-metni`. Tek istisna gerekçeli `benzerlik_istisnasi`. Biri taslaksa uyarı. Diğer harfler katlanmaz (`oldu` ile `öldü` ayrıdır).

### Çok benzer soru

- Metin `normalizeForSearch` ile sadeleştirilir (Türkçe küçük harf, aksan katlama, noktalama atılır); her sözcüğün üçlü harf dizileri çıkarılır ve iki çoklu küme Dice oranıyla karşılaştırılır. Sözcük sırası sonucu etkilemez, ek farkı küçük kalır.
- İki soru **aynı sayıları**, **aynı doğru cevabı** taşıyor ve oran **≥ 0,70** ise çok benzerdir.
- Gerekçe: yalnız metin oranı yetmez. "Haftanın ilk günü…" / "…son günü…" 0,88, "Üçgenin kaç kenarı…" / "Karenin…" 0,82 çıkar ama cevapları farklıdır. Aynı cevaplı yeniden yazımlar 0,72–1,00 arasında kalır. Bugünkü 23 taslakta en yüksek oran 0,75'tir ve o çiftin cevabı farklıdır. Alıştırma soruları yalnız sayıyla ayrılır.
- Sınırı: eş anlamlıyla bütünüyle yeniden yazılan soru ve cevabı başka biçimde yazılan (`5` / `Beş`) kopya yakalanmaz; editör denetimi sürer.
- İki onaylı kayıtta metin eşiği aşıyor ve sayılar aynı, ama doğru cevap farklıysa uyarı (`benzer-soru-farkli-cevap`): çelişki olabilir, insan bakar. Kalıp sorular yanlış alarm verebilir.
- `benzerlik_istisnasi` hiçbir kayıtta olmayan bir kimliğe yazılmışsa uyarı.
- İki onaylı kayıt: hata (yayın engellenir). Biri taslak ya da inceleme: uyarı. Kasıtlı benzerlik: `benzerlik_istisnasi: [{id, gerekce}]`; iki kayıttan birine yazmak yeter.
- Metni ve şıkları aynı çift yalnız `ayni-soru` kuralıyla bildirilir.

### Yayın eşikleri

`build --release`; sayılar ve sayım kuralları `docs/04`. `--include-drafts` ile birlikte kullanılamaz. Karşılanmayan her koşul ayrı satırdır ve paket üretilmez. `build` ve `build --include-drafts` davranışı aynıdır.

### Manifest v2

ADR 0013 alanlarına ek: `manifestVersion: 2`, `trial`, `contentLocale` (`tr`), `topicCounts`, `difficultyCounts`, `approvedQuestionIds` (sıralı), `contentHash`, `sources` (`title`, `publisher`, `edition`, `license`, `attribution`; doğrulanmamış alan `null`). Onaylayanın adı pakete ve manifeste girmez. `manifestVersion` taşımayan eski manifest okunur.

**`contentHash`:** `content.db` satırlarının kanonik SHA-256 özeti. Bölümler sabit sırada: konular, takma adlar, sorular, soru kaynakları (eser alanları gömülü, satır kimliği yok), eserler, hadis ve ayet künyeleri, arama satırları. Her satır anahtarları sıralı JSON; satırlar bu metne göre sıralı. `pack_meta` girmez. Dosya düzeni ve SQLite sürümü özeti değiştirmez.

**`trial`:** deneme derlemesinin yapay paketi; `pack_meta`'ya `trial=true` de yazılır. `ContentPackInstaller` varsayılan olarak reddeder (`allowTrial: false`).

### verify-pack

`icerik_cli verify-pack <klasör|apk|aab>` hedefteki tek paketi bulur (hiç ya da birden çoksa hata), eski biçimi, `dev` ve `trial` paketini reddeder; dosya özetini ve `contentHash`'i yeniden hesaplar; kimlik kümesini manifest = veritabanı = `content/` onaylıları olarak karşılaştırır ve `content/`'ten üretilen beklenen paketle `contentHash`, `topicCounts`, `difficultyCounts`, `contentLocale`, `sources` alanlarını eşler. Zip okuyucu bağımlılıksızdır (stored ve deflate; ZIP64 yok).

Yayın eşiklerini (`docs/04`, Fidan sınırı dahil) de uygular: `build --release` ile aynı `releaseProblems` kuralı, sayımlar **paketin içindeki veritabanından**, eksik her kota ayrı satır. Kapatma bayrağı yoktur. Böylece düz `build` ile üretilmiş eksik ya da boş bir yayın paketi, `content/` ile birebir eşleşse de reddedilir.

**Deneme kipi:** `--deneme` çıktısı yayın kipindeki `verify-pack`'ten geçmez (hem `trial` hem eşikler). Ayrı kip `verify-pack --deneme`: paket `trial` işaretli olmalı ve içeriği `content/` onaylılarıyla değil yapay deneme paketiyle birebir eşleşmeli; yayın eşikleri uygulanmaz.

## Sonuçlar

- `content.db` şeması ve `contentSchemaVersion` değişmedi; yayın paketinin baytları aynı kaldı.
- v2 manifesti eski uygulama okuyamaz; uygulama ve paket birlikte dağıtılır. B4 indirilen paketlerinde sürüm uyumu yeniden düşünülmelidir.
- Özetler bütünlüğü ve depoyla eşleşmeyi gösterir, kaynağı kanıtlamaz (imza B4).
