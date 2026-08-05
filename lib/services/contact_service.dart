import 'package:url_launcher/url_launcher.dart';

/// خدمة التواصل مع أولياء الأمور: اتصال، واتساب، رسالة SMS
class ContactService {
  Future<void> call(String phone) async {
    final uri = Uri(scheme: 'tel', path: phone);
    await launchUrl(uri);
  }

  Future<void> sendSms(String phone, {String message = ''}) async {
    final uri = Uri(scheme: 'sms', path: phone, queryParameters: {'body': message});
    await launchUrl(uri);
  }

  Future<void> sendWhatsApp(String phone, {String message = ''}) async {
    // يجب أن يكون الرقم بصيغة دولية بدون رموز (مثال: 20xxxxxxxxxx)
    final cleanPhone = phone.replaceAll(RegExp(r'[^0-9]'), '');
    final uri = Uri.parse('https://wa.me/$cleanPhone?text=${Uri.encodeComponent(message)}');
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }
}
