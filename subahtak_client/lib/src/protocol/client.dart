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
import 'dart:async' as _ida;
import 'package:http/http.dart' as _i85jenna;
import 'package:serverpod_client/serverpod_client.dart' as _isc;
import 'package:subahtak_client/src/protocol/rooms/room_summary.dart'
    as _i6oakgxv;
import 'protocol.dart' as _il2as5qe;

/// Questions about heaters, angithis and fresh air, answered word for word from the checked documents.
/// {@category Endpoint}
class EndpointAsk extends _isc.EndpointRef {
  EndpointAsk(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'ask';

  /// The answer with its sources, as JSON. `lang` is `hi` or `en`, or null to follow the question.
  _ida.Future<String> ask(
    String question,
    String? lang,
  ) => caller.callServerEndpoint<String>(
    'ask',
    'ask',
    {
      'question': question,
      'lang': lang,
    },
  );
}

/// A room for a Flutter app, through the generated client: `client.room.look('demo')`.
/// The website reads the same rooms over plain JSON (see `web/api_route.dart`).
/// {@category Endpoint}
class EndpointRoom extends _isc.EndpointRef {
  EndpointRoom(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'room';

  /// The room right now, in a few words. Null when there is no such room.
  _ida.Future<_i6oakgxv.RoomSummary?> look(String roomId) =>
      caller.callServerEndpoint<_i6oakgxv.RoomSummary?>(
        'room',
        'look',
        {'roomId': roomId},
      );

  /// The room every few seconds, for as long as the app listens.
  _ida.Stream<_i6oakgxv.RoomSummary> watch(String roomId) =>
      caller.callStreamingServerEndpoint<
        _ida.Stream<_i6oakgxv.RoomSummary>,
        _i6oakgxv.RoomSummary
      >(
        'room',
        'watch',
        {'roomId': roomId},
        {},
      );

  /// "I'm awake", "I'm going": stops the alert from waking anyone further. False when nobody was being waited for.
  _ida.Future<bool> answer(
    String roomId,
    String by,
  ) => caller.callServerEndpoint<bool>(
    'room',
    'answer',
    {
      'roomId': roomId,
      'by': by,
    },
  );
}

class Client extends _isc.ServerpodClientShared {
  Client(
    String host, {
    dynamic securityContext,
    Duration? streamingConnectionTimeout,
    Duration? connectionTimeout,
    Function(
      _isc.MethodCallContext,
      Object,
      StackTrace,
    )?
    onFailedCall,
    Function(_isc.MethodCallContext)? onSucceededCall,
    bool? disconnectStreamsOnLostInternetConnection,
    _i85jenna.Client? httpClientOverride,
  }) : super(
         host,
         _il2as5qe.Protocol(),
         securityContext: securityContext,
         streamingConnectionTimeout: streamingConnectionTimeout,
         connectionTimeout: connectionTimeout,
         onFailedCall: onFailedCall,
         onSucceededCall: onSucceededCall,
         disconnectStreamsOnLostInternetConnection:
             disconnectStreamsOnLostInternetConnection,
         httpClientOverride: httpClientOverride,
       );

  late final EndpointAsk ask = EndpointAsk(this);

  late final EndpointRoom room = EndpointRoom(this);

  @override
  Map<String, _isc.EndpointRef> get endpointRefLookup => {
    'ask': ask,
    'room': room,
  };

  @override
  Map<String, _isc.ModuleEndpointCaller> get moduleLookup => {};
}
