# ADR 0008 · Erken YZ hattı

**Durum:** Kabul · **Tarih:** 2026-12-13

## Bağlam

Ders kapsamında projenin yapay zekâ kısmının hocaya çalışır hâlde sunulması gerekiyor. Plan, Dal 2'nin (sunucu ve çevrimiçi yapay zekâ) Dal 1 bittikten sonra başlamasını öngörüyordu; bu, sunumu dönem sonrasına itiyordu.

## Karar

Akıllı Rehber'in çevrimiçi kısmı ve yapay zekâ avatarı **erken YZ hattı** olarak öne alınır:

- **B0** (sunucu ve veritabanı) A3 tamamlanınca başlayabilir.
- **B5** (Akıllı Rehber çevrimiçi ve açıklamalar) A3 ve B0'dan sonra başlar. B1 gelene kadar cihazda üretilen geçici kurulum kimliği ve sunucuda kurulum ve IP başına hız sınırı kullanılır.
- **B6** (yapay zekâ avatarı) isteğe bağlıdır; B1 yokken yalnızca 13 yaş ve üstü profillerde açılır.
- Hat yalnızca `backend/`, `ilim_online_*` paketleri ve `main_online.dart`'a dokunur. Dal 1 paketleri değişmez; `tool/sinir_kontrol.sh` ve çevrimdışı gerileme testi aynen geçerlidir. Dal 1 yayını `main_offline` ile çıkar.

## Sonuçlar

- Yapay zekâ sunumu Hafta 12 civarında hazır olur (`docs/11-kapasite-plani.md`).
- Ekip kapasitesi bu haftalarda %95'e yaklaşır; A6 bir hafta kayabilir, B6 ertelenebilir.
- B1 geldiğinde geçici kurulum kimliği hesap kimliğine taşınır; B5'in hız sınırı yeniden ayarlanır.
- B7 (yayın) önkoşulları değişmez.
