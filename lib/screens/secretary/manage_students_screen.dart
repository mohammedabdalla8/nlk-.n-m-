import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/app_state.dart';
import '../../services/firestore_service.dart';
import '../../models/student_model.dart';
import '../../models/group_model.dart';

/// شاشة خاصة بالسكرتير: إدارة كاملة للطلاب (تعديل / حذف / نقل بين المجموعات)
/// هذه الصلاحيات إضافية فوق كل صلاحيات المدرس العادية.
class ManageStudentsScreen extends StatelessWidget {
  const ManageStudentsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final teacherId = context.watch<AppState>().currentTeacher!.id;
    final firestore = FirestoreService();

    return Scaffold(
      appBar: AppBar(title: const Text('إدارة الطلاب')),
      body: StreamBuilder<List<StudentModel>>(
        stream: firestore.studentsForTeacher(teacherId),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          final list = snapshot.data!;
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: list.length,
            itemBuilder: (context, i) {
              final s = list[i];
              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  title: Text(s.name),
                  subtitle: Text('${s.grade} • ${s.groupName} • ${s.phone}'),
                  trailing: PopupMenuButton<String>(
                    onSelected: (action) => _handleAction(context, action, s, teacherId),
                    itemBuilder: (_) => const [
                      PopupMenuItem(value: 'edit', child: Text('تعديل البيانات')),
                      PopupMenuItem(value: 'transfer', child: Text('نقل لمجموعة أخرى')),
                      PopupMenuItem(value: 'delete', child: Text('حذف الطالب')),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _handleAction(BuildContext context, String action, StudentModel s, String teacherId) async {
    final firestore = FirestoreService();
    switch (action) {
      case 'delete':
        final confirm = await showDialog<bool>(
          context: context,
          builder: (_) => AlertDialog(
            title: const Text('تأكيد الحذف'),
            content: Text('هل تريد حذف الطالب ${s.name}؟'),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('إلغاء')),
              TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('حذف')),
            ],
          ),
        );
        if (confirm == true) await firestore.deleteStudent(s);
        break;
      case 'transfer':
        final groups = await firestore.groupsForTeacher(teacherId).first;
        if (!context.mounted) return;
        final selected = await showModalBottomSheet<GroupModel>(
          context: context,
          builder: (_) => ListView(
            children: groups
                .map((g) => ListTile(title: Text(g.name), onTap: () => Navigator.pop(context, g)))
                .toList(),
          ),
        );
        if (selected != null) await firestore.transferStudent(s, selected);
        break;
      case 'edit':
        // TODO: فتح نموذج تعديل كامل لبيانات الطالب (اسم/هاتف/هاتف ولي الأمر)
        break;
    }
  }
}
