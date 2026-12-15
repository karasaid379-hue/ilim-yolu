import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Etkin profili değiştiren yolların taraması (`docs/09-gizlilik-ve-magaza.md`
/// §5): profil değiştirme ebeveyn kapısındadır. Kapısız kalabilen geçişler
/// yalnızca şunlardır:
///
/// - açılışta son profilin kendiliğinden açılması (`bootstrap` →
///   `initialProfileProvider`, K2);
/// - yeni profil oluşturulunca o profile geçilmesi (`ActiveProfile.create`;
///   ilk profilden sonra kapı zaten geçilmiştir);
/// - silme sonrası kalan profile düşülmesi (`ActiveProfile.delete`; kapı
///   zaten geçilmiştir).
///
/// Bunların dışında etkin profili değiştiren her çağrı `ActiveProfile.select`
/// üzerinden gider ve [ParentGateAction.switchProfile] kanıtı ister. Kanıtı
/// (`ParentGatePassed`) yalnızca kapı üretir: kurucusu kapının
/// kütüphanesine kapalıdır, test fabrikası (`forTesting`) `lib/` altında
/// yasaktır.
void main() {
  // Testler paket kökünde (packages/ilim_features) koşar.
  final root = Directory('../..');
  final sources = <String, String>{
    for (final dir in [
      ...Directory('${root.path}/packages').listSync().whereType<Directory>(),
      ...Directory('${root.path}/apps').listSync().whereType<Directory>(),
    ])
      if (Directory('${dir.path}/lib').existsSync())
        for (final f
            in Directory('${dir.path}/lib')
                .listSync(recursive: true)
                .whereType<File>()
                .where((f) => f.path.endsWith('.dart')))
          f.path.replaceAll(r'\', '/'): f.readAsStringSync(),
  };

  List<String> filesMatching(RegExp pattern) => [
    for (final e in sources.entries)
      if (pattern.hasMatch(e.value)) e.key.split('/lib/').last,
  ]..sort();

  test('taranacak kaynak bulundu', () {
    expect(sources.keys, contains(endsWith('profile/profile_screen.dart')));
    expect(sources.keys, contains(endsWith('lib/bootstrap.dart')));
  });

  /// [source] içinde `select(` çağrılarının alıcısından önceki metin.
  /// Riverpod sağlayıcı seçicisi (`fooProvider.select((p) => …)`) ve drift
  /// sorgusu (`database.select(tablo)`) profil değiştirmez; geri kalan her
  /// çağrı (alıcı bir değişkene alınmış notifier olsa da) sayılır.
  List<(String, int)> profileSelectCalls() => [
    for (final e in sources.entries)
      for (final m in RegExp(r'\.\s*select\s*\(').allMatches(e.value))
        if (!_isProviderSelect(e.value, m) && !_isDriftSelect(e.value, m))
          (e.key.split('/lib/').last, m.start),
  ];

  test('select yalnızca profil sekmesinin kapılı yolunda çağrılır', () {
    final calls = profileSelectCalls();
    expect(calls.map((c) => c.$1).toSet(), {
      'src/profile/profile_screen.dart',
    }, reason: '$calls');
    final screen = sources.entries
        .firstWhere((e) => e.key.endsWith('profile/profile_screen.dart'))
        .value;
    // Çağrı, kapının verdiği kanıtla ve kapı onayından sonra gelir.
    final confirm = screen.indexOf(
      RegExp(
        r'confirm\(context, ParentGateAction\.switchProfile\);\s*'
        r'if \(passed == null',
      ),
    );
    expect(confirm, greaterThan(0));
    for (final (_, at) in calls) {
      expect(at, greaterThan(confirm));
      expect(
        screen.substring(at, screen.indexOf(')', at)),
        contains('gate: passed'),
      );
    }
  });

  test('tarama değişkene alınmış notifier üzerinden çağrıyı da yakalar', () {
    const sample = '''
final n = ref.read(activeProfileProvider.notifier);
await n
    .select(2, gate: g);
ref.watch(activeProfileProvider.select((p) => p?.id));
final q = _database.select(_database.profiles);
''';
    final matches = RegExp(r'\.\s*select\s*\(').allMatches(sample).toList();
    expect(matches, hasLength(3));
    expect(
      [
        for (final m in matches)
          !_isProviderSelect(sample, m) && !_isDriftSelect(sample, m),
      ],
      [true, false, false],
    );
  });

  test('kapı kanıtını yalnızca kapı üretir', () {
    // Her biçim: `ParentGatePassed(`, `ParentGatePassed._(`,
    // `ParentGatePassed.forTesting(`, `ParentGatePassed.new` (yırtma).
    final construct = RegExp(
      r'ParentGatePassed\s*(\.\s*(\w+)\s*)?(\(|\b(?=\s*[,;)]))',
    );
    final files = <String, List<String>>{};
    for (final e in sources.entries) {
      for (final m in construct.allMatches(e.value)) {
        final ctor = m.group(2);
        if (ctor == null && m.group(3) != '(') continue; // tür adı
        files
            .putIfAbsent(e.key.split('/lib/').last, () => [])
            .add(ctor ?? '(varsayılan)');
      }
    }
    expect(files.keys, ['src/parent_gate/parent_gate_dialog.dart']);
    // Kapının kütüphanesinde: iki kurucu bildirimi ve kapıdaki tek üretim.
    expect(files.values.single..sort(), ['_', '_', 'forTesting']);
    final dialog = sources.entries
        .firstWhere((e) => e.key.endsWith('parent_gate_dialog.dart'))
        .value;
    expect(dialog, contains('ParentGatePassed._(action)'));
    expect(dialog, contains('@visibleForTesting'));
  });

  test('test fabrikası lib/ altında kullanılmaz', () {
    expect(
      [
        for (final e in sources.entries)
          for (final _ in RegExp(r'\bforTesting\b').allMatches(e.value))
            e.key.split('/lib/').last,
      ],
      ['src/parent_gate/parent_gate_dialog.dart'],
      reason: 'yalnızca bildirim',
    );
  });

  test('son kullanılan profili yazan (markUsed) yalnızca ActiveProfile', () {
    expect(filesMatching(RegExp(r'\.markUsed\(')), [
      'src/session/profile_providers.dart',
    ]);
  });

  test('açılış profili yalnızca bootstrap verir (K2)', () {
    expect(filesMatching(RegExp(r'initialProfileProvider\.overrideWith')), [
      'bootstrap.dart',
    ]);
  });

  test('etkin profilin durumunu yalnızca ActiveProfile değiştirir', () {
    // Riverpod 3'te dışarıdan `state =` yazılamaz (korumalı); başka bir
    // sağlayıcı ya da ekran etkin profili kendisi kuramaz.
    expect(filesMatching(RegExp(r'class \w+ extends Notifier<Profile\?>')), [
      'src/session/profile_providers.dart',
    ]);
  });
}

bool _isProviderSelect(String source, RegExpMatch m) {
  final before = source.substring(0, m.start).trimRight();
  final after = source.substring(m.end).trimLeft();
  return before.endsWith('Provider') && after.startsWith('(');
}

bool _isDriftSelect(String source, RegExpMatch m) =>
    RegExp(r'[dD]atabase$').hasMatch(source.substring(0, m.start).trimRight());
