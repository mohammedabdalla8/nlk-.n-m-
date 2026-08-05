import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../../models/group_model.dart';
import '../../models/student_model.dart';
import '../../services/firestore_service.dart';
import '../../utils/constants.dart';

/// شاشة مسح QR لتسجيل حضور الطلاب.
/// - إذا كان الطالب موجودًا: يسجَّل حضوره (مع منع التكرار).
/// - إذا كان QR جديدًا (غير معروف): يفتح نموذج سريع لإضافة الطالب تلقائيًا
///   لقاعدة بيانات هذه المجموعة، ثم يسجَّل حضوره فورًا.
class QrScannerScreen extends StatefulWidget {
  final GroupModel group;
  const QrScannerScreen({super.key, required this.group});

  @override
  State<QrScannerScreen> createState() => _QrScannerScreenState();
}

class _QrScannerScreenState extends State<QrScannerScreen> {
  final _firestore = FirestoreService();
  bool _processing = false;
  String? _lastMessage;
  Color _messageColor = AppColors.success;

  Future<void> _handleCode(String code) async {
    if (_processing) return;
    setState(() => _processing = true);
    try {
      final studentId = code.trim();
      final existing = await _firestore.getStudent(studentId);

      if (existing != null) {
        final marked = await _firestore.markAttendance(student: existing, groupId: widget.group.id);
        _showMessage(
          marked ? 'تم تسجيل حضور: ${existing.name}' : '${existing.name} مسجل حضوره بالفعل اليوم',
          marked ? AppColors.success : AppColors.warning,
        );
      } else {
        // طالب جديد غير مسجل - نفتح نموذج إضافة سريع
        if (!mounted) return;
        final added = await showModalBottomSheet<bool>(
          context: context,
          isScrollControlled: true,
          builder: (_) => _NewStudentSheet(group: widget.group, scannedId: studentId),
        );
        if (added == true) {
          _showMessage('تم إضافة الطالب وتسجيل حضوره', AppColors.success);
        }
      }
    } catch (e) {
      _showMessage('حدث خطأ أثناء المعالجة', AppColors.danger);
    } finally {
      // تأخير بسيط لمنع مسح نفس الكود عدة مرات متتالية
      await Future.delayed(const Duration(seconds: 2));
      if (mounted) setState(() => _processing = false);
    }
  }

  void _showMessage(String msg, Color color) {
    setState(() {
      _lastMessage = msg;
      _messageColor = color;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('مسح QR - ${widget.group.name}')),
      body: Stack(
        children: [
          MobileScanner(
            onDetect: (capture) {
              final barcodes = capture.barcodes;
              if (barcodes.isNotEmpty && barcodes.first.rawValue != null) {
                _handleCode(barcodes.first.rawValue!);
              }
            },
          ),
          if (_lastMessage != null)
            Positioned(
              bottom: 24,
              left: 16,
              right: 16,
              child: Material(
                borderRadius: BorderRadius.circular(12),
                color: _messageColor,
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Text(
                    _lastMessage!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ),
          if (_processing)
            const Positioned(
              top: 16,
              right: 16,
              child: CircularProgressIndicator(),
            ),
        ],
      ),
    );
  }
}

class _NewStudentSheet extends StatefulWidget {
  final GroupModel group;
  final String scannedId;
  const _NewStudentSheet({required this.group, required this.scannedId});

  @override
  State<_NewStudentSheet> createState() => _NewStudentSheetState();
}

class _NewStudentSheetState extends State<_NewStudentSheet> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _parentPhoneCtrl = TextEditingController();
  String _gender = 'male';
  bool _loading = false;
  final _firestore = FirestoreService();

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      final teacher = await _firestore.getTeacher(widget.group.teacherId);
      final student = StudentModel(
        id: widget.scannedId,
        name: _nameCtrl.text.trim(),
        phone: _phoneCtrl.text.trim(),
        parentPhone: _parentPhoneCtrl.text.trim(),
        teacherId: widget.group.teacherId,
        teacherName: teacher?.name ?? '',
        subject: widget.group.subject,
        grade: widget.group.grade,
        groupId: widget.group.id,
        groupName: widget.group.name,
        gender: _gender,
        joinDate: DateTime.now(),
      );
      // استخدام معرف QR الممسوح كمعرف الطالب مباشرة
      await _firestore.students.doc(student.id).set(student.toMap());
      await _firestore.markAttendance(student: student, groupId: widget.group.id);
      if (mounted) Navigator.pop(context, true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 20, right: 20, top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('طالب جديد - استكمال البيانات', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 12),
            TextFormField(
              controller: _nameCtrl,
              decoration: const InputDecoration(labelText: 'اسم الطالب', border: OutlineInputBorder()),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'مطلوب' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _phoneCtrl,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(labelText: 'رقم هاتف الطالب', border: OutlineInputBorder()),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'مطلوب' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _parentPhoneCtrl,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(labelText: 'رقم هاتف ولي الأمر', border: OutlineInputBorder()),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'مطلوب' : null,
            ),
            const SizedBox(height: 12),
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
            const SizedBox(height: 8),
            FilledButton(
              onPressed: _loading ? null : _save,
              style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(50)),
              child: _loading
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Text('حفظ وتسجيل الحضور'),
            ),
          ],
        ),
      ),
    );
  }
}
