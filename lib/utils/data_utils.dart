import 'dart:convert';

class DataUtils {
  /// Recursively converts all DateTime objects in a Map to ISO8601 strings
  /// This ensures data can be safely stored in SharedPreferences
  static Map<String, dynamic> convertDateTimeToStrings(
    Map<String, dynamic> data,
  ) {
    final converted = <String, dynamic>{};

    for (final entry in data.entries) {
      final key = entry.key;
      final value = entry.value;

      if (value is DateTime) {
        converted[key] = value.toIso8601String();
      } else if (value is Map<String, dynamic>) {
        converted[key] = convertDateTimeToStrings(value);
      } else if (value is List) {
        converted[key] = value.map((item) {
          if (item is Map<String, dynamic>) {
            return convertDateTimeToStrings(item);
          } else if (item is DateTime) {
            return item.toIso8601String();
          }
          return item;
        }).toList();
      } else {
        converted[key] = value;
      }
    }

    return converted;
  }

  /// Recursively converts ISO8601 strings back to DateTime objects
  /// This is used when reading data from SharedPreferences
  static Map<String, dynamic> convertStringsToDateTime(
    Map<String, dynamic> data,
  ) {
    final converted = <String, dynamic>{};

    for (final entry in data.entries) {
      final key = entry.key;
      final value = entry.value;

      if (value is String && _isIso8601Date(value)) {
        try {
          converted[key] = DateTime.parse(value);
        } catch (e) {
          converted[key] = value; // Keep as string if parsing fails
        }
      } else if (value is Map<String, dynamic>) {
        converted[key] = convertStringsToDateTime(value);
      } else if (value is List) {
        converted[key] = value.map((item) {
          if (item is Map<String, dynamic>) {
            return convertStringsToDateTime(item);
          } else if (item is String && _isIso8601Date(item)) {
            try {
              return DateTime.parse(item);
            } catch (e) {
              return item; // Keep as string if parsing fails
            }
          }
          return item;
        }).toList();
      } else {
        converted[key] = value;
      }
    }

    return converted;
  }

  /// Simple check to see if a string looks like an ISO8601 date
  static bool _isIso8601Date(String value) {
    // Basic pattern matching for ISO8601 dates
    // This is a simple check - in production you might want more robust validation
    return value.contains('T') &&
        value.contains('-') &&
        (value.contains('Z') || value.contains('+') || value.contains('-'));
  }

  /// Safely encode data for SharedPreferences storage
  static String safeEncode(Map<String, dynamic> data) {
    final convertedData = convertDateTimeToStrings(data);
    return jsonEncode(convertedData);
  }

  /// Safely decode data from SharedPreferences storage
  static Map<String, dynamic> safeDecode(String jsonString) {
    final decoded = jsonDecode(jsonString);
    if (decoded is Map<String, dynamic>) {
      return convertStringsToDateTime(decoded);
    }
    return {};
  }
}
