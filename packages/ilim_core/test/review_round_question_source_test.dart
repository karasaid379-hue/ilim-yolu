import 'package:ilim_core/ilim_core.dart';
import 'package:test/test.dart';

import 'support/fake_review.dart';

RoundConfig _config({
  TopicSelection topics = TopicSelection.mixed,
  int available = 10,
  AgeLevel level = AgeLevel.yetiskin,
  RoundSource source = RoundSource.review,
}) => RoundConfig(
  topics: topics,
  difficulty: Difficulty.mixed,
  requestedCount: 10,
  availableCount: available,
  timeMode: QuizMode.classic,
  penalty: false,
  level: level,
  agePreset: AgePreset.thirteenAndUp,
  source: source,
);

Future<List<String>> _load(
  ReviewBank bank,
  FakeMistakes mistakes, [
  RoundConfig? config,
]) async {
  final source = ReviewRoundQuestionSource(
    ReviewPlanner(bank, mistakes, const FixedClock()),
  );
  final loaded = await source.load(config ?? _config(), profileId: 4);
  return [for (final q in loaded) q.id];
}

void main() {
  final bank = ReviewBank([
    reviewQuestion('y1'),
    reviewQuestion('y2', topicId: 'iman.melekler'),
    reviewQuestion('cocuk-degil', levels: const [AgeLevel.yetiskin]),
    for (var i = 0; i < 12; i++) reviewQuestion('d$i'),
  ]);

  test(
    'yanlışlar önde, eksik kısım zayıf konudan; yanlışlar dolguda yok',
    () async {
      final mistakes = FakeMistakes(
        unresolved: ['y1', 'd0', 'y2'],
        weak: ['ilmihal.namaz'],
      );
      final ids = await _load(bank, mistakes);
      expect(ids.take(3), ['y1', 'd0', 'y2']);
      expect(ids, hasLength(10));
      expect(ids.toSet(), hasLength(10));
      expect(mistakes.profiles, [4]);
      expect(bank.picks.last.topicIds, {'ilmihal.namaz'});
    },
  );

  test('pakette olmayan ve seviyeye uymayan yanlış atlanır', () async {
    final mistakes = FakeMistakes(unresolved: ['yok', 'cocuk-degil', 'y1']);
    expect(await _load(bank, mistakes, _config(level: AgeLevel.filiz)), ['y1']);
  });

  test('zayıf konu yoksa dolgu yok (Karışık seçime düşmez)', () async {
    final fresh = ReviewBank(bank.all);
    expect(await _load(fresh, FakeMistakes(unresolved: ['y1'])), ['y1']);
    expect(fresh.picks, isEmpty);
  });

  test('konu sınırı hem yanlışlara hem dolguya uygulanır', () async {
    final fresh = ReviewBank(bank.all);
    final ids = await _load(
      fresh,
      FakeMistakes(
        unresolved: ['y1', 'y2'],
        weak: ['ilmihal.namaz', 'iman.melekler'],
      ),
      _config(topics: SelectedTopics(['iman.melekler'])),
    );
    expect(ids, ['y2']);
    expect(fresh.picks.single.topicIds, {'iman.melekler'});
  });

  test('hiç yanlış yoksa boş', () async {
    expect(await _load(bank, FakeMistakes(weak: ['ilmihal.namaz'])), isEmpty);
  });

  test('turdaki soru sayısı ayardaki sayıyı aşmaz', () async {
    final ids = await _load(
      bank,
      FakeMistakes(unresolved: ['y1'], weak: ['ilmihal.namaz']),
      _config(available: 5),
    );
    expect(ids, hasLength(5));
  });

  test('olağan tur ayarı verilirse tipli hata', () async {
    await expectLater(
      _load(bank, FakeMistakes(), _config(source: RoundSource.standard)),
      throwsA(isA<UnsupportedRoundSourceException>()),
    );
  });
}
