import 'package:ilim_core/ilim_core.dart';
import 'package:test/test.dart';

typedef _Row = ({
  int age,
  AgeBand band,
  AgeLevel level,
  AppTheme theme,
  AgePreset preset,
  bool reading,
  bool penalty,
  QuizMode time,
  bool guidedNote,
});

_Row _row(
  int age,
  AgeBand band,
  AgeLevel level,
  AppTheme theme,
  AgePreset preset, {
  required bool reading,
  required bool penalty,
  required QuizMode time,
  bool guidedNote = false,
}) => (
  age: age,
  band: band,
  level: level,
  theme: theme,
  preset: preset,
  reading: reading,
  penalty: penalty,
  time: time,
  guidedNote: guidedNote,
);

void main() {
  group('AgeRules.forAge (K1)', () {
    const up10 = AgePreset.upToTen;
    const up12 = AgePreset.elevenToTwelve;
    const over = AgePreset.thirteenAndUp;
    const classic = QuizMode.classic;
    const untimed = QuizMode.untimed;
    final table = [
      for (final age in [1, 2, 3])
        _row(
          age,
          AgeBand.guided,
          AgeLevel.fidan,
          AppTheme.oyun,
          up10,
          reading: true,
          penalty: false,
          time: untimed,
          guidedNote: true,
        ),
      for (final age in [4, 6])
        _row(
          age,
          AgeBand.fidan,
          AgeLevel.fidan,
          AppTheme.oyun,
          up10,
          reading: true,
          penalty: false,
          time: classic,
        ),
      for (final age in [7, 10])
        _row(
          age,
          AgeBand.filiz,
          AgeLevel.filiz,
          AppTheme.oyun,
          up10,
          reading: true,
          penalty: false,
          time: classic,
        ),
      for (final age in [11, 12])
        _row(
          age,
          AgeBand.genc,
          AgeLevel.genc,
          AppTheme.oyun,
          up12,
          reading: false,
          penalty: false,
          time: classic,
        ),
      for (final age in [13, 14])
        _row(
          age,
          AgeBand.genc,
          AgeLevel.genc,
          AppTheme.oyun,
          over,
          reading: false,
          penalty: true,
          time: classic,
        ),
      for (final age in [15, 29])
        _row(
          age,
          AgeBand.yetiskin,
          AgeLevel.yetiskin,
          AppTheme.cam,
          over,
          reading: false,
          penalty: true,
          time: classic,
        ),
      for (final age in [30, 99])
        _row(
          age,
          AgeBand.yetiskin,
          AgeLevel.yetiskin,
          AppTheme.modern,
          over,
          reading: false,
          penalty: true,
          time: classic,
        ),
    ];

    test('tablo planın bütün yaşlarını kapsar', () {
      expect(table.map((r) => r.age), [
        1, 2, 3, 4, 6, 7, 10, 11, 12, 13, 14, 15, 29, 30, 99, //
      ]);
    });

    for (final row in table) {
      test('${row.age} yaş', () {
        final rules = AgeRules.forAge(row.age);
        expect(rules.band, row.band);
        expect(rules.contentLevel, row.level);
        expect(rules.theme, row.theme);
        expect(rules.preset, row.preset);
        expect(rules.readingPhase, row.reading);
        expect(rules.penaltyVisible, row.penalty);
        expect(rules.defaultTimeMode, row.time);
        expect(rules.showsGuidedNote, row.guidedNote);
        // İçerik seviyesi eski eşlemeyle (AgeLevel.fromAge) çelişmez.
        expect(rules.contentLevel, AgeLevel.fromAge(row.age));
        expect(rules.theme, AppTheme.forAge(row.age));
        expect(AgePreset.forAge(row.age), row.preset);
      });
    }

    test('0 ve 100 reddedilir; hata metninde yaş yok', () {
      for (final age in [-1, 0, 100, 150]) {
        expect(AgeRules.isValidAge(age), isFalse);
        expect(() => AgeRules.forAge(age), throwsRangeError);
        expect(() => AgePreset.forAge(age), throwsRangeError);
      }
      try {
        AgeRules.forAge(100);
      } on RangeError catch (error) {
        expect(error.toString(), isNot(contains('100')));
      }
      expect(AgeRules.isValidAge(1), isTrue);
      expect(AgeRules.isValidAge(99), isTrue);
    });

    test('her yaş bir banda düşer, bantlar sıralı ve kesintisiz', () {
      var previous = AgeBand.guided;
      for (var age = AgeRules.minAge; age <= AgeRules.maxAge; age++) {
        final band = AgeRules.forAge(age).band;
        expect(
          band.index,
          inInclusiveRange(previous.index, previous.index + 1),
        );
        previous = band;
      }
      expect(previous, AgeBand.yetiskin);
    });
  });

  group('AgeRules.readAloudDefault: 1–6 yaş açık', () {
    test('bütün yaşlar', () {
      for (var age = AgeRules.minAge; age <= AgeRules.maxAge; age++) {
        final rules = AgeRules.forAge(age);
        expect(rules.readAloudDefault, age <= 6, reason: 'yaş $age');
        expect(
          rules.readAloudDefault,
          rules.band == AgeBand.guided || rules.band == AgeBand.fidan,
        );
      }
    });

    test('bant sınırları', () {
      expect(AgeRules.forAge(1).readAloudDefault, isTrue);
      expect(AgeRules.forAge(3).readAloudDefault, isTrue);
      expect(AgeRules.forAge(4).readAloudDefault, isTrue);
      expect(AgeRules.forAge(6).readAloudDefault, isTrue);
      expect(AgeRules.forAge(7).readAloudDefault, isFalse);
      expect(AgeRules.forAge(10).readAloudDefault, isFalse);
      expect(AgeRules.forAge(11).readAloudDefault, isFalse);
      expect(AgeRules.forAge(15).readAloudDefault, isFalse);
    });
  });

  group('AgeBand', () {
    test('Ebeveyn Eşliğinde bandı Fidan sorularını kullanır', () {
      expect(AgeBand.guided.contentLevel, AgeLevel.fidan);
      expect(AgeBand.values.map((b) => b.contentLevel).toSet(), {
        ...AgeLevel.values,
      });
    });
  });

  group('AgePreset', () {
    test('okuma evresi ve eksi puan görünürlüğü', () {
      expect(AgePreset.upToTen.hasReadingPhase, isTrue);
      expect(AgePreset.elevenToTwelve.hasReadingPhase, isFalse);
      expect(AgePreset.thirteenAndUp.hasReadingPhase, isFalse);
      expect(AgePreset.upToTen.penaltyAvailable, isFalse);
      expect(AgePreset.elevenToTwelve.penaltyAvailable, isFalse);
      expect(AgePreset.thirteenAndUp.penaltyAvailable, isTrue);
    });
  });

  group('ad doğrulama', () {
    test('1–24 karakter, boşluklar sayılmaz', () {
      expect(AgeRules.checkName('A'), isNull);
      expect(AgeRules.checkName('Ayşe'), isNull);
      expect(AgeRules.checkName('  Ali  '), isNull);
      expect(AgeRules.checkName('a' * 24), isNull);
      expect(AgeRules.checkName(''), NameIssue.empty);
      expect(AgeRules.checkName('   '), NameIssue.empty);
      expect(AgeRules.checkName('a' * 25), NameIssue.tooLong);
    });

    test('uzunluk kod noktasıyla ölçülür', () {
      // Her biri iki UTF-16 birimi olan 24 karakter geçerlidir.
      expect(AgeRules.checkName('\u{1D538}' * 24), isNull);
      expect(AgeRules.checkName('\u{1D538}' * 25), NameIssue.tooLong);
      expect(AgeRules.checkName('İĞÜŞÖÇ' * 4), isNull);
    });
  });

  test('değer eşitliği; toString yaşa dair bilgi vermez', () {
    expect(AgeRules.forAge(4), AgeRules.forAge(6));
    expect(AgeRules.forAge(4).hashCode, AgeRules.forAge(6).hashCode);
    expect(AgeRules.forAge(3), isNot(AgeRules.forAge(4)));
    expect(AgeRules.forAge(29), isNot(AgeRules.forAge(30)));
    expect(AgeRules.forAge(42).toString(), 'AgeRules');
  });
}
