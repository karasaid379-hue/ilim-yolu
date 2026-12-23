# "Neden?" sade açıklama onay defteri

`defter.jsonl`, `content/sorular/*.yaml` içindeki her `aciklama_sade` alanının editör onay kaydıdır (B5 görev 48). Dosyayı **yalnız** "Neden?" editör aracı yazar; elle düzenlenmez:

```bash
cd backend/ilim_server
dart run bin/neden_araci.dart taslak --soru <id> --hassas-ac   # sahte sağlayıcıyla taslak + yan yana HTML rapor (YAML'a yazmaz)
GEMINI_API_KEY=<anahtar> dart run bin/neden_araci.dart taslak --soru <id> --hassas-ac --saglayici gemini --katman ucretsiz   # ya da --katman ucretli; yalnız alıntısız açıklamada
dart run bin/neden_araci.dart onayla --taslak ../../build/neden/<id>.taslak.json
dart run bin/neden_araci.dart duzeltme --soru <id> --metin <dosya>
dart run bin/neden_araci.dart iptal --soru <id>
dart run bin/neden_araci.dart denetle                       # zincir + içerik tutarlılığı
```

## Kurallar

- **Salt ekleme.** Her satır bir kayıttır; kayıt silinmez ve değiştirilmez. Her kayıt önceki kaydın özetini (`onceki_ozet`) ve kendi özetini (`ozet`, SHA-256) taşır. Satır değişir, silinir ya da yer değiştirirse zincir kırılır ve araç yeni kayıt eklemez.
- **Kayıt türleri:** `onay` (ilk sürüm), `duzeltme` (geçerli kaydı geçersiz kılar, yeni sürümü onaylar; gerekçeli), `iptal` (geçerli kaydı iptal eder, sade metin içerikten kaldırılır; gerekçeli).
- **Tutarlılık:** içerikteki her `aciklama_sade` için defterdeki son geçerli kayıt `onay` ya da `duzeltme` olmalı; sade metnin ve onaylı açıklamanın özeti ve soru sürümü (`surum` ↔ kayıttaki `soru_surum`) kayıttakilerle eşleşmelidir. Soru onaydan sonra yeniden gözden geçirilip `surum` artırılırsa denetim `surum-degisti` verir; sade açıklama `duzeltme` ile (yeni sürüme göre üretilmiş taslak ya da editör metniyle) yeniden onaylanır. `duzeltme --taslak` da taslaktaki `soru_surum` güncel sürüm değilse reddeder. İptal edilmiş ya da düzeltmeyle geçersiz kılınmış sürüm YAML'da kalırsa denetim kırılır. Test: `backend/ilim_server/test/unit/neden/approval_ledger_test.dart` ("depodaki defter ve içerik tutarlı").
- Kayıt metin taşımaz: soru kimliği ve sürümü, özetler, editör adı (ve hassas sorularda ikinci onaylayan), gerekçe, model, istem sürümü, tarih.
- Araç yalnız `durum: onayli` sorularda taslak üretir ve onay verir. **Her soru hassastır** (yönetici kararı 2026-12-19): içeriğin tamamı dinî olduğu için bütün konu gruplarında model taslağı varsayılan kapalıdır (`--hassas-ac` ile açılır) ve onay, düzeltme ya da iptalde farklı bir kişinin ikinci onayı gerekir.
- **Etkileşimsiz onay yoktur:** onay, düzeltme ve iptal etkileşimli terminalde editör adını ve soru kimliğini elle yazmayı ister.
- Otomatik denetim (yeni sayı, yeni özel ad, hüküm terimi, korunan bölümler, 240 karakter) **güvence değildir**; editör sade metni onaylı açıklama ve kaynağıyla karşılaştırarak onaylar.
- **Denetim hatası sert kuraldır:** hata (ör. korunan bölüm eksik ya da 240 karakter aşımı) varsa onay verilmez ve editör bunu geçemez. Korunan bölümler birebir kalmak zorunda olduğundan 240 karaktere sığmayan açıklamalarda **sadeleştirme yapılmaz; mevcut onaylı açıklama kalır** (`aciklama_sade` yazılmaz).
- **Sağlayıcı ve lisans (kullanıcı kararı 2026-12-20):** varsayılan sağlayıcı sahtedir (`--saglayici fake`, açıklamayı aynen döndürür; ağ yok). Gerçek sağlayıcıya (`--saglayici gemini`) **yalnız projenin kendi yazdığı açıklama metni** gider; soru metni, şıklar ve kaynak bilgisi gitmez.
  - **Alıntı ve Arapça gitmez.** Açıklamada alıntı (tırnak içinde meal, hadis tercümesi ya da eser alıntısı: `"…"`, `“…”`, `„…“`, `«…»`, `‹…›`, `‘…’` içinde en az bir sözcük) ya da Arapça harf (U+0600–06FF, U+0750–077F, U+08A0–08FF, U+FB50–FDFF, U+FE70–FEFF) varsa o açıklama için model taslağı istenmez: araç sağlayıcıyı kurmadan ve çağırmadan durur, "Bu açıklama alıntı içeriyor; model taslağı istenmez, elle sadeleştir." der ve **2** (atlandı; hata değil, taslak yok) koduyla çıkar. Kural iki katmanda da geçerlidir; `--hassas-ac` bunu aşamaz. Türkçe kesme işareti (`Allah'ın`, `Kur'an`, `Peygamber’in`) alıntı sayılmaz. Gerekçe: kaynak metinler (Diyanet, TDV …) telif kapsamındadır; bunları bir YZ sağlayıcısına göndermek için lisans yoktur. Algılama kalıp tabanlıdır (`backend/ilim_server/lib/src/neden/quotation_guard.dart`); tırnaksız yazılmış alıntıyı yakalamaz, bu yüzden açıklamada kaynaktan alıntı her zaman tırnak içinde yazılır.
  - **Elle sadeleştirme:** alıntılı açıklamada taslağı ağsız sahte sağlayıcıyla üret (açıklamayı aynen döndürür), taslak dosyasındaki `aciklama_sade` alanını elle düzenle ve `onayla` ile onayla. Tırnak içi ve Arapça bölümler birebir kalır (otomatik denetim).
  - **Katman beyanı zorunlu:** gerçek sağlayıcı `--katman ucretsiz` ya da `--katman ucretli` ister; varsayılan yoktur, katmansız çağrı reddedilir. Katmanı araç doğrulayamaz; editörün beyanıdır. **Ücretsiz katman alıntısız açıklamada serbesttir:** ücretsiz katmanda Google gönderilen metni ürünlerini geliştirmek için (eğitim dahil) kullanabilir ve insan inceleyebilir. Gönderilen metin kendi yazdığımız, kişisel veri içermeyen ve uygulamada zaten yayımlanacak açıklama olduğu için bu kabul edildi. Ücretli katman davranışı aynıdır.
  - Anahtar yalnız bu araç için `GEMINI_API_KEY` ortam değişkeniyle verilir; depoya, `.env` dosyasına ya da koda yazılmaz (sunucu kendi anahtarını `passwords.yaml` üzerinden okur).
  - Onay adımları bu karardan etkilenmez: insan onayı, ikinci onay, hassas soru kuralı, defter, otomatik denetim ve etkileşimsiz onay yasağı aynen geçerlidir.
- Bu klasör içerik paketine girmez; `icerik_cli` yalnız `sorular/` ve `yz-degerlendirme/` klasörlerini okur.

## YAML yazımı yarıda kalırsa (kurtarma)

Araç önce yeni YAML'ı bellekte hazırlayıp doğrular, sonra deftere kaydı ekler, **en son** soru dosyasını atomik olarak (geçici dosya + yeniden adlandırma) yazar. Defter yazıldıktan sonra YAML yazımı düşerse (disk dolu, dosya kilitli, kesinti) defterde kayıt vardır ama içerik eski hâlindedir. `denetle` bunu yakalar: `onay` sonrası `icerikte-yok`, `duzeltme` sonrası `iptal-edilmis-surum` (eski sürüm YAML'da kaldı), `iptal` sonrası `iptal-edilmis-surum` (sade metin YAML'da kaldı). Kurtarma:

1. **Defter satırı henüz commit edilmediyse (önerilen):** `git checkout -- content/aciklama-onaylari/defter.jsonl` ile son satırı geri al, `denetle` ile zincirin geçerli olduğunu doğrula ve komutu yeniden çalıştır. Defter salt eklemeli olduğundan commit edilmemiş son satırı git ile geri almak zinciri bozmaz; commit edilmiş bir satır geri alınmaz.
2. **Satır commit edildiyse:** defter değiştirilmez. YAML'ı kayda uydur: `onay`/`duzeltme` için onaylanan metni (taslak dosyasındaki `aciklama_sade` ya da `--metin` dosyası) birebir `aciklama_sade` alanına yaz; `iptal` için `aciklama_sade` alanını sil. `denetle` özetleri karşılaştırır; metin bir harf bile farklıysa `ozet-uyusmuyor` verir. Sonra iki değişikliği aynı commit'te gönder.

## Sınırlar

- **Zincir imzasızdır.** Özet zinciri yanlışlıkla yapılan düzenlemeyi, satır silmeyi ve sıra değişikliğini yakalar; ama dosyaya yazabilen biri bütün zinciri baştan hesaplayıp yeniden yazabilir. Asıl koruma **git geçmişidir**: defter yalnız eklenen satırlarla değişmeli, inceleme (PR) bunu görmeli ve geçmiş yeniden yazılmamalıdır (korumalı dal).
- **İkinci onaylayanın adı doğrulanmaz.** Araç yalnız editörden farklı bir ad yazıldığını denetler; kişinin gerçekten o olduğunu kanıtlamaz (imza ya da kimlik doğrulaması yok). İkinci onay, PR incelemesinde o kişinin onayıyla birlikte geçerlidir.
