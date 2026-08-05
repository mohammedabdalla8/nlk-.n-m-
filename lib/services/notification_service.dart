import 'package:firebase_messaging/firebase_messaging.dart';

/// خدمة الإشعارات عبر Firebase Cloud Messaging
/// ملاحظة: إرسال إشعارات فعلية عند إضافة طالب/تسجيل غياب... يتطلب
/// Cloud Function من جهة السيرفر تستمع لتغييرات Firestore وترسل عبر FCM.
/// هذه الخدمة تهيئ الاستقبال على جهاز العميل فقط.
class NotificationService {
  final FirebaseMessaging _messaging = FirebaseMessaging.instance;

  Future<void> init() async {
    await _messaging.requestPermission(alert: true, badge: true, sound: true);
    FirebaseMessaging.onMessage.listen((message) {
      // TODO: عرض إشعار محلي (flutter_local_notifications) عند استلام رسالة
      // بينما التطبيق مفتوح.
    });
  }

  Future<String?> getToken() => _messaging.getToken();

  /// الاشتراك في موضوع خاص بالمدرس (لإرسال إشعارات مستهدفة لمدرس معين)
  Future<void> subscribeToTeacherTopic(String teacherId) {
    return _messaging.subscribeToTopic('teacher_$teacherId');
  }

  Future<void> subscribeToGroupTopic(String groupId) {
    return _messaging.subscribeToTopic('group_$groupId');
  }
}
