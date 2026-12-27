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
import 'package:serverpod_client/serverpod_client.dart' as _isc;

/// Something fetched once and kept, such as tonight's weather forecast.
abstract class Kept
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  Kept._({
    this.id,
    required this.key,
    required this.value,
    required this.at,
  });

  factory Kept({
    int? id,
    required String key,
    required String value,
    required DateTime at,
  }) = _KeptImpl;

  factory Kept.fromJson(Map<String, dynamic> jsonSerialization) {
    return Kept(
      id: jsonSerialization['id'] as int?,
      key: jsonSerialization['key'] as String,
      value: jsonSerialization['value'] as String,
      at: _isc.DateTimeJsonExtension.fromJson(jsonSerialization['at']),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  String key;

  String value;

  DateTime at;

  /// Returns a shallow copy of this [Kept]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  Kept copyWith({
    int? id,
    String? key,
    String? value,
    DateTime? at,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Kept',
      if (id != null) 'id': id,
      'key': key,
      'value': value,
      'at': at.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'Kept',
      if (id != null) 'id': id,
      'key': key,
      'value': value,
      'at': at.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _KeptImpl extends Kept {
  _KeptImpl({
    int? id,
    required String key,
    required String value,
    required DateTime at,
  }) : super._(
         id: id,
         key: key,
         value: value,
         at: at,
       );

  /// Returns a shallow copy of this [Kept]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  Kept copyWith({
    Object? id = _Undefined,
    String? key,
    String? value,
    DateTime? at,
  }) {
    return Kept(
      id: id is int? ? id : this.id,
      key: key ?? this.key,
      value: value ?? this.value,
      at: at ?? this.at,
    );
  }
}
