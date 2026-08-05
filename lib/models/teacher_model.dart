/// نموذج بيانات المدرس
class TeacherModel {
  final String id;
  final String name;
  final String phone;
  final String subject;
  final List<String> grades; // الصفوف الدراسية التي يدرسها
  final String role; // "teacher" أو "secretary"

  TeacherModel({
    required this.id,
    required this.name,
    required this.phone,
    required this.subject,
    required this.grades,
    this.role = 'teacher',
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'phone': phone,
      'subject': subject,
      'grades': grades,
      'role': role,
    };
  }

  factory TeacherModel.fromMap(Map<String, dynamic> map) {
    return TeacherModel(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      phone: map['phone'] ?? '',
      subject: map['subject'] ?? '',
      grades: List<String>.from(map['grades'] ?? []),
      role: map['role'] ?? 'teacher',
    );
  }
}
