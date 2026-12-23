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

/// Akıllı Rehber çevrimiçi anlama yanıt durumu (ADR 0024 §2). Adla serileştirilir;
/// bilinmeyen ad seriden çözülürken hata verir ve istemci bunu yedeğe düşme sayar.
/// `ok` dışındaki her durumda istemci kural tabanlı sonucu birebir kullanır.
enum AssistantParseStatus implements _iss.SerializableModel {
  ok,
  disabled,
  disclosureOutdated,
  badRequest,
  rejectedTooLong,
  rejectedPii,
  rejectedInappropriate,
  rateLimited,
  budgetExhausted,
  busy,
  catalogUnsupported,
  providerUnavailable,
  invalidOutput;

  static AssistantParseStatus fromJson(String name) {
    switch (name) {
      case 'ok':
        return AssistantParseStatus.ok;
      case 'disabled':
        return AssistantParseStatus.disabled;
      case 'disclosureOutdated':
        return AssistantParseStatus.disclosureOutdated;
      case 'badRequest':
        return AssistantParseStatus.badRequest;
      case 'rejectedTooLong':
        return AssistantParseStatus.rejectedTooLong;
      case 'rejectedPii':
        return AssistantParseStatus.rejectedPii;
      case 'rejectedInappropriate':
        return AssistantParseStatus.rejectedInappropriate;
      case 'rateLimited':
        return AssistantParseStatus.rateLimited;
      case 'budgetExhausted':
        return AssistantParseStatus.budgetExhausted;
      case 'busy':
        return AssistantParseStatus.busy;
      case 'catalogUnsupported':
        return AssistantParseStatus.catalogUnsupported;
      case 'providerUnavailable':
        return AssistantParseStatus.providerUnavailable;
      case 'invalidOutput':
        return AssistantParseStatus.invalidOutput;
      default:
        throw ArgumentError(
          'Value "$name" cannot be converted to "AssistantParseStatus"',
        );
    }
  }

  @override
  String toJson() => name;

  @override
  String toString() => name;
}
