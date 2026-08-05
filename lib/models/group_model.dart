/// نموذج بيانات المجموعة
class GroupModel {
  final String id;
  final String name;
  final String teacherId;
  final String grade;
  final String subject;
  final String day; // يوم الأسبوع
  final String startTime;
  final String endTime;
  final int maxStudents;
  final int boysCount;
  final int girlsCount;

  GroupModel({
    required this.id,
    required this.name,
    required this.teacherId,
    required this.grade,
    required this.subject,
    required this.day,
    required this.startTime,
    required this.endTime,
    required this.maxStudents,
    this.boysCount = 0,
    this.girlsCount = 0,
  });

  int get totalStudents => boysCount + girlsCount;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'teacherId': teacherId,
      'grade': grade,
      'subject': subject,
      'day': day,
      'startTime': startTime,
      'endTime': endTime,
      'maxStudents': maxStudents,
      'boysCount': boysCount,
      'girlsCount': girlsCount,
    };
  }

  factory GroupModel.fromMap(Map<String, dynamic> map) {
    return GroupModel(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      teacherId: map['teacherId'] ?? '',
      grade: map['grade'] ?? '',
      subject: map['subject'] ?? '',
      day: map['day'] ?? '',
      startTime: map['startTime'] ?? '',
      endTime: map['endTime'] ?? '',
      maxStudents: map['maxStudents'] ?? 0,
      boysCount: map['boysCount'] ?? 0,
      girlsCount: map['girlsCount'] ?? 0,
    );
  }

  GroupModel copyWith({int? boysCount, int? girlsCount}) {
    return GroupModel(
      id: id,
      name: name,
      teacherId: teacherId,
      grade: grade,
      subject: subject,
      day: day,
      startTime: startTime,
      endTime: endTime,
      maxStudents: maxStudents,
      boysCount: boysCount ?? this.boysCount,
      girlsCount: girlsCount ?? this.girlsCount,
    );
  }
}
