import 'package:firebase_auth/firebase_auth.dart';

/// خدمة المصادقة - تدير تسجيل الدخول والخروج لجميع أنواع الحسابات
/// نستخدم تسجيل دخول مجهول (Anonymous) مرتبط برقم الهاتف كمعرف فريد،
/// ثم نربط بيانات الحساب في Firestore بمعرف المستخدم (uid).
/// يمكن استبدال هذا لاحقًا بمصادقة رقم الهاتف (Phone Auth) عبر OTP.
class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  User? get currentUser => _auth.currentUser;
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  /// تسجيل دخول مجهول - يُستخدم لإنشاء uid فريد لكل مستخدم جديد
  Future<User?> signInAnonymously() async {
    final credential = await _auth.signInAnonymously();
    return credential.user;
  }

  /// تسجيل دخول عبر البريد وكلمة المرور (للسكرتير/الإدارة إن رغبت لاحقًا)
  Future<User?> signInWithEmail(String email, String password) async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    return credential.user;
  }

  /// بدء التحقق برقم الهاتف عبر OTP (Firebase Phone Auth)
  Future<void> verifyPhoneNumber({
    required String phoneNumber,
    required void Function(String verificationId) onCodeSent,
    required void Function(FirebaseAuthException e) onFailed,
    required void Function(User user) onAutoVerified,
  }) async {
    await _auth.verifyPhoneNumber(
      phoneNumber: phoneNumber,
      verificationCompleted: (credential) async {
        final result = await _auth.signInWithCredential(credential);
        if (result.user != null) onAutoVerified(result.user!);
      },
      verificationFailed: onFailed,
      codeSent: (verificationId, resendToken) => onCodeSent(verificationId),
      codeAutoRetrievalTimeout: (_) {},
    );
  }

  Future<User?> confirmOtp(String verificationId, String smsCode) async {
    final credential = PhoneAuthProvider.credential(
      verificationId: verificationId,
      smsCode: smsCode,
    );
    final result = await _auth.signInWithCredential(credential);
    return result.user;
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }
}
