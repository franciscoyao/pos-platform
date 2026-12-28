import 'package:flutter_test/flutter_test.dart';
import 'package:pos_core/pos_core.dart';

void main() {
  group('PosApiConfig.normalizeBaseUrl', () {
    test('trims whitespace and strips trailing slashes', () {
      expect(
        PosApiConfig.normalizeBaseUrl('  https://pos.example.test/// '),
        'https://pos.example.test',
      );
      expect(
        PosApiConfig.normalizeBaseUrl('http://localhost:8080/'),
        'http://localhost:8080',
      );
    });

    test('rejects non-http(s), relative and hostless URLs', () {
      for (final raw in [
        '',
        'localhost:8080',
        'ftp://example.test',
        'https://',
        'not a url',
      ]) {
        expect(
          () => PosApiConfig.normalizeBaseUrl(raw),
          throwsArgumentError,
          reason: raw,
        );
      }
    });

    test('defaults and environment factory', () {
      final config = PosApiConfig.fromEnvironment();
      expect(config.baseUrl, PosApiConfig.defaultBaseUrl);
      expect(config.requestTimeout, const Duration(seconds: 8));
      expect(config.healthPollInterval, const Duration(seconds: 10));

      final override = PosApiConfig.fromEnvironment(
        baseUrl: 'http://10.0.2.2:8080/',
      );
      expect(override.baseUrl, 'http://10.0.2.2:8080');
    });
  });

  group('PosApiConfig URI helpers', () {
    final config = PosApiConfig(baseUrl: 'https://pos.example.test/');

    test('resolve adds a leading slash when missing', () {
      expect(
        config.resolve('/api/v1/health').toString(),
        'https://pos.example.test/api/v1/health',
      );
      expect(
        config.resolve('api/v1/menu').toString(),
        'https://pos.example.test/api/v1/menu',
      );
    });

    test('healthUri points at the health endpoint', () {
      expect(
        config.healthUri.toString(),
        'https://pos.example.test/api/v1/health',
      );
    });

    test('webSocketUri maps http to ws and https to wss', () {
      expect(
        config.webSocketUri('/api/v1/ws').toString(),
        'wss://pos.example.test/api/v1/ws',
      );
      final plain = PosApiConfig(baseUrl: 'http://localhost:8080');
      expect(
        plain.webSocketUri('api/v1/ws').toString(),
        'ws://localhost:8080/api/v1/ws',
      );
    });
  });
}
