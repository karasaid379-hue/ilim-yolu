import 'package:ilim_core/ilim_core.dart';

/// Testler için küçük katalog (kimlikler gerçek ağaçtakilerle aynı).
TopicCatalog testCatalog() => TopicCatalog(
  groups: const [
    TopicGroup(id: 'ilmihal', name: 'İlmihal', order: 1),
    TopicGroup(id: 'iman', name: 'İman', order: 2),
    TopicGroup(id: 'risale', name: 'Risale-i Nur', order: 3),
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
      id: 'ilmihal.abdest',
      groupId: 'ilmihal',
      name: 'Abdest ve temizlik',
      order: 3,
      minLevel: AgeLevel.fidan,
    ),
    Topic(
      id: 'iman.melekler',
      groupId: 'iman',
      name: 'Melekler',
      order: 4,
      minLevel: AgeLevel.fidan,
    ),
    Topic(
      id: 'risale.sozler',
      groupId: 'risale',
      name: 'Sözler',
      order: 5,
      minLevel: AgeLevel.genc,
    ),
  ],
  aliases: const {
    'ilmihal': ['ilmihal', 'ibadet', 'fıkıh'],
    'iman': ['iman', 'inanç'],
    'risale': ['risale-i nur', 'risale'],
    'ilmihal.namaz': ['namaz', 'vakit', 'rekat'],
    'ilmihal.oruc': ['oruç', 'ramazan'],
    'ilmihal.abdest': ['abdest', 'gusül'],
    'iman.melekler': ['melek', 'cebrail'],
    'risale.sozler': ['söz', 'sözler'],
  },
);

/// Yetişkin seviyesinde bağlam.
IntentContext testContext([TopicCatalog? catalog]) => IntentContext(
  level: AgeLevel.yetiskin,
  savedSettings: ProfileSettings(),
  catalog: catalog ?? testCatalog(),
);

/// Şema v3 niyet JSON'u.
Map<String, Object?> intentJson({
  String intent = 'create_round',
  Object? topics,
  int? count,
  String? difficulty,
  String? timeMode,
  String? refusal,
}) => {
  'intent': intent,
  'topics': topics,
  'question_count': count,
  'difficulty': difficulty,
  'time_mode': timeMode,
  'refusal_reason': refusal,
};

/// Modelin JSON'unu istemcide doğrular (llm kaynaklı).
IntentParseResult model(Map<String, Object?> json, [TopicCatalog? catalog]) {
  final validation = IntentValidator(catalog ?? testCatalog())
      .validate(json, source: IntentSource.llm);
  return (validation as IntentAccepted).result;
}
