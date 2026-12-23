# Hadis rehberi (editörler ve geliştiriciler için)

Bu rehber içerik ekibinin doğru çalışması için bir başlangıç noktasıdır; dini hüküm bildirmez. Her hadis kaydı ehil bir editör tarafından asıl kaynaktan doğrulanmalıdır. Uzman doğrulaması: TDV İslâm Ansiklopedisi ilgili maddeleri (Sahih, Hasen, Zayıf, Mevzû, Kütüb-i Sitte) ve hadis usulü kitapları.

## 1. Temel kavramlar

| Kavram | Kısa tanım |
|---|---|
| Sahih | Adalet ve zabt sahibi râvilerin kesintisiz (muttasıl) bir senedle rivayet ettiği, şâz ve illetli olmayan hadis (İbnü's-Salâh'ın tanımı esas alınır). |
| Hasen | Sahihin şartlarını taşıyan, ancak râvilerinden birinin zabtı (hıfzı) sahihteki kadar güçlü olmayan hadis. |
| Zayıf | Makbul (sahih veya hasen) hadis şartlarından birini taşımayan hadis. |
| Mevzû | Uydurma; Peygamberimize nispet edilen asılsız söz. Hadis olarak kullanılamaz. |
| Kudsî hadis | Manası Allah'a, lafzı Peygamberimize ait olan hadis. |
| Künye | Hadisin hangi eserde, hangi kitap/bab ve numarada geçtiği bilgisi. |

## 2. Başlıca eserler

**Kütüb-i Sitte:** Buhârî (ö. 256/870), Müslim (ö. 261/875), Ebû Dâvûd (ö. 275/889), Tirmizî (ö. 279/892), Nesâî (ö. 303/915), İbn Mâce (ö. 273/887). Bazı âlimler İbn Mâce yerine Dârimî'nin Sünen'ini veya İmam Mâlik'in Muvatta'ını sayar.

Diğer: Nevevî'nin **Riyâzü's-Sâlihîn** ve **Kırk Hadis**'i; Diyanet İşleri Başkanlığı'nın 7 ciltlik **Hadislerle İslam** eseri (çevrimiçi sürümü: hadislerleislam.diyanet.gov.tr).

## 3. Künye yazımı

Uygulamada iki numaralandırma karışmasın diye `numara` alanında hangisinin kullanıldığı yazılır:

```yaml
hadis:
  eser: "Sahîh-i Müslim"
  numara: "2699"
  numaralandirma: "sunnah.com"           # veya: "Türkçe baskı: Zikir 38"
  derece: "sahih"
  degerlendiren: "Müslim (Sahîh'e almıştır)"
  tercume_kaynagi: "Diyanet, Hadislerle İslam"   # Türkçe metnin alındığı yer
```

## 4. Örnek künyeler (taslak; editör doğrulayacak)

Aşağıdakiler araştırma sırasında sunnah.com numaralandırmasıyla bulunmuş künyelerdir. Türkçe metin bu dosyada **verilmemiştir**; metin, onaylı tercümeden alınacaktır.

| Konu özeti | Künye (sunnah.com) | Derece |
|---|---|---|
| Ameller niyetlere göredir | Buhârî 1; Müslim 1907 | Sahih |
| Müslüman, diğer Müslümanların elinden ve dilinden emin olduğu kişidir | Buhârî 10 | Sahih |
| Kendisi için istediğini kardeşi için istemedikçe (tam) iman etmiş olmaz | Buhârî 13; Müslim 45 | Sahih |
| Kolaylaştırınız, zorlaştırmayınız; müjdeleyiniz, nefret ettirmeyiniz | Buhârî 69 | Sahih |
| Temizlik imanın yarısıdır | Müslim 223 | Sahih |
| İlim yolu, cennete giden yolu kolaylaştırır (uygulamanın adı) | Müslim 2699 | Sahih |
| Kardeşine tebessüm etmen sadakadır | Tirmizî 1956 | Hasen (Tirmizî: "hasen garîb") |
| Her iyilik sadakadır | Buhârî 6021; Tirmizî 1970 | Sahih |

## 5. Hadis olarak kullanılmayacak sözler (örnekler)

| Söz | Değerlendirme |
|---|---|
| "Vatan sevgisi imandandır" | Hadis olarak sabit değildir: âlimlerin bir kısmı zayıf, bir kısmı mevzû saymıştır; manasının doğru olduğunu söyleyenler de vardır (Aclûnî, Keşfü'l-hafâ, no. 1102). Hadis diye kullanılmaz. |
| "İlim Çin'de de olsa gidip alınız" | Zayıf; bazı âlimler (ör. İbnü'l-Cevzî) uydurma saymıştır. |
| "Patlıcan her derde devadır" | Mevzû. |

## 6. Şüpheli bir sözü kontrol adımları

1. Sözün geçtiği asıl eseri ve numarayı bul (yalnızca ikincil kitaptan veya internetten alıntıya güvenme).
2. Derecesini, tanınmış bir değerlendirmeden yaz (eserin müellifi, sonraki hadis âlimleri).
3. Mevzû işaretlerine bak: Kur'an'a, sahih sünnete veya akla açıkça aykırılık; küçük bir amele aşırı sevap veya küçük bir hataya aşırı ceza vaadi; dil bozukluğu; belirli tarih ve şehir adlarıyla gelecekten haber verme.
4. Bilinen uydurma listelerinde ve TDV İslâm Ansiklopedisi'nde ara.
5. Hâlâ emin değilsen soruyu **ekleme**; editör notuna yaz.

Okuma önerisi (editörler için): Bediüzzaman'ın Sözler'indeki Yirmi Dördüncü Söz, Üçüncü Dal; hadisleri anlamaya dair on iki esas.

## 7. Veri kaynakları ve lisans

| Kaynak | Ne sağlar | Lisans/koşul |
|---|---|---|
| HadeethEnc | Çok dilli (Türkçe dahil) seçme hadisler, açıklamalar; Excel/CSV/SQLite ve API | Kullanım koşullarına uy: sürüm numarasını ve kaynak bilgisini koru |
| fawazahmed0/hadith-api | Birçok dilde hadis koleksiyonları ve dereceler (JSON) | Unlicense; çevirilerin kaynağını yine de kayda yaz |
| sunnah.com API | Arapça/İngilizce metin ve numaralandırma | API anahtarı gerekir; anahtar yalnızca sunucuda/araçta |
| Diyanet "Hadislerle İslam", TDV yayınları | Türkçe tercüme ve şerh | Telifli: toplu kopyalama yok, kısa alıntı + kaynak |

Bu kaynaklardan otomatik içe aktarılan her kayıt `durum: taslak` olarak girer.
