import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_ui/ilim_ui.dart';

/// Galeri ve testlerde kullanılan örnek girdiler. Gerçek isim yoktur: yalnızca
/// uygulamanın otomatik verdiği takma adlar kullanılır.
const sampleEntries = <IyPodiumEntry>[
  IyPodiumEntry(
    name: 'Sabırlı Arı',
    value: '4.820',
    avatar: BuiltInAvatar(AvatarId.kizSacli),
  ),
  IyPodiumEntry(
    name: 'Neşeli Güvercin',
    value: '4.515',
    avatar: BuiltInAvatar(AvatarId.erkekCocuk),
  ),
  IyPodiumEntry(
    name: 'Cesur Kartal',
    value: '4.270',
    avatar: BuiltInAvatar(AvatarId.amblemKubbe),
  ),
];

const sampleRows = <IyQuizReadyRow>[
  IyQuizReadyRow(kind: IyQuizReadyRowKind.topics, value: 'Namaz'),
  IyQuizReadyRow(kind: IyQuizReadyRowKind.count, value: '20'),
  IyQuizReadyRow(
    kind: IyQuizReadyRowKind.difficulty,
    value: 'Orta',
    fromSavedSetting: true,
  ),
  IyQuizReadyRow(
    kind: IyQuizReadyRowKind.mode,
    value: 'Klasik · 10 sn',
    fromSavedSetting: true,
  ),
];
