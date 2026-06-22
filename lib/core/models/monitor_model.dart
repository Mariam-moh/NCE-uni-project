/// Represents a monitor user.
class MonitorModel {
  final String fullName;
  final String nationalId;
  final String? avatarAssetPath;

  const MonitorModel({
    required this.fullName,
    required this.nationalId,
    this.avatarAssetPath,
  });

  String get firstName => fullName.split(' ').first;

  String get initials {
    final parts = fullName.trim().split(' ');
    if (parts.length >= 2) return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    return parts[0][0].toUpperCase();
  }
}

/// Represents a scheduled exam assigned to a monitor.
class ScheduledExamModel {
  final String subject;
  final String level;
  final DateTime dateTime;
  bool? accepted; // null=pending, true=accepted, false=rejected

  ScheduledExamModel({
    required this.subject,
    required this.level,
    required this.dateTime,
    this.accepted,
  });

  String get formattedDate {
    const months = [
      'January','February','March','April','May','June',
      'July','August','September','October','November','December',
    ];
    return '${months[dateTime.month - 1]} ${dateTime.day}, ${dateTime.year}';
  }

  String get formattedTime {
    final h = dateTime.hour;
    final m = dateTime.minute.toString().padLeft(2, '0');
    final period = h >= 12 ? 'p.m.' : 'a.m.';
    final dh = h > 12 ? h - 12 : (h == 0 ? 12 : h);
    return '$dh:$m $period';
  }
}

/// Mock data for the monitor role.
class MockMonitorData {
  MockMonitorData._();

  static const MonitorModel currentMonitor = MonitorModel(
    fullName: 'Mohammed Hassan',
    nationalId: '19850123700003',
  );

  static List<ScheduledExamModel> scheduledExams = [
    ScheduledExamModel(
      subject: 'Object Oriented Programming',
      level: 'Level 2',
      dateTime: DateTime(2025, 12, 6, 13, 0),
    ),
    ScheduledExamModel(
      subject: 'Data Structures',
      level: 'Level 3',
      dateTime: DateTime(2025, 12, 8, 10, 0),
    ),
    ScheduledExamModel(
      subject: 'Database Systems',
      level: 'Level 4',
      dateTime: DateTime(2025, 12, 10, 14, 30),
    ),
  ];
}
