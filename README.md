# المساعد الذكي للمدرسين — Smart Teacher Assistant

تطبيق Flutter + Firebase لإدارة المجموعات التعليمية والحضور والغياب عبر QR Code،
بواجهة عربية كاملة (RTL) وMaterial 3 مع دعم الوضع الليلي.

## هيكل المشروع

```
lib/
  main.dart                        نقطة الدخول + الثيم + التوجيه
  models/                          نماذج البيانات (Teacher, Group, Student, Attendance)
  services/                        الاتصال بـ Firebase (Auth, Firestore, تقارير، إشعارات، تواصل)
  providers/                       إدارة الحالة (AppState عبر Provider)
  screens/
    splash_screen.dart
    login_screen.dart              اختيار نوع الحساب: مدرس / سكرتير / طالب
    teacher/                       شاشات المدرس والسكرتير (مجموعات، حضور، غياب، إحصائيات، بحث)
    secretary/                     شاشات إضافية خاصة بصلاحيات السكرتير
    student/                       تسجيل بيانات الطالب وعرض QR الخاص به
  utils/constants.dart             الصفوف الدراسية، الألوان، الثوابت العامة
firestore.rules                    قواعد أمان Firestore الأساسية
```

## خطوات التشغيل

1. **تثبيت الاعتماديات**
   ```bash
   flutter pub get
   ```

2. **ربط المشروع بـ Firebase الخاص بك**
   ```bash
   dart pub global activate flutterfire_cli
   flutterfire configure
   ```
   هذا الأمر ينشئ ملف `lib/firebase_options.dart` تلقائيًا. بعد إنشائه،
   فعّل الاستيراد والسطر `options:` في `lib/main.dart` (موجودان كتعليق جاهز).

3. **تفعيل خدمات Firebase من الـ Console**
   - Authentication → تفعيل "Anonymous" (وPhone إن أردت OTP لاحقًا)
   - Cloud Firestore → إنشاء قاعدة بيانات، ثم نشر `firestore.rules`:
     ```bash
     firebase deploy --only firestore:rules
     ```
   - Storage → تفعيل (لتخزين صور اختيارية للطلاب مستقبلًا)
   - Cloud Messaging → تفعيل لإرسال الإشعارات

4. **دعم اللغة العربية الكامل (اختياري لكن موصى به)**
   أضف في `pubspec.yaml`:
   ```yaml
   dependencies:
     flutter_localizations:
       sdk: flutter
   ```
   ثم فعّل الأسطر المعلّقة في `localizationsDelegates` داخل `main.dart`.

5. **تشغيل التطبيق**
   ```bash
   flutter run
   ```

## الإشعارات التلقائية (الطالب الجديد / الغياب / اقتراب موعد المجموعة)

هذه الإشعارات تتطلب منطق خلفي (Cloud Functions) يستمع لتغييرات Firestore
ويرسل عبر FCM إلى موضوع `teacher_{teacherId}` أو `group_{groupId}`
(تم تجهيز الاشتراك في هذه المواضيع من جهة العميل في `notification_service.dart`).
مثال بسيط لدالة Cloud Function عند إضافة طالب جديد:

```js
exports.onNewStudent = functions.firestore
  .document('students/{studentId}')
  .onCreate(async (snap) => {
    const student = snap.data();
    await admin.messaging().send({
      topic: `teacher_${student.teacherId}`,
      notification: {
        title: 'طالب جديد',
        body: `تم تسجيل الطالب ${student.name} في مجموعة ${student.groupName}`,
      },
    });
  });
```

## ملاحظات مهمة

- الخط المستخدم في الثيم هو `Cairo` — أضف ملفات الخط في `assets/fonts` واذكرها
  في `pubspec.yaml` (أو استبدله بخط آخر يدعم العربية).
- ربط بيانات الطالب بمجموعة حقيقية (`groupId`) عند التسجيل الذاتي يتم لاحقًا
  من طرف المدرس/السكرتير، أو يمكن تطويره لاحقًا بشاشة اختيار مجموعة مباشرة
  من قائمة مجموعات المدرس الفعلية بدلاً من إدخال الاسم يدويًا.
- شاشة "تعديل بيانات الطالب" الكاملة (خاصة السكرتير) بها TODO بسيط
  قابل للاستكمال بنفس نمط شاشة تسجيل الطالب.
- التطبيق يستخدم Provider لإدارة الحالة كما طُلب؛ يمكن استبداله بـ Riverpod
  بنفس البنية دون تغيير طبقة الخدمات (services).
