import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const supabaseUrl = 'https://bfehvjgegfomcosspueo.supabase.co';
const supabasePublishableKey = 'sb_publishable_hjhicr61SMBvqKfVaB4oFg_i70pmsKS';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(
    url: supabaseUrl,
    publishableKey: supabasePublishableKey,
  );
  runApp(const RewardApp());
}
const purple = Color(0xFF7041C8);
const background = Color(0xFFF8F6FC);

class RewardApp extends StatelessWidget {
  const RewardApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Reward', debugShowCheckedModeBanner: false,
    theme: ThemeData(useMaterial3: true, scaffoldBackgroundColor: background,
      colorScheme: ColorScheme.fromSeed(seedColor: purple)),
    home: const HomePage(),
  );
}

class Entry {
  Entry(this.label, this.amount) : date = DateTime.now();
  Entry.restore(this.label, this.amount, this.date);
  final String label;
  final int amount;
  final DateTime date;
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int tab = 0;
  int points = 0;
  final entries = <Entry>[];

  @override
  void initState() {
    super.initState();
    _loadWallet();
  }

  Future<void> _loadWallet() async {
    final prefs = await SharedPreferences.getInstance();
    final savedPoints = prefs.getInt('wallet_points') ?? 0;
    final rawEntries = prefs.getString('wallet_entries');
    final restored = <Entry>[];
    if (rawEntries != null) {
      try {
        final decoded = jsonDecode(rawEntries) as List<dynamic>;
        for (final item in decoded) {
          final row = item as Map<String, dynamic>;
          restored.add(Entry.restore(
            row['label'] as String,
            row['amount'] as int,
            DateTime.parse(row['date'] as String),
          ));
        }
      } catch (_) {
        // Ignore invalid local data and start with an empty history.
      }
    }
    if (!mounted) return;
    setState(() {
      points = savedPoints;
      entries
        ..clear()
        ..addAll(restored);
    });
  }

  Future<void> _saveWallet() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('wallet_points', points);
    await prefs.setString('wallet_entries', jsonEncode(entries.map((e) => {
      'label': e.label,
      'amount': e.amount,
      'date': e.date.toIso8601String(),
    }).toList()));
  }

  void notice(String message) => ScaffoldMessenger.of(context)
      .showSnackBar(SnackBar(content: Text(message)));

  void addTestPoints() {
    setState(() {
      points += 10;
      entries.insert(0, Entry('مكافأة تجريبية', 10));
    });
    _saveWallet();
    notice('أُضيفت 10 نقاط اختبارية وحُفظت على هذا الهاتف. ليست رصيداً حقيقياً.');
  }

  @override
  Widget build(BuildContext context) {
    final pages = [home(), tasks(), wallet(), account()];
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: background,
          title: const Text('Reward', style: TextStyle(fontWeight: FontWeight.w800)),
          actions: [IconButton(onPressed: () => notice('لا توجد إشعارات جديدة'),
            icon: const Icon(Icons.notifications_none_rounded))],
        ),
        body: SafeArea(child: IndexedStack(index: tab, children: pages)),
        bottomNavigationBar: NavigationBar(
          selectedIndex: tab,
          onDestinationSelected: (i) => setState(() => tab = i),
          destinations: const [
            NavigationDestination(icon: Icon(Icons.home_outlined), label: 'الرئيسية'),
            NavigationDestination(icon: Icon(Icons.assignment_outlined), label: 'المهام'),
            NavigationDestination(icon: Icon(Icons.account_balance_wallet_outlined), label: 'المحفظة'),
            NavigationDestination(icon: Icon(Icons.person_outline), label: 'حسابي'),
          ],
        ),
      ),
    );
  }

  Widget home() => ListView(padding: const EdgeInsets.all(18), children: [
    const Text('مرحبا بك 👋', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
    const SizedBox(height: 6),
    const Text('اجمع النقاط واستبدلها بتعبئة رصيد هاتفك'),
    const SizedBox(height: 20), balanceCard(), const SizedBox(height: 24),
    Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      const Text('اربح النقاط', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800)),
      TextButton(onPressed: () => setState(() => tab = 1), child: const Text('كل المهام')),
    ]),
    const SizedBox(height: 8),
    Row(children: [
      Expanded(child: taskCard(Icons.play_circle_fill, 'شاهد فيديو', 'اكسب نقاطا')),
      const SizedBox(width: 12),
      Expanded(child: taskCard(Icons.assignment, 'استطلاع رأي', 'شارك برأيك')),
    ]),
    const SizedBox(height: 12),
    Row(children: [
      Expanded(child: InkWell(onTap: addTestPoints,
        child: taskCard(Icons.calendar_month, 'مكافأة تجريبية', 'أضف 10 نقاط اختبارية'))),
      const SizedBox(width: 12),
      Expanded(child: taskCard(Icons.people, 'ادع أصدقاءك', 'اربح مع أصدقائك')),
    ]),
    const SizedBox(height: 24),
    const Text('تعبئة رصيد الهاتف', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800)),
    const SizedBox(height: 10),
    Card(color: Colors.white, elevation: 0, child: ListTile(
      leading: const Icon(Icons.phone_android, color: purple),
      title: const Text('اتصالات المغرب • Orange • inwi'),
      subtitle: const Text('التعبئة الحقيقية لم تُفعّل بعد'),
      trailing: const Icon(Icons.chevron_left),
      onTap: () => notice('خدمة التعبئة قيد الإعداد'),
    )),
    const SizedBox(height: 18), const PrototypeNote(),
  ]);

  Widget tasks() => ListView(padding: const EdgeInsets.all(20), children: [
    const Text('المهام', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
    const SizedBox(height: 12),
    ListTile(tileColor: Colors.white, leading: const Icon(Icons.calendar_month, color: purple),
      title: const Text('مكافأة تجريبية'), subtitle: const Text('اضغط لإضافة 10 نقاط اختبارية'),
      onTap: addTestPoints),
    const ListTile(tileColor: Colors.white, leading: Icon(Icons.play_circle, color: purple),
      title: Text('مشاهدة الفيديو'), subtitle: Text('ستتوفر بعد ربط شبكة إعلانات معتمدة')),
    const ListTile(tileColor: Colors.white, leading: Icon(Icons.assignment, color: purple),
      title: Text('استطلاع الرأي'), subtitle: Text('ستتوفر بعد ربط مزود الاستطلاعات')),
    const ListTile(tileColor: Colors.white, leading: Icon(Icons.people, color: purple),
      title: Text('دعوة الأصدقاء'), subtitle: Text('نظام الإحالات قيد التطوير')),
    const SizedBox(height: 16), PrototypeNote(),
  ]);

  Widget wallet() => ListView(padding: const EdgeInsets.all(20), children: [
    const Text('المحفظة', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
    const SizedBox(height: 16), balanceCard(), const SizedBox(height: 24),
    const Text('سجل النقاط', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800)),
    const SizedBox(height: 10),
    if (entries.isEmpty)
      const Card(color: Colors.white, elevation: 0,
        child: Padding(padding: EdgeInsets.all(24),
          child: Column(children: [Icon(Icons.receipt_long, size: 38, color: purple),
            SizedBox(height: 8), Text('لا توجد معاملات بعد')])))
    else
      ...entries.map((e) => Card(color: Colors.white, elevation: 0,
        child: ListTile(leading: const Icon(Icons.add_circle, color: Colors.green),
          title: Text(e.label),
          subtitle: Text('${e.date.day}/${e.date.month}/${e.date.year}'),
          trailing: Text('+ ${e.amount}')))),
    const SizedBox(height: 16), const PrototypeNote(),
  ]);

  Widget account() => ListView(padding: const EdgeInsets.all(20), children: [
    const Text('حسابي', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
    const SizedBox(height: 16),
    const Card(color: Colors.white, elevation: 0, child: ListTile(
      leading: CircleAvatar(backgroundColor: Color(0xFFE9DFFF),
        child: Icon(Icons.person, color: purple)),
      title: Text('زائر'), subtitle: Text('لم يتم إنشاء حساب بعد'))),
    const Card(color: Colors.white, elevation: 0, child: ListTile(
      leading: Icon(Icons.cloud_done_outlined, color: Colors.green),
      title: Text('قاعدة البيانات'),
      subtitle: Text('تم إعداد اتصال Supabase داخل التطبيق. تسجيل الدخول والمزامنة لم يُفعّلا بعد.'))),
    const Card(color: Colors.white, elevation: 0, child: ListTile(
      leading: Icon(Icons.phone_android, color: purple),
      title: Text('رقم الهاتف'), subtitle: Text('التحقق عبر SMS سيُضاف بعد إعداد مزود الرسائل'))),
    const Card(color: Colors.white, elevation: 0, child: ListTile(
      leading: Icon(Icons.language, color: purple), title: Text('اللغة'), subtitle: Text('العربية'))),
    const SizedBox(height: 16), const PrototypeNote(),
  ]);

  Widget balanceCard() => Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      gradient: const LinearGradient(colors: [Color(0xFF8055D6), Color(0xFF6034B6)]),
      borderRadius: BorderRadius.circular(24)),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('رصيد نقاطك', style: TextStyle(color: Colors.white70)),
      const SizedBox(height: 8),
      Text('$points نقطة', style: const TextStyle(color: Colors.white, fontSize: 36, fontWeight: FontWeight.w900)),
      const SizedBox(height: 12),
      OutlinedButton(onPressed: () => setState(() => tab = 2),
        style: OutlinedButton.styleFrom(foregroundColor: Colors.white,
          side: const BorderSide(color: Colors.white70)),
        child: const Text('المحفظة')),
    ]),
  );

  Widget taskCard(IconData icon, String title, String subtitle) => Card(
    color: Colors.white, elevation: 0,
    child: Padding(padding: const EdgeInsets.all(14), child: Column(
      crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(icon, color: purple, size: 34), const SizedBox(height: 10),
        Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
        Text(subtitle, style: const TextStyle(color: Colors.black54, fontSize: 12)),
      ])),
  );
}

class PrototypeNote extends StatelessWidget {
  const PrototypeNote({super.key});
  @override
  Widget build(BuildContext context) => const Text(
    'تنبيه: هذه نسخة تجريبية. نقاط الاختبار تُحفظ محلياً على هذا الهاتف فقط، ولا يمكن استبدالها برصيد هاتف أو نقلها إلى حساب.',
    textAlign: TextAlign.center, style: TextStyle(color: Colors.black54, fontSize: 11));
}
