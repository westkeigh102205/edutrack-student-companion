typedef ScheduleItem = Map<String, String>;
typedef RoomItem = Map<String, String>;
typedef TaskItem = Map<String, dynamic>;
typedef TrashItem = Map<String, dynamic>;

class StudentProfile {
  String name;
  String courseSection;
  String department;

  StudentProfile({
    required this.name,
    required this.courseSection,
    required this.department,
  });

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return 'ST';
    if (parts.length == 1) {
      return parts.first
          .substring(0, parts.first.length >= 2 ? 2 : 1)
          .toUpperCase();
    }
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  Map<String, String> toMap() => {
    'name': name,
    'courseSection': courseSection,
    'department': department,
  };

  factory StudentProfile.fromMap(Map<String, dynamic> map) => StudentProfile(
    name: map['name']?.toString() ?? 'Student',
    courseSection: map['courseSection']?.toString() ?? 'BSIT 2C',
    department: map['department']?.toString() ?? 'College of Computer Studies',
  );
}

enum LiveClassStatus { ongoing, upNext, done, scheduled }

class ScheduleTimeHelper {
  static int? _parseTimeToMinutes(String rawPart) {
    final cleaned = rawPart.trim().toUpperCase();
    final match = RegExp(r'^(\d{1,2}):(\d{2})\s*(AM|PM)?$').firstMatch(cleaned);
    if (match == null) return null;
    int hour = int.parse(match.group(1)!);
    final int minute = int.parse(match.group(2)!);
    final String? period = match.group(3);
    if (period == 'PM' && hour != 12) hour += 12;
    if (period == 'AM' && hour == 12) hour = 0;
    return hour * 60 + minute;
  }

  static LiveClassStatus evaluateStatus(String day, String timeRange) {
    const dayMap = {1: 'Mon', 2: 'Tue', 3: 'Wed', 4: 'Thu', 5: 'Fri', 6: 'Sat'};
    final now = DateTime.now();
    if (dayMap[now.weekday] != day) return LiveClassStatus.scheduled;

    final parts = timeRange.split('-');
    if (parts.length != 2) return LiveClassStatus.scheduled;

    final startMin = _parseTimeToMinutes(parts[0]);
    final endMin = _parseTimeToMinutes(parts[1]);
    if (startMin == null || endMin == null) return LiveClassStatus.scheduled;

    final nowMin = now.hour * 60 + now.minute;
    if (nowMin >= startMin && nowMin <= endMin) return LiveClassStatus.ongoing;
    if (nowMin < startMin && (startMin - nowMin) <= 90) {
      return LiveClassStatus.upNext;
    }
    if (nowMin > endMin) return LiveClassStatus.done;
    return LiveClassStatus.scheduled;
  }
}
