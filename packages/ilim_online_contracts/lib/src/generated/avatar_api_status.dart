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

/// Yapay zekâ avatarı uçlarının durum kodu (B6; plan §8.1, hat sırasıyla). Adla
/// serileştirilir; bilinmeyen ad seriden çözülürken hata verir ve istemci bunu yerel
/// yedeğe düşme sayar. Kodlar metin taşımaz.
enum AvatarApiStatus implements _iss.SerializableModel {
  ok,
  disabled,
  consentRequired,
  consentInvalid,
  badRequest,
  disclosureOutdated,
  rejectedTooLong,
  rejectedChildSignal,
  rejectedPii,
  rejectedSensitive,
  nothingToSend,
  rejectedInappropriate,
  rejectedOffTopic,
  rateLimited,
  budgetExhausted,
  catalogUnsupported,
  busy,
  providerUnavailable,
  invalidOutput;

  static AvatarApiStatus fromJson(String name) {
    switch (name) {
      case 'ok':
        return AvatarApiStatus.ok;
      case 'disabled':
        return AvatarApiStatus.disabled;
      case 'consentRequired':
        return AvatarApiStatus.consentRequired;
      case 'consentInvalid':
        return AvatarApiStatus.consentInvalid;
      case 'badRequest':
        return AvatarApiStatus.badRequest;
      case 'disclosureOutdated':
        return AvatarApiStatus.disclosureOutdated;
      case 'rejectedTooLong':
        return AvatarApiStatus.rejectedTooLong;
      case 'rejectedChildSignal':
        return AvatarApiStatus.rejectedChildSignal;
      case 'rejectedPii':
        return AvatarApiStatus.rejectedPii;
      case 'rejectedSensitive':
        return AvatarApiStatus.rejectedSensitive;
      case 'nothingToSend':
        return AvatarApiStatus.nothingToSend;
      case 'rejectedInappropriate':
        return AvatarApiStatus.rejectedInappropriate;
      case 'rejectedOffTopic':
        return AvatarApiStatus.rejectedOffTopic;
      case 'rateLimited':
        return AvatarApiStatus.rateLimited;
      case 'budgetExhausted':
        return AvatarApiStatus.budgetExhausted;
      case 'catalogUnsupported':
        return AvatarApiStatus.catalogUnsupported;
      case 'busy':
        return AvatarApiStatus.busy;
      case 'providerUnavailable':
        return AvatarApiStatus.providerUnavailable;
      case 'invalidOutput':
        return AvatarApiStatus.invalidOutput;
      default:
        throw ArgumentError(
          'Value "$name" cannot be converted to "AvatarApiStatus"',
        );
    }
  }

  @override
  String toJson() => name;

  @override
  String toString() => name;
}
