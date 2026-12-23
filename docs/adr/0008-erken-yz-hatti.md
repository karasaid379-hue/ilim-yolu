# ADR 0008 · Erken YZ hattı

**Durum:** Kabul · **Tarih:** 2026-12-13

## Bağlam

Ders kapsamında projenin yapay zekâ kısmının hocaya çalışır hâlde sunulması gerekiyor. Plan, Dal 2'nin (sunucu ve çevrimiçi yapay zekâ) Dal 1 bittikten sonra başlamasını öngörüyordu; bu, sunumu dönem sonrasına itiyordu.

## Karar

Akıllı Rehber'in çevrimiçi kısmı ve yapay zekâ avatarı **erken YZ hattı** olarak öne alınır:

- **B0** (sunucu ve veritabanı) A3 tamamlanınca başlayabilir.
- **B5** (Akıllı Rehber çevrimiçi ve açıklamalar) A3 ve B0'dan sonra başlar. B1 gelene kadar cihazda üretilen geçici kurulum kimliği ve sunucuda kurulum ve IP başına hız sınırı kullanılır.
- **B6** (yapay zekâ avatarı) isteğe bağlıdır; yalnızca 18 yaş ve üstü profillerde açılır, 18 yaş altı yapay zekâ özelliği kullanmaz (ADR 0023 §7; B5'te 13'ten 18'e çekildi).
- Hat yalnızca `backend/`, `ilim_online_*` paketleri ve `main_online.dart`'a dokunur. Dal 1 paketleri değişmez (B6 istisnası aşağıdaki ekte); `tool/sinir_kontrol.sh` ve çevrimdışı gerileme testi aynen geçerlidir. Dal 1 yayını `main_offline` ile çıkar.

## Sonuçlar

- Yapay zekâ sunumu Hafta 12 civarında hazır olur (`docs/11-kapasite-plani.md`).
- Ekip kapasitesi bu haftalarda %95'e yaklaşır; A6 bir hafta kayabilir, B6 ertelenebilir.
- B1 geldiğinde geçici kurulum kimliği hesap kimliğine taşınır; B5'in hız sınırı yeniden ayarlanır.
- B7 (yayın) önkoşulları değişmez.

## Ek (B6, 2026-12-22): Dal 1 istisnası

"Hat Dal 1 paketlerine dokunmaz" kuralının B6 için dar bir istisnası vardır (kullanıcı kararı, [ADR 0027](0027-yapay-zeka-avatari.md) K1):

- **Ayrı commit ve kapıyla yapılan Dal 1 ek yaması** ("B6: Dal 1 avatar parçaları ve elle oluşturma"): avatar kataloğu ve çizimleri, `ilim_core` avatar kodu, elle oluşturma ekranı, yerel öneri, atomik kayıt, `svg_kod` parça modu, `AvatarTabModule`.
- **Dal 2 işi sırasında gereken Dal 1 değişiklikleri:** `ilim_core` metin kuralları (yer adı, özel hayat, öğretmen adı), `AvatarTabRequest.profileKey`, `AvatarTabModule.avatarTabNote` ve yeni profil ekranındaki açıklama, `IyTextField`'a çok satır ve klavye önerisi seçenekleri, dört sekmeli avatar seçicisi için `IySegmented` ızgara düzeni.
- **Koşullar:** Dal 1 paketlerine ağ, analitik ve Dal 2 importu girmez; `sinir_kontrol.sh` ve çevrimdışı testler geçerlidir; `main` manifestine INTERNET eklenmez. A7 ile aynı anda yürütülmez.
