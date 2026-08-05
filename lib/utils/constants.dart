import 'package:flutter/material.dart';

/// الصفوف الدراسية المصرية
const List<String> kEgyptianGrades = [
  'الصف الأول الإعدادي',
  'الصف الثاني الإعدادي',
  'الصف الثالث الإعدادي',
  'الصف الأول الثانوي',
  'الصف الثاني الثانوي',
  'الصف الثالث الثانوي',
];

/// أيام الأسبوع
const List<String> kWeekDays = [
  'السبت',
  'الأحد',
  'الاثنين',
  'الثلاثاء',
  'الأربعاء',
  'الخميس',
  'الجمعة',
];

/// ألوان التطبيق الأساسية
class AppColors {
  static const Color primary = Color(0xFF2E6BE6);
  static const Color primaryDark = Color(0xFF1A4FC4);
  static const Color secondary = Color(0xFF15B392);
  static const Color danger = Color(0xFFE64545);
  static const Color warning = Color(0xFFF2A93B);
  static const Color success = Color(0xFF2FBF71);
  static const Color background = Color(0xFFF5F7FB);
}

/// أنواع الحسابات
enum AccountType { teacher, secretary, student }

/// مفاتيح SharedPreferences
class PrefsKeys {
  static const String userRole = 'user_role';
  static const String userId = 'user_id';
  static const String isOnboarded = 'is_onboarded';
}
