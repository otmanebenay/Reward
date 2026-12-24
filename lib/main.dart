import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';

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

class _HomePageState extends State<HomePage> with WidgetsBindingObserver {
  int tab = 0;
  int points = 0;
  int reservedPoints = 0;
  final entries = <Entry>[];
  final firstNameController = TextEditingController();
  final lastNameController = TextEditingController();
  final emailController = TextEditingController();
  final postalCodeController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();
  final referralCodeController = TextEditingController();
  final newPasswordController = TextEditingController();
  final confirmNewPasswordController = TextEditingController();
  static const moroccanCities = <String>['الرباط','سلا','تمارة','الدار البيضاء','المحمدية','القنيطرة','فاس','مكناس','طنجة','تطوان','شفشاون','الحسيمة','وجدة','الناظور','بركان','تاوريرت','مراكش','آسفي','الصويرة','أكادير','إنزكان','تارودانت','تيزنيت','ورزازات','العيون','الداخلة','بني ملال','خريبكة','سطات','الجديدة','آسفي','الرشيدية','كلميم','الفقيه بن صالح','تازة','جرسيف','خنيفرة','إفران','سيدي قاسم','سيدي سليمان','اليوسفية','بنجرير','قلعة السراغنة'];
  String? selectedCity;
  DateTime? selectedBirthDate;
  bool authLoading = false;
  StreamSubscription<AuthState>? authSubscription;
  bool createAccountMode = true;
  bool authChoiceSelected = false;
  bool isPasswordRecovery = false;
  bool isRewardAdmin = false;
  bool profileLoading = false;
  bool profileSaving = false;
  bool profileLoaded = false;
  Map<String, dynamic> profileData = {};
  Map<String, dynamic> accountSecurity = {};
  bool accountSecurityLoading = false;
  List<Map<String, dynamic>> myReferrals = [];
  bool referralsLoading = false;
  bool referralLoadFailed = false;
  bool tasksLoading = false;
  bool taskSubmitting = false;
  List<Map<String, dynamic>> availableTasks = [];
  final Map<String, Map<String, dynamic>> latestTaskCompletions = {};

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    authSubscription?.cancel();
    firstNameController.dispose();
    lastNameController.dispose();
    emailController.dispose();
    postalCodeController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    referralCodeController.dispose();
    newPasswordController.dispose();
    confirmNewPasswordController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadWallet();
    _loadProfile();
    _loadAccountSecurity();
    _loadReferralStats();
    _loadTasks();
    _checkRewardAdmin();
    authSubscription = Supabase.instance.client.auth.onAuthStateChange.listen((data) async {
      if (data.event == AuthChangeEvent.passwordRecovery && mounted) {
        setState(() => isPasswordRecovery = true);
        return;
      }
      final user = data.session?.user;
      if (user != null && user.emailConfirmedAt == null) {
        await _signOutWithEvent();
        if (mounted) notice('يجب تأكيد بريدك الإلكتروني قبل الدخول إلى Reward.');
        return;
      }
      if (mounted) {
        setState(() {});
        if (data.session != null) {
          if (data.event == AuthChangeEvent.signedIn) {
            await _recordSecurityEvent('login');
          } else if (data.event == AuthChangeEvent.initialSession) {
            await _recordSecurityEvent('app_open');
          } else if (data.event == AuthChangeEvent.tokenRefreshed) {
            await _recordSecurityEvent('token_refresh');
          }
          await _loadWallet();
          await _loadProfile();
          await _loadAccountSecurity();
          await _loadReferralStats();
          await _loadTasks();
          await _checkRewardAdmin();
        } else {
          setState(() {
            points = 0;
            reservedPoints = 0;
            entries.clear();
            profileData.clear();
            accountSecurity.clear();
            profileLoaded = false;
            myReferrals.clear();
            availableTasks.clear();
            latestTaskCompletions.clear();
          });
        }
      }
    });
    final currentUser = Supabase.instance.client.auth.currentUser;
    if (currentUser != null && currentUser.emailConfirmedAt == null) {
      _signOutWithEvent();
    }
  }


  Future<String> _deviceInstallId() async {
    final prefs = await SharedPreferences.getInstance();
    const key = 'reward_security_device_install_id';
    final existing = prefs.getString(key);
    if (existing != null && RegExp(r'^[a-fA-F0-9]{32}
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) {
      if (!mounted) return;
      setState(() {
        points = 0;
        reservedPoints = 0;
        entries.clear();
      });
      return;
    }

    try {
      final client = Supabase.instance.client;
      final wallet = await client
          .from('wallets')
          .select('available_points,reserved_points')
          .eq('user_id', user.id)
          .maybeSingle();
      final transactions = await client
          .from('wallet_transactions')
          .select('points, transaction_type, description, created_at')
          .eq('user_id', user.id)
          .order('created_at', ascending: false)
          .limit(100);

      final restored = transactions.map((row) => Entry.restore(
        (row['description'] as String?)?.isNotEmpty == true
            ? row['description'] as String
            : (row['transaction_type'] as String? ?? 'معاملة'),
        (row['points'] as num).toInt(),
        DateTime.parse(row['created_at'] as String),
      )).toList();

      if (!mounted || Supabase.instance.client.auth.currentUser?.id != user.id) return;
      setState(() {
        points = (wallet?['available_points'] as num?)?.toInt() ?? 0;
        reservedPoints = (wallet?['reserved_points'] as num?)?.toInt() ?? 0;
        entries
          ..clear()
          ..addAll(restored);
      });
    } catch (_) {
      if (mounted) notice('تعذر تحميل المحفظة السحابية. تحقق من اتصال الإنترنت وحاول تحديث الصفحة.');
    }
  }


  Future<void> _loadProfile() async {
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) {
      if (mounted) setState(() {
        profileData = {};
        profileLoaded = false;
      });
      return;
    }
    if (mounted) setState(() => profileLoading = true);
    try {
      final row = await Supabase.instance.client
          .from('profiles')
          .select('first_name,last_name,date_of_birth,city,postal_code,referral_code')
          .eq('id', user.id)
          .maybeSingle();
      if (!mounted || Supabase.instance.client.auth.currentUser?.id != user.id) return;
      setState(() {
        profileData = row == null ? {} : Map<String, dynamic>.from(row);
        profileLoaded = true;
      });
    } catch (_) {
      if (mounted) notice('تعذر تحميل بيانات الحساب. حاول تحديث الصفحة.');
    } finally {
      if (mounted) setState(() => profileLoading = false);
    }
  }


  Future<void> _loadAccountSecurity() async {
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) {
      if (mounted) setState(() => accountSecurity = {});
      return;
    }
    if (mounted) setState(() => accountSecurityLoading = true);
    try {
      final result = await Supabase.instance.client.rpc('get_my_account_security_status');
      if (!mounted || Supabase.instance.client.auth.currentUser?.id != user.id) return;
      setState(() => accountSecurity = result is Map
          ? Map<String, dynamic>.from(result)
          : <String, dynamic>{'account_status': 'active'});
    } catch (_) {
      if (mounted) notice('تعذر تحميل حالة أمان الحساب.');
    } finally {
      if (mounted) setState(() => accountSecurityLoading = false);
    }
  }

  bool get _isAccountBlocked => accountSecurity['account_status'] == 'blocked';

  Future<bool> _canUseService(String serviceKey) async {
    try {
      final allowed = await Supabase.instance.client.rpc(
        'user_can_access_services',
        params: {'p_service_keys': [serviceKey]},
      );
      if (allowed == true) return true;
      if (mounted) notice('هذه الخدمة مقيّدة على حسابك حالياً. يمكنك التواصل مع الدعم للمراجعة.');
      return false;
    } on PostgrestException catch (e) {
      if (mounted) notice('تعذر التحقق من صلاحية الخدمة: ' + e.message);
      return false;
    } catch (_) {
      if (mounted) notice('تعذر التحقق من صلاحية الخدمة. حاول مجدداً.');
      return false;
    }
  }

  String _blockExpiryLabel() {
    final raw = accountSecurity['blocked_until']?.toString();
    if (raw == null || raw.isEmpty) return 'الحظر دائم حتى مراجعته من الإدارة';
    final until = DateTime.tryParse(raw)?.toLocal();
    if (until == null) return 'حظر مؤقت';
    return 'ينتهي الحظر في ' + until.toString().split('.').first;
  }

  Widget _securityBanner() => Container(
    width: double.infinity,
    margin: const EdgeInsets.fromLTRB(12, 10, 12, 8),
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
    decoration: BoxDecoration(
      color: const Color(0xFFFFF3E0),
      border: Border.all(color: const Color(0xFFE59B36)),
      borderRadius: BorderRadius.circular(12),
    ),
    child: Row(children: [
      const Icon(Icons.gpp_bad_outlined, color: Color(0xFFB45309), size: 28),
      const SizedBox(width: 10),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('تم حظر استخدام حسابك', style: TextStyle(fontWeight: FontWeight.w900, color: Color(0xFF7C2D12))),
        const SizedBox(height: 3),
        Text('السبب: ' + (accountSecurity['block_reason']?.toString().trim().isNotEmpty == true
          ? accountSecurity['block_reason'].toString() : 'راجع مركز الدعم للمزيد من التفاصيل'),
          style: const TextStyle(fontSize: 12, color: Color(0xFF7C2D12))),
        const SizedBox(height: 2),
        Text(_blockExpiryLabel(), style: const TextStyle(fontSize: 11, color: Color(0xFF92400E))),
      ])),
      const SizedBox(width: 8),
      FilledButton(
        style: FilledButton.styleFrom(backgroundColor: const Color(0xFFB45309), foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9)),
        onPressed: () => _openSupportCenter(appeal: true),
        child: const Text('تقديم طعن'),
      ),
    ]),
  );

  Future<void> _openSupportCenter({bool appeal = false}) async {
    final reason = accountSecurity['block_reason']?.toString() ?? '';
    final until = accountSecurity['blocked_until']?.toString();
    await Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => SupportCenterPage(
        initialAppeal: appeal,
        banReason: reason,
        blockedUntil: until,
      ),
    ));
  }

  Future<void> _refreshAccount() async {
    await Future.wait([
      _loadProfile(),
      _loadReferralStats(),
      _loadWallet(),
    ]);
  }

  Future<void> _inviteFriends() async {
    if (profileLoading || !await _canUseService('referrals')) return;
    var code = profileData['referral_code']?.toString().trim() ?? '';
    if (code.isEmpty) {
      await _loadProfile();
      code = profileData['referral_code']?.toString().trim() ?? '';
    }
    if (!mounted) return;
    if (code.isEmpty) {
      notice('تعذر العثور على كود الدعوة. حدّث بيانات الحساب وحاول مجدداً.');
      return;
    }
    final message = 'انضم إلى تطبيق Reward واجمع النقاط واستبدلها بتعبئة رصيد هاتفك!\\n'
        'استخدم كود الدعوة الخاص بي عند التسجيل: $code';
    try {
      await Share.share(message, subject: 'دعوة للانضمام إلى Reward');
    } catch (_) {
      if (mounted) notice('تعذرت مشاركة الدعوة. حاول مرة أخرى.');
    }
  }

  Future<void> _loadReferralStats() async {
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) {
      if (mounted) setState(() {
        myReferrals = [];
        referralLoadFailed = false;
      });
      return;
    }
    if (mounted) setState(() => referralsLoading = true);
    try {
      final rows = await Supabase.instance.client
          .from('referrals')
          .select('id,status,created_at')
          .eq('inviter_id', user.id)
          .order('created_at', ascending: false);
      if (!mounted || Supabase.instance.client.auth.currentUser?.id != user.id) return;
      setState(() {
        myReferrals = rows.map((row) => Map<String, dynamic>.from(row as Map)).toList();
        referralLoadFailed = false;
      });
    } catch (_) {
      if (mounted) setState(() => referralLoadFailed = true);
    } finally {
      if (mounted) setState(() => referralsLoading = false);
    }
  }

  Future<void> _editProfile() async {
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null || profileSaving) return;
    final first = TextEditingController(text: profileData['first_name']?.toString() ?? '');
    final last = TextEditingController(text: profileData['last_name']?.toString() ?? '');
    final city = TextEditingController(text: profileData['city']?.toString() ?? '');
    final postal = TextEditingController(text: profileData['postal_code']?.toString() ?? '');
    final birth = TextEditingController(text: profileData['date_of_birth']?.toString() ?? '');
    final formKey = GlobalKey<FormState>();
    final values = await showDialog<Map<String, String>>(
      context: context,
      builder: (dialogContext) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: const Text('تحديث بياناتي'),
          content: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                TextFormField(controller: first, decoration: const InputDecoration(labelText: 'الاسم الشخصي'),
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'أدخل الاسم الشخصي' : null),
                TextFormField(controller: last, decoration: const InputDecoration(labelText: 'النسب'),
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'أدخل النسب' : null),
                TextFormField(controller: birth, decoration: const InputDecoration(labelText: 'تاريخ الازدياد', hintText: 'YYYY-MM-DD'),
                  validator: (v) => (v == null || v.trim().isEmpty || DateTime.tryParse(v.trim()) == null) ? 'أدخل التاريخ بصيغة YYYY-MM-DD' : null),
                TextFormField(controller: city, decoration: const InputDecoration(labelText: 'المدينة'),
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'أدخل المدينة' : null),
                TextFormField(controller: postal, keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'الرمز البريدي'),
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'أدخل الرمز البريدي' : null),
              ]),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('إلغاء')),
            FilledButton(onPressed: () {
              if (formKey.currentState?.validate() != true) return;
              Navigator.pop(dialogContext, {
                'first_name': first.text.trim(),
                'last_name': last.text.trim(),
                'date_of_birth': birth.text.trim(),
                'city': city.text.trim(),
                'postal_code': postal.text.trim(),
              });
            }, child: const Text('حفظ التعديلات')),
          ],
        ),
      ),
    );
    first.dispose(); last.dispose(); city.dispose(); postal.dispose(); birth.dispose();
    if (values == null) return;
    setState(() => profileSaving = true);
    try {
      await Supabase.instance.client.from('profiles').update({
        ...values,
      }).eq('id', user.id).select('id').single();
      await _loadProfile();
      if (mounted) notice('تم تحديث بيانات حسابك بنجاح.');
    } on PostgrestException catch (e) {
      if (mounted) notice('تعذر حفظ البيانات: ${e.message}');
    } catch (_) {
      if (mounted) notice('تعذر حفظ البيانات الآن. حاول مجدداً.');
    } finally {
      if (mounted) setState(() => profileSaving = false);
    }
  }

  Future<void> _showAccountSettings() async {
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) return;
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => Directionality(
        textDirection: TextDirection.rtl,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              const Text('إعدادات الحساب', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
              ListTile(
                leading: const Icon(Icons.lock_reset, color: brandBlue),
                title: const Text('تغيير كلمة المرور'),
                subtitle: const Text('سنرسل رابطاً آمناً إلى بريدك الإلكتروني'),
                onTap: () {
                  Navigator.pop(sheetContext);
                  emailController.text = user.email ?? '';
                  requestPasswordReset();
                },
              ),
              ListTile(
                leading: const Icon(Icons.logout, color: Colors.red),
                title: const Text('تسجيل الخروج'),
                onTap: () {
                  Navigator.pop(sheetContext);
                  signOut();
                },
              ),
            ]),
          ),
        ),
      ),
    );
  }


  Future<void> _loadTasks() async {
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) {
      if (mounted) setState(() {
        availableTasks = [];
        latestTaskCompletions.clear();
      });
      return;
    }
    if (mounted) setState(() => tasksLoading = true);
    try {
      final client = Supabase.instance.client;
      final taskRows = await client
          .from('tasks')
          .select('id,title_ar,description_ar,task_type,reward_points,daily_limit')
          .eq('is_active', true)
          .order('created_at', ascending: false);
      final completionRows = await client
          .from('task_completions')
          .select('task_id,status,completed_at')
          .eq('user_id', user.id)
          .order('completed_at', ascending: false);
      final latest = <String, Map<String, dynamic>>{};
      for (final raw in completionRows) {
        final row = Map<String, dynamic>.from(raw as Map);
        final id = row['task_id']?.toString();
        if (id != null && !latest.containsKey(id)) latest[id] = row;
      }
      if (!mounted || Supabase.instance.client.auth.currentUser?.id != user.id) return;
      setState(() {
        availableTasks = taskRows
            .map((row) => Map<String, dynamic>.from(row as Map))
            .toList();
        latestTaskCompletions
          ..clear()
          ..addAll(latest);
      });
    } catch (_) {
      if (mounted) notice('تعذر تحميل المهام الآن. حاول تحديث الصفحة.');
    } finally {
      if (mounted) setState(() => tasksLoading = false);
    }
  }

  Future<void> _submitTask(String taskId) async {
    if (taskSubmitting || !await _canUseService('tasks')) return;
    setState(() => taskSubmitting = true);
    try {
      await Supabase.instance.client.rpc(
        'submit_task_completion',
        params: {'p_task_id': taskId},
      );
      await _loadTasks();
      await _loadWallet();
      if (mounted) notice('تم تسجيل إنجاز المهمة والتحقق منه حسب نوعها.');
    } on PostgrestException catch (e) {
      if (mounted) {
        final message = e.message.toLowerCase();
        if (message.contains('task_limit_reached') || e.code == '23505') {
          notice('لقد حصلت على مكافأة هذه المهمة بالفعل ضمن الفترة المسموحة.');
        } else if (message.contains('task_not_available') || e.code == 'P0002') {
          notice('هذه المهمة لم تعد متاحة.');
        } else {
          notice('تعذر تسجيل المهمة. حاول مرة أخرى لاحقاً.');
        }
      }
    } catch (_) {
      if (mounted) notice('تعذر الاتصال بالخادم. لم تتم إضافة أي نقاط.');
    } finally {
      if (mounted) setState(() => taskSubmitting = false);
    }
  }

  Future<void> _checkRewardAdmin() async {
    if (Supabase.instance.client.auth.currentUser == null) return;
    try {
      await Supabase.instance.client.rpc('admin_list_topup_requests');
      if (mounted) setState(() => isRewardAdmin = true);
    } catch (_) { if (mounted) setState(() => isRewardAdmin = false); }
  }
  Future<void> _openOfferwall() async {
    if (!await _canUseService('offerwall')) return;
    try {
      final response = await Supabase.instance.client.functions.invoke('offerwall-gg-link');
      final data = response.data;
      if (response.status != 200 || data is! Map || data['url'] is! String) {
        final message = data is Map ? data['message']?.toString() : null;
        notice(message ?? 'تعذر فتح العروض الآن. حاول لاحقاً.');
        return;
      }
      final uri = Uri.tryParse(data['url'] as String);
      if (uri == null || uri.host != 'offerwall.gg') {
        notice('تعذر إنشاء رابط آمن للعروض.');
        return;
      }
      await Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => OfferwallWebViewPage(uri: uri),
      ));
    } on FunctionException catch (e) {
      if (mounted) {
        final details = e.details;
        if (details is Map && details['error'] == 'daily_offer_limit_reached') {
          notice('لقد أكملت الحد اليومي وهو 5 عروض. عُد غداً.');
        } else {
          notice('تعذر الاتصال بخدمة العروض. حاول مجدداً.');
        }
      }
    } catch (_) {
      if (mounted) notice('تعذر فتح العروض الآن. تحقق من اتصال الإنترنت.');
    }
  }

  Future<void> _openTplayad() async {
    if (!await _canUseService('tplayad')) return;
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) {
      notice('يرجى تسجيل الدخول أولاً لفتح عروض TPlayAd.');
      return;
    }
    try {
      // TPlayAd placement ID from the configured server-side postback.
      // Pass the authenticated Supabase user UUID as the stable publisher user ID.
      final uri = Uri.https(
        'app.tplayad.com',
        '/app/iframe/10131/${user.id}',
      );
      await Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => OfferwallWebViewPage(uri: uri),
      ));
    } catch (_) {
      if (mounted) notice('تعذر فتح عروض TPlayAd الآن. حاول مرة أخرى.');
    }
  }

  Future<void> _openTopUp() async {
    if (!await _canUseService('store:mobile_topup')) return;
    await Navigator.of(context).push(MaterialPageRoute(builder: (_) => const TopUpPage()));
    await _loadWallet();
  }
  Future<void> _openAdminTopUps() async {
    await Navigator.of(context).push(MaterialPageRoute(builder: (_) => const AdminTopUpsPage()));
    await _loadWallet();
  }

  void notice(String message) => ScaffoldMessenger.of(context)
      .showSnackBar(SnackBar(content: Text(message)));

  @override
  Widget build(BuildContext context) {
    final user = Supabase.instance.client.auth.currentUser;
    if (isPasswordRecovery) {
      return Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(
          backgroundColor: const Color(0xFFF4F8FF),
          body: SafeArea(child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: passwordRecoveryScreen(),
            ),
          )),
        ),
      );
    }
    if (user == null) {
      return Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(
          backgroundColor: const Color(0xFFF4F8FF),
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
        body: SafeArea(child: Column(children: [
          if (_isAccountBlocked) _securityBanner(),
          Expanded(child: IndexedStack(index: tab, children: pages)),
        ])),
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
      Expanded(child: InkWell(onTap: () => setState(() => tab = 1),
        child: taskCard(Icons.calendar_month, 'المهام اليومية', 'اكتشف المهام المتاحة'))),
      const SizedBox(width: 12),
      Expanded(child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: _inviteFriends,
        child: taskCard(Icons.people, 'ادع أصدقاءك', 'اربح مع أصدقائك'),
      )),
    ]),
    const SizedBox(height: 24),
    const Text('تعبئة رصيد الهاتف', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800)),
    const SizedBox(height: 10),
    Card(color: Colors.white, elevation: 0, child: ListTile(
      leading: const Icon(Icons.phone_android, color: brandBlue),
      title: const Text('اتصالات المغرب • Orange • inwi'),
      subtitle: const Text('طلب تعبئة يدوية ابتداءً من 5 دراهم'),
      trailing: const Icon(Icons.chevron_left),
      onTap: _openTopUp,
    )),
    if (isRewardAdmin) Card(color: Colors.white, elevation: 0, child: ListTile(
      leading: const Icon(Icons.admin_panel_settings, color: brandBlue),
      title: const Text('إدارة طلبات التعبئة'),
      subtitle: const Text('مراجعة الطلبات وتأكيد تنفيذ التعبئة'),
      trailing: const Icon(Icons.chevron_left),
      onTap: _openAdminTopUps,
    )),
    const SizedBox(height: 18), const PrototypeNote(),
  ]);

  Widget tasks() => RefreshIndicator(
    onRefresh: _loadTasks,
    child: ListView(padding: const EdgeInsets.all(20), children: [
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        const Text('المهام', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
        IconButton(onPressed: tasksLoading ? null : _loadTasks,
          icon: const Icon(Icons.refresh_rounded)),
      ]),
      const SizedBox(height: 8),
      const Text('لا تُمنح النقاط إلا بعد تحقق الخادم من الإنجاز.'),
      const SizedBox(height: 14),
      Card(
        color: Colors.white,
        elevation: 0,
        child: ListTile(
          leading: const CircleAvatar(
            backgroundColor: Color(0xFFE7F2FF),
            child: Icon(Icons.card_giftcard_rounded, color: brandBlue),
          ),
          title: const Text('عروض ومكافآت إضافية',
            style: TextStyle(fontWeight: FontWeight.w800)),
          subtitle: const Text('افتح Offerwall.GG واكسب نقاطاً عند إكمال العروض والتحقق منها.'),
          trailing: const Icon(Icons.open_in_new_rounded),
          onTap: _openOfferwall,
        ),
      ),
      Card(
        color: Colors.white,
        elevation: 0,
        child: ListTile(
          leading: const CircleAvatar(
            backgroundColor: Color(0xFFE7F2FF),
            child: Icon(Icons.monetization_on_rounded, color: brandBlue),
          ),
          title: const Text('عروض TPlayAd',
            style: TextStyle(fontWeight: FontWeight.w800)),
          subtitle: const Text('اكتشف عروضاً إضافية واكسب نقاطاً بعد إكمالها والتحقق منها.'),
          trailing: const Icon(Icons.open_in_new_rounded),
          onTap: _openTplayad,
        ),
      ),
      const SizedBox(height: 16),
      if (tasksLoading && availableTasks.isEmpty)
        const Center(child: Padding(padding: EdgeInsets.all(32),
          child: CircularProgressIndicator()))
      else if (availableTasks.isEmpty)
        const Card(color: Colors.white, elevation: 0,
          child: Padding(padding: EdgeInsets.all(24), child: Column(children: [
            Icon(Icons.assignment_outlined, size: 42, color: brandBlue),
            SizedBox(height: 10),
            Text('لا توجد مهام متاحة حالياً',
              style: TextStyle(fontWeight: FontWeight.w700)),
            SizedBox(height: 6),
            Text('ستظهر المهام هنا عند تفعيلها.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.black54)),
          ])))
      else
        ...availableTasks.map((task) {
          final taskId = task['id'].toString();
          final type = task['task_type']?.toString() ?? '';
          final completion = latestTaskCompletions[taskId];
          final status = completion?['status']?.toString();
          final completedAt = completion == null
              ? null
              : DateTime.tryParse(completion['completed_at']?.toString() ?? '')?.toLocal();
          final now = DateTime.now();
          final completedToday = completedAt != null &&
              completedAt.year == now.year &&
              completedAt.month == now.month &&
              completedAt.day == now.day;
          final isDaily = type == 'daily';
          final pending = status == 'pending';
          final approved = status == 'approved' && (!isDaily || completedToday);
          final canClaim = isDaily && !pending && !approved;
          final statusText = pending
              ? 'قيد التحقق'
              : approved
                  ? (isDaily ? 'تم اليوم' : 'مكتملة')
                  : status == 'rejected'
                      ? 'مرفوضة — يمكنك المحاولة لاحقاً'
                      : 'متاحة';
          final typeText = isDaily ? 'مهمة يومية' :
              type == 'video' ? 'مشاهدة إعلان' :
              type == 'survey' ? 'استطلاع' :
              type == 'offer' ? 'عرض' : 'تحدٍ';
          return Card(
            color: Colors.white,
            elevation: 0,
            margin: const EdgeInsets.only(bottom: 12),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Row(children: [
                  Expanded(child: Text(task['title_ar']?.toString() ?? 'مهمة',
                    style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16))),
                  Text('+ ${task['reward_points']} نقطة',
                    style: const TextStyle(color: Colors.green, fontWeight: FontWeight.w800)),
                ]),
                const SizedBox(height: 5),
                Text(task['description_ar']?.toString() ?? typeText,
                  style: const TextStyle(color: Colors.black54)),
                const SizedBox(height: 10),
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  Text(typeText, style: const TextStyle(fontSize: 12, color: Colors.black54)),
                  Text(statusText, style: TextStyle(fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: pending ? Colors.orange : approved ? Colors.green : Colors.blueGrey)),
                ]),
                const SizedBox(height: 10),
                if (canClaim)
                  FilledButton.icon(
                    onPressed: taskSubmitting ? null : () => _submitTask(taskId),
                    icon: const Icon(Icons.verified_outlined),
                    label: const Text('تحقق واحصل على المكافأة'),
                  )
                else if (pending)
                  const OutlinedButton(onPressed: null,
                    child: Text('بانتظار التحقق'))
                else if (approved)
                  const OutlinedButton(onPressed: null,
                    child: Text('تم استلام المكافأة'))
                else
                  const OutlinedButton(onPressed: null,
                    child: Text('يتطلب ربط مزود تحقق موثوق')),
              ]),
            ),
          );
        }),
    ]),
  );

  Widget wallet() => ListView(padding: const EdgeInsets.all(20), children: [
    const Text('المحفظة', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
    const SizedBox(height: 16), balanceCard(), const SizedBox(height: 24),
    Card(color: Colors.white, elevation: 0, child: Padding(padding: const EdgeInsets.all(16), child: Column(children: [
      _walletAmountRow('النقاط المتاحة', points, Colors.green),
      const Divider(),
      _walletAmountRow('النقاط المحجوزة', reservedPoints, Colors.orange),
      const Divider(),
      _walletAmountRow('إجمالي النقاط', points + reservedPoints, brandBlue),
    ]))),
    const SizedBox(height: 18),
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
        final emailCheck = await Supabase.instance.client.functions.invoke(
          'check-signup-email',
          body: {'email': email},
        );
        if (emailCheck.status == 429) {
          if (mounted) notice('تم تجاوز عدد محاولات الفحص. انتظر قليلاً ثم حاول مجدداً.');
          return;
        }
        if (emailCheck.status != 200 || emailCheck.data is! Map) {
          if (mounted) notice('تعذر التحقق من البريد الآن. حاول مجدداً بعد قليل.');
          return;
        }
        if (emailCheck.data['exists'] == true) {
          if (mounted) notice('هذا البريد الإلكتروني مسجل مسبقاً، يرجى تسجيل الدخول أو استعادة كلمة المرور.');
          return;
        }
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
            'referral_code': referralCodeController.text.trim().toUpperCase(),
          },
        );
        if (!mounted) return;
        if (result.session == null) {
          notice('تم إنشاء الطلب. تحقق من بريدك الإلكتروني لتأكيد الحساب ثم سجّل الدخول.');
        } else {
          notice('تم إنشاء حسابك بنجاح');
        }
      } else {
        final result = await auth.signInWithPassword(email: email, password: password);
        if (result.user == null || result.user!.emailConfirmedAt == null) {
          await _signOutWithEvent();
          if (mounted) notice('يجب تأكيد بريدك الإلكتروني أولاً. افتح رسالة التأكيد ثم حاول تسجيل الدخول.');
          return;
        }
        if (!mounted) return;
        notice('تم تسجيل الدخول بنجاح');
      }
      if (mounted) setState(() {});
    } on AuthException catch (e) {
      if (mounted) {
        final message = e.message.toLowerCase();
        if (message.contains('already registered') ||
            message.contains('already exists') ||
            message.contains('user already')) {
          notice('هذا البريد الإلكتروني مسجل مسبقاً، يرجى تسجيل الدخول أو استعادة كلمة المرور.');
        } else {
          notice(e.message);
        }
      }
    } catch (_) {
      if (mounted) notice('تعذر الاتصال الآن. تحقق من الإنترنت وحاول مجدداً.');
    } finally {
      if (mounted) setState(() => authLoading = false);
    }
  }

  Future<void> requestPasswordReset() async {
    final email = emailController.text.trim();
    if (email.isEmpty) {
      notice('أدخل بريدك الإلكتروني أولاً.');
      return;
    }
    setState(() => authLoading = true);
    try {
      await Supabase.instance.client.auth.resetPasswordForEmail(
        email,
        redirectTo: authRedirectUrl,
      );
      if (mounted) notice('إذا كان البريد مسجلاً، فستصلك رسالة لإعادة تعيين كلمة المرور. تحقق من صندوق الوارد والرسائل غير المرغوب فيها.');
    } on AuthException catch (e) {
      if (mounted) notice(e.message);
    } catch (_) {
      if (mounted) notice('تعذر إرسال رابط الاستعادة الآن. تحقق من الإنترنت وحاول مجدداً.');
    } finally {
      if (mounted) setState(() => authLoading = false);
    }
  }

  Future<void> saveNewPassword() async {
    final password = newPasswordController.text;
    if (password.length < 6) {
      notice('كلمة المرور يجب ألا تقل عن 6 أحرف.');
      return;
    }
    if (password != confirmNewPasswordController.text) {
      notice('كلمتا المرور غير متطابقتين.');
      return;
    }
    setState(() => authLoading = true);
    try {
      await Supabase.instance.client.auth.updateUser(
        UserAttributes(password: password),
      );
      await Supabase.instance.client.auth.signOut();
      if (!mounted) return;
      setState(() {
        isPasswordRecovery = false;
        createAccountMode = false;
        authChoiceSelected = true;
      });
      notice('تم تغيير كلمة المرور. يمكنك الآن تسجيل الدخول بها.');
    } on AuthException catch (e) {
      if (mounted) notice(e.message);
    } catch (_) {
      if (mounted) notice('تعذر تغيير كلمة المرور الآن. حاول مجدداً.');
    } finally {
      if (mounted) setState(() => authLoading = false);
    }
  }

  Widget passwordRecoveryScreen() => ListView(
    padding: const EdgeInsets.all(24),
    shrinkWrap: true,
    children: [
      const Icon(Icons.lock_reset_rounded, size: 64, color: brandBlue),
      const SizedBox(height: 18),
      const Text('إعادة تعيين كلمة المرور', textAlign: TextAlign.center,
        style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: Color(0xFF10243D))),
      const SizedBox(height: 10),
      const Text('أدخل كلمة المرور الجديدة لتأمين حسابك.', textAlign: TextAlign.center,
        style: TextStyle(color: Color(0xFF718096))),
      const SizedBox(height: 24),
      TextField(controller: newPasswordController, obscureText: true,
        decoration: const InputDecoration(labelText: 'كلمة المرور الجديدة', prefixIcon: Icon(Icons.lock_outline))),
      const SizedBox(height: 14),
      TextField(controller: confirmNewPasswordController, obscureText: true,
        decoration: const InputDecoration(labelText: 'تأكيد كلمة المرور الجديدة', prefixIcon: Icon(Icons.lock_reset))),
      const SizedBox(height: 22),
      FilledButton(
        onPressed: authLoading ? null : saveNewPassword,
        child: authLoading ? const CircularProgressIndicator(color: Colors.white)
          : const Text('حفظ كلمة المرور الجديدة'),
      ),
    ],
  );

  Future<void> signOut() async {
    try {
      await Supabase.instance.client.auth.signOut();
      if (mounted) {
        setState(() { accountSecurity = {}; });
        notice('تم تسجيل الخروج');
      }
    } catch (_) {
      if (mounted) notice('تعذر تسجيل الخروج. حاول مجدداً.');
    }
  }

  Widget account() {
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null && !authChoiceSelected) return welcomeScreen();
    if (user == null) return authFormScreen();
    final firstName = profileData['first_name']?.toString() ?? '';
    final lastName = profileData['last_name']?.toString() ?? '';
    final fullName = '$firstName $lastName'.trim();
    final referralCode = profileData['referral_code']?.toString() ?? '';
    final rewardedReferrals = myReferrals.where((r) => r['status'] == 'rewarded').length;
    final pendingReferrals = myReferrals.where((r) => r['status'] == 'pending' || r['status'] == 'qualified').length;
    final rejectedReferrals = myReferrals.where((r) => r['status'] == 'rejected').length;

    Widget accountTile(IconData icon, String title, String subtitle, VoidCallback onTap) =>
        Card(
          color: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          child: ListTile(
            leading: Icon(icon, color: brandBlue),
            title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
            subtitle: Text(subtitle),
            trailing: const Icon(Icons.chevron_left_rounded),
            onTap: onTap,
          ),
        );

    return RefreshIndicator(
      onRefresh: _refreshAccount,
      child: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          const Text('حسابي', style: TextStyle(fontSize: 25, fontWeight: FontWeight.w900)),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
                colors: [Color(0xFF071A33), Color(0xFF0756B8), Color(0xFF168BFF)],
              ),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Row(children: [
              Container(
                width: 58, height: 58,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.16),
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white24),
                ),
                child: const Icon(Icons.person_rounded, color: Colors.white, size: 32),
              ),
              const SizedBox(width: 14),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(fullName.isEmpty ? 'مرحباً بك في Reward' : fullName,
                  style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w900)),
                const SizedBox(height: 4),
                Text(user.email ?? 'لا يوجد بريد إلكتروني',
                  style: const TextStyle(color: Colors.white70, fontSize: 12)),
              ])),
              const Icon(Icons.verified_user_outlined, color: Color(0xFF8CE7FF)),
            ]),
          ),
          const SizedBox(height: 18),
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            const Text('المعلومات الشخصية', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            TextButton.icon(
              onPressed: profileSaving ? null : _editProfile,
              icon: const Icon(Icons.edit_outlined, size: 18),
              label: const Text('تعديل'),
            ),
          ]),
          if (profileLoading && !profileLoaded)
            const Center(child: Padding(padding: EdgeInsets.all(20), child: CircularProgressIndicator()))
          else
            Card(
              color: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
              child: Column(children: [
                _profileInfoRow(Icons.person_outline, 'الاسم الشخصي', firstName.isEmpty ? 'غير محدد' : firstName),
                const Divider(height: 1, indent: 58),
                _profileInfoRow(Icons.badge_outlined, 'النسب', lastName.isEmpty ? 'غير محدد' : lastName),
                const Divider(height: 1, indent: 58),
                _profileInfoRow(Icons.email_outlined, 'البريد الإلكتروني', user.email ?? 'غير محدد'),
                const Divider(height: 1, indent: 58),
                _profileInfoRow(Icons.cake_outlined, 'تاريخ الازدياد', profileData['date_of_birth']?.toString() ?? 'غير محدد'),
                const Divider(height: 1, indent: 58),
                _profileInfoRow(Icons.location_city_outlined, 'المدينة', profileData['city']?.toString() ?? 'غير محدد'),
                const Divider(height: 1, indent: 58),
                _profileInfoRow(Icons.markunread_mailbox_outlined, 'الرمز البريدي', profileData['postal_code']?.toString() ?? 'غير محدد'),
              ]),
            ),
          const SizedBox(height: 18),
          const Text('إدارة الحساب', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          accountTile(Icons.edit_note_rounded, 'تحديث البيانات', 'تعديل الاسم ومعلوماتك الشخصية', _editProfile),
          accountTile(Icons.settings_outlined, 'الإعدادات', 'كلمة المرور وإدارة الجلسة', _showAccountSettings),
          accountTile(Icons.support_agent_outlined, 'مركز الدعم', 'إرسال طلب أو متابعة تذاكرك مع فريق الدعم', () => _openSupportCenter()),
          const SizedBox(height: 18),
          const Text('الإحالة', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          Card(
            color: Colors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                const Row(children: [
                  Icon(Icons.card_giftcard_rounded, color: brandBlue),
                  SizedBox(width: 8),
                  Text('كود دعوة الأصدقاء', style: TextStyle(fontWeight: FontWeight.w800)),
                ]),
                const SizedBox(height: 12),
                if (referralCode.isEmpty)
                  const Text('سيظهر كود الإحالة هنا عند تفعيل نظام الإحالة.')
                else
                  Row(children: [
                    Expanded(child: SelectableText(referralCode,
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, letterSpacing: 1.2))),
                    IconButton(
                      tooltip: 'نسخ الكود',
                      onPressed: () async {
                        await Clipboard.setData(ClipboardData(text: referralCode));
                        if (mounted) notice('تم نسخ كود الإحالة.');
                      },
                      icon: const Icon(Icons.copy_rounded, color: brandBlue),
                    ),
                  ]),
                const SizedBox(height: 6),
                const Text('مكافأة الدعوة: 20 نقطة لك و15 نقطة للصديق بعد استيفاء الشروط.',
                  style: TextStyle(color: Colors.black54, fontSize: 12)),
                const SizedBox(height: 12),
                if (referralsLoading)
                  const LinearProgressIndicator(minHeight: 2)
                else ...[
                  Row(children: [
                    Expanded(child: _referralStat('إحالات ناجحة', rewardedReferrals, Icons.check_circle_outline_rounded)),
                    const SizedBox(width: 10),
                    Expanded(child: _referralStat('قيد التأهيل', pendingReferrals, Icons.hourglass_bottom_rounded)),
                  ]),
                  if (referralLoadFailed) ...[
                    const SizedBox(height: 10),
                    Row(children: [
                      const Expanded(child: Text('تعذر تحميل الإحالات. تحقق من الاتصال ثم أعد المحاولة.',
                        style: TextStyle(color: Colors.red, fontSize: 12))),
                      IconButton(
                        tooltip: 'إعادة تحميل الإحالات',
                        onPressed: _loadReferralStats,
                        icon: const Icon(Icons.refresh_rounded, color: brandBlue),
                      ),
                    ]),
                  ] else if (myReferrals.isEmpty) ...[
                    const SizedBox(height: 10),
                    const Text('لا توجد إحالات حتى الآن.',
                      style: TextStyle(color: Colors.black54, fontSize: 12)),
                  ] else ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF7FAFF),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(children: [
                        const Icon(Icons.history_rounded, color: brandBlue),
                        const SizedBox(width: 10),
                        Expanded(child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('آخر إحالة',
                              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
                            const SizedBox(height: 4),
                            Text(
                              myReferrals.first['status'] == 'rewarded' ? 'ناجحة ومكافأتها صُرفت' :
                              myReferrals.first['status'] == 'pending' ? 'قيد التأهيل' :
                              myReferrals.first['status'] == 'qualified' ? 'تم التأهيل' :
                              myReferrals.first['status'] == 'rejected' ? 'غير مؤهلة' : 'الحالة: ${myReferrals.first['status']}',
                              style: const TextStyle(fontSize: 12, color: Colors.black54),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              (DateTime.tryParse(myReferrals.first['created_at']?.toString() ?? '')?.toLocal().toString() ?? '').split('.').first,
                              style: const TextStyle(fontSize: 11, color: Colors.black45),
                            ),
                          ],
                        )),
                      ]),
                    ),
                  ],
                  if (rejectedReferrals > 0) ...[
                    const SizedBox(height: 8),
                    Text('إحالات غير مؤهلة: $rejectedReferrals',
                      style: const TextStyle(color: Colors.black54, fontSize: 12)),
                  ],
                ],
              ]),
            ),
          ),
          const SizedBox(height: 14),
          OutlinedButton.icon(
            onPressed: signOut,
            icon: const Icon(Icons.logout_rounded),
            label: const Text('تسجيل الخروج'),
          ),
        ],
      ),
    );
  }

  Widget _referralStat(String label, int value, IconData icon) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: const Color(0xFFF2F7FF),
      borderRadius: BorderRadius.circular(14),
    ),
    child: Row(children: [
      Icon(icon, color: brandBlue, size: 20),
      const SizedBox(width: 8),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('$value', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 17)),
        Text(label, style: const TextStyle(fontSize: 11, color: Colors.black54)),
      ])),
    ]),
  );

  Widget _profileInfoRow(IconData icon, String label, String value) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
    child: Row(children: [
      Icon(icon, color: brandBlue, size: 20),
      const SizedBox(width: 12),
      Expanded(child: Text(label, style: const TextStyle(color: Colors.black54, fontSize: 13))),
      const SizedBox(width: 8),
      Flexible(child: Text(value, textAlign: TextAlign.left,
        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13))),
    ]),
  );

  Widget welcomeScreen() => LayoutBuilder(
    builder: (context, constraints) {
      final compact = MediaQuery.sizeOf(context).height < 760;
      return SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(22, compact ? 12 : 22, 22, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF168BFF), Color(0xFF54E5FF)],
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  alignment: Alignment.center,
                  child: const Text('R', style: TextStyle(
                    color: Color(0xFF071A33), fontSize: 26, fontWeight: FontWeight.w900,
                  )),
                ),
                const SizedBox(width: 10),
                const Text('REWARD', style: TextStyle(
                  color: Color(0xFF10243D), fontSize: 21, fontWeight: FontWeight.w900,
                  letterSpacing: 2,
                )),
              ],
            ),
            SizedBox(height: compact ? 14 : 24),
            Container(
              height: compact ? 330 : 390,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topRight,
                  end: Alignment.bottomLeft,
                  colors: [Color(0xFF06162D), Color(0xFF0A3768), Color(0xFF087BD8)],
                ),
                borderRadius: BorderRadius.circular(34),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF087BD8).withOpacity(0.22),
                    blurRadius: 30,
                    offset: const Offset(0, 16),
                  ),
                ],
              ),
              child: Stack(
                clipBehavior: Clip.hardEdge,
                children: [
                  Positioned(
                    top: -72, left: -48,
                    child: Container(
                      width: 210, height: 210,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white.withOpacity(0.07), width: 26),
                      ),
                    ),
                  ),
                  Positioned(
                    right: -52, bottom: -72,
                    child: Container(
                      width: 220, height: 220,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: const Color(0xFF54E5FF).withOpacity(0.07),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 26, right: 26,
                    child: _welcomePill(Icons.bolt_rounded, 'اكسب نقاطاً'),
                  ),
                  Positioned(
                    top: 82, left: 24,
                    child: _floatingReward(Icons.stars_rounded, const Color(0xFF54E5FF), 54),
                  ),
                  Positioned(
                    top: 136, right: 0, left: 0,
                    child: Column(
                      children: [
                        Container(
                          width: 118, height: 118,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white.withOpacity(0.09),
                            border: Border.all(color: Colors.white.withOpacity(0.22), width: 1.5),
                            boxShadow: [
                              BoxShadow(color: const Color(0xFF54E5FF).withOpacity(0.18), blurRadius: 34),
                            ],
                          ),
                          child: const Center(
                            child: Icon(Icons.workspace_premium_rounded, size: 66, color: Color(0xFF70E8FF)),
                          ),
                        ),
                        const SizedBox(height: 15),
                        const Text('كل مهمة تقرّبك لمكافأتك',
                          style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800),
                          textAlign: TextAlign.center),
                        const SizedBox(height: 7),
                        Text('اجمع النقاط، وتابع رصيدك، واستمتع بالمزايا',
                          style: TextStyle(color: Colors.white.withOpacity(0.72), fontSize: 12),
                          textAlign: TextAlign.center),
                      ],
                    ),
                  ),
                  Positioned(
                    bottom: 22, right: 22,
                    child: _welcomePill(Icons.card_giftcard_rounded, 'مكافآت بانتظارك'),
                  ),
                  Positioned(
                    bottom: 24, left: 24,
                    child: _floatingReward(Icons.auto_awesome_rounded, const Color(0xFFB4F5FF), 42),
                  ),
                ],
              ),
            ),
            SizedBox(height: compact ? 22 : 30),
            const Text(
              'مرحباً بك في Reward',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 25, fontWeight: FontWeight.w900, color: Color(0xFF10243D)),
            ),
            const SizedBox(height: 8),
            const Text(
              'ابدأ رحلتك واجعل إنجازاتك تستحق المكافأة',
              textAlign: TextAlign.center,
              style: TextStyle(color: Color(0xFF718096), fontSize: 14),
            ),
            const SizedBox(height: 22),
            SizedBox(
              height: 58,
              child: FilledButton(
                onPressed: () => setState(() {
                  createAccountMode = true;
                  authChoiceSelected = true;
                }),
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF087DE0),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(19)),
                  elevation: 0,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: const [
                    Icon(Icons.rocket_launch_rounded, size: 20),
                    SizedBox(width: 10),
                    Text('إنشاء حساب جديد', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 13),
            SizedBox(
              height: 58,
              child: OutlinedButton(
                onPressed: () => setState(() {
                  createAccountMode = false;
                  authChoiceSelected = true;
                }),
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFF0756B8),
                  side: const BorderSide(color: Color(0xFF168BFF), width: 1.4),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(19)),
                  backgroundColor: Colors.white,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: const [
                    Icon(Icons.login_rounded, size: 20),
                    SizedBox(width: 10),
                    Text('تسجيل الدخول', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 18),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: const [
                Icon(Icons.shield_outlined, size: 15, color: Color(0xFF8A9AAF)),
                SizedBox(width: 6),
                Text('تجربة بسيطة وآمنة للبدء', style: TextStyle(color: Color(0xFF8A9AAF), fontSize: 12)),
              ],
            ),
          ],
        ),
      );
    },
  );

  Widget _welcomePill(IconData icon, String label) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
    decoration: BoxDecoration(
      color: Colors.white.withOpacity(0.12),
      borderRadius: BorderRadius.circular(30),
      border: Border.all(color: Colors.white.withOpacity(0.18)),
    ),
    child: Row(mainAxisSize: MainAxisSize.min, children: [
      Icon(icon, size: 16, color: const Color(0xFF70E8FF)),
      const SizedBox(width: 6),
      Text(label, style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700)),
    ]),
  );

  Widget _floatingReward(IconData icon, Color color, double size) => Container(
    width: size, height: size,
    decoration: BoxDecoration(
      color: Colors.white.withOpacity(0.12),
      shape: BoxShape.circle,
      border: Border.all(color: Colors.white.withOpacity(0.20)),
    ),
    child: Icon(icon, color: color, size: size * 0.52),
  );

  Widget authFormScreen() => ListView(
    padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
    children: [
      Align(
        alignment: Alignment.centerRight,
        child: TextButton.icon(
          onPressed: authLoading ? null : () => setState(() => authChoiceSelected = false),
          icon: const Icon(Icons.arrow_forward_rounded),
          label: const Text('رجوع'),
        ),
      ),
      const SizedBox(height: 4),
      Text(
        createAccountMode ? 'إنشاء حساب جديد' : 'مرحباً بعودتك',
        style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: Color(0xFF10243D)),
      ),
      const SizedBox(height: 8),
      Text(
        createAccountMode ? 'أدخل معلوماتك لإنشاء حساب Reward.' : 'سجّل الدخول للمتابعة إلى حسابك.',
        style: const TextStyle(color: Color(0xFF718096), fontSize: 14),
      ),
      const SizedBox(height: 22),
      Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(26),
          boxShadow: [
            BoxShadow(color: const Color(0xFF123B67).withOpacity(0.06), blurRadius: 24, offset: const Offset(0, 8)),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (createAccountMode) ...[
              TextField(
                controller: firstNameController,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(labelText: 'الاسم الأول', prefixIcon: Icon(Icons.person_outline_rounded)),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: lastNameController,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(labelText: 'الاسم الثاني / النسب', prefixIcon: Icon(Icons.person_outline_rounded)),
              ),
              const SizedBox(height: 14),
            ],
            TextField(
              controller: emailController,
              keyboardType: TextInputType.emailAddress,
              autocorrect: false,
              decoration: const InputDecoration(labelText: 'البريد الإلكتروني', prefixIcon: Icon(Icons.email_outlined)),
            ),
            if (createAccountMode) ...[
              const SizedBox(height: 14),
              InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: pickBirthDate,
                child: InputDecorator(
                  decoration: const InputDecoration(labelText: 'تاريخ الازدياد', prefixIcon: Icon(Icons.calendar_month_rounded)),
                  child: Text(
                    selectedBirthDate == null
                        ? 'اختر تاريخ الازدياد'
                        : '${selectedBirthDate!.day.toString().padLeft(2, '0')}/${selectedBirthDate!.month.toString().padLeft(2, '0')}/${selectedBirthDate!.year}',
                  ),
                ),
              ),
              const SizedBox(height: 14),
              DropdownButtonFormField<String>(
                value: selectedCity,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'المدينة', prefixIcon: Icon(Icons.location_city_rounded)),
                hint: const Text('اختر مدينتك'),
                items: moroccanCities.toSet().map((city) => DropdownMenuItem(value: city, child: Text(city))).toList(),
                onChanged: (value) => setState(() => selectedCity = value),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: postalCodeController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'الرمز البريدي', prefixIcon: Icon(Icons.markunread_mailbox_outlined)),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: referralCodeController,
                textCapitalization: TextCapitalization.characters,
                autocorrect: false,
                decoration: const InputDecoration(
                  labelText: 'كود الإحالة (اختياري)',
                  helperText: 'أدخل كود الشخص الذي دعاك إن وجد',
                  prefixIcon: Icon(Icons.card_giftcard_outlined),
                ),
              ),
            ],
            const SizedBox(height: 14),
            TextField(
              controller: passwordController,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'كلمة المرور', prefixIcon: Icon(Icons.lock_outline_rounded)),
            ),
            if (createAccountMode) ...[
              const SizedBox(height: 14),
              TextField(
                controller: confirmPasswordController,
                obscureText: true,
                decoration: const InputDecoration(labelText: 'تأكيد كلمة المرور', prefixIcon: Icon(Icons.lock_reset_rounded)),
              ),
            ],
            const SizedBox(height: 22),
            SizedBox(
              height: 54,
              child: FilledButton(
                onPressed: authLoading ? null : authenticate,
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF087DE0),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  elevation: 0,
                ),
                child: authLoading
                    ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : Text(createAccountMode ? 'إنشاء الحساب' : 'تسجيل الدخول', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
              ),
            ),
            if (!createAccountMode) ...[
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton(
                  onPressed: authLoading ? null : requestPasswordReset,
                  child: const Text('نسيت كلمة المرور؟'),
                ),
              ),
            ],
            const SizedBox(height: 10),
            TextButton(
              onPressed: authLoading ? null : () => setState(() => createAccountMode = !createAccountMode),
              child: Text(createAccountMode ? 'لديك حساب بالفعل؟ سجّل الدخول' : 'ليس لديك حساب؟ أنشئ حساباً جديداً'),
            ),
          ],
        ),
      ),
    ],
  );

  Widget _walletAmountRow(String label, int value, Color color) => Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
    Text(label), Text('$value نقطة', style: TextStyle(fontWeight: FontWeight.w800, color: color)),
  ]);

  Widget balanceCard() => Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      gradient: const LinearGradient(colors: [Color(0xFF168BFF), Color(0xFF0756B8)]),
      borderRadius: BorderRadius.circular(24)),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('النقاط المتاحة', style: TextStyle(color: Colors.white70)),
      const SizedBox(height: 8),
      Text('$points نقطة', style: const TextStyle(color: Colors.white, fontSize: 36, fontWeight: FontWeight.w900)),
      const SizedBox(height: 5),
      Text('محجوز: $reservedPoints نقطة', style: const TextStyle(color: Colors.white70, fontSize: 13)),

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




class SupportCenterPage extends StatefulWidget {
  const SupportCenterPage({
    super.key,
    this.initialAppeal = false,
    this.banReason = '',
    this.blockedUntil,
  });
  final bool initialAppeal;
  final String banReason;
  final String? blockedUntil;

  @override
  State<SupportCenterPage> createState() => _SupportCenterPageState();
}

class _SupportCenterPageState extends State<SupportCenterPage> {
  final subject = TextEditingController();
  final message = TextEditingController();
  List<Map<String, dynamic>> tickets = [];
  bool loading = false;
  bool sending = false;
  bool showForm = false;
  bool existingAppeal = false;

  @override
  void initState() {
    super.initState();
    showForm = widget.initialAppeal;
    if (widget.initialAppeal) {
      subject.text = 'طعن في حظر الحساب';
      final until = widget.blockedUntil == null
          ? 'دائم حتى رفعه من الإدارة'
          : (DateTime.tryParse(widget.blockedUntil!)?.toLocal().toString().split('.').first ?? widget.blockedUntil!);
      message.text = 'أرغب في تقديم طعن على حظر حسابي.\n'
          'سبب الحظر المسجل: ' + (widget.banReason.isEmpty ? 'غير محدد' : widget.banReason) +
          '\nمدة الحظر: ' + until + '\n\nتفاصيل الطعن: ';
    }
    _loadTickets();
  }

  @override
  void dispose() {
    subject.dispose();
    message.dispose();
    super.dispose();
  }

  void _notice(String text) {
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _loadTickets() async {
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) return;
    setState(() => loading = true);
    try {
      final rows = await Supabase.instance.client.from('support_tickets')
        .select('id,subject,message,status,created_at,updated_at')
        .eq('user_id', user.id)
        .order('created_at', ascending: false)
        .limit(50);
      if (!mounted) return;
      tickets = rows.map((row) => Map<String, dynamic>.from(row as Map)).toList();
      existingAppeal = tickets.any((ticket) =>
        ticket['subject'] == 'طعن في حظر الحساب' && ticket['status'] != 'closed');
      if (widget.initialAppeal && existingAppeal) showForm = false;
      setState(() {});
    } catch (e) {
      _notice('تعذر تحميل تذاكر الدعم: ' + e.toString());
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> _createTicket() async {
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null || sending) return;
    final title = subject.text.trim();
    final body = message.text.trim();
    if (title.length < 3 || body.length < 5) {
      _notice('أدخل عنواناً ورسالة واضحة للدعم.');
      return;
    }
    setState(() => sending = true);
    try {
      if (title == 'طعن في حظر الحساب') {
        final duplicate = await Supabase.instance.client.from('support_tickets')
          .select('id').eq('user_id', user.id)
          .eq('subject', 'طعن في حظر الحساب').neq('status', 'closed')
          .limit(1);
        if (duplicate.isNotEmpty) {
          existingAppeal = true;
          showForm = false;
          await _loadTickets();
          _notice('لديك طعن مفتوح بالفعل. يمكنك متابعة التذكرة الموجودة.');
          return;
        }
      }
      await Supabase.instance.client.from('support_tickets').insert({
        'user_id': user.id,
        'subject': title,
        'message': body,
        'status': 'open',
      });
      subject.clear();
      message.clear();
      showForm = false;
      await _loadTickets();
      _notice(title == 'طعن في حظر الحساب'
        ? 'تم إرسال الطعن إلى مركز الدعم بنجاح.'
        : 'تم إرسال طلبك إلى مركز الدعم.');
    } on PostgrestException catch (e) {
      _notice('تعذر إرسال الطلب: ' + e.message);
    } catch (_) {
      _notice('تعذر إرسال الطلب. حاول مجدداً.');
    } finally {
      if (mounted) setState(() => sending = false);
    }
  }

  String _statusLabel(String? value) {
    switch (value) {
      case 'open': return 'مفتوحة';
      case 'in_progress': return 'قيد المعالجة';
      case 'answered': return 'تم الرد';
      case 'closed': return 'مغلقة';
      default: return value ?? '—';
    }
  }

  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: TextDirection.rtl,
    child: Scaffold(
      appBar: AppBar(title: const Text('مركز الدعم')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        if (widget.initialAppeal && existingAppeal)
          Card(color: const Color(0xFFFFF3E0), child: const Padding(
            padding: EdgeInsets.all(14),
            child: Text('لديك طعن مفتوح بالفعل. افتح التذكرة من القائمة لمتابعة الردود.'),
          )),
        if (showForm) Card(
          color: Colors.white,
          child: Padding(padding: const EdgeInsets.all(16), child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(widget.initialAppeal ? 'تقديم طعن على حظر الحساب' : 'إرسال طلب جديد',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
              const SizedBox(height: 12),
              TextField(controller: subject, readOnly: widget.initialAppeal,
                decoration: const InputDecoration(labelText: 'عنوان الطلب', border: OutlineInputBorder())),
              const SizedBox(height: 10),
              TextField(controller: message, minLines: 5, maxLines: 8,
                decoration: const InputDecoration(labelText: 'اكتب رسالتك للدعم', alignLabelWithHint: true,
                  border: OutlineInputBorder())),
              const SizedBox(height: 12),
              FilledButton.icon(onPressed: sending ? null : _createTicket,
                icon: sending ? const SizedBox(width:16,height:16,child:CircularProgressIndicator(strokeWidth:2,color:Colors.white))
                  : const Icon(Icons.send_rounded),
                label: Text(widget.initialAppeal ? 'إرسال الطعن' : 'إرسال الطلب')),
            ],
          )),
        ),
        if (!widget.initialAppeal && !showForm)
          Align(alignment: Alignment.centerRight, child: FilledButton.icon(
            onPressed: () => setState(() => showForm = true),
            icon: const Icon(Icons.add), label: const Text('طلب دعم جديد'))),
        const SizedBox(height: 12),
        const Text('طلباتي السابقة', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
        if (loading) const Padding(padding: EdgeInsets.all(18), child: Center(child: CircularProgressIndicator())),
        if (!loading && tickets.isEmpty)
          const Card(child: Padding(padding: EdgeInsets.all(20), child: Text('لا توجد تذاكر دعم بعد.'))),
        ...tickets.map((ticket) => Card(
          color: Colors.white,
          child: ListTile(
            leading: Icon(ticket['subject'] == 'طعن في حظر الحساب' ? Icons.gpp_bad_outlined : Icons.support_agent,
              color: brandBlue),
            title: Text(ticket['subject']?.toString() ?? 'طلب دعم'),
            subtitle: Text(_statusLabel(ticket['status']?.toString()) + ' • ' +
              (DateTime.tryParse(ticket['created_at']?.toString() ?? '')?.toLocal().toString().split('.').first ?? '')),
            trailing: const Icon(Icons.chevron_left),
            onTap: () => Navigator.of(context).push(MaterialPageRoute(
              builder: (_) => SupportTicketDetailPage(ticket: ticket))),
          ),
        )),
      ]),
    ),
  );
}

class SupportTicketDetailPage extends StatefulWidget {
  const SupportTicketDetailPage({super.key, required this.ticket});
  final Map<String, dynamic> ticket;
  @override
  State<SupportTicketDetailPage> createState() => _SupportTicketDetailPageState();
}

class _SupportTicketDetailPageState extends State<SupportTicketDetailPage> {
  final reply = TextEditingController();
  List<Map<String, dynamic>> messages = [];
  bool loading = false;
  bool sending = false;

  @override
  void initState() { super.initState(); _loadMessages(); }
  @override
  void dispose() { reply.dispose(); super.dispose(); }

  Future<void> _loadMessages() async {
    setState(() => loading = true);
    try {
      final rows = await Supabase.instance.client.from('support_messages')
        .select('id,sender_id,sender_role,body,created_at')
        .eq('ticket_id', widget.ticket['id']).order('created_at');
      if (mounted) setState(() => messages = rows.map((r) => Map<String,dynamic>.from(r as Map)).toList());
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('تعذر تحميل المحادثة: ' + e.toString())));
    } finally { if (mounted) setState(() => loading = false); }
  }

  Future<void> _sendReply() async {
    final text = reply.text.trim();
    if (text.length < 2 || sending || widget.ticket['status'] == 'closed') return;
    setState(() => sending = true);
    try {
      await Supabase.instance.client.rpc('user_reply_support_ticket', params: {
        'p_ticket_id': widget.ticket['id'], 'p_reply': text,
      });
      reply.clear();
      await _loadMessages();
    } on PostgrestException catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تعذر إرسال الرد.')));
    } finally { if (mounted) setState(() => sending = false); }
  }

  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: TextDirection.rtl,
    child: Scaffold(
      appBar: AppBar(title: Text(widget.ticket['subject']?.toString() ?? 'تذكرة الدعم')),
      body: Column(children: [
        Expanded(child: loading ? const Center(child: CircularProgressIndicator())
          : ListView(padding: const EdgeInsets.all(14), children: messages.map((m) {
            final isUser = m['sender_role'] == 'user';
            return Align(alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
              child: Container(
                constraints: const BoxConstraints(maxWidth: 340),
                margin: const EdgeInsets.symmetric(vertical: 5),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: isUser ? const Color(0xFFE7F2FF) : const Color(0xFFE8F5E9),
                  borderRadius: BorderRadius.circular(12)),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(isUser ? 'أنت' : 'الدعم', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 12)),
                  const SizedBox(height: 5),
                  Text(m['body']?.toString() ?? ''),
                  const SizedBox(height: 4),
                  Text(DateTime.tryParse(m['created_at']?.toString() ?? '')?.toLocal().toString().split('.').first ?? '',
                    style: const TextStyle(fontSize: 10, color: Colors.black54)),
                ]),
              ));
          }).toList())),
        if (widget.ticket['status'] != 'closed')
          SafeArea(top: false, child: Padding(padding: const EdgeInsets.all(12), child: Row(children: [
            Expanded(child: TextField(controller: reply, minLines: 1, maxLines: 4,
              decoration: const InputDecoration(hintText: 'اكتب ردك...', border: OutlineInputBorder()))),
            const SizedBox(width: 8),
            IconButton.filled(onPressed: sending ? null : _sendReply,
              icon: sending ? const SizedBox(width:16,height:16,child:CircularProgressIndicator(strokeWidth:2,color:Colors.white))
                : const Icon(Icons.send_rounded)),
          ]))),
      ]),
    ),
  );
}

class OfferwallWebViewPage extends StatefulWidget {
  const OfferwallWebViewPage({super.key, required this.uri});
  final Uri uri;

  @override
  State<OfferwallWebViewPage> createState() => _OfferwallWebViewPageState();
}

class _OfferwallWebViewPageState extends State<OfferwallWebViewPage> {
  late final WebViewController controller;
  int progress = 0;
  bool loadFailed = false;

  @override
  void initState() {
    super.initState();
    controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(const Color(0xFFF8F6FC))
      ..setNavigationDelegate(NavigationDelegate(
        onProgress: (value) {
          if (mounted) setState(() => progress = value);
        },
        onPageStarted: (_) {
          if (mounted) setState(() => loadFailed = false);
        },
        onWebResourceError: (error) {
          if (error.isForMainFrame == true && mounted) {
            setState(() => loadFailed = true);
          }
        },
        onNavigationRequest: (request) {
          final target = Uri.tryParse(request.url);
          if (target == null) return NavigationDecision.prevent;
          if (target.scheme == 'https' || target.scheme == 'http') {
            return NavigationDecision.navigate;
          }
          unawaited(launchUrl(target, mode: LaunchMode.externalApplication));
          return NavigationDecision.prevent;
        },
      ))
      ..loadRequest(widget.uri);
  }

  Future<void> _goBack() async {
    if (await controller.canGoBack()) {
      await controller.goBack();
    } else if (mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: TextDirection.rtl,
    child: Scaffold(
      appBar: AppBar(
        title: const Text('عروض ومكافآت'),
        leading: IconButton(
          tooltip: 'رجوع',
          icon: const Icon(Icons.arrow_back),
          onPressed: _goBack,
        ),
        actions: [
          IconButton(
            tooltip: 'تحديث',
            icon: const Icon(Icons.refresh),
            onPressed: () {
              setState(() {
                progress = 0;
                loadFailed = false;
              });
              controller.reload();
            },
          ),
        ],
        bottom: progress < 100
            ? PreferredSize(
                preferredSize: const Size.fromHeight(3),
                child: LinearProgressIndicator(value: progress / 100),
              )
            : null,
      ),
      body: Stack(
        children: [
          WebViewWidget(controller: controller),
          if (loadFailed)
            Center(
              child: Card(
                margin: const EdgeInsets.all(24),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.wifi_off, size: 40, color: brandBlue),
                      const SizedBox(height: 10),
                      const Text(
                        'تعذر تحميل صفحة العروض. تحقق من اتصال الإنترنت ثم أعد المحاولة.',
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 12),
                      FilledButton.icon(
                        onPressed: () {
                          setState(() {
                            loadFailed = false;
                            progress = 0;
                          });
                          controller.reload();
                        },
                        icon: const Icon(Icons.refresh),
                        label: const Text('إعادة المحاولة'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    ),
  );
}


class TopUpPage extends StatefulWidget {
  const TopUpPage({super.key});
  @override
  State<TopUpPage> createState() => _TopUpPageState();
}
class _TopUpPageState extends State<TopUpPage> {
  static const operators = {'maroc_telecom':'اتصالات المغرب','orange':'Orange','inwi':'inwi'};
  static const amounts = [5,10,20,30,50,100];
  final phone = TextEditingController();
  String operator = 'maroc_telecom';
  int amount = 5;
  bool loading = false;
  List<dynamic> requests = [];
  @override
  void initState() { super.initState(); refresh(); }
  @override
  void dispose() { phone.dispose(); super.dispose(); }
  void msg(String s) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(s)));
  Future<void> refresh() async {
    try {
      final userId = Supabase.instance.client.auth.currentUser?.id;
      if (userId == null) return;
      final rows = await Supabase.instance.client.from('topup_requests')
        .select('id,operator,phone_number,amount_mad,points_reserved,status,created_at')
        .eq('user_id', userId).order('created_at', ascending: false).limit(30);
      if (mounted) setState(() => requests = rows);
    } catch (_) { if (mounted) msg('تعذر تحميل الطلبات.'); }
  }
  Future<void> submit() async {
    if (phone.text.trim().isEmpty) { msg('أدخل رقم الهاتف.'); return; }
    setState(() => loading = true);
    try {
      await Supabase.instance.client.rpc('create_topup_request', params: {
        'p_operator':operator,'p_phone_number':phone.text.trim().replaceAll(' ', ''),'p_amount_mad':amount,
      });
      phone.clear();
      msg('تم إرسال الطلب وحجز نقاطه مؤقتاً في محفظتك.');
      await refresh();
    } on PostgrestException catch (e) { msg(e.message); }
    catch (_) { msg('تعذر إرسال الطلب.'); }
    finally { if (mounted) setState(() => loading = false); }
  }
  String statusText(String s) {
    if (s == 'pending') return 'قيد المراجعة';
    if (s == 'processing') return 'قيد التنفيذ';
    if (s == 'completed') return 'مكتمل';
    if (s == 'rejected') return 'مرفوض';
    if (s == 'cancelled') return 'ملغى';
    return s;
  }
  Future<void> cancelRequest(Map<String, dynamic> request) async {
    setState(() => loading = true);
    try {
      await Supabase.instance.client.rpc('cancel_topup_request', params: {'p_request_id': request['id']});
      msg('تم إلغاء الطلب وإرجاع نقاطه إلى رصيدك المتاح.');
      await refresh();
    } on PostgrestException catch (e) { msg(e.message); }
    catch (_) { msg('تعذر إلغاء الطلب.'); }
    finally { if (mounted) setState(() => loading = false); }
  }
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('طلب تعبئة الهاتف')), 
    body: ListView(padding: const EdgeInsets.all(20), children: [
      Card(color: Colors.white, elevation: 0, child: Padding(padding: const EdgeInsets.all(18),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          const Text('شركة الاتصالات'),
          DropdownButtonFormField<String>(value:operator, items:operators.entries.map((e)=>DropdownMenuItem(value:e.key,child:Text(e.value))).toList(),
            onChanged:loading?null:(v){if(v!=null)setState(()=>operator=v);}),
          const SizedBox(height:12),
          const Text('مبلغ التعبئة'),
          DropdownButtonFormField<int>(value:amount, items:amounts.map((v)=>DropdownMenuItem(value:v,child:Text(v.toString()+' دراهم — '+(v*100).toString()+' نقطة'))).toList(),
            onChanged:loading?null:(v){if(v!=null)setState(()=>amount=v);}),
          const SizedBox(height:12),
          TextField(controller:phone,keyboardType:TextInputType.phone,decoration:const InputDecoration(labelText:'رقم الهاتف',hintText:'06XXXXXXXX',border:OutlineInputBorder())),
          const SizedBox(height:12),
          Text('التكلفة: '+(amount*100).toString()+' نقطة. الحد الأدنى للطلب 500 نقطة، ويُحجز الرصيد عند الإرسال ويُعاد عند الإلغاء أو الرفض.'),
          const SizedBox(height: 8),
          const Text('شروط الصرف: طلب واحد كل 48 ساعة، وتتم مراجعة الطلب خلال مدة تصل إلى 48 ساعة.', style: TextStyle(color: Colors.black54, fontSize: 12)),
          const SizedBox(height:14),
          FilledButton(onPressed:loading?null:submit,child:loading?const CircularProgressIndicator():const Text('إرسال الطلب')),
        ]))),
      const SizedBox(height:20),
      const Text('طلباتي السابقة',style:TextStyle(fontSize:20,fontWeight:FontWeight.w800)),
      if(requests.isEmpty) const Text('لا توجد طلبات بعد.')
      else ...requests.map((raw){
        final r = Map<String, dynamic>.from(raw as Map);
        final pending = r['status'] == 'pending';
        return Card(color:Colors.white,elevation:0,child:ListTile(
          title:Text((operators[r['operator']]??r['operator']).toString()+' • '+r['amount_mad'].toString()+' دراهم'),
          subtitle:Text(r['phone_number'].toString()+'\n'+statusText(r['status'].toString())),
          trailing: pending ? TextButton(onPressed: loading ? null : () => cancelRequest(r), child: const Text('إلغاء الحجز')) : Text(r['points_reserved'].toString()+' نقطة'),
        ));
      }),
    ]),
  );
}

class AdminTopUpsPage extends StatefulWidget {
  const AdminTopUpsPage({super.key});
  @override
  State<AdminTopUpsPage> createState() => _AdminTopUpsPageState();
}
class _AdminTopUpsPageState extends State<AdminTopUpsPage> {
  List<dynamic> requests = [];
  bool loading = false;
  static const operators = {'maroc_telecom':'اتصالات المغرب','orange':'Orange','inwi':'inwi'};
  @override
  void initState(){super.initState();refresh();}
  Future<void> refresh() async {
    try { final rows=await Supabase.instance.client.rpc('admin_list_topup_requests'); if(mounted)setState(()=>requests=rows as List<dynamic>); }
    catch(_){if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('تعذر تحميل الطلبات أو لا توجد صلاحية المشرف.')));}
  }
  Future<void> finish(Map<String,dynamic> r,bool success) async {
    setState(()=>loading=true);
    try {
      await Supabase.instance.client.rpc('admin_finish_topup',params:{
        'p_request_id':r['id'],'p_success':success,'p_admin_note':null,
      });
      await refresh();
      if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(success?'تم إكمال الطلب وخصم النقاط.':'تم رفض الطلب دون خصم.')));
    } on PostgrestException catch(e) {if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(e.message)));}
    catch(_){if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('تعذرت معالجة الطلب.')));}
    finally{if(mounted)setState(()=>loading=false);}
  }
  @override
  Widget build(BuildContext context)=>Scaffold(
    appBar:AppBar(title:const Text('إدارة طلبات التعبئة'),actions:[IconButton(onPressed:loading?null:refresh,icon:const Icon(Icons.refresh))]),
    body:requests.isEmpty?const Center(child:Text('لا توجد طلبات حالياً.'))
    :ListView(padding:const EdgeInsets.all(16),children:requests.map((raw){
      final r=Map<String,dynamic>.from(raw as Map);
      final pending=r['status']=='pending'||r['status']=='processing';
      return Card(color:Colors.white,elevation:0,child:Padding(padding:const EdgeInsets.all(14),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
        Text((operators[r['operator']]??r['operator']).toString()+' • '+r['amount_mad'].toString()+' دراهم',style:const TextStyle(fontWeight:FontWeight.w800)),
        Text('الهاتف: '+r['phone_number'].toString()),
        Text('النقاط عند النجاح: '+r['points_reserved'].toString()),
        Text('الحالة: '+r['status'].toString()),
        if(pending) Row(children:[
          Expanded(child:OutlinedButton(onPressed:loading?null:()=>finish(r,false),child:const Text('رفض الطلب'))),
          const SizedBox(width:8),
          Expanded(child:FilledButton(onPressed:loading?null:()=>finish(r,true),child:const Text('تأكيد التعبئة'))),
        ]),
      ])));
    }).toList()),
  );
}

class PrototypeNote extends StatelessWidget {
  const PrototypeNote({super.key});
  @override
  Widget build(BuildContext context) => const Text(
    'تنبيه: هذه نسخة تجريبية. نقاط الاختبار تُحفظ محلياً على هذا الهاتف فقط، ولا يمكن استبدالها برصيد هاتف أو نقلها إلى حساب.',
    textAlign: TextAlign.center, style: TextStyle(color: Colors.black54, fontSize: 11));
}
).hasMatch(existing)) {
      return existing;
    }
    final random = Random.secure();
    final bytes = List<int>.generate(16, (_) => random.nextInt(256));
    final value = bytes.map((byte) => byte.toRadixString(16).padLeft(2, '0')).join();
    await prefs.setString(key, value);
    return value;
  }

  Future<void> _recordSecurityEvent(String eventType) async {
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) return;
    try {
      final installId = await _deviceInstallId();
      await Supabase.instance.client.functions.invoke(
        'record-security-event',
        body: {
          'event_type': eventType,
          'device_install_id': installId,
          'platform': Platform.operatingSystem,
          'os_version': Platform.operatingSystemVersion,
          'app_version': '0.1.0+1',
          'locale': Platform.localeName,
        },
      ).timeout(const Duration(seconds: 4));
    } catch (_) {
      // Security telemetry must never block login, app use, or logout.
    }
  }

  Future<void> _signOutWithEvent() async {
    await _recordSecurityEvent('logout');
    await Supabase.instance.client.auth.signOut();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed &&
        Supabase.instance.client.auth.currentUser != null) {
      unawaited(_recordSecurityEvent('app_foreground'));
    }
  }

  Future<void> _loadWallet() async {
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) {
      if (!mounted) return;
      setState(() {
        points = 0;
        reservedPoints = 0;
        entries.clear();
      });
      return;
    }

    try {
      final client = Supabase.instance.client;
      final wallet = await client
          .from('wallets')
          .select('available_points,reserved_points')
          .eq('user_id', user.id)
          .maybeSingle();
      final transactions = await client
          .from('wallet_transactions')
          .select('points, transaction_type, description, created_at')
          .eq('user_id', user.id)
          .order('created_at', ascending: false)
          .limit(100);

      final restored = transactions.map((row) => Entry.restore(
        (row['description'] as String?)?.isNotEmpty == true
            ? row['description'] as String
            : (row['transaction_type'] as String? ?? 'معاملة'),
        (row['points'] as num).toInt(),
        DateTime.parse(row['created_at'] as String),
      )).toList();

      if (!mounted || Supabase.instance.client.auth.currentUser?.id != user.id) return;
      setState(() {
        points = (wallet?['available_points'] as num?)?.toInt() ?? 0;
        reservedPoints = (wallet?['reserved_points'] as num?)?.toInt() ?? 0;
        entries
          ..clear()
          ..addAll(restored);
      });
    } catch (_) {
      if (mounted) notice('تعذر تحميل المحفظة السحابية. تحقق من اتصال الإنترنت وحاول تحديث الصفحة.');
    }
  }


  Future<void> _loadProfile() async {
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) {
      if (mounted) setState(() {
        profileData = {};
        profileLoaded = false;
      });
      return;
    }
    if (mounted) setState(() => profileLoading = true);
    try {
      final row = await Supabase.instance.client
          .from('profiles')
          .select('first_name,last_name,date_of_birth,city,postal_code,referral_code')
          .eq('id', user.id)
          .maybeSingle();
      if (!mounted || Supabase.instance.client.auth.currentUser?.id != user.id) return;
      setState(() {
        profileData = row == null ? {} : Map<String, dynamic>.from(row);
        profileLoaded = true;
      });
    } catch (_) {
      if (mounted) notice('تعذر تحميل بيانات الحساب. حاول تحديث الصفحة.');
    } finally {
      if (mounted) setState(() => profileLoading = false);
    }
  }


  Future<void> _loadAccountSecurity() async {
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) {
      if (mounted) setState(() => accountSecurity = {});
      return;
    }
    if (mounted) setState(() => accountSecurityLoading = true);
    try {
      final result = await Supabase.instance.client.rpc('get_my_account_security_status');
      if (!mounted || Supabase.instance.client.auth.currentUser?.id != user.id) return;
      setState(() => accountSecurity = result is Map
          ? Map<String, dynamic>.from(result)
          : <String, dynamic>{'account_status': 'active'});
    } catch (_) {
      if (mounted) notice('تعذر تحميل حالة أمان الحساب.');
    } finally {
      if (mounted) setState(() => accountSecurityLoading = false);
    }
  }

  bool get _isAccountBlocked => accountSecurity['account_status'] == 'blocked';

  Future<bool> _canUseService(String serviceKey) async {
    try {
      final allowed = await Supabase.instance.client.rpc(
        'user_can_access_services',
        params: {'p_service_keys': [serviceKey]},
      );
      if (allowed == true) return true;
      if (mounted) notice('هذه الخدمة مقيّدة على حسابك حالياً. يمكنك التواصل مع الدعم للمراجعة.');
      return false;
    } on PostgrestException catch (e) {
      if (mounted) notice('تعذر التحقق من صلاحية الخدمة: ' + e.message);
      return false;
    } catch (_) {
      if (mounted) notice('تعذر التحقق من صلاحية الخدمة. حاول مجدداً.');
      return false;
    }
  }

  String _blockExpiryLabel() {
    final raw = accountSecurity['blocked_until']?.toString();
    if (raw == null || raw.isEmpty) return 'الحظر دائم حتى مراجعته من الإدارة';
    final until = DateTime.tryParse(raw)?.toLocal();
    if (until == null) return 'حظر مؤقت';
    return 'ينتهي الحظر في ' + until.toString().split('.').first;
  }

  Widget _securityBanner() => Container(
    width: double.infinity,
    margin: const EdgeInsets.fromLTRB(12, 10, 12, 8),
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
    decoration: BoxDecoration(
      color: const Color(0xFFFFF3E0),
      border: Border.all(color: const Color(0xFFE59B36)),
      borderRadius: BorderRadius.circular(12),
    ),
    child: Row(children: [
      const Icon(Icons.gpp_bad_outlined, color: Color(0xFFB45309), size: 28),
      const SizedBox(width: 10),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('تم حظر استخدام حسابك', style: TextStyle(fontWeight: FontWeight.w900, color: Color(0xFF7C2D12))),
        const SizedBox(height: 3),
        Text('السبب: ' + (accountSecurity['block_reason']?.toString().trim().isNotEmpty == true
          ? accountSecurity['block_reason'].toString() : 'راجع مركز الدعم للمزيد من التفاصيل'),
          style: const TextStyle(fontSize: 12, color: Color(0xFF7C2D12))),
        const SizedBox(height: 2),
        Text(_blockExpiryLabel(), style: const TextStyle(fontSize: 11, color: Color(0xFF92400E))),
      ])),
      const SizedBox(width: 8),
      FilledButton(
        style: FilledButton.styleFrom(backgroundColor: const Color(0xFFB45309), foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9)),
        onPressed: () => _openSupportCenter(appeal: true),
        child: const Text('تقديم طعن'),
      ),
    ]),
  );

  Future<void> _openSupportCenter({bool appeal = false}) async {
    final reason = accountSecurity['block_reason']?.toString() ?? '';
    final until = accountSecurity['blocked_until']?.toString();
    await Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => SupportCenterPage(
        initialAppeal: appeal,
        banReason: reason,
        blockedUntil: until,
      ),
    ));
  }

  Future<void> _refreshAccount() async {
    await Future.wait([
      _loadProfile(),
      _loadReferralStats(),
      _loadWallet(),
    ]);
  }

  Future<void> _inviteFriends() async {
    if (profileLoading || !await _canUseService('referrals')) return;
    var code = profileData['referral_code']?.toString().trim() ?? '';
    if (code.isEmpty) {
      await _loadProfile();
      code = profileData['referral_code']?.toString().trim() ?? '';
    }
    if (!mounted) return;
    if (code.isEmpty) {
      notice('تعذر العثور على كود الدعوة. حدّث بيانات الحساب وحاول مجدداً.');
      return;
    }
    final message = 'انضم إلى تطبيق Reward واجمع النقاط واستبدلها بتعبئة رصيد هاتفك!\\n'
        'استخدم كود الدعوة الخاص بي عند التسجيل: $code';
    try {
      await Share.share(message, subject: 'دعوة للانضمام إلى Reward');
    } catch (_) {
      if (mounted) notice('تعذرت مشاركة الدعوة. حاول مرة أخرى.');
    }
  }

  Future<void> _loadReferralStats() async {
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) {
      if (mounted) setState(() {
        myReferrals = [];
        referralLoadFailed = false;
      });
      return;
    }
    if (mounted) setState(() => referralsLoading = true);
    try {
      final rows = await Supabase.instance.client
          .from('referrals')
          .select('id,status,created_at')
          .eq('inviter_id', user.id)
          .order('created_at', ascending: false);
      if (!mounted || Supabase.instance.client.auth.currentUser?.id != user.id) return;
      setState(() {
        myReferrals = rows.map((row) => Map<String, dynamic>.from(row as Map)).toList();
        referralLoadFailed = false;
      });
    } catch (_) {
      if (mounted) setState(() => referralLoadFailed = true);
    } finally {
      if (mounted) setState(() => referralsLoading = false);
    }
  }

  Future<void> _editProfile() async {
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null || profileSaving) return;
    final first = TextEditingController(text: profileData['first_name']?.toString() ?? '');
    final last = TextEditingController(text: profileData['last_name']?.toString() ?? '');
    final city = TextEditingController(text: profileData['city']?.toString() ?? '');
    final postal = TextEditingController(text: profileData['postal_code']?.toString() ?? '');
    final birth = TextEditingController(text: profileData['date_of_birth']?.toString() ?? '');
    final formKey = GlobalKey<FormState>();
    final values = await showDialog<Map<String, String>>(
      context: context,
      builder: (dialogContext) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: const Text('تحديث بياناتي'),
          content: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                TextFormField(controller: first, decoration: const InputDecoration(labelText: 'الاسم الشخصي'),
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'أدخل الاسم الشخصي' : null),
                TextFormField(controller: last, decoration: const InputDecoration(labelText: 'النسب'),
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'أدخل النسب' : null),
                TextFormField(controller: birth, decoration: const InputDecoration(labelText: 'تاريخ الازدياد', hintText: 'YYYY-MM-DD'),
                  validator: (v) => (v == null || v.trim().isEmpty || DateTime.tryParse(v.trim()) == null) ? 'أدخل التاريخ بصيغة YYYY-MM-DD' : null),
                TextFormField(controller: city, decoration: const InputDecoration(labelText: 'المدينة'),
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'أدخل المدينة' : null),
                TextFormField(controller: postal, keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'الرمز البريدي'),
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'أدخل الرمز البريدي' : null),
              ]),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('إلغاء')),
            FilledButton(onPressed: () {
              if (formKey.currentState?.validate() != true) return;
              Navigator.pop(dialogContext, {
                'first_name': first.text.trim(),
                'last_name': last.text.trim(),
                'date_of_birth': birth.text.trim(),
                'city': city.text.trim(),
                'postal_code': postal.text.trim(),
              });
            }, child: const Text('حفظ التعديلات')),
          ],
        ),
      ),
    );
    first.dispose(); last.dispose(); city.dispose(); postal.dispose(); birth.dispose();
    if (values == null) return;
    setState(() => profileSaving = true);
    try {
      await Supabase.instance.client.from('profiles').update({
        ...values,
      }).eq('id', user.id).select('id').single();
      await _loadProfile();
      if (mounted) notice('تم تحديث بيانات حسابك بنجاح.');
    } on PostgrestException catch (e) {
      if (mounted) notice('تعذر حفظ البيانات: ${e.message}');
    } catch (_) {
      if (mounted) notice('تعذر حفظ البيانات الآن. حاول مجدداً.');
    } finally {
      if (mounted) setState(() => profileSaving = false);
    }
  }

  Future<void> _showAccountSettings() async {
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) return;
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => Directionality(
        textDirection: TextDirection.rtl,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              const Text('إعدادات الحساب', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
              ListTile(
                leading: const Icon(Icons.lock_reset, color: brandBlue),
                title: const Text('تغيير كلمة المرور'),
                subtitle: const Text('سنرسل رابطاً آمناً إلى بريدك الإلكتروني'),
                onTap: () {
                  Navigator.pop(sheetContext);
                  emailController.text = user.email ?? '';
                  requestPasswordReset();
                },
              ),
              ListTile(
                leading: const Icon(Icons.logout, color: Colors.red),
                title: const Text('تسجيل الخروج'),
                onTap: () {
                  Navigator.pop(sheetContext);
                  signOut();
                },
              ),
            ]),
          ),
        ),
      ),
    );
  }


  Future<void> _loadTasks() async {
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) {
      if (mounted) setState(() {
        availableTasks = [];
        latestTaskCompletions.clear();
      });
      return;
    }
    if (mounted) setState(() => tasksLoading = true);
    try {
      final client = Supabase.instance.client;
      final taskRows = await client
          .from('tasks')
          .select('id,title_ar,description_ar,task_type,reward_points,daily_limit')
          .eq('is_active', true)
          .order('created_at', ascending: false);
      final completionRows = await client
          .from('task_completions')
          .select('task_id,status,completed_at')
          .eq('user_id', user.id)
          .order('completed_at', ascending: false);
      final latest = <String, Map<String, dynamic>>{};
      for (final raw in completionRows) {
        final row = Map<String, dynamic>.from(raw as Map);
        final id = row['task_id']?.toString();
        if (id != null && !latest.containsKey(id)) latest[id] = row;
      }
      if (!mounted || Supabase.instance.client.auth.currentUser?.id != user.id) return;
      setState(() {
        availableTasks = taskRows
            .map((row) => Map<String, dynamic>.from(row as Map))
            .toList();
        latestTaskCompletions
          ..clear()
          ..addAll(latest);
      });
    } catch (_) {
      if (mounted) notice('تعذر تحميل المهام الآن. حاول تحديث الصفحة.');
    } finally {
      if (mounted) setState(() => tasksLoading = false);
    }
  }

  Future<void> _submitTask(String taskId) async {
    if (taskSubmitting || !await _canUseService('tasks')) return;
    setState(() => taskSubmitting = true);
    try {
      await Supabase.instance.client.rpc(
        'submit_task_completion',
        params: {'p_task_id': taskId},
      );
      await _loadTasks();
      await _loadWallet();
      if (mounted) notice('تم تسجيل إنجاز المهمة والتحقق منه حسب نوعها.');
    } on PostgrestException catch (e) {
      if (mounted) {
        final message = e.message.toLowerCase();
        if (message.contains('task_limit_reached') || e.code == '23505') {
          notice('لقد حصلت على مكافأة هذه المهمة بالفعل ضمن الفترة المسموحة.');
        } else if (message.contains('task_not_available') || e.code == 'P0002') {
          notice('هذه المهمة لم تعد متاحة.');
        } else {
          notice('تعذر تسجيل المهمة. حاول مرة أخرى لاحقاً.');
        }
      }
    } catch (_) {
      if (mounted) notice('تعذر الاتصال بالخادم. لم تتم إضافة أي نقاط.');
    } finally {
      if (mounted) setState(() => taskSubmitting = false);
    }
  }

  Future<void> _checkRewardAdmin() async {
    if (Supabase.instance.client.auth.currentUser == null) return;
    try {
      await Supabase.instance.client.rpc('admin_list_topup_requests');
      if (mounted) setState(() => isRewardAdmin = true);
    } catch (_) { if (mounted) setState(() => isRewardAdmin = false); }
  }
  Future<void> _openOfferwall() async {
    if (!await _canUseService('offerwall')) return;
    try {
      final response = await Supabase.instance.client.functions.invoke('offerwall-gg-link');
      final data = response.data;
      if (response.status != 200 || data is! Map || data['url'] is! String) {
        final message = data is Map ? data['message']?.toString() : null;
        notice(message ?? 'تعذر فتح العروض الآن. حاول لاحقاً.');
        return;
      }
      final uri = Uri.tryParse(data['url'] as String);
      if (uri == null || uri.host != 'offerwall.gg') {
        notice('تعذر إنشاء رابط آمن للعروض.');
        return;
      }
      await Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => OfferwallWebViewPage(uri: uri),
      ));
    } on FunctionException catch (e) {
      if (mounted) {
        final details = e.details;
        if (details is Map && details['error'] == 'daily_offer_limit_reached') {
          notice('لقد أكملت الحد اليومي وهو 5 عروض. عُد غداً.');
        } else {
          notice('تعذر الاتصال بخدمة العروض. حاول مجدداً.');
        }
      }
    } catch (_) {
      if (mounted) notice('تعذر فتح العروض الآن. تحقق من اتصال الإنترنت.');
    }
  }

  Future<void> _openTplayad() async {
    if (!await _canUseService('tplayad')) return;
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) {
      notice('يرجى تسجيل الدخول أولاً لفتح عروض TPlayAd.');
      return;
    }
    try {
      // TPlayAd placement ID from the configured server-side postback.
      // Pass the authenticated Supabase user UUID as the stable publisher user ID.
      final uri = Uri.https(
        'app.tplayad.com',
        '/app/iframe/10131/${user.id}',
      );
      await Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => OfferwallWebViewPage(uri: uri),
      ));
    } catch (_) {
      if (mounted) notice('تعذر فتح عروض TPlayAd الآن. حاول مرة أخرى.');
    }
  }

  Future<void> _openTopUp() async {
    if (!await _canUseService('store:mobile_topup')) return;
    await Navigator.of(context).push(MaterialPageRoute(builder: (_) => const TopUpPage()));
    await _loadWallet();
  }
  Future<void> _openAdminTopUps() async {
    await Navigator.of(context).push(MaterialPageRoute(builder: (_) => const AdminTopUpsPage()));
    await _loadWallet();
  }

  void notice(String message) => ScaffoldMessenger.of(context)
      .showSnackBar(SnackBar(content: Text(message)));

  @override
  Widget build(BuildContext context) {
    final user = Supabase.instance.client.auth.currentUser;
    if (isPasswordRecovery) {
      return Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(
          backgroundColor: const Color(0xFFF4F8FF),
          body: SafeArea(child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: passwordRecoveryScreen(),
            ),
          )),
        ),
      );
    }
    if (user == null) {
      return Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(
          backgroundColor: const Color(0xFFF4F8FF),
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
        body: SafeArea(child: Column(children: [
          if (_isAccountBlocked) _securityBanner(),
          Expanded(child: IndexedStack(index: tab, children: pages)),
        ])),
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
      Expanded(child: InkWell(onTap: () => setState(() => tab = 1),
        child: taskCard(Icons.calendar_month, 'المهام اليومية', 'اكتشف المهام المتاحة'))),
      const SizedBox(width: 12),
      Expanded(child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: _inviteFriends,
        child: taskCard(Icons.people, 'ادع أصدقاءك', 'اربح مع أصدقائك'),
      )),
    ]),
    const SizedBox(height: 24),
    const Text('تعبئة رصيد الهاتف', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800)),
    const SizedBox(height: 10),
    Card(color: Colors.white, elevation: 0, child: ListTile(
      leading: const Icon(Icons.phone_android, color: brandBlue),
      title: const Text('اتصالات المغرب • Orange • inwi'),
      subtitle: const Text('طلب تعبئة يدوية ابتداءً من 5 دراهم'),
      trailing: const Icon(Icons.chevron_left),
      onTap: _openTopUp,
    )),
    if (isRewardAdmin) Card(color: Colors.white, elevation: 0, child: ListTile(
      leading: const Icon(Icons.admin_panel_settings, color: brandBlue),
      title: const Text('إدارة طلبات التعبئة'),
      subtitle: const Text('مراجعة الطلبات وتأكيد تنفيذ التعبئة'),
      trailing: const Icon(Icons.chevron_left),
      onTap: _openAdminTopUps,
    )),
    const SizedBox(height: 18), const PrototypeNote(),
  ]);

  Widget tasks() => RefreshIndicator(
    onRefresh: _loadTasks,
    child: ListView(padding: const EdgeInsets.all(20), children: [
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        const Text('المهام', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
        IconButton(onPressed: tasksLoading ? null : _loadTasks,
          icon: const Icon(Icons.refresh_rounded)),
      ]),
      const SizedBox(height: 8),
      const Text('لا تُمنح النقاط إلا بعد تحقق الخادم من الإنجاز.'),
      const SizedBox(height: 14),
      Card(
        color: Colors.white,
        elevation: 0,
        child: ListTile(
          leading: const CircleAvatar(
            backgroundColor: Color(0xFFE7F2FF),
            child: Icon(Icons.card_giftcard_rounded, color: brandBlue),
          ),
          title: const Text('عروض ومكافآت إضافية',
            style: TextStyle(fontWeight: FontWeight.w800)),
          subtitle: const Text('افتح Offerwall.GG واكسب نقاطاً عند إكمال العروض والتحقق منها.'),
          trailing: const Icon(Icons.open_in_new_rounded),
          onTap: _openOfferwall,
        ),
      ),
      Card(
        color: Colors.white,
        elevation: 0,
        child: ListTile(
          leading: const CircleAvatar(
            backgroundColor: Color(0xFFE7F2FF),
            child: Icon(Icons.monetization_on_rounded, color: brandBlue),
          ),
          title: const Text('عروض TPlayAd',
            style: TextStyle(fontWeight: FontWeight.w800)),
          subtitle: const Text('اكتشف عروضاً إضافية واكسب نقاطاً بعد إكمالها والتحقق منها.'),
          trailing: const Icon(Icons.open_in_new_rounded),
          onTap: _openTplayad,
        ),
      ),
      const SizedBox(height: 16),
      if (tasksLoading && availableTasks.isEmpty)
        const Center(child: Padding(padding: EdgeInsets.all(32),
          child: CircularProgressIndicator()))
      else if (availableTasks.isEmpty)
        const Card(color: Colors.white, elevation: 0,
          child: Padding(padding: EdgeInsets.all(24), child: Column(children: [
            Icon(Icons.assignment_outlined, size: 42, color: brandBlue),
            SizedBox(height: 10),
            Text('لا توجد مهام متاحة حالياً',
              style: TextStyle(fontWeight: FontWeight.w700)),
            SizedBox(height: 6),
            Text('ستظهر المهام هنا عند تفعيلها.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.black54)),
          ])))
      else
        ...availableTasks.map((task) {
          final taskId = task['id'].toString();
          final type = task['task_type']?.toString() ?? '';
          final completion = latestTaskCompletions[taskId];
          final status = completion?['status']?.toString();
          final completedAt = completion == null
              ? null
              : DateTime.tryParse(completion['completed_at']?.toString() ?? '')?.toLocal();
          final now = DateTime.now();
          final completedToday = completedAt != null &&
              completedAt.year == now.year &&
              completedAt.month == now.month &&
              completedAt.day == now.day;
          final isDaily = type == 'daily';
          final pending = status == 'pending';
          final approved = status == 'approved' && (!isDaily || completedToday);
          final canClaim = isDaily && !pending && !approved;
          final statusText = pending
              ? 'قيد التحقق'
              : approved
                  ? (isDaily ? 'تم اليوم' : 'مكتملة')
                  : status == 'rejected'
                      ? 'مرفوضة — يمكنك المحاولة لاحقاً'
                      : 'متاحة';
          final typeText = isDaily ? 'مهمة يومية' :
              type == 'video' ? 'مشاهدة إعلان' :
              type == 'survey' ? 'استطلاع' :
              type == 'offer' ? 'عرض' : 'تحدٍ';
          return Card(
            color: Colors.white,
            elevation: 0,
            margin: const EdgeInsets.only(bottom: 12),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Row(children: [
                  Expanded(child: Text(task['title_ar']?.toString() ?? 'مهمة',
                    style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16))),
                  Text('+ ${task['reward_points']} نقطة',
                    style: const TextStyle(color: Colors.green, fontWeight: FontWeight.w800)),
                ]),
                const SizedBox(height: 5),
                Text(task['description_ar']?.toString() ?? typeText,
                  style: const TextStyle(color: Colors.black54)),
                const SizedBox(height: 10),
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  Text(typeText, style: const TextStyle(fontSize: 12, color: Colors.black54)),
                  Text(statusText, style: TextStyle(fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: pending ? Colors.orange : approved ? Colors.green : Colors.blueGrey)),
                ]),
                const SizedBox(height: 10),
                if (canClaim)
                  FilledButton.icon(
                    onPressed: taskSubmitting ? null : () => _submitTask(taskId),
                    icon: const Icon(Icons.verified_outlined),
                    label: const Text('تحقق واحصل على المكافأة'),
                  )
                else if (pending)
                  const OutlinedButton(onPressed: null,
                    child: Text('بانتظار التحقق'))
                else if (approved)
                  const OutlinedButton(onPressed: null,
                    child: Text('تم استلام المكافأة'))
                else
                  const OutlinedButton(onPressed: null,
                    child: Text('يتطلب ربط مزود تحقق موثوق')),
              ]),
            ),
          );
        }),
    ]),
  );

  Widget wallet() => ListView(padding: const EdgeInsets.all(20), children: [
    const Text('المحفظة', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
    const SizedBox(height: 16), balanceCard(), const SizedBox(height: 24),
    Card(color: Colors.white, elevation: 0, child: Padding(padding: const EdgeInsets.all(16), child: Column(children: [
      _walletAmountRow('النقاط المتاحة', points, Colors.green),
      const Divider(),
      _walletAmountRow('النقاط المحجوزة', reservedPoints, Colors.orange),
      const Divider(),
      _walletAmountRow('إجمالي النقاط', points + reservedPoints, brandBlue),
    ]))),
    const SizedBox(height: 18),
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
        final emailCheck = await Supabase.instance.client.functions.invoke(
          'check-signup-email',
          body: {'email': email},
        );
        if (emailCheck.status == 429) {
          if (mounted) notice('تم تجاوز عدد محاولات الفحص. انتظر قليلاً ثم حاول مجدداً.');
          return;
        }
        if (emailCheck.status != 200 || emailCheck.data is! Map) {
          if (mounted) notice('تعذر التحقق من البريد الآن. حاول مجدداً بعد قليل.');
          return;
        }
        if (emailCheck.data['exists'] == true) {
          if (mounted) notice('هذا البريد الإلكتروني مسجل مسبقاً، يرجى تسجيل الدخول أو استعادة كلمة المرور.');
          return;
        }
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
            'referral_code': referralCodeController.text.trim().toUpperCase(),
          },
        );
        if (!mounted) return;
        if (result.session == null) {
          notice('تم إنشاء الطلب. تحقق من بريدك الإلكتروني لتأكيد الحساب ثم سجّل الدخول.');
        } else {
          notice('تم إنشاء حسابك بنجاح');
        }
      } else {
        final result = await auth.signInWithPassword(email: email, password: password);
        if (result.user == null || result.user!.emailConfirmedAt == null) {
          await _signOutWithEvent();
          if (mounted) notice('يجب تأكيد بريدك الإلكتروني أولاً. افتح رسالة التأكيد ثم حاول تسجيل الدخول.');
          return;
        }
        if (!mounted) return;
        notice('تم تسجيل الدخول بنجاح');
      }
      if (mounted) setState(() {});
    } on AuthException catch (e) {
      if (mounted) {
        final message = e.message.toLowerCase();
        if (message.contains('already registered') ||
            message.contains('already exists') ||
            message.contains('user already')) {
          notice('هذا البريد الإلكتروني مسجل مسبقاً، يرجى تسجيل الدخول أو استعادة كلمة المرور.');
        } else {
          notice(e.message);
        }
      }
    } catch (_) {
      if (mounted) notice('تعذر الاتصال الآن. تحقق من الإنترنت وحاول مجدداً.');
    } finally {
      if (mounted) setState(() => authLoading = false);
    }
  }

  Future<void> requestPasswordReset() async {
    final email = emailController.text.trim();
    if (email.isEmpty) {
      notice('أدخل بريدك الإلكتروني أولاً.');
      return;
    }
    setState(() => authLoading = true);
    try {
      await Supabase.instance.client.auth.resetPasswordForEmail(
        email,
        redirectTo: authRedirectUrl,
      );
      if (mounted) notice('إذا كان البريد مسجلاً، فستصلك رسالة لإعادة تعيين كلمة المرور. تحقق من صندوق الوارد والرسائل غير المرغوب فيها.');
    } on AuthException catch (e) {
      if (mounted) notice(e.message);
    } catch (_) {
      if (mounted) notice('تعذر إرسال رابط الاستعادة الآن. تحقق من الإنترنت وحاول مجدداً.');
    } finally {
      if (mounted) setState(() => authLoading = false);
    }
  }

  Future<void> saveNewPassword() async {
    final password = newPasswordController.text;
    if (password.length < 6) {
      notice('كلمة المرور يجب ألا تقل عن 6 أحرف.');
      return;
    }
    if (password != confirmNewPasswordController.text) {
      notice('كلمتا المرور غير متطابقتين.');
      return;
    }
    setState(() => authLoading = true);
    try {
      await Supabase.instance.client.auth.updateUser(
        UserAttributes(password: password),
      );
      await Supabase.instance.client.auth.signOut();
      if (!mounted) return;
      setState(() {
        isPasswordRecovery = false;
        createAccountMode = false;
        authChoiceSelected = true;
      });
      notice('تم تغيير كلمة المرور. يمكنك الآن تسجيل الدخول بها.');
    } on AuthException catch (e) {
      if (mounted) notice(e.message);
    } catch (_) {
      if (mounted) notice('تعذر تغيير كلمة المرور الآن. حاول مجدداً.');
    } finally {
      if (mounted) setState(() => authLoading = false);
    }
  }

  Widget passwordRecoveryScreen() => ListView(
    padding: const EdgeInsets.all(24),
    shrinkWrap: true,
    children: [
      const Icon(Icons.lock_reset_rounded, size: 64, color: brandBlue),
      const SizedBox(height: 18),
      const Text('إعادة تعيين كلمة المرور', textAlign: TextAlign.center,
        style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: Color(0xFF10243D))),
      const SizedBox(height: 10),
      const Text('أدخل كلمة المرور الجديدة لتأمين حسابك.', textAlign: TextAlign.center,
        style: TextStyle(color: Color(0xFF718096))),
      const SizedBox(height: 24),
      TextField(controller: newPasswordController, obscureText: true,
        decoration: const InputDecoration(labelText: 'كلمة المرور الجديدة', prefixIcon: Icon(Icons.lock_outline))),
      const SizedBox(height: 14),
      TextField(controller: confirmNewPasswordController, obscureText: true,
        decoration: const InputDecoration(labelText: 'تأكيد كلمة المرور الجديدة', prefixIcon: Icon(Icons.lock_reset))),
      const SizedBox(height: 22),
      FilledButton(
        onPressed: authLoading ? null : saveNewPassword,
        child: authLoading ? const CircularProgressIndicator(color: Colors.white)
          : const Text('حفظ كلمة المرور الجديدة'),
      ),
    ],
  );

  Future<void> signOut() async {
    try {
      await Supabase.instance.client.auth.signOut();
      if (mounted) {
        setState(() { accountSecurity = {}; });
        notice('تم تسجيل الخروج');
      }
    } catch (_) {
      if (mounted) notice('تعذر تسجيل الخروج. حاول مجدداً.');
    }
  }

  Widget account() {
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null && !authChoiceSelected) return welcomeScreen();
    if (user == null) return authFormScreen();
    final firstName = profileData['first_name']?.toString() ?? '';
    final lastName = profileData['last_name']?.toString() ?? '';
    final fullName = '$firstName $lastName'.trim();
    final referralCode = profileData['referral_code']?.toString() ?? '';
    final rewardedReferrals = myReferrals.where((r) => r['status'] == 'rewarded').length;
    final pendingReferrals = myReferrals.where((r) => r['status'] == 'pending' || r['status'] == 'qualified').length;
    final rejectedReferrals = myReferrals.where((r) => r['status'] == 'rejected').length;

    Widget accountTile(IconData icon, String title, String subtitle, VoidCallback onTap) =>
        Card(
          color: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          child: ListTile(
            leading: Icon(icon, color: brandBlue),
            title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
            subtitle: Text(subtitle),
            trailing: const Icon(Icons.chevron_left_rounded),
            onTap: onTap,
          ),
        );

    return RefreshIndicator(
      onRefresh: _refreshAccount,
      child: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          const Text('حسابي', style: TextStyle(fontSize: 25, fontWeight: FontWeight.w900)),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
                colors: [Color(0xFF071A33), Color(0xFF0756B8), Color(0xFF168BFF)],
              ),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Row(children: [
              Container(
                width: 58, height: 58,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.16),
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white24),
                ),
                child: const Icon(Icons.person_rounded, color: Colors.white, size: 32),
              ),
              const SizedBox(width: 14),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(fullName.isEmpty ? 'مرحباً بك في Reward' : fullName,
                  style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w900)),
                const SizedBox(height: 4),
                Text(user.email ?? 'لا يوجد بريد إلكتروني',
                  style: const TextStyle(color: Colors.white70, fontSize: 12)),
              ])),
              const Icon(Icons.verified_user_outlined, color: Color(0xFF8CE7FF)),
            ]),
          ),
          const SizedBox(height: 18),
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            const Text('المعلومات الشخصية', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            TextButton.icon(
              onPressed: profileSaving ? null : _editProfile,
              icon: const Icon(Icons.edit_outlined, size: 18),
              label: const Text('تعديل'),
            ),
          ]),
          if (profileLoading && !profileLoaded)
            const Center(child: Padding(padding: EdgeInsets.all(20), child: CircularProgressIndicator()))
          else
            Card(
              color: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
              child: Column(children: [
                _profileInfoRow(Icons.person_outline, 'الاسم الشخصي', firstName.isEmpty ? 'غير محدد' : firstName),
                const Divider(height: 1, indent: 58),
                _profileInfoRow(Icons.badge_outlined, 'النسب', lastName.isEmpty ? 'غير محدد' : lastName),
                const Divider(height: 1, indent: 58),
                _profileInfoRow(Icons.email_outlined, 'البريد الإلكتروني', user.email ?? 'غير محدد'),
                const Divider(height: 1, indent: 58),
                _profileInfoRow(Icons.cake_outlined, 'تاريخ الازدياد', profileData['date_of_birth']?.toString() ?? 'غير محدد'),
                const Divider(height: 1, indent: 58),
                _profileInfoRow(Icons.location_city_outlined, 'المدينة', profileData['city']?.toString() ?? 'غير محدد'),
                const Divider(height: 1, indent: 58),
                _profileInfoRow(Icons.markunread_mailbox_outlined, 'الرمز البريدي', profileData['postal_code']?.toString() ?? 'غير محدد'),
              ]),
            ),
          const SizedBox(height: 18),
          const Text('إدارة الحساب', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          accountTile(Icons.edit_note_rounded, 'تحديث البيانات', 'تعديل الاسم ومعلوماتك الشخصية', _editProfile),
          accountTile(Icons.settings_outlined, 'الإعدادات', 'كلمة المرور وإدارة الجلسة', _showAccountSettings),
          accountTile(Icons.support_agent_outlined, 'مركز الدعم', 'إرسال طلب أو متابعة تذاكرك مع فريق الدعم', () => _openSupportCenter()),
          const SizedBox(height: 18),
          const Text('الإحالة', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          Card(
            color: Colors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                const Row(children: [
                  Icon(Icons.card_giftcard_rounded, color: brandBlue),
                  SizedBox(width: 8),
                  Text('كود دعوة الأصدقاء', style: TextStyle(fontWeight: FontWeight.w800)),
                ]),
                const SizedBox(height: 12),
                if (referralCode.isEmpty)
                  const Text('سيظهر كود الإحالة هنا عند تفعيل نظام الإحالة.')
                else
                  Row(children: [
                    Expanded(child: SelectableText(referralCode,
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, letterSpacing: 1.2))),
                    IconButton(
                      tooltip: 'نسخ الكود',
                      onPressed: () async {
                        await Clipboard.setData(ClipboardData(text: referralCode));
                        if (mounted) notice('تم نسخ كود الإحالة.');
                      },
                      icon: const Icon(Icons.copy_rounded, color: brandBlue),
                    ),
                  ]),
                const SizedBox(height: 6),
                const Text('مكافأة الدعوة: 20 نقطة لك و15 نقطة للصديق بعد استيفاء الشروط.',
                  style: TextStyle(color: Colors.black54, fontSize: 12)),
                const SizedBox(height: 12),
                if (referralsLoading)
                  const LinearProgressIndicator(minHeight: 2)
                else ...[
                  Row(children: [
                    Expanded(child: _referralStat('إحالات ناجحة', rewardedReferrals, Icons.check_circle_outline_rounded)),
                    const SizedBox(width: 10),
                    Expanded(child: _referralStat('قيد التأهيل', pendingReferrals, Icons.hourglass_bottom_rounded)),
                  ]),
                  if (referralLoadFailed) ...[
                    const SizedBox(height: 10),
                    Row(children: [
                      const Expanded(child: Text('تعذر تحميل الإحالات. تحقق من الاتصال ثم أعد المحاولة.',
                        style: TextStyle(color: Colors.red, fontSize: 12))),
                      IconButton(
                        tooltip: 'إعادة تحميل الإحالات',
                        onPressed: _loadReferralStats,
                        icon: const Icon(Icons.refresh_rounded, color: brandBlue),
                      ),
                    ]),
                  ] else if (myReferrals.isEmpty) ...[
                    const SizedBox(height: 10),
                    const Text('لا توجد إحالات حتى الآن.',
                      style: TextStyle(color: Colors.black54, fontSize: 12)),
                  ] else ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF7FAFF),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(children: [
                        const Icon(Icons.history_rounded, color: brandBlue),
                        const SizedBox(width: 10),
                        Expanded(child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('آخر إحالة',
                              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
                            const SizedBox(height: 4),
                            Text(
                              myReferrals.first['status'] == 'rewarded' ? 'ناجحة ومكافأتها صُرفت' :
                              myReferrals.first['status'] == 'pending' ? 'قيد التأهيل' :
                              myReferrals.first['status'] == 'qualified' ? 'تم التأهيل' :
                              myReferrals.first['status'] == 'rejected' ? 'غير مؤهلة' : 'الحالة: ${myReferrals.first['status']}',
                              style: const TextStyle(fontSize: 12, color: Colors.black54),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              (DateTime.tryParse(myReferrals.first['created_at']?.toString() ?? '')?.toLocal().toString() ?? '').split('.').first,
                              style: const TextStyle(fontSize: 11, color: Colors.black45),
                            ),
                          ],
                        )),
                      ]),
                    ),
                  ],
                  if (rejectedReferrals > 0) ...[
                    const SizedBox(height: 8),
                    Text('إحالات غير مؤهلة: $rejectedReferrals',
                      style: const TextStyle(color: Colors.black54, fontSize: 12)),
                  ],
                ],
              ]),
            ),
          ),
          const SizedBox(height: 14),
          OutlinedButton.icon(
            onPressed: signOut,
            icon: const Icon(Icons.logout_rounded),
            label: const Text('تسجيل الخروج'),
          ),
        ],
      ),
    );
  }

  Widget _referralStat(String label, int value, IconData icon) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: const Color(0xFFF2F7FF),
      borderRadius: BorderRadius.circular(14),
    ),
    child: Row(children: [
      Icon(icon, color: brandBlue, size: 20),
      const SizedBox(width: 8),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('$value', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 17)),
        Text(label, style: const TextStyle(fontSize: 11, color: Colors.black54)),
      ])),
    ]),
  );

  Widget _profileInfoRow(IconData icon, String label, String value) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
    child: Row(children: [
      Icon(icon, color: brandBlue, size: 20),
      const SizedBox(width: 12),
      Expanded(child: Text(label, style: const TextStyle(color: Colors.black54, fontSize: 13))),
      const SizedBox(width: 8),
      Flexible(child: Text(value, textAlign: TextAlign.left,
        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13))),
    ]),
  );

  Widget welcomeScreen() => LayoutBuilder(
    builder: (context, constraints) {
      final compact = MediaQuery.sizeOf(context).height < 760;
      return SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(22, compact ? 12 : 22, 22, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF168BFF), Color(0xFF54E5FF)],
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  alignment: Alignment.center,
                  child: const Text('R', style: TextStyle(
                    color: Color(0xFF071A33), fontSize: 26, fontWeight: FontWeight.w900,
                  )),
                ),
                const SizedBox(width: 10),
                const Text('REWARD', style: TextStyle(
                  color: Color(0xFF10243D), fontSize: 21, fontWeight: FontWeight.w900,
                  letterSpacing: 2,
                )),
              ],
            ),
            SizedBox(height: compact ? 14 : 24),
            Container(
              height: compact ? 330 : 390,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topRight,
                  end: Alignment.bottomLeft,
                  colors: [Color(0xFF06162D), Color(0xFF0A3768), Color(0xFF087BD8)],
                ),
                borderRadius: BorderRadius.circular(34),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF087BD8).withOpacity(0.22),
                    blurRadius: 30,
                    offset: const Offset(0, 16),
                  ),
                ],
              ),
              child: Stack(
                clipBehavior: Clip.hardEdge,
                children: [
                  Positioned(
                    top: -72, left: -48,
                    child: Container(
                      width: 210, height: 210,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white.withOpacity(0.07), width: 26),
                      ),
                    ),
                  ),
                  Positioned(
                    right: -52, bottom: -72,
                    child: Container(
                      width: 220, height: 220,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: const Color(0xFF54E5FF).withOpacity(0.07),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 26, right: 26,
                    child: _welcomePill(Icons.bolt_rounded, 'اكسب نقاطاً'),
                  ),
                  Positioned(
                    top: 82, left: 24,
                    child: _floatingReward(Icons.stars_rounded, const Color(0xFF54E5FF), 54),
                  ),
                  Positioned(
                    top: 136, right: 0, left: 0,
                    child: Column(
                      children: [
                        Container(
                          width: 118, height: 118,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white.withOpacity(0.09),
                            border: Border.all(color: Colors.white.withOpacity(0.22), width: 1.5),
                            boxShadow: [
                              BoxShadow(color: const Color(0xFF54E5FF).withOpacity(0.18), blurRadius: 34),
                            ],
                          ),
                          child: const Center(
                            child: Icon(Icons.workspace_premium_rounded, size: 66, color: Color(0xFF70E8FF)),
                          ),
                        ),
                        const SizedBox(height: 15),
                        const Text('كل مهمة تقرّبك لمكافأتك',
                          style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800),
                          textAlign: TextAlign.center),
                        const SizedBox(height: 7),
                        Text('اجمع النقاط، وتابع رصيدك، واستمتع بالمزايا',
                          style: TextStyle(color: Colors.white.withOpacity(0.72), fontSize: 12),
                          textAlign: TextAlign.center),
                      ],
                    ),
                  ),
                  Positioned(
                    bottom: 22, right: 22,
                    child: _welcomePill(Icons.card_giftcard_rounded, 'مكافآت بانتظارك'),
                  ),
                  Positioned(
                    bottom: 24, left: 24,
                    child: _floatingReward(Icons.auto_awesome_rounded, const Color(0xFFB4F5FF), 42),
                  ),
                ],
              ),
            ),
            SizedBox(height: compact ? 22 : 30),
            const Text(
              'مرحباً بك في Reward',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 25, fontWeight: FontWeight.w900, color: Color(0xFF10243D)),
            ),
            const SizedBox(height: 8),
            const Text(
              'ابدأ رحلتك واجعل إنجازاتك تستحق المكافأة',
              textAlign: TextAlign.center,
              style: TextStyle(color: Color(0xFF718096), fontSize: 14),
            ),
            const SizedBox(height: 22),
            SizedBox(
              height: 58,
              child: FilledButton(
                onPressed: () => setState(() {
                  createAccountMode = true;
                  authChoiceSelected = true;
                }),
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF087DE0),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(19)),
                  elevation: 0,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: const [
                    Icon(Icons.rocket_launch_rounded, size: 20),
                    SizedBox(width: 10),
                    Text('إنشاء حساب جديد', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 13),
            SizedBox(
              height: 58,
              child: OutlinedButton(
                onPressed: () => setState(() {
                  createAccountMode = false;
                  authChoiceSelected = true;
                }),
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFF0756B8),
                  side: const BorderSide(color: Color(0xFF168BFF), width: 1.4),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(19)),
                  backgroundColor: Colors.white,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: const [
                    Icon(Icons.login_rounded, size: 20),
                    SizedBox(width: 10),
                    Text('تسجيل الدخول', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 18),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: const [
                Icon(Icons.shield_outlined, size: 15, color: Color(0xFF8A9AAF)),
                SizedBox(width: 6),
                Text('تجربة بسيطة وآمنة للبدء', style: TextStyle(color: Color(0xFF8A9AAF), fontSize: 12)),
              ],
            ),
          ],
        ),
      );
    },
  );

  Widget _welcomePill(IconData icon, String label) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
    decoration: BoxDecoration(
      color: Colors.white.withOpacity(0.12),
      borderRadius: BorderRadius.circular(30),
      border: Border.all(color: Colors.white.withOpacity(0.18)),
    ),
    child: Row(mainAxisSize: MainAxisSize.min, children: [
      Icon(icon, size: 16, color: const Color(0xFF70E8FF)),
      const SizedBox(width: 6),
      Text(label, style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700)),
    ]),
  );

  Widget _floatingReward(IconData icon, Color color, double size) => Container(
    width: size, height: size,
    decoration: BoxDecoration(
      color: Colors.white.withOpacity(0.12),
      shape: BoxShape.circle,
      border: Border.all(color: Colors.white.withOpacity(0.20)),
    ),
    child: Icon(icon, color: color, size: size * 0.52),
  );

  Widget authFormScreen() => ListView(
    padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
    children: [
      Align(
        alignment: Alignment.centerRight,
        child: TextButton.icon(
          onPressed: authLoading ? null : () => setState(() => authChoiceSelected = false),
          icon: const Icon(Icons.arrow_forward_rounded),
          label: const Text('رجوع'),
        ),
      ),
      const SizedBox(height: 4),
      Text(
        createAccountMode ? 'إنشاء حساب جديد' : 'مرحباً بعودتك',
        style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: Color(0xFF10243D)),
      ),
      const SizedBox(height: 8),
      Text(
        createAccountMode ? 'أدخل معلوماتك لإنشاء حساب Reward.' : 'سجّل الدخول للمتابعة إلى حسابك.',
        style: const TextStyle(color: Color(0xFF718096), fontSize: 14),
      ),
      const SizedBox(height: 22),
      Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(26),
          boxShadow: [
            BoxShadow(color: const Color(0xFF123B67).withOpacity(0.06), blurRadius: 24, offset: const Offset(0, 8)),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (createAccountMode) ...[
              TextField(
                controller: firstNameController,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(labelText: 'الاسم الأول', prefixIcon: Icon(Icons.person_outline_rounded)),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: lastNameController,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(labelText: 'الاسم الثاني / النسب', prefixIcon: Icon(Icons.person_outline_rounded)),
              ),
              const SizedBox(height: 14),
            ],
            TextField(
              controller: emailController,
              keyboardType: TextInputType.emailAddress,
              autocorrect: false,
              decoration: const InputDecoration(labelText: 'البريد الإلكتروني', prefixIcon: Icon(Icons.email_outlined)),
            ),
            if (createAccountMode) ...[
              const SizedBox(height: 14),
              InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: pickBirthDate,
                child: InputDecorator(
                  decoration: const InputDecoration(labelText: 'تاريخ الازدياد', prefixIcon: Icon(Icons.calendar_month_rounded)),
                  child: Text(
                    selectedBirthDate == null
                        ? 'اختر تاريخ الازدياد'
                        : '${selectedBirthDate!.day.toString().padLeft(2, '0')}/${selectedBirthDate!.month.toString().padLeft(2, '0')}/${selectedBirthDate!.year}',
                  ),
                ),
              ),
              const SizedBox(height: 14),
              DropdownButtonFormField<String>(
                value: selectedCity,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'المدينة', prefixIcon: Icon(Icons.location_city_rounded)),
                hint: const Text('اختر مدينتك'),
                items: moroccanCities.toSet().map((city) => DropdownMenuItem(value: city, child: Text(city))).toList(),
                onChanged: (value) => setState(() => selectedCity = value),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: postalCodeController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'الرمز البريدي', prefixIcon: Icon(Icons.markunread_mailbox_outlined)),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: referralCodeController,
                textCapitalization: TextCapitalization.characters,
                autocorrect: false,
                decoration: const InputDecoration(
                  labelText: 'كود الإحالة (اختياري)',
                  helperText: 'أدخل كود الشخص الذي دعاك إن وجد',
                  prefixIcon: Icon(Icons.card_giftcard_outlined),
                ),
              ),
            ],
            const SizedBox(height: 14),
            TextField(
              controller: passwordController,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'كلمة المرور', prefixIcon: Icon(Icons.lock_outline_rounded)),
            ),
            if (createAccountMode) ...[
              const SizedBox(height: 14),
              TextField(
                controller: confirmPasswordController,
                obscureText: true,
                decoration: const InputDecoration(labelText: 'تأكيد كلمة المرور', prefixIcon: Icon(Icons.lock_reset_rounded)),
              ),
            ],
            const SizedBox(height: 22),
            SizedBox(
              height: 54,
              child: FilledButton(
                onPressed: authLoading ? null : authenticate,
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF087DE0),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  elevation: 0,
                ),
                child: authLoading
                    ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : Text(createAccountMode ? 'إنشاء الحساب' : 'تسجيل الدخول', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
              ),
            ),
            if (!createAccountMode) ...[
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton(
                  onPressed: authLoading ? null : requestPasswordReset,
                  child: const Text('نسيت كلمة المرور؟'),
                ),
              ),
            ],
            const SizedBox(height: 10),
            TextButton(
              onPressed: authLoading ? null : () => setState(() => createAccountMode = !createAccountMode),
              child: Text(createAccountMode ? 'لديك حساب بالفعل؟ سجّل الدخول' : 'ليس لديك حساب؟ أنشئ حساباً جديداً'),
            ),
          ],
        ),
      ),
    ],
  );

  Widget _walletAmountRow(String label, int value, Color color) => Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
    Text(label), Text('$value نقطة', style: TextStyle(fontWeight: FontWeight.w800, color: color)),
  ]);

  Widget balanceCard() => Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      gradient: const LinearGradient(colors: [Color(0xFF168BFF), Color(0xFF0756B8)]),
      borderRadius: BorderRadius.circular(24)),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('النقاط المتاحة', style: TextStyle(color: Colors.white70)),
      const SizedBox(height: 8),
      Text('$points نقطة', style: const TextStyle(color: Colors.white, fontSize: 36, fontWeight: FontWeight.w900)),
      const SizedBox(height: 5),
      Text('محجوز: $reservedPoints نقطة', style: const TextStyle(color: Colors.white70, fontSize: 13)),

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




class SupportCenterPage extends StatefulWidget {
  const SupportCenterPage({
    super.key,
    this.initialAppeal = false,
    this.banReason = '',
    this.blockedUntil,
  });
  final bool initialAppeal;
  final String banReason;
  final String? blockedUntil;

  @override
  State<SupportCenterPage> createState() => _SupportCenterPageState();
}

class _SupportCenterPageState extends State<SupportCenterPage> {
  final subject = TextEditingController();
  final message = TextEditingController();
  List<Map<String, dynamic>> tickets = [];
  bool loading = false;
  bool sending = false;
  bool showForm = false;
  bool existingAppeal = false;

  @override
  void initState() {
    super.initState();
    showForm = widget.initialAppeal;
    if (widget.initialAppeal) {
      subject.text = 'طعن في حظر الحساب';
      final until = widget.blockedUntil == null
          ? 'دائم حتى رفعه من الإدارة'
          : (DateTime.tryParse(widget.blockedUntil!)?.toLocal().toString().split('.').first ?? widget.blockedUntil!);
      message.text = 'أرغب في تقديم طعن على حظر حسابي.\n'
          'سبب الحظر المسجل: ' + (widget.banReason.isEmpty ? 'غير محدد' : widget.banReason) +
          '\nمدة الحظر: ' + until + '\n\nتفاصيل الطعن: ';
    }
    _loadTickets();
  }

  @override
  void dispose() {
    subject.dispose();
    message.dispose();
    super.dispose();
  }

  void _notice(String text) {
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _loadTickets() async {
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) return;
    setState(() => loading = true);
    try {
      final rows = await Supabase.instance.client.from('support_tickets')
        .select('id,subject,message,status,created_at,updated_at')
        .eq('user_id', user.id)
        .order('created_at', ascending: false)
        .limit(50);
      if (!mounted) return;
      tickets = rows.map((row) => Map<String, dynamic>.from(row as Map)).toList();
      existingAppeal = tickets.any((ticket) =>
        ticket['subject'] == 'طعن في حظر الحساب' && ticket['status'] != 'closed');
      if (widget.initialAppeal && existingAppeal) showForm = false;
      setState(() {});
    } catch (e) {
      _notice('تعذر تحميل تذاكر الدعم: ' + e.toString());
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> _createTicket() async {
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null || sending) return;
    final title = subject.text.trim();
    final body = message.text.trim();
    if (title.length < 3 || body.length < 5) {
      _notice('أدخل عنواناً ورسالة واضحة للدعم.');
      return;
    }
    setState(() => sending = true);
    try {
      if (title == 'طعن في حظر الحساب') {
        final duplicate = await Supabase.instance.client.from('support_tickets')
          .select('id').eq('user_id', user.id)
          .eq('subject', 'طعن في حظر الحساب').neq('status', 'closed')
          .limit(1);
        if (duplicate.isNotEmpty) {
          existingAppeal = true;
          showForm = false;
          await _loadTickets();
          _notice('لديك طعن مفتوح بالفعل. يمكنك متابعة التذكرة الموجودة.');
          return;
        }
      }
      await Supabase.instance.client.from('support_tickets').insert({
        'user_id': user.id,
        'subject': title,
        'message': body,
        'status': 'open',
      });
      subject.clear();
      message.clear();
      showForm = false;
      await _loadTickets();
      _notice(title == 'طعن في حظر الحساب'
        ? 'تم إرسال الطعن إلى مركز الدعم بنجاح.'
        : 'تم إرسال طلبك إلى مركز الدعم.');
    } on PostgrestException catch (e) {
      _notice('تعذر إرسال الطلب: ' + e.message);
    } catch (_) {
      _notice('تعذر إرسال الطلب. حاول مجدداً.');
    } finally {
      if (mounted) setState(() => sending = false);
    }
  }

  String _statusLabel(String? value) {
    switch (value) {
      case 'open': return 'مفتوحة';
      case 'in_progress': return 'قيد المعالجة';
      case 'answered': return 'تم الرد';
      case 'closed': return 'مغلقة';
      default: return value ?? '—';
    }
  }

  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: TextDirection.rtl,
    child: Scaffold(
      appBar: AppBar(title: const Text('مركز الدعم')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        if (widget.initialAppeal && existingAppeal)
          Card(color: const Color(0xFFFFF3E0), child: const Padding(
            padding: EdgeInsets.all(14),
            child: Text('لديك طعن مفتوح بالفعل. افتح التذكرة من القائمة لمتابعة الردود.'),
          )),
        if (showForm) Card(
          color: Colors.white,
          child: Padding(padding: const EdgeInsets.all(16), child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(widget.initialAppeal ? 'تقديم طعن على حظر الحساب' : 'إرسال طلب جديد',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
              const SizedBox(height: 12),
              TextField(controller: subject, readOnly: widget.initialAppeal,
                decoration: const InputDecoration(labelText: 'عنوان الطلب', border: OutlineInputBorder())),
              const SizedBox(height: 10),
              TextField(controller: message, minLines: 5, maxLines: 8,
                decoration: const InputDecoration(labelText: 'اكتب رسالتك للدعم', alignLabelWithHint: true,
                  border: OutlineInputBorder())),
              const SizedBox(height: 12),
              FilledButton.icon(onPressed: sending ? null : _createTicket,
                icon: sending ? const SizedBox(width:16,height:16,child:CircularProgressIndicator(strokeWidth:2,color:Colors.white))
                  : const Icon(Icons.send_rounded),
                label: Text(widget.initialAppeal ? 'إرسال الطعن' : 'إرسال الطلب')),
            ],
          )),
        ),
        if (!widget.initialAppeal && !showForm)
          Align(alignment: Alignment.centerRight, child: FilledButton.icon(
            onPressed: () => setState(() => showForm = true),
            icon: const Icon(Icons.add), label: const Text('طلب دعم جديد'))),
        const SizedBox(height: 12),
        const Text('طلباتي السابقة', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
        if (loading) const Padding(padding: EdgeInsets.all(18), child: Center(child: CircularProgressIndicator())),
        if (!loading && tickets.isEmpty)
          const Card(child: Padding(padding: EdgeInsets.all(20), child: Text('لا توجد تذاكر دعم بعد.'))),
        ...tickets.map((ticket) => Card(
          color: Colors.white,
          child: ListTile(
            leading: Icon(ticket['subject'] == 'طعن في حظر الحساب' ? Icons.gpp_bad_outlined : Icons.support_agent,
              color: brandBlue),
            title: Text(ticket['subject']?.toString() ?? 'طلب دعم'),
            subtitle: Text(_statusLabel(ticket['status']?.toString()) + ' • ' +
              (DateTime.tryParse(ticket['created_at']?.toString() ?? '')?.toLocal().toString().split('.').first ?? '')),
            trailing: const Icon(Icons.chevron_left),
            onTap: () => Navigator.of(context).push(MaterialPageRoute(
              builder: (_) => SupportTicketDetailPage(ticket: ticket))),
          ),
        )),
      ]),
    ),
  );
}

class SupportTicketDetailPage extends StatefulWidget {
  const SupportTicketDetailPage({super.key, required this.ticket});
  final Map<String, dynamic> ticket;
  @override
  State<SupportTicketDetailPage> createState() => _SupportTicketDetailPageState();
}

class _SupportTicketDetailPageState extends State<SupportTicketDetailPage> {
  final reply = TextEditingController();
  List<Map<String, dynamic>> messages = [];
  bool loading = false;
  bool sending = false;

  @override
  void initState() { super.initState(); _loadMessages(); }
  @override
  void dispose() { reply.dispose(); super.dispose(); }

  Future<void> _loadMessages() async {
    setState(() => loading = true);
    try {
      final rows = await Supabase.instance.client.from('support_messages')
        .select('id,sender_id,sender_role,body,created_at')
        .eq('ticket_id', widget.ticket['id']).order('created_at');
      if (mounted) setState(() => messages = rows.map((r) => Map<String,dynamic>.from(r as Map)).toList());
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('تعذر تحميل المحادثة: ' + e.toString())));
    } finally { if (mounted) setState(() => loading = false); }
  }

  Future<void> _sendReply() async {
    final text = reply.text.trim();
    if (text.length < 2 || sending || widget.ticket['status'] == 'closed') return;
    setState(() => sending = true);
    try {
      await Supabase.instance.client.rpc('user_reply_support_ticket', params: {
        'p_ticket_id': widget.ticket['id'], 'p_reply': text,
      });
      reply.clear();
      await _loadMessages();
    } on PostgrestException catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تعذر إرسال الرد.')));
    } finally { if (mounted) setState(() => sending = false); }
  }

  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: TextDirection.rtl,
    child: Scaffold(
      appBar: AppBar(title: Text(widget.ticket['subject']?.toString() ?? 'تذكرة الدعم')),
      body: Column(children: [
        Expanded(child: loading ? const Center(child: CircularProgressIndicator())
          : ListView(padding: const EdgeInsets.all(14), children: messages.map((m) {
            final isUser = m['sender_role'] == 'user';
            return Align(alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
              child: Container(
                constraints: const BoxConstraints(maxWidth: 340),
                margin: const EdgeInsets.symmetric(vertical: 5),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: isUser ? const Color(0xFFE7F2FF) : const Color(0xFFE8F5E9),
                  borderRadius: BorderRadius.circular(12)),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(isUser ? 'أنت' : 'الدعم', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 12)),
                  const SizedBox(height: 5),
                  Text(m['body']?.toString() ?? ''),
                  const SizedBox(height: 4),
                  Text(DateTime.tryParse(m['created_at']?.toString() ?? '')?.toLocal().toString().split('.').first ?? '',
                    style: const TextStyle(fontSize: 10, color: Colors.black54)),
                ]),
              ));
          }).toList())),
        if (widget.ticket['status'] != 'closed')
          SafeArea(top: false, child: Padding(padding: const EdgeInsets.all(12), child: Row(children: [
            Expanded(child: TextField(controller: reply, minLines: 1, maxLines: 4,
              decoration: const InputDecoration(hintText: 'اكتب ردك...', border: OutlineInputBorder()))),
            const SizedBox(width: 8),
            IconButton.filled(onPressed: sending ? null : _sendReply,
              icon: sending ? const SizedBox(width:16,height:16,child:CircularProgressIndicator(strokeWidth:2,color:Colors.white))
                : const Icon(Icons.send_rounded)),
          ]))),
      ]),
    ),
  );
}

class OfferwallWebViewPage extends StatefulWidget {
  const OfferwallWebViewPage({super.key, required this.uri});
  final Uri uri;

  @override
  State<OfferwallWebViewPage> createState() => _OfferwallWebViewPageState();
}

class _OfferwallWebViewPageState extends State<OfferwallWebViewPage> {
  late final WebViewController controller;
  int progress = 0;
  bool loadFailed = false;

  @override
  void initState() {
    super.initState();
    controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(const Color(0xFFF8F6FC))
      ..setNavigationDelegate(NavigationDelegate(
        onProgress: (value) {
          if (mounted) setState(() => progress = value);
        },
        onPageStarted: (_) {
          if (mounted) setState(() => loadFailed = false);
        },
        onWebResourceError: (error) {
          if (error.isForMainFrame == true && mounted) {
            setState(() => loadFailed = true);
          }
        },
        onNavigationRequest: (request) {
          final target = Uri.tryParse(request.url);
          if (target == null) return NavigationDecision.prevent;
          if (target.scheme == 'https' || target.scheme == 'http') {
            return NavigationDecision.navigate;
          }
          unawaited(launchUrl(target, mode: LaunchMode.externalApplication));
          return NavigationDecision.prevent;
        },
      ))
      ..loadRequest(widget.uri);
  }

  Future<void> _goBack() async {
    if (await controller.canGoBack()) {
      await controller.goBack();
    } else if (mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: TextDirection.rtl,
    child: Scaffold(
      appBar: AppBar(
        title: const Text('عروض ومكافآت'),
        leading: IconButton(
          tooltip: 'رجوع',
          icon: const Icon(Icons.arrow_back),
          onPressed: _goBack,
        ),
        actions: [
          IconButton(
            tooltip: 'تحديث',
            icon: const Icon(Icons.refresh),
            onPressed: () {
              setState(() {
                progress = 0;
                loadFailed = false;
              });
              controller.reload();
            },
          ),
        ],
        bottom: progress < 100
            ? PreferredSize(
                preferredSize: const Size.fromHeight(3),
                child: LinearProgressIndicator(value: progress / 100),
              )
            : null,
      ),
      body: Stack(
        children: [
          WebViewWidget(controller: controller),
          if (loadFailed)
            Center(
              child: Card(
                margin: const EdgeInsets.all(24),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.wifi_off, size: 40, color: brandBlue),
                      const SizedBox(height: 10),
                      const Text(
                        'تعذر تحميل صفحة العروض. تحقق من اتصال الإنترنت ثم أعد المحاولة.',
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 12),
                      FilledButton.icon(
                        onPressed: () {
                          setState(() {
                            loadFailed = false;
                            progress = 0;
                          });
                          controller.reload();
                        },
                        icon: const Icon(Icons.refresh),
                        label: const Text('إعادة المحاولة'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    ),
  );
}


class TopUpPage extends StatefulWidget {
  const TopUpPage({super.key});
  @override
  State<TopUpPage> createState() => _TopUpPageState();
}
class _TopUpPageState extends State<TopUpPage> {
  static const operators = {'maroc_telecom':'اتصالات المغرب','orange':'Orange','inwi':'inwi'};
  static const amounts = [5,10,20,30,50,100];
  final phone = TextEditingController();
  String operator = 'maroc_telecom';
  int amount = 5;
  bool loading = false;
  List<dynamic> requests = [];
  @override
  void initState() { super.initState(); refresh(); }
  @override
  void dispose() { phone.dispose(); super.dispose(); }
  void msg(String s) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(s)));
  Future<void> refresh() async {
    try {
      final userId = Supabase.instance.client.auth.currentUser?.id;
      if (userId == null) return;
      final rows = await Supabase.instance.client.from('topup_requests')
        .select('id,operator,phone_number,amount_mad,points_reserved,status,created_at')
        .eq('user_id', userId).order('created_at', ascending: false).limit(30);
      if (mounted) setState(() => requests = rows);
    } catch (_) { if (mounted) msg('تعذر تحميل الطلبات.'); }
  }
  Future<void> submit() async {
    if (phone.text.trim().isEmpty) { msg('أدخل رقم الهاتف.'); return; }
    setState(() => loading = true);
    try {
      await Supabase.instance.client.rpc('create_topup_request', params: {
        'p_operator':operator,'p_phone_number':phone.text.trim().replaceAll(' ', ''),'p_amount_mad':amount,
      });
      phone.clear();
      msg('تم إرسال الطلب وحجز نقاطه مؤقتاً في محفظتك.');
      await refresh();
    } on PostgrestException catch (e) { msg(e.message); }
    catch (_) { msg('تعذر إرسال الطلب.'); }
    finally { if (mounted) setState(() => loading = false); }
  }
  String statusText(String s) {
    if (s == 'pending') return 'قيد المراجعة';
    if (s == 'processing') return 'قيد التنفيذ';
    if (s == 'completed') return 'مكتمل';
    if (s == 'rejected') return 'مرفوض';
    if (s == 'cancelled') return 'ملغى';
    return s;
  }
  Future<void> cancelRequest(Map<String, dynamic> request) async {
    setState(() => loading = true);
    try {
      await Supabase.instance.client.rpc('cancel_topup_request', params: {'p_request_id': request['id']});
      msg('تم إلغاء الطلب وإرجاع نقاطه إلى رصيدك المتاح.');
      await refresh();
    } on PostgrestException catch (e) { msg(e.message); }
    catch (_) { msg('تعذر إلغاء الطلب.'); }
    finally { if (mounted) setState(() => loading = false); }
  }
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('طلب تعبئة الهاتف')), 
    body: ListView(padding: const EdgeInsets.all(20), children: [
      Card(color: Colors.white, elevation: 0, child: Padding(padding: const EdgeInsets.all(18),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          const Text('شركة الاتصالات'),
          DropdownButtonFormField<String>(value:operator, items:operators.entries.map((e)=>DropdownMenuItem(value:e.key,child:Text(e.value))).toList(),
            onChanged:loading?null:(v){if(v!=null)setState(()=>operator=v);}),
          const SizedBox(height:12),
          const Text('مبلغ التعبئة'),
          DropdownButtonFormField<int>(value:amount, items:amounts.map((v)=>DropdownMenuItem(value:v,child:Text(v.toString()+' دراهم — '+(v*100).toString()+' نقطة'))).toList(),
            onChanged:loading?null:(v){if(v!=null)setState(()=>amount=v);}),
          const SizedBox(height:12),
          TextField(controller:phone,keyboardType:TextInputType.phone,decoration:const InputDecoration(labelText:'رقم الهاتف',hintText:'06XXXXXXXX',border:OutlineInputBorder())),
          const SizedBox(height:12),
          Text('التكلفة: '+(amount*100).toString()+' نقطة. الحد الأدنى للطلب 500 نقطة، ويُحجز الرصيد عند الإرسال ويُعاد عند الإلغاء أو الرفض.'),
          const SizedBox(height: 8),
          const Text('شروط الصرف: طلب واحد كل 48 ساعة، وتتم مراجعة الطلب خلال مدة تصل إلى 48 ساعة.', style: TextStyle(color: Colors.black54, fontSize: 12)),
          const SizedBox(height:14),
          FilledButton(onPressed:loading?null:submit,child:loading?const CircularProgressIndicator():const Text('إرسال الطلب')),
        ]))),
      const SizedBox(height:20),
      const Text('طلباتي السابقة',style:TextStyle(fontSize:20,fontWeight:FontWeight.w800)),
      if(requests.isEmpty) const Text('لا توجد طلبات بعد.')
      else ...requests.map((raw){
        final r = Map<String, dynamic>.from(raw as Map);
        final pending = r['status'] == 'pending';
        return Card(color:Colors.white,elevation:0,child:ListTile(
          title:Text((operators[r['operator']]??r['operator']).toString()+' • '+r['amount_mad'].toString()+' دراهم'),
          subtitle:Text(r['phone_number'].toString()+'\n'+statusText(r['status'].toString())),
          trailing: pending ? TextButton(onPressed: loading ? null : () => cancelRequest(r), child: const Text('إلغاء الحجز')) : Text(r['points_reserved'].toString()+' نقطة'),
        ));
      }),
    ]),
  );
}

class AdminTopUpsPage extends StatefulWidget {
  const AdminTopUpsPage({super.key});
  @override
  State<AdminTopUpsPage> createState() => _AdminTopUpsPageState();
}
class _AdminTopUpsPageState extends State<AdminTopUpsPage> {
  List<dynamic> requests = [];
  bool loading = false;
  static const operators = {'maroc_telecom':'اتصالات المغرب','orange':'Orange','inwi':'inwi'};
  @override
  void initState(){super.initState();refresh();}
  Future<void> refresh() async {
    try { final rows=await Supabase.instance.client.rpc('admin_list_topup_requests'); if(mounted)setState(()=>requests=rows as List<dynamic>); }
    catch(_){if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('تعذر تحميل الطلبات أو لا توجد صلاحية المشرف.')));}
  }
  Future<void> finish(Map<String,dynamic> r,bool success) async {
    setState(()=>loading=true);
    try {
      await Supabase.instance.client.rpc('admin_finish_topup',params:{
        'p_request_id':r['id'],'p_success':success,'p_admin_note':null,
      });
      await refresh();
      if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(success?'تم إكمال الطلب وخصم النقاط.':'تم رفض الطلب دون خصم.')));
    } on PostgrestException catch(e) {if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(e.message)));}
    catch(_){if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('تعذرت معالجة الطلب.')));}
    finally{if(mounted)setState(()=>loading=false);}
  }
  @override
  Widget build(BuildContext context)=>Scaffold(
    appBar:AppBar(title:const Text('إدارة طلبات التعبئة'),actions:[IconButton(onPressed:loading?null:refresh,icon:const Icon(Icons.refresh))]),
    body:requests.isEmpty?const Center(child:Text('لا توجد طلبات حالياً.'))
    :ListView(padding:const EdgeInsets.all(16),children:requests.map((raw){
      final r=Map<String,dynamic>.from(raw as Map);
      final pending=r['status']=='pending'||r['status']=='processing';
      return Card(color:Colors.white,elevation:0,child:Padding(padding:const EdgeInsets.all(14),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
        Text((operators[r['operator']]??r['operator']).toString()+' • '+r['amount_mad'].toString()+' دراهم',style:const TextStyle(fontWeight:FontWeight.w800)),
        Text('الهاتف: '+r['phone_number'].toString()),
        Text('النقاط عند النجاح: '+r['points_reserved'].toString()),
        Text('الحالة: '+r['status'].toString()),
        if(pending) Row(children:[
          Expanded(child:OutlinedButton(onPressed:loading?null:()=>finish(r,false),child:const Text('رفض الطلب'))),
          const SizedBox(width:8),
          Expanded(child:FilledButton(onPressed:loading?null:()=>finish(r,true),child:const Text('تأكيد التعبئة'))),
        ]),
      ])));
    }).toList()),
  );
}

class PrototypeNote extends StatelessWidget {
  const PrototypeNote({super.key});
  @override
  Widget build(BuildContext context) => const Text(
    'تنبيه: هذه نسخة تجريبية. نقاط الاختبار تُحفظ محلياً على هذا الهاتف فقط، ولا يمكن استبدالها برصيد هاتف أو نقلها إلى حساب.',
    textAlign: TextAlign.center, style: TextStyle(color: Colors.black54, fontSize: 11));
}
