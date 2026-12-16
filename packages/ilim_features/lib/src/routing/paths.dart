/// Dal 1 ekranlarının konumları.
library;

/// Ana ekran.
const String homePath = '/';

/// Profil oluşturma.
const String profileCreatePath = '/profil-olustur';

/// Yarışma ayarları. `?kip=tur` ile "bu tur için" kipinde açılır.
const String settingsPath = '/ayarlar';

/// "Bu tur için" kipinin sorgu değeri.
const String settingsThisRoundQuery = 'tur';

/// Profil sekmesi.
const String profilePath = '/profil';

/// Yarışma ekranı. Yalnızca Başla'ya basılınca (bekleyen tur ayarıyla) açılır.
const String roundPath = '/tur';

/// Tur sonucu: `/sonuc/<runId>` (A5'e kadar yer tutucu).
const String resultPath = '/sonuc/:runId';

/// [runId] turunun sonuç konumu.
String sonucLocation(String runId) => '/sonuc/${Uri.encodeComponent(runId)}';

/// Sıralama (A5'e kadar yer tutucu).
const String leaderboardPath = '/siralama';

/// "Bu tur için" kipindeki ayarlar ekranının konumu.
String get settingsThisRoundLocation =>
    '$settingsPath?kip=$settingsThisRoundQuery';

/// Profil düzenleme: `/profil/duzenle/<kimlik>`.
const String profileEditPath = '$profilePath/duzenle/:id';

/// [id] profilinin düzenleme konumu.
String profileEditLocation(int id) => '$profilePath/duzenle/$id';

/// Profil > Görünüm.
const String appearancePath = '$profilePath/gorunum';
