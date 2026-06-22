/// Represents a single student violation event.
/// Parsed from WebSocket messages OR REST API responses.
///
/// The backend may send either camelCase (REST/WS JSON) or snake_case
/// depending on the endpoint. fromJson handles both.
class ViolationEntry {
  final String studentId;
  final String studentName;
  final int warningCount;
  final DateTime detectedAt;
  final String? violationType;

  const ViolationEntry({
    required this.studentId,
    required this.studentName,
    required this.warningCount,
    required this.detectedAt,
    this.violationType,
  });

  /// Parses a JSON map from either the WebSocket or the REST violations feed.
  ///
  /// Handles both naming conventions the backend uses:
  ///   camelCase: { studentId, studentName, warningCount, createdAt }
  ///   snake_case: { student_id, student_name, warning_count, detected_at }
  factory ViolationEntry.fromJson(Map<String, dynamic> json) {
    // Timestamp — try every field name the backend has ever used
    DateTime ts = DateTime.now();
    final rawTs = json['detected_at'] ??
        json['detectedAt'] ??
        json['createdAt'] ??
        json['created_at'];
    if (rawTs is int) {
      ts = DateTime.fromMillisecondsSinceEpoch(rawTs, isUtc: true).toLocal();
    } else if (rawTs != null) {
      ts = DateTime.tryParse(rawTs.toString()) ?? DateTime.now();
    }

    // Student ID — camelCase or snake_case
    final rawId =
        json['studentId'] ?? json['student_id'] ?? json['sessionId'];

    // Student name — camelCase or snake_case; fall back to nationalId
    final rawName = json['studentName'] ??
        json['student_name'] ??
        json['student']?['name'] ??
        json['student']?['nationalId'];

    // Warning count — camelCase or snake_case
    final rawCount =
        json['warningCount'] ?? json['warning_count'] ?? json['count'];

    // Violation type
    final rawType = json['violationType'] ??
        json['violation_type'] ??
        json['type'];

    return ViolationEntry(
      studentId: rawId?.toString() ?? '',
      studentName: rawName?.toString() ?? 'Unknown Student',
      warningCount: (rawCount as num?)?.toInt() ?? 1,
      detectedAt: ts,
      violationType: rawType?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        'studentId': studentId,
        'studentName': studentName,
        'warningCount': warningCount,
        'detectedAt': detectedAt.toIso8601String(),
        if (violationType != null) 'violationType': violationType,
      };

  ViolationEntry copyWith({int? warningCount, DateTime? detectedAt, String? violationType}) {
    return ViolationEntry(
      studentId: studentId,
      studentName: studentName,
      warningCount: warningCount ?? this.warningCount,
      detectedAt: detectedAt ?? this.detectedAt,
      violationType: violationType ?? this.violationType,
    );
  }

  /// Human-readable label for the violation type, or null if unknown.
  String? get violationTypeLabel {
    if (violationType == null) return null;
    return switch (violationType!.toUpperCase()) {
      'NO_FACE'        => 'No face detected',
      'MULTIPLE_FACES' => 'Multiple faces',
      'TAB_SWITCH'     => 'Tab switched',
      'HEAD_MOVEMENT'  => 'Head movement',
      'LOOKING_LEFT'   => 'Looking left',
      'LOOKING_RIGHT'  => 'Looking right',
      'LOOKING_DOWN'   => 'Looking down',
      'CAMERA_OFF'     => 'Camera off',
      _                => violationType,
    };
  }

  String get relativeTime {
    final diff = DateTime.now().difference(detectedAt);
    if (diff.inSeconds < 60) return 'Just Now';
    if (diff.inMinutes < 60) return '${diff.inMinutes} Minutes Ago';
    if (diff.inHours < 24) return '${diff.inHours} Hours Ago';
    return '${diff.inDays} Days Ago';
  }

  @override
  String toString() =>
      'ViolationEntry($studentName, warnings=$warningCount, at=$detectedAt)';
}
