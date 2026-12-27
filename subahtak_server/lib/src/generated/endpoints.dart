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
import 'package:serverpod/serverpod.dart' as _is;
import '../ask_endpoint.dart' as _irj9vlke;
import '../night/room_endpoint.dart' as _izzacg3k;

class Endpoints extends _is.EndpointDispatch {
  @override
  void initializeEndpoints(_is.Server server) {
    initializeOwnEndpoints(server);
  }

  @override
  void initializeOwnEndpoints(_is.Server server) {
    var endpoints = <String, _is.Endpoint>{
      'ask': _irj9vlke.AskEndpoint()
        ..initialize(
          server,
          'ask',
          null,
        ),
      'room': _izzacg3k.RoomEndpoint()
        ..initialize(
          server,
          'room',
          null,
        ),
    };
    connectors['ask'] = _is.EndpointConnector(
      name: 'ask',
      endpoint: endpoints['ask']!,
      methodConnectors: {
        'ask': _is.MethodConnector(
          name: 'ask',
          params: {
            'question': _is.ParameterDescription(
              name: 'question',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'lang': _is.ParameterDescription(
              name: 'lang',
              type: _is.getType<String?>(),
              nullable: true,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['ask'] as _irj9vlke.AskEndpoint).ask(
                session,
                params['question'],
                params['lang'],
              ),
        ),
      },
    );
    connectors['room'] = _is.EndpointConnector(
      name: 'room',
      endpoint: endpoints['room']!,
      methodConnectors: {
        'look': _is.MethodConnector(
          name: 'look',
          params: {
            'roomId': _is.ParameterDescription(
              name: 'roomId',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['room'] as _izzacg3k.RoomEndpoint).look(
                session,
                params['roomId'],
              ),
        ),
        'answer': _is.MethodConnector(
          name: 'answer',
          params: {
            'roomId': _is.ParameterDescription(
              name: 'roomId',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'by': _is.ParameterDescription(
              name: 'by',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['room'] as _izzacg3k.RoomEndpoint).answer(
                session,
                params['roomId'],
                params['by'],
              ),
        ),
        'watch': _is.MethodStreamConnector(
          name: 'watch',
          params: {
            'roomId': _is.ParameterDescription(
              name: 'roomId',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          streamParams: {},
          returnType: _is.MethodStreamReturnType.streamType,
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
                Map<String, Stream> streamParams,
              ) => (endpoints['room'] as _izzacg3k.RoomEndpoint).watch(
                session,
                params['roomId'],
              ),
        ),
      },
    );
  }
}
