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
import 'package:serverpod/serverpod.dart' as _is;

import '../endpoints/assistant_endpoint.dart' as _i09qcvze;
import '../endpoints/avatar_endpoint.dart' as _i192ku2b;
import '../endpoints/version_endpoint.dart' as _i835vkre;

class Endpoints extends _is.EndpointDispatch {
  @override
  void initializeEndpoints(_is.Server server) {
    initializeOwnEndpoints(server);
  }

  @override
  void initializeOwnEndpoints(_is.Server server) {
    var endpoints = <String, _is.Endpoint>{
      'assistant': _i09qcvze.AssistantEndpoint()
        ..initialize(
          server,
          'assistant',
          null,
        ),
      'avatar': _i192ku2b.AvatarEndpoint()
        ..initialize(
          server,
          'avatar',
          null,
        ),
      'version': _i835vkre.VersionEndpoint()
        ..initialize(
          server,
          'version',
          null,
        ),
    };
    connectors['assistant'] = _is.EndpointConnector(
      name: 'assistant',
      endpoint: endpoints['assistant']!,
      methodConnectors: {
        'parseQuizIntent': _is.MethodConnector(
          name: 'parseQuizIntent',
          params: {
            'request': _is.ParameterDescription(
              name: 'request',
              type: _is.getType<_i7tc54l3.AssistantParseRequest>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['assistant'] as _i09qcvze.AssistantEndpoint)
                  .parseQuizIntent(
                    session,
                    params['request'],
                  ),
        ),
        'policy': _is.MethodConnector(
          name: 'policy',
          params: {},
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['assistant'] as _i09qcvze.AssistantEndpoint)
                  .policy(session),
        ),
        'reportMisunderstanding': _is.MethodConnector(
          name: 'reportMisunderstanding',
          params: {
            'report': _is.ParameterDescription(
              name: 'report',
              type: _is.getType<_i7tc54l3.MisunderstandingReport>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['assistant'] as _i09qcvze.AssistantEndpoint)
                  .reportMisunderstanding(
                    session,
                    params['report'],
                  ),
        ),
      },
    );
    connectors['avatar'] = _is.EndpointConnector(
      name: 'avatar',
      endpoint: endpoints['avatar']!,
      methodConnectors: {
        'policy': _is.MethodConnector(
          name: 'policy',
          params: {},
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['avatar'] as _i192ku2b.AvatarEndpoint)
                  .policy(session),
        ),
        'grantConsent': _is.MethodConnector(
          name: 'grantConsent',
          params: {
            'acceptance': _is.ParameterDescription(
              name: 'acceptance',
              type: _is.getType<_i7tc54l3.AvatarConsentAcceptance>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['avatar'] as _i192ku2b.AvatarEndpoint)
                  .grantConsent(
                    session,
                    params['acceptance'],
                  ),
        ),
        'revokeConsent': _is.MethodConnector(
          name: 'revokeConsent',
          params: {
            'request': _is.ParameterDescription(
              name: 'request',
              type: _is.getType<_i7tc54l3.AvatarRevokeRequest>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['avatar'] as _i192ku2b.AvatarEndpoint)
                  .revokeConsent(
                    session,
                    params['request'],
                  ),
        ),
        'suggest': _is.MethodConnector(
          name: 'suggest',
          params: {
            'request': _is.ParameterDescription(
              name: 'request',
              type: _is.getType<_i7tc54l3.AvatarSuggestRequest>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['avatar'] as _i192ku2b.AvatarEndpoint).suggest(
                    session,
                    params['request'],
                  ),
        ),
      },
    );
    connectors['version'] = _is.EndpointConnector(
      name: 'version',
      endpoint: endpoints['version']!,
      methodConnectors: {
        'get': _is.MethodConnector(
          name: 'get',
          params: {},
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['version'] as _i835vkre.VersionEndpoint)
                  .get(session),
        ),
      },
    );
  }
}
