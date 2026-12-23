# Mağaza hazırlığı (çevrimdışı sürüm)

> **Ekip/danışman tarafından kontrol edilecek.** Buradaki her belge taslaktır; hukuki görüş değildir. A7'de mağazaya hiçbir şey gönderilmez; gönderim B7'dedir.

## B7'de gönderimden önce kullanıcıdan gereken bilgiler

| Bilgi | Durum | Not |
|---|---|---|
| Geliştirici adı (mağazada görünen) | **bekleniyor** | |
| Destek e-postası | **bekleniyor** | Mağaza sayfası ve gizlilik politikası |
| Gizlilik politikasının yayım adresi | **bekleniyor** | Herkese açık, bölge kısıtlamasız, PDF olmayan, başkasının düzenleyemediği bir sayfa |
| Uygulama kimliği onayı | **bekleniyor** | Projede `org.ilimyolu.ilim_yolu`; ilk yüklemeden sonra değişmez |
| Play hesap türü ve oluşturulma tarihi | **bekleniyor** | 12 kişi × 14 gün kapalı test şartını belirler |
| Apple Developer hesabı | **bekleniyor** | |
| Anahtar yedeğine erişecek kişiler | **bekleniyor** | [`surum-ve-imza.md`](surum-ve-imza.md) |
| İkon ve açılış görünümü onayı | onaylandı (2026-12-22) | Seçenek A, turkuaz amblem |
| Danışman görüşü | **bekleniyor** | KVKK, Families, Kids, yaş derecelendirme |

## Belgeler

| Belge | İçerik |
|---|---|
| [`veri-envanteri.yaml`](veri-envanteri.yaml) | Makinece okunur veri envanteri; test: `packages/ilim_offline_data/test/data_inventory_test.dart` |
| [`gizlilik-politikasi-cevrimdisi.md`](gizlilik-politikasi-cevrimdisi.md) | Çevrimdışı sürüm gizlilik politikası (çevrimiçi sürümünki ayrı, B7) |
| [`data-safety-taslagi.md`](data-safety-taslagi.md) | Google Play Veri güvenliği |
| [`app-privacy-taslagi.md`](app-privacy-taslagi.md) | App Store App Privacy |
| [`magaza-metinleri.md`](magaza-metinleri.md) | Metinler (`metin/`), kategori, görsel varlık planı |
| [`surum-ve-imza.md`](surum-ve-imza.md) | Sürüm, imza, anahtar, SHA-256, yinelenecek testler |
| [ADR 0029](../adr/0029-karma-kitle-yas-derecelendirme-ve-kids.md) | Karma kitle, Families, derecelendirme, Kids |
| [Politika araştırması](../arastirma/2026-12-22-a7-magaza-politikalari.md) | Kurallar, URL ve okuma tarihi |
| [Bağımlılık raporu](../arastirma/a7-bagimlilik.md) | Formların Android ve Dart tarafı buna göre teyit edildi; iOS arşivi B7'de |

## Gönderimden önce bilinen açıklar

- Gizlilik politikası uygulama içinden tam metin ya da bağlantıyla erişilebilir değil (yalnız özet).
- Onaylı içerik yok; soru sayısı, konu listesi ve ekran görüntüleri buna bağlı.
- iOS'taki yedek dışlama ve gizlilik manifestleri doğrulanmadı (B7).
- Politika kuralları ve görsel boyutları gönderim tarihinde yeniden okunur.
