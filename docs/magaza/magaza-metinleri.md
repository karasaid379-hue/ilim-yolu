# Mağaza metinleri, kategori ve görsel varlık planı · TASLAK

> **Ekip/danışman tarafından kontrol edilecek.** Hiçbiri gönderilmedi. Okuma tarihi: 2026-12-22.

Metinler tek kaynakta, `metin/` altında durur. Sınır denetimi: `bash tool/magaza_metin_kontrol.sh` (öz test: `bash tool/test/magaza_metin_kontrol_test.sh`).

## Google Play

| Alan | Dosya | Sınır | Bugün |
|---|---|---|---|
| Uygulama adı | [`metin/play/ad.txt`](metin/play/ad.txt) | 30 karakter | 26 |
| Kısa açıklama | [`metin/play/kisa-aciklama.txt`](metin/play/kisa-aciklama.txt) | 80 karakter | 75 |
| Uzun açıklama | [`metin/play/uzun-aciklama.txt`](metin/play/uzun-aciklama.txt) | 4.000 karakter | 1.144 |

Sınır kaynağı: https://support.google.com/googleplay/android-developer/answer/9859152?hl=en · resmî

## App Store

| Alan | Dosya | Sınır | Bugün |
|---|---|---|---|
| Ad | [`metin/appstore/ad.txt`](metin/appstore/ad.txt) | 30 karakter | 9 |
| Alt başlık | [`metin/appstore/alt-baslik.txt`](metin/appstore/alt-baslik.txt) | 30 karakter | 27 |
| Açıklama | [`metin/appstore/aciklama.txt`](metin/appstore/aciklama.txt) | 4.000 karakter | 1.144 |
| Anahtar kelimeler | [`metin/appstore/anahtar-kelimeler.txt`](metin/appstore/anahtar-kelimeler.txt) | **100 bayt** | 78 bayt (76 karakter) |
| Tanıtım metni | [`metin/appstore/tanitim.txt`](metin/appstore/tanitim.txt) | 170 karakter | 117 |

Sınır kaynakları: https://developer.apple.com/help/app-store-connect/reference/app-information/app-information (ad, alt başlık) · https://developer.apple.com/help/app-store-connect/reference/app-information/platform-version-information (açıklama, anahtar kelime, tanıtım) · resmî

## Metin kuralları

- **Soru sayısı yazılmaz: onaylı içerik gelince yazılacak.** Bugün onaylı soru yok.
- Konu listesi, yayın paketinde onaylı sorusu olan gruplarla eşleştirilir (B7).
- "En iyi" gibi doğrulanamaz iddia; Diyanet ya da başka bir kurumun onayı izlenimi; henüz olmayan ya da cihazda doğrulanmamış özellik (çevrimiçi sıralama, yapay zekâ, ses efektleri, sesli okuma) yazılmaz. Sesli okuma cihaz testinden (B7) sonra eklenebilir.
- App Store metni, Kids Category seçilmedikçe ana kitlenin çocuklar olduğunu ima etmez (Yönerge 2.3.8; [ADR 0029](../adr/0029-karma-kitle-yas-derecelendirme-ve-kids.md)).
- "Risale-i Nur" konu adı olarak geçer; alıntı yapılacak içeriğin izni yayın öncesi ayrıca doğrulanır (`content/kaynaklar.yaml`).

## Kategori önerisi

| Mağaza | Öneri | Not |
|---|---|---|
| Google Play | Uygulama · **Eğitim** | Seçenek: Oyun · Bilgi yarışması (Trivia). Konsoldaki güncel liste B7'de okunur |
| App Store | Birincil **Eğitim**; ikincil boş | İkincil Oyunlar (Trivia) seçilirse uygulama oyun süre sınırlarına da girer |

Kaynaklar: https://support.google.com/googleplay/android-developer/answer/9859673?hl=en · https://developer.apple.com/app-store/categories/ · resmî

## Görsel varlık planı

### Google Play

| Varlık | Şart | Plan |
|---|---|---|
| İkon | 512×512, 32 bit PNG (alfa), en çok 1.024 KB | Onaylı uygulama ikonundan |
| Öne çıkan görsel | 1.024×500, JPEG ya da 24 bit PNG (alfasız); zorunlu | Uygulama adı ve ikon öğesi; dinî tasvir ve ayet süsü yok |
| Telefon ekran görüntüsü | 2–8 adet, PNG/JPEG, her biri en çok 8 MB, kenarlar 320–3.840 px | 6 adet, 1.080×1.920 (9:16) |
| Tablet (7 ve 10 inç) | Büyük ekran için en az 4 adet, 1.080–7.680 px, 9:16 ya da 16:9 | 4'er adet |
| Alternatif metin | Her görsele | Yazılacak |

Kaynak: https://support.google.com/googleplay/android-developer/answer/9866151?hl=en · resmî

### App Store

| Varlık | Şart | Plan |
|---|---|---|
| iPhone (Dynamic Island, orta boy) | Zorunlu; 1–10 adet; 1179×2556 ya da 1206×2622 | 6 adet, 1206×2622 |
| iPhone (büyük boy) | 1260×2736, 1290×2796 ya da 1320×2868 | İsteğe bağlı; 6 adet, 1320×2868 |
| iPad 13 inç | Uygulama iPad'de çalışıyorsa zorunlu (projede iPad açık); 2064×2752 ya da 2048×2732 | 4 adet, 2064×2752 |
| Biçim | `.png`, `.jpg`, `.jpeg`; alfa/saydamlık yok | |
| Uygulama ikonu | Derlemeyle gelir; mağaza boyutu bu okumada **doğrulanmadı** | Projede 1024×1024 dosyası var |

Kaynak: https://developer.apple.com/help/app-store-connect/reference/app-information/screenshot-specifications · resmî. Aynı sayfa, iOS 27.1 SDK ve üzeri için Nisan 2027'den itibaren iPhone Duo görüntüsü de isteneceğini yazıyor; gönderim tarihinde yeniden okunur.

### Ekran görüntüsü senaryosu

1. Ana ekran (Başlat ve Akıllı Rehber çubuğu)
2. Soru ekranı (süre barı)
3. Sonuç ekranı
4. Yarışma ayarları
5. Rozetler ya da "Bu cihaz" sıralaması
6. Üç temadan bir örnek

Kurallar: gerçek uygulama ekranı; gerçek kişi adı yerine uydurma profil adı; **onaylı olmayan (taslak) soru görüntüye girmez**, bu yüzden görüntüler onaylı içerikle yayın derlemesinden alınır; geliştirme paketi şeridi görünmez; golden görüntüleri mağazada kullanılmaz (sahte veri ve test yazı ölçüsü).
