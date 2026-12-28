import 'package:flutter_test/flutter_test.dart';
import 'package:pos_core/pos_core.dart';

void main() {
  group('JSON helpers', () {
    test('jsonMap returns a mutable copy of maps only', () {
      expect(jsonMap({'a': 1}), {'a': 1});
      expect(jsonMap([1, 2]), isEmpty);
      expect(jsonMap('x'), isEmpty);
      expect(jsonMap(null), isEmpty);
    });

    test('jsonMapList keeps only map entries', () {
      final result = jsonMapList([
        {'id': 'a'},
        'skip',
        3,
        {'id': 'b'},
      ]);
      expect(result, [
        {'id': 'a'},
        {'id': 'b'},
      ]);
      expect(jsonMapList({'id': 'a'}), isEmpty);
    });

    test('jsonStringList converts entries and drops empty strings', () {
      expect(jsonStringList([1, 'a', null, '']), ['1', 'a']);
      expect(jsonStringList('a'), isEmpty);
    });

    test('jsonString and jsonInt conversions', () {
      expect(jsonString({'a': 'x'}, 'a'), 'x');
      expect(jsonString({'a': 12}, 'a'), '12');
      expect(jsonString({}, 'a', 'fallback'), 'fallback');

      expect(jsonInt({'a': 7}, 'a'), 7);
      expect(jsonInt({'a': 7.9}, 'a'), 7);
      expect(jsonInt({'a': '42'}, 'a'), 42);
      expect(jsonInt({'a': 'bad'}, 'a', 5), 5);
      expect(jsonInt({}, 'a', 5), 5);
    });

    test('jsonBool numeric, string and fallback forms', () {
      expect(jsonBool({'a': true}, 'a'), isTrue);
      expect(jsonBool({'a': 'true'}, 'a'), isTrue);
      expect(jsonBool({'a': 'TRUE'}, 'a'), isTrue);
      expect(jsonBool({'a': '1'}, 'a'), isTrue);
      expect(jsonBool({'a': 'false'}, 'a'), isFalse);
      expect(jsonBool({'a': 0}, 'a'), isFalse);
      expect(jsonBool({'a': 2}, 'a'), isTrue);
      expect(jsonBool({}, 'a', true), isTrue);
    });
  });

  group('Money helpers', () {
    test('formatCents and formatCentsPlain', () {
      expect(formatCents(1250), '€12.50');
      expect(formatCents(5), '€0.05');
      expect(formatCents(-1250), '-€12.50');
      expect(formatCents(12.6), '€0.13');
      expect(formatCentsPlain(5150), '51.50');
      expect(formatCentsPlain(-1), '-0.01');
    });

    test('parseCents accepts comma and euro symbol', () {
      expect(parseCents('12.50'), 1250);
      expect(parseCents('12,50'), 1250);
      expect(parseCents('€12,50'), 1250);
      expect(parseCents(' 0.05 '), 5);
      expect(parseCents('-3,10'), -310);
      expect(parseCents(''), isNull);
      expect(parseCents('abc'), isNull);
    });

    test('shortId truncates to eight characters', () {
      expect(shortId('12345678'), '12345678');
      expect(shortId('1234567890'), '12345678');
      expect(shortId('abc'), 'abc');
    });
  });
}
