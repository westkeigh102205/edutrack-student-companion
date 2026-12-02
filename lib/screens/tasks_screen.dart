import 'package:flutter/material.dart';
import '../models/student_models.dart';
import '../services/alarm_service.dart';
import '../theme/app_theme.dart';

class TasksScreen extends StatefulWidget {
  final List<TaskItem> tasks;
  final ValueChanged<TaskItem> onMoveToTrash;
  final VoidCallback onChanged;

  const TasksScreen({
    super.key,
    required this.tasks,
    required this.onMoveToTrash,
    required this.onChanged,
  });

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  String _selectedFilter = 'All';
  String _searchQuery = '';
  final List<String> _filters = ['All', 'Assignment', 'Quiz', 'Project', 'Exam'];
  final List<String> _categories = ['Assignment', 'Quiz', 'Project', 'Exam'];

  String _formatDateLabel(DateTime dt) {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    final h = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final m = dt.minute.toString().padLeft(2, '0');
    final ampm = dt.hour >= 12 ? 'PM' : 'AM';
    return '${months[dt.month - 1]} ${dt.day}, $h:$m $ampm';
  }

  Color _categoryColor(String cat) {
    switch (cat) {
      case 'Quiz':
        return AppTheme.danger;
      case 'Project':
        return const Color(0xFF7C3AED);
      case 'Exam':
        return const Color(0xFFD97706);
      default:
        return AppTheme.primary;
    }
  }

  Future<bool> _askDeleteConfirmation(TaskItem task) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text('Move Activity to Trash?', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
        content: Text('Do you want to delete "${task['title']}"? You can restore it anytime from Trash Bin.'),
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

  Future<void> _executeMoveToTrash(TaskItem task) async {
    if (task['id'] is int) await AlarmService.cancelAlarm(task['id'] as int);
    widget.tasks.remove(task);
    widget.onMoveToTrash(Map<String, dynamic>.from(task));
    widget.onChanged();
    if (!mounted) return;
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('"${task['title']}" moved to Trash Bin'),
        backgroundColor: AppTheme.textDark,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _openTaskDialog({TaskItem? existingTask}) {
    final isEditing = existingTask != null;
    String selectedCat = (existingTask?['category'] ?? 'Assignment').toString();
    if (!_categories.contains(selectedCat)) selectedCat = 'Assignment';

    final titleCtrl = TextEditingController(text: existingTask?['title']?.toString() ?? '');
    final subjCtrl = TextEditingController(text: existingTask?['subject']?.toString() ?? '');
    final dueCtrl = TextEditingController(text: existingTask?['due']?.toString() ?? '');
    DateTime? reminderDateTime;
    String existingAlarmLabel = (existingTask?['alarmLabel'] ?? '').toString();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => Padding(
          padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(ctx).viewInsets.bottom + 20),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isEditing ? 'Edit Academic Activity' : 'New Academic Activity',
                  style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 14),
                DropdownButtonFormField<String>(
                  initialValue: selectedCat,
                  decoration: InputDecoration(
                    labelText: 'Activity Type',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  items: _categories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                  onChanged: (val) {
                    if (val != null) setSheetState(() => selectedCat = val);
                  },
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: titleCtrl,
                  decoration: InputDecoration(
                    labelText: 'Title / Description',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: subjCtrl,
                  textCapitalization: TextCapitalization.characters,
                  decoration: InputDecoration(
                    labelText: 'Subject Code (e.g. IT 204)',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: dueCtrl,
                  decoration: InputDecoration(
                    labelText: 'Due Date (e.g. Nov 28)',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF0FDFA),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFF99F6E4)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.notifications_active_rounded, color: AppTheme.secondary),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Deadline Alarm Reminder', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700)),
                            Text(
                              reminderDateTime != null
                                  ? _formatDateLabel(reminderDateTime!)
                                  : (existingAlarmLabel.isNotEmpty
                                      ? existingAlarmLabel
                                      : 'Optional date & time alarm'),
                              style: const TextStyle(fontSize: 12, color: Color(0xFF475569)),
                            ),
                          ],
                        ),
                      ),
                      if (reminderDateTime != null || existingAlarmLabel.isNotEmpty)
                        IconButton(
                          icon: const Icon(Icons.close_rounded, size: 18),
                          onPressed: () => setSheetState(() {
                            reminderDateTime = null;
                            existingAlarmLabel = '';
                          }),
                        ),
                      FilledButton.tonal(
                        onPressed: () async {
                          final now = DateTime.now();
                          final date = await showDatePicker(
                            context: ctx,
                            initialDate: now,
                            firstDate: now,
                            lastDate: DateTime(now.year + 2),
                          );
                          if (date == null || !ctx.mounted) return;
                          final time = await showTimePicker(
                            context: ctx,
                            initialTime: TimeOfDay.fromDateTime(now.add(const Duration(minutes: 15))),
                          );
                          if (time == null) return;
                          setSheetState(() {
                            reminderDateTime = DateTime(date.year, date.month, date.day, time.hour, time.minute);
                            existingAlarmLabel = _formatDateLabel(reminderDateTime!);
                          });
                        },
                        child: Text(existingAlarmLabel.isEmpty ? 'Set Alarm' : 'Change'),
                      ),
                    ],
                  ),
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
                      if (titleCtrl.text.trim().isNotEmpty) {
                        final int taskId = (existingTask?['id'] is int)
                            ? existingTask!['id'] as int
                            : (DateTime.now().millisecondsSinceEpoch % 100000);
                        final title = titleCtrl.text.trim();
                        final subject = subjCtrl.text.trim().isEmpty ? 'General' : subjCtrl.text.trim();

                        if (reminderDateTime != null) {
                          await AlarmService.scheduleTaskAlarm(
                            id: taskId,
                            dateTime: reminderDateTime!,
                            category: selectedCat,
                            title: title,
                            subject: subject,
                          );
                        } else if (existingAlarmLabel.isEmpty) {
                          await AlarmService.cancelAlarm(taskId);
                        }

                        final TaskItem updatedTask = {
                          'id': taskId,
                          'category': selectedCat,
                          'title': title,
                          'subject': subject,
                          'due': dueCtrl.text.trim().isEmpty
                              ? (existingAlarmLabel.isNotEmpty ? existingAlarmLabel : 'No due date')
                              : dueCtrl.text.trim(),
                          'alarmLabel': existingAlarmLabel,
                          'done': existingTask?['done'] ?? false,
                        };

                        if (isEditing) {
                          final idx = widget.tasks.indexOf(existingTask);
                          if (idx != -1) widget.tasks[idx] = updatedTask;
                        } else {
                          widget.tasks.insert(0, updatedTask);
                        }

                        widget.onChanged();
                        if (!ctx.mounted) return;
                        Navigator.pop(ctx);
                      }
                    },
                    child: Text(isEditing ? 'Save Changes' : 'Save Activity', style: const TextStyle(fontWeight: FontWeight.w700)),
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
    final completed = widget.tasks.where((t) => t['done'] == true).length;
    final total = widget.tasks.length;
    final progress = total == 0 ? 0.0 : completed / total;

    final visibleTasks = widget.tasks.where((t) {
      final matchesCat = _selectedFilter == 'All' || (t['category'] ?? 'Assignment') == _selectedFilter;
      final q = _searchQuery.toLowerCase();
      final matchesSearch = q.isEmpty ||
          t['title'].toString().toLowerCase().contains(q) ||
          t['subject'].toString().toLowerCase().contains(q);
      return matchesCat && matchesSearch;
    }).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Tasks & Activities')),
      body: Column(
        children: [
          Container(
            margin: const EdgeInsets.fromLTRB(16, 4, 16, 10),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppTheme.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Completion Progress', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                    Text('$completed of $total done', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: AppTheme.secondary)),
                  ],
                ),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 8,
                    backgroundColor: AppTheme.border,
                    valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.secondary),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
            child: TextField(
              onChanged: (v) => setState(() => _searchQuery = v),
              decoration: InputDecoration(
                hintText: 'Filter by subject or task title...',
                hintStyle: const TextStyle(color: Color(0xFF94A3B8), fontSize: 13.5),
                prefixIcon: const Icon(Icons.search_rounded, size: 20, color: AppTheme.primary),
                isDense: true,
                filled: true,
                fillColor: Colors.white,
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppTheme.border),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppTheme.primary, width: 1.5),
                ),
              ),
            ),
          ),
          SizedBox(
            height: 40,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              itemCount: _filters.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, idx) {
                final f = _filters[idx];
                final selected = _selectedFilter == f;
                return ChoiceChip(
                  label: Text(f),
                  selected: selected,
                  onSelected: (_) => setState(() => _selectedFilter = f),
                  selectedColor: AppTheme.textDark,
                  labelStyle: TextStyle(
                    color: selected ? Colors.white : const Color(0xFF334155),
                    fontWeight: FontWeight.w700,
                    fontSize: 12.5,
                  ),
                  backgroundColor: Colors.white,
                  side: BorderSide(color: selected ? AppTheme.textDark : AppTheme.border),
                );
              },
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: visibleTasks.isEmpty
                ? const Center(child: Text('No matching activities.', style: TextStyle(color: AppTheme.textMuted)))
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 90),
                    itemCount: visibleTasks.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final task = visibleTasks[index];
                      final bool isDone = task['done'] == true;
                      final String cat = (task['category'] ?? 'Assignment').toString();
                      final Color catColor = _categoryColor(cat);
                      final String alarmLabel = (task['alarmLabel'] ?? '').toString();

                      return Dismissible(
                        key: ValueKey(task['id'] ?? '${task['title']}_$index'),
                        direction: DismissDirection.endToStart,
                        confirmDismiss: (_) => _askDeleteConfirmation(task),
                        onDismissed: (_) => _executeMoveToTrash(task),
                        background: Container(
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 20),
                          decoration: BoxDecoration(
                            color: AppTheme.danger,
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: const Icon(Icons.delete_rounded, color: Colors.white),
                        ),
                        child: Card(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Checkbox(
                                  value: isDone,
                                  activeColor: AppTheme.secondary,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                                  onChanged: (val) async {
                                    task['done'] = val ?? false;
                                    if (task['done'] == true && task['id'] is int) {
                                      await AlarmService.cancelAlarm(task['id'] as int);
                                    }
                                    widget.onChanged();
                                  },
                                ),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        task['title'].toString(),
                                        style: TextStyle(
                                          fontSize: 14.5,
                                          fontWeight: FontWeight.w700,
                                          decoration: isDone ? TextDecoration.lineThrough : null,
                                          color: isDone ? const Color(0xFF94A3B8) : AppTheme.textDark,
                                        ),
                                      ),
                                      const SizedBox(height: 5),
                                      Wrap(
                                        spacing: 6,
                                        runSpacing: 4,
                                        crossAxisAlignment: WrapCrossAlignment.center,
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                            decoration: BoxDecoration(
                                              color: catColor.withValues(alpha: 0.12),
                                              borderRadius: BorderRadius.circular(6),
                                            ),
                                            child: Text(
                                              cat,
                                              style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w800, color: catColor),
                                            ),
                                          ),
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                            decoration: BoxDecoration(
                                              color: const Color(0xFFF1F5F9),
                                              borderRadius: BorderRadius.circular(6),
                                            ),
                                            child: Text(
                                              task['subject'].toString(),
                                              style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: Color(0xFF334155)),
                                            ),
                                          ),
                                          Text('Due ${task['due']}', style: const TextStyle(fontSize: 11.5, color: AppTheme.textMuted)),
                                          if (alarmLabel.isNotEmpty && !isDone)
                                            Container(
                                              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                              decoration: BoxDecoration(
                                                color: const Color(0xFFCCFBF1),
                                                borderRadius: BorderRadius.circular(6),
                                              ),
                                              child: Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  const Icon(Icons.alarm_rounded, size: 12, color: AppTheme.secondary),
                                                  const SizedBox(width: 3),
                                                  Text(
                                                    alarmLabel,
                                                    style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: AppTheme.secondary),
                                                  ),
                                                ],
                                              ),
                                            ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                InkWell(
                                  onTap: () => _openTaskDialog(existingTask: task),
                                  borderRadius: BorderRadius.circular(8),
                                  child: Container(
                                    padding: const EdgeInsets.all(7),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFF1F5F9),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: const Icon(Icons.edit_rounded, size: 17, color: Color(0xFF334155)),
                                  ),
                                ),
                                const SizedBox(width: 14),
                                InkWell(
                                  onTap: () async {
                                    if (await _askDeleteConfirmation(task)) {
                                      await _executeMoveToTrash(task);
                                    }
                                  },
                                  borderRadius: BorderRadius.circular(8),
                                  child: Container(
                                    padding: const EdgeInsets.all(7),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFFFE4E6),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: const Icon(Icons.delete_outline_rounded, size: 17, color: AppTheme.danger),
                                  ),
                                ),
                              ],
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
        onPressed: () => _openTaskDialog(),
        icon: const Icon(Icons.add_task_rounded),
        label: const Text('Add Activity', style: TextStyle(fontWeight: FontWeight.w700)),
      ),
    );
  }
}