import 'package:flutter/material.dart';
import '../../models/group_model.dart';
import '../../models/student_model.dart';
import '../../services/firestore_service.dart';
import '../../services/contact_service.dart';
import '../../services/report_service.dart';
import '../../utils/constants.dart';

/// شاشة الغياب: تقارن بين كل طلاب المجموعة ومن حضر اليوم،
/// وتعرض قائمة الغائبين مع إمكانية التواصل مع أولياء الأمور والتصدير.
class AbsenceListScreen extends StatefulWidget {
  final GroupModel group;
  const AbsenceListScreen({super.key, required this.group});

  @override
  State<AbsenceListScreen> createState() => _AbsenceListScreenState();
}

class _AbsenceListScreenState extends State<AbsenceListScreen> {
  final _firestore = FirestoreService();
  final _contact = ContactService();
  final _report = ReportService();
  List<StudentModel>? _absentees;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final list = await _firestore.computeAbsentees(widget.group.id);
    if (mounted) setState(() {
      _absentees = list;
      _loading = false;
    });
  }

  Future<void> _export(bool asPdf) async {
    if (_absentees == null) return;
    final title = 'كشف_غياب_${widget.group.name}';
    if (asPdf) {
      final file = await _report.exportStudentsPdf(title: title, students: _absentees!);
      await _report.printOrShare(file);
    } else {
      await _report.exportStudentsExcel(title: title, students: _absentees!);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم حفظ ملف Excel')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('قائمة الغياب'),
        actions: [
          PopupMenuButton<String>(
            onSelected: (v) => _export(v == 'pdf'),
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'pdf', child: Text('تصدير PDF')),
              PopupMenuItem(value: 'excel', child: Text('تصدير Excel')),
            ],
            icon: const Icon(Icons.ios_share_rounded),
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : (_absentees!.isEmpty
              ? const Center(child: Text('لا يوجد غياب اليوم 🎉'))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _absentees!.length,
                  itemBuilder: (context, i) {
                    final s = _absentees![i];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(s.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                            Text('${s.grade} • ${s.groupName}', style: TextStyle(color: Colors.grey[600], fontSize: 12)),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                _ActionBtn(
                                  icon: Icons.call_rounded,
                                  color: AppColors.success,
                                  onTap: () => _contact.call(s.parentPhone),
                                ),
                                const SizedBox(width: 8),
                                _ActionBtn(
                                  icon: Icons.chat_rounded,
                                  color: const Color(0xFF25D366),
                                  onTap: () => _contact.sendWhatsApp(
                                    s.parentPhone,
                                    message: 'نود إحاطتكم بغياب الطالب ${s.name} عن حصة اليوم.',
                                  ),
                                ),
                                const SizedBox(width: 8),
                                _ActionBtn(
                                  icon: Icons.sms_rounded,
                                  color: AppColors.primary,
                                  onTap: () => _contact.sendSms(
                                    s.parentPhone,
                                    message: 'نود إحاطتكم بغياب الطالب ${s.name} عن حصة اليوم.',
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                )),
    );
  }
}

class _ActionBtn extends StatelessWidget {
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  const _ActionBtn({required this.icon, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
        child: Icon(icon, color: color, size: 20),
      ),
    );
  }
}
