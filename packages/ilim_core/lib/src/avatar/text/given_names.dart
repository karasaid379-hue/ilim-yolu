/// Yaygın Türkçe kişi adları (B6-A4; `SentenceInitialNameCheck` sözlüğü).
///
/// Proje bu listeyi kendisi derlemiştir (lisans sorunu yoktur). Yalnız
/// **yaygın ad listesidir**: hiçbir gerçek kişiye atıf yoktur ve soyadı
/// listesi çok kısadır. Sözlük tabanlı denetim tek başına yeterli değildir;
/// kaçırma olabilir (bkz. `SentenceInitialNameCheck`).
///
/// - [kCommonGivenNames]: yalnız ad olarak bilinen adlar; cümle başında
///   görülürse metin engellenir.
/// - [kAmbiguousGivenNames]: aynı zamanda sıradan sözcük olan adlar ("Deniz",
///   "Gül", "Papatya"). Tek başlarına engellenmez; kesme işaretiyle ek
///   almışlarsa, "ile" gelmişse ya da üçüncü tekil fiil izliyorsa engellenir.
library;

import '../../text/turkish_text.dart';
import 'avatar_lexicons.dart' show kAvatarAllowWords;

Set<String> _fold(String names) => {
  for (final name in names.split(RegExp(r'\s+')))
    if (name.isNotEmpty) normalizeForSearch(name).replaceAll(' ', ''),
};

final Set<String> _allNames = _fold(_maleNames + _femaleNames);

/// Hem ad hem sıradan sözcük olan adlar (katlanmış): elle ayrılanlar ve izin
/// sözlüğüyle çakışanlar ("Doğa", "Yıldız", "Cuma").
final Set<String> kAmbiguousGivenNames = {
  ..._fold(_ambiguousNames),
  ..._allNames.intersection(kAvatarAllowWords),
};

/// Yalnız ad olarak bilinen yaygın adlar (katlanmış). Belirsiz adlar
/// ([kAmbiguousGivenNames]) bu kümede yer almaz.
final Set<String> kCommonGivenNames = _allNames.difference(
  kAmbiguousGivenNames,
);

const String _maleNames = '''
Abdullah Abdulkadir Abdurrahman Abdulhamit Abdulkerim Abdulmelik Abdulselam
Abuzer Adem Adnan Adil Afşin Ahmet Akın Akif Alaattin Alaaddin Alp Alparslan
Alper Alperen Altan Altuğ Anıl Arif Arda Arhan Asım Atakan Atilla Aykut Ayhan
Aytaç Azmi Bahadır Bahattin Baki Barış Barkın Bayram Bedirhan Bedri Behçet
Behlül Bekir Bekirhan Berat Berkay Berke Berkant Bilal Bilgehan Bora Boran
Bozkurt Burak Buğra Bünyamin Cafer Cahit Candan Cankat Cavit Cebrail Celal
Celalettin Cemal Cemil Cengiz Cenk Cevat Cevdet Cihan Cihangir Coşkun Cuma
Cumhur Cüneyt Çağatay Çağrı Çetin Çınar Davut Doğan Doğukan Doruk Durmuş
Ebubekir Eren Efe Ege Ekrem Emin Emir Emirhan Emrah Emre Emrullah Enes Engin
Enver Ercan Erdal Erdem Erdinç Erdoğan Eren Ergin Ergün Erhan Erkan Erol Ersin
Ertan Ertuğrul Esat Eymen Eyüp Eşref Fahri Fahrettin Fatih Faruk Fehmi Ferdi
Ferhat Feridun Fethi Fevzi Fikret Fuat Furkan Gökay Gökhan Göktuğ Gürkan
Güray Hakan Hakkı Halil Halit Hamdi Hamza Harun Hasan Haşim Hayati Haydar
Hayrettin Hayri Hazım Hidayet Hikmet Hilmi Hüdai Hüseyin Hüsnü Ibrahim İbrahim
İdris İlhan İlker İlyas İmran İrfan İsa İsmail İsmet İzzet Kaan Kadir Kadri
Kamil Kani Kasım Kayra Kemal Kenan Kerem Kerim Kazım Koray Korkmaz Kubilay
Kutay Kürşat Lokman Mahir Mahmut Mansur Mazlum Mecit Mehmet Mehmed Melih
Memduh Mesut Metin Mevlüt Mikail Miraç Mirza Muammer Muhammed Muhammet
Muharrem Muhsin Muhtar Murat Musa Mustafa Mutlu Muzaffer Müfit Mümin Münir
Naci Nadir Nafiz Nail Namık Nasuh Nazım Nebi Necati Necdet Necip Nedim Nevzat
Nezih Niyazi Nizamettin Nuh Nuri Nurettin Nusret Oğuz Oğuzhan Oktay Okan
Olcay Orhan Orkun Osman Oya Ozan Ömer Önder Özcan Özkan Özer Özgür Rahmi
Raif Ramazan Rasim Raşit Rauf Recai Recep Refik Reşat Reşit Rıdvan Rıza
Rüştü Sabri Sadık Sadi Sadettin Safa Sait Salih Salim Samet Sami Savaş Sedat
Selahattin Selami Selçuk Selim Semih Serdar Serdal Serhan Serhat Sertan Sercan
Sinan Soner Süha Suat Sudi Süleyman Şaban Şafak Şahin Şener Şeref Şevket
Şükrü Taha Tahir Talat Talha Tamer Tarık Taner Tanju Tansu Tayfun Tayyip Tekin
Temel Teoman Timur Timuçin Tolga Tolgahan Toprak Tuncay Tuna Turan Turgay
Turgut Tülay Tuğrul Tuğberk Ufuk Uğur Ulaş Ulvi Umur Uraz Uygar Utku Vahit
Vedat Vehbi Veli Volkan Yahya Yakup Yalçın Yalın Yasin Yavuz Yekta Yener
Yiğit Yılmaz Yunus Yusuf Yücel Zafer Zahit Zekeriya Zeki Zihni Ziya Zülkarnayn
Abbas Adnan Ali Alican Alihan Alişan Arslan Atahan Ateş Aydoğan Ayaz Aziz
Bahri Barlas Batuhan Batıkan Baturalp Bayhan Beyazıt Berkcan Burhan Bülent
Canberk Cem Cemre Cevher Çınar Dursun Ediz Egemen Elvan Emirali Ensar Eray
Ertaç Eyyüp Ferman Gazi Gencay Giray Gürsel Hayrullah Hızır Hüsamettin
İlkay İlteriş İlter Kağan Kaplan Kartal Kılıç Kıvanç Koçak Nihat Nuri Orçun
Ozgür Sezer Sezgin Sıtkı Sönmez Tanıl Tevfik Yaşar Yasar Yüksel Zeynel
Abdülaziz Abdülhamit Adnan Alaz Anıl Atlas Aybars Aytekin Bekircan Beytullah
Burçin Cantürk Çağlar Demirhan Doğuş Dündar Ekin Emirkan Erkut Ertunç Eyüphan
Fırat Gürhan Gündüz Hakkı Halis Hanifi Hüsrev İbrahim İhsan İlhami Kürşad
Mehmetcan Metehan Mücahit Necmettin Nevzat Onur Oğulcan Rüzgar Sabahattin
Samed Selman Sezai Şehzade Tankut Tevfik Tuncer Ümit Ünal Yağız Yahya Yusufcan
Zeynalabidin Zübeyir Alihan Ayberk Aykan Bartu Beyhan Bulut Canan Cüneyd
Dilaver Efkan Emircan Eyyup Fadıl Gürbüz Haluk Haşmet Hurşit Kutlu Levent
Mahsun Mümtaz Nebil Rafet Rehber Resul Saffet Sefa Selvi Sevgin Tahsin Tezcan
Ulaş Vural Yurdaer Zekai Aydın Burhanettin Gökçe Hayrullah Mehmetali Kadirhan
Şahan Şükrü Tevhid Tuncel Abdülkadir Alpay Alptekin Altay Anıl Ata Atahan
Barkın Bahaddin Cabbar Celalettin Cemalettin Çağdaş Demir Dinçer Doğancan
Emrecan Ercüment Erdoğan Evren Ferit Feyyaz Gazanfer Gürcan Halim Hasancan
Hayrettin İlkan Kemalettin Kerem Kıymet Mahmud Mehdi Münür Nedret Nihad
Reha Rıfat Sabit Sakıp Seyfi Seyit Şerafettin Taci Tayfur Teyfik Tuncer
Vecihi Yaman Yıldıray Yusufcan Zeynel Zühtü Burcu Ahmetcan Efehan Ertan
Ilgaz Ismail Işık Kağan Orkan Poyraz Tunç Tuğçe Yamaç
''';

const String _femaleNames = '''
Abide Adile Afet Afra Ahsen Ajda Akgül Alev Alara Aliye Alize Almila Amine
Arzu Asiye Asu Asya Aslı Aslıhan Atiye Ayça Ayşe Ayşegül Ayşenur Ayten Ayla
Aylin Ayfer Ayhan Aynur Ayperi Aysel Aysu Ayşen Azize Bahriye Banu Başak Belgin
Belkıs Belma Bengi Bengü Berfin Berna Berrak Betül Beyza Beyhan Bilge Binnur
Birsen Buket Burcu Büşra Canan Cansu Cemile Cennet Ceren Ceyda Ceylin Cemre
Cihan Çağla Çiğdem Çisem Çiğil Dilan Dilara Dilşad Doğa Duygu Ebru Edanur
Efsun Ela Elanur Eda Elif Elvan Emine Emel Esen Esin Esma Esra Evrim Eylül
Ezgi Fadime Fahriye Fatma Fatmanur Fatoş Fazilet Feride Feriha Ferhunde Fethiye
Feyza Fidan Figen Filiz Firdevs Fulya Funda Fürüzan Gamze Gizem Gökçe Gönül
Gözde Gülay Gülbahar Gülcan Gülçin Gülden Güler Gülfem Gülhan Gülistan Gülizar
Gülnur Gülper Gülsen Gülşah Gülşen Gülten Gülümser Günay Günseli Gürsel
Hacer Hafize Hale Halime Halise Handan Hanife Hasibe Hatice Havva Hayriye
Hazal Hediye Hilal Hülya Hümeyra İclal İdil İkbal İlayda İlknur İlkay İpek
İrem İrfan İsmigül Kader Kadriye Kamile Kardelen Kevser Kezban Kıymet Kübra
Lamia Latife Leman Leyla Lütfiye Mahinur Mahmure Mebrure Medine Medine Mehtap
Melahat Melda Melis Melike Melisa Meliha Menekşe Meral Merve Meryem Mihriban
Mine Müberra Mübeccel Müjde Müjgan Münevver Müyesser Nadide Nagehan Nalan
Naz Nazan Nazlı Nazmiye Nebahat Necla Nehir Nesibe Neslihan Nesrin Neşe Nevin
Nevra Nezahat Nida Nihal Nihan Nilay Nilgün Nimet Nur Nuray Nurcan Nurdan
Nurgül Nurhan Nursel Nurten Nuriye Oya Öykü Özge Özlem Özden Pelin Perihan
Perihan Peri Pervin Pınar Rabia Rahime Raziye Rebiye Refika Remziye Resmiye
Revna Rukiye Rümeysa Sabiha Sadiye Safiye Saliha Sanem Sedef Sebahat Sedanur
Selda Selen Selcen Selin Selma Sema Semiha Semra Sena Serap Serpil Sevda Sevcan
Sevgül Sevil Sevim Sevinç Seyhan Seyma Sibel Sidika Sıla Simge Sinem Songül
Suna Sultan Süheyla Sümeyra Sümeyye Süreyya Şadiye Şahika Şaziye Şebnem
Şefika Şehriban Şehrazat Şeyma Şükran Şule Şükriye Tuba Tuğba Tülin Türkan
Ülkü Ümran Ümmühan Ümmü Vildan Yadigar Yağmur Yasemin Yelda Yeliz Yeşim
Yıldız Zehra Zeliha Zerrin Zeynep Zübeyde Zümrüt Zuhal Zühre Aybüke Aycan
Aydan Aysun Aysen Ayşegül Beren Berkay Berra Bilge Birgül Burçak Çiler Demet
Dicle Dolunay Ece Eslem Eylem Fadik Fatih Feray Gaye Gökben Gülsüm Hande
Havin Hümeyra Işıl İkra İnci Jale Kamer Leyla Lerzan Lale Mediha Mualla
Naciye Nazife Nermin Nesrin Nuran Özge Öznur Rana Rengin Rezan Sanem Sevtap
Sinan Sude Tülay Yaprak Yonca Zerrin Aleyna Alya Amine Anıl Arya Asiye Aslı
Azra Bahar Beyda Bircan Canset Cavidan Cemre Çağıl Damla Defne Derya Dilek
Duru Ebrar Elçin Elmas Elvin Emirgül Esila Fidan Gonca Gülce Gülşah Hümeyra
Işın İlayda İpek Kısmet Mahperi Melek Mina Mira Miray Nehir Nermin Nilüfer
Nisa Nisanur Nora Nurşen Ozlem Pakize Reyhan Rojin Sahra Selen Selvi Sevval
Sıdıka Sura Tansu Tuana Zeynep Zilan Ahenk Ayşenur Ayten Berivan Bilgen
Cihan Dilruba Ela Esmanur Fahriye Gülbin Gülben Hüsniye Kıvılcım Lamiha
Meltem Melisa Mevlide Mihri Nalan Nuriye Perver Rabia Sehar Şevval Tülay
''';

const String _ambiguousNames = '''
Deniz Gül Nur Umut Lale Hilal Ada Su Can Ay Güneş Bulut Rüzgar Dağ Kaya
Demir Çelik Aslan Kurt Kara Bal Nisan Sevgi Huzur Hayat Özgür Papatya Nergis
Zambak Sümbül Karanfil Çiçek Ceylan Mercan Cevher Mehtap Işık Ufuk Pınar
Irmak Ova Çınar Meşe Kiraz Vişne Zeytin Badem Fındık Orkide Gelincik Gökçe
Gökay Yaprak Bahar Sema Dilek Baran Yağmur Kuzey Tan Yıldırım Doruk Ahenk
Barış Coşkun Erdem Gürkan Hür Yiğit Sevinç Şafak Şehir Toprak Kıvanç Mutlu
Neşe Umran Soner Dolunay Sahra Reyhan Yasemin Menekşe Nilüfer Gonca Elmas İnci
Elif Kardelen Evren Özlem Burç Bora Bahri Derya Dere Göl Orman Sedef Zümrüt
Safir Yakut Pırlanta Lacivert Turkuaz Aydın Yamaç Fırat Dicle Çağla
''';
