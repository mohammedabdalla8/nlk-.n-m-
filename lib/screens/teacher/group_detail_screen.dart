import 'package:flutter/material.dart';
import '../../models/group_model.dart';
import '../../models/student_model.dart';
import '../../services/firestore_service.dart';
import '../../utils/constants.dart';
import 'qr_scanner_screen.dart';
import 'absence_list_screen.dart';

/// صفحة المجموعة: بياناتها، عدد الطلاب/الطالبات، الحضور/الغياب، وزر مسح QR
class GroupDetailScreen extends StatefulWidget {
  final GroupModel group;
  const GroupDetailScreen({super.key, required this.group});

  @override
  State<GroupDetailScreen> createState() => _GroupDetailScreenState();
}

class _GroupDetailScreenState extends State<GroupDetailScreen> {
  final _firestore = FirestoreService();
  int _presentToday = 0;

  @override
  void initState() {
    super.initState();
    _loadTodayStats();
  }

  Future<void> _loadTodayStats() async {
    final records = await _firestore.todayAttendanceForGroup(widget.group.id);
    if (mounted) setState(() => _presentToday = records.length);
  }

  @override
  Widget build(BuildContext context) {
    final group = widget.group;
    return Scaffold(
      appBar: AppBar(title: Text(group.name)),
      body: RefreshIndicator(
        onRefresh: _loadTodayStats,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${group.grade} • ${group.subject}',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    const SizedBox(height: 4),
                    Text('${group.day} • ${group.startTime} - ${group.endTime}',
                        style: TextStyle(color: Colors.grey[600])),
                    const Divider(height: 24),
                    Row(
                      children: [
                        _StatChip(label: 'طلاب', value: '${group.boysCount}', color: AppColors.primary),
                        const SizedBox(width: 10),
                        _StatChip(label: 'طالبات', value: '${group.girlsCount}', color: AppColors.secondary),
                        const SizedBox(width: 10),
                        _StatChip(label: 'حضور اليوم', value: '$_presentToday', color: AppColors.success),
                        const SizedBox(width: 10),
                        _StatChip(
                          label: 'غياب اليوم',
                          value: '${(group.totalStudents - _presentToday).clamp(0, group.totalStudents)}',
                          color: AppColors.danger,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => QrScannerScreen(group: group)),
                );
                _loadTodayStats();
              },
              icon: const Icon(Icons.qr_code_scanner_rounded),
              label: const Text('مسح QR لتسجيل الحضور'),
              style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => AbsenceListScreen(group: group)),
              ),
              icon: const Icon(Icons.playlist_remove_rounded),
              label: const Text('إنهاء الحضور وعرض الغياب'),
              style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(52)),
            ),
            const SizedBox(height: 24),
            const Text('طلاب المجموعة', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 8),
            StreamBuilder<List<StudentModel>>(
              stream: _firestore.studentsForGroup(group.id),
              builder: (context, snapshot) {
                if (!snapshot.hasData) return const SizedBox();
                final list = snapshot.data!;
                if (list.isEmpty) return const Text('لا يوجد طلاب مسجلون بعد.');
                return Column(
                  children: list.map((s) {
                    return ListTile(
                      leading: CircleAvatar(child: Text(s.name.isNotEmpty ? s.name[0] : '?')),
                      title: Text(s.name),
                      subtitle: Text(s.phone),
                      trailing: Text('حضور: ${s.attendanceCount}'),
                    );
                  }).toList(),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  const _StatChip({required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
        child: Column(
          children: [
            Text(value, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 16)),
            Text(label, style: TextStyle(color: color, fontSize: 11)),
          ],
        ),
      ),
    );
  }
}
