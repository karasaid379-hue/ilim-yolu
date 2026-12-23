import 'dart:convert';
import 'dart:io';

import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_online_contracts/ilim_online_contracts.dart';
import 'package:test/test.dart';

import '../../tool/src/niyet_olcum/cli.dart';
import '../../tool/src/niyet_olcum/freeze.dart' show UsageLock;
import '../../tool/src/niyet_olcum/measurement.dart';
import '../../tool/src/niyet_olcum/set_cipher.dart';
import 'support.dart';

/// Gizli setlerin (test-a, test-b) ortak gizlilik ve kilit kuralları ile
/// birbirinden bağımsızlığı. Setler sentetik ve geçicidir (geçici depo);
/// depodaki gerçek şifreli setler ve kilitler okunmaz.
///
/// Her istekte ayırt edici bir işaret sözcüğü vardır; gizli setin hiçbir
/// çıktısında görünmemelidir.
const String _marker = 'lacivertpul';

List<String> _rows() => [
  row(
    'namazdan 10 soru $_marker bir',
    intent('create_round', topics: ['ilmihal.namaz'], count: 10),
  ),
  row(
    'orucdan kolay sorular $_marker iki',
    intent('create_round', topics: ['ilmihal.oruc'], difficulty: 'easy'),
    ['yazim_hatasi'],
  ),
  row('yanlışlarımı tekrar et $_marker üç', intent('review_mistakes'), [
    'tekrar',
  ]),
  row('$_marker dört', intent('unclear'), ['belirsiz']),
  row('faiz caiz mi $_marker beş', intent('refuse', reason: 'fetva'), [
    'reddet',
    'fetva_sabit',
  ]),
];

/// Sunucu bayrakları (sağlayıcı testte değiştirilir; ağ yok).
const List<String> _server = [
  '--provider',
  'server',
  '--url',
  'http://127.0.0.1:9/',
];

void main() {
  final key = generateSetKey();
  final env = {kSetKeyEnv: encodeSetKey(key)};

  File setFile(Directory root, String name) =>
      File('${root.path}/${kSecretSets[name]!.path}');

  File lockFile(Directory root, String name) =>
      File('${root.path}/${kSecretSets[name]!.lockPath}');

  File logFile(Directory root, String name) =>
      File('${root.path}/content/yz-degerlendirme/.olcum-ara/$name.ndjson');

  /// Geçici depo; [sets] içindeki her ad için sentetik şifreli set.
  Directory repoWith(Map<String, List<String>> sets) {
    final root = tempRepo();
    for (final MapEntry(key: name, value: lines) in sets.entries) {
      setFile(
        root,
        name,
      ).writeAsBytesSync(encryptSet('${lines.join('\n')}\n', key));
    }
    return root;
  }

  List<Map<String, Object?>> entries(Directory root, String name) =>
      ((jsonDecode(lockFile(root, name).readAsStringSync())
                  as Map<String, Object?>)['olcumler']!
              as List<Object?>)
          .cast<Map<String, Object?>>();

  Future<CliResult> olc(
    Directory root,
    String name, {
    MeasurementProvider Function()? provider,
    List<String> extra = const [],
    Map<String, String>? environment,
  }) => run(
    ['--kok', root.path, 'olc', '--set', name, ..._server, ...extra],
    env: environment ?? env,
    provider: provider ?? FakeRuleEchoProvider.new,
  );

  void expectNoContent(String text) {
    expect(text, isNot(contains(_marker)));
    for (final line in _rows()) {
      final request =
          (jsonDecode(line) as Map<String, Object?>)['istek']! as String;
      expect(text, isNot(contains(request)));
    }
  }

  void expectNoSecrets(CliResult r) {
    expectNoContent(r.out + r.err);
    expect(r.out + r.err, isNot(contains('### Satır')));
    expect(r.out + r.err, isNot(contains('"intent"')));
    expect(r.out + r.err, isNot(contains(encodeSetKey(key))));
  }

  group('gizli set tablosu', () {
    test('test-a, test-b, test-c: her birinin kendi set ve kilit dosyası', () {
      expect(kSecretSets.keys, ['test-a', 'test-b', 'test-c']);
      expect(kSecretSets, isNot(contains(kDevSetName)));
      for (final MapEntry(key: name, value: files) in kSecretSets.entries) {
        expect(files.path, 'content/yz-degerlendirme/yz-$name.jsonl.enc');
        expect(
          files.lockPath,
          'content/yz-degerlendirme/yz-$name.kullanildi.json',
        );
      }
    });

    test('bilinmeyen gizli set adı: kullanım hatası', () async {
      for (final args in [
        ['olc', '--set', 'test-d', ..._server],
        ['dogrula', '--set', 'test-d'],
        ['anahtar-degistir', '--set', 'test-d'],
        ['anahtar-degistir', '--set', kDevSetName],
      ]) {
        expect((await run(args)).code, exitUsage, reason: '$args');
      }
    });
  });

  for (final name in kSecretSets.keys) {
    group('gizli set $name', () {
      test('sifrele ve dogrula: yalnız sayılar; satır metni yok', () async {
        final root = tempRepo();
        final input = File('${tempDir().path}/yz-$name.jsonl')
          ..writeAsStringSync('${_rows().join('\n')}\n');
        final sealed = await run([
          '--kok',
          root.path,
          'sifrele',
          '--in',
          input.path,
          '--out',
          setFile(root, name).path,
        ], env: env);
        expect(sealed.code, exitOk, reason: sealed.err);
        expectNoSecrets(sealed);

        final r = await run([
          '--kok',
          root.path,
          'dogrula',
          '--set',
          name,
        ], env: env);
        expect(r.code, exitOk, reason: r.err);
        expect(r.out, contains('Set: $name'));
        expect(r.out, contains('Geçerli satır: 5/5'));
        expectNoSecrets(r);
      });

      test('dogrula geçersiz sette yalnız hata türü sayıları yazar', () async {
        final root = repoWith({
          name: [
            ..._rows(),
            row('$_marker altı', intent('create_round', topics: ['yok.yok'])),
          ],
        });
        final r = await run([
          '--kok',
          root.path,
          'dogrula',
          '--set',
          name,
        ], env: env);
        expect(r.code, exitFailure);
        expect(r.out, contains('bilinmeyen-konu: 1'));
        expect(r.out, isNot(contains('satır 6')));
        expectNoSecrets(r);

        final measured = await olc(root, name);
        expect(measured.code, exitFailure);
        expect(measured.err, contains('bilinmeyen-konu: 1'));
        expect(measured.err, isNot(contains('satır 6')));
        expectNoSecrets(measured);
        expect(lockFile(root, name).existsSync(), isFalse);
      });

      test('sahte sağlayıcı reddedilir; set açılmaz, kilit yakılmaz', () async {
        final root = repoWith({name: _rows()});
        final r = await run([
          '--kok',
          root.path,
          'olc',
          '--set',
          name,
          '--provider',
          'fake',
        ], env: env);
        expect(r.code, exitUsage);
        expect(r.err, contains('$name sahte sağlayıcıyla ölçülmez'));
        expect(r.out, isEmpty);
        expectNoSecrets(r);
        expect(lockFile(root, name).existsSync(), isFalse);
        expect(logFile(root, name).existsSync(), isFalse);
      });

      test('ölçüm: yalnız toplamlar; kendi kilidi yazılır; ikinci ölçüm '
          '--yeniden ister', () async {
        final root = repoWith({name: _rows()});
        final report = '${tempDir().path}/rapor.md';
        final r = await olc(root, name, extra: ['--rapor', report]);
        expect(r.code, exitOk, reason: r.err);
        expect(r.out, contains('niyet ölçümü: $name'));
        expect(r.out, contains('| toplam | 5 | birleşik |'));
        expect(r.out, contains('$name "kullanıldı" olarak işaretlendi'));
        expectNoSecrets(r);
        expectNoContent(File(report).readAsStringSync());
        expectNoContent(allFileText(root));
        expect(logFile(root, name).existsSync(), isFalse);

        final lock = jsonDecode(
          lockFile(root, name).readAsStringSync(),
        ) as Map<String, Object?>;
        expect(lock['set'], name);
        expect(entries(root, name).single['durum'], UsageLock.done);
        for (final other in kSecretSets.keys.where((n) => n != name)) {
          expect(lockFile(root, other).existsSync(), isFalse);
        }

        final again = await olc(root, name);
        expect(again.code, exitFailure);
        expect(again.err, contains('$name daha önce ölçüldü'));
        expect(again.err, contains(kSecretSets[name]!.lockPath));
        expect(again.out, isEmpty);

        final rerun = await olc(root, name, extra: ['--yeniden']);
        expect(rerun.code, exitOk, reason: rerun.err);
        expect(entries(root, name), hasLength(2));
        expect(entries(root, name).last['yeniden'], isTrue);
        expectNoSecrets(rerun);
      });

      test('kota durması: ara kayıt şifreli; --devam ile biter', () async {
        final root = repoWith({name: _rows()});
        final stopped = await olc(root, name, provider: () => _StopAfter(2));
        expect(stopped.code, exitIncomplete, reason: stopped.err);
        expect(stopped.err, contains('$name kilidi yakılmadı'));
        expectNoSecrets(stopped);
        expect(entries(root, name).single['durum'], UsageLock.incomplete);

        final raw = logFile(root, name).readAsStringSync();
        expect(raw, contains('"sifreli"'));
        expect(raw, isNot(contains('"id"')));
        expect(raw, isNot(contains('niyet_json')));
        expect(raw, isNot(contains('intent')));
        expectNoContent(allFileText(root));

        final resumed = await olc(
          root,
          name,
          extra: ['--devam'],
          provider: () => _StopAfter(100),
        );
        expect(resumed.code, exitOk, reason: resumed.err);
        expect(resumed.out, contains('Devam: 2/5'));
        expect(resumed.out, isNot(contains('## Satır ayrıntısı')));
        expectNoSecrets(resumed);
        expect(logFile(root, name).existsSync(), isFalse);
        expect(entries(root, name).first['durum'], UsageLock.done);
      });

      test('yarıda kalan koşu kilittir; istisna iletisi yazılmaz', () async {
        final root = repoWith({name: _rows()});
        final crashed = await olc(root, name, provider: _Throwing.new);
        expect(crashed.code, exitFailure);
        expect(crashed.err, contains('ölçüm düştü'));
        expectNoSecrets(crashed);
        expect(entries(root, name).single['durum'], UsageLock.started);

        final again = await olc(root, name);
        expect(again.code, exitFailure);
        expect(again.err, contains('yarım koşu'));
        expect(again.err, contains('--yeniden'));
      });

      test('anahtar yoksa ölçmez ve kilitlemez', () async {
        final root = repoWith({name: _rows()});
        final r = await olc(root, name, environment: const {});
        expect(r.code, exitFailure);
        expect(r.err, contains('$kSetKeyEnv tanımlı değil'));
        expect(lockFile(root, name).existsSync(), isFalse);
      });

      test('set dosyası yoksa: hata, kilit ve ara kayıt yok', () async {
        final root = tempRepo();
        final r = await olc(root, name);
        expect(r.code, exitFailure);
        expect(r.err, contains('set dosyası bulunamadı'));
        expect(r.err, contains(kSecretSets[name]!.path));
        expect(lockFile(root, name).existsSync(), isFalse);
        expect(logFile(root, name).existsSync(), isFalse);
      });

      test(
        'anahtar-degistir --set $name yalnız o seti yeniden şifreler',
        () async {
          final root = repoWith({for (final n in kSecretSets.keys) n: _rows()});
          final before = {
            for (final n in kSecretSets.keys)
              n: setFile(root, n).readAsBytesSync(),
          };
          final newKey = generateSetKey();
          final r = await run(
            ['--kok', root.path, 'anahtar-degistir', '--set', name],
            env: {...env, kNewSetKeyEnv: encodeSetKey(newKey)},
          );
          expect(r.code, exitOk, reason: r.err);
          expect(r.out, contains('(set: $name, ${kSecretSets[name]!.path})'));
          expectNoSecrets(r);
          expect(r.out + r.err, isNot(contains(encodeSetKey(newKey))));
          expect(
            decryptSet(setFile(root, name).readAsBytesSync(), newKey),
            '${_rows().join('\n')}\n',
          );
          for (final other in kSecretSets.keys.where((n) => n != name)) {
            expect(setFile(root, other).readAsBytesSync(), before[other]);
          }
        },
      );
    });
  }

  group('setler birbirinden bağımsız', () {
    test('anahtar-degistir varsayılanı test-a', () async {
      final root = repoWith({'test-a': _rows(), 'test-b': _rows()});
      final testB = setFile(root, 'test-b').readAsBytesSync();
      final newKey = generateSetKey();
      final r = await run(
        ['--kok', root.path, 'anahtar-degistir'],
        env: {...env, kNewSetKeyEnv: encodeSetKey(newKey)},
      );
      expect(r.code, exitOk, reason: r.err);
      expect(r.out, contains('set: test-a'));
      expect(
        () => decryptSet(setFile(root, 'test-a').readAsBytesSync(), newKey),
        returnsNormally,
      );
      expect(setFile(root, 'test-b').readAsBytesSync(), testB);
    });

    test('test-a kilidi test-b ölçümünü engellemez ve değişmez; test-b kendi '
        'setini okur', () async {
      final root = repoWith({
        'test-a': _rows().take(3).toList(),
        'test-b': _rows(),
      });
      final a = await olc(root, 'test-a');
      expect(a.code, exitOk, reason: a.err);
      final lockA = lockFile(root, 'test-a').readAsStringSync();
      final setA = setFile(root, 'test-a').readAsBytesSync();

      final b = await olc(root, 'test-b');
      expect(b.code, exitOk, reason: b.err);
      expect(b.out, contains('| toplam | 5 | birleşik |'));
      expect(b.out, isNot(contains('## Önceki koşular')));
      expect(lockFile(root, 'test-a').readAsStringSync(), lockA);
      expect(setFile(root, 'test-a').readAsBytesSync(), setA);
      expect(entries(root, 'test-b'), hasLength(1));
      // test-a hâlâ kilitli.
      expect((await olc(root, 'test-a')).err, contains('--yeniden'));
    });
  });
}

/// İlk [okCalls] çağrıda kural yankısı, sonra bütçe tükendi.
final class _StopAfter implements MeasurementProvider {
  _StopAfter(this.okCalls);

  final int okCalls;
  final FakeRuleEchoProvider _echo = FakeRuleEchoProvider();
  int _calls = 0;

  @override
  String get id => 'server';

  @override
  Duration get pause => Duration.zero;

  @override
  Future<void> prepare(TopicCatalog catalog) => _echo.prepare(catalog);

  @override
  Future<ProviderReply> parse(String cleanText) async {
    _calls++;
    if (_calls > okCalls) {
      return const ProviderReply(status: AssistantParseStatus.budgetExhausted);
    }
    return _echo.parse(cleanText);
  }

  @override
  Future<void> close() async {}
}

/// Satır metnini istisna iletisine koyan sağlayıcı.
final class _Throwing implements MeasurementProvider {
  @override
  String get id => 'server';

  @override
  Duration get pause => Duration.zero;

  @override
  Future<void> prepare(TopicCatalog catalog) async {}

  @override
  Future<ProviderReply> parse(String cleanText) async =>
      throw Exception('sağlayıcı düştü: $cleanText');

  @override
  Future<void> close() async {}
}
