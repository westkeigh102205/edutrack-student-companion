import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/student_models.dart';

class StorageService {
  static const _kProfile = 'edutrack_profile';
  static const _kSchedules = 'edutrack_schedules';
  static const _kRooms = 'edutrack_rooms';
  static const _kTasks = 'edutrack_tasks';
  static const _kNotes = 'edutrack_notes';
  static const _kTrash = 'edutrack_trash';

  static Future<StudentProfile?> loadProfile() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_kProfile);
    if (raw == null) return null;
    return StudentProfile.fromMap(jsonDecode(raw) as Map<String, dynamic>);
  }

  static Future<void> saveProfile(StudentProfile profile) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kProfile, jsonEncode(profile.toMap()));
  }

  static Future<void> clearProfile() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kProfile);
  }

  static Future<List<ScheduleItem>> loadSchedules() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_kSchedules);
    if (raw != null) {
      final list = jsonDecode(raw) as List<dynamic>;
      return list.map((e) => Map<String, String>.from(e as Map)).toList();
    }
    return [
      {
        'id': '101',
        'day': 'Mon',
        'code': 'IT 204',
        'title': 'Mobile App Development',
        'time': '8:00 AM - 10:00 AM',
        'room': 'CCS Lab 2',
        'prof': 'Prof. Santos',
        'color': 'indigo',
        'alarm': '07:45',
        'absences': '0',
      },
      {
        'id': '102',
        'day': 'Mon',
        'code': 'IT 205',
        'title': 'Information Management',
        'time': '10:30 AM - 12:00 PM',
        'room': 'Room 304',
        'prof': 'Prof. Reyes',
        'color': 'teal',
        'alarm': '',
        'absences': '1',
      },
      {
        'id': '103',
        'day': 'Tue',
        'code': 'GE 108',
        'title': 'Ethics',
        'time': '1:00 PM - 2:30 PM',
        'room': 'Main Bldg 201',
        'prof': 'Prof. Cruz',
        'color': 'amber',
        'alarm': '',
        'absences': '0',
      },
      {
        'id': '104',
        'day': 'Wed',
        'code': 'IT 204',
        'title': 'Mobile App Development (Lab)',
        'time': '8:00 AM - 11:00 AM',
        'room': 'CCS Lab 2',
        'prof': 'Prof. Santos',
        'color': 'rose',
        'alarm': '07:45',
        'absences': '0',
      },
      {
        'id': '105',
        'day': 'Thu',
        'code': 'IT 206',
        'title': 'Networking 1',
        'time': '9:00 AM - 12:00 PM',
        'room': 'Cisco Lab 1',
        'prof': 'Prof. Mendoza',
        'color': 'purple',
        'alarm': '',
        'absences': '0',
      },
    ];
  }

  static Future<void> saveSchedules(List<ScheduleItem> items) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kSchedules, jsonEncode(items));
  }

  static Future<List<RoomItem>> loadRooms() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_kRooms);
    if (raw != null) {
      final list = jsonDecode(raw) as List<dynamic>;
      return list.map((e) => Map<String, String>.from(e as Map)).toList();
    }
    return [
      {
        'room': 'CCS Lab 2',
        'type': 'Computer Lab',
        'building': 'College of Computer Studies Bldg',
        'floor': '2nd Floor, Left Wing',
        'notes': 'Bring jacket (cold AC). PCs 1-15 have Android Studio & Flutter SDK installed.',
      },
      {
        'room': 'Cisco Lab 1',
        'type': 'Networking Lab',
        'building': 'College of Computer Studies Bldg',
        'floor': '3rd Floor, Room 301',
        'notes':
            'Router & switch racks at the back. No food or drinks allowed.',
      },
      {
        'room': 'Room 304',
        'type': 'Lecture Room',
        'building': 'Academic Building B',
        'floor': '3rd Floor, near East Stairs',
        'notes': 'Whiteboards only; bring own marker if reporting.',
      },
      {
        'room': 'Main Bldg 201',
        'type': 'Lecture Room',
        'building': 'Main Administration Building',
        'floor': '2nd Floor, Right Hallway',
        'notes': 'Beside the Registrar extension office.',
      },
    ];
  }

  static Future<void> saveRooms(List<RoomItem> items) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kRooms, jsonEncode(items));
  }

  static Future<List<TaskItem>> loadTasks() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_kTasks);
    if (raw != null) {
      final list = jsonDecode(raw) as List<dynamic>;
      return list.map((e) => Map<String, dynamic>.from(e as Map)).toList();
    }
    return [
      {
        'id': 201,
        'category': 'Project',
        'title': 'EduTrack Mobile App Prototype Defense',
        'subject': 'IT 204',
        'due': 'Nov 28',
        'alarmLabel': '',
        'done': false,
      },
      {
        'id': 202,
        'category': 'Quiz',
        'title': 'SQL Joins & Normalization Long Quiz',
        'subject': 'IT 205',
        'due': 'Nov 27',
        'alarmLabel': '',
        'done': false,
      },
      {
        'id': 203,
        'category': 'Assignment',
        'title': 'Subnetting Worksheet #3',
        'subject': 'IT 206',
        'due': 'Nov 30',
        'alarmLabel': '',
        'done': false,
      },
    ];
  }

  static Future<void> saveTasks(List<TaskItem> items) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kTasks, jsonEncode(items));
  }

  static Future<String> loadNotes() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_kNotes) ??
        '| SIAS Portal ID: 2024-00142\n| Bring USB flash drive every Wednesday lab\n| Midterm defense next week';
  }

  static Future<void> saveNotes(String notes) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kNotes, notes);
  }

  static Future<List<TrashItem>> loadTrash() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_kTrash);
    if (raw == null) return [];
    final list = jsonDecode(raw) as List<dynamic>;
    return list.map((e) => Map<String, dynamic>.from(e as Map)).toList();
  }

  static Future<void> saveTrash(List<TrashItem> items) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kTrash, jsonEncode(items));
  }
}
