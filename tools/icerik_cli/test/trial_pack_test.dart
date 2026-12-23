import 'dart:convert';
import 'dart:io';

import 'package:icerik_cli/icerik_cli.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

import 'support.dart';

/// Deneme paketi (A7 Parça 5): üretim ve `verify-pack --deneme`.
void main() {
  late ContentReport report;

  setUpAll(() => report = checkContent(repoRoot));

  Future<Directory> build() async {
    final out = tempDirectory();
    final result = await runCli([
      '--root',
      repoRoot.path,
      'build-trial',
      '--out',
      out.path,
    ]);
    expect(result.code, exitOk, reason: result.err);
    return out;
  }

  Map<String, Object?> manifestOf(Directory pack) =>
      jsonDecode(File(p.join(pack.path, manifestFileName)).readAsStringSync())
          as Map<String, Object?>;

  void writeManifest(Directory pack, Map<String, Object?> json) =>
      File(p.join(pack.path, manifestFileName))
          .writeAsStringSync(jsonEncode(json));

  test('yapay sorular: en az 300, her grup ve zorluk dolu', () {
    final catalog = report.tree!.catalog;
    final questions = trialQuestions(catalog);

    expect(questions.length, greaterThanOrEqualTo(300));
    expect({for (final q in questions) q.id}, hasLength(questions.length));
    expect({
      for (final q in questions) q.data['soru'],
    }, hasLength(questions.length));
    expect(questions.every((q) => q.id.startsWith(trialIdPrefix)), isTrue);
    for (final group in catalog.groups) {
      for (final difficulty in [
        Difficulty.easy,
        Difficulty.medium,
        Difficulty.hard,
      ]) {
        expect(
          questions.where(
            (q) =>
                catalog.topicById(q.topicId)!.groupId == group.id &&
                q.difficulty == difficulty,
          ),
          hasLength(trialQuestionsPerCell),
          reason: '${group.id} $difficulty',
        );
      }
    }
    // Uygulamanın gerileme akışındaki konu boş kalmaz.
    expect(questions.where((q) => q.topicId == 'ilmihal.namaz'), isNotEmpty);
    // Cevaplar doğru toplamadır.
    final sum = RegExp(r'(\d+) \+ (\d+)');
    for (final q in questions) {
      final match = sum.firstMatch(q.data['soru']! as String)!;
      final choices = q.data['siklar']! as List<String>;
      expect(
        choices[q.data['dogru']! as int],
        '${int.parse(match[1]!) + int.parse(match[2]!)}',
      );
    }
  });

  test('paket trial işaretli, dev değil ve deterministik', () async {
    final first = await build();
    final second = await build();

    final manifest = manifestOf(first);
    expect(manifest['trial'], isTrue);
    expect(manifest['dev'], isFalse);
    for (final name in [contentDbFileName, manifestFileName]) {
      expect(
        File(p.join(first.path, name)).readAsBytesSync(),
        File(p.join(second.path, name)).readAsBytesSync(),
        reason: name,
      );
    }
  });

  test('verify-pack --deneme kabul eder; yayın kipi reddeder', () async {
    final pack = await build();

    final trial = await runCli([
      '--root',
      repoRoot.path,
      'verify-pack',
      '--deneme',
      pack.path,
    ]);
    expect(trial.code, exitOk, reason: trial.err);
    expect(trial.out, contains('yayına giremez'));

    final release = await runCli([
      '--root',
      repoRoot.path,
      'verify-pack',
      pack.path,
    ]);
    expect(release.code, exitFailure);
    expect(release.err, contains('(trial)'));
  });

  test('--deneme: trial işareti silinmiş manifest reddedilir', () async {
    final pack = await build();
    writeManifest(pack, {...manifestOf(pack), 'trial': false});

    final result = await verifyPack(pack.path, report, trial: true);

    expect(result.problems.join('\n'), contains('işaretli değil'));
  });

  test('--deneme: oynanmış özetler reddedilir', () async {
    final pack = await build();
    writeManifest(pack, {
      ...manifestOf(pack),
      'sha256': '0' * 64,
      'contentHash': '1' * 64,
    });

    final all = (await verifyPack(
      pack.path,
      report,
      trial: true,
    )).problems.join('\n');

    expect(all, contains('sha256'));
    expect(all, contains('contentHash veritabanı içeriğiyle uyuşmuyor'));
  });

  test('--deneme: trial yazılmış başka içerik reddedilir', () async {
    // Özetleri kendi içinde tutarlı ama yapay sorular olmayan paket.
    final out = tempDirectory();
    await buildPack(
      catalog: report.tree!.catalog,
      questions: trialQuestions(report.tree!.catalog).sublist(1),
      out: out,
      includeDrafts: false,
      packVersion: defaultPackVersion,
      createdAt: trialCreatedAt,
      trial: true,
    );

    final all = (await verifyPack(
      out.path,
      report,
      trial: true,
    )).problems.join('\n');

    expect(all, contains('deneme soruları'));
    expect(all, contains('contentHash deneme paketiyle uyuşmuyor'));
  });

  test('build-trial paket sürümünü yazar ve --deneme doğrular', () async {
    final out = tempDirectory();
    final built = await runCli([
      '--root',
      repoRoot.path,
      'build-trial',
      '--pack-version',
      '0.0.0-deneme',
      '--out',
      out.path,
    ]);
    expect(built.code, exitOk, reason: built.err);
    expect(manifestOf(out)['packVersion'], '0.0.0-deneme');
    expect((await verifyPack(out.path, report, trial: true)).problems, isEmpty);
  });

  test('build-trial --out olmadan kullanım hatası', () async {
    final result = await runCli(['--root', repoRoot.path, 'build-trial']);

    expect(result.code, exitUsage);
  });
}
