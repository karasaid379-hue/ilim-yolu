/// Tur yüklemesinin yapısal doğrulaması.
///
/// Bu dosya yalnız DTO'nun kendi içinde tutarlı olup olmadığına bakar. Şunlar
/// sonraki aşamalara aittir (B2): paketteki soruya göre doğru şık ve konu
/// denetimi, `scoringVersion` kaydı, `guaranteePercent` ve seri ayarlarının
/// politika ile karşılaştırılması, idempotency. İstemcinin gönderdiği değerler
/// yalnız doğrulamada kullanılır; hesaplama kuralını istemci belirlemez.
///
/// Sonuç hata kodlarıdır (kullanıcıya görünen metin yok); yanıta ayrıntı
/// sızdırılmaz.
library;

import '../generated/answer_dto.dart';
import '../generated/quiz_mode_dto.dart';
import '../generated/round_upload_dto.dart';

/// Sunucunun bir turda kabul ettiği en çok cevap (ve soru) sayısı.
const int kMaxAnswersPerRound = 50;

/// Desteklenen yük şeması sürümleri. Dal 1 giden kutusu yükü v2'ye karşılık
/// gelir (v1'de puanlama ayarı yoktur, yüklenemez).
const Set<int> kSupportedUploadSchemaVersions = {2};

/// Bir sorunun en çok şık sayısı (şıklar 0'dan başlar).
const int kMaxChoicesPerQuestion = 4;

/// Her modda cevap süresi için genel güvenlik tavanı: 30 dakika. Tavanı aşan
/// değer ölçülemez ya da bozuk veridir ve reddedilir. Süreli modda mod
/// sınırını aşan ama tavanın altındaki cevap REDDEDİLMEZ: `RoundScorer` onu
/// "süre doldu" sayar. Tavan yalnız açıkça bozuk veriyi ayıklar, kullanıcıyı
/// cezalandırmaz.
const int kAnswerMsHardCeiling = 30 * 60 * 1000;

/// Klasik modun cevap süresi sınırı (ms).
const int kClassicTimeLimitMs = 10000;

/// Rahat modun cevap süresi sınırı (ms).
const int kRelaxedTimeLimitMs = 20000;

/// Kimlik ve sürüm metinlerinin (soru, konu, paket) en uzun hâli.
const int kMaxIdentifierLength = 128;

/// Seçilebilecek en çok konu kimliği.
const int kMaxTopicIds = 64;

/// Puanlama ayarı üst sınırları (`ilim_core` `ScoringPolicy` ile aynıdır;
/// `outbox_payload_compat_test` eşitliği denetler).
const int kMaxGuaranteePercent = 100;

/// Seri adımı üst sınırı (taban puan 100).
const int kMaxStreakStep = 100;

/// Seri tavanı üst sınırı.
const int kMaxStreakCap = 50;

/// Moda göre cevap süresi sınırı (ms); süresizde `null`.
int? answerLimitMsFor(QuizModeDto mode) => switch (mode) {
  QuizModeDto.classic => kClassicTimeLimitMs,
  QuizModeDto.relaxed => kRelaxedTimeLimitMs,
  QuizModeDto.untimed => null,
};

/// Yapısal doğrulama hata kodları.
enum RoundUploadErrorCode {
  /// `uploadSchemaVersion` desteklenen sürümler kümesinde değil.
  unsupportedUploadSchemaVersion,

  /// `runId` küçük harfli UUID v4 değil.
  invalidRunId,

  /// `packVersion` boş ya da çok uzun.
  invalidPackVersion,

  /// `questionCount` 1 ile [kMaxAnswersPerRound] arasında değil.
  invalidQuestionCount,

  /// Cevap sayısı [kMaxAnswersPerRound] sınırını aşıyor.
  tooManyAnswers,

  /// Cevap sayısı `questionCount`'a eşit değil.
  answerCountMismatch,

  /// `topicIds` boş liste, boş/çok uzun ya da yinelenen kimlik içeriyor.
  invalidTopicIds,

  /// `guaranteePercent` 0-100 aralığında değil.
  invalidGuaranteePercent,

  /// `streakStep` 0-100 aralığında değil.
  invalidStreakStep,

  /// `streakCap` 0-50 aralığında değil.
  invalidStreakCap,

  /// `timeLimitMs` moddan türetilen sınıra eşit değil.
  timeLimitMismatch,

  /// `finishedAtUtc`, `startedAtUtc`'den önce.
  finishedBeforeStarted,

  /// Aynı `idx` birden çok cevapta var.
  duplicateAnswerIndex,

  /// `idx` değerleri 0'dan başlayıp kesintisiz değil.
  invalidAnswerIndex,

  /// Cevaplar `idx` sırasında değil.
  answersNotOrdered,

  /// `questionId` boş ya da çok uzun.
  invalidQuestionId,

  /// Aynı `questionId` turda birden çok kez var.
  duplicateQuestionId,

  /// `choice` geçerli şık aralığında (0 - [kMaxChoicesPerQuestion] - 1) değil.
  invalidChoice,

  /// `choice` dolu ama `answerMs` boş: süre dolduysa `choice` null olmalı.
  choiceWithoutAnswerTime,

  /// `answerMs` negatif.
  negativeAnswerMs,

  /// `answerMs`, her mod için geçerli [kAnswerMsHardCeiling] tavanını aşıyor.
  answerMsAboveHardCeiling,
}

/// Tek bir doğrulama sorunu. [answerIdx] sorun bir cevaba aitse onun
/// listedeki sırasıdır (yanıta gönderilmez; yalnız günlük ve test içindir).
final class RoundUploadIssue {
  /// Sorun kaydı.
  const RoundUploadIssue(this.code, {this.answerIdx});

  /// Hata kodu.
  final RoundUploadErrorCode code;

  /// Cevabın `answers` listesindeki konumu; tur düzeyindeki sorunlarda `null`.
  final int? answerIdx;

  @override
  bool operator ==(Object other) =>
      other is RoundUploadIssue &&
      other.code == code &&
      other.answerIdx == answerIdx;

  @override
  int get hashCode => Object.hash(code, answerIdx);

  @override
  String toString() =>
      'RoundUploadIssue(${code.name}'
      '${answerIdx == null ? '' : ', answer $answerIdx'})';
}

final RegExp _uuidV4 = RegExp(
  r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
);

bool _validIdentifier(String value) =>
    value.isNotEmpty && value.length <= kMaxIdentifierLength;

/// [upload]'ın yapısal sorunlarının tamamını döndürür; boş liste geçerli demektir.
///
/// Cevap sayısı [kMaxAnswersPerRound]'u aşıyorsa cevap bazlı denetimler
/// atlanır (büyük girdide boşuna iş yapılmaz).
List<RoundUploadIssue> validateRoundUpload(RoundUploadDto upload) {
  final issues = <RoundUploadIssue>[];
  void add(RoundUploadErrorCode code, {int? at}) =>
      issues.add(RoundUploadIssue(code, answerIdx: at));

  if (!kSupportedUploadSchemaVersions.contains(upload.uploadSchemaVersion)) {
    add(RoundUploadErrorCode.unsupportedUploadSchemaVersion);
  }
  if (!_uuidV4.hasMatch(upload.runId)) {
    add(RoundUploadErrorCode.invalidRunId);
  }
  if (!_validIdentifier(upload.packVersion)) {
    add(RoundUploadErrorCode.invalidPackVersion);
  }
  if (upload.questionCount < 1 || upload.questionCount > kMaxAnswersPerRound) {
    add(RoundUploadErrorCode.invalidQuestionCount);
  }
  if (upload.answers.length > kMaxAnswersPerRound) {
    add(RoundUploadErrorCode.tooManyAnswers);
  }
  if (upload.answers.length != upload.questionCount) {
    add(RoundUploadErrorCode.answerCountMismatch);
  }

  final topics = upload.topicIds;
  if (topics != null) {
    final unique = topics.toSet();
    if (topics.isEmpty ||
        topics.length > kMaxTopicIds ||
        unique.length != topics.length ||
        !topics.every(_validIdentifier)) {
      add(RoundUploadErrorCode.invalidTopicIds);
    }
  }

  if (upload.guaranteePercent < 0 ||
      upload.guaranteePercent > kMaxGuaranteePercent) {
    add(RoundUploadErrorCode.invalidGuaranteePercent);
  }
  if (upload.streakStep < 0 || upload.streakStep > kMaxStreakStep) {
    add(RoundUploadErrorCode.invalidStreakStep);
  }
  if (upload.streakCap < 0 || upload.streakCap > kMaxStreakCap) {
    add(RoundUploadErrorCode.invalidStreakCap);
  }
  if (upload.timeLimitMs != answerLimitMsFor(upload.mode)) {
    add(RoundUploadErrorCode.timeLimitMismatch);
  }
  if (upload.finishedAtUtc.isBefore(upload.startedAtUtc)) {
    add(RoundUploadErrorCode.finishedBeforeStarted);
  }

  if (upload.answers.length <= kMaxAnswersPerRound) {
    _validateAnswers(upload, add);
  }
  return issues;
}

/// [upload] yapısal olarak geçerli mi.
bool isValidRoundUpload(RoundUploadDto upload) =>
    validateRoundUpload(upload).isEmpty;

void _validateAnswers(
  RoundUploadDto upload,
  void Function(RoundUploadErrorCode code, {int? at}) add,
) {
  final answers = upload.answers;
  final seenIdx = <int>{};
  final seenQuestions = <String>{};
  var duplicateIdx = false;
  for (var i = 0; i < answers.length; i++) {
    final answer = answers[i];
    if (!seenIdx.add(answer.idx)) {
      duplicateIdx = true;
      add(RoundUploadErrorCode.duplicateAnswerIndex, at: i);
    }
    if (!_validIdentifier(answer.questionId)) {
      add(RoundUploadErrorCode.invalidQuestionId, at: i);
    } else if (!seenQuestions.add(answer.questionId)) {
      add(RoundUploadErrorCode.duplicateQuestionId, at: i);
    }
    _validateAnswer(answer, i, add);
  }

  if (!duplicateIdx) {
    // Yinelenen yoksa: 0'dan başlayan kesintisiz küme, sonra sıra denetimi.
    final contiguous = answers.every(
      (a) => a.idx >= 0 && a.idx < answers.length,
    );
    if (!contiguous) {
      add(RoundUploadErrorCode.invalidAnswerIndex);
    } else if (!_inOrder(answers)) {
      add(RoundUploadErrorCode.answersNotOrdered);
    }
  }
}

bool _inOrder(List<AnswerDto> answers) {
  for (var i = 0; i < answers.length; i++) {
    if (answers[i].idx != i) return false;
  }
  return true;
}

void _validateAnswer(
  AnswerDto answer,
  int at,
  void Function(RoundUploadErrorCode code, {int? at}) add,
) {
  final choice = answer.choice;
  final ms = answer.answerMs;
  if (choice != null && (choice < 0 || choice >= kMaxChoicesPerQuestion)) {
    add(RoundUploadErrorCode.invalidChoice, at: at);
  }
  // Süre dolduysa (answerMs yok) seçim de olmaz.
  if (choice != null && ms == null) {
    add(RoundUploadErrorCode.choiceWithoutAnswerTime, at: at);
  }
  if (ms != null) {
    if (ms < 0) {
      add(RoundUploadErrorCode.negativeAnswerMs, at: at);
    } else if (ms > kAnswerMsHardCeiling) {
      add(RoundUploadErrorCode.answerMsAboveHardCeiling, at: at);
    }
    // Süreli modda mod sınırını aşan ama tavanın altındaki cevap reddedilmez:
    // RoundScorer onu "süre doldu" sayar (A4 kuralı).
  }
}
