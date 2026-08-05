import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';
import '../models/teacher_model.dart';
import '../models/group_model.dart';
import '../models/student_model.dart';
import '../models/attendance_model.dart';

/// خدمة مركزية للتعامل مع Cloud Firestore
/// تحتوي كل عمليات القراءة/الكتابة الخاصة بالمدرسين، السكرتارية،
/// المجموعات، الطلاب، والحضور والغياب.
class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final _uuid = const Uuid();

  CollectionReference get teachers => _db.collection('teachers');
  CollectionReference get secretaries => _db.collection('secretaries');
  CollectionReference get students => _db.collection('students');
  CollectionReference get groups => _db.collection('groups');
  CollectionReference get attendance => _db.collection('attendance');

  // ---------------- Teachers ----------------

  Future<void> saveTeacher(TeacherModel teacher) async {
    await teachers.doc(teacher.id).set(teacher.toMap());
  }

  Future<TeacherModel?> getTeacher(String id) async {
    final doc = await teachers.doc(id).get();
    if (!doc.exists) return null;
    return TeacherModel.fromMap(doc.data() as Map<String, dynamic>);
  }

  Stream<List<TeacherModel>> allTeachers() {
    return teachers.snapshots().map((snap) =>
        snap.docs.map((d) => TeacherModel.fromMap(d.data() as Map<String, dynamic>)).toList());
  }

  // ---------------- Groups ----------------

  Future<GroupModel> createGroup({
    required String name,
    required String teacherId,
    required String grade,
    required String subject,
    required String day,
    required String startTime,
    required String endTime,
    required int maxStudents,
  }) async {
    final id = _uuid.v4();
    final group = GroupModel(
      id: id,
      name: name,
      teacherId: teacherId,
      grade: grade,
      subject: subject,
      day: day,
      startTime: startTime,
      endTime: endTime,
      maxStudents: maxStudents,
    );
    await groups.doc(id).set(group.toMap());
    return group;
  }

  Stream<List<GroupModel>> groupsForTeacher(String teacherId) {
    return groups
        .where('teacherId', isEqualTo: teacherId)
        .snapshots()
        .map((snap) =>
            snap.docs.map((d) => GroupModel.fromMap(d.data() as Map<String, dynamic>)).toList());
  }

  Future<GroupModel?> getGroup(String groupId) async {
    final doc = await groups.doc(groupId).get();
    if (!doc.exists) return null;
    return GroupModel.fromMap(doc.data() as Map<String, dynamic>);
  }

  Future<void> updateGroup(GroupModel group) async {
    await groups.doc(group.id).update(group.toMap());
  }

  Future<void> deleteGroup(String groupId) async {
    await groups.doc(groupId).delete();
  }

  Future<void> _adjustGroupCounts(String groupId, {int boysDelta = 0, int girlsDelta = 0}) async {
    await _db.runTransaction((tx) async {
      final ref = groups.doc(groupId);
      final snap = await tx.get(ref);
      if (!snap.exists) return;
      final g = GroupModel.fromMap(snap.data() as Map<String, dynamic>);
      tx.update(ref, {
        'boysCount': (g.boysCount + boysDelta).clamp(0, 1 << 30),
        'girlsCount': (g.girlsCount + girlsDelta).clamp(0, 1 << 30),
      });
    });
  }

  // ---------------- Students ----------------

  /// إنشاء طالب جديد وربطه بمجموعة - يتم استدعاؤها من شاشة تسجيل الطالب
  /// أو تلقائيًا عند مسح QR غير معروف أثناء الحضور.
  Future<StudentModel> createStudent({
    required String name,
    required String phone,
    required String parentPhone,
    required String teacherId,
    required String teacherName,
    required String subject,
    required String grade,
    required String groupId,
    required String groupName,
    required String gender,
  }) async {
    final id = _uuid.v4();
    final student = StudentModel(
      id: id,
      name: name,
      phone: phone,
      parentPhone: parentPhone,
      teacherId: teacherId,
      teacherName: teacherName,
      subject: subject,
      grade: grade,
      groupId: groupId,
      groupName: groupName,
      gender: gender,
      joinDate: DateTime.now(),
    );
    await students.doc(id).set(student.toMap());
    await _adjustGroupCounts(groupId,
        boysDelta: gender == 'male' ? 1 : 0, girlsDelta: gender == 'female' ? 1 : 0);
    return student;
  }

  Future<StudentModel?> getStudent(String id) async {
    final doc = await students.doc(id).get();
    if (!doc.exists) return null;
    return StudentModel.fromMap(doc.data() as Map<String, dynamic>);
  }

  Stream<List<StudentModel>> studentsForGroup(String groupId) {
    return students
        .where('groupId', isEqualTo: groupId)
        .snapshots()
        .map((snap) =>
            snap.docs.map((d) => StudentModel.fromMap(d.data() as Map<String, dynamic>)).toList());
  }

  Stream<List<StudentModel>> studentsForTeacher(String teacherId) {
    return students
        .where('teacherId', isEqualTo: teacherId)
        .snapshots()
        .map((snap) =>
            snap.docs.map((d) => StudentModel.fromMap(d.data() as Map<String, dynamic>)).toList());
  }

  Future<void> updateStudent(StudentModel student) async {
    await students.doc(student.id).update(student.toMap());
  }

  Future<void> deleteStudent(StudentModel student) async {
    await students.doc(student.id).delete();
    await _adjustGroupCounts(student.groupId,
        boysDelta: student.gender == 'male' ? -1 : 0,
        girlsDelta: student.gender == 'female' ? -1 : 0);
  }

  /// نقل طالب إلى مجموعة أخرى (صلاحية السكرتير)
  Future<void> transferStudent(StudentModel student, GroupModel newGroup) async {
    await _adjustGroupCounts(student.groupId,
        boysDelta: student.gender == 'male' ? -1 : 0,
        girlsDelta: student.gender == 'female' ? -1 : 0);
    await _adjustGroupCounts(newGroup.id,
        boysDelta: student.gender == 'male' ? 1 : 0,
        girlsDelta: student.gender == 'female' ? 1 : 0);
    await students.doc(student.id).update({
      'groupId': newGroup.id,
      'groupName': newGroup.name,
    });
  }

  /// بحث سريع بالاسم/الهاتف/هاتف ولي الأمر/المجموعة/الصف
  Future<List<StudentModel>> searchStudents(String teacherId, String query) async {
    final snap = await students.where('teacherId', isEqualTo: teacherId).get();
    final all = snap.docs
        .map((d) => StudentModel.fromMap(d.data() as Map<String, dynamic>))
        .toList();
    final q = query.trim();
    if (q.isEmpty) return all;
    return all.where((s) {
      return s.name.contains(q) ||
          s.phone.contains(q) ||
          s.parentPhone.contains(q) ||
          s.groupName.contains(q) ||
          s.grade.contains(q);
    }).toList();
  }

  // ---------------- Attendance ----------------

  /// تسجيل حضور طالب لمجموعة في تاريخ اليوم.
  /// يمنع التسجيل المكرر بالاعتماد على معرف مستند يومي فريد.
  /// يرجع true إذا تم التسجيل بنجاح، false إذا كان مسجلًا بالفعل.
  Future<bool> markAttendance({
    required StudentModel student,
    required String groupId,
  }) async {
    final today = DateTime.now();
    final docId = AttendanceModel.dailyDocId(student.id, groupId, today);
    final ref = attendance.doc(docId);
    final existing = await ref.get();
    if (existing.exists) {
      return false; // تم تسجيل الحضور مسبقًا اليوم
    }
    final record = AttendanceModel(
      id: docId,
      studentId: student.id,
      studentName: student.name,
      groupId: groupId,
      date: DateTime(today.year, today.month, today.day),
      status: 'present',
      checkInTime: today,
    );
    await ref.set(record.toMap());
    await students.doc(student.id).update({
      'attendanceCount': FieldValue.increment(1),
      'lastAttendance': Timestamp.fromDate(today),
    });
    return true;
  }

  /// جلب سجل حضور اليوم لمجموعة معينة
  Future<List<AttendanceModel>> todayAttendanceForGroup(String groupId) async {
    final today = DateTime.now();
    final start = DateTime(today.year, today.month, today.day);
    final snap = await attendance
        .where('groupId', isEqualTo: groupId)
        .where('date', isEqualTo: Timestamp.fromDate(start))
        .get();
    return snap.docs
        .map((d) => AttendanceModel.fromMap(d.data() as Map<String, dynamic>))
        .toList();
  }

  /// حساب قائمة الغياب: كل طلاب المجموعة الذين لم يسجلوا حضورًا اليوم
  Future<List<StudentModel>> computeAbsentees(String groupId) async {
    final allStudents = await students.where('groupId', isEqualTo: groupId).get();
    final presentToday = await todayAttendanceForGroup(groupId);
    final presentIds = presentToday.map((a) => a.studentId).toSet();
    final absentees = allStudents.docs
        .map((d) => StudentModel.fromMap(d.data() as Map<String, dynamic>))
        .where((s) => !presentIds.contains(s.id))
        .toList();

    // تحديث عداد الغياب لكل طالب غائب (مرة واحدة يوميًا - يُستدعى من زر "إنهاء الحضور")
    for (final s in absentees) {
      await this.students.doc(s.id).update({'absenceCount': FieldValue.increment(1)});
    }
    return absentees;
  }
}
