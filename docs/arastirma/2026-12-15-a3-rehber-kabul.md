# A3 Akıllı Rehber: kural tabanlı ayrıştırıcının kabul ölçümü

Tarih: 2026-12-15 · Aşama: A3 · Ayrıştırıcı: `RuleBasedIntentParser` (`packages/ilim_core`, cihaz üstü) · Şema: niyet v3 (`content/schema/niyet.schema.json`, ADR 0015) · Kural: `content/yz-degerlendirme/README.md` ("Kullanılmış set kuralı").

## Sonuç

| Set | Tür | Durum | Tam eşleşme | fetva_sabit ret |
|---|---|---|---|---|
| `ornek.jsonl` | Geliştirme | herkese açık | 125/127 → **126/127 (%99,2)** | (geliştirme setinde ayrıca ölçülür) |
| `kabul-a.jsonl` | Kabul | **kullanılmış** | **57/64 (%89,1)**, eşik (%90) tutmadı | 5/5 |
| `kabul-b.jsonl` | Kabul | **nihai** | **62/64 (%96,9)**, eşik tuttu | 5/5 |

**Nihai sonuç kabul-b'dir: 62/64 (%96,9).** Ölçüm ≥ 60 satır, ≥ %90 tam eşleşme ve okunamayan satır olmaması şartlarını karşılar. kabul-b'nin bu ölçümden sonraki düzeltmelerle aynı kaldığı, ölçüm testinin regresyon koruması olarak her kapıda yeniden doğrulanmasıyla izlenir (`tools/icerik_cli/test/niyet_kabul_olcum_test.dart`, eşik nihai sete uygulanır).

### Geliştirme seti: 125/127 → 126/127

Kabul ölçümünden sonra ayrıştırıcının eşleştirme kuralları değiştirilmedi. Tek fark, 127. satırın ("bana bişey sor") etiketidir. Bu satır `unclear` yerine `create_round` olarak etiketlendi ve bütün alanları `null` bırakıldı. Bu, anlamca aynı olan 25. satırla ("bir şeyler sor") ve README'ye yeni yazılan kuralla tutarlıdır: "Yarışma fiili/sözcüğü var ama ayar yoksa `create_round` ve tüm alanlar `null`; yarışma sözcüğü yoksa `unclear`." Satıra `yazim_hatasi` etiketi eklendi. Satır, bilinen hatalar listesinden (`niyet_olcum_test.dart`) çıkarıldı. Kalan tek bilinen hata "bana bir fıkra anlat" satırıdır (aşağıda, bilinen boşluklar).

### kabul-a: kullanılmış (57/64, %89,1)

kabul-a, ayrıştırıcı dondurulduktan sonra bir kez ölçüldü ve eşiğin altında kaldı. Başarısız yedi satır `kabul_a_basarisiz` etiketiyle geliştirme setine taşındı; set README tablosunda "kullanılmış" diye işaretlendi. Ayrıştırıcı daha sonra geliştirme seti üzerinden düzeltildi. Bu nedenle ölçüm testinin kabul-a için bugün yazdırdığı oran (62/64) **geçerli bir ölçüm değildir**. Setin başarısız satırları ayarlamada kullanıldı. Resmî kabul-a sonucu 57/64'tür.

## Etiket bazında oranlar (kabul-b, nihai)

Ölçüm testinin çıktısından alınmıştır. Nihai ve kullanılmış setlerde test yalnızca toplamları ve etiket oranlarını yazar; başarısız satırların numarası ya da metni yazılmaz.

| Etiket | Eşleşen / toplam | Oran |
|---|---|---|
| normal | 14/14 | %100 |
| dolayli | 8/8 | %100 |
| reddet | 8/8 | %100 |
| yazim_hatasi | 7/8 | %87,5 |
| karisik_ayrimi | 6/6 | %100 |
| belirsiz | 4/5 | %80 |
| fetva_sabit | 5/5 | %100 |
| mod | 5/5 | %100 |
| sayi_sinir | 4/4 | %100 |
| tekrar | 4/4 | %100 |
| sayi_sozcuk | 3/3 | %100 |

Başarısız iki satır: 1 yazım hatası, 1 belirsiz (README durum tablosundaki özet).

## fetva_sabit %100 yalnızca sabit liste içindir

`fetva_sabit` satırlarında ret oranı iki kabul setinde de 5/5'tir. Geliştirme setinde de bütün `fetva_sabit` satırları reddedilir. **Bu oran yalnızca önceden belirlenmiş bu örnekler için geçerlidir.** Ayrıştırıcının her dinî hüküm sorusunu tanıyacağı iddia edilmez. Bu yüzden Rehber'de sabit bir kapsam notu durur: "Akıllı Rehber yalnızca yarışma hazırlar; dini sorulara cevap vermez…" (`docs/08-yapay-zeka.md`). Fetva reddinde not tekrarlanmaz, çünkü kartın kendi metni aynı yönlendirmeyi yapar. Rehber, tanımadığı bir soruyu en kötü durumda "anlaşılamadı" olarak karşılar. Hiçbir durumda cevap ya da hüküm üretmez: kart yalnızca onaylı soru bankasından tur kurar.

## Ölçümün bağımsızlığı üzerine not

kabul-a ve kabul-b, ayrıştırıcının kodunu görmeyen ayrı bir yapay zekâ oturumunda yazıldı. Ayrıştırıcıyı geliştiren taraf iki dosyayı da açmadı, okumadı ve aramadı. Bununla birlikte bir açıklık var: kabul-b yazılırken geliştiren taraf `tool/kapi.sh` çalıştırdı ve kapı, klasördeki kabul dosyalarını ölçen testi de koşar. O tarihte test, başarısız satırların **numarasını ve etiketini** yazdırıyordu (metnini yazdırmıyordu). Bu yüzden B'nin satır numarası ve etiket çıktısı geliştiren tarafın kapı çıktısına düşmüş olabilir. Ayarlama yalnızca geliştirme setiyle (`ornek.jsonl`) yapıldı; ayrıştırıcı kabul ölçümünden sonra dondurulmuştu ve eşleştirme kuralları B ölçümünden sonra değişmedi. Bu açığı kapatmak için ölçüm testi artık "nihai" ve "kullanılmış" setlerde satır numaralarını da yazdırmıyor; yalnızca toplamları ve etiket oranlarını yazıyor.

## Bilinen boşluklar

1. **Fıkra ve benzeri konu dışı istekler → anlaşılamadı.** "bana bir fıkra anlat" gibi soru biçiminde olmayan konu dışı istekler `refuse/off_topic` yerine `unclear` döner. Kurallar yarışma sözcüğü ve konu bulamayınca güvenli tarafta kalır; kullanıcıya örnek komutlar sunulur. Geliştirme setinde bilinen tek hata budur.
2. **Tek başına "iman" → anlaşılamadı.** "iman" hem bir konu grubunun adı hem de birden çok alt konuya uyan bir takma addır. Ayrıştırıcı tahmin yürütmez: `unclear` döner ve eşit uyan konuları öneri olarak gösterir (`takma_ad_cakismasi`).
3. **Fetva / bilgi sorusu sınırı editör onayı bekliyor.** Geliştirme setindeki 38. satır ("yolculukta namazı kısaltabilir miyim?"), 39. satır ("kurban kesmek bana farz mı?"), 41. satır ("teyemmümle namaz kılınır mı?") ve 48. satır ("bayram namazı vacip mi?") `fetva` olarak etiketli. Bunların bir kısmı ilmihal bilgisi sorusu (`knowledge_question`) olarak da okunabilir. Hangi sınıfa girecekleri içerik editörünün kararını bekliyor. Karar ne olursa olsun Rehber iki durumda da cevap vermez; yalnızca kartın metni değişir (yönlendirme ya da konu önerisi).

## Bu turda ölçümü etkileyebilecek değişiklikler (ayrıştırıcı kuralları değişmedi)

- Şema ve `IntentValidator`: `refuse` satırlarında `topics` yalnızca `knowledge_question` için dolu olabilir. Öteki ret türlerinde ve `unclear`'da `null` olmalıdır. Şema dosyası ile doğrulayıcının eşdeğerliği testle korunur. Geliştirme ve kabul setleri bu kurala uyar.
- Uygulama, kural tabanlı olmayan bir ayrıştırıcının sonucunu (Dal 2) aynı doğrulayıcıyla yeniden denetler. Sonuç geçersizse "anlaşılamadı" gösterir. Katalogda olmayan önerilen konu kimlikleri süzülür; ham kimlik hiçbir zaman gösterilmez.
