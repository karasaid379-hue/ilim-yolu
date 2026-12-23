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

/// Tur sonucu: `/sonuc/<runId>`.
const String resultPath = '/sonuc/:runId';

/// Turun az önce bittiğini bildiren sorgu parametresi.
const String justFinishedQuery = 'yeni';

/// [runId] turunun sonuç konumu. [justFinished] yalnız yarışma ekranından
/// gelinirken doğrudur; geçmişten açılan eski turda verilmez.
String sonucLocation(String runId, {bool justFinished = false}) =>
    '/sonuc/${Uri.encodeComponent(runId)}${_fresh(justFinished)}';

String _fresh(bool justFinished) => justFinished ? '?$justFinishedQuery=1' : '';

/// Yanlışları incele: `/sonuc/<runId>/yanlislar`.
const String reviewPath = '$resultPath/yanlislar';

/// [runId] turunun inceleme konumu.
String reviewLocation(String runId, {bool justFinished = false}) =>
    '${sonucLocation(runId)}/yanlislar${_fresh(justFinished)}';

/// Sıralama.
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

/// Profil > Ses.
const String soundPath = '$profilePath/ses';

/// Profil > Hakkında.
const String aboutPath = '$profilePath/hakkinda';

/// Profil > Hakkında > Lisanslar.
const String licensesPath = '$aboutPath/lisanslar';

/// Profil > Geçmiş.
const String historyPath = '$profilePath/gecmis';

/// Profil > Geçmiş > Rozetler.
const String badgesPath = '$historyPath/rozetler';
