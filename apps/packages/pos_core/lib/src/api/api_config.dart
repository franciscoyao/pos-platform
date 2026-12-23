/// Configuration for reaching the POS Platform API.
class PosApiConfig {
  PosApiConfig({
    required String baseUrl,
    this.requestTimeout = const Duration(seconds: 8),
    this.healthPollInterval = const Duration(seconds: 10),
  }) : baseUrl = normalizeBaseUrl(baseUrl);

  /// Reads `API_BASE_URL` from `--dart-define` (default `http://localhost:8080`).
  ///
  /// Android emulators reach the host machine at `http://10.0.2.2:8080`.
  factory PosApiConfig.fromEnvironment({String? baseUrl}) {
    const fromDefine = String.fromEnvironment(
      'API_BASE_URL',
      defaultValue: defaultBaseUrl,
    );
    return PosApiConfig(baseUrl: baseUrl ?? fromDefine);
  }

  static const String defaultBaseUrl = 'http://localhost:8080';

  final String baseUrl;
  final Duration requestTimeout;
  final Duration healthPollInterval;

  /// Validates that [raw] is an absolute http(s) URL and strips trailing slashes.
  static String normalizeBaseUrl(String raw) {
    final trimmed = raw.trim();
    final uri = Uri.tryParse(trimmed);
    if (uri == null ||
        !uri.hasScheme ||
        (uri.scheme != 'http' && uri.scheme != 'https') ||
        uri.host.isEmpty) {
      throw ArgumentError.value(
        raw,
        'baseUrl',
        'Must be an http(s) URL such as http://localhost:8080',
      );
    }
    var normalized = trimmed;
    while (normalized.endsWith('/')) {
      normalized = normalized.substring(0, normalized.length - 1);
    }
    return normalized;
  }

  /// Resolves an API path such as `/api/v1/health` against [baseUrl].
  Uri resolve(String path) {
    final suffix = path.startsWith('/') ? path : '/$path';
    return Uri.parse('$baseUrl$suffix');
  }

  Uri get healthUri => resolve('/api/v1/health');

  /// Converts the HTTP base URL into a WebSocket URL for [path].
  Uri webSocketUri(String path) {
    final httpUri = resolve(path);
    return httpUri.replace(scheme: httpUri.scheme == 'https' ? 'wss' : 'ws');
  }
}
