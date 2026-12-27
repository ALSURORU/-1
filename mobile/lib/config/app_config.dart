import 'package:flutter/foundation.dart';

/// إعدادات الاتصال بالخادم. غيّر العنوان حسب الجهاز الذي يشغّل التطبيق.
class AppConfig {
  // Android Emulator: 10.0.2.2 يوجّه إلى localhost في Windows.
  // هاتف فعلي: استخدم IPv4 للحاسوب مثل http://192.168.1.5:5000.
  // Web/Windows: استخدم http://localhost:5000 عند التشغيل محليًا.
  static const String _defaultBaseUrl = 'http://10.0.2.2:5000';

  static String get apiBaseUrl => const String.fromEnvironment(
        'API_BASE_URL',
        defaultValue: _defaultBaseUrl,
      );

  static bool get isDebug => kDebugMode;
}
