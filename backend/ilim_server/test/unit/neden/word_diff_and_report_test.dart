import 'package:ilim_server/src/neden/review_report.dart';
import 'package:ilim_server/src/neden/sade_checks.dart';
import 'package:ilim_server/src/neden/word_diff.dart';
import 'package:test/test.dart';

/// B5 görev 47: elle yazılmış sözcük farkı ve yan yana HTML rapor.
void main() {
  group('wordDiff', () {
    test('belirteçlerin birleşimi metni birebir verir', () {
      const text = "Kurgu Kenti'nde  iki kardeş, \"alıntı\" ve 3.5 top!";
      expect(tokenize(text).join(), text);
      expect(tokenize(text), contains("Kenti'nde"));
    });

    test('aynı metin tek eşit parça', () {
      expect(wordDiff('a b c', 'a b c'), [
        const DiffPart(DiffKind.equal, 'a b c'),
      ]);
    });

    test('ekleme ve silme; iki taraf metni geri kurulur', () {
      const before = 'Kardeşler her sabah komşulara yardım eder.';
      const after = 'Kardeşler komşulara hep yardım eder.';
      final diff = wordDiff(before, after);
      String rebuild(Set<DiffKind> kinds) => [
        for (final p in diff)
          if (kinds.contains(p.kind)) p.text,
      ].join();
      expect(rebuild({DiffKind.equal, DiffKind.delete}), before);
      expect(rebuild({DiffKind.equal, DiffKind.insert}), after);
      expect(
        diff.where((p) => p.kind == DiffKind.delete).map((p) => p.text.trim()),
        contains('her sabah'),
      );
      expect(
        diff.where((p) => p.kind == DiffKind.insert).map((p) => p.text.trim()),
        contains('hep'),
      );
    });

    test('boş metinler', () {
      expect(wordDiff('', ''), isEmpty);
      expect(wordDiff('', 'yeni'), [const DiffPart(DiffKind.insert, 'yeni')]);
      expect(wordDiff('eski', ''), [const DiffPart(DiffKind.delete, 'eski')]);
    });

    test('ardışık aynı tür parçalar birleştirilir', () {
      final diff = wordDiff('a b', 'c d');
      for (var i = 1; i < diff.length; i++) {
        expect(diff[i].kind, isNot(diff[i - 1].kind));
      }
    });
  });

  group('inceleme raporu', () {
    ReviewInput input({
      String original = 'Kardeşler her sabah yardım eder.',
      String sade = 'Kardeşler yardım eder.',
      String id = 'ahlak-0001',
      List<String> sources = const ['eser: Örnek Kitap, sayfa: 12'],
    }) => ReviewInput(
      questionId: id,
      questionText: 'Örnek soru?',
      sources: sources,
      providerId: 'fake',
      modelId: 'model-x',
      promptVersion: 'neden_sade_v1',
      original: original,
      sade: sade,
      checks: checkSade(original: original, sade: sade),
      sensitive: false,
      createdAt: DateTime.utc(2026, 12, 19, 10),
    );

    test('kaynak, soru kimliği, model, istem sürümü ve uyarı', () {
      final html = renderReviewReport(input());
      expect(html, contains('ahlak-0001'));
      expect(html, contains('Örnek Kitap'));
      expect(html, contains('model-x'));
      expect(html, contains('neden_sade_v1'));
      expect(html, contains('güvence değildir'));
      expect(html, contains('<del>'));
      expect(html, contains("default-src 'none'"));
    });

    test('her alan HTML kaçışından geçer; betik ve dış kaynak yok', () {
      const evil = '<script>alert("x")</script><img src=x onerror=y>';
      final html = renderReviewReport(
        input(
          original: 'Önce $evil sonra',
          sade: 'Sade $evil',
          id: 'x"><script>1</script>',
          sources: const ['<a href="javascript:1">k</a>'],
        ),
      );
      expect(html, isNot(contains('<script')));
      expect(html, isNot(contains('<img')));
      expect(html, isNot(contains('<a ')));
      expect(html, contains('&lt;script&gt;'));
      expect(html, isNot(contains('http://')));
      expect(html, isNot(contains('https://')));
    });

    test('escapeHtml tırnak ve kesme işaretini de kaçışlar', () {
      expect(escapeHtml('<a href="x" title=\'y\'>&'), isNot(contains('"')));
      expect(escapeHtml("'"), isNot(contains("'")));
      expect(escapeHtml('&'), '&amp;');
    });
  });
}
