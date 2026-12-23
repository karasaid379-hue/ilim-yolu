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

/// Zorluk filtresi. Dal 1 `Difficulty` (ilim_core) ile birebir aynı değerler.
enum DifficultyDto implements _iss.SerializableModel {
  easy,
  medium,
  hard,
  mixed;

  static DifficultyDto fromJson(String name) {
    switch (name) {
      case 'easy':
        return DifficultyDto.easy;
      case 'medium':
        return DifficultyDto.medium;
      case 'hard':
        return DifficultyDto.hard;
      case 'mixed':
        return DifficultyDto.mixed;
      default:
        throw ArgumentError(
          'Value "$name" cannot be converted to "DifficultyDto"',
        );
    }
  }

  @override
  String toJson() => name;

  @override
  String toString() => name;
}
