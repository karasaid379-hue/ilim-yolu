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
import 'package:serverpod_serialization/serverpod_serialization.dart' as _iss;

/// Turdaki tek cevap. `readingMs` bilerek YOK (yaş ve ekran okuyucu kullanımını
/// dolaylı olarak ele verir; puanda kullanılmaz). Doğruluk ve puan da yok:
/// sunucu bunları içerik paketinden ve ilim_core'dan hesaplar.
abstract class AnswerDto
    implements _iss.SerializableModel, _iss.ProtocolSerialization {
  AnswerDto._({
    required this.idx,
    required this.questionId,
    this.choice,
    this.answerMs,
  });

  factory AnswerDto({
    required int idx,
    required String questionId,
    int? choice,
    int? answerMs,
  }) = _AnswerDtoImpl;

  factory AnswerDto.fromJson(Map<String, dynamic> jsonSerialization) {
    return AnswerDto(
      idx: jsonSerialization['idx'] as int,
      questionId: jsonSerialization['questionId'] as String,
      choice: jsonSerialization['choice'] as int?,
      answerMs: jsonSerialization['answerMs'] as int?,
    );
  }

  /// Sorunun turdaki sırası (0'dan başlar).
  int idx;

  String questionId;

  /// Seçilen şık; süre dolduysa null.
  int? choice;

  /// Cevap süresi (ms). Süre dolduysa null olabilir ya da ölçülen/sınır süre
  /// yazılabilir (Dal 1 sınır değerini yazar); ikisi de geçerlidir.
  int? answerMs;

  /// Returns a shallow copy of this [AnswerDto]
  /// with some or all fields replaced by the given arguments.
  @_iss.useResult
  AnswerDto copyWith({
    int? idx,
    String? questionId,
    int? choice,
    int? answerMs,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'AnswerDto',
      'idx': idx,
      'questionId': questionId,
      if (choice != null) 'choice': choice,
      if (answerMs != null) 'answerMs': answerMs,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'AnswerDto',
      'idx': idx,
      'questionId': questionId,
      if (choice != null) 'choice': choice,
      if (answerMs != null) 'answerMs': answerMs,
    };
  }

  @override
  String toString() {
    return _iss.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _AnswerDtoImpl extends AnswerDto {
  _AnswerDtoImpl({
    required int idx,
    required String questionId,
    int? choice,
    int? answerMs,
  }) : super._(
         idx: idx,
         questionId: questionId,
         choice: choice,
         answerMs: answerMs,
       );

  /// Returns a shallow copy of this [AnswerDto]
  /// with some or all fields replaced by the given arguments.
  @_iss.useResult
  @override
  AnswerDto copyWith({
    int? idx,
    String? questionId,
    Object? choice = _Undefined,
    Object? answerMs = _Undefined,
  }) {
    return AnswerDto(
      idx: idx ?? this.idx,
      questionId: questionId ?? this.questionId,
      choice: choice is int? ? choice : this.choice,
      answerMs: answerMs is int? ? answerMs : this.answerMs,
    );
  }
}
