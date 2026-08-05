import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../../models/student_model.dart';
import '../../utils/constants.dart';

/// شاشة عرض QR الخاص بالطالب - يحتوي فقط على معرف الطالب (Student ID)
class StudentQrScreen extends StatelessWidget {
  final StudentModel student;
  const StudentQrScreen({super.key, required this.student});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('كود QR الخاص بي')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(student.name, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text('${student.grade} • ${student.groupName}', style: TextStyle(color: Colors.grey[600])),
            const SizedBox(height: 32),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 20)],
              ),
              child: QrImageView(
                data: student.id, // الـ QR يحتوي على معرف الطالب فقط
                version: QrVersions.auto,
                size: 220,
                eyeStyle: const QrEyeStyle(eyeShape: QrEyeShape.square, color: AppColors.primary),
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'اعرض هذا الكود على مدرسك أو السكرتير لتسجيل حضورك',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}
