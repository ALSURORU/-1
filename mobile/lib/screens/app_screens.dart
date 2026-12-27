import 'package:flutter/material.dart';
import '../models/artwork.dart';
import '../services/museum_api_service.dart';

const _gold = Color(0xFFB58A45);
const _ink = Color(0xFF24211D);

/// شاشة افتتاحية ثم الانتقال إلى التعريف بالتطبيق.
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: _ink,
        body: Center(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Icon(Icons.account_balance, color: _gold, size: 76),
            const SizedBox(height: 18),
            const Text('متحف في جيبك', style: TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            const Text('اكتشف حكايات الفن عبر الزمن', style: TextStyle(color: Colors.white70)),
            const SizedBox(height: 30),
            FilledButton(onPressed: () => _go(context, const WelcomeScreen()), child: const Text('ابدأ الرحلة')),
          ]),
        ),
      );
}

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});
  @override
  Widget build(BuildContext context) => _PageScaffold(title: 'مرحبًا بك', child: _IntroPanel(
    icon: Icons.museum_outlined,
    heading: 'العالم بين يديك',
    description: 'استكشف مجموعات فنية حقيقية، وتعرّف على تفاصيل القطع وقصصها من بيانات The Met.',
    action: 'متابعة إلى الرئيسية',
    onPressed: () => _go(context, const HomeScreen()),
  ));
}

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});
  @override
  Widget build(BuildContext context) => _AuthScaffold(title: 'تسجيل الدخول', submitLabel: 'دخول');
}

class RegisterScreen extends StatelessWidget {
  const RegisterScreen({super.key});
  @override
  Widget build(BuildContext context) => _AuthScaffold(title: 'إنشاء حساب', submitLabel: 'إنشاء الحساب');
}

/// واجهة الحساب لا تنفذ دخولًا وهميًا؛ تشرح أن Firebase يحتاج الربط أولًا.
class _AuthScaffold extends StatelessWidget {
  const _AuthScaffold({required this.title, required this.submitLabel});
  final String title;
  final String submitLabel;
  @override
  Widget build(BuildContext context) => _PageScaffold(
    title: title,
    child: Column(children: [
      const Icon(Icons.lock_outline, size: 54, color: _gold),
      const SizedBox(height: 12),
      Text(title, style: Theme.of(context).textTheme.headlineSmall),
      const SizedBox(height: 18),
      const Text('سيتم تفعيل الحسابات بعد ربط Firebase Authentication. لم يتم تفعيل تسجيل دخول تجريبي.'),
      const SizedBox(height: 18),
      const TextField(decoration: InputDecoration(labelText: 'البريد الإلكتروني', border: OutlineInputBorder()), keyboardType: TextInputType.emailAddress),
      const SizedBox(height: 12),
      const TextField(decoration: InputDecoration(labelText: 'كلمة المرور', border: OutlineInputBorder()), obscureText: true),
      const SizedBox(height: 16),
      FilledButton(onPressed: () => _showMessage(context, 'أكمل إعداد Firebase لتفعيل هذه الوظيفة.'), child: Text(submitLabel)),
    ]),
  );
}

/// الصفحة الرئيسية وشريط التنقل للأقسام الأساسية.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}
class _HomeScreenState extends State<HomeScreen> {
  int _selected = 0;
  final _pages = const [HomeLanding(), CategoriesScreen(), SearchScreen(), FavoritesScreen(), ProfileScreen()];
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('متحف في جيبك'), actions: [IconButton(onPressed: () => _go(context, const SettingsScreen()), icon: const Icon(Icons.settings_outlined))]),
    body: _pages[_selected],
    bottomNavigationBar: NavigationBar(
      selectedIndex: _selected,
      onDestinationSelected: (value) => setState(() => _selected = value),
      destinations: const [
        NavigationDestination(icon: Icon(Icons.home_outlined), label: 'الرئيسية'),
        NavigationDestination(icon: Icon(Icons.category_outlined), label: 'الأقسام'),
        NavigationDestination(icon: Icon(Icons.search), label: 'البحث'),
        NavigationDestination(icon: Icon(Icons.favorite_border), label: 'المفضلة'),
        NavigationDestination(icon: Icon(Icons.person_outline), label: 'حسابي'),
      ],
    ),
  );
}

class HomeLanding extends StatelessWidget {
  const HomeLanding({super.key});
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(18), children: [
    Container(padding: const EdgeInsets.all(22), decoration: BoxDecoration(color: _ink, borderRadius: BorderRadius.circular(22)), child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('رحلتك تبدأ من هنا', style: TextStyle(color: _gold, fontSize: 14)),
      SizedBox(height: 8), Text('اكتشف آلاف الأعمال الفنية من حول العالم', style: TextStyle(color: Colors.white, fontSize: 23, fontWeight: FontWeight.bold)),
      SizedBox(height: 8), Text('مصدر معرفي متصل بمجموعة متحف المتروبوليتان للفنون.', style: TextStyle(color: Colors.white70)),
    ])),
    const SizedBox(height: 22),
    Text('استكشف المتحف', style: Theme.of(context).textTheme.titleLarge),
    const SizedBox(height: 12),
    _FeatureTile(icon: Icons.search, title: 'ابحث عن قطعة فنية', subtitle: 'استخدم البحث للوصول إلى بيانات المجموعة الحقيقية', onTap: () => _go(context, const SearchScreen())),
    _FeatureTile(icon: Icons.route_outlined, title: 'رحلات متحفية', subtitle: 'جولات تعليمية بين موضوعات وأعمال مختارة', onTap: () => _go(context, const ToursScreen())),
    _FeatureTile(icon: Icons.quiz_outlined, title: 'اختبر معرفتك', subtitle: 'اختبارات قصيرة مرتبطة بمعلومات القطع', onTap: () => _go(context, const QuizScreen())),
    _FeatureTile(icon: Icons.auto_awesome_outlined, title: 'جواز المتحف', subtitle: 'تابع تقدم استكشافك وإنجازاتك بعد تفعيل الحساب', onTap: () => _go(context, const MuseumPassportScreen())),
  ]);
}

class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({super.key});
  @override
  Widget build(BuildContext context) => _SimpleFeatureScreen(title: 'أقسام المتحف', description: 'ستُحمّل أقسام المتحف من نقطة /api/categories بعد تشغيل Backend.', icon: Icons.category_outlined, action: 'استكشف القطع', onTap: () => _go(context, const SearchScreen()));
}

/// شاشة البحث تتصل بالخادم الحقيقي وتعرض حالات الانتظار والخطأ والنتيجة الفارغة.
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});
  @override
  State<SearchScreen> createState() => _SearchScreenState();
}
class _SearchScreenState extends State<SearchScreen> {
  final _controller = TextEditingController();
  final _api = MuseumApiService();
  bool _loading = false;
  String? _error;
  List<Artwork> _artworks = [];
  bool _searched = false;

  Future<void> _search() async {
    final query = _controller.text.trim();
    if (query.length < 2) { setState(() => _error = 'اكتب حرفين على الأقل للبحث.'); return; }
    setState(() { _loading = true; _error = null; _searched = true; _artworks = []; });
    try {
      final ids = await _api.searchIds(query);
      final results = <Artwork>[];
      // نحمّل عددًا محدودًا من التفاصيل حتى لا نرسل طلبات كثيرة دفعة واحدة.
      for (final id in ids.take(8)) { results.add(await _api.getArtwork(id)); }
      if (mounted) setState(() => _artworks = results);
    } catch (error) {
      if (mounted) setState(() => _error = error.toString());
    } finally { if (mounted) setState(() => _loading = false); }
  }

  @override
  void dispose() { _controller.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(16), children: [
    Text('ابحث في مجموعة المتحف', style: Theme.of(context).textTheme.titleLarge),
    const SizedBox(height: 12),
    TextField(controller: _controller, textInputAction: TextInputAction.search, onSubmitted: (_) => _search(), decoration: InputDecoration(hintText: 'مثال: flowers أو vase', prefixIcon: const Icon(Icons.search), border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)), suffixIcon: IconButton(onPressed: _search, icon: const Icon(Icons.arrow_forward))),),
    const SizedBox(height: 18),
    if (_loading) const Center(child: Padding(padding: EdgeInsets.all(24), child: CircularProgressIndicator())),
    if (_error != null) _StateMessage(icon: Icons.wifi_off, text: _error!, buttonText: 'إعادة المحاولة', onPressed: _search),
    if (!_loading && _error == null && _searched && _artworks.isEmpty) const _StateMessage(icon: Icons.search_off, text: 'لم نعثر على نتائج لهذه العبارة.'),
    for (final artwork in _artworks) _ArtworkCard(artwork: artwork),
    if (!_searched) const _StateMessage(icon: Icons.travel_explore, text: 'ابدأ بكتابة اسم فنان أو مادة أو موضوع فني.'),
  ]);
}

class _ArtworkCard extends StatelessWidget {
  const _ArtworkCard({required this.artwork});
  final Artwork artwork;
  @override
  Widget build(BuildContext context) => Card(margin: const EdgeInsets.only(bottom: 12), clipBehavior: Clip.antiAlias, child: ListTile(
    contentPadding: const EdgeInsets.all(10),
    leading: SizedBox(width: 76, height: 76, child: artwork.imageSmall == null || artwork.imageSmall!.isEmpty
      ? const ColoredBox(color: Color(0xFFEAE3D5), child: Icon(Icons.image_not_supported_outlined))
      : Image.network(artwork.imageSmall!, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const Icon(Icons.broken_image_outlined))),
    title: Text(artwork.title?.isNotEmpty == true ? artwork.title! : 'عنوان غير متوفر'),
    subtitle: Text([artwork.artist, artwork.date].whereType<String>().where((s) => s.isNotEmpty).join(' • ')),
    trailing: const Icon(Icons.chevron_left),
    onTap: () => _go(context, ArtworkDetailsScreen(artwork: artwork)),
  ));
}

class ArtworkDetailsScreen extends StatelessWidget {
  const ArtworkDetailsScreen({super.key, required this.artwork});
  final Artwork artwork;
  @override
  Widget build(BuildContext context) => _PageScaffold(title: 'تفاصيل القطعة', child: ListView(children: [
    if (artwork.image != null && artwork.image!.isNotEmpty) ClipRRect(borderRadius: BorderRadius.circular(18), child: Image.network(artwork.image!, fit: BoxFit.contain, errorBuilder: (_, __, ___) => const _StateMessage(icon: Icons.broken_image, text: 'الصورة غير متاحة من المصدر.')))
    else const _StateMessage(icon: Icons.image_not_supported, text: 'لا تتوفر صورة لهذه القطعة.'),
    const SizedBox(height: 16), Text(artwork.title ?? 'عنوان غير متوفر', style: Theme.of(context).textTheme.headlineSmall),
    const SizedBox(height: 8),
    _DetailRow(label: 'الفنان', value: artwork.artist), _DetailRow(label: 'التاريخ', value: artwork.date),
    _DetailRow(label: 'الثقافة', value: artwork.culture), _DetailRow(label: 'الفترة', value: artwork.period),
    _DetailRow(label: 'الخامة', value: artwork.medium), _DetailRow(label: 'القسم', value: artwork.department),
    _DetailRow(label: 'رقم القطعة', value: artwork.objectId.toString()),
    const SizedBox(height: 8), Text(artwork.isPublicDomain ? 'العمل ضمن الملكية العامة وفق بيانات المصدر.' : 'لم يحدد المصدر أن العمل ضمن الملكية العامة.'),
  ]));
}

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});
  @override
  Widget build(BuildContext context) => const _SimpleFeatureScreen(title: 'المفضلة', description: 'سيتم حفظ القطع المفضلة في Cloud Firestore بعد ربط حساب المستخدم. لا توجد عناصر محفوظة بعد.', icon: Icons.favorite_border);
}
class ToursScreen extends StatelessWidget {
  const ToursScreen({super.key});
  @override
  Widget build(BuildContext context) => const _SimpleFeatureScreen(title: 'الرحلات المتحفية', description: 'ستُبنى الجولات من معرفات قطع حقيقية يتم التحقق منها في The Met API.', icon: Icons.route_outlined);
}
class QuizScreen extends StatelessWidget {
  const QuizScreen({super.key});
  @override
  Widget build(BuildContext context) => _SimpleFeatureScreen(title: 'الاختبارات', description: 'اختبارات تعليمية قصيرة مرتبطة ببيانات القطع المتاحة. لن تُعرض أسئلة تاريخية غير موثقة.', icon: Icons.quiz_outlined, action: 'بدء الأسئلة', onTap: () => _go(context, const QuizQuestionsScreen()));
}
class QuizQuestionsScreen extends StatelessWidget {
  const QuizQuestionsScreen({super.key});
  @override
  Widget build(BuildContext context) => _SimpleFeatureScreen(title: 'أسئلة الاختبار', description: 'سيتم توليد الأسئلة من الحقول الموثقة للقطعة بعد تجهيز محتوى الجولة.', icon: Icons.help_outline, action: 'عرض النتيجة التجريبية غير متاح', onTap: () => _showMessage(context, 'تحتاج هذه الميزة إلى بنك أسئلة موثق أولًا.'));
}
class QuizResultsScreen extends StatelessWidget {
  const QuizResultsScreen({super.key});
  @override
  Widget build(BuildContext context) => const _SimpleFeatureScreen(title: 'نتيجة الاختبار', description: 'ستظهر نتيجتك بعد إكمال اختبار فعلي، ثم تحفظ في Firestore عند ربط الحساب.', icon: Icons.emoji_events_outlined);
}
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});
  @override
  Widget build(BuildContext context) => _SimpleFeatureScreen(title: 'الملف الشخصي', description: 'سجّل الدخول بعد تهيئة Firebase للوصول إلى بياناتك.', icon: Icons.person_outline, action: 'تسجيل الدخول', onTap: () => _go(context, const LoginScreen()));
}
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});
  @override
  Widget build(BuildContext context) => const _SimpleFeatureScreen(title: 'الإعدادات', description: 'إعدادات المظهر وإمكانية الوصول ستضاف في المرحلة التالية.', icon: Icons.settings_outlined);
}
class MuseumPassportScreen extends StatelessWidget {
  const MuseumPassportScreen({super.key});
  @override
  Widget build(BuildContext context) => const _SimpleFeatureScreen(title: 'جواز المتحف', description: 'سجل القطع التي استكشفتها وشارات إنجازك. يتطلب حفظ التقدم تفعيل Firestore.', icon: Icons.auto_awesome_outlined);
}
class CompareArtworksScreen extends StatelessWidget {
  const CompareArtworksScreen({super.key});
  @override
  Widget build(BuildContext context) => const _SimpleFeatureScreen(title: 'قارن قطعتين', description: 'ستتم مقارنة بيانات قطعتين حقيقيتين عند اختيار كل منهما.', icon: Icons.compare_arrows);
}

class _PageScaffold extends StatelessWidget {
  const _PageScaffold({required this.title, required this.child});
  final String title; final Widget child;
  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: Text(title)), body: SafeArea(child: Padding(padding: const EdgeInsets.all(18), child: child)));
}
class _IntroPanel extends StatelessWidget {
  const _IntroPanel({required this.icon, required this.heading, required this.description, required this.action, required this.onPressed});
  final IconData icon; final String heading, description, action; final VoidCallback onPressed;
  @override
  Widget build(BuildContext context) => Center(child: Column(mainAxisSize: MainAxisSize.min, children: [Icon(icon, color: _gold, size: 64), const SizedBox(height: 16), Text(heading, style: Theme.of(context).textTheme.headlineSmall), const SizedBox(height: 10), Text(description, textAlign: TextAlign.center), const SizedBox(height: 24), FilledButton(onPressed: onPressed, child: Text(action))]));
}
class _SimpleFeatureScreen extends StatelessWidget {
  const _SimpleFeatureScreen({required this.title, required this.description, required this.icon, this.action, this.onTap});
  final String title, description; final IconData icon; final String? action; final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) => _PageScaffold(title: title, child: _IntroPanel(icon: icon, heading: title, description: description, action: action ?? 'العودة', onPressed: onTap ?? () => Navigator.of(context).maybePop()));
}
class _StateMessage extends StatelessWidget {
  const _StateMessage({required this.icon, required this.text, this.buttonText, this.onPressed});
  final IconData icon; final String text; final String? buttonText; final VoidCallback? onPressed;
  @override
  Widget build(BuildContext context) => Padding(padding: const EdgeInsets.symmetric(vertical: 22), child: Column(children: [Icon(icon, size: 42, color: Colors.grey), const SizedBox(height: 10), Text(text, textAlign: TextAlign.center), if (buttonText != null && onPressed != null) TextButton(onPressed: onPressed, child: Text(buttonText!))]));
}
class _FeatureTile extends StatelessWidget {
  const _FeatureTile({required this.icon, required this.title, required this.subtitle, required this.onTap});
  final IconData icon; final String title, subtitle; final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Card(child: ListTile(leading: CircleAvatar(backgroundColor: const Color(0xFFF1E8D8), child: Icon(icon, color: _gold)), title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)), subtitle: Text(subtitle), trailing: const Icon(Icons.chevron_left), onTap: onTap));
}
class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});
  final String label; final String? value;
  @override
  Widget build(BuildContext context) => Padding(padding: const EdgeInsets.symmetric(vertical: 7), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [SizedBox(width: 95, child: Text(label, style: const TextStyle(fontWeight: FontWeight.bold))), Expanded(child: Text(value?.isNotEmpty == true ? value! : 'غير متوفر في بيانات المصدر'))]));
}
void _go(BuildContext context, Widget page) => Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));
void _showMessage(BuildContext context, String message) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
