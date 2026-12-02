import 'package:flutter/material.dart';
import '../models/student_models.dart';
import '../theme/app_theme.dart';

class RoomsScreen extends StatefulWidget {
  final List<RoomItem> rooms;
  final ValueChanged<RoomItem> onMoveToTrash;
  final VoidCallback onChanged;

  const RoomsScreen({
    super.key,
    required this.rooms,
    required this.onMoveToTrash,
    required this.onChanged,
  });

  @override
  State<RoomsScreen> createState() => _RoomsScreenState();
}

class _RoomsScreenState extends State<RoomsScreen> {
  String _search = '';
  final List<String> _roomTypes = [
    'Lecture Room',
    'Computer Lab',
    'Networking Lab',
    'Auditorium',
    'Office',
  ];

  Future<bool> _askDeleteConfirmation(RoomItem room) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text('Move Room to Trash?', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
        content: Text('Do you want to delete ${room['room']}? You can restore it anytime from Trash Bin.'),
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

  void _executeMoveToTrash(RoomItem room) {
    widget.rooms.remove(room);
    widget.onMoveToTrash(Map<String, String>.from(room));
    widget.onChanged();
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${room['room']} moved to Trash Bin'),
        backgroundColor: AppTheme.textDark,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _openRoomDialog({RoomItem? existingRoom}) {
    final isEditing = existingRoom != null;
    String selectedType = existingRoom?['type'] ?? 'Lecture Room';
    if (!_roomTypes.contains(selectedType)) selectedType = 'Lecture Room';

    final roomCtrl = TextEditingController(text: existingRoom?['room'] ?? '');
    final bldgCtrl = TextEditingController(text: existingRoom?['building'] ?? '');
    final floorCtrl = TextEditingController(text: existingRoom?['floor'] ?? '');
    final notesCtrl = TextEditingController(text: existingRoom?['notes'] ?? '');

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
                  isEditing ? 'Edit Room Location' : 'Add Campus Room',
                  style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: roomCtrl,
                  decoration: InputDecoration(
                    labelText: 'Room Name / Number (e.g. CCS Lab 3)',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: selectedType,
                  decoration: InputDecoration(
                    labelText: 'Room Type',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  items: _roomTypes.map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
                  onChanged: (val) {
                    if (val != null) setSheetState(() => selectedType = val);
                  },
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: bldgCtrl,
                  decoration: InputDecoration(
                    labelText: 'Building Name',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: floorCtrl,
                  decoration: InputDecoration(
                    labelText: 'Floor & Exact Wing / Landmark',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: notesCtrl,
                  maxLines: 3,
                  decoration: InputDecoration(
                    labelText: 'Accurate Directions & Room Notes',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: AppTheme.secondary,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: () {
                      if (roomCtrl.text.trim().isNotEmpty && bldgCtrl.text.trim().isNotEmpty) {
                        final RoomItem updatedRoom = {
                          'room': roomCtrl.text.trim(),
                          'type': selectedType,
                          'building': bldgCtrl.text.trim(),
                          'floor': floorCtrl.text.trim().isEmpty ? 'Ground Floor' : floorCtrl.text.trim(),
                          'notes': notesCtrl.text.trim().isEmpty
                              ? 'No additional location notes.'
                              : notesCtrl.text.trim(),
                        };
                        if (isEditing) {
                          final index = widget.rooms.indexOf(existingRoom);
                          if (index != -1) widget.rooms[index] = updatedRoom;
                        } else {
                          widget.rooms.insert(0, updatedRoom);
                        }
                        widget.onChanged();
                        Navigator.pop(ctx);
                      }
                    },
                    child: Text(isEditing ? 'Update Location' : 'Save Room', style: const TextStyle(fontWeight: FontWeight.w700)),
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
    final filtered = widget.rooms
        .where((r) =>
            r['room']!.toLowerCase().contains(_search.toLowerCase()) ||
            r['building']!.toLowerCase().contains(_search.toLowerCase()) ||
            r['floor']!.toLowerCase().contains(_search.toLowerCase()))
        .toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Room Finder')),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          children: [
            TextField(
              onChanged: (val) => setState(() => _search = val),
              decoration: InputDecoration(
                hintText: 'Search room, building, or floor...',
                hintStyle: const TextStyle(color: Color(0xFF94A3B8), fontSize: 14),
                prefixIcon: const Icon(Icons.search_rounded, size: 22, color: AppTheme.primary),
                filled: true,
                fillColor: Colors.white,
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: AppTheme.border),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: AppTheme.primary, width: 1.5),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Expanded(
              child: filtered.isEmpty
                  ? const Center(child: Text('No matching rooms found.', style: TextStyle(color: AppTheme.textMuted)))
                  : ListView.separated(
                      padding: const EdgeInsets.only(bottom: 90),
                      itemCount: filtered.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final r = filtered[index];
                        return Dismissible(
                          key: ValueKey('${r['room']}_$index'),
                          direction: DismissDirection.endToStart,
                          confirmDismiss: (_) => _askDeleteConfirmation(r),
                          onDismissed: (_) => _executeMoveToTrash(r),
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
                              padding: const EdgeInsets.all(16),
                              child: Column(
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
                                        child: const Icon(Icons.meeting_room_rounded, color: AppTheme.secondary, size: 22),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              children: [
                                                Flexible(
                                                  child: Text(
                                                    r['room']!,
                                                    overflow: TextOverflow.ellipsis,
                                                    style: const TextStyle(fontSize: 16.5, fontWeight: FontWeight.w800),
                                                  ),
                                                ),
                                                const SizedBox(width: 8),
                                                Container(
                                                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                                  decoration: BoxDecoration(
                                                    color: const Color(0xFFF1F5F9),
                                                    borderRadius: BorderRadius.circular(6),
                                                  ),
                                                  child: Text(
                                                    r['type'] ?? 'Room',
                                                    style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: Color(0xFF475569)),
                                                  ),
                                                ),
                                              ],
                                            ),
                                            Text(r['building']!, style: const TextStyle(fontSize: 13, color: Color(0xFF475569))),
                                          ],
                                        ),
                                      ),
                                      InkWell(
                                        onTap: () => _openRoomDialog(existingRoom: r),
                                        borderRadius: BorderRadius.circular(8),
                                        child: Container(
                                          padding: const EdgeInsets.all(8),
                                          decoration: BoxDecoration(
                                            color: const Color(0xFFF1F5F9),
                                            borderRadius: BorderRadius.circular(8),
                                          ),
                                          child: const Icon(Icons.edit_location_alt_rounded, size: 18, color: Color(0xFF334155)),
                                        ),
                                      ),
                                      const SizedBox(width: 14),
                                      InkWell(
                                        onTap: () async {
                                          if (await _askDeleteConfirmation(r)) {
                                            _executeMoveToTrash(r);
                                          }
                                        },
                                        borderRadius: BorderRadius.circular(8),
                                        child: Container(
                                          padding: const EdgeInsets.all(8),
                                          decoration: BoxDecoration(
                                            color: const Color(0xFFFFE4E6),
                                            borderRadius: BorderRadius.circular(8),
                                          ),
                                          child: const Icon(Icons.delete_outline_rounded, size: 18, color: AppTheme.danger),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFEEF2FF),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Icon(Icons.stairs_rounded, size: 14, color: AppTheme.primary),
                                        const SizedBox(width: 5),
                                        Text(
                                          r['floor']!,
                                          style: const TextStyle(fontSize: 12, color: AppTheme.primary, fontWeight: FontWeight.w700),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const Divider(height: 20, color: Color(0xFFF1F5F9)),
                                  Row(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const Icon(Icons.directions_walk_rounded, size: 16, color: AppTheme.secondary),
                                      const SizedBox(width: 6),
                                      Expanded(
                                        child: Text(
                                          r['notes']!,
                                          style: const TextStyle(fontSize: 13, color: Color(0xFF475569), height: 1.35),
                                        ),
                                      ),
                                    ],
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
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppTheme.secondary,
        foregroundColor: Colors.white,
        onPressed: () => _openRoomDialog(),
        icon: const Icon(Icons.add_location_alt_rounded),
        label: const Text('Add Room', style: TextStyle(fontWeight: FontWeight.w700)),
      ),
    );
  }
}