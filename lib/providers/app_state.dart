import 'package:flutter/material.dart';
import '../models/teacher_model.dart';
import '../models/student_model.dart';
import '../utils/constants.dart';

/// حالة التطبيق العامة: نوع الحساب الحالي، بيانات المستخدم، والوضع الليلي
class AppState extends ChangeNotifier {
  AccountType? accountType;
  TeacherModel? currentTeacher; // يُستخدم أيضًا لحساب السكرتير (نفس النموذج، role مختلف)
  StudentModel? currentStudent;
  ThemeMode themeMode = ThemeMode.system;

  void setAccountType(AccountType type) {
    accountType = type;
    notifyListeners();
  }

  void setTeacher(TeacherModel teacher) {
    currentTeacher = teacher;
    notifyListeners();
  }

  void setStudent(StudentModel student) {
    currentStudent = student;
    notifyListeners();
  }

  void toggleTheme() {
    themeMode = themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    notifyListeners();
  }

  void signOut() {
    accountType = null;
    currentTeacher = null;
    currentStudent = null;
    notifyListeners();
  }
}
