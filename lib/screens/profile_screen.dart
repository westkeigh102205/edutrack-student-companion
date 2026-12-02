import 'package:flutter/material.dart';

import '../models/student_models.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import 'login_screen.dart';

class ProfileScreen extends StatefulWidget {
  final StudentProfile student;
  final String notes;
  final int totalClasses;
  final int totalRooms;
  final List<TrashItem> trashItems;
  final ValueChanged<TrashItem> onRestoreTrashItem;
  final ValueChanged<TrashItem> onPermanentDeleteTrashItem;
  final VoidCallback onEmptyTrash;
  final VoidCallback onProfileUpdated;
  final ValueChanged<String> onNotesChanged;

  const ProfileScreen({
    super.key,
    required this.student,
    required this.notes,
    required this.totalClasses,
    required this.totalRooms,
    required this.trashItems,
    required this.onRestoreTrashItem,
    required this.onPermanentDeleteTrashItem,
    required this.onEmptyTrash,
    required this.onProfileUpdated,
    required this.onNotesChanged,
  });

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late final TextEditingController _notesController;
  final List<String> _courses = [
    'BSIT',
    'BSCS',
    'BSIS',
    'BSCpE',
    'ACT',
    'BSBA',
    'BSED',
    'BEED',
  ];
  final List<String> _yearLevels = [
    '1st Year',
    '2nd Year',
    '3rd Year',
    '4th Year',
  ];

  @override
  void initState() {
    super.initState();
    _notesController = TextEditingController(text: widget.notes);
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  void _openTrashBinSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.65,
          maxChildSize: 0.9,
          minChildSize: 0.4,
          builder: (_, scrollCtrl) => Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(9),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFE4E6),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.delete_sweep_rounded,
                        color: AppTheme.danger,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Trash Bin',
                            style: TextStyle(
                              fontSize: 19,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            '${widget.trashItems.length} deleted item(s)',
                            style: const TextStyle(
                              fontSize: 12.5,
                              color: AppTheme.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (widget.trashItems.isNotEmpty)
                      TextButton(
                        onPressed: () async {
                          final confirm = await showDialog<bool>(
                            context: ctx,
                            builder: (dCtx) => AlertDialog(
                              backgroundColor: Colors.white,
                              title: const Text(
                                'Empty Trash Bin?',
                                style: TextStyle(fontWeight: FontWeight.w800),
                              ),
                              content: const Text(
                                'All deleted items will be permanently removed. Continue?',
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(dCtx, false),
                                  child: const Text('No'),
                                ),
                                FilledButton(
                                  style: FilledButton.styleFrom(
                                    backgroundColor: AppTheme.danger,
                                  ),
                                  onPressed: () => Navigator.pop(dCtx, true),
                                  child: const Text('Yes, Empty'),
                                ),
                              ],
                            ),
                          );
                          if (confirm == true) {
                            widget.onEmptyTrash();
                            setSheetState(() {});
                          }
                        },
                        child: const Text(
                          'Empty Trash',
                          style: TextStyle(
                            color: AppTheme.danger,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                  ],
                ),
                const Divider(height: 22),
                Expanded(
                  child: widget.trashItems.isEmpty
                      ? const Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.recycling_rounded,
                                size: 48,
                                color: Color(0xFFCBD5E1),
                              ),
                              SizedBox(height: 8),
                              Text(
                                'Trash Bin is empty',
                                style: TextStyle(
                                  color: AppTheme.textMuted,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        )
                      : ListView.separated(
                          controller: scrollCtrl,
                          itemCount: widget.trashItems.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 10),
                          itemBuilder: (_, idx) {
                            final entry = widget.trashItems[idx];
                            final type = (entry['type'] ?? 'Item').toString();
                            final data = Map<String, dynamic>.from(
                              entry['data'] as Map,
                            );

                            String title = '';
                            String subtitle = '';
                            IconData icon = Icons.folder_delete_rounded;
                            Color badgeColor = AppTheme.primary;

                            if (type == 'schedule') {
                              title = '${data['code']} - ${data['title']}';
                              subtitle = '${data['day']} | ${data['time']}';
                              icon = Icons.calendar_month_rounded;
                              badgeColor = AppTheme.primary;
                            } else if (type == 'room') {
                              title = '${data['room']}';
                              subtitle =
                                  '${data['building']} (${data['floor']})';
                              icon = Icons.meeting_room_rounded;
                              badgeColor = AppTheme.secondary;
                            } else {
                              title = '${data['title']}';
                              subtitle =
                                  '${data['category']} | ${data['subject']}';
                              icon = Icons.task_alt_rounded;
                              badgeColor = const Color(0xFFD97706);
                            }

                            return Container(
                              padding: const EdgeInsets.all(13),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF8FAFC),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(color: AppTheme.border),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color: badgeColor.withValues(alpha: 0.12),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Icon(
                                      icon,
                                      size: 19,
                                      color: badgeColor,
                                    ),
                                  ),
                                  const SizedBox(width: 11),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          title,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w700,
                                            fontSize: 13.5,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          subtitle,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 11.5,
                                            color: AppTheme.textMuted,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  FilledButton.tonal(
                                    style: FilledButton.styleFrom(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                      ),
                                      minimumSize: const Size(0, 34),
                                    ),
                                    onPressed: () {
                                      widget.onRestoreTrashItem(entry);
                                      setSheetState(() {});
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        SnackBar(
                                          content: Text('Restored "$title"'),
                                          backgroundColor: AppTheme.secondary,
                                          behavior: SnackBarBehavior.floating,
                                        ),
                                      );
                                    },
                                    child: const Text(
                                      'Restore',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  InkWell(
                                    onTap: () async {
                                      final del = await showDialog<bool>(
                                        context: ctx,
                                        builder: (dCtx) => AlertDialog(
                                          backgroundColor: Colors.white,
                                          title: const Text(
                                            'Delete Forever?',
                                            style: TextStyle(
                                              fontWeight: FontWeight.w800,
                                            ),
                                          ),
                                          content: Text(
                                            'Permanently delete "$title"? This cannot be undone.',
                                          ),
                                          actions: [
                                            TextButton(
                                              onPressed: () =>
                                                  Navigator.pop(dCtx, false),
                                              child: const Text('No'),
                                            ),
                                            FilledButton(
                                              style: FilledButton.styleFrom(
                                                backgroundColor:
                                                    AppTheme.danger,
                                              ),
                                              onPressed: () =>
                                                  Navigator.pop(dCtx, true),
                                              child: const Text('Yes'),
                                            ),
                                          ],
                                        ),
                                      );
                                      if (del == true) {
                                        widget.onPermanentDeleteTrashItem(
                                          entry,
                                        );
                                        setSheetState(() {});
                                      }
                                    },
                                    child: const Padding(
                                      padding: EdgeInsets.all(6),
                                      child: Icon(
                                        Icons.close_rounded,
                                        size: 18,
                                        color: AppTheme.danger,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _editProfileDialog() {
    final parts = widget.student.courseSection.trim().split(RegExp(r'\s+'));
    String selectedCourse = _courses.contains(parts.first.toUpperCase())
        ? parts.first.toUpperCase()
        : 'BSIT';
    final initialSec = parts.length > 1 ? parts.sublist(1).join(' ') : '2C';

    String selectedYear = '2nd Year';
    if (initialSec.startsWith('1')) selectedYear = '1st Year';
    if (initialSec.startsWith('3')) selectedYear = '3rd Year';
    if (initialSec.startsWith('4')) selectedYear = '4th Year';

    final nameCtrl = TextEditingController(text: widget.student.name);
    final sectionCtrl = TextEditingController(text: initialSec);
    final deptCtrl = TextEditingController(text: widget.student.department);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            20,
            20,
            MediaQuery.of(ctx).viewInsets.bottom + 20,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Edit Student Profile',
                  style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: nameCtrl,
                  textCapitalization: TextCapitalization.words,
                  decoration: InputDecoration(
                    labelText: 'Full Name',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: DropdownButtonFormField<String>(
                        initialValue: selectedCourse,
                        decoration: InputDecoration(
                          labelText: 'Course',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        items: _courses
                            .map(
                              (c) => DropdownMenuItem(value: c, child: Text(c)),
                            )
                            .toList(),
                        onChanged: (val) {
                          if (val != null) {
                            setSheetState(() => selectedCourse = val);
                          }
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      flex: 2,
                      child: TextField(
                        controller: sectionCtrl,
                        textCapitalization: TextCapitalization.characters,
                        decoration: InputDecoration(
                          labelText: 'Section',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: selectedYear,
                  decoration: InputDecoration(
                    labelText: 'Year Level',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  items: _yearLevels
                      .map((y) => DropdownMenuItem(value: y, child: Text(y)))
                      .toList(),
                  onChanged: (val) {
                    if (val != null) {
                      setSheetState(() {
                        selectedYear = val;
                        final yrNum = val[0];
                        final cur = sectionCtrl.text.trim();
                        if (cur.isNotEmpty && RegExp(r'^[1-4]').hasMatch(cur)) {
                          sectionCtrl.text = '$yrNum${cur.substring(1)}';
                        }
                      });
                    }
                  },
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: deptCtrl,
                  decoration: InputDecoration(
                    labelText: 'College / Department',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: AppTheme.primary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () {
                      if (nameCtrl.text.trim().isNotEmpty) {
                        final sec = sectionCtrl.text.trim().toUpperCase();
                        widget.student.name = nameCtrl.text.trim();
                        widget.student.courseSection = sec.isEmpty
                            ? selectedCourse
                            : '$selectedCourse $sec';
                        widget.student.department = deptCtrl.text.trim().isEmpty
                            ? 'College of Computer Studies'
                            : deptCtrl.text.trim();
                        widget.onProfileUpdated();
                        Navigator.pop(ctx);
                      }
                    },
                    child: const Text(
                      'Save Profile',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _logout() async {
    await StorageService.clearProfile();
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Student Profile'),
        actions: [
          TextButton.icon(
            onPressed: _logout,
            icon: const Icon(
              Icons.logout_rounded,
              size: 18,
              color: AppTheme.danger,
            ),
            label: const Text(
              'Switch User',
              style: TextStyle(
                color: AppTheme.danger,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppTheme.textDark, Color(0xFF1E293B)],
                ),
                borderRadius: BorderRadius.circular(22),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 30,
                    backgroundColor: AppTheme.primary,
                    child: Text(
                      widget.student.initials,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 19,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.student.name,
                          style: const TextStyle(
                            fontSize: 18.5,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          widget.student.courseSection,
                          style: const TextStyle(
                            fontSize: 13.5,
                            color: Color(0xFF5EEAD4),
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          widget.student.department,
                          style: const TextStyle(
                            fontSize: 12,
                            color: Color(0xFF94A3B8),
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: _editProfileDialog,
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.white.withValues(alpha: 0.12),
                    ),
                    icon: const Icon(
                      Icons.edit_rounded,
                      size: 20,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        children: [
                          Text(
                            '${widget.totalClasses}',
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w900,
                              color: AppTheme.primary,
                            ),
                          ),
                          const Text(
                            'Enrolled Classes',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppTheme.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        children: [
                          Text(
                            '${widget.totalRooms}',
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w900,
                              color: AppTheme.secondary,
                            ),
                          ),
                          const Text(
                            'Saved Rooms',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppTheme.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Card(
              child: ListTile(
                onTap: _openTrashBinSheet,
                leading: Container(
                  padding: const EdgeInsets.all(9),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFE4E6),
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: const Icon(
                    Icons.delete_outline_rounded,
                    color: AppTheme.danger,
                    size: 21,
                  ),
                ),
                title: const Text(
                  'Recently Deleted (Trash Bin)',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14.5),
                ),
                subtitle: Text(
                  widget.trashItems.isEmpty
                      ? 'No deleted items'
                      : '${widget.trashItems.length} item(s) available to restore',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppTheme.textMuted,
                  ),
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (widget.trashItems.isNotEmpty)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.danger,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          '${widget.trashItems.length}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    const SizedBox(width: 4),
                    const Icon(
                      Icons.chevron_right_rounded,
                      color: AppTheme.textMuted,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 18),
            const Text(
              'Quick Academic Notes',
              style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: TextField(
                  controller: _notesController,
                  onChanged: widget.onNotesChanged,
                  maxLines: 6,
                  style: const TextStyle(
                    fontSize: 14,
                    height: 1.5,
                    color: Color(0xFF334155),
                  ),
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                    hintText: 'Write quick reminders, portal notes, or groupmates here...',
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
