import 'package:cloud_firestore/cloud_firestore.dart';

/// نموذج بيانات الطالب
class StudentModel {
  final String id; // Student ID (يُستخدم كمحتوى QR)
  final String name;
  final String phone;
  final String parentPhone;
  final String teacherId;
  final String teacherName;
  final String subject;
  final String grade;
  final String groupId;
  final String groupName;
  final String gender; // "male" أو "female"
  final DateTime joinDate;
  final DateTime? lastAttendance;
  final int attendanceCount;
  final int absenceCount;

  StudentModel({
    required this.id,
    required this.name,
    required this.phone,
    required this.parentPhone,
    required this.teacherId,
    required this.teacherName,
    required this.subject,
    required this.grade,
    required this.groupId,
    required this.groupName,
    required this.gender,
    required this.joinDate,
    this.lastAttendance,
    this.attendanceCount = 0,
    this.absenceCount = 0,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'phone': phone,
      'parentPhone': parentPhone,
      'teacherId': teacherId,
      'teacherName': teacherName,
      'subject': subject,
      'grade': grade,
      'groupId': groupId,
      'groupName': groupName,
      'gender': gender,
      'joinDate': Timestamp.fromDate(joinDate),
      'lastAttendance':
          lastAttendance != null ? Timestamp.fromDate(lastAttendance!) : null,
      'attendanceCount': attendanceCount,
      'absenceCount': absenceCount,
    };
  }

  factory StudentModel.fromMap(Map<String, dynamic> map) {
    return StudentModel(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      phone: map['phone'] ?? '',
      parentPhone: map['parentPhone'] ?? '',
      teacherId: map['teacherId'] ?? '',
      teacherName: map['teacherName'] ?? '',
      subject: map['subject'] ?? '',
      grade: map['grade'] ?? '',
      groupId: map['groupId'] ?? '',
      groupName: map['groupName'] ?? '',
      gender: map['gender'] ?? 'male',
      joinDate: (map['joinDate'] as Timestamp?)?.toDate() ?? DateTime.now(),
      lastAttendance: (map['lastAttendance'] as Timestamp?)?.toDate(),
      attendanceCount: map['attendanceCount'] ?? 0,
      absenceCount: map['absenceCount'] ?? 0,
    );
  }

  StudentModel copyWith({
    String? groupId,
    String? groupName,
    int? attendanceCount,
    int? absenceCount,
    DateTime? lastAttendance,
  }) {
    return StudentModel(
      id: id,
      name: name,
      phone: phone,
      parentPhone: parentPhone,
      teacherId: teacherId,
      teacherName: teacherName,
      subject: subject,
      grade: grade,
      groupId: groupId ?? this.groupId,
      groupName: groupName ?? this.groupName,
      gender: gender,
      joinDate: joinDate,
      lastAttendance: lastAttendance ?? this.lastAttendance,
      attendanceCount: attendanceCount ?? this.attendanceCount,
      absenceCount: absenceCount ?? this.absenceCount,
    );
  }
}
