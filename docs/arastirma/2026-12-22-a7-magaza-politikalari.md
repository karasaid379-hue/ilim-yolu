# A7 mağaza politikaları (okuma tarihi: 2026-12-22)

Bu belge hukuki görüş değildir; ekip/danışman tarafından kontrol edilecek. Tarihler ve kurallar değişebilir; gönderimden önce (B7) resmî sayfalar yeniden okunur.

**Kaynak türü:** *resmî* = platformun kendi sayfası ya da blogu; *ikincil* = üçüncü taraf yayın. İkincil kaynaktaki bilgi kesin kabul edilmez.

## 1. Google Play: hedef API

- 31.08.2026'dan beri yeni uygulama ve güncellemeler API 36 hedefler; mevcut uygulamaların yeni kullanıcılara görünmesi için API 35 ve üzeri gerekir; uzatma 01.11.2026'ya kadardı.
  - https://support.google.com/googleplay/android-developer/answer/11926878?hl=en · okuma 2026-12-22 · resmî

## 2. 16 KB sayfa boyutu

- API 35 ve üzerini hedefleyen bütün uygulamalar 64 bit cihazlarda 16 KB sayfayı desteklemeli; 01.02.2027'den itibaren desteklemeyen güncelleme yayımlanamaz.
- Denetim: LOAD hizalaması 2**14 (`arm64-v8a`, `x86_64`), RELRO, `zipalign -v -c -P 16 4` (Build-Tools 35 ve üzeri), AAB için `bundletool dump config` → `PAGE_ALIGNMENT_16K`, `adb shell getconf PAGE_SIZE` = 16384.
- Uyumluluk modu uyumsuz uygulamayı çalıştırabilir; kapatmak için `setprop bionic.linker.16kb.app_compat.enabled false` ve `setprop pm.16kb.app_compat.disabled true`. Manifestteki `android:pageSizeCompat` uyarıyı gizler.
- Fiziksel cihazda 16 KB geliştirici seçeneği: Pixel 8, 8 Pro, 8a, 9 serisi, 9a.
  - https://developer.android.com/guide/practices/page-sizes · okuma 2026-12-22 · resmî
- Samsung Remote Test Lab 16 KB testi için anılıyor. **Cihaz listesi ve ücret doğrulanamadı.**
  - https://developer.samsung.com/remote-test-lab/blog/en/2025/07/07/optimize-your-applications-for-16-kb-page-size-compatibility-using-samsungs-remote-test-lab · okuma 2026-12-22 · resmî (Samsung geliştirici blogu)

## 3. Android emülatörü

- ARM imajları Intel/AMD işlemcide hızlandırılamaz.
- AEHD sürücüsü 31.12.2026'da sonlanıyor; Windows Hypervisor Platform (WHPX) öneriliyor.
  - https://developer.android.com/studio/run/emulator-acceleration · okuma 2026-12-22 · resmî

## 4. Google Play: kapalı test şartı

- 13.11.2023 sonrası açılan kişisel geliştirici hesaplarında üretim erişimi için en az 12 test kullanıcısıyla kesintisiz 14 gün kapalı test, ardından üretim erişimi başvurusu gerekir.
  - https://support.google.com/googleplay/android-developer/answer/14151465?hl=en · okuma 2026-12-22 · resmî
- Kuruluş hesabının bu şarttan muaf olduğu bilgisi **yalnız ikincil kaynakta** görüldü (adres kaydedilmedi); resmî sayfadan doğrulanmadan buna dayanılmaz.

## 5. Google Play: Aileler (Families) politikası

- Karma kitlede çocuktan ya da yaşı bilinmeyen kullanıcıdan cihaz tanımlayıcısı aktarılamaz.
- Reklam olmaması yalnız reklam kaynaklı yaş ekranı gereğini kaldırabilir.
- Çocuklara uygunluğu onaylanmamış API/SDK, çocuktan veri toplamayacak biçimde uygulanmıyorsa tarafsız yaş ekranı gerekebilir. Bu yüzden doğrudan ve geçişli her SDK'nın uygunluğu belgelenir.
- Kitle beyanı gerçek tasarım, içerik ve görsellerle değerlendirilir; metinde "çocuklar için" dememek yetmez.
  - https://support.google.com/googleplay/android-developer/answer/9893335?hl=en · okuma 2026-12-22 · resmî

## 6. Google Play: Veri güvenliği (Data Safety)

- Yalnız cihazda işlenen veri "toplanan" sayılmaz; form ve gizlilik politikası bağlantısı yine zorunludur.
  - https://support.google.com/googleplay/android-developer/answer/10787469?hl=en · okuma 2026-12-22 · resmî

## 7. Android yedekleme

- Bazı üreticilerin cihazlarında `allowBackup=false` bulut yedeğini kapatır ama cihazdan cihaza aktarımı kapatmaz; bunun için `data-extraction-rules` içinde `device-transfer` kuralı gerekir.
  - https://developer.android.com/identity/data/autobackup · okuma 2026-12-22 · resmî

## 8. Apple: SDK, hedef sürüm ve yaş soruları

- 28.04.2026'dan beri Xcode 26 ve iOS 26 SDK zorunlu; 09.09.2026'dan beri dağıtım hedefi en az iOS 13; yaş soruları 31.01.2026'ya kadar yanıtlanmalıydı.
  - https://developer.apple.com/news/upcoming-requirements/ · okuma 2026-12-22 · resmî
- Yeni 13+, 16+ ve 18+ yaş kademeleri.
  - https://developer.apple.com/news/?id=ks775ehf · okuma 2026-12-22 · resmî
- Nisan 2027'de iOS 27 SDK ve iOS 15 hedefi: **yalnız ikincil kaynakta**, resmî olarak doğrulanmadı.
  - https://www.macobserver.com/news/app-store-ios-13-minimum-target/ · okuma 2026-12-22 · ikincil

## 9. Apple: üçüncü taraf SDK listesi

- Flutter, `path_provider` ve `path_provider_ios` listede; "sqlite" adında bir kayıt yok. Listedeki SDK'ları yeniden paketleyen SDK'lar da kapsamdadır.
  - https://developer.apple.com/support/third-party-SDK-requirements/ · okuma 2026-12-22 · resmî

## 10. Android geliştirici doğrulaması

- 30.09.2026'da Brezilya, Endonezya, Singapur ve Tayland'da başladı; küresel yayılım 2027, **kesin tarih bulunamadı**.
  - https://android-developers.googleblog.com/2026/03/android-developer-verification-rolling-out-to-all-developers.html · okuma 2026-12-22 · resmî (blog)

## 11. Flutter desteklenen platformlar

- Android API 24–37 destekleniyor.
  - https://docs.flutter.dev/reference/supported-platforms · okuma 2026-12-22 · resmî

## Doğrulanamayanlar

| Konu | Durum |
|---|---|
| Samsung Remote Test Lab 16 KB cihaz listesi ve ücreti | Doğrulanamadı |
| Kuruluş hesabının kapalı testten muafiyeti | Yalnız ikincil kaynak |
| Apple Nisan 2027 iOS 27 SDK ve iOS 15 hedefi | Yalnız ikincil kaynak |
| Android geliştirici doğrulamasının küresel tarihi | Kesin tarih bulunamadı |
