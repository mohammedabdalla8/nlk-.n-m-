import 'package:cloud_firestore/cloud_firestore.dart';

/// نموذج سجل الحضور
class AttendanceModel {
  final String id;
  final String studentId;
  final String studentName;
  final String groupId;
  final DateTime date; // تاريخ الجلسة (بدون وقت، لمنع التكرار في نفس اليوم)
  final String status; // "present" أو "absent"
  final DateTime checkInTime;

  AttendanceModel({
    required this.id,
    required this.studentId,
    required this.studentName,
    required this.groupId,
    required this.date,
    required this.status,
    required this.checkInTime,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'studentId': studentId,
      'studentName': studentName,
      'groupId': groupId,
      'date': Timestamp.fromDate(date),
      'status': status,
      'checkInTime': Timestamp.fromDate(checkInTime),
    };
  }

  factory AttendanceModel.fromMap(Map<String, dynamic> map) {
    return AttendanceModel(
      id: map['id'] ?? '',
      studentId: map['studentId'] ?? '',
      studentName: map['studentName'] ?? '',
      groupId: map['groupId'] ?? '',
      date: (map['date'] as Timestamp?)?.toDate() ?? DateTime.now(),
      status: map['status'] ?? 'present',
      checkInTime:
          (map['checkInTime'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  /// مفتاح فريد لليوم (لمنع تسجيل حضور الطالب مرتين في نفس اليوم لنفس المجموعة)
  static String dailyDocId(String studentId, String groupId, DateTime date) {
    final d = '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
    return '${studentId}_${groupId}_$d';
  }
}
