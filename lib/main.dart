import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const supabaseUrl = 'https://bfehvjgegfomcosspueo.supabase.co';
const supabasePublishableKey = 'sb_publishable_hjhicr61SMBvqKfVaB4oFg_i70pmsKS';
const authRedirectUrl = 'com.otmanebenay.reward://login-callback/';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(
    url: supabaseUrl,
    publishableKey: supabasePublishableKey,
  );
  runApp(const RewardApp());
}
const brandBlue = Color(0xFF168BFF);
const background = Color(0xFFF8F6FC);

class RewardApp extends StatelessWidget {
  const RewardApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Reward', debugShowCheckedModeBanner: false,
    theme: ThemeData(useMaterial3: true, scaffoldBackgroundColor: background,
      colorScheme: ColorScheme.fromSeed(seedColor: brandBlue)),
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
  final firstNameController = TextEditingController();
  final lastNameController = TextEditingController();
  final emailController = TextEditingController();
  final postalCodeController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();
  static const moroccanCities = <String>['الرباط','سلا','تمارة','الدار البيضاء','المحمدية','القنيطرة','فاس','مكناس','طنجة','تطوان','شفشاون','الحسيمة','وجدة','الناظور','بركان','تاوريرت','مراكش','آسفي','الصويرة','أكادير','إنزكان','تارودانت','تيزنيت','ورزازات','العيون','الداخلة','بني ملال','خريبكة','سطات','الجديدة','آسفي','الرشيدية','كلميم','الفقيه بن صالح','تازة','جرسيف','خنيفرة','إفران','سيدي قاسم','سيدي سليمان','اليوسفية','بنجرير','قلعة السراغنة'];
  String? selectedCity;
  DateTime? selectedBirthDate;
  bool authLoading = false;
  StreamSubscription<AuthState>? authSubscription;
  bool createAccountMode = true;

  @override
  void dispose() {
    authSubscription?.cancel();
    firstNameController.dispose();
    lastNameController.dispose();
    emailController.dispose();
    postalCodeController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _loadWallet();
    authSubscription = Supabase.instance.client.auth.onAuthStateChange.listen((data) {
      if (mounted) setState(() {});
    });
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
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) {
      return Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(
          appBar: AppBar(
            backgroundColor: background,
            centerTitle: true,
            title: const Text('Reward', style: TextStyle(fontWeight: FontWeight.w900)),
          ),
          body: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: account(),
              ),
            ),
          ),
        ),
      );
    }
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
      leading: const Icon(Icons.phone_android, color: brandBlue),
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
    ListTile(tileColor: Colors.white, leading: const Icon(Icons.calendar_month, color: brandBlue),
      title: const Text('مكافأة تجريبية'), subtitle: const Text('اضغط لإضافة 10 نقاط اختبارية'),
      onTap: addTestPoints),
    const ListTile(tileColor: Colors.white, leading: Icon(Icons.play_circle, color: brandBlue),
      title: Text('مشاهدة الفيديو'), subtitle: Text('ستتوفر بعد ربط شبكة إعلانات معتمدة')),
    const ListTile(tileColor: Colors.white, leading: Icon(Icons.assignment, color: brandBlue),
      title: Text('استطلاع الرأي'), subtitle: Text('ستتوفر بعد ربط مزود الاستطلاعات')),
    const ListTile(tileColor: Colors.white, leading: Icon(Icons.people, color: brandBlue),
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
          child: Column(children: [Icon(Icons.receipt_long, size: 38, color: brandBlue),
            SizedBox(height: 8), Text('لا توجد معاملات بعد')])))
    else
      ...entries.map((e) => Card(color: Colors.white, elevation: 0,
        child: ListTile(leading: const Icon(Icons.add_circle, color: Colors.green),
          title: Text(e.label),
          subtitle: Text('${e.date.day}/${e.date.month}/${e.date.year}'),
          trailing: Text('+ ${e.amount}')))),
    const SizedBox(height: 16), const PrototypeNote(),
  ]);

  Future<void> pickBirthDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(now.year - 18, now.month, now.day),
      firstDate: DateTime(1920),
      lastDate: now,
      helpText: 'اختر تاريخ الازدياد',
    );
    if (picked != null && mounted) setState(() => selectedBirthDate = picked);
  }

  Future<void> authenticate() async {
    final email = emailController.text.trim();
    final password = passwordController.text;
    if (createAccountMode && (firstNameController.text.trim().isEmpty || lastNameController.text.trim().isEmpty || selectedBirthDate == null || selectedCity == null || postalCodeController.text.trim().isEmpty)) {
      notice('أكمل جميع معلومات التسجيل');
      return;
    }
    if (email.isEmpty || password.isEmpty) {
      notice('أدخل البريد الإلكتروني وكلمة المرور');
      return;
    }
    if (createAccountMode && password != confirmPasswordController.text) {
      notice('كلمتا المرور غير متطابقتين');
      return;
    }
    if (password.length < 6) {
      notice('كلمة المرور يجب ألا تقل عن 6 أحرف');
      return;
    }
    setState(() => authLoading = true);
    try {
      final auth = Supabase.instance.client.auth;
      if (createAccountMode) {
        final result = await auth.signUp(
          email: email,
          password: password,
          emailRedirectTo: authRedirectUrl,
          data: {
            'first_name': firstNameController.text.trim(),
            'last_name': lastNameController.text.trim(),
            'date_of_birth': '${selectedBirthDate!.year.toString().padLeft(4, '0')}-${selectedBirthDate!.month.toString().padLeft(2, '0')}-${selectedBirthDate!.day.toString().padLeft(2, '0')}',
            'city': selectedCity!,
            'postal_code': postalCodeController.text.trim(),
          },
        );
        if (!mounted) return;
        if (result.session == null) {
          notice('تم إنشاء الطلب. تحقق من بريدك الإلكتروني لتأكيد الحساب ثم سجّل الدخول.');
        } else {
          notice('تم إنشاء حسابك بنجاح');
        }
      } else {
        await auth.signInWithPassword(email: email, password: password);
        if (!mounted) return;
        notice('تم تسجيل الدخول بنجاح');
      }
      if (mounted) setState(() {});
    } on AuthException catch (e) {
      if (mounted) notice(e.message);
    } catch (_) {
      if (mounted) notice('تعذر الاتصال الآن. تحقق من الإنترنت وحاول مجدداً.');
    } finally {
      if (mounted) setState(() => authLoading = false);
    }
  }

  Future<void> signOut() async {
    try {
      await Supabase.instance.client.auth.signOut();
      if (mounted) {
        setState(() {});
        notice('تم تسجيل الخروج');
      }
    } catch (_) {
      if (mounted) notice('تعذر تسجيل الخروج. حاول مجدداً.');
    }
  }

  Widget account() {
    final user = Supabase.instance.client.auth.currentUser;
    return ListView(padding: const EdgeInsets.all(20), children: [
      const Text('حسابي', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
      const SizedBox(height: 16),
      Card(color: Colors.white, elevation: 0, child: ListTile(
        leading: const CircleAvatar(backgroundColor: Color(0xFFDDF4FF),
          child: Icon(Icons.person, color: brandBlue)),
        title: Text(user?.email ?? 'زائر'),
        subtitle: Text(user == null ? 'لم يتم تسجيل الدخول' : 'حساب Reward مسجل'))),
      if (user == null) ...[
        const SizedBox(height: 12),
        Card(color: Colors.white, elevation: 0, child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text(createAccountMode ? 'إنشاء حساب جديد' : 'تسجيل الدخول',
              style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800)),
            const SizedBox(height: 14),
            if (createAccountMode) ...[
              TextField(controller: firstNameController,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(labelText: 'الاسم الأول',
                  prefixIcon: Icon(Icons.person_outline), border: OutlineInputBorder())),
              const SizedBox(height: 12),
              TextField(controller: lastNameController,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(labelText: 'الاسم الثاني / النسب',
                  prefixIcon: Icon(Icons.person_outline), border: OutlineInputBorder())),
              const SizedBox(height: 12),
            ],
            TextField(controller: emailController, keyboardType: TextInputType.emailAddress,
              autocorrect: false, decoration: const InputDecoration(
                labelText: 'البريد الإلكتروني', prefixIcon: Icon(Icons.email_outlined),
                border: OutlineInputBorder())),
            if (createAccountMode) ...[
              const SizedBox(height: 12),
              InkWell(
                onTap: pickBirthDate,
                child: InputDecorator(
                  decoration: const InputDecoration(labelText: 'تاريخ الازدياد',
                    prefixIcon: Icon(Icons.calendar_month), border: OutlineInputBorder()),
                  child: Text(selectedBirthDate == null ? 'اختر تاريخ الازدياد' :
                    '${selectedBirthDate!.day.toString().padLeft(2, '0')}/${selectedBirthDate!.month.toString().padLeft(2, '0')}/${selectedBirthDate!.year}'),
                ),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: selectedCity,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'المدينة',
                  prefixIcon: Icon(Icons.location_city), border: OutlineInputBorder()),
                hint: const Text('اختر مدينتك'),
                items: moroccanCities.toSet().map((city) =>
                  DropdownMenuItem(value: city, child: Text(city))).toList(),
                onChanged: (value) => setState(() => selectedCity = value),
              ),
              const SizedBox(height: 12),
              TextField(controller: postalCodeController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'الرمز البريدي (Code Postal)',
                  prefixIcon: Icon(Icons.markunread_mailbox_outlined), border: OutlineInputBorder())),
            ],
            const SizedBox(height: 12),
            TextField(controller: passwordController, obscureText: true,
              decoration: const InputDecoration(labelText: 'كلمة المرور',
                prefixIcon: Icon(Icons.lock_outline), border: OutlineInputBorder())),
            if (createAccountMode) ...[
              const SizedBox(height: 12),
              TextField(controller: confirmPasswordController, obscureText: true,
                decoration: const InputDecoration(labelText: 'تأكيد كلمة المرور',
                  prefixIcon: Icon(Icons.lock_reset), border: OutlineInputBorder())),
            ],
            const SizedBox(height: 16),
            FilledButton(
              onPressed: authLoading ? null : authenticate,
              child: authLoading
                ? const SizedBox(height: 20, width: 20,
                    child: CircularProgressIndicator(strokeWidth: 2))
                : Text(createAccountMode ? 'إنشاء الحساب' : 'دخول')),
            TextButton(
              onPressed: authLoading ? null : () => setState(
                () => createAccountMode = !createAccountMode),
              child: Text(createAccountMode
                ? 'لديك حساب؟ سجّل الدخول' : 'ليس لديك حساب؟ أنشئ حساباً')),
          ]),
        )),
      ] else ...[
        const SizedBox(height: 12),
        Card(color: Colors.white, elevation: 0, child: ListTile(
          leading: const Icon(Icons.verified_user_outlined, color: Colors.green),
          title: const Text('تم تسجيل الدخول'),
          subtitle: const Text('يمكنك استخدام هذا الحساب للدخول من جديد على هذا الجهاز.'))),
        const SizedBox(height: 12),
        OutlinedButton.icon(onPressed: signOut,
          icon: const Icon(Icons.logout), label: const Text('تسجيل الخروج')),
      ],
      const SizedBox(height: 12),
      const Card(color: Colors.white, elevation: 0, child: ListTile(
        leading: Icon(Icons.phone_android, color: brandBlue),
        title: Text('رقم الهاتف'), subtitle: Text('التحقق عبر SMS مؤجل حالياً'))),
      const Card(color: Colors.white, elevation: 0, child: ListTile(
        leading: Icon(Icons.language, color: brandBlue), title: Text('اللغة'), subtitle: Text('العربية'))),
      const SizedBox(height: 16), const PrototypeNote(),
    ]);
  }

  Widget balanceCard() => Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      gradient: const LinearGradient(colors: [Color(0xFF168BFF), Color(0xFF0756B8)]),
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
        Icon(icon, color: brandBlue, size: 34), const SizedBox(height: 10),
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
