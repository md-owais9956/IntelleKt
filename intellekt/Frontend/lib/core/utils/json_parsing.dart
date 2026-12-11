import '../errors/app_exception.dart';

/// Defensive JSON helpers. Backend values are read tolerantly (e.g. an int
/// that arrives as a double, or a null description) so a small backend change
/// doesn't crash the app, while a structurally wrong body raises
/// [InvalidResponseException].
abstract final class Json {
  static Map<String, dynamic> asMap(dynamic value) {
    if (value is Map<String, dynamic>) return value;
    if (value is Map) return value.map((k, v) => MapEntry(k.toString(), v));
    throw const InvalidResponseException();
  }

  static List<dynamic> asList(dynamic value) {
    if (value is List) return value;
    throw const InvalidResponseException();
  }

  static List<T> mapList<T>(dynamic value, T Function(Map<String, dynamic>) fromJson) {
    return asList(value).map((item) => fromJson(asMap(item))).toList();
  }

  static int requireInt(Map<String, dynamic> json, String key) {
    final value = json[key];
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) {
      final parsed = int.tryParse(value);
      if (parsed != null) return parsed;
    }
    throw const InvalidResponseException();
  }

  static int intOr(Map<String, dynamic> json, String key, [int fallback = 0]) {
    final value = json[key];
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value) ?? fallback;
    return fallback;
  }

  static double doubleOr(Map<String, dynamic> json, String key,
      [double fallback = 0]) {
    final value = json[key];
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? fallback;
    return fallback;
  }

  static String requireString(Map<String, dynamic> json, String key) {
    final value = json[key];
    if (value is String) return value;
    if (value != null) return value.toString();
    throw const InvalidResponseException();
  }

  static String? stringOrNull(Map<String, dynamic> json, String key) {
    final value = json[key];
    if (value == null) return null;
    final text = value.toString();
    return text.isEmpty ? null : text;
  }
}
