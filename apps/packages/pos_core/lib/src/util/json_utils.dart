/// Helpers for working with decoded JSON maps/lists returned by the API.
Map<String, dynamic> jsonMap(dynamic value) {
  if (value is Map) return Map<String, dynamic>.from(value);
  return <String, dynamic>{};
}

List<Map<String, dynamic>> jsonMapList(dynamic value) {
  if (value is! List) return <Map<String, dynamic>>[];
  return value.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList();
}

List<String> jsonStringList(dynamic value) {
  if (value is! List) return <String>[];
  return value.map((e) => e?.toString() ?? '').where((e) => e.isNotEmpty).toList();
}

String jsonString(Map<String, dynamic> map, String key, [String fallback = '']) {
  final value = map[key];
  if (value == null) return fallback;
  return value.toString();
}

int jsonInt(Map<String, dynamic> map, String key, [int fallback = 0]) {
  final value = map[key];
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value) ?? fallback;
  return fallback;
}

bool jsonBool(Map<String, dynamic> map, String key, [bool fallback = false]) {
  final value = map[key];
  if (value is bool) return value;
  if (value is String) return value.toLowerCase() == 'true' || value == '1';
  if (value is num) return value != 0;
  return fallback;
}

/// Formats integer cents as a euro amount, e.g. `€12.50`.
String formatCents(num cents) {
  final value = cents.round();
  final negative = value < 0;
  final abs = value.abs();
  final whole = abs ~/ 100;
  final frac = (abs % 100).toString().padLeft(2, '0');
  return '${negative ? '-' : ''}€$whole.$frac';
}

String formatCentsPlain(num cents) {
  final value = cents.round();
  final negative = value < 0;
  final abs = value.abs();
  final whole = abs ~/ 100;
  final frac = (abs % 100).toString().padLeft(2, '0');
  return '${negative ? '-' : ''}$whole.$frac';
}

int? parseCents(String input) {
  final normalized = input.trim().replaceAll(',', '.').replaceAll('€', '');
  if (normalized.isEmpty) return null;
  final value = double.tryParse(normalized);
  if (value == null) return null;
  return (value * 100).round();
}

String shortId(String id) => id.length > 8 ? id.substring(0, 8) : id;
