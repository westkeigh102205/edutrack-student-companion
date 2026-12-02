import 'package:flutter/material.dart';
import '../models/student_models.dart';
import '../services/alarm_service.dart';
import '../theme/app_theme.dart';

class ScheduleScreen extends StatefulWidget {
  final List<ScheduleItem> schedules;
  final ValueChanged<String> onLocateRoom;
  final ValueChanged<ScheduleItem> onMoveToTrash;
  final VoidCallback onChanged;

  const ScheduleScreen({
    super.key,
    required this.schedules,
    required this.onLocateRoom,
    required this.onMoveToTrash,
    required this.onChanged,
  });

  @override
  State<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends State<ScheduleScreen> {
  String _selectedDay = 'Mon';
  final List<String> _days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];
  final List<String> _colorKeys = ['indigo', 'teal', 'amber', 'rose', 'purple'];

  @override
  void initState() {
    super.initState();
    const map = {1: 'Mon', 2: 'Tue', 3: 'Wed', 4: 'Thu', 5: 'Fri', 6: 'Sat'};
    final today = map[DateTime.now().weekday];
    if (today != null) _selectedDay = today;
  }

  TimeOfDay? _parseTime(String? raw) {
    if (raw == null || !raw.contains(':')) return null;
    final parts = raw.split(':');
    final h = int.tryParse(parts[0]);
    final m = int.tryParse(parts[1]);
    if (h == null || m == null) return null;
    return TimeOfDay(hour: h, minute: m);
  }

  String _format24(TimeOfDay t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

  Future<bool> _askDeleteConfirmation(ScheduleItem item) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text('Move Class to Trash?', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
        content: Text('Do you want to delete ${item['code']} (${item['title']})? You can restore it anytime from Trash Bin.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('No', style: TextStyle(fontWeight: FontWeight.w700)),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppTheme.danger),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Yes, Delete', style: TextStyle(fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  Future<void> _executeMoveToTrash(ScheduleItem item) async {
    final alarmId = int.tryParse(item['id'] ?? '');
    if (alarmId != null) await AlarmService.cancelAlarm(alarmId);
    widget.schedules.remove(item);
    widget.onMoveToTrash(Map<String, String>.from(item));
    widget.onChanged();
    if (!mounted) return;
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${item['code']} moved to Trash Bin'),
        backgroundColor: AppTheme.textDark,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _openScheduleDialog({ScheduleItem? existingItem}) {
    final isEditing = existingItem != null;
    String dialogDay = existingItem?['day'] ?? _selectedDay;
    String dialogColor = existingItem?['color'] ?? 'indigo';
    TimeOfDay? selectedAlarm = _parseTime(existingItem?['alarm']);
    bool alarmEnabled = selectedAlarm != null;

    final codeCtrl = TextEditingController(text: existingItem?['code'] ?? '');
    final titleCtrl = TextEditingController(text: existingItem?['title'] ?? '');
    final timeCtrl = TextEditingController(text: existingItem?['time'] ?? '');
    final roomCtrl = TextEditingController(text: existingItem?['room'] ?? '');
    final profCtrl = TextEditingController(text: existingItem?['prof'] ?? '');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => Padding(
          padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(ctx).viewInsets.bottom + 20),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isEditing ? 'Edit Class Schedule' : 'Add New Class',
                  style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 14),
                DropdownButtonFormField<String>(
                  initialValue: dialogDay,
                  decoration: InputDecoration(
                    labelText: 'Day of Week',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  items: _days.map((d) => DropdownMenuItem(value: d, child: Text(d))).toList(),
                  onChanged: (val) {
                    if (val != null) setSheetState(() => dialogDay = val);
                  },
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: codeCtrl,
                  textCapitalization: TextCapitalization.characters,
                  decoration: InputDecoration(
                    labelText: 'Subject Code (e.g. IT 204)',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: titleCtrl,
                  textCapitalization: TextCapitalization.words,
                  decoration: InputDecoration(
                    labelText: 'Subject Name',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: timeCtrl,
                  decoration: InputDecoration(
                    labelText: 'Class Time (e.g. 8:00 AM - 10:00 AM)',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: roomCtrl,
                        decoration: InputDecoration(
                          labelText: 'Assigned Room',
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: profCtrl,
                        decoration: InputDecoration(
                          labelText: 'Instructor',
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEEF2FF),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFFC7D2FE)),
                  ),
                  child: Column(
                    children: [
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        activeThumbColor: AppTheme.primary,
                        secondary: const Icon(Icons.alarm_rounded, color: AppTheme.primary),
                        title: const Text('Class Alarm Reminder', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                        subtitle: Text(
                          alarmEnabled && selectedAlarm != null
                              ? 'Alarms every $dialogDay at ${selectedAlarm!.format(ctx)}'
                              : 'Notify before class starts',
                          style: const TextStyle(fontSize: 12, color: Color(0xFF475569)),
                        ),
                        value: alarmEnabled,
                        onChanged: (val) async {
                          if (val) {
                            final picked = await showTimePicker(
                              context: ctx,
                              initialTime: selectedAlarm ?? const TimeOfDay(hour: 7, minute: 45),
                            );
                            if (picked != null) {
                              setSheetState(() {
                                alarmEnabled = true;
                                selectedAlarm = picked;
                              });
                            }
                          } else {
                            setSheetState(() {
                              alarmEnabled = false;
                              selectedAlarm = null;
                            });
                          }
                        },
                      ),
                      if (alarmEnabled)
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton.icon(
                            onPressed: () async {
                              final picked = await showTimePicker(
                                context: ctx,
                                initialTime: selectedAlarm ?? const TimeOfDay(hour: 7, minute: 45),
                              );
                              if (picked != null) setSheetState(() => selectedAlarm = picked);
                            },
                            icon: const Icon(Icons.access_time_rounded, size: 16),
                            label: Text(
                              selectedAlarm != null
                                  ? 'Change Time (${selectedAlarm!.format(ctx)})'
                                  : 'Pick Alarm Time',
                              style: const TextStyle(fontWeight: FontWeight.w700),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                const Text('Card Accent Color', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: Color(0xFF475569))),
                const SizedBox(height: 8),
                Row(
                  children: _colorKeys.map((cKey) {
                    final color = AppTheme.accentFromKey(cKey);
                    final selected = dialogColor == cKey;
                    return GestureDetector(
                      onTap: () => setSheetState(() => dialogColor = cKey),
                      child: Container(
                        margin: const EdgeInsets.only(right: 10),
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: color,
                          shape: BoxShape.circle,
                          border: selected ? Border.all(color: AppTheme.textDark, width: 3) : null,
                        ),
                        child: selected ? const Icon(Icons.check, color: Colors.white, size: 16) : null,
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: AppTheme.primary,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: () async {
                      if (codeCtrl.text.trim().isNotEmpty && titleCtrl.text.trim().isNotEmpty) {
                        final idStr = existingItem?['id'] ??
                            (DateTime.now().millisecondsSinceEpoch % 100000).toString();
                        final alarmId = int.tryParse(idStr) ?? 100;
                        final code = codeCtrl.text.trim();
                        final title = titleCtrl.text.trim();
                        final room = roomCtrl.text.trim().isEmpty ? 'TBA' : roomCtrl.text.trim();

                        final ScheduleItem updatedData = {
                          'id': idStr,
                          'day': dialogDay,
                          'code': code,
                          'title': title,
                          'time': timeCtrl.text.trim().isEmpty ? 'TBA' : timeCtrl.text.trim(),
                          'room': room,
                          'prof': profCtrl.text.trim().isEmpty ? 'TBA' : profCtrl.text.trim(),
                          'color': dialogColor,
                          'alarm': (alarmEnabled && selectedAlarm != null) ? _format24(selectedAlarm!) : '',
                          'absences': existingItem?['absences'] ?? '0',
                        };

                        if (alarmEnabled && selectedAlarm != null) {
                          await AlarmService.scheduleWeeklyClassAlarm(
                            id: alarmId,
                            day: dialogDay,
                            hour: selectedAlarm!.hour,
                            minute: selectedAlarm!.minute,
                            code: code,
                            title: title,
                            room: room,
                          );
                        } else {
                          await AlarmService.cancelAlarm(alarmId);
                        }

                        if (isEditing) {
                          final idx = widget.schedules.indexOf(existingItem);
                          if (idx != -1) widget.schedules[idx] = updatedData;
                        } else {
                          widget.schedules.add(updatedData);
                        }
                        _selectedDay = dialogDay;
                        widget.onChanged();
                        if (!ctx.mounted) return;
                        Navigator.pop(ctx);
                      }
                    },
                    child: Text(isEditing ? 'Save Changes' : 'Add to Schedule', style: const TextStyle(fontWeight: FontWeight.w700)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final dayClasses = widget.schedules.where((s) => s['day'] == _selectedDay).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Class Schedule')),
      body: Column(
        children: [
          SizedBox(
            height: 54,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              itemCount: _days.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final day = _days[index];
                final isSelected = day == _selectedDay;
                final count = widget.schedules.where((s) => s['day'] == day).length;
                return GestureDetector(
                  onTap: () => setState(() => _selectedDay = day),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: isSelected ? AppTheme.textDark : Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: isSelected ? AppTheme.textDark : AppTheme.border),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          day,
                          style: TextStyle(
                            color: isSelected ? Colors.white : const Color(0xFF334155),
                            fontWeight: FontWeight.w700,
                            fontSize: 13.5,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          count == 0 ? 'Free' : '$count cls',
                          style: TextStyle(
                            color: isSelected ? const Color(0xFF5EEAD4) : const Color(0xFF94A3B8),
                            fontSize: 10.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: dayClasses.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.weekend_rounded, size: 48, color: Colors.indigo.withValues(alpha: 0.3)),
                        const SizedBox(height: 8),
                        Text('No classes on $_selectedDay', style: const TextStyle(color: AppTheme.textMuted)),
                      ],
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 90),
                    itemCount: dayClasses.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final item = dayClasses[index];
                      final accent = AppTheme.accentFromKey(item['color']);
                      final alarmTime = _parseTime(item['alarm']);
                      final absences = int.tryParse(item['absences'] ?? '0') ?? 0;

                      return Dismissible(
                        key: ValueKey(item['id'] ?? '${item['code']}_$index'),
                        direction: DismissDirection.endToStart,
                        confirmDismiss: (_) => _askDeleteConfirmation(item),
                        onDismissed: (_) => _executeMoveToTrash(item),
                        background: Container(
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 20),
                          decoration: BoxDecoration(
                            color: AppTheme.danger,
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: const Icon(Icons.delete_rounded, color: Colors.white),
                        ),
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: AppTheme.border),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(18),
                            child: IntrinsicHeight(
                              child: Row(
                                children: [
                                  Container(width: 6, color: accent),
                                  Expanded(
                                    child: Padding(
                                      padding: const EdgeInsets.all(15),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              Container(
                                                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                                                decoration: BoxDecoration(
                                                  color: accent.withValues(alpha: 0.12),
                                                  borderRadius: BorderRadius.circular(8),
                                                ),
                                                child: Text(
                                                  item['code']!,
                                                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: accent),
                                                ),
                                              ),
                                              const SizedBox(width: 8),
                                              Expanded(
                                                child: Text(
                                                  item['time']!,
                                                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppTheme.textMuted),
                                                ),
                                              ),
                                              InkWell(
                                                onTap: () => _openScheduleDialog(existingItem: item),
                                                borderRadius: BorderRadius.circular(8),
                                                child: Container(
                                                  padding: const EdgeInsets.all(7),
                                                  decoration: BoxDecoration(
                                                    color: const Color(0xFFF1F5F9),
                                                    borderRadius: BorderRadius.circular(8),
                                                  ),
                                                  child: const Icon(Icons.edit_rounded, size: 16, color: Color(0xFF334155)),
                                                ),
                                              ),
                                              const SizedBox(width: 14),
                                              InkWell(
                                                onTap: () async {
                                                  if (await _askDeleteConfirmation(item)) {
                                                    await _executeMoveToTrash(item);
                                                  }
                                                },
                                                borderRadius: BorderRadius.circular(8),
                                                child: Container(
                                                  padding: const EdgeInsets.all(7),
                                                  decoration: BoxDecoration(
                                                    color: const Color(0xFFFFE4E6),
                                                    borderRadius: BorderRadius.circular(8),
                                                  ),
                                                  child: const Icon(Icons.delete_outline_rounded, size: 16, color: AppTheme.danger),
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 8),
                                          Text(
                                            item['title']!,
                                            style: const TextStyle(fontSize: 16.5, fontWeight: FontWeight.w700, color: AppTheme.textDark),
                                          ),
                                          const SizedBox(height: 10),
                                          Row(
                                            children: [
                                              InkWell(
                                                onTap: () => widget.onLocateRoom(item['room']!),
                                                borderRadius: BorderRadius.circular(8),
                                                child: Container(
                                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                                  decoration: BoxDecoration(
                                                    color: const Color(0xFFF0FDFA),
                                                    borderRadius: BorderRadius.circular(8),
                                                    border: Border.all(color: const Color(0xFF99F6E4)),
                                                  ),
                                                  child: Row(
                                                    mainAxisSize: MainAxisSize.min,
                                                    children: [
                                                      const Icon(Icons.location_on_rounded, size: 14, color: AppTheme.secondary),
                                                      const SizedBox(width: 3),
                                                      Text(
                                                        item['room']!,
                                                        style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: AppTheme.secondary),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(width: 10),
                                              const Icon(Icons.person_rounded, size: 15, color: AppTheme.textMuted),
                                              const SizedBox(width: 3),
                                              Expanded(
                                                child: Text(
                                                  item['prof']!,
                                                  overflow: TextOverflow.ellipsis,
                                                  style: const TextStyle(fontSize: 12.5, color: Color(0xFF475569)),
                                                ),
                                              ),
                                            ],
                                          ),
                                          const Divider(height: 18, color: Color(0xFFF1F5F9)),
                                          Row(
                                            children: [
                                              const Text('Absences:', style: TextStyle(fontSize: 12, color: AppTheme.textMuted, fontWeight: FontWeight.w600)),
                                              const SizedBox(width: 6),
                                              InkWell(
                                                onTap: () {
                                                  if (absences > 0) {
                                                    item['absences'] = (absences - 1).toString();
                                                    widget.onChanged();
                                                  }
                                                },
                                                child: const Icon(Icons.remove_circle_outline_rounded, size: 18, color: AppTheme.textMuted),
                                              ),
                                              Padding(
                                                padding: const EdgeInsets.symmetric(horizontal: 8),
                                                child: Text(
                                                  '$absences',
                                                  style: TextStyle(
                                                    fontSize: 13,
                                                    fontWeight: FontWeight.w800,
                                                    color: absences >= 3 ? AppTheme.danger : AppTheme.textDark,
                                                  ),
                                                ),
                                              ),
                                              InkWell(
                                                onTap: () {
                                                  item['absences'] = (absences + 1).toString();
                                                  widget.onChanged();
                                                },
                                                child: const Icon(Icons.add_circle_outline_rounded, size: 18, color: AppTheme.primary),
                                              ),
                                              const Spacer(),
                                              if (alarmTime != null)
                                                Container(
                                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                                  decoration: BoxDecoration(
                                                    color: const Color(0xFFEEF2FF),
                                                    borderRadius: BorderRadius.circular(8),
                                                  ),
                                                  child: Row(
                                                    mainAxisSize: MainAxisSize.min,
                                                    children: [
                                                      const Icon(Icons.alarm_on_rounded, size: 13, color: AppTheme.primary),
                                                      const SizedBox(width: 4),
                                                      Text(
                                                        alarmTime.format(context),
                                                        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppTheme.primary),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppTheme.primary,
        foregroundColor: Colors.white,
        onPressed: () => _openScheduleDialog(),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add Class', style: TextStyle(fontWeight: FontWeight.w700)),
      ),
    );
  }
}