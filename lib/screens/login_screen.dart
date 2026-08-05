import 'package:flutter/material.dart';
import '../utils/constants.dart';
import 'teacher/teacher_onboarding_screen.dart';
import 'student/student_registration_screen.dart';

/// شاشة تسجيل الدخول - اختيار نوع الحساب: مدرس / سكرتير / طالب
class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('تسجيل الدخول')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'اختر نوع الحساب',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 32),
            _RoleCard(
              icon: Icons.person_rounded,
              title: 'مدرس',
              subtitle: 'إدارة المجموعات والحضور والتقارير',
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const TeacherOnboardingScreen(role: 'teacher'),
                ),
              ),
            ),
            const SizedBox(height: 16),
            _RoleCard(
              icon: Icons.badge_rounded,
              title: 'سكرتير',
              subtitle: 'صلاحيات إدارية كاملة على الطلاب والمجموعات',
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const TeacherOnboardingScreen(role: 'secretary'),
                ),
              ),
            ),
            const SizedBox(height: 16),
            _RoleCard(
              icon: Icons.backpack_rounded,
              title: 'طالب',
              subtitle: 'تسجيل بياناتك والحصول على QR الخاص بك',
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const StudentRegistrationScreen()),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RoleCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _RoleCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              CircleAvatar(
                radius: 26,
                backgroundColor: AppColors.primary.withOpacity(0.1),
                child: Icon(icon, color: AppColors.primary),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Text(subtitle, style: TextStyle(color: Colors.grey[600], fontSize: 12)),
                  ],
                ),
              ),
              const Icon(Icons.arrow_back_ios_new_rounded, size: 16),
            ],
          ),
        ),
      ),
    );
  }
}
