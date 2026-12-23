/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:ilim_online_contracts/ilim_online_contracts.dart' as _i7tc54l3;
import 'package:serverpod_serialization/serverpod_serialization.dart' as _iss;

/// Biten turun sunucuya yüklenen biçimi (Dal 1 giden kutusu yükü v2 ile eşlenir).
/// Yoktur: profil kimliği, ad, yaş, ham/toplam puan, seri bonusu, ceza puanı,
/// ortalama süre, doğru sayısı, okuma süresi. İstemcinin gönderdiği değerler
/// yalnız doğrulamada kullanılır; hesaplama kuralını istemci belirlemez.
abstract class RoundUploadDto
    implements _iss.SerializableModel, _iss.ProtocolSerialization {
  RoundUploadDto._({
    required this.uploadSchemaVersion,
    required this.runId,
    required this.packVersion,
    required this.scoringVersion,
    required this.questionCount,
    required this.mode,
    required this.source,
    required this.difficulty,
    this.topicIds,
    required this.penaltyEnabled,
    required this.wasPaused,
    this.timeLimitMs,
    required this.guaranteePercent,
    required this.streakStep,
    required this.streakCap,
    required this.startedAtUtc,
    required this.finishedAtUtc,
    required this.answers,
  });

  factory RoundUploadDto({
    required int uploadSchemaVersion,
    required String runId,
    required String packVersion,
    required int scoringVersion,
    required int questionCount,
    required _i7tc54l3.QuizModeDto mode,
    required _i7tc54l3.RoundSourceDto source,
    required _i7tc54l3.DifficultyDto difficulty,
    List<String>? topicIds,
    required bool penaltyEnabled,
    required bool wasPaused,
    int? timeLimitMs,
    required int guaranteePercent,
    required int streakStep,
    required int streakCap,
    required DateTime startedAtUtc,
    required DateTime finishedAtUtc,
    required List<_i7tc54l3.AnswerDto> answers,
  }) = _RoundUploadDtoImpl;

  factory RoundUploadDto.fromJson(Map<String, dynamic> jsonSerialization) {
    return RoundUploadDto(
      uploadSchemaVersion: jsonSerialization['uploadSchemaVersion'] as int,
      runId: jsonSerialization['runId'] as String,
      packVersion: jsonSerialization['packVersion'] as String,
      scoringVersion: jsonSerialization['scoringVersion'] as int,
      questionCount: jsonSerialization['questionCount'] as int,
      mode: _i7tc54l3.QuizModeDto.fromJson(
        (jsonSerialization['mode'] as String),
      ),
      source: _i7tc54l3.RoundSourceDto.fromJson(
        (jsonSerialization['source'] as String),
      ),
      difficulty: _i7tc54l3.DifficultyDto.fromJson(
        (jsonSerialization['difficulty'] as String),
      ),
      topicIds: jsonSerialization['topicIds'] == null
          ? null
          : _i7tc54l3.Protocol().deserialize<List<String>>(
              jsonSerialization['topicIds'],
            ),
      penaltyEnabled: _iss.BoolJsonExtension.fromJson(
        jsonSerialization['penaltyEnabled'],
      ),
      wasPaused: _iss.BoolJsonExtension.fromJson(
        jsonSerialization['wasPaused'],
      ),
      timeLimitMs: jsonSerialization['timeLimitMs'] as int?,
      guaranteePercent: jsonSerialization['guaranteePercent'] as int,
      streakStep: jsonSerialization['streakStep'] as int,
      streakCap: jsonSerialization['streakCap'] as int,
      startedAtUtc: _iss.DateTimeJsonExtension.fromJson(
        jsonSerialization['startedAtUtc'],
      ),
      finishedAtUtc: _iss.DateTimeJsonExtension.fromJson(
        jsonSerialization['finishedAtUtc'],
      ),
      answers: _i7tc54l3.Protocol().deserialize<List<_i7tc54l3.AnswerDto>>(
        jsonSerialization['answers'],
      ),
    );
  }

  /// Yük şeması sürümü (outbox `v`).
  int uploadSchemaVersion;

  /// Küçük harfli UUID v4 (idempotency anahtarı).
  String runId;

  String packVersion;

  int scoringVersion;

  /// Soru sayısı (1-50); cevap sayısına eşit olmalı.
  int questionCount;

  _i7tc54l3.QuizModeDto mode;

  _i7tc54l3.RoundSourceDto source;

  _i7tc54l3.DifficultyDto difficulty;

  /// null: kayıtlı ayar ya da karışık; liste: seçilen konular; boş liste geçersiz.
  List<String>? topicIds;

  bool penaltyEnabled;

  /// Ara verilmiş tur En hızlı sıralamasına girmez (outbox `paused`).
  bool wasPaused;

  /// Yalnız çapraz doğrulama; süresizde null. Puan moddan türetilen sınırla hesaplanır.
  int? timeLimitMs;

  /// Puanlama politikası parametreleri; sunucu körü körüne kabul etmez.
  int guaranteePercent;

  int streakStep;

  int streakCap;

  /// Yalnız bilgi amaçlı (haftaya hangisinin esas olacağı B2/B3'te seçilir).
  DateTime startedAtUtc;

  DateTime finishedAtUtc;

  List<_i7tc54l3.AnswerDto> answers;

  /// Returns a shallow copy of this [RoundUploadDto]
  /// with some or all fields replaced by the given arguments.
  @_iss.useResult
  RoundUploadDto copyWith({
    int? uploadSchemaVersion,
    String? runId,
    String? packVersion,
    int? scoringVersion,
    int? questionCount,
    _i7tc54l3.QuizModeDto? mode,
    _i7tc54l3.RoundSourceDto? source,
    _i7tc54l3.DifficultyDto? difficulty,
    List<String>? topicIds = const _iss.$UndefinedList<String>(),
    bool? penaltyEnabled,
    bool? wasPaused,
    int? timeLimitMs,
    int? guaranteePercent,
    int? streakStep,
    int? streakCap,
    DateTime? startedAtUtc,
    DateTime? finishedAtUtc,
    List<_i7tc54l3.AnswerDto>? answers,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'RoundUploadDto',
      'uploadSchemaVersion': uploadSchemaVersion,
      'runId': runId,
      'packVersion': packVersion,
      'scoringVersion': scoringVersion,
      'questionCount': questionCount,
      'mode': mode.toJson(),
      'source': source.toJson(),
      'difficulty': difficulty.toJson(),
      if (topicIds != null) 'topicIds': topicIds?.toJson(),
      'penaltyEnabled': penaltyEnabled,
      'wasPaused': wasPaused,
      if (timeLimitMs != null) 'timeLimitMs': timeLimitMs,
      'guaranteePercent': guaranteePercent,
      'streakStep': streakStep,
      'streakCap': streakCap,
      'startedAtUtc': startedAtUtc.toJson(),
      'finishedAtUtc': finishedAtUtc.toJson(),
      'answers': answers.toJson(valueToJson: (v) => v.toJson()),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'RoundUploadDto',
      'uploadSchemaVersion': uploadSchemaVersion,
      'runId': runId,
      'packVersion': packVersion,
      'scoringVersion': scoringVersion,
      'questionCount': questionCount,
      'mode': mode.toJson(),
      'source': source.toJson(),
      'difficulty': difficulty.toJson(),
      if (topicIds != null) 'topicIds': topicIds?.toJson(),
      'penaltyEnabled': penaltyEnabled,
      'wasPaused': wasPaused,
      if (timeLimitMs != null) 'timeLimitMs': timeLimitMs,
      'guaranteePercent': guaranteePercent,
      'streakStep': streakStep,
      'streakCap': streakCap,
      'startedAtUtc': startedAtUtc.toJson(),
      'finishedAtUtc': finishedAtUtc.toJson(),
      'answers': answers.toJson(valueToJson: (v) => v.toJsonForProtocol()),
    };
  }

  @override
  String toString() {
    return _iss.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _RoundUploadDtoImpl extends RoundUploadDto {
  _RoundUploadDtoImpl({
    required int uploadSchemaVersion,
    required String runId,
    required String packVersion,
    required int scoringVersion,
    required int questionCount,
    required _i7tc54l3.QuizModeDto mode,
    required _i7tc54l3.RoundSourceDto source,
    required _i7tc54l3.DifficultyDto difficulty,
    List<String>? topicIds,
    required bool penaltyEnabled,
    required bool wasPaused,
    int? timeLimitMs,
    required int guaranteePercent,
    required int streakStep,
    required int streakCap,
    required DateTime startedAtUtc,
    required DateTime finishedAtUtc,
    required List<_i7tc54l3.AnswerDto> answers,
  }) : super._(
         uploadSchemaVersion: uploadSchemaVersion,
         runId: runId,
         packVersion: packVersion,
         scoringVersion: scoringVersion,
         questionCount: questionCount,
         mode: mode,
         source: source,
         difficulty: difficulty,
         topicIds: topicIds,
         penaltyEnabled: penaltyEnabled,
         wasPaused: wasPaused,
         timeLimitMs: timeLimitMs,
         guaranteePercent: guaranteePercent,
         streakStep: streakStep,
         streakCap: streakCap,
         startedAtUtc: startedAtUtc,
         finishedAtUtc: finishedAtUtc,
         answers: answers,
       );

  /// Returns a shallow copy of this [RoundUploadDto]
  /// with some or all fields replaced by the given arguments.
  @_iss.useResult
  @override
  RoundUploadDto copyWith({
    int? uploadSchemaVersion,
    String? runId,
    String? packVersion,
    int? scoringVersion,
    int? questionCount,
    _i7tc54l3.QuizModeDto? mode,
    _i7tc54l3.RoundSourceDto? source,
    _i7tc54l3.DifficultyDto? difficulty,
    List<String>? topicIds = const _iss.$UndefinedList<String>(),
    bool? penaltyEnabled,
    bool? wasPaused,
    Object? timeLimitMs = _Undefined,
    int? guaranteePercent,
    int? streakStep,
    int? streakCap,
    DateTime? startedAtUtc,
    DateTime? finishedAtUtc,
    List<_i7tc54l3.AnswerDto>? answers,
  }) {
    return RoundUploadDto(
      uploadSchemaVersion: uploadSchemaVersion ?? this.uploadSchemaVersion,
      runId: runId ?? this.runId,
      packVersion: packVersion ?? this.packVersion,
      scoringVersion: scoringVersion ?? this.scoringVersion,
      questionCount: questionCount ?? this.questionCount,
      mode: mode ?? this.mode,
      source: source ?? this.source,
      difficulty: difficulty ?? this.difficulty,
      topicIds: topicIds is _iss.UndefinedSentinel
          ? this.topicIds?.map((e0) => e0).toList()
          : topicIds,
      penaltyEnabled: penaltyEnabled ?? this.penaltyEnabled,
      wasPaused: wasPaused ?? this.wasPaused,
      timeLimitMs: timeLimitMs is int? ? timeLimitMs : this.timeLimitMs,
      guaranteePercent: guaranteePercent ?? this.guaranteePercent,
      streakStep: streakStep ?? this.streakStep,
      streakCap: streakCap ?? this.streakCap,
      startedAtUtc: startedAtUtc ?? this.startedAtUtc,
      finishedAtUtc: finishedAtUtc ?? this.finishedAtUtc,
      answers: answers ?? this.answers.map((e0) => e0.copyWith()).toList(),
    );
  }
}
