import 'package:ilim_core/ilim_core.dart';

/// Ayrıştırıcı ve çözümleyici testleri için adlı ve takma adlı küçük katalog.
/// Kimlikler ve seviyeler gerçek ağaçtakilerle (content/schema/konu-agaci.yaml)
/// aynıdır; takma adlar ise kısaltılmış bir seçkidir. Gerçek ağaçla ölçüm
/// `tools/icerik_cli/test/niyet_olcum_test.dart`'tadır.
TopicCatalog aliasCatalog() => TopicCatalog(
  groups: const [
    TopicGroup(id: 'ilmihal', name: 'İlmihal', order: 1),
    TopicGroup(id: 'iman', name: 'İman', order: 2),
    TopicGroup(id: 'risale', name: 'Risale-i Nur', order: 3),
    TopicGroup(id: 'siyer_ahlak', name: 'Siyer-Ahlak', order: 4),
  ],
  topics: const [
    Topic(
      id: 'ilmihal.namaz',
      groupId: 'ilmihal',
      name: 'Namaz',
      order: 1,
      minLevel: AgeLevel.fidan,
    ),
    Topic(
      id: 'ilmihal.oruc',
      groupId: 'ilmihal',
      name: 'Oruç',
      order: 2,
      minLevel: AgeLevel.fidan,
    ),
    Topic(
      id: 'ilmihal.hac',
      groupId: 'ilmihal',
      name: 'Hac ve umre',
      order: 3,
      minLevel: AgeLevel.filiz,
    ),
    Topic(
      id: 'ilmihal.kurban',
      groupId: 'ilmihal',
      name: 'Kurban',
      order: 4,
      minLevel: AgeLevel.filiz,
    ),
    Topic(
      id: 'iman.esaslar',
      groupId: 'iman',
      name: 'İman esasları',
      order: 5,
      minLevel: AgeLevel.fidan,
    ),
    Topic(
      id: 'iman.melekler',
      groupId: 'iman',
      name: 'Melekler',
      order: 6,
      minLevel: AgeLevel.fidan,
    ),
    Topic(
      id: 'risale.sozler',
      groupId: 'risale',
      name: 'Sözler',
      order: 7,
      minLevel: AgeLevel.genc,
    ),
    Topic(
      id: 'risale.hayat',
      groupId: 'risale',
      name: "Bediüzzaman'ın hayatı",
      order: 8,
      minLevel: AgeLevel.filiz,
    ),
    Topic(
      id: 'siyer_ahlak.siyer',
      groupId: 'siyer_ahlak',
      name: 'Peygamberimizin hayatı',
      order: 9,
      minLevel: AgeLevel.fidan,
    ),
    Topic(
      id: 'siyer_ahlak.dini_gunler',
      groupId: 'siyer_ahlak',
      name: 'Dini günler ve geceler',
      order: 10,
      minLevel: AgeLevel.fidan,
    ),
  ],
  aliases: const {
    'ilmihal': ['ilmihal', 'ibadet', 'fıkıh'],
    'iman': ['iman', 'inanç'],
    'risale': ['risale-i nur', 'risale'],
    'ilmihal.namaz': ['namaz', 'vakit', 'rekat'],
    'ilmihal.oruc': ['oruç', 'ramazan'],
    'ilmihal.hac': ['hac', 'umre', 'kabe'],
    'ilmihal.kurban': ['kurban', 'bayram'],
    'iman.esaslar': ['iman', 'âmentü'],
    'iman.melekler': ['melek', 'cebrail'],
    'risale.sozler': ['söz', 'sözler'],
    'risale.hayat': ['bediüzzaman', 'said nursi', 'hayat'],
    'siyer_ahlak.siyer': ['siyer', 'peygamberimiz', 'hicret'],
    'siyer_ahlak.dini_gunler': ['kandil', 'bayram'],
  },
);
