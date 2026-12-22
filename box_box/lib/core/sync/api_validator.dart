// =============================================================================
// BOX BOX — API Response Validator
// =============================================================================
// Strict schema & completeness validation executed BEFORE every DB write so
// malformed, partial, corrupted, or unexpectedly empty API responses can
// NEVER overwrite valid cached data.
// =============================================================================

import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';

class ValidationResult<T> {
  final bool isValid;
  final T? data;
  final String? reason;

  const ValidationResult._({
    required this.isValid,
    this.data,
    this.reason,
  });

  factory ValidationResult.ok(T data) => ValidationResult._(isValid: true, data: data);
  factory ValidationResult.fail(String reason) => ValidationResult._(isValid: false, reason: reason);
}

class ApiValidator {
  ApiValidator._();

  /// Deterministic SHA-256 hash of a normalized JSON payload for diff detection.
  static String hashPayload(Object? payload) {
    final encoded = jsonEncode(payload);
    return sha256.convert(utf8.encode(encoded)).toString();
  }

  /// Validates OpenF1 meetings response list.
  static ValidationResult<List<Map<String, dynamic>>> validateMeetings(dynamic raw) {
    if (raw is! List) {
      return ValidationResult.fail('Expected List for meetings, got ${raw.runtimeType}');
    }
    if (raw.isEmpty) {
      return ValidationResult.fail('Meetings response is empty — preserving cached data');
    }

    final valid = <Map<String, dynamic>>[];
    for (final item in raw) {
      if (item is! Map) continue;
      final map = Map<String, dynamic>.from(item);
      final key = _asInt(map['meeting_key']);
      final name = map['meeting_name']?.toString().trim() ?? '';
      final year = _asInt(map['year']);
      if (key == null || key <= 0 || name.isEmpty || year == null || year < 2020) {
        continue;
      }
      // Require parseable start date if provided
      final startRaw = map['date_start']?.toString();
      if (startRaw != null && startRaw.isNotEmpty && DateTime.tryParse(startRaw) == null) {
        continue;
      }
      valid.add(map);
    }

    if (valid.isEmpty) {
      return ValidationResult.fail('No valid meeting records after schema filtering');
    }
    // Reject truncated responses if fewer than half look valid
    if (raw.length >= 4 && valid.length < (raw.length * 0.5).ceil()) {
      return ValidationResult.fail(
        'Too many malformed meeting records (${valid.length}/${raw.length})',
      );
    }
    return ValidationResult.ok(valid);
  }

  /// Validates OpenF1 sessions response list.
  static ValidationResult<List<Map<String, dynamic>>> validateSessions(dynamic raw) {
    if (raw is! List) {
      return ValidationResult.fail('Expected List for sessions, got ${raw.runtimeType}');
    }
    if (raw.isEmpty) {
      return ValidationResult.fail('Sessions response is empty — preserving cached data');
    }

    final valid = <Map<String, dynamic>>[];
    for (final item in raw) {
      if (item is! Map) continue;
      final map = Map<String, dynamic>.from(item);
      final sessionKey = _asInt(map['session_key']);
      final meetingKey = _asInt(map['meeting_key']);
      final name = map['session_name']?.toString().trim() ?? '';
      if (sessionKey == null || sessionKey <= 0 || meetingKey == null || name.isEmpty) {
        continue;
      }
      valid.add(map);
    }

    if (valid.isEmpty) {
      return ValidationResult.fail('No valid session records after schema filtering');
    }
    if (raw.length >= 4 && valid.length < (raw.length * 0.5).ceil()) {
      return ValidationResult.fail(
        'Too many malformed session records (${valid.length}/${raw.length})',
      );
    }
    return ValidationResult.ok(valid);
  }

  /// Validates OpenF1 drivers response list.
  static ValidationResult<List<Map<String, dynamic>>> validateDrivers(dynamic raw) {
    if (raw is! List) {
      return ValidationResult.fail('Expected List for drivers, got ${raw.runtimeType}');
    }
    if (raw.isEmpty) {
      return ValidationResult.fail('Drivers response is empty — preserving cached data');
    }

    final seen = <int>{};
    final valid = <Map<String, dynamic>>[];
    for (final item in raw) {
      if (item is! Map) continue;
      final map = Map<String, dynamic>.from(item);
      final num = _asInt(map['driver_number']);
      final fullName = map['full_name']?.toString().trim() ?? '';
      if (num == null || num < 0 || num > 999 || fullName.isEmpty || seen.contains(num)) {
        continue;
      }
      seen.add(num);
      valid.add(map);
    }

    if (valid.length < 10) {
      // Reject severely incomplete grids when real F1 grids have 20-22 drivers
      debugPrint('⚠️ Incomplete driver list (${valid.length}), rejecting overwrite');
      return ValidationResult.fail('Incomplete driver list (${valid.length} drivers)');
    }
    return ValidationResult.ok(valid);
  }

  /// Validates news articles payload (`{ "articles": [...] }`).
  static ValidationResult<List<Map<String, dynamic>>> validateNewsArticles(dynamic raw) {
    final List<dynamic>? list;
    if (raw is Map && raw['articles'] is List) {
      list = raw['articles'] as List<dynamic>;
    } else if (raw is List) {
      list = raw;
    } else {
      return ValidationResult.fail('Unexpected news payload format: ${raw.runtimeType}');
    }

    if (list.isEmpty) {
      return ValidationResult.fail('News articles response is empty — preserving cache');
    }

    final valid = <Map<String, dynamic>>[];
    for (final item in list) {
      if (item is! Map) continue;
      final map = Map<String, dynamic>.from(item);
      final id = (map['_id'] ?? map['id'])?.toString().trim() ?? '';
      final title = map['title']?.toString().trim() ?? '';
      if (id.isEmpty || title.isEmpty) continue;
      valid.add(map);
    }

    if (valid.isEmpty) {
      return ValidationResult.fail('No valid news articles found after validation');
    }
    return ValidationResult.ok(valid);
  }

  /// Validates live timing / telemetry list payload (positions, stints, pits, weather, etc.).
  static ValidationResult<List<Map<String, dynamic>>> validateTelemetryList(
    dynamic raw, {
    required String label,
    bool allowEmpty = false,
  }) {
    if (raw is! List) {
      return ValidationResult.fail('Expected List for $label, got ${raw.runtimeType}');
    }
    if (raw.isEmpty && !allowEmpty) {
      return ValidationResult.fail('$label response is empty — preserving cached snapshot');
    }
    final valid = <Map<String, dynamic>>[];
    for (final item in raw) {
      if (item is Map) {
        valid.add(Map<String, dynamic>.from(item));
      }
    }
    if (raw.isNotEmpty && valid.isEmpty) {
      return ValidationResult.fail('All $label entries were malformed');
    }
    return ValidationResult.ok(valid);
  }

  static int? _asInt(dynamic v) {
    if (v is int) return v;
    if (v is num) return v.toInt();
    return int.tryParse(v?.toString() ?? '');
  }
}
