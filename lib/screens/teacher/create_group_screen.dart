import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/app_state.dart';
import '../../services/firestore_service.dart';
import '../../utils/constants.dart';

/// شاشة إضافة مجموعة جديدة
class CreateGroupScreen extends StatefulWidget {
  const CreateGroupScreen({super.key});

  @override
  State<CreateGroupScreen> createState() => _CreateGroupScreenState();
}

class _CreateGroupScreenState extends State<CreateGroupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _maxStudentsCtrl = TextEditingController(text: '20');
  String? _grade;
  String? _day;
  TimeOfDay? _start;
  TimeOfDay? _end;
  bool _loading = false;

  final _firestore = FirestoreService();

  Future<void> _pickTime(bool isStart) async {
    final picked = await showTimePicker(context: context, initialTime: TimeOfDay.now());
    if (picked != null) {
      setState(() => isStart ? _start = picked : _end = picked);
    }
  }

  String _fmt(TimeOfDay? t) => t == null ? '--:--' : t.format(context);

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate() || _grade == null || _day == null || _start == null || _end == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('يرجى استكمال جميع الحقول')),
      );
      return;
    }
    setState(() => _loading = true);
    try {
      final teacher = context.read<AppState>().currentTeacher!;
      await _firestore.createGroup(
        name: _nameCtrl.text.trim(),
        teacherId: teacher.id,
        grade: _grade!,
        subject: teacher.subject,
        day: _day!,
        startTime: _fmt(_start),
        endTime: _fmt(_end),
        maxStudents: int.tryParse(_maxStudentsCtrl.text.trim()) ?? 20,
      );
      if (!mounted) return;
      Navigator.pop(context);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('مجموعة جديدة')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            TextFormField(
              controller: _nameCtrl,
              decoration: const InputDecoration(labelText: 'اسم المجموعة', border: OutlineInputBorder()),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'مطلوب' : null,
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _grade,
              decoration: const InputDecoration(labelText: 'الصف الدراسي', border: OutlineInputBorder()),
              items: kEgyptianGrades.map((g) => DropdownMenuItem(value: g, child: Text(g))).toList(),
              onChanged: (v) => setState(() => _grade = v),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _day,
              decoration: const InputDecoration(labelText: 'يوم الأسبوع', border: OutlineInputBorder()),
              items: kWeekDays.map((d) => DropdownMenuItem(value: d, child: Text(d))).toList(),
              onChanged: (v) => setState(() => _day = v),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => _pickTime(true),
                    child: Text('وقت البداية: ${_fmt(_start)}'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => _pickTime(false),
                    child: Text('وقت النهاية: ${_fmt(_end)}'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _maxStudentsCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'الحد الأقصى للطلاب', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 32),
            FilledButton(
              onPressed: _loading ? null : _submit,
              style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(50)),
              child: _loading
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Text('إنشاء المجموعة'),
            ),
          ],
        ),
      ),
    );
  }
}
