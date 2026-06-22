/// Represents the user roles in the NCE application.
/// API login body accepts: Student | Supervisor | MONITOR | Dean | DEAN
enum UserRole {
  student,
  supervisor,
  monitor,
  dean;

  String get label => switch (this) {
        UserRole.student    => 'Student',
        UserRole.supervisor => 'Supervisor',
        UserRole.monitor    => 'Monitor',
        UserRole.dean       => 'Dean',
      };
}

extension UserRoleX on UserRole {
  /// Value sent in the login request body — matches API contract exactly.
  /// Backend expects title-case: Student | Supervisor | Monitor | Dean
  String get apiValue => switch (this) {
        UserRole.student    => 'Student',
        UserRole.supervisor => 'Supervisor',
        UserRole.monitor    => 'Monitor',
        UserRole.dean       => 'Dean',
      };

  /// Legacy getter used by older code; kept for backward-compatibility.
  String get value => apiValue;

  static UserRole fromString(String v) {
    final upper = v.toUpperCase();
    return switch (upper) {
      'STUDENT'    => UserRole.student,
      'SUPERVISOR' => UserRole.supervisor,
      'MONITOR'    => UserRole.monitor,
      'DEAN'       => UserRole.dean,
      _            => UserRole.student,
    };
  }
}
