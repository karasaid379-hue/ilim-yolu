# App Store "App Privacy" taslağı · çevrimdışı sürüm

> **Ekip/danışman tarafından kontrol edilecek.** Hukuki görüş değildir. iOS derlemesi ve doğrulaması B7'dedir; bu taslak iOS'ta henüz doğrulanmadı.

## Dayanak

- Apple'a göre "toplama", verinin cihaz dışına, isteği anlık karşılamak için gerekenden uzun süre erişilebilecek biçimde iletilmesidir. Üçüncü taraf kodunun topladıkları da bildirilir. https://developer.apple.com/app-store/app-privacy-details/ · okuma 2026-12-22 · resmî
- Envanter: [`veri-envanteri.yaml`](veri-envanteri.yaml).
- Bağımlılık raporu ve iOS SDK tablosu: [`docs/arastirma/a7-bagimlilik.md`](../arastirma/a7-bagimlilik.md). Android ve Dart tarafı rapora göre teyit edildi (2026-12-22): veri toplayan bileşen görülmedi. **iOS pod'ları ve arşivdeki gizlilik raporu B7'de teyit edilecek.**

## Yanıtlar

| Soru | Taslak yanıt | Dayanak |
|---|---|---|
| Siz ya da üçüncü taraf ortaklarınız uygulamadan veri topluyor mu? | **Hayır ("Data Not Collected")** | Envanter: bütün satırlarda dışarı aktarım yok; reklam, analitik, çökme SDK'sı yok (`tool/sinir_kontrol.sh`). Üçüncü taraf kod: rapor veri toplayan bileşen bulmadı; iOS arşivi B7'de. Sesli okuma metni cihazın kendi motoruna verilir, motorun davranışı doğrulanamadı **[DANIŞMAN]** |
| İzleme (tracking) | Hayır; App Tracking Transparency istemi yok | Reklam kimliği okunmuyor |
| Gizlilik politikası adresi | **bekleniyor** | Zorunlu (Yönerge 5.1.1(i)); uygulama içinden de erişilebilmeli |
| Kullanıcı gizlilik seçenekleri adresi | Boş (isteğe bağlı alan) | Sunucuda veri yok |

## iOS'a özgü açık noktalar (B7)

- iOS'ta Android'deki gibi ağı kapatan bir izin yoktur; "veri toplanmıyor" yanıtı koda ve bağımlılık denetimine dayanır. IPA incelemesi B7'de.
- `flutter_soloud`, ağdan ses yükleyen bir işlev için `http` paketini getirir; uygulama yalnız paket içi sesleri yükler (ADR 0018).
- Gizlilik manifesti (`PrivacyInfo.xcprivacy`), SDK manifestleri ve imzaları, birleşik gizlilik raporu.
- Verinin iCloud yedeğinden hariç tutulmasının cihazda doğrulanması (`AppDelegate.swift`).
- Kids Category kararı: [ADR 0029](../adr/0029-karma-kitle-yas-derecelendirme-ve-kids.md).

## Yanıtı değiştirecek durumlar

Data Safety taslağındakiyle aynı: ağ kullanımı, yeni SDK, gönderim, çevrimiçi özellik, yapay zekâ, paylaşma ya da dışa aktarma.
