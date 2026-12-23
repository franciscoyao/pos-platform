import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../generated/api.dart';
import 'api_config.dart';

/// Error raised by [PosApi] with a message suitable for showing to users.
class PosApiException implements Exception {
  const PosApiException(
    this.message, {
    this.statusCode,
    this.isNetworkError = false,
    this.isTimeout = false,
  });

  final String message;

  /// HTTP status code when the server answered with an error response.
  final int? statusCode;

  /// True when the request never reached the server.
  final bool isNetworkError;

  /// True when the server did not answer within the request timeout.
  final bool isTimeout;

  @override
  String toString() =>
      statusCode == null ? 'PosApiException: $message' : 'PosApiException($statusCode): $message';
}

/// Typed facade over the generated OpenAPI client.
///
/// Business endpoints added in later phases get a method here; the generated
/// classes stay untouched so the client can be regenerated safely.
class PosApi {
  PosApi({required this.config, http.Client? httpClient})
      : _httpClient = httpClient ?? http.Client(),
        _ownsHttpClient = httpClient == null {
    final apiClient = ApiClient(basePath: config.baseUrl);
    apiClient.client = _httpClient;
    _client = apiClient;
    _systemApi = SystemApi(apiClient);
  }

  final PosApiConfig config;
  final http.Client _httpClient;
  final bool _ownsHttpClient;
  late final ApiClient _client;
  late final SystemApi _systemApi;

  /// The generated low-level client.
  ApiClient get client => _client;

  /// Generated operations for the `system` tag.
  SystemApi get systemApi => _systemApi;

  /// Calls `GET /api/v1/health`.
  ///
  /// Returns the parsed [HealthBody] on HTTP 200. Throws [PosApiException] on
  /// timeouts, transport failures and error responses (for example HTTP 503
  /// when the API is running but PostgreSQL is unreachable).
  Future<HealthBody> checkHealth() async {
    final http.Response response;
    try {
      response = await _systemApi
          .healthWithHttpInfo()
          .timeout(config.requestTimeout);
    } on TimeoutException {
      throw PosApiException(
        'The API did not respond within ${config.requestTimeout.inSeconds}s.',
        isTimeout: true,
      );
    } on ApiException catch (error) {
      if (error.innerException != null) {
        throw PosApiException(
          'Could not reach the API at ${config.baseUrl}. Is the server running?',
          isNetworkError: true,
        );
      }
      throw PosApiException(
        error.message ?? 'The request failed.',
        statusCode: error.code,
      );
    }

    if (response.statusCode == 200) {
      try {
        final health = HealthBody.fromJson(jsonDecode(response.body));
        if (health == null) {
          throw const FormatException('Empty health response.');
        }
        return health;
      } on FormatException catch (error) {
        throw PosApiException('Unexpected health response: ${error.message}');
      }
    }

    throw PosApiException(
      _problemMessage(response),
      statusCode: response.statusCode,
    );
  }


  /// Bearer token for authenticated requests.
  String? authToken;

  /// Performs a JSON API request and decodes the response.
  ///
  /// Returns `null` for empty/204 responses, a `Map<String, dynamic>` for JSON
  /// objects and a `List<dynamic>` for JSON arrays.
  Future<dynamic> request(
    String method,
    String path, {
    Object? body,
    Map<String, String>? query,
    List<int>? bytes,
    String? contentType,
    bool authenticated = true,
  }) async {
    var uri = config.resolve(path);
    if (query != null && query.isNotEmpty) {
      uri = uri.replace(queryParameters: {
        ...uri.queryParameters,
        ...query,
      });
    }
    final headers = <String, String>{'Accept': 'application/json'};
    if (authenticated && authToken != null && authToken!.isNotEmpty) {
      headers['Authorization'] = 'Bearer $authToken';
    }
    http.Request req;
    if (bytes != null) {
      req = http.Request(method, uri);
      req.bodyBytes = bytes;
      if (contentType != null) headers['Content-Type'] = contentType;
    } else {
      req = http.Request(method, uri);
      if (body != null) {
        req.body = jsonEncode(body);
        headers['Content-Type'] = 'application/json';
      }
    }
    req.headers.addAll(headers);

    final http.Response response;
    try {
      final streamed = await _httpClient.send(req).timeout(config.requestTimeout);
      response = await http.Response.fromStream(streamed);
    } on TimeoutException {
      throw PosApiException(
        'The API did not respond within ${config.requestTimeout.inSeconds}s.',
        isTimeout: true,
      );
    } catch (_) {
      throw PosApiException(
        'Could not reach the API at ${config.baseUrl}. Is the server running?',
        isNetworkError: true,
      );
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      if (response.statusCode == 204 || response.bodyBytes.isEmpty) return null;
      try {
        return jsonDecode(utf8.decode(response.bodyBytes));
      } on FormatException {
        return response.body;
      }
    }
    throw PosApiException(
      _problemMessage(response),
      statusCode: response.statusCode,
    );
  }

  Future<dynamic> getJson(String path, {Map<String, String>? query}) =>
      request('GET', path, query: query);

  Future<dynamic> postJson(String path, {Object? body}) =>
      request('POST', path, body: body ?? const <String, dynamic>{});

  Future<dynamic> putJson(String path, {Object? body}) =>
      request('PUT', path, body: body ?? const <String, dynamic>{});

  Future<dynamic> deleteJson(String path, {Object? body}) =>
      request('DELETE', path, body: body);

  Future<dynamic> uploadBytes(String method, String path, List<int> bytes, String contentType) =>
      request(method, path, bytes: bytes, contentType: contentType);

  /// Downloads binary content (PDF, PNG, ZIP) from [path].
  Future<List<int>> download(String path) async {
    final uri = config.resolve(path);
    final headers = <String, String>{};
    if (authToken != null && authToken!.isNotEmpty) {
      headers['Authorization'] = 'Bearer $authToken';
    }
    final http.Response response;
    try {
      response = await _httpClient.get(uri, headers: headers).timeout(config.requestTimeout);
    } on TimeoutException {
      throw PosApiException('Download timed out.', isTimeout: true);
    } catch (_) {
      throw PosApiException('Could not reach the API at ${config.baseUrl}.', isNetworkError: true);
    }
    if (response.statusCode >= 200 && response.statusCode < 300) return response.bodyBytes;
    throw PosApiException(_problemMessage(response), statusCode: response.statusCode);
  }

  String _problemMessage(http.Response response) {
    try {
      final decoded = jsonDecode(response.body);
      if (decoded is Map) {
        final errors = decoded['errors'];
        if (errors is List && errors.isNotEmpty) {
          final first = errors.first;
          if (first is Map && first['message'] is String) return first['message'] as String;
        }
        final detail = decoded['detail'];
        if (detail is String && detail.isNotEmpty) return detail;
        final title = decoded['title'];
        if (title is String && title.isNotEmpty) return title;
      }
    } on FormatException {
      // Fall through to the generic message below.
    }
    return 'The API returned HTTP ${response.statusCode}.';
  }

  /// Releases the HTTP client when it was created by this instance.
  void close() {
    if (_ownsHttpClient) {
      _httpClient.close();
    }
  }
}
