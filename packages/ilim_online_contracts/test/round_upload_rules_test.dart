import 'package:ilim_online_contracts/ilim_online_contracts.dart';
import 'package:test/test.dart';

import 'support/samples.dart';

/// Her kural için bir olumlu (geçerli girdi sorun üretmez) ve bir olumsuz
/// (bozuk girdi tam o hata kodunu üretir) test.
void main() {
  Set<RoundUploadErrorCode> codes(RoundUploadDto upload) =>
      validateRoundUpload(upload).map((i) => i.code).toSet();

  /// Yalnız [expected] kodunun üretildiğini doğrular.
  void expectOnly(RoundUploadDto upload, RoundUploadErrorCode expected) {
    expect(codes(upload), {expected});
  }

  AnswerDto answer(
    int idx, {
    String? questionId,
    int? choice = 0,
    int? answerMs = 1000,
  }) => AnswerDto(
    idx: idx,
    questionId: questionId ?? 'kukla-$idx',
    choice: choice,
    answerMs: answerMs,
  );

  test('sabitler', () {
    expect(kMaxAnswersPerRound, 50);
    expect(kSupportedUploadSchemaVersions, {2});
    expect(kAnswerMsHardCeiling, 1800000);
    expect(answerLimitMsFor(QuizModeDto.classic), 10000);
    expect(answerLimitMsFor(QuizModeDto.relaxed), 20000);
    expect(answerLimitMsFor(QuizModeDto.untimed), isNull);
  });

  test('geçerli tur sorun üretmez', () {
    expect(validateRoundUpload(sampleUpload()), isEmpty);
    expect(isValidRoundUpload(sampleUpload()), isTrue);
  });

  test('geçerli süresiz ve rahat turlar sorun üretmez', () {
    expect(
      validateRoundUpload(
        sampleUpload(mode: QuizModeDto.untimed, timeLimitMs: null),
      ),
      isEmpty,
    );
    expect(
      validateRoundUpload(
        sampleUpload(mode: QuizModeDto.relaxed, timeLimitMs: 20000),
      ),
      isEmpty,
    );
  });

  group('uploadSchemaVersion', () {
    test('desteklenen sürüm kabul edilir', () {
      expect(codes(sampleUpload(uploadSchemaVersion: 2)), isEmpty);
    });
    for (final bad in [0, 1, 3, -1]) {
      test('desteklenmeyen sürüm reddedilir: $bad', () {
        expectOnly(
          sampleUpload(uploadSchemaVersion: bad),
          RoundUploadErrorCode.unsupportedUploadSchemaVersion,
        );
      });
    }
  });

  group('runId', () {
    test('küçük harfli UUID v4 kabul edilir', () {
      expect(codes(sampleUpload(runId: sampleRunId)), isEmpty);
    });
    for (final bad in [
      '',
      'run-1',
      '3F2B8C1E-9A4D-4E7B-8C5A-1D2E3F4A5B6C', // büyük harf
      '3f2b8c1e-9a4d-1e7b-8c5a-1d2e3f4a5b6c', // sürüm 1
      '3f2b8c1e-9a4d-4e7b-cc5a-1d2e3f4a5b6c', // varyant c
      '3f2b8c1e9a4d4e7b8c5a1d2e3f4a5b6c', // tire yok
      '3f2b8c1e-9a4d-4e7b-8c5a-1d2e3f4a5b6c0', // fazla uzun
      ' 3f2b8c1e-9a4d-4e7b-8c5a-1d2e3f4a5b6c',
      '3f2b8c1e-9a4d-4e7b-8c5a-1d2e3f4a5b6g', // onaltılık değil
    ]) {
      test('geçersiz runId reddedilir: "$bad"', () {
        expectOnly(sampleUpload(runId: bad), RoundUploadErrorCode.invalidRunId);
      });
    }
  });

  group('packVersion', () {
    test('dolu sürüm kabul edilir', () {
      expect(codes(sampleUpload(packVersion: '2026.12.1')), isEmpty);
    });
    test('boş ve çok uzun sürüm reddedilir', () {
      expectOnly(
        sampleUpload(packVersion: ''),
        RoundUploadErrorCode.invalidPackVersion,
      );
      expectOnly(
        sampleUpload(packVersion: 'x' * (kMaxIdentifierLength + 1)),
        RoundUploadErrorCode.invalidPackVersion,
      );
    });
  });

  group('questionCount ve cevap sayısı', () {
    test('1 ve 50 sınırları kabul edilir', () {
      expect(codes(sampleUpload(questionCount: 1)), isEmpty);
      expect(codes(sampleUpload(questionCount: 50)), isEmpty);
    });
    test('0 ve negatif reddedilir', () {
      expect(
        codes(sampleUpload(questionCount: 0)),
        contains(RoundUploadErrorCode.invalidQuestionCount),
      );
      expect(
        codes(sampleUpload(questionCount: -3, answers: [])),
        contains(RoundUploadErrorCode.invalidQuestionCount),
      );
    });
    test('50 üstü reddedilir: sayı ve cevap sayısı', () {
      final over = sampleUpload(questionCount: 51);
      expect(
        codes(over),
        containsAll([
          RoundUploadErrorCode.invalidQuestionCount,
          RoundUploadErrorCode.tooManyAnswers,
        ]),
      );
    });
    test('cevap sayısı questionCount ile eşleşmezse reddedilir', () {
      expectOnly(
        sampleUpload(questionCount: 10, answers: sampleAnswers(9)),
        RoundUploadErrorCode.answerCountMismatch,
      );
      expectOnly(
        sampleUpload(questionCount: 10, answers: sampleAnswers(11)),
        RoundUploadErrorCode.answerCountMismatch,
      );
    });
    test('çok büyük cevap listesinde cevap bazlı denetim atlanır', () {
      final huge = List.generate(1000, (i) => answer(i, choice: 99));
      final result = codes(sampleUpload(questionCount: 50, answers: huge));
      expect(result, contains(RoundUploadErrorCode.tooManyAnswers));
      expect(result, isNot(contains(RoundUploadErrorCode.invalidChoice)));
    });
  });

  group('topicIds', () {
    test('null, tek ve çok konu kabul edilir', () {
      expect(codes(sampleUpload(topicIds: null)), isEmpty);
      expect(codes(sampleUpload(topicIds: ['ilmihal'])), isEmpty);
    });
    test('boş liste reddedilir', () {
      expectOnly(
        sampleUpload(topicIds: []),
        RoundUploadErrorCode.invalidTopicIds,
      );
    });
    test('boş, yinelenen ve çok uzun kimlik reddedilir', () {
      expectOnly(
        sampleUpload(topicIds: ['a', '']),
        RoundUploadErrorCode.invalidTopicIds,
      );
      expectOnly(
        sampleUpload(topicIds: ['a', 'a']),
        RoundUploadErrorCode.invalidTopicIds,
      );
      expectOnly(
        sampleUpload(topicIds: ['a' * (kMaxIdentifierLength + 1)]),
        RoundUploadErrorCode.invalidTopicIds,
      );
    });
    test('kMaxTopicIds aşılırsa reddedilir', () {
      final many = List.generate(kMaxTopicIds + 1, (i) => 'konu.$i');
      expectOnly(
        sampleUpload(topicIds: many),
        RoundUploadErrorCode.invalidTopicIds,
      );
      expect(
        codes(sampleUpload(topicIds: many.take(kMaxTopicIds).toList())),
        isEmpty,
      );
    });
  });

  group('puanlama politikası aralıkları', () {
    test('sınır değerleri kabul edilir', () {
      expect(
        codes(sampleUpload(guaranteePercent: 0, streakStep: 0, streakCap: 0)),
        isEmpty,
      );
      expect(
        codes(
          sampleUpload(guaranteePercent: 100, streakStep: 100, streakCap: 50),
        ),
        isEmpty,
      );
    });
    test('aralık dışı garanti payı reddedilir', () {
      expectOnly(
        sampleUpload(guaranteePercent: -1),
        RoundUploadErrorCode.invalidGuaranteePercent,
      );
      expectOnly(
        sampleUpload(guaranteePercent: 101),
        RoundUploadErrorCode.invalidGuaranteePercent,
      );
    });
    test('aralık dışı seri adımı reddedilir', () {
      expectOnly(
        sampleUpload(streakStep: -1),
        RoundUploadErrorCode.invalidStreakStep,
      );
      expectOnly(
        sampleUpload(streakStep: 101),
        RoundUploadErrorCode.invalidStreakStep,
      );
    });
    test('aralık dışı seri tavanı reddedilir', () {
      expectOnly(
        sampleUpload(streakCap: -1),
        RoundUploadErrorCode.invalidStreakCap,
      );
      expectOnly(
        sampleUpload(streakCap: 51),
        RoundUploadErrorCode.invalidStreakCap,
      );
    });
  });

  group('timeLimitMs ve mod uyumu', () {
    test('klasik 10000, rahat 20000, süresiz null kabul edilir', () {
      expect(
        codes(sampleUpload(mode: QuizModeDto.classic, timeLimitMs: 10000)),
        isEmpty,
      );
      expect(
        codes(sampleUpload(mode: QuizModeDto.relaxed, timeLimitMs: 20000)),
        isEmpty,
      );
      expect(
        codes(sampleUpload(mode: QuizModeDto.untimed, timeLimitMs: null)),
        isEmpty,
      );
    });
    test('uyumsuz sınır reddedilir', () {
      for (final (mode, limit) in [
        (QuizModeDto.classic, 20000),
        (QuizModeDto.classic, null),
        (QuizModeDto.classic, 9999),
        (QuizModeDto.relaxed, 10000),
        (QuizModeDto.relaxed, null),
        (QuizModeDto.untimed, 10000),
        (QuizModeDto.untimed, 0),
      ]) {
        expectOnly(
          sampleUpload(mode: mode, timeLimitMs: limit),
          RoundUploadErrorCode.timeLimitMismatch,
        );
      }
    });
  });

  group('zaman damgaları', () {
    test('bitiş başlangıçtan sonra ya da eşit kabul edilir', () {
      final t = DateTime.utc(2026, 12, 18, 9);
      expect(codes(sampleUpload(startedAtUtc: t, finishedAtUtc: t)), isEmpty);
    });
    test('bitiş başlangıçtan önceyse reddedilir', () {
      expectOnly(
        sampleUpload(
          startedAtUtc: DateTime.utc(2026, 12, 18, 9, 0, 1),
          finishedAtUtc: DateTime.utc(2026, 12, 18, 9),
        ),
        RoundUploadErrorCode.finishedBeforeStarted,
      );
    });
  });

  group('idx', () {
    test('0dan başlayan kesintisiz sıralı kabul edilir', () {
      expect(
        codes(
          sampleUpload(
            questionCount: 3,
            answers: [answer(0), answer(1), answer(2)],
          ),
        ),
        isEmpty,
      );
    });
    test('tekrar eden idx reddedilir', () {
      final result = validateRoundUpload(
        sampleUpload(
          questionCount: 3,
          answers: [
            answer(0),
            answer(1),
            answer(1, questionId: 'baska'),
          ],
        ),
      );
      expect(
        result.map((i) => i.code),
        contains(RoundUploadErrorCode.duplicateAnswerIndex),
      );
      expect(
        result
            .firstWhere(
              (i) => i.code == RoundUploadErrorCode.duplicateAnswerIndex,
            )
            .answerIdx,
        2,
      );
    });
    test('0dan başlamayan ya da boşluklu idx reddedilir', () {
      expectOnly(
        sampleUpload(
          questionCount: 3,
          answers: [answer(1), answer(2), answer(3)],
        ),
        RoundUploadErrorCode.invalidAnswerIndex,
      );
      expectOnly(
        sampleUpload(
          questionCount: 3,
          answers: [answer(0), answer(1), answer(5)],
        ),
        RoundUploadErrorCode.invalidAnswerIndex,
      );
    });
    test('negatif idx reddedilir', () {
      expectOnly(
        sampleUpload(questionCount: 2, answers: [answer(-1), answer(0)]),
        RoundUploadErrorCode.invalidAnswerIndex,
      );
    });
    test('sırası bozuk (ama küme tam) cevaplar reddedilir', () {
      expectOnly(
        sampleUpload(
          questionCount: 3,
          answers: [answer(1), answer(0), answer(2)],
        ),
        RoundUploadErrorCode.answersNotOrdered,
      );
    });
  });

  group('questionId', () {
    test('tekrarsız kimlikler kabul edilir', () {
      expect(codes(sampleUpload()), isEmpty);
    });
    test('turda tekrar eden questionId reddedilir', () {
      expectOnly(
        sampleUpload(
          questionCount: 2,
          answers: [
            answer(0, questionId: 'ayni'),
            answer(1, questionId: 'ayni'),
          ],
        ),
        RoundUploadErrorCode.duplicateQuestionId,
      );
    });
    test('boş ve çok uzun questionId reddedilir', () {
      expectOnly(
        sampleUpload(questionCount: 1, answers: [answer(0, questionId: '')]),
        RoundUploadErrorCode.invalidQuestionId,
      );
      expectOnly(
        sampleUpload(
          questionCount: 1,
          answers: [answer(0, questionId: 'q' * (kMaxIdentifierLength + 1))],
        ),
        RoundUploadErrorCode.invalidQuestionId,
      );
    });
  });

  group('choice', () {
    test('0-3 arası şık ve süre dolunca null kabul edilir', () {
      for (final c in [0, 1, 2, 3]) {
        expect(
          codes(
            sampleUpload(questionCount: 1, answers: [answer(0, choice: c)]),
          ),
          isEmpty,
        );
      }
      expect(
        codes(
          sampleUpload(
            questionCount: 1,
            answers: [answer(0, choice: null, answerMs: null)],
          ),
        ),
        isEmpty,
      );
    });
    test('süre dolunca Dal 1 yükündeki gibi choice null ve answerMs sınır '
        'değeriyse kabul edilir', () {
      expect(
        codes(
          sampleUpload(
            questionCount: 1,
            answers: [answer(0, choice: null, answerMs: 10000)],
          ),
        ),
        isEmpty,
      );
    });
    test('negatif ya da çok büyük şık reddedilir', () {
      for (final c in [-1, 4, 99]) {
        expectOnly(
          sampleUpload(questionCount: 1, answers: [answer(0, choice: c)]),
          RoundUploadErrorCode.invalidChoice,
        );
      }
    });
    test('süre dolduysa (answerMs null) choice dolu olamaz', () {
      expectOnly(
        sampleUpload(
          questionCount: 1,
          answers: [answer(0, choice: 1, answerMs: null)],
        ),
        RoundUploadErrorCode.choiceWithoutAnswerTime,
      );
    });
  });

  group('answerMs', () {
    test('0 ve pozitif değer kabul edilir', () {
      for (final ms in [0, 1, 9999, 10000]) {
        expect(
          codes(
            sampleUpload(questionCount: 1, answers: [answer(0, answerMs: ms)]),
          ),
          isEmpty,
        );
      }
    });
    test('negatif değer her modda reddedilir', () {
      for (final (mode, limit) in [
        (QuizModeDto.classic, 10000),
        (QuizModeDto.relaxed, 20000),
        (QuizModeDto.untimed, null),
      ]) {
        expectOnly(
          sampleUpload(
            mode: mode,
            timeLimitMs: limit,
            questionCount: 1,
            answers: [answer(0, answerMs: -1)],
          ),
          RoundUploadErrorCode.negativeAnswerMs,
        );
      }
    });
    test('süreli modda sınırı aşan cevap REDDEDİLMEZ (puanlayıcı süre doldu sayar)', () {
      expect(
        codes(
          sampleUpload(questionCount: 1, answers: [answer(0, answerMs: 10001)]),
        ),
        isEmpty,
      );
      expect(
        codes(
          sampleUpload(
            mode: QuizModeDto.relaxed,
            timeLimitMs: 20000,
            questionCount: 1,
            answers: [answer(0, answerMs: 600000)],
          ),
        ),
        isEmpty,
      );
    });
    test('her modda 30 dakikaya kadar kabul edilir, üstü reddedilir', () {
      for (final (mode, limit) in [
        (QuizModeDto.classic, 10000),
        (QuizModeDto.relaxed, 20000),
        (QuizModeDto.untimed, null),
      ]) {
        RoundUploadDto upload(int ms) => sampleUpload(
          mode: mode,
          timeLimitMs: limit,
          questionCount: 1,
          answers: [answer(0, answerMs: ms)],
        );
        expect(codes(upload(kAnswerMsHardCeiling)), isEmpty, reason: '$mode');
        expectOnly(
          upload(kAnswerMsHardCeiling + 1),
          RoundUploadErrorCode.answerMsAboveHardCeiling,
        );
      }
    });
    test('süreli modda mod sınırı ile tavan arası reddedilmez, tavan üstü '
        'reddedilir (puanlayıcı süre doldu sayar)', () {
      for (final (mode, limit) in [
        (QuizModeDto.classic, 10000),
        (QuizModeDto.relaxed, 20000),
      ]) {
        for (final ms in [limit + 1, 60000, 600000, kAnswerMsHardCeiling - 1]) {
          expect(
            codes(
              sampleUpload(
                mode: mode,
                timeLimitMs: limit,
                questionCount: 1,
                answers: [answer(0, answerMs: ms)],
              ),
            ),
            isEmpty,
            reason: '$mode $ms ms',
          );
        }
      }
    });
    test('tavanı aşan cevabın indeksi sorunda bulunur', () {
      final result = validateRoundUpload(
        sampleUpload(
          questionCount: 2,
          answers: [
            answer(0),
            answer(1, answerMs: kAnswerMsHardCeiling + 1),
          ],
        ),
      );
      expect(
        result,
        contains(
          const RoundUploadIssue(
            RoundUploadErrorCode.answerMsAboveHardCeiling,
            answerIdx: 1,
          ),
        ),
      );
    });
  });

  test('birden çok sorun birlikte raporlanır ve tipli koddur', () {
    final result = codes(
      sampleUpload(runId: 'x', uploadSchemaVersion: 9, guaranteePercent: 500),
    );
    expect(
      result,
      containsAll([
        RoundUploadErrorCode.invalidRunId,
        RoundUploadErrorCode.unsupportedUploadSchemaVersion,
        RoundUploadErrorCode.invalidGuaranteePercent,
      ]),
    );
  });

  test('RoundUploadIssue eşitlik ve metin', () {
    const a = RoundUploadIssue(RoundUploadErrorCode.invalidRunId);
    const b = RoundUploadIssue(RoundUploadErrorCode.invalidRunId);
    expect(a, b);
    expect(a.hashCode, b.hashCode);
    expect(a.toString(), 'RoundUploadIssue(invalidRunId)');
    expect(
      const RoundUploadIssue(
        RoundUploadErrorCode.invalidChoice,
        answerIdx: 2,
      ).toString(),
      'RoundUploadIssue(invalidChoice, answer 2)',
    );
  });
}
