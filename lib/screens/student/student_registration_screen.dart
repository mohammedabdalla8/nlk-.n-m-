import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../../models/student_model.dart';
import '../../services/auth_service.dart';
import '../../services/firestore_service.dart';
import '../../utils/constants.dart';
import 'student_qr_screen.dart';

/// شاشة تسجيل بيانات الطالب - عند الحفظ يتم إنشاء QR Code خاص به تلقائيًا
class StudentRegistrationScreen extends StatefulWidget {
  const StudentRegistrationScreen({super.key});

  @override
  State<StudentRegistrationScreen> createState() => _StudentRegistrationScreenState();
}

class _StudentRegistrationScreenState extends State<StudentRegistrationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _parentPhoneCtrl = TextEditingController();
  final _teacherNameCtrl = TextEditingController();
  final _teacherPhoneCtrl = TextEditingController();
  final _subjectCtrl = TextEditingController();
  final _groupNameCtrl = TextEditingController();
  final _groupTimeCtrl = TextEditingController();
  String? _grade;
  String _gender = 'male';
  bool _loading = false;

  final _auth = AuthService();
  final _firestore = FirestoreService();

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate() || _grade == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('يرجى استكمال جميع الحقول')),
      );
      return;
    }
    setState(() => _loading = true);
    try {
      final user = await _auth.signInAnonymously();
      final id = user?.uid ?? const Uuid().v4();
      final student = StudentModel(
        id: id,
        name: _nameCtrl.text.trim(),
        phone: _phoneCtrl.text.trim(),
        parentPhone: _parentPhoneCtrl.text.trim(),
        teacherId: '', // يُربط لاحقًا يدويًا من المدرس/السكرتير عند أول مسح أو من لوحة الإدارة
        teacherName: _teacherNameCtrl.text.trim(),
        subject: _subjectCtrl.text.trim(),
        grade: _grade!,
        groupId: '',
        groupName: _groupNameCtrl.text.trim(),
        gender: _gender,
        joinDate: DateTime.now(),
      );
      await _firestore.students.doc(student.id).set(student.toMap());
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => StudentQrScreen(student: student)),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('تسجيل بيانات الطالب')),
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
            const SizedBox(height: 14),
            TextFormField(
              controller: _phoneCtrl,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(labelText: 'رقم الهاتف', border: OutlineInputBorder()),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'مطلوب' : null,
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _parentPhoneCtrl,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(labelText: 'رقم هاتف ولي الأمر', border: OutlineInputBorder()),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'مطلوب' : null,
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _teacherNameCtrl,
              decoration: const InputDecoration(labelText: 'اسم المدرس', border: OutlineInputBorder()),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'مطلوب' : null,
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _teacherPhoneCtrl,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(labelText: 'رقم هاتف المدرس', border: OutlineInputBorder()),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'مطلوب' : null,
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _subjectCtrl,
              decoration: const InputDecoration(labelText: 'المادة', border: OutlineInputBorder()),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'مطلوب' : null,
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
              value: _grade,
              decoration: const InputDecoration(labelText: 'الصف الدراسي', border: OutlineInputBorder()),
              items: kEgyptianGrades.map((g) => DropdownMenuItem(value: g, child: Text(g))).toList(),
              onChanged: (v) => setState(() => _grade = v),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _groupNameCtrl,
              decoration: const InputDecoration(labelText: 'اسم المجموعة', border: OutlineInputBorder()),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'مطلوب' : null,
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _groupTimeCtrl,
              decoration: const InputDecoration(labelText: 'موعد المجموعة', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: RadioListTile<String>(
                    title: const Text('طالب'),
                    value: 'male',
                    groupValue: _gender,
                    onChanged: (v) => setState(() => _gender = v!),
                  ),
                ),
                Expanded(
                  child: RadioListTile<String>(
                    title: const Text('طالبة'),
                    value: 'female',
                    groupValue: _gender,
                    onChanged: (v) => setState(() => _gender = v!),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _loading ? null : _submit,
              style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(50)),
              child: _loading
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : const Text('حفظ وإنشاء QR الخاص بي'),
            ),
          ],
        ),
      ),
    );
  }
}
