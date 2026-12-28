import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:pos_core/pos_core.dart';

PosApi apiWith(
  Future<http.Response> Function(http.Request request) handler, {
  Duration timeout = const Duration(seconds: 8),
}) {
  return PosApi(
    config: PosApiConfig(
      baseUrl: 'http://test.local',
      requestTimeout: timeout,
    ),
    httpClient: MockClient(handler),
  );
}

void main() {
  group('PosApi.checkHealth', () {
    test('parses a healthy response', () async {
      String? seenPath;
      String? seenMethod;
      final api = apiWith((request) async {
        seenPath = request.url.path;
        seenMethod = request.method;
        return http.Response(
          jsonEncode({
            'status': 'ok',
            'database': 'ok',
            'version': 'test',
            'time': '2026-12-27T10:00:00Z',
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      });
      final health = await api.checkHealth();
      expect(seenMethod, 'GET');
      expect(seenPath, '/api/v1/health');
      expect(health.status, 'ok');
      expect(health.database, 'ok');
      expect(health.version, 'test');
    });

    test('maps HTTP 503 to a status-code exception with detail', () async {
      final api = apiWith((request) async {
        return http.Response(
          jsonEncode({
            'title': 'Service Unavailable',
            'detail': 'database unreachable',
          }),
          503,
        );
      });
      await expectLater(
        api.checkHealth(),
        throwsA(
          isA<PosApiException>()
              .having((e) => e.statusCode, 'statusCode', 503)
              .having((e) => e.message, 'message', 'database unreachable')
              .having((e) => e.isNetworkError, 'isNetworkError', isFalse)
              .having((e) => e.isTimeout, 'isTimeout', isFalse),
        ),
      );
    });

    test('maps transport failures to a network error', () async {
      final api = apiWith((request) async {
        throw http.ClientException('connection refused', request.url);
      });
      await expectLater(
        api.checkHealth(),
        throwsA(
          isA<PosApiException>()
              .having((e) => e.isNetworkError, 'isNetworkError', isTrue)
              .having((e) => e.statusCode, 'statusCode', isNull),
        ),
      );
    });

    test('maps slow responses to a timeout error', () async {
      final api = apiWith(
        (request) async {
          await Future<void>.delayed(const Duration(milliseconds: 150));
          return http.Response('{}', 200);
        },
        timeout: const Duration(milliseconds: 20),
      );
      await expectLater(
        api.checkHealth(),
        throwsA(
          isA<PosApiException>()
              .having((e) => e.isTimeout, 'isTimeout', isTrue)
              .having((e) => e.statusCode, 'statusCode', isNull),
        ),
      );
    });

    test('rejects malformed success payloads', () async {
      final api = apiWith((request) async => http.Response('not json', 200));
      await expectLater(
        api.checkHealth(),
        throwsA(
          isA<PosApiException>()
              .having((e) => e.statusCode, 'statusCode', isNull)
              .having(
                (e) => e.message,
                'message',
                contains('Unexpected health response'),
              ),
        ),
      );
    });
  });

  group('PosApi.request', () {
    test('sends auth header, query and JSON body; decodes JSON', () async {
      http.Request? seen;
      final api = apiWith((request) async {
        seen = request;
        return http.Response(
          jsonEncode([
            {'id': '1'},
          ]),
          200,
        );
      });
      api.authToken = 'token-value';
      final result = await api.request(
        'POST',
        '/api/v1/things',
        query: {'station': 'kitchen'},
        body: {'name': 'Prato'},
      );
      expect(seen!.method, 'POST');
      expect(seen!.url.path, '/api/v1/things');
      expect(seen!.url.queryParameters, {'station': 'kitchen'});
      expect(seen!.headers['Authorization'], 'Bearer token-value');
      expect(seen!.headers['Content-Type'], 'application/json');
      expect(jsonDecode(seen!.body), {'name': 'Prato'});
      expect(result, [
        {'id': '1'},
      ]);
    });

    test('omits Authorization when unauthenticated or token empty', () async {
      final headers = <String?>[];
      final api = apiWith((request) async {
        headers.add(request.headers['Authorization']);
        return http.Response('{}', 200);
      });
      await api.getJson('/api/v1/public/menu');
      api.authToken = '';
      await api.getJson('/api/v1/things');
      expect(headers, [null, null]);
    });

    test('returns null for 204 and empty bodies', () async {
      final api = apiWith((request) async => http.Response('', 204));
      expect(await api.deleteJson('/api/v1/things/1'), isNull);
      final empty = apiWith((request) async => http.Response('', 200));
      expect(await empty.getJson('/api/v1/things/1'), isNull);
    });

    test('returns plain text when the body is not JSON', () async {
      final api = apiWith((request) async => http.Response('OK', 200));
      expect(await api.getJson('/api/v1/plain'), 'OK');
    });

    test('uses UTF-8 for JSON responses', () async {
      final api = apiWith((request) async {
        return http.Response.bytes(
          utf8.encode('{"name":"Café"}'),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      });
      expect(await api.getJson('/api/v1/thing'), {'name': 'Café'});
    });

    test('extracts problem messages in priority order', () async {
      final cases = <String, (Map<String, dynamic>, String)>{
        'first error': (
          {
            'errors': [
              {'message': 'specific validation'},
            ],
            'detail': 'less specific',
          },
          'specific validation',
        ),
        'detail only': ({'detail': 'detail message'}, 'detail message'),
        'title only': ({'title': 'title message'}, 'title message'),
      };
      for (final entry in cases.entries) {
        final api = apiWith((request) async {
          return http.Response(jsonEncode(entry.value.$1), 422);
        });
        await expectLater(
          api.getJson('/api/v1/thing'),
          throwsA(
            isA<PosApiException>()
                .having((e) => e.statusCode, 'statusCode', 422)
                .having((e) => e.message, 'message', entry.value.$2),
          ),
          reason: entry.key,
        );
      }
      final fallback = apiWith(
        (request) async => http.Response('not-json', 500),
      );
      await expectLater(
        fallback.getJson('/api/v1/thing'),
        throwsA(
          isA<PosApiException>().having(
            (e) => e.message,
            'message',
            'The API returned HTTP 500.',
          ),
        ),
      );
    });

    test('maps transport failures and timeouts', () async {
      final failing = apiWith((request) async {
        throw http.ClientException('offline', request.url);
      });
      await expectLater(
        failing.getJson('/api/v1/things'),
        throwsA(
          isA<PosApiException>()
              .having((e) => e.isNetworkError, 'isNetworkError', isTrue)
              .having((e) => e.statusCode, 'statusCode', isNull),
        ),
      );

      final slow = apiWith(
        (request) async {
          await Future<void>.delayed(const Duration(milliseconds: 150));
          return http.Response('{}', 200);
        },
        timeout: const Duration(milliseconds: 20),
      );
      await expectLater(
        slow.getJson('/api/v1/things'),
        throwsA(
          isA<PosApiException>()
              .having((e) => e.isTimeout, 'isTimeout', isTrue)
              .having((e) => e.isNetworkError, 'isNetworkError', isFalse),
        ),
      );
    });
  });
}
