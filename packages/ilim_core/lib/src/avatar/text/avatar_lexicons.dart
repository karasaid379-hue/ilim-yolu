/// Avatar metin korumalarının sözlükleri (B6-A4).
///
/// Bütün listeler **yalnız tespit** amaçlıdır; kullanıcıya gösterilmez.
/// Sözlükler `ilim_core` içinde tek kaynaktır: istemci ve sunucu aynı
/// listelerle çalışır. Sözlük tabanlı denetim tek başına yeterli değildir
/// ve mutlak güvence vermez.
library;

import '../../assistant/text/turkish_tokens.dart' show stemsOf;
import '../../text/turkish_text.dart';
import 'avatar_text.dart' show suffixAfterRoot;

Set<String> _foldAll(String words) => {
  for (final word in words.split(RegExp(r'\s+')))
    if (word.isNotEmpty) normalizeForSearch(word).replaceAll(' ', ''),
};

/// Cümle başı ve genel izin sözlüğü: işlev sözcükleri, meslek, uğraş, renk,
/// motif, dil ve yemek sıfatları ve genel kurum sıfatları (katlanmış).
///
/// Bu sözlükteki sözcük özel ad sayılmaz.
final Set<String> kAvatarAllowWords = _foldAll(_allowWords);

/// [folded] (ya da kökü) izin sözlüğünde mi.
bool isAvatarAllowedWord(String folded) {
  if (kAvatarAllowWords.contains(folded)) return true;
  for (final stem in stemsOf(folded)) {
    if (stem.length >= 3 && kAvatarAllowWords.contains(stem)) return true;
  }
  return false;
}

/// Meslek sözcükleri (katlanmış); [kAvatarAllowWords]'ün alt kümesi.
final Set<String> kOccupationWords = _foldAll(_occupationWords);

/// Uğraş sözcükleri (katlanmış); [kAvatarAllowWords]'ün alt kümesi.
final Set<String> kHobbyWords = _foldAll(_hobbyWords);

/// [folded] bir meslek ya da uğraş sözcüğü mü ("hemşireyim", "kitaplar";
/// kök + bilinen ek dizisi).
bool isOccupationOrHobbyWord(String folded) =>
    _meaningRoots.any((root) => suffixAfterRoot(folded, root) != null);

final List<String> _meaningRoots = [...kOccupationWords, ...kHobbyWords];

/// Üçüncü tekil şahısla çekimli, hobi anlatan yaygın fiiller (katlanmış).
/// "-iyor" ile biten sözcükler de üçüncü tekil kabul edilir.
final Set<String> kThirdPersonVerbs = _foldAll(_thirdPersonVerbs);

/// [folded] üçüncü tekil şahıs fiili mi.
bool isThirdPersonVerb(String folded) =>
    kThirdPersonVerbs.contains(folded) ||
    folded.endsWith('iyor') ||
    folded.endsWith('uyor');

/// İlişki sözcüklerinin kökleri (iyelik ekli; üstüne hâl ekleri gelebilir).
final List<String> kRelationRoots = _foldAll(_relationRoots).toList();

/// [folded] bir ilişki sözcüğü mü ("annem", "arkadaşımla", "babamın" ...).
bool isRelationWord(String folded) =>
    kRelationRoots.any((root) => suffixAfterRoot(folded, root) != null);

/// Kurum sözcüklerinin kökleri ("okulu", "hastanesi" ...; hâl ekleri gelebilir).
final List<String> kInstitutionRoots = _foldAll(_institutionRoots).toList();

/// Bilinen ilçe ve semt adları (katlanmış; yalnız konum kalıbıyla birlikte).
final Set<String> kTurkishDistricts = _foldAll(_districts);

/// Sıradan sözcük de olan ilçe/semt adları: yalnız ek **ve** konum fiili
/// birlikteyse ("Bodrum'da oturuyorum") ya da "semt/ilçe" sözcüğüyle.
final Set<String> kAmbiguousDistricts = _foldAll(_ambiguousDistricts);

/// Sosyal medya adları.
final Set<String> kSocialNetworkWords = _foldAll(_socialWords);

/// İl adları ve yaygın kısa/eski adları (yalın hâlde tek başına engel
/// değildir; ek ya da kalıpla konum sayılır).
final Set<String> kTurkishProvinces = _foldAll(_provinces);

/// Sıradan sözcük de olan il adları (ordu, ağrı, aydın ...): yalnız köken eki
/// ("-lıyım") ya da oturma/taşınma fiiliyle konum sayılır.
final Set<String> kAmbiguousProvinces = _foldAll(_ambiguousProvinces);

/// İzin sözlüğünün meslek alt listesi.
const String _occupationWords = '''
ogretmen hemsire doktor hekim muhendis avukat mimar ciftci esnaf sofor asci
berber kuafor terzi marangoz tamirci elektrikci boyaci polis asker itfaiyeci
gazeteci yazar sair ressam muzisyen sarkici oyuncu ogrenci emekli eczaci
veteriner pilot kaptan programci yazilimci tasarimci fotografci muhasebeci
bankaci memur isci patron girisimci akademisyen profesor arastirmaci
kutuphaneci diyetisyen psikolog sosyolog hakim savci noter muhtar imalatci
sporcu antrenor hakem futbolcu usta kalfa cirak garson kasiyer satici
tezgahtar sekreter yonetici mudur uzman teknisyen tekniker teknisyeni kimyager
fizikci matematikci biyolog bahcivan
''';

/// İzin sözlüğünün uğraş alt listesi.
const String _hobbyWords = '''
kitap kitaplar okuma okumak bahce bahcecilik bahceyle spor futbol basketbol
voleybol yuzme kosu yuruyus bisiklet muzik gitar piyano keman teknoloji
bilgisayar yazilim oyun oyunlar sanat resim boyama cizim mutfak yemek pasta
zanaat dokuma orgu nakis seramik doga kamp dagcilik fotograf film dizi seyahat
gezi tarih bilim edebiyat felsefe matematik fizik kimya biyoloji cografya
''';

const String _allowWords =
    '''
ben biz sen siz o onlar bir iki uc dort bes alti yedi sekiz dokuz on bu su
bunu sunu her en cok daha hem hep hic ve ile de da ki ama fakat veya ya yani
icin gibi kadar sadece yalnizca biraz bazen genellikle genelde aslinda ayrica
ozellikle tabii tabi evet hayir merhaba selam bence benim bizim kendi ilk son
yeni eski buyuk kucuk iyi guzel ozel devlet orta yuksek bugun yarin dun
simdi artik hala hemen sonra once beraber birlikte arasinda ayni baska diger
tum butun bazi hicbir bircok pek oldukca epey tamamen kisaca sunlar bunlar
nasil neden ne nerede hangi kim kac mi
cocuk genc yetiskin ev hanimi peyzaj
kahve cay balik hayvan hayvanlar kedi kopek kus kelebek dil dilleri yolculuk
cicek cicekler agac agaclar sebze meyve tohum fidan toprak hobi hobiler ugras
ugrasi calisma calismak ilim yol yolu
turkuaz lacivert yesil bordo mor turuncu sari gri kirmizi mavi beyaz siyah
pembe kahverengi altin gumus renk renkler acik koyu
hatem hilal kandil kubbe lale agac yaprak dalga kus kedi kelebek cini nokta
serit daire sekizgen kemer yildiz gokyuzu deniz dag gece atolye kutuphane
tisort kazak gomlek yelek kapusonlu ceket onluk tulum takim gozluk atki
kulaklik firca top kalem fidan kamera alet motif desen cerceve zemin palet
amblem avatar karakter kiyafet aksesuar
turk turkce arap arapca kurtce kurt ingilizce almanca fransizca ispanyolca
rusca farsca japonca korece cince italyanca portekizce yunanca japon cin
fransiz italyan alman ingiliz rus
tip hukuk fen egitim muhendislik iktisat guzel sanatlar siyasal mimarlik orman
ziraat dis eczacilik vakif kamu ilkokul ortaokul lise universite fakulte
okul hastane sirket belediye anonim limited
ocak subat mart nisan mayis haziran temmuz agustos eylul ekim kasim aralik
pazartesi sali carsamba persembe cuma cumartesi pazar
python java javascript dart flutter linux android excel word photoshop lego
minecraft wikipedia google spotify netflix amazon apple microsoft
instagram insta twitter tiktok snapchat facebook youtube telegram whatsapp
discord linkedin pinterest twitch steam
$_occupationWords
$_hobbyWords
''';

const String _thirdPersonVerbs = '''
sever sevmez okur okumaz yapar yapmaz calisir calismaz oynar cizer yazar
dinler izler gezer bakar ilgilenir ugrasir calar soyler pisirir orer yasar
oturur gider gelir ogrenir ogretir hoslanir tutar toplar boyar dikkat eder
toplar koleksiyon yetistirir bakim yapar kullanir izler cekicer secer
sevdi okudu yapti calisti oynadi cizdi yazdi dinledi izledi gezdi
''';

const String _relationRoots = '''
arkadasim arkadaslarim arkadasimiz annem babam kardesim kardeslerim esim
kizim oglum ogretmenim ogretmenimiz abim ablam dayim teyzem amcam halam
kuzenim komsum patronum sevgilim nisanlim dedem ninem babaannem anneannem
yegenim torunum cocugum cocuklarim annemiz babamiz kardesimiz oglumuz kizimiz
''';

const String _institutionRoots = '''
okulu lisesi hastanesi sirketi universitesi fakultesi belediyesi koleji
ilkokulu ortaokulu anaokulu dershanesi kurumu bankasi mudurlugu holding
muessesesi fabrikasi
''';

const String _socialWords = '''
instagram insta ig twitter tiktok snapchat snap facebook fb youtube telegram
whatsapp discord linkedin pinterest twitch steam
''';

const String _provinces = '''
adana adiyaman afyonkarahisar agri aksaray amasya ankara antalya ardahan
artvin aydin balikesir bartin batman bayburt bilecik bingol bitlis bolu
burdur bursa canakkale cankiri corum denizli diyarbakir duzce edirne elazig
erzincan erzurum eskisehir gaziantep giresun gumushane hakkari hatay igdir
isparta istanbul izmir kahramanmaras karabuk karaman kars kastamonu kayseri
kilis kirikkale kirklareli kirsehir kocaeli konya kutahya malatya manisa
mardin mersin mugla mus nevsehir nigde ordu osmaniye rize sakarya samsun
sanliurfa siirt sinop sivas tekirdag tokat trabzon tunceli usak van yalova
yozgat zonguldak
antep maras urfa afyon izmit adapazari antakya
''';

const String _ambiguousProvinces = '''
ordu agri aydin tokat van usak mus kars batman
''';

const String _districts = '''
kadikoy uskudar besiktas beyoglu sisli bakirkoy umraniye atasehir maltepe
pendik tuzla sariyer beykoz sile bagcilar bahcelievler kucukcekmece
buyukcekmece zeytinburnu gungoren esenler esenyurt avcilar beylikduzu
basaksehir gaziosmanpasa sultangazi sultanbeyli sancaktepe cekmekoy
kagithane eyupsultan arnavutkoy silivri catalca fatih kartal bayrampasa
cankaya kecioren yenimahalle mamak etimesgut sincan altindag pursaklar
golbasi karsiyaka bornova buca konak cigli bayrakli balcova narlidere
gaziemir karabaglar nilufer osmangazi yildirim seyhan cukurova yuregir
selcuklu meram karatay melikgazi kocasinan talas battalgazi yesilyurt
alanya manavgat kepez muratpasa konyaalti bodrum fethiye marmaris milas
ortakoy karakoy eminonu sultanahmet taksim mecidiyekoy levent etiler bebek
kizilay ulus bahcesehir goztepe erenkoy bostanci suadiye caddebostan
acibadem altunizade cengelkoy kuzguncuk balat
''';

const String _ambiguousDistricts = '''
fatih kartal tuzla bodrum konak nilufer yildirim avcilar yesilyurt ulus
bebek levent seyhan sile talas
''';
