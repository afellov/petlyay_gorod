/// Shared base class for PocketBase records.
abstract class PbModel {
  final String id;
  final DateTime? created;
  final DateTime? updated;

  const PbModel({required this.id, this.created, this.updated});

  static String stringValue(Map<String, dynamic> json, String key, {String fallback = ''}) {
    final value = json[key];
    return value == null ? fallback : value.toString();
  }

  static String? nullableString(Map<String, dynamic> json, String key) {
    final value = json[key];
    if (value == null || value.toString().isEmpty) return null;
    return value.toString();
  }

  static int? nullableInt(Map<String, dynamic> json, String key) {
    final value = json[key];
    if (value == null) return null;
    if (value is num) return value.toInt();
    return int.tryParse(value.toString());
  }

  static double? nullableDouble(Map<String, dynamic> json, String key) {
    final value = json[key];
    if (value == null) return null;
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString());
  }

  static bool? nullableBool(Map<String, dynamic> json, String key) {
    final value = json[key];
    if (value == null) return null;
    if (value is bool) return value;
    return value.toString() == 'true';
  }

  static DateTime? dateValue(Map<String, dynamic> json, String key) {
    final value = json[key];
    if (value == null || value.toString().isEmpty) return null;
    return DateTime.tryParse(value.toString());
  }

  static Map<String, dynamic>? mapValue(Map<String, dynamic> json, String key) {
    final value = json[key];
    if (value is Map) return Map<String, dynamic>.from(value);
    return null;
  }

  static List<dynamic>? listValue(Map<String, dynamic> json, String key) {
    final value = json[key];
    return value is List ? List<dynamic>.from(value) : null;
  }
}
