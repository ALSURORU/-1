
import 'package:flutter/foundation.dart';

/// إعدادات الاتصال بالخادم.
class AppConfig {
  // عنوان API المنشور على MonsterASP.
  static const String _defaultBaseUrl =
      'https://museum-in-pocket.tryasp.net';

  static String get apiBaseUrl => const String.fromEnvironment(
        'API_BASE_URL',
        defaultValue: _defaultBaseUrl,
      );

  static bool get isDebug => kDebugMode;
}
