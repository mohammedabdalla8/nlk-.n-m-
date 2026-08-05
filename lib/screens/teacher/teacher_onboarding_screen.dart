import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../models/teacher_model.dart';
import '../../services/auth_service.dart';
import '../../services/firestore_service.dart';
import '../../providers/app_state.dart';
import '../../utils/constants.dart';
import 'groups_screen.dart';

/// شاشة أول تسجيل دخول للمدرس/السكرتير: إدخال البيانات الأساسية
/// واختيار الصفوف الدراسية.
class TeacherOnboardingScreen extends StatefulWidget {
  final String role; // "teacher" أو "secretary"
  const TeacherOnboardingScreen({super.key, required this.role});

  @override
  State<TeacherOnboardingScreen> createState() => _TeacherOnboardingScreenState();
}

class _TeacherOnboardingScreenState extends State<TeacherOnboardingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _subjectCtrl = TextEditingController();
  final Set<String> _selectedGrades = {};
  bool _loading = false;

  final _auth = AuthService();
  final _firestore = FirestoreService();

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedGrades.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('يرجى اختيار صف دراسي واحد على الأقل')),
      );
      return;
    }
    setState(() => _loading = true);
    try {
      final user = await _auth.signInAnonymously();
      final id = user?.uid ?? const Uuid().v4();
      final teacher = TeacherModel(
        id: id,
        name: _nameCtrl.text.trim(),
        phone: _phoneCtrl.text.trim(),
        subject: _subjectCtrl.text.trim(),
        grades: _selectedGrades.toList(),
        role: widget.role,
      );
      await _firestore.saveTeacher(teacher);
      if (!mounted) return;
      context.read<AppState>()
        ..setAccountType(widget.role == 'teacher' ? AccountType.teacher : AccountType.secretary)
        ..setTeacher(teacher);
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const GroupsScreen()),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('حدث خطأ: $e')),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.role == 'teacher' ? 'بيانات المدرس' : 'بيانات السكرتير';
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            TextFormField(
              controller: _nameCtrl,
              decoration: const InputDecoration(labelText: 'الاسم بالكامل', border: OutlineInputBorder()),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'مطلوب' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _phoneCtrl,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(labelText: 'رقم الهاتف', border: OutlineInputBorder()),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'مطلوب' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _subjectCtrl,
              decoration: const InputDecoration(labelText: 'المادة', border: OutlineInputBorder()),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'مطلوب' : null,
            ),
            const SizedBox(height: 20),
            const Text('الصفوف الدراسية التي تدرسها', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: kEgyptianGrades.map((grade) {
                final selected = _selectedGrades.contains(grade);
                return FilterChip(
                  label: Text(grade),
                  selected: selected,
                  onSelected: (val) {
                    setState(() {
                      if (val) {
                        _selectedGrades.add(grade);
                      } else {
                        _selectedGrades.remove(grade);
                      }
                    });
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 32),
            FilledButton(
              onPressed: _loading ? null : _submit,
              style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(50)),
              child: _loading
                  ? const SizedBox(
                      width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : const Text('متابعة'),
            ),
          ],
        ),
      ),
    );
  }
}
