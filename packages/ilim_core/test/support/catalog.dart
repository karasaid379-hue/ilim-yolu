import 'package:ilim_core/ilim_core.dart';

/// Gerçek konu ağacının (content/schema/konu-agaci.yaml) testte gereken
/// parçası: değerlendirme setindeki kimlikler ve iki grupta aynı kısa adı
/// taşıyan `peygamberler`.
TopicCatalog testCatalog() {
  final groups = ['ilmihal', 'iman', 'risale', 'kuran_hadis', 'siyer_ahlak'];
  const topics = {
    'ilmihal.islamin_sartlari': AgeLevel.fidan,
    'ilmihal.namaz': AgeLevel.fidan,
    'ilmihal.oruc': AgeLevel.fidan,
    'ilmihal.abdest': AgeLevel.fidan,
    'ilmihal.zekat': AgeLevel.filiz,
    'ilmihal.hac': AgeLevel.filiz,
    'ilmihal.kurban': AgeLevel.filiz,
    'iman.esma': AgeLevel.filiz,
    'iman.melekler': AgeLevel.fidan,
    'iman.peygamberler': AgeLevel.fidan,
    'iman.ahiret': AgeLevel.filiz,
    'iman.kader': AgeLevel.genc,
    'risale.sozler': AgeLevel.genc,
    'risale.mektubat': AgeLevel.genc,
    'risale.lemalar': AgeLevel.genc,
    'risale.hayat': AgeLevel.filiz,
    'kuran_hadis.kuran': AgeLevel.fidan,
    'kuran_hadis.sureler': AgeLevel.fidan,
    'kuran_hadis.hadis': AgeLevel.filiz,
    'kuran_hadis.dualar': AgeLevel.fidan,
    'siyer_ahlak.siyer': AgeLevel.fidan,
    'siyer_ahlak.peygamberler': AgeLevel.filiz,
    'siyer_ahlak.ahlak': AgeLevel.fidan,
    'siyer_ahlak.dini_gunler': AgeLevel.fidan,
  };
  return TopicCatalog(
    groups: [
      for (final (index, id) in groups.indexed)
        TopicGroup(id: id, name: id, order: index),
    ],
    topics: [
      for (final (index, MapEntry(key: id, value: level))
          in topics.entries.indexed)
        Topic(
          id: id,
          groupId: id.split('.').first,
          name: id,
          order: index,
          minLevel: level,
        ),
    ],
  );
}
