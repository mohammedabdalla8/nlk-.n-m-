import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'providers/app_state.dart';
import 'screens/splash_screen.dart';
import 'utils/constants.dart';
// import 'firebase_options.dart'; // يُنشأ تلقائيًا عبر: flutterfire configure

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    // options: DefaultFirebaseOptions.currentPlatform,
    // ملاحظة: شغّل `flutterfire configure` لإنشاء firebase_options.dart
    // المرتبط بمشروعك الفعلي في Firebase Console.
  );
  runApp(const SmartTeacherApp());
}

class SmartTeacherApp extends StatelessWidget {
  const SmartTeacherApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => AppState(),
      child: Consumer<AppState>(
        builder: (context, appState, _) {
          return MaterialApp(
            title: 'المساعد الذكي للمدرسين',
            debugShowCheckedModeBanner: false,
            themeMode: appState.themeMode,
            locale: const Locale('ar'),
            supportedLocales: const [Locale('ar')],
            localizationsDelegates: const [
              // GlobalMaterialLocalizations.delegate,
              // GlobalWidgetsLocalizations.delegate,
              // GlobalCupertinoLocalizations.delegate,
              // أضف flutter_localizations في pubspec لتفعيل هذه الأسطر
            ],
            builder: (context, child) {
              return Directionality(
                textDirection: TextDirection.rtl,
                child: child!,
              );
            },
            theme: ThemeData(
              useMaterial3: true,
              brightness: Brightness.light,
              colorSchemeSeed: AppColors.primary,
              scaffoldBackgroundColor: AppColors.background,
              fontFamily: 'Cairo', // أضف الخط في pubspec + assets/fonts
              appBarTheme: const AppBarTheme(
                centerTitle: true,
                elevation: 0,
              ),
            ),
            darkTheme: ThemeData(
              useMaterial3: true,
              brightness: Brightness.dark,
              colorSchemeSeed: AppColors.primary,
              fontFamily: 'Cairo',
              appBarTheme: const AppBarTheme(centerTitle: true, elevation: 0),
            ),
            home: const SplashScreen(),
          );
        },
      ),
    );
  }
}
