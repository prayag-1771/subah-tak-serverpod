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

/// One reading from a room, already weighed against the room's own clean air.
abstract class RoomReading
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  RoomReading._({
    this.id,
    required this.roomId,
    required this.at,
    required this.level,
    required this.driver,
    required this.pm25,
    this.pm1,
    this.pm10,
    required this.gas,
    required this.air,
    required this.temp,
    required this.rh,
    required this.fan,
  });

  factory RoomReading({
    int? id,
    required String roomId,
    required int at,
    required double level,
    required String driver,
    required double pm25,
    double? pm1,
    double? pm10,
    required double gas,
    required double air,
    required double temp,
    required double rh,
    required bool fan,
  }) = _RoomReadingImpl;

  factory RoomReading.fromJson(Map<String, dynamic> jsonSerialization) {
    return RoomReading(
      id: jsonSerialization['id'] as int?,
      roomId: jsonSerialization['roomId'] as String,
      at: jsonSerialization['at'] as int,
      level: (jsonSerialization['level'] as num).toDouble(),
      driver: jsonSerialization['driver'] as String,
      pm25: (jsonSerialization['pm25'] as num).toDouble(),
      pm1: (jsonSerialization['pm1'] as num?)?.toDouble(),
      pm10: (jsonSerialization['pm10'] as num?)?.toDouble(),
      gas: (jsonSerialization['gas'] as num).toDouble(),
      air: (jsonSerialization['air'] as num).toDouble(),
      temp: (jsonSerialization['temp'] as num).toDouble(),
      rh: (jsonSerialization['rh'] as num).toDouble(),
      fan: _isc.BoolJsonExtension.fromJson(jsonSerialization['fan']),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  String roomId;

  /// Milliseconds on the room's own clock.
  int at;

  /// The Smoke-Gas Index: 0 is the room's clean air, 100 its danger line.
  double level;

  /// Which sensor drives the index: smoke, gas or air.
  String driver;

  double pm25;

  double? pm1;

  double? pm10;

  double gas;

  double air;

  double temp;

  double rh;

  bool fan;

  /// Returns a shallow copy of this [RoomReading]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  RoomReading copyWith({
    int? id,
    String? roomId,
    int? at,
    double? level,
    String? driver,
    double? pm25,
    double? pm1,
    double? pm10,
    double? gas,
    double? air,
    double? temp,
    double? rh,
    bool? fan,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'RoomReading',
      if (id != null) 'id': id,
      'roomId': roomId,
      'at': at,
      'level': level,
      'driver': driver,
      'pm25': pm25,
      if (pm1 != null) 'pm1': pm1,
      if (pm10 != null) 'pm10': pm10,
      'gas': gas,
      'air': air,
      'temp': temp,
      'rh': rh,
      'fan': fan,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'RoomReading',
      if (id != null) 'id': id,
      'roomId': roomId,
      'at': at,
      'level': level,
      'driver': driver,
      'pm25': pm25,
      if (pm1 != null) 'pm1': pm1,
      if (pm10 != null) 'pm10': pm10,
      'gas': gas,
      'air': air,
      'temp': temp,
      'rh': rh,
      'fan': fan,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _RoomReadingImpl extends RoomReading {
  _RoomReadingImpl({
    int? id,
    required String roomId,
    required int at,
    required double level,
    required String driver,
    required double pm25,
    double? pm1,
    double? pm10,
    required double gas,
    required double air,
    required double temp,
    required double rh,
    required bool fan,
  }) : super._(
         id: id,
         roomId: roomId,
         at: at,
         level: level,
         driver: driver,
         pm25: pm25,
         pm1: pm1,
         pm10: pm10,
         gas: gas,
         air: air,
         temp: temp,
         rh: rh,
         fan: fan,
       );

  /// Returns a shallow copy of this [RoomReading]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  RoomReading copyWith({
    Object? id = _Undefined,
    String? roomId,
    int? at,
    double? level,
    String? driver,
    double? pm25,
    Object? pm1 = _Undefined,
    Object? pm10 = _Undefined,
    double? gas,
    double? air,
    double? temp,
    double? rh,
    bool? fan,
  }) {
    return RoomReading(
      id: id is int? ? id : this.id,
      roomId: roomId ?? this.roomId,
      at: at ?? this.at,
      level: level ?? this.level,
      driver: driver ?? this.driver,
      pm25: pm25 ?? this.pm25,
      pm1: pm1 is double? ? pm1 : this.pm1,
      pm10: pm10 is double? ? pm10 : this.pm10,
      gas: gas ?? this.gas,
      air: air ?? this.air,
      temp: temp ?? this.temp,
      rh: rh ?? this.rh,
      fan: fan ?? this.fan,
    );
  }
}
