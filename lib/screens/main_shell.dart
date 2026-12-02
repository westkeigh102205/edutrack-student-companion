import 'package:flutter/material.dart';

import '../models/student_models.dart';
import '../services/alarm_service.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import 'home_screen.dart';
import 'profile_screen.dart';
import 'rooms_screen.dart';
import 'schedule_screen.dart';
import 'tasks_screen.dart';

class MainShell extends StatefulWidget {
  final StudentProfile student;

  const MainShell({super.key, required this.student});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;
  List<ScheduleItem> _schedules = [];
  List<RoomItem> _rooms = [];
  List<TaskItem> _tasks = [];
  List<TrashItem> _trash = [];
  String _notes = '';
  bool _isLoaded = false;

  @override
  void initState() {
    super.initState();
    _initData();
  }

  Future<void> _initData() async {
    _schedules = await StorageService.loadSchedules();
    _rooms = await StorageService.loadRooms();
    _tasks = await StorageService.loadTasks();
    _trash = await StorageService.loadTrash();
    _notes = await StorageService.loadNotes();
    if (mounted) setState(() => _isLoaded = true);
  }

  void _addToTrash(String type, Map<String, dynamic> data) {
    _trash.insert(0, {
      'type': type,
      'deletedAt': DateTime.now().toIso8601String(),
      'data': data,
    });
    StorageService.saveTrash(_trash);
  }

  void _restoreFromTrash(Map<String, dynamic> entry) {
    final type = (entry['type'] ?? '').toString();
    final data = Map<String, dynamic>.from(entry['data'] as Map);

    if (type == 'schedule') {
      _schedules.add(Map<String, String>.from(data));
      StorageService.saveSchedules(_schedules);
    } else if (type == 'room') {
      _rooms.insert(0, Map<String, String>.from(data));
      StorageService.saveRooms(_rooms);
    } else if (type == 'task') {
      _tasks.insert(0, data);
      StorageService.saveTasks(_tasks);
    }

    _trash.remove(entry);
    StorageService.saveTrash(_trash);
    setState(() {});
  }

  void _showRoomQuickInfo(String roomName) {
    final match = _rooms.firstWhere(
      (r) => r['room']!.toLowerCase() == roomName.toLowerCase(),
      orElse: () => {},
    );

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFCCFBF1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.location_on_rounded,
                    color: AppTheme.secondary,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        roomName,
                        style: const TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        match.isNotEmpty
                            ? match['building']!
                            : 'Room details not yet added',
                        style: const TextStyle(
                          fontSize: 13.5,
                          color: Color(0xFF475569),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (match.isNotEmpty) ...[
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFEEF2FF),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  'Location: ${match['floor']}',
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                    color: AppTheme.primary,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                match['notes']!,
                style: const TextStyle(
                  fontSize: 14,
                  color: Color(0xFF334155),
                  height: 1.4,
                ),
              ),
            ] else
              const Text(
                'Go to the Rooms tab to save the exact building and floor directions for this classroom.',
                style: TextStyle(fontSize: 13.5, color: AppTheme.textMuted),
              ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: AppTheme.secondary,
                ),
                onPressed: () {
                  Navigator.pop(ctx);
                  if (match.isEmpty) setState(() => _currentIndex = 2);
                },
                child: Text(match.isNotEmpty ? 'Got it' : 'Open Room Finder'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!_isLoaded) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final pendingTasks = _tasks.where((t) => t['done'] != true).length;

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: [
          HomeScreen(
            student: widget.student,
            schedules: _schedules,
            tasks: _tasks,
            onSwitchTab: (idx) => setState(() => _currentIndex = idx),
            onLocateRoom: _showRoomQuickInfo,
            onToggleTask: (task, val) async {
              task['done'] = val;
              if (val && task['id'] is int) {
                await AlarmService.cancelAlarm(task['id'] as int);
              }
              setState(() {});
              StorageService.saveTasks(_tasks);
            },
          ),
          ScheduleScreen(
            schedules: _schedules,
            onLocateRoom: _showRoomQuickInfo,
            onMoveToTrash: (item) => _addToTrash('schedule', item),
            onChanged: () {
              setState(() {});
              StorageService.saveSchedules(_schedules);
            },
          ),
          RoomsScreen(
            rooms: _rooms,
            onMoveToTrash: (item) => _addToTrash('room', item),
            onChanged: () {
              setState(() {});
              StorageService.saveRooms(_rooms);
            },
          ),
          TasksScreen(
            tasks: _tasks,
            onMoveToTrash: (item) => _addToTrash('task', item),
            onChanged: () {
              setState(() {});
              StorageService.saveTasks(_tasks);
            },
          ),
          ProfileScreen(
            student: widget.student,
            notes: _notes,
            totalClasses: _schedules.length,
            totalRooms: _rooms.length,
            trashItems: _trash,
            onRestoreTrashItem: _restoreFromTrash,
            onPermanentDeleteTrashItem: (entry) {
              _trash.remove(entry);
              StorageService.saveTrash(_trash);
              setState(() {});
            },
            onEmptyTrash: () {
              _trash.clear();
              StorageService.saveTrash(_trash);
              setState(() {});
            },
            onProfileUpdated: () {
              setState(() {});
              StorageService.saveProfile(widget.student);
            },
            onNotesChanged: (val) {
              _notes = val;
              StorageService.saveNotes(val);
            },
          ),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 12,
              offset: const Offset(0, -3),
            ),
          ],
        ),
        child: NavigationBar(
          height: 68,
          backgroundColor: Colors.white,
          indicatorColor: const Color(0xFFE0E7FF),
          selectedIndex: _currentIndex,
          onDestinationSelected: (idx) => setState(() => _currentIndex = idx),
          destinations: [
            const NavigationDestination(
              icon: Icon(Icons.dashboard_outlined, size: 22),
              selectedIcon: Icon(
                Icons.dashboard_rounded,
                size: 22,
                color: AppTheme.primary,
              ),
              label: 'Home',
            ),
            const NavigationDestination(
              icon: Icon(Icons.calendar_month_outlined, size: 22),
              selectedIcon: Icon(
                Icons.calendar_month_rounded,
                size: 22,
                color: AppTheme.primary,
              ),
              label: 'Schedule',
            ),
            const NavigationDestination(
              icon: Icon(Icons.explore_outlined, size: 22),
              selectedIcon: Icon(
                Icons.explore_rounded,
                size: 22,
                color: AppTheme.primary,
              ),
              label: 'Rooms',
            ),
            NavigationDestination(
              icon: Badge(
                isLabelVisible: pendingTasks > 0,
                label: Text('$pendingTasks'),
                child: const Icon(Icons.task_alt_outlined, size: 22),
              ),
              selectedIcon: Badge(
                isLabelVisible: pendingTasks > 0,
                label: Text('$pendingTasks'),
                child: const Icon(
                  Icons.task_alt_rounded,
                  size: 22,
                  color: AppTheme.primary,
                ),
              ),
              label: 'Tasks',
            ),
            NavigationDestination(
              icon: Badge(
                isLabelVisible: _trash.isNotEmpty,
                label: Text('${_trash.length}'),
                child: const Icon(Icons.person_outline_rounded, size: 22),
              ),
              selectedIcon: Badge(
                isLabelVisible: _trash.isNotEmpty,
                label: Text('${_trash.length}'),
                child: const Icon(
                  Icons.person_rounded,
                  size: 22,
                  color: AppTheme.primary,
                ),
              ),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }
}
