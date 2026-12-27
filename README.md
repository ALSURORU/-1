# متحف في جيبك — Museum in Your Pocket

مشروع جامعي مبدئي يتكون من تطبيق Flutter عربي وخادم ASP.NET Core Web API يتصل بمجموعة The Metropolitan Museum of Art.

> الحالة: تم إنشاء الهيكل والوظائف الأساسية للاتصال بالبحث وتفاصيل القطع والأقسام. لم يتم البناء أو الاختبار في بيئة Windows الخاصة بالمستخدم. Firebase غير مربوط بعد، وبعض الشاشات التعليمية/الشخصية واجهات تأسيسية وليست ميزات مكتملة.

## المتطلبات
- Windows 10/11.
- Flutter SDK وDart، مع إضافتهما إلى PATH.
- .NET 10 SDK (المشروع يستهدف `net10.0`).
- VS Code مع إضافتي Flutter وDart، وإضافة C# Dev Kit أو C#.
- Android Studio وAndroid SDK ومحاكي Android عند اختبار Android.

تحقق من الأدوات في PowerShell (يمكنك تشغيل سكريبت الفحص المرفق):

```powershell
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
.\scripts\check_environment.ps1
```

أو تحقق يدويًا:

```powershell
flutter --version
dart --version
flutter doctor -v
dotnet --info
adb version
```

## فتح المشروع
1. فك ضغط المشروع.
2. افتح مجلد `MuseumInYourPocket` كاملًا في VS Code عبر **File > Open Folder**.
3. افتح Terminal جديدًا واختر PowerShell.

## تشغيل Backend
من جذر المشروع:

```powershell
dotnet restore .\backend\MuseumApi\MuseumApi.csproj
dotnet build .\backend\MuseumApi\MuseumApi.csproj
dotnet test .\backend\MuseumApi.Tests\MuseumApi.Tests.csproj
dotnet run --project .\backend\MuseumApi\MuseumApi.csproj
```

الخادم يستمع على `http://localhost:5000`. واجهة Swagger متاحة في بيئة Development على `http://localhost:5000/swagger`.
اختبر:

```powershell
Invoke-RestMethod http://localhost:5000/api/health
Invoke-RestMethod "http://localhost:5000/api/categories"
Invoke-RestMethod "http://localhost:5000/api/artworks/search?query=sunflowers&limit=5"
```

المسارات: `GET /api/health`، `GET /api/categories`، `GET /api/artworks/search?query=...&offset=0&limit=20`، `GET /api/artworks/{id}`.

## تشغيل Flutter

مجلد Android الأصلي غير مولّد داخل النسخة التأسيسية. أنشئ ملفات المنصة مرة واحدة أولًا، من جذر المشروع:

```powershell
Set-Location .\mobile
flutter create . --platforms=android
```

ثم شغّل التطبيق في نافذة PowerShell ثانية أو أكمل في النافذة نفسها:

```powershell
flutter pub get
flutter analyze
flutter test
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:5000
```

- Android Emulator: `http://10.0.2.2:5000` للوصول إلى خادم Windows المحلي.
- هاتف فعلي: استبدل العنوان بعنوان IPv4 للحاسوب، مثل `http://192.168.1.20:5000`، واجعل الهاتف والحاسوب على الشبكة نفسها وافتح المنفذ في Windows Firewall عند الحاجة.
- Windows/Web: استخدم `http://localhost:5000`.

## Firebase — لم يتم التفعيل بعد
1. أنشئ مشروعًا من Firebase Console وسجّل تطبيق Android بالـ applicationId الذي سيظهر بعد إنشاء مشروع Flutter فعليًا.
2. ثبّت Node.js ثم Firebase CLI: `npm install -g firebase-tools`.
3. سجّل الدخول: `firebase login`.
4. ثبّت FlutterFire CLI: `dart pub global activate flutterfire_cli`.
5. من مجلد `mobile`: `flutterfire configure` واختر مشروع Firebase ومنصة Android.
6. أضف تهيئة `Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform)` في `main.dart` مع استيراد `firebase_options.dart` الذي تولده الأداة.
7. تأكد من وجود `google-services.json` في `mobile/android/app/` عند إعداد Android، واتبع إعداد Gradle الذي يولده FlutterFire.
8. انشر قواعد `firebase/firestore.rules` بعد مراجعتها من Firebase Console أو Firebase CLI.

لا ترسل كلمات مرور أو مفاتيح Service Account في المحادثة أو تضعها في Git. ملف `google-services.json` خاص بإعداد تطبيق Firebase وليس مفتاح Service Account، لكن لا ترفع أي أسرار إدارية للمستودع.

## ملاحظات مصدر البيانات
- البحث يستخدم `https://collectionapi.metmuseum.org/public/collection/v1.1/search` مع `offset` و`limit`.
- تفاصيل القطعة والأقسام تستخدم مسارات `v1` الموثقة.
- البحث يعيد Object IDs فقط؛ يطلب الخادم تفاصيل القطع بشكل منفصل.
- The Met API لا يتطلب API Key وفق التوثيق الرسمي، ويطلب ألا يتجاوز معدل الاستخدام 80 طلبًا في الثانية.
- لا يضع التطبيق بيانات أعمال وهمية عند فشل الاتصال.

## ما لم يكتمل بعد
- Firebase Auth وFirestore في الكود الفعلي، بما في ذلك حفظ المفضلة والنتائج.
- جلب الأقسام ديناميكيًا في شاشة الأقسام.
- توسيع اختبارات Backend لتشمل تكامل HTTP وحالات فشل The Met؛ أضيفت حاليًا اختبارات وحدات للتحقق من مدخلات البحث.
- إكمال منطق الجولات، المقارنة، الاختبارات وجواز المتحف، وربطها بمعرفات حقيقية.
- اختبار البناء والتشغيل على جهاز Windows/Android فعلي.

### ملاحظة Android أثناء التطوير
عند استخدام HTTP محليًا، قد يمنع Android cleartext traffic. بعد توليد مجلد Android بواسطة `flutter create .`، راجع `mobile/android/app/src/main/AndroidManifest.xml` وأضف `android:usesCleartextTraffic="true"` إلى وسم `<application>` في بيئة التطوير فقط، أو جهّز HTTPS. لا تترك HTTP غير المشفر في إصدار إنتاجي.
