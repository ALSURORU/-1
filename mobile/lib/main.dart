import 'package:flutter/material.dart';
import 'screens/app_screens.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // لا نهيّئ Firebase قبل إضافة إعدادات FlutterFire الخاصة بمشروعك.
  runApp(const MuseumApp());
}

/// نقطة دخول التطبيق وإعداد العربية واتجاه RTL والثيم العام.
class MuseumApp extends StatelessWidget {
  const MuseumApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'متحف في جيبك',
        debugShowCheckedModeBanner: false,
        locale: const Locale('ar'),
        supportedLocales: const [Locale('ar'), Locale('en')],
        theme: ThemeData(
          useMaterial3: true,
          fontFamily: 'Cairo',
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFFB58A45),
            brightness: Brightness.light,
            surface: const Color(0xFFFFFCF5),
          ),
          scaffoldBackgroundColor: const Color(0xFFFFFCF5),
          appBarTheme: const AppBarTheme(centerTitle: true),
        ),
        builder: (context, child) => Directionality(
          textDirection: TextDirection.rtl,
          child: child ?? const SizedBox.shrink(),
        ),
        home: const SplashScreen(),
      );
}
