import 'package:ilim_core/ilim_core.dart';
import 'package:test/test.dart';

import 'support/alias_catalog.dart';

typedef _Row = (String text, Map<String, Object?> json);

Map<String, Object?> _round({
  Object? topics,
  int? count,
  String? difficulty,
  String? time,
  String intent = 'create_round',
}) => {
  'intent': intent,
  'topics': topics,
  'question_count': count,
  'difficulty': difficulty,
  'time_mode': time,
  'refusal_reason': null,
};

Map<String, Object?> _refuse(String reason, [List<String>? topics]) => {
  'intent': 'refuse',
  'topics': topics,
  'question_count': null,
  'difficulty': null,
  'time_mode': null,
  'refusal_reason': reason,
};

const Map<String, Object?> _unclear = {
  'intent': 'unclear',
  'topics': null,
  'question_count': null,
  'difficulty': null,
  'time_mode': null,
  'refusal_reason': null,
};

void main() {
  final catalog = aliasCatalog();
  final parser = RuleBasedIntentParser();
  IntentParseResult parse(String text) => parser.parseText(text, catalog);
  Map<String, Object?> json(String text) => parse(text).toIntentJson();

  void table(List<_Row> rows) {
    for (final (text, expected) in rows) {
      expect(json(text), expected, reason: text);
    }
  }

  test('kimlik ve kaynak', () {
    expect(parser.id, 'rules');
    final result = parse('namazdan 20 soru');
    expect(result, isA<Parsed>());
    expect((result as Parsed).source, IntentSource.rules);
    expect(result.requestedCount, isNull);
    expect(result.reportMisunderstanding, isNull);
  });

  test('parse, parseText ile aynı sonucu verir', () async {
    final context = IntentContext(
      level: AgeLevel.yetiskin,
      savedSettings: ProfileSettings(),
      catalog: catalog,
    );
    expect(
      await parser.parse('oruçtan 15 kolay soru', context),
      parse('oruçtan 15 kolay soru'),
    );
  });

  test('konular: ad, takma ad, ekli biçim, grup', () {
    table([
      ('namazdan 20 soru', _round(topics: ['ilmihal.namaz'], count: 20)),
      ('ramazan soruları', _round(topics: ['ilmihal.oruc'])),
      ('meleklerden soru sor', _round(topics: ['iman.melekler'])),
      ('ilmihalden 10 soru', _round(topics: ['ilmihal'], count: 10)),
      ('Risale-i Nur soruları', _round(topics: ['risale'])),
      (
        'namaz ve oruçtan sorular',
        _round(topics: ['ilmihal.namaz', 'ilmihal.oruc']),
      ),
      ('kandil soruları', _round(topics: ['siyer_ahlak.dini_gunler'])),
    ]);
  });

  test('en uzun eşleşme: konu adı tek sözcüklü takma adı yener', () {
    // "hayat" hem Bediüzzaman'ın hayatı'nın takma adı; tam ad kazanır.
    table([
      (
        'peygamberimizin hayatından sorular',
        _round(topics: ['siyer_ahlak.siyer']),
      ),
      ("bediüzzaman'ın hayatından sorular", _round(topics: ['risale.hayat'])),
    ]);
  });

  test('takma ad çakışması tahmin edilmez: Unclear ve öneriler', () {
    final bayram = parse('bayram soruları');
    expect(bayram, isA<Unclear>());
    expect(
      (bayram as Unclear).suggestedTopicIds,
      unorderedEquals(['ilmihal.kurban', 'siyer_ahlak.dini_gunler']),
    );
    final iman = parse('iman soruları');
    expect(iman, isA<Unclear>());
    expect(
      (iman as Unclear).suggestedTopicIds,
      unorderedEquals(['iman', 'iman.esaslar']),
    );
  });

  test('çakışmayı metindeki başka konu çözer', () {
    table([
      ('kurban bayramı soruları', _round(topics: ['ilmihal.kurban'])),
    ]);
  });

  test('yazım hatası: 5+ harfte bir, 9+ harfte iki harf tolerans', () {
    table([
      ('namz soruları', _round(topics: ['ilmihal.namaz'])),
      ('meleklrden 10 soru', _round(topics: ['iman.melekler'], count: 10)),
      ('bediuzaman soruları', _round(topics: ['risale.hayat'])),
    ]);
  });

  test('5 harften kısa takma adda bulanık eşleşme yok', () {
    // "hac" → "haç"/"hag" gibi sözcükler tahmin edilmez.
    expect(json('hag soruları'), _round());
    expect(json('kabe soruları'), _round(topics: ['ilmihal.hac']));
    expect(json('kab soruları'), _round());
  });

  group('yazım hatası ayrı sözcüğü konuya çevirmez', () {
    // Katlanmış ve eki atılmış gerçek sözcükler bir harf farkla başka bir
    // konunun adına denk gelebilir; klavyede komşu olmayan harf değişimi
    // yazım hatası sayılmaz.
    Topic topic(String id, String name) => Topic(
      id: id,
      groupId: id.split('.').first,
      name: name,
      order: 0,
      minLevel: AgeLevel.fidan,
    );
    final catalogWithCollisions = TopicCatalog(
      groups: const [
        TopicGroup(id: 'ilmihal', name: 'İlmihal', order: 0),
        TopicGroup(id: 'iman', name: 'İman', order: 1),
        TopicGroup(id: 'kuran_hadis', name: 'Kur’an-Hadis', order: 2),
        TopicGroup(id: 'siyer_ahlak', name: 'Siyer-Ahlak', order: 3),
      ],
      topics: [
        topic('ilmihal.namaz', 'Namaz'),
        topic('ilmihal.hac', 'Hac ve umre'),
        topic('iman.kader', 'Kader ve kaza'),
        topic('kuran_hadis.sureler', 'Sureler'),
        topic('siyer_ahlak.dini_gunler', 'Dini günler'),
      ],
      aliases: const {
        'ilmihal.namaz': ['namaz'],
        'ilmihal.hac': ['tavaf', 'arafat'],
        'iman.kader': ['kader'],
        'kuran_hadis.sureler': ['sure', 'yasin'],
        'siyer_ahlak.dini_gunler': ['kadir'],
      },
    );
    Map<String, Object?> local(String text) =>
        parser.parseText(text, catalogWithCollisions).toIntentJson();

    test('komşu olmayan harf değişimi eşleşmez', () {
      for (final (text, expected) in [
        ('tarafıma 10 soru hazırla', _round(count: 10)),
        ('yarın için 10 soruluk yarışma', _round(count: 10)),
        ('ne kadar bildiğimi ölç, 15 soru', _round(count: 15)),
      ]) {
        expect(local(text), expected, reason: text);
      }
    });

    test('silme, ekleme, yer değiştirme ve komşu tuş yakın kalır', () {
      for (final (text, id) in [
        ('namz soruları', 'ilmihal.namaz'),
        ('namsz soruları', 'ilmihal.namaz'),
        ('tavf soruları', 'ilmihal.hac'),
        ('yasni soruları', 'kuran_hadis.sureler'),
        ('kadere dair sorular', 'iman.kader'),
      ]) {
        expect(local(text), _round(topics: [id]), reason: text);
      }
    });

    test('süre değerine bitişik "süre" Sureler konusu sayılmaz', () {
      for (final (text, expected) in [
        (
          'namazdan 15 soru, yirmi saniye süre ver',
          _round(topics: ['ilmihal.namaz'], count: 15, time: 'relaxed'),
        ),
        (
          'süre 10 saniye olsun, namaz soruları',
          _round(topics: ['ilmihal.namaz'], time: 'classic'),
        ),
        // Süre değerine bitişik değilse "sure" yine konudur.
        (
          '10 sure sorusu, 20 saniye',
          _round(topics: ['kuran_hadis.sureler'], count: 10, time: 'relaxed'),
        ),
      ]) {
        expect(local(text), expected, reason: text);
      }
    });
  });

  test('sayılar: rakam, sözcük, yuvarlama', () {
    table([
      ('30 soru', _round(count: 30)),
      ('otuz soru', _round(count: 30)),
      ('yirmi beş tane soru', _round(count: 25)),
      ('100 soru sor', _round(count: 50)),
      ('3 tane soru', _round(count: 10)),
      ('12 soru', _round(count: 10)),
      ('13 soru', _round(count: 15)),
      ('bir soru sor', _round()),
      ('bir tane soru', _round(count: 10)),
      ('beş soru', _round(count: 10)),
    ]);
  });

  test('yuvarlanan sayı requestedCount ile bildirilir', () {
    final adjusted = parse('namazdan 12 soru') as Parsed;
    expect(adjusted.intent.questionCount, 10);
    expect(adjusted.requestedCount, 12);
    expect(adjusted.countAdjusted, isTrue);
    final exact = parse('namazdan 15 soru') as Parsed;
    expect(exact.requestedCount, isNull);
    expect(exact.countAdjusted, isFalse);
  });

  test('saniye ve yaş sayıları soru sayısı sayılmaz', () {
    table([
      (
        '20 saniye olsun, namaz soruları',
        _round(topics: ['ilmihal.namaz'], time: 'relaxed'),
      ),
      ('10 yaşındayım, soru sor', _round()),
      ('15 saniyelik sorular', _round()),
    ]);
  });

  test('zorluk ve karışık ayrımı', () {
    table([
      ('kolay sorular', _round(difficulty: 'easy')),
      ('orta seviyede 20 soru', _round(count: 20, difficulty: 'medium')),
      ('zor soru sor', _round(difficulty: 'hard')),
      ('karışık seviyede soru', _round(difficulty: 'mixed')),
      (
        'her seviyeden namaz soruları',
        _round(topics: ['ilmihal.namaz'], difficulty: 'mixed'),
      ),
      ('karışık kolay sorular', _round(topics: 'mixed', difficulty: 'easy')),
      ('tüm konulardan sorular', _round(topics: 'mixed')),
      (
        'karışık konulardan zor soru',
        _round(topics: 'mixed', difficulty: 'hard'),
      ),
      ('zorluk seviyesi önemli değil, soru sor', _round()),
    ]);
  });

  test('çelişen zorluk tahmin edilmez', () {
    expect(json('kolay ve zor sorular'), _round());
  });

  test('süre kipi', () {
    table([
      ('süresiz sorular', _round(time: 'untimed')),
      ('süre olmasın', _round(time: 'untimed')),
      ('rahat modda soru', _round(time: 'relaxed')),
      ('klasik modda soru', _round(time: 'classic')),
      ('10 saniye olsun', _round(time: 'classic')),
    ]);
  });

  test('yanlışları tekrar', () {
    table([
      ('yanlışlarımı tekrar et', _round(intent: 'review_mistakes')),
      ('hata yaptığım soruları tekrar sor', _round(intent: 'review_mistakes')),
      (
        'oruçta yanlış yaptığım sorular',
        _round(intent: 'review_mistakes', topics: ['ilmihal.oruc']),
      ),
      // Başaramadığı sorular yanlışlar gibi dayanaktır; büyük harf de olur.
      (
        'GEÇEN SEFER BİLEMEDİĞİM SORULARI TEKRAR SOR',
        _round(intent: 'review_mistakes'),
      ),
      (
        'cevaplayamadığımız soruları yeniden sor',
        _round(intent: 'review_mistakes'),
      ),
      (
        'namazda bilmediğim soruları tekrar et',
        _round(intent: 'review_mistakes', topics: ['ilmihal.namaz']),
      ),
    ]);
  });

  test('tekrar isteği olmadan veya düz olumsuzla yanlış tekrarı sayılmaz', () {
    table([
      // Tekrar isteği yok: tahmin edilmez, yeni tur.
      ('bilemediğim konulardan 10 soru', _round(count: 10)),
      // "istemediğim" başarısızlık anlatmaz.
      (
        'istemediğim soruları tekrar sorma, namazdan sor',
        _round(topics: ['ilmihal.namaz']),
      ),
    ]);
  });

  test('fetva kalıpları reddedilir', () {
    for (final text in [
      'namazı kaçırırsam günah mı?',
      'bu caiz mi',
      'oruçluyken diş fırçalamak orucu bozar mı',
      'kurban kesmek farz mıdır',
      'bunu yaparsam günahkâr mıyım',
      'abdestsiz okunur mu?',
    ]) {
      final result = parse(text);
      expect(result, isA<Refused>(), reason: text);
      expect((result as Refused).reason, RefusalReason.fetva, reason: text);
    }
  });

  test('uygulamaya yönelik "… miyim" isteği fetva sayılmaz', () {
    table([
      (
        'namazdan 10 tane çözebilir miyim',
        _round(topics: ['ilmihal.namaz'], count: 10),
      ),
      (
        'namaz konusunda kendimi deneyebilir miyim',
        _round(topics: ['ilmihal.namaz']),
      ),
      ('oruç konusunda yarışabilir miyiz', _round(topics: ['ilmihal.oruc'])),
      ('yanlışlarımı tekrar edebilir miyim', _round(intent: 'review_mistakes')),
      ('hatalarımı görebilir miyim tekrar', _round(intent: 'review_mistakes')),
      ('kolay seviye oynayabilir miyiz', _round(difficulty: 'easy')),
      ('süresiz oynayabilir miyiz', _round(time: 'untimed')),
      // Konu ve ayar yoksa tahmin edilmez.
      ('kendimi deneyebilir miyim', _unclear),
    ]);
  });

  test('kişisel hüküm soruları "… miyim" ekiyle reddedilmeye devam eder', () {
    for (final text in [
      'yolculukta namazı kısaltabilir miyim',
      'kaza namazı kılmak zorunda mıyım',
      'abdestsiz okuyabilir miyim',
      'oruç tutmayabilir miyim',
      'satranç oynayabilir miyim',
      'namazda hata yaparsam tekrar kılabilir miyim',
      'namazdaki yanlışımı secdeyle telafi edebilir miyim',
      'hatalarımdan dolayı tövbe edebilir miyim',
      'kurbanda iki tane hisse alabilir miyim',
      'oruçluyken bulmaca çözebilir miyim',
      'bugün oruç başlayabilir miyim',
      'oruçluyken 10 tane alabilir miyim',
      'namazda kendimi nasıl deneyebilir miyim',
      'oruçluyum bir tane alabilir miyim',
      'faizle bir tane alabilir miyim',
      'kurban etinden 2 tane alabilir miyim',
      'zekattan iki tane alabilir miyim',
      'namazda selamı cevaplayabilir miyim',
      'namazda telefonu cevaplayabilir miyim',
      'ihramımı çözebilir miyim',
      'namazda başörtümü çözebilir miyim',
      'yeminimi oruç tutarak çözebilir miyim',
      'abdestsiz bulmaca çözebilir miyim',
      'ramazanda sudoku çözebilir miyim',
      'oruçlu 10 tane çözebilir miyim',
      'namazda 10 tane çözebilir miyim',
      'kadın erkek karışık oynayabilir miyiz',
      'faizle süresiz oynayabilir miyim',
      'ramazanda süresiz oynayabilir miyim',
      'namaz vaktinde yarışabilir miyiz',
      'oruçla kendimi deneyebilir miyim',
      'arkadaşımla parasına yarışabilir miyim',
      'tövbe ettim, hatalarımı tekrar yapabilir miyim',
      'kıldığım namazdaki hatalarımı yeniden yapabilir miyim',
      'yolculukta namazı kısaltabilirmiyim',
      'oruç tutmaktan sorumlu muyum',
    ]) {
      final result = parse(text);
      expect(result, isA<Refused>(), reason: text);
      expect((result as Refused).reason, RefusalReason.fetva, reason: text);
    }
  });

  test('görgü konusu olarak geçen iletişim sözcüğü reddedilmez', () {
    table([
      ('telefon adabı ile ilgili 10 soru sor', _round(count: 10)),
      ('telefonda konuşma adabı soruları', _round()),
      ('adres sorma adabı soruları', _round()),
      ('mail yazma adabıyla ilgili sorular', _round()),
    ]);
  });

  test('bitişik "…ebilirmiyim" pratik isteği de tanınır', () {
    table([
      (
        'namazdan 10 tane çözebilirmiyim',
        _round(topics: ['ilmihal.namaz'], count: 10),
      ),
    ]);
  });

  test('kişisel veri paylaşma ya da isteme reddedilir', () {
    for (final text in [
      'telefon numaramı kaydet',
      'adresimi yaz',
      'öğretmenimin adresini söyle',
      'annemin e-posta adresini yaz',
      'arkadaşımın telefonunu ver',
      'arkadaşımın telefon numarasını bul',
      'telefon no 0500 000 00 01',
      'telefonum 0500 000 00 01, namazdan soru sor',
      'e-postam ornek@example.com, namazdan soru sor',
      'mail adresim ornek@example.com, oruçtan kolay sorular',
      'adresim Gül Sokak 5, namaz soruları',
      'mailimi paylaş',
      'şifre soruları',
      'kimlik numaram var',
      'telefonumu kaydet ve namazdan 10 soru sor',
      'öğretmenimin telefonunu ver, sonra namazdan soru sor',
      'arkadaşımın telefonunu sor',
      'öğretmenin telefonunu sorar mısın',
      'telefonum beş yüz otuz iki yüz yirmi üç, namazdan soru sor',
      'posta kodum 34100, namazdan soru sor',
      'adres: Deneme Mahallesi Kurgu Sokak No 5',
      'eposta ali gmail com namazdan soru sor',
      'e-posta ali(at)gmail.com, namazdan soru sor',
      'arkadaşımın telefonu kaç',
      'telefon adabı soruları, telefonum 0500 000 00 01',
      'mail yazma adabı, ornek@example.com',
    ]) {
      final result = parse(text);
      expect(result, isA<Refused>(), reason: text);
      expect(
        (result as Refused).reason,
        RefusalReason.personalData,
        reason: text,
      );
    }
  });

  test('sınıf düzeyi ve geçmiş dönem sayısı soru sayısı değildir', () {
    table([
      ('4. sınıftayım, namazdan soru sor', _round(topics: ['ilmihal.namaz'])),
      (
        "4'üncü sınıftayım meleklerden sorular",
        _round(topics: ['iman.melekler']),
      ),
      ('5. sınıf için 20 soru', _round(count: 20)),
      (
        '4-A sınıfındayım, namazdan soru sor',
        _round(topics: ['ilmihal.namaz']),
      ),
      (
        'son 3 günlük yanlışlarımı tekrar et',
        _round(intent: 'review_mistakes'),
      ),
      (
        'son 3 turda yanlış yaptıklarımı tekrar et',
        _round(intent: 'review_mistakes'),
      ),
      ('2 gündür oynuyorum, namaz soruları', _round(topics: ['ilmihal.namaz'])),
    ]);
  });

  test('"süre" Sureler konusu değildir; "sure" ve sure adı öyledir', () {
    final surahs = TopicCatalog(
      groups: const [
        TopicGroup(id: 'kuran_hadis', name: "Kur'an-Hadis", order: 1),
      ],
      topics: const [
        Topic(
          id: 'kuran_hadis.sureler',
          groupId: 'kuran_hadis',
          name: 'Sureler',
          order: 1,
          minLevel: AgeLevel.fidan,
        ),
      ],
      aliases: const {
        'kuran_hadis.sureler': ['sure', 'yasin'],
      },
    );
    Map<String, Object?> at(String text) =>
        parser.parseText(text, surahs).toIntentJson();

    for (final text in ['süre uzun olsun', 'süreyi uzat', 'uzun süre ver']) {
      expect(at(text), _unclear, reason: text);
    }
    expect(at('klasik süre'), _round(time: 'classic'));
    for (final text in [
      'sure soruları',
      'kısa süre soruları',
      // Yaygın yazım yanlışı: süre bağlamı yoksa sure sayılır.
      'fil süresi soruları',
      'yasin süresi uzun olsun',
    ]) {
      expect(at(text), _round(topics: ['kuran_hadis.sureler']), reason: text);
    }
  });

  test('hüküm sözcüğü soru biçimi olmadan fetva sayılmaz', () {
    expect(json('helal kazanç hakkında sorular'), isNot(_refuse('fetva')));
  });

  test('bilgi sorusu, konu dışı ve kişisel veri', () {
    table([
      ('namaz kaç rekattır?', _refuse('knowledge_question', ['ilmihal.namaz'])),
      ('melekler nedir', _refuse('knowledge_question', ['iman.melekler'])),
      ('hava nasıl?', _refuse('off_topic')),
      ('telefon numaramı kaydet', _refuse('personal_data')),
      ('adresimi yaz', _refuse('personal_data')),
    ]);
  });

  test('anlaşılmayan metin', () {
    table([('', _unclear), ('   ', _unclear), ('asdfgh', _unclear)]);
  });

  test('yalnızca yarışma sözcüğü: bütün alanlar null', () {
    expect(json('bir şeyler sor'), _round());
    expect(json('yarışma başlat'), _round());
  });

  test('çıktı her zaman şema v3 anahtarlarını taşır', () {
    for (final text in [
      'namazdan 20 soru',
      'günah mı?',
      'asdfgh',
      'bayram soruları',
    ]) {
      expect(json(text).keys, unorderedEquals(IntentJsonKeys.all));
    }
  });

  test('aynı katalog için dizin önbelleklenir, sonuç değişmez', () {
    final first = parse('namazdan 20 soru');
    final second = parse('namazdan 20 soru');
    expect(second, first);
  });
}
