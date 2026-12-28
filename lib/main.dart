import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'package:flutter/material.dart';
import 'theme/reward_colors.dart';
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

  // Restore the saved choice before the first frame. A missing value means
  // the user has not chosen yet, so the operating-system setting is used.
  final prefs = await SharedPreferences.getInstance();
  final savedDarkMode = prefs.getBool('reward_app_dark_mode');
  rewardThemeMode.value = savedDarkMode == null
      ? ThemeMode.system
      : savedDarkMode ? ThemeMode.dark : ThemeMode.light;

  await Supabase.initialize(
    url: supabaseUrl,
    publishableKey: supabasePublishableKey,
  );
  runApp(const RewardApp());
}
const brandBlue = RewardColors.primary;
const brandAccent = RewardColors.primary;
const background = RewardColors.background;
final ValueNotifier<ThemeMode> rewardThemeMode = ValueNotifier<ThemeMode>(ThemeMode.system);

class RewardApp extends StatelessWidget {
  const RewardApp({super.key});

  ThemeData _darkTheme() => ThemeData(
    useMaterial3: true, brightness: Brightness.dark,
    scaffoldBackgroundColor: RewardColors.background,
    colorScheme: const ColorScheme(
      brightness: Brightness.dark, primary: RewardColors.primary, onPrimary: RewardColors.onPrimary,
      secondary: RewardColors.primary, onSecondary: RewardColors.onPrimary,
      error: RewardColors.error, onError: RewardColors.onPrimary,
      surface: RewardColors.surface, onSurface: RewardColors.text,
      surfaceContainerHighest: RewardColors.selected, onSurfaceVariant: RewardColors.muted,
      outline: RewardColors.outline, outlineVariant: RewardColors.outline,
      shadow: Colors.black, scrim: Colors.black, inverseSurface: RewardColors.text,
      onInverseSurface: RewardColors.background, inversePrimary: RewardColors.primary,
      surfaceTint: Colors.transparent,
    ),
    cardTheme: const CardThemeData(color: RewardColors.surface, surfaceTintColor: Colors.transparent, elevation: 0),
    appBarTheme: const AppBarTheme(backgroundColor: RewardColors.background, foregroundColor: RewardColors.text, surfaceTintColor: Colors.transparent, elevation: 0),
    dialogTheme: const DialogThemeData(backgroundColor: RewardColors.surface, surfaceTintColor: Colors.transparent),
    bottomSheetTheme: const BottomSheetThemeData(backgroundColor: RewardColors.surface, surfaceTintColor: Colors.transparent),
    dividerColor: RewardColors.outline,
    textTheme: ThemeData.dark().textTheme.apply(bodyColor: RewardColors.text, displayColor: RewardColors.text),
    iconTheme: const IconThemeData(color: RewardColors.primary),
    primaryIconTheme: const IconThemeData(color: RewardColors.primary),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(backgroundColor: RewardColors.primary, foregroundColor: RewardColors.onPrimary),
    filledButtonTheme: FilledButtonThemeData(style: FilledButton.styleFrom(backgroundColor: RewardColors.primary, foregroundColor: RewardColors.onPrimary)),
    elevatedButtonTheme: ElevatedButtonThemeData(style: ElevatedButton.styleFrom(backgroundColor: RewardColors.primary, foregroundColor: RewardColors.onPrimary)),
    outlinedButtonTheme: OutlinedButtonThemeData(style: OutlinedButton.styleFrom(foregroundColor: RewardColors.primary, side: const BorderSide(color: RewardColors.primary))),
    progressIndicatorTheme: const ProgressIndicatorThemeData(color: RewardColors.primary, linearTrackColor: RewardColors.selected, circularTrackColor: RewardColors.selected),
    inputDecorationTheme: InputDecorationTheme(filled: true, fillColor: RewardColors.selected, labelStyle: const TextStyle(color: RewardColors.muted), hintStyle: const TextStyle(color: RewardColors.muted)),
    navigationBarTheme: const NavigationBarThemeData(backgroundColor: RewardColors.surface, indicatorColor: RewardColors.selected, elevation: 0),
    tabBarTheme: const TabBarThemeData(labelColor: RewardColors.primary, unselectedLabelColor: RewardColors.muted, indicatorColor: RewardColors.primary),
    snackBarTheme: const SnackBarThemeData(backgroundColor: RewardColors.selected, contentTextStyle: TextStyle(color: RewardColors.text), behavior: SnackBarBehavior.floating),
  );

  ThemeData _lightTheme() {
    final scheme = ColorScheme.fromSeed(
      seedColor: const Color(0xFF007C91),
      brightness: Brightness.light,
      surface: const Color(0xFFFFFFFF),
    ).copyWith(
      primary: const Color(0xFF007C91),
      onPrimary: Colors.white,
      secondary: const Color(0xFF287C8C),
      error: const Color(0xFFB3261E),
      surface: const Color(0xFFFFFFFF),
      onSurface: const Color(0xFF172033),
      surfaceContainerHighest: const Color(0xFFEAF0F6),
      onSurfaceVariant: const Color(0xFF536176),
      outline: const Color(0xFFCAD3DF),
      outlineVariant: const Color(0xFFD8E0E9),
    );
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: scheme,
      scaffoldBackgroundColor: const Color(0xFFF4F7FB),
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFFF4F7FB),
        foregroundColor: Color(0xFF172033),
        surfaceTintColor: Colors.transparent,
        elevation: 0,
      ),
      cardTheme: const CardThemeData(
        color: Colors.white, surfaceTintColor: Colors.transparent, elevation: 0,
      ),
      dividerColor: const Color(0xFFD8E0E9),
      iconTheme: const IconThemeData(color: Color(0xFF007C91)),
      primaryIconTheme: const IconThemeData(color: Color(0xFF007C91)),
      navigationBarTheme: const NavigationBarThemeData(
        backgroundColor: Colors.white,
        indicatorColor: Color(0xFFD9F2F5),
        elevation: 0,
      ),
      inputDecorationTheme: const InputDecorationTheme(
        filled: true,
        fillColor: Color(0xFFEAF0F6),
        labelStyle: TextStyle(color: Color(0xFF536176)),
        hintStyle: TextStyle(color: Color(0xFF536176)),
      ),
      snackBarTheme: const SnackBarThemeData(
        backgroundColor: Color(0xFF172033),
        contentTextStyle: TextStyle(color: Colors.white),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<ThemeMode>(
    valueListenable: rewardThemeMode,
    builder: (context, mode, _) => MaterialApp(
      title: 'Reward',
      debugShowCheckedModeBanner: false,
      theme: _lightTheme(),
      darkTheme: _darkTheme(),
      themeMode: mode,
      builder: (context, child) {
        final isDark = Theme.of(context).brightness == Brightness.dark;
        final systemStyle = SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
          statusBarBrightness: isDark ? Brightness.dark : Brightness.light,
          systemNavigationBarColor: isDark
              ? RewardColors.background
              : const Color(0xFFF4F7FB),
          systemNavigationBarIconBrightness: isDark
              ? Brightness.light
              : Brightness.dark,
          systemNavigationBarDividerColor: isDark
              ? RewardColors.outline
              : const Color(0xFFD8E0E9),
        );
        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: systemStyle,
          child: child ?? const SizedBox.shrink(),
        );
      },
      home: const HomePage(),
    ),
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
  int unreadNotificationCount = 0;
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
  bool appSettingsLoading = true;
  bool appNotificationsEnabled = true;
  bool appNotificationSaving = false;
  String appLanguage = 'العربية';
  Map<String, dynamic> profileData = {};
  Map<String, dynamic> accountSecurity = {};
  bool accountSecurityLoading = false;
  List<Map<String, dynamic>> myReferrals = [];
  bool referralsLoading = false;
  bool referralLoadFailed = false;
  bool tasksLoading = false;
  bool tasksLoadFailed = false;
  bool taskSubmitting = false;
  List<Map<String, dynamic>> availableTasks = [];
  final Map<String, Map<String, dynamic>> latestTaskCompletions = {};
  Map<String, bool> providerEnabled = {};
  Map<String, String> providerTitles = {};
  List<Map<String, dynamic>> activeServiceRestrictions = [];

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
    _loadAppPreferences();
    _loadWallet();
    _loadProfile();
    _loadAccountSecurity();
    _loadReferralStats();
    _loadTasks();
    _loadServiceConfiguration();
    _loadNotificationCount();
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
          await _loadServiceConfiguration();
          await _loadNotificationCount();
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
            unreadNotificationCount = 0;
            activeServiceRestrictions.clear();
            providerEnabled.clear();
            providerTitles.clear();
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
    if (existing != null && existing.length == 32 &&
        RegExp(r'^[a-fA-F0-9]{32}').hasMatch(existing)) {
      return existing;
    }
    final random = Random.secure();
    final bytes = List<int>.generate(16, (_) => random.nextInt(256));
    final value = bytes.map((byte) => byte.toRadixString(16).padLeft(2, '0')).join();
    await prefs.setString(key, value);
    return value;
  }

  Future<void> _recordSecurityEvent(String eventType) async {
    if (Supabase.instance.client.auth.currentUser == null) return;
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
      // Telemetry must never block login, app use, or logout.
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
      unawaited(_loadServiceConfiguration());
      unawaited(_loadAccountSecurity());
      unawaited(_loadNotificationCount());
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
          .maybeSingle()
          .timeout(const Duration(seconds: 20));
      final transactions = await client
          .from('wallet_transactions')
          .select('points, transaction_type, description, created_at')
          .eq('user_id', user.id)
          .order('created_at', ascending: false)
          .limit(100)
          .timeout(const Duration(seconds: 20));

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
          .select('first_name,last_name,display_name,username,public_id,date_of_birth,city,postal_code,referral_code')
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


  Future<void> _loadServiceConfiguration() async {
    final user = Supabase.instance.client.auth.currentUser;
    try {
      final providerRows = await Supabase.instance.client
          .from('offer_provider_settings')
          .select('provider_key,title_ar,is_enabled');
      final nextEnabled = <String, bool>{};
      final nextTitles = <String, String>{};
      for (final row in providerRows) {
        final key = row['provider_key']?.toString() ?? '';
        if (key.isEmpty) continue;
        nextEnabled[key] = row['is_enabled'] == true;
        nextTitles[key] = row['title_ar']?.toString() ?? key;
      }
      var restrictions = <Map<String, dynamic>>[];
      if (user != null) {
        final rows = await Supabase.instance.client
            .from('user_service_restrictions')
            .select('service_key,reason,starts_at,ends_at,revoked_at')
            .eq('user_id', user.id);
        final now = DateTime.now().toUtc();
        restrictions = List<Map<String, dynamic>>.from(rows).where((row) {
          if (row['revoked_at'] != null) return false;
          final start = DateTime.tryParse(row['starts_at']?.toString() ?? '');
          final end = DateTime.tryParse(row['ends_at']?.toString() ?? '');
          return (start == null || !start.isAfter(now)) &&
              (end == null || end.isAfter(now));
        }).toList();
      }
      if (!mounted) return;
      setState(() {
        providerEnabled = nextEnabled;
        providerTitles = nextTitles;
        activeServiceRestrictions = restrictions;
      });
    } catch (_) {
      // Keep the app usable; service checks still run server-side before actions.
    }
  }

  String _serviceLabel(String key) {
    const labels = <String, String>{
      'app': 'استخدام التطبيق',
      'tasks': 'المهام',
      'surveys': 'الاستبيانات',
      'offers': 'العروض',
      'offerwall': 'Offerwall.GG',
      'cpx_research': 'CPX Research',
      'cpalead': 'CPAlead',
      'tplayad': 'TPlayAd',
      'referrals': 'الإحالات',
      'store': 'المتجر',
      'topups': 'تعبئة الرصيد',
      'wallet': 'المحفظة',
      'withdrawals': 'السحب',
      'store:mobile_topup': 'تعبئة رصيد الهاتف',
    };
    return labels[key] ?? key;
  }

  Widget _serviceRestrictionsBanner() => Container(
    width: double.infinity,
    margin: const EdgeInsets.fromLTRB(12, 4, 12, 8),
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: RewardColors.selected,
      border: Border.all(color: RewardColors.reserved),
      borderRadius: BorderRadius.circular(12),
    ),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Row(children: [
        Icon(Icons.warning_amber_rounded, color: RewardColors.reserved),
        SizedBox(width: 8),
        Expanded(child: Text('تنبيه: توجد خدمات مقيّدة على حسابك',
          style: TextStyle(fontWeight: FontWeight.w900, color: RewardColors.reserved))),
      ]),
      const SizedBox(height: 8),
      ...activeServiceRestrictions.map((row) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('• ' + _serviceLabel(row['service_key']?.toString() ?? ''),
            style: const TextStyle(fontWeight: FontWeight.w800, color: RewardColors.reserved)),
          if ((row['reason']?.toString() ?? '').trim().isNotEmpty)
            Text(row['reason'].toString(),
              style: const TextStyle(fontSize: 12, color: RewardColors.reserved)),
          if (row['ends_at'] != null)
            Text('ينتهي التقييد: ' +
              ((DateTime.tryParse(row['ends_at'].toString())?.toLocal().toString().split('.').first) ?? '—'),
              style: const TextStyle(fontSize: 11, color: RewardColors.reserved)),
        ]),
      )),
      const Text('يمكنك التواصل مع الدعم إذا كنت تعتقد أن هذا الإجراء غير صحيح.',
        style: TextStyle(fontSize: 11, color: RewardColors.reserved)),
      Align(
        alignment: Alignment.centerLeft,
        child: TextButton.icon(
          onPressed: () => _openSupportCenter(),
          icon: const Icon(Icons.support_agent_rounded, size: 18),
          label: const Text('التواصل مع الدعم'),
        ),
      ),
    ]),
  );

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
  bool get _isWalletFrozen => accountSecurity['wallet_frozen'] == true;

  Widget _walletFreezeBanner() => Container(
    width: double.infinity,
    margin: const EdgeInsets.fromLTRB(12, 4, 12, 8),
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: RewardColors.selected,
      border: Border.all(color: RewardColors.reserved),
      borderRadius: BorderRadius.circular(12),
    ),
    child: Row(children: [
      const Icon(Icons.account_balance_wallet_outlined, color: RewardColors.reserved),
      const SizedBox(width: 8),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('⚠️ المحفظة مجمّدة من الإدارة',
          style: TextStyle(fontWeight: FontWeight.w900, color: RewardColors.reserved)),
        Text((accountSecurity['wallet_freeze_reason']?.toString().trim().isNotEmpty == true)
          ? accountSecurity['wallet_freeze_reason'].toString()
          : 'عمليات استخدام الرصيد والاستبدال مقيّدة مؤقتاً.',
          style: const TextStyle(fontSize: 12, color: RewardColors.reserved)),
      ])),
    ]),
  );

  Future<bool> _canUseService(String serviceKey) async {
    final providerKey = const <String, String>{
      'offerwall': 'offerwall',
      'cpx_research': 'cpx_research',
      'cpalead': 'cpalead',
      'tplayad': 'tplayad',
    }[serviceKey];
    if (providerKey != null && providerEnabled[providerKey] != true) {
      if (mounted) notice('هذه الخدمة متوقفة حالياً من الإدارة.');
      return false;
    }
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
      color: RewardColors.selected,
      border: Border.all(color: RewardColors.reserved),
      borderRadius: BorderRadius.circular(12),
    ),
    child: Row(children: [
      const Icon(Icons.gpp_bad_outlined, color: RewardColors.reserved, size: 28),
      const SizedBox(width: 10),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('تم حظر استخدام حسابك', style: TextStyle(fontWeight: FontWeight.w900, color: RewardColors.reserved)),
        const SizedBox(height: 3),
        Text('السبب: ' + (accountSecurity['block_reason']?.toString().trim().isNotEmpty == true
          ? accountSecurity['block_reason'].toString() : 'راجع مركز الدعم للمزيد من التفاصيل'),
          style: const TextStyle(fontSize: 12, color: RewardColors.reserved)),
        const SizedBox(height: 2),
        Text(_blockExpiryLabel(), style: const TextStyle(fontSize: 11, color: RewardColors.reserved)),
      ])),
      const SizedBox(width: 8),
      FilledButton(
        style: FilledButton.styleFrom(backgroundColor: RewardColors.reserved, foregroundColor: RewardColors.onPrimary,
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

  Future<void> _loadAppPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      appLanguage = prefs.getString('reward_app_language') ?? 'العربية';
      appNotificationsEnabled = prefs.getBool('reward_app_notifications') ?? true;
      appSettingsLoading = false;
    });
  }

  Future<void> _saveAppPreference(String key, Object value) async {
    final prefs = await SharedPreferences.getInstance();
    if (value is String && !await prefs.setString(key, value)) {
      throw StateError('تعذر حفظ الإعداد');
    }
    if (value is bool && !await prefs.setBool(key, value)) {
      throw StateError('تعذر حفظ الإعداد');
    }
  }

  Future<void> _setAppDarkModeEnabled(bool value) async {
    final previous = rewardThemeMode.value;
    final nextMode = value ? ThemeMode.dark : ThemeMode.light;
    if (previous == nextMode) return;

    // Apply immediately without replacing the current route or tab.
    rewardThemeMode.value = nextMode;
    try {
      await _saveAppPreference('reward_app_dark_mode', value);
    } catch (_) {
      rewardThemeMode.value = previous;
      if (mounted) notice('تعذر حفظ إعداد المظهر. حاول مرة أخرى.');
    }
  }

  Future<void> _setAppNotificationsEnabled(bool value) async {
    if (appNotificationSaving || appSettingsLoading || value == appNotificationsEnabled) return;
    final previous = appNotificationsEnabled;
    setState(() {
      appNotificationSaving = true;
      appNotificationsEnabled = value;
    });
    try {
      await _saveAppPreference('reward_app_notifications', value);
      if (!mounted) return;
      setState(() {
        unreadNotificationCount = value ? unreadNotificationCount : 0;
        appNotificationSaving = false;
      });
      if (value) await _loadNotificationCount();
      if (mounted) notice(value ? 'تم تشغيل إشعارات التطبيق.' : 'تم إيقاف إشعارات التطبيق.');
    } catch (_) {
      if (!mounted) return;
      setState(() {
        appNotificationsEnabled = previous;
        appNotificationSaving = false;
      });
      notice('لم يتم حفظ إعداد الإشعارات. حاول مرة أخرى.');
    }
  }

  Widget _buildAppSettingsPage() => ListView(
    padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
    children: [
      const SizedBox(height: 12),
      _settingsGroup('اللغة', [
        ListTile(
          leading: const Icon(Icons.language_rounded, color: brandBlue),
          title: const Text('لغة التطبيق'),
          subtitle: Text(appLanguage),
          trailing: const Icon(Icons.chevron_left_rounded),
          onTap: () => _chooseAppSetting('اللغة', ['العربية','Français','English'],
            appLanguage, (value) async {
              await _saveAppPreference('reward_app_language', value);
              if (mounted) setState(() => appLanguage = value);
              if (value != 'العربية' && mounted) {
                notice('تم حفظ اختيار اللغة. ترجمة بقية الواجهة ستُفعّل عند اكتمال ملفات اللغة.');
              }
            }),
        ),
      ]),
      const SizedBox(height: 12),
      _settingsGroup('المظهر', [
        Builder(builder: (context) {
          final isDark = Theme.of(context).brightness == Brightness.dark;
          return SwitchListTile.adaptive(
            secondary: Icon(
              isDark ? Icons.dark_mode_outlined : Icons.light_mode_outlined,
              color: Theme.of(context).colorScheme.primary,
            ),
            title: const Text('الوضع الداكن'),
            subtitle: Text(isDark
              ? 'الوضع الداكن مفعّل'
              : 'الوضع الفاتح مفعّل'),
            value: isDark,
            onChanged: _setAppDarkModeEnabled,
          );
        }),
      ]),
      const SizedBox(height: 12),
      _settingsGroup('إدارة الإشعارات', [
        SwitchListTile.adaptive(
          secondary: const Icon(Icons.notifications_active_outlined, color: brandBlue),
          title: const Text('إشعارات التطبيق'),
          subtitle: Text(appNotificationsEnabled
            ? 'الإشعارات داخل التطبيق مفعّلة'
            : 'الإشعارات داخل التطبيق متوقفة'),
          value: appNotificationsEnabled,
          onChanged: (appSettingsLoading || appNotificationSaving)
              ? null
              : _setAppNotificationsEnabled,
        ),
      ]),
      const SizedBox(height: 12),
      _settingsGroup('إصدار التطبيق', [
        ListTile(
          leading: const Icon(Icons.info_outline_rounded, color: brandBlue),
          title: const Text('إصدار التطبيق'),
          subtitle: const Text('Reward 0.1.0+1'),
        ),
      ]),
      const SizedBox(height: 12),
      _settingsGroup('المساعدة والمعلومات', [
        _settingsLink(Icons.quiz_outlined, 'الأسئلة الشائعة',
          () => _openFrequentlyAskedQuestions()),
        _settingsLink(Icons.privacy_tip_outlined, 'سياسة الخصوصية',
          () => _openLegalPage('سياسة الخصوصية')),
        _settingsLink(Icons.description_outlined, 'شروط الاستخدام',
          () => _openLegalPage('شروط الاستخدام')),
        _settingsLink(Icons.info_outline_rounded, 'حول Reward',
          () => _openLegalPage('حول Reward')),
      ]),
    ],
  );

  Widget _settingsGroup(String title, List<Widget> children) => Card(
    color: Theme.of(context).colorScheme.surface,
    surfaceTintColor: Colors.transparent,
    elevation: 0, margin: EdgeInsets.zero,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
      side: BorderSide(color: Theme.of(context).dividerColor.withOpacity(0.45)),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Padding(padding: const EdgeInsets.fromLTRB(16, 10, 16, 2),
          child: Text(title, style: const TextStyle(fontWeight: FontWeight.w900))),
        ...children,
      ]),
    ),
  );

  Widget _settingsLink(IconData icon, String title, VoidCallback onTap) => ListTile(
    leading: Icon(icon, color: brandBlue), title: Text(title),
    trailing: const Icon(Icons.chevron_left_rounded), onTap: onTap,
  );

  Future<void> _chooseAppSetting(String title, List<String> options,
      String selected, Future<void> Function(String) onSelect) async {
    String value = selected;
    await showModalBottomSheet<void>(
      context: context, showDragHandle: true,
      builder: (sheetContext) => StatefulBuilder(builder: (context, setSheetState) =>
        SafeArea(child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
            ...options.map((option) => RadioListTile<String>(
              value: option, groupValue: value, title: Text(option),
              onChanged: (next) async {
                if (next == null) return;
                setSheetState(() => value = next);
                Navigator.pop(sheetContext);
                await onSelect(next);
              },
            )),
          ]),
        )),
      ),
    );
  }

  Future<void> _openFrequentlyAskedQuestions() async {
    const faqs = <Map<String, String>>[
      {'q': 'كيف أجمع النقاط؟', 'a': 'يمكنك جمع النقاط من خلال إكمال المهام والاستبيانات والعروض المتاحة في التطبيق.'},
      {'q': 'متى تضاف النقاط إلى رصيدي؟', 'a': 'تُضاف النقاط بعد تأكيد مزود المهمة أو العرض إتمامها بنجاح.'},
      {'q': 'لماذا لم أحصل على نقاطي؟', 'a': 'قد يستغرق التحقق بعض الوقت. تأكد من إكمال جميع الشروط، ثم تواصل مع الدعم إذا استمرت المشكلة.'},
      {'q': 'كيف أستبدل نقاطي؟', 'a': 'انتقل إلى قسم المحفظة واختر المكافأة المتاحة واتبع خطوات الاستبدال.'},
      {'q': 'كيف أتواصل مع الدعم؟', 'a': 'يمكنك فتح قسم الدعم من شريط التنقل وإرسال تذكرة توضح المشكلة.'},
    ];
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('الأسئلة الشائعة'),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView(
            shrinkWrap: true,
            children: faqs.map((item) => ExpansionTile(
              tilePadding: EdgeInsets.zero,
              title: Text(item['q']!, style: const TextStyle(fontWeight: FontWeight.w700)),
              children: [Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(item['a']!),
                ),
              )],
            )).toList(),
          ),
        ),
        actions: [TextButton(
          onPressed: () => Navigator.pop(dialogContext),
          child: const Text('إغلاق'),
        )],
      ),
    );
  }

  Future<void> _openLegalPage(String title) async {
    if (!mounted) return;
    await showDialog<void>(context: context, builder: (dialogContext) => AlertDialog(
      title: Text(title),
      content: Text(title == 'حول Reward'
        ? 'Reward تطبيق لجمع النقاط من الاستبيانات والعروض والمهام واستبدال المكافآت.'
        : 'هذه الصفحة تحتاج إلى ربط نص السياسة والشروط المعتمدين قبل عرضهما للمستخدم.'),
      actions: [TextButton(onPressed: () => Navigator.pop(dialogContext),
        child: const Text('إغلاق'))],
    ));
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
                leading: const Icon(Icons.logout, color: RewardColors.error),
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
    if (mounted) setState(() { tasksLoading = true; tasksLoadFailed = false; });
    try {
      final client = Supabase.instance.client;
      final taskRows = await client
          .from('tasks')
          .select('id,title_ar,description_ar,task_type,reward_points,daily_limit')
          .eq('is_active', true)
          .order('created_at', ascending: false)
          .timeout(const Duration(seconds: 20));
      final completionRows = await client
          .from('task_completions')
          .select('task_id,status,completed_at')
          .eq('user_id', user.id)
          .order('completed_at', ascending: false)
          .timeout(const Duration(seconds: 20));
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
      if (mounted) setState(() => tasksLoadFailed = true);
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
      final deviceId = await _deviceInstallId();
      final response = await Supabase.instance.client.functions.invoke(
        'offerwall-gg-link',
        headers: {'x-device-id': deviceId},
      );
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
      final deviceId = await _deviceInstallId();
      final deviceBlocked = await Supabase.instance.client.rpc(
        'user_access_identifier_blocked',
        params: {'p_identifier_type': 'device', 'p_identifier': deviceId},
      );
      if (deviceBlocked == true) {
        notice('تم تقييد هذا الجهاز لأسباب أمنية. تواصل مع الدعم للمراجعة.');
        return;
      }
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
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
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
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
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
    final pages = [home(), wallet(), account()];
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: Text(tab == 2 ? 'حسابي' : 'REWARD', style: const TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1.1)),
          actions: [
            if (tab != 2) IconButton(
              tooltip: 'حسابي',
              onPressed: () => setState(() => tab = 2),
              icon: const Icon(Icons.person_outline_rounded),
            ),
            IconButton(
              tooltip: 'الإشعارات',
              onPressed: () async {
                if (!appNotificationsEnabled) {
                  notice('الإشعارات متوقفة. يمكنك تفعيلها من إعدادات التطبيق.');
                  return;
                }
                await showGeneralDialog<void>(
                  context: context,
                  barrierDismissible: true,
                  barrierLabel: 'إغلاق الإشعارات',
                  barrierColor: RewardColors.background.withOpacity(0.62),
                  transitionDuration: const Duration(milliseconds: 320),
                  pageBuilder: (dialogContext, animation, secondaryAnimation) {
                    final size = MediaQuery.of(dialogContext).size;
                    return SafeArea(child: Align(
                      alignment: Alignment.bottomCenter,
                      child: SizedBox(
                        width: size.width * 0.96,
                        height: size.height * 0.90,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(24),
                          child: const RewardNotificationsPage(),
                        ),
                      ),
                    ));
                  },
                  transitionBuilder: (context, animation, secondaryAnimation, child) {
                    final curved = CurvedAnimation(parent: animation,
                      curve: Curves.easeOutCubic, reverseCurve: Curves.easeInCubic);
                    return FadeTransition(opacity: curved,
                      child: SlideTransition(
                        position: Tween<Offset>(begin: const Offset(0, 0.16), end: Offset.zero).animate(curved),
                        child: child,
                      ),
                    );
                  },
                );
                await _loadNotificationCount();
              },
              icon: Stack(clipBehavior: Clip.none, children: [
                const Icon(Icons.notifications_none_rounded),
                if (unreadNotificationCount > 0)
                  Positioned(right: -5, top: -5,
                    child: Container(
                      padding: const EdgeInsets.all(3),
                      decoration: const BoxDecoration(color: RewardColors.error, shape: BoxShape.circle),
                      constraints: const BoxConstraints(minWidth: 17, minHeight: 17),
                      child: Text(unreadNotificationCount > 99 ? '99+' : '$unreadNotificationCount',
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: RewardColors.onPrimary, fontSize: 9, fontWeight: FontWeight.w800)),
                    )),
              ]),
            ),
          ],
        ),
        body: SafeArea(child: Column(children: [
          if (_isAccountBlocked) _securityBanner(),
          if (_isWalletFrozen) _walletFreezeBanner(),
          if (activeServiceRestrictions.isNotEmpty) _serviceRestrictionsBanner(),
          Expanded(child: IndexedStack(index: tab, children: pages)),
        ])),
        bottomNavigationBar: NavigationBar(
          selectedIndex: tab == 2 ? 3 : tab,
          onDestinationSelected: (i) {
            if (i == 2) { _openSupportCenter(); return; }
            setState(() => tab = i == 3 ? 2 : i);
          },
          destinations: const [
            NavigationDestination(icon: Icon(Icons.home_outlined), label: 'الرئيسية'),
            NavigationDestination(icon: Icon(Icons.account_balance_wallet_outlined), label: 'المحفظة'),
            NavigationDestination(icon: Icon(Icons.support_agent_outlined), label: 'الدعم'),
            NavigationDestination(icon: Icon(Icons.person_outline), label: 'حسابي'),
          ],
        ),
      ),
    );
  }

  Widget home() => RefreshIndicator(
    onRefresh: () async {
      await Future.wait([
        _loadWallet(),
        _loadTasks(),
        _loadServiceConfiguration(),
        _loadAccountSecurity(),
        _loadNotificationCount(),
      ]);
    },
    child: ListView(padding: const EdgeInsets.all(16), children: [
      balanceCard(),
      const SizedBox(height: 22),
      const Text('اكتشف طرق الربح',
        style: TextStyle(fontSize: 19, fontWeight: FontWeight.w900)),
      const SizedBox(height: 10),
      GridView.count(
        crossAxisCount: 2,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        childAspectRatio: 1.55,
        children: [
          if (providerEnabled['cpx_research'] == true)
            _homeProviderTile('cpx_research', 'استبيانات مدفوعة',
              RewardColors.selected, RewardColors.primary, Icons.poll_outlined),
          if (providerEnabled['cpalead'] == true)
            _homeProviderTile('cpalead', 'عروض CPAlead',
              RewardColors.selected, RewardColors.success, Icons.card_giftcard_outlined),
          if (providerEnabled['offerwall'] == true)
            _homeProviderTile('offerwall', 'Offerwall.GG',
              RewardColors.selected, RewardColors.reserved, Icons.redeem_outlined),
          if (providerEnabled['tplayad'] == true)
            _homeProviderTile('tplayad', 'TPlayAd',
              RewardColors.surface, RewardColors.primary, Icons.monetization_on_outlined),
        ],
      ),
      const SizedBox(height: 22),
      const Text('فرص اليوم',
        style: TextStyle(fontSize: 19, fontWeight: FontWeight.w900)),
      const SizedBox(height: 10),
      Row(children: [
        _homeActionTile(
          Icons.task_alt_rounded, 'المهمات', 'مهام ومكافآت',
          () => Navigator.of(context).push(MaterialPageRoute(
            builder: (_) => StatefulBuilder(
              builder: (context, setPageState) => tasks(
                challengesOnly: false,
                rebuild: () => setPageState(() {}),
              ),
            ),
          ))),
        const SizedBox(width: 10),
        _homeActionTile(
          Icons.emoji_events_outlined, 'التحديات', 'أهداف ومراحل',
          () => Navigator.of(context).push(MaterialPageRoute(
            builder: (_) => StatefulBuilder(
              builder: (context, setPageState) => tasks(
                challengesOnly: true,
                rebuild: () => setPageState(() {}),
              ),
            ),
          ))),
      ]),
            const SizedBox(height: 18),
      const Text('استبدل مكافآتك',
        style: TextStyle(fontSize: 19, fontWeight: FontWeight.w900)),
      const SizedBox(height: 10),
      Row(children: [
        _homeRedeemTile(
          Icons.credit_card_rounded, 'بطاقات', false),
        const SizedBox(width: 8),
        _homeRedeemTile(
          Icons.confirmation_number_outlined, 'قسائم', false),
        const SizedBox(width: 8),
        _homeRedeemTile(
          Icons.phone_android_rounded, 'تعبئة', true),
      ]),
      const SizedBox(height: 18),
    ]),
  );

  Widget surveys() => RefreshIndicator(
    onRefresh: _loadServiceConfiguration,
    child: ListView(padding: const EdgeInsets.all(18), children: [
      const Text('الاستبيانات',
        style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900)),
      const SizedBox(height: 8),
      const Text('شارك برأيك في الاستبيانات المتاحة واكسب النقاط بعد التحقق.'),
      const SizedBox(height: 14),
      ..._providerCards(onlyKeys: const {'cpx_research'}),
    ]),
  );

  Widget _homeProviderTile(
    String key, String title, Color fill, Color ink, IconData icon,
  ) => Material(
    color: Theme.of(context).colorScheme.surfaceContainerHighest,
    borderRadius: BorderRadius.circular(18),
    child: InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: () => _openProvider(key),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Theme.of(context).colorScheme.primary, size: 25),
            const SizedBox(height: 7),
            Text(title, style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontWeight: FontWeight.w900)),
            const SizedBox(height: 2),
            Text('ابدأ الآن', style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, fontSize: 11)),
          ],
        ),
      ),
    ),
  );

  Widget _homeActionTile(
    IconData icon, String title, String subtitle, VoidCallback onTap,
  ) => Expanded(
    child: Material(
      color: Theme.of(context).colorScheme.surface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(13),
          child: Row(children: [
            Icon(icon, color: Theme.of(context).colorScheme.primary, size: 25),
            const SizedBox(width: 9),
            Expanded(child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: TextStyle(
                  fontWeight: FontWeight.w900,
                  color: Theme.of(context).colorScheme.onSurface,
                )),
                Text(subtitle, style: TextStyle(
                  fontSize: 11,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                )),
              ],
            )),
          ]),
        ),
      ),
    ),
  );

  Widget _homeRedeemTile(IconData icon, String title, bool available) =>
      Expanded(
        child: Material(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(14),
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: available
              ? _openTopUp
              : () => notice('قسم $title غير متاح حالياً.'),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 5),
              child: Column(children: [
                Icon(icon, size: 23,
                  color: Theme.of(context).colorScheme.primary),
                const SizedBox(height: 6),
                Text(title, style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: Theme.of(context).colorScheme.onSurface,
                )),
              ]),
            ),
          ),
        ),
      );

  List<Widget> _providerCards({Set<String>? onlyKeys}) {
    const descriptions = <String, String>{
      'cpx_research': 'استبيانات مدفوعة تظهر حسب بلدك وملفك الشخصي.',
      'cpalead': 'عروض CPAlead المتاحة لجهازك وبلدك.',
      'offerwall': 'عروض ومكافآت Offerwall.GG.',
      'tplayad': 'اكتشف عروض TPlayAd واكسب النقاط.',
    };
    const icons = <String, IconData>{
      'cpx_research': Icons.poll_outlined,
      'cpalead': Icons.local_offer_outlined,
      'offerwall': Icons.card_giftcard_rounded,
      'tplayad': Icons.monetization_on_rounded,
    };
    final keys = ['cpx_research', 'cpalead', 'offerwall', 'tplayad']
        .where((key) => providerEnabled[key] == true &&
            (onlyKeys == null || onlyKeys.contains(key))).toList();
    if (keys.isEmpty) {
      return [
        Card(color: Theme.of(context).colorScheme.surface, elevation: 0,
          child: ListTile(
            leading: Icon(Icons.info_outline, color: brandBlue),
            title: Text('لا توجد شركات عروض مفعّلة حالياً'),
            subtitle: Text('ستظهر الشركات هنا عندما تفعّلها الإدارة.'),
          )),
      ];
    }
    return keys.map((key) => Card(color: Theme.of(context).colorScheme.surface,
      elevation: 0,
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
          child: Icon(icons[key] ?? Icons.local_offer_outlined, color: brandBlue),
        ),
        title: Text(providerTitles[key] ?? key,
          style: const TextStyle(fontWeight: FontWeight.w800)),
        subtitle: Text(descriptions[key] ?? 'عروض ومكافآت إضافية.'),
        trailing: const Icon(Icons.open_in_new_rounded),
        onTap: () => _openProvider(key),
      ),
    )).toList();
  }

  Future<void> _openProvider(String key) async {
    if (!await _canUseService(key)) return;
    if (!mounted) return;
    if (key == 'offerwall') {
      await _openOfferwall();
    } else if (key == 'tplayad') {
      await _openTplayad();
    } else {
      await Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => ProviderOffersPage(providerKey: key),
      ));
    }
  }

  Future<void> _loadNotificationCount() async {
    if (!appNotificationsEnabled) {
      if (mounted && unreadNotificationCount != 0) {
        setState(() => unreadNotificationCount = 0);
      }
      return;
    }
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) return;
    try {
      final notifications = await Supabase.instance.client
          .from('app_notifications')
          .select('id,user_id,read_at')
          .or('user_id.is.null,user_id.eq.${user.id}');
      final receipts = await Supabase.instance.client
          .from('app_notification_reads')
          .select('notification_id,read_at,dismissed_at')
          .eq('user_id', user.id);
      final receiptMap = <String, Map<String, dynamic>>{
        for (final row in receipts)
          row['notification_id'].toString(): Map<String, dynamic>.from(row),
      };
      final unread = notifications.where((row) {
        final receipt = receiptMap[row['id'].toString()];
        if (receipt?['dismissed_at'] != null) return false;
        return receipt?['read_at'] == null && row['read_at'] == null;
      }).length;
      if (mounted) setState(() => unreadNotificationCount = unread);
    } catch (_) {}
  }

  Widget tasks({required bool challengesOnly, required VoidCallback rebuild}) {
    const regularTypes = {'daily', 'video', 'survey', 'offer'};
    final visibleTasks = availableTasks.where((item) {
      final type = item['task_type']?.toString() ?? '';
      final isChallenge = !regularTypes.contains(type);
      return isChallenge == challengesOnly;
    }).toList();
    return Scaffold(
      appBar: AppBar(
        title: Text(challengesOnly ? 'التحديات' : 'المهمات'),
        actions: [
          IconButton(onPressed: tasksLoading ? null : () async {
            await _loadTasks();
            rebuild();
          },
            icon: const Icon(Icons.refresh_rounded)),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await _loadTasks();
          rebuild();
        },
        child: ListView(padding: const EdgeInsets.all(20), children: [
          Text(challengesOnly
            ? 'تابع تقدمك وأنجز مراحل التحدي.'
            : 'أنجز المهمات المؤهلة لتحصل على النقاط بعد التحقق.'),
          const SizedBox(height: 14),
      if (tasksLoading && visibleTasks.isEmpty)
        const Center(child: Padding(padding: EdgeInsets.all(32),
          child: CircularProgressIndicator()))
      else if (tasksLoadFailed && visibleTasks.isEmpty)
        Card(color: Theme.of(context).colorScheme.surface, elevation: 0,
          child: Padding(padding: const EdgeInsets.all(22), child: Column(children: [
            Icon(Icons.cloud_off_outlined, size: 40, color: Theme.of(context).colorScheme.error),
            const SizedBox(height: 10),
            const Text('تعذر تحميل البيانات. تحقق من الاتصال ثم أعد المحاولة.', textAlign: TextAlign.center),
            const SizedBox(height: 10),
            FilledButton.icon(onPressed: tasksLoading ? null : () async { await _loadTasks(); rebuild(); },
              icon: const Icon(Icons.refresh_rounded), label: const Text('إعادة المحاولة')),
          ])))
      else if (visibleTasks.isEmpty)
        Card(color: Theme.of(context).colorScheme.surface, elevation: 0,
          child: Padding(padding: EdgeInsets.all(24), child: Column(children: [
            Icon(Icons.assignment_outlined, size: 42, color: brandBlue),
            SizedBox(height: 10),
            Text(challengesOnly ? 'لا توجد تحديات متاحة حالياً' : 'لا توجد مهمات متاحة حالياً',
              style: TextStyle(fontWeight: FontWeight.w700)),
            SizedBox(height: 6),
            Text(challengesOnly ? 'ستظهر التحديات هنا عند تفعيلها.' : 'ستظهر المهمات هنا عند تفعيلها.',
              textAlign: TextAlign.center,
              style: TextStyle(color: RewardColors.muted)),
          ])))
      else
        ...visibleTasks.map((task) {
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
          return Card(color: Theme.of(context).colorScheme.surface,
            elevation: 0,
            margin: const EdgeInsets.only(bottom: 12),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Row(children: [
                  Expanded(child: Text(task['title_ar']?.toString() ?? 'مهمة',
                    style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16))),
                  Text('+ ${task['reward_points']} نقطة',
                    style: const TextStyle(color: RewardColors.success, fontWeight: FontWeight.w800)),
                ]),
                const SizedBox(height: 5),
                Text(task['description_ar']?.toString() ?? typeText,
                  style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant)),
                const SizedBox(height: 10),
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  Text(typeText, style: const TextStyle(fontSize: 12, color: RewardColors.muted)),
                  Text(statusText, style: TextStyle(fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: pending ? RewardColors.reserved : approved ? RewardColors.success : RewardColors.muted)),
                ]),
                const SizedBox(height: 10),
                if (canClaim)
                  FilledButton.icon(
                    onPressed: taskSubmitting ? null : () async {
                      await _submitTask(taskId);
                      rebuild();
                    },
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
      ),
    );
  }

  Widget wallet() => ListView(padding: const EdgeInsets.all(20), children: [
    const Text('المحفظة', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
    const SizedBox(height: 16), balanceCard(), const SizedBox(height: 24),
    Card(color: Theme.of(context).colorScheme.surface, elevation: 0, child: Padding(padding: const EdgeInsets.all(16), child: Column(children: [
      _walletAmountRow('النقاط المتاحة', points, RewardColors.success),
      const Divider(),
      _walletAmountRow('النقاط المحجوزة', reservedPoints, RewardColors.reserved),
      const Divider(),
      _walletAmountRow('إجمالي النقاط', points + reservedPoints, brandBlue),
    ]))),
    const SizedBox(height: 18),
    const Text('سجل النقاط', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800)),
    const SizedBox(height: 10),
    if (entries.isEmpty)
      Card(color: Theme.of(context).colorScheme.surface, elevation: 0,
        child: Padding(padding: EdgeInsets.all(24),
          child: Column(children: [Icon(Icons.receipt_long, size: 38, color: brandBlue),
            SizedBox(height: 8), Text('لا توجد معاملات بعد')])))
    else
      ...entries.map((e) => Card(color: Theme.of(context).colorScheme.surface, elevation: 0,
        child: ListTile(leading: const Icon(Icons.add_circle, color: RewardColors.success),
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
      await _signOutWithEvent();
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
        style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: RewardColors.text)),
      const SizedBox(height: 10),
      const Text('أدخل كلمة المرور الجديدة لتأمين حسابك.', textAlign: TextAlign.center,
        style: TextStyle(color: RewardColors.muted)),
      const SizedBox(height: 24),
      TextField(controller: newPasswordController, obscureText: true,
        decoration: const InputDecoration(labelText: 'كلمة المرور الجديدة', prefixIcon: Icon(Icons.lock_outline))),
      const SizedBox(height: 14),
      TextField(controller: confirmNewPasswordController, obscureText: true,
        decoration: const InputDecoration(labelText: 'تأكيد كلمة المرور الجديدة', prefixIcon: Icon(Icons.lock_reset))),
      const SizedBox(height: 22),
      FilledButton(
        onPressed: authLoading ? null : saveNewPassword,
        child: authLoading ? const CircularProgressIndicator(color: RewardColors.text)
          : const Text('حفظ كلمة المرور الجديدة'),
      ),
    ],
  );

  Future<void> signOut() async {
    try {
      await _signOutWithEvent();
      if (mounted) {
        setState(() { accountSecurity = {}; });
        notice('تم تسجيل الخروج');
      }
    } catch (_) {
      if (mounted) notice('تعذر تسجيل الخروج. حاول مجدداً.');
    }
  }

  Widget _accountSubPage(String title, Widget child) => Directionality(
    textDirection: TextDirection.rtl,
    child: Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
      ),
      body: SafeArea(child: child),
    ),
  );

  Widget _accountMenuTile(
    IconData icon, String title, String subtitle, VoidCallback onTap,
  ) => Card(color: Theme.of(context).colorScheme.surface,
    elevation: 0,
    margin: const EdgeInsets.only(bottom: 9),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
    child: ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 3),
      leading: Container(
        width: 40, height: 40,
        decoration: BoxDecoration(color: Theme.of(context).colorScheme.secondaryContainer,
          borderRadius: BorderRadius.circular(12)),
        child: Icon(icon, color: Theme.of(context).colorScheme.onSecondaryContainer, size: 21),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
      subtitle: Text(subtitle, style: TextStyle(fontSize: 11, color: Theme.of(context).colorScheme.onSurfaceVariant)),
      trailing: Icon(Icons.chevron_left_rounded, color: Theme.of(context).colorScheme.onSurfaceVariant),
      onTap: onTap,
    ),
  );

  Future<void> _openAccountSubPage(String title, Widget child) async {
    await Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => _accountSubPage(title, child),
    ));
  }

  Widget account() {
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null && !authChoiceSelected) return welcomeScreen();
    if (user == null) return authFormScreen();

    final firstName = profileData['first_name']?.toString() ?? '';
    final lastName = profileData['last_name']?.toString() ?? '';
    final fullName = (profileData['display_name']?.toString().trim().isNotEmpty == true)
        ? profileData['display_name'].toString().trim()
        : '$firstName $lastName'.trim();
    final username = profileData['username']?.toString().trim() ?? '';
    final publicId = profileData['public_id']?.toString().trim() ?? '';
    final email = user.email ?? 'لا يوجد بريد إلكتروني';
    final referralCode = profileData['referral_code']?.toString() ?? '';
    final rewardedReferrals = myReferrals.where((r) => r['status'] == 'rewarded').length;
    final pendingReferrals = myReferrals.where((r) =>
      r['status'] == 'pending' || r['status'] == 'qualified').length;
    final rejectedReferrals = myReferrals.where((r) => r['status'] == 'rejected').length;

    final personalInfoPage = ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          const Text('بياناتك المسجلة',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900)),
          TextButton.icon(
            onPressed: profileSaving ? null : _editProfile,
            icon: const Icon(Icons.edit_outlined, size: 17),
            label: const Text('تعديل'),
          ),
        ]),
        if (profileLoading && !profileLoaded)
          const Center(child: Padding(padding: EdgeInsets.all(24),
            child: CircularProgressIndicator()))
        else
          Card(color: Theme.of(context).colorScheme.surface, elevation: 0,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(17)),
            child: Column(children: [
              _profileInfoRow(Icons.person_outline, 'الاسم الشخصي',
                firstName.isEmpty ? 'غير محدد' : firstName),
              const Divider(height: 1, indent: 54),
              _profileInfoRow(Icons.badge_outlined, 'النسب',
                lastName.isEmpty ? 'غير محدد' : lastName),
              const Divider(height: 1, indent: 54),
              _profileInfoRow(Icons.email_outlined, 'البريد الإلكتروني', email),
              const Divider(height: 1, indent: 54),
              _profileInfoRow(Icons.cake_outlined, 'تاريخ الازدياد',
                profileData['date_of_birth']?.toString() ?? 'غير محدد'),
              const Divider(height: 1, indent: 54),
              _profileInfoRow(Icons.location_city_outlined, 'المدينة',
                profileData['city']?.toString() ?? 'غير محدد'),
              const Divider(height: 1, indent: 54),
              _profileInfoRow(Icons.markunread_mailbox_outlined, 'الرمز البريدي',
                profileData['postal_code']?.toString() ?? 'غير محدد'),
            ]),
          ),
      ],
    );

    final referralsPage = ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(color: Theme.of(context).colorScheme.surface, elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(17)),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              const Row(children: [
                Icon(Icons.card_giftcard_rounded, color: brandBlue),
                SizedBox(width: 8),
                Text('كود دعوة الأصدقاء',
                  style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
              ]),
              const SizedBox(height: 13),
              if (referralCode.isEmpty)
                const Text('سيظهر كود الإحالة هنا عند تفعيل نظام الإحالة.')
              else
                Row(children: [
                  Expanded(child: SelectableText(referralCode,
                    style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w900,
                      letterSpacing: 1.2))),
                  IconButton(
                    tooltip: 'نسخ الكود',
                    onPressed: () async {
                      await Clipboard.setData(ClipboardData(text: referralCode));
                      if (mounted) notice('تم نسخ كود الإحالة.');
                    },
                    icon: const Icon(Icons.copy_rounded, color: brandBlue),
                  ),
                ]),
              const SizedBox(height: 8),
              const Text('مكافأة الدعوة: 20 نقطة لك و15 نقطة للصديق بعد استيفاء الشروط.',
                style: TextStyle(color: RewardColors.muted, fontSize: 12)),
              const SizedBox(height: 14),
              FilledButton.icon(onPressed: profileLoading ? null : _inviteFriends,
                icon: const Icon(Icons.share_rounded), label: const Text('دعوة الأصدقاء')),
            ]),
          ),
        ),
        const SizedBox(height: 14),
        const Text('ملخص الإحالات',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900)),
        const SizedBox(height: 9),
        if (referralsLoading)
          const LinearProgressIndicator(minHeight: 2)
        else if (referralLoadFailed)
          Card(color: Theme.of(context).colorScheme.surface, elevation: 0, child: ListTile(
            leading: const Icon(Icons.error_outline, color: RewardColors.error),
            title: const Text('تعذر تحميل الإحالات'),
            trailing: IconButton(onPressed: _loadReferralStats,
              icon: const Icon(Icons.refresh_rounded)),
          ))
        else ...[
          Row(children: [
            Expanded(child: _referralStat('إحالات ناجحة', rewardedReferrals,
              Icons.check_circle_outline_rounded)),
            const SizedBox(width: 8),
            Expanded(child: _referralStat('قيد التأهيل', pendingReferrals,
              Icons.hourglass_bottom_rounded)),
          ]),
          const SizedBox(height: 8),
          _referralStat('إحالات غير مؤهلة', rejectedReferrals,
            Icons.remove_circle_outline_rounded),
          if (myReferrals.isEmpty)
            const Padding(padding: EdgeInsets.only(top: 14),
              child: Text('لا توجد إحالات حتى الآن.',
                textAlign: TextAlign.center, style: TextStyle(color: RewardColors.muted))),
        ],
      ],
    );

    final settingsPage = _buildAppSettingsPage();

    return RefreshIndicator(
      onRefresh: _refreshAccount,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 22),
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 17, vertical: 18),
            decoration: BoxDecoration(
              color: RewardColors.primary,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Row(children: [
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(fullName.isEmpty ? 'مرحباً بك' : fullName,
                  maxLines: 1, overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: RewardColors.onPrimary,
                    fontSize: 19, fontWeight: FontWeight.w900)),
                const SizedBox(height: 5),
                Text(username.isNotEmpty ? '@$username' : email,
                  maxLines: 1, overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: RewardColors.onPrimary,
                    fontSize: 12, fontWeight: FontWeight.w700)),
                if (publicId.isNotEmpty) ...[
                  const SizedBox(height: 3),
                  Text(publicId, style: const TextStyle(color: RewardColors.onPrimary, fontSize: 11)),
                ],
              ])),
              const SizedBox(width: 12),
              Container(width: 62, height: 62,
                decoration: BoxDecoration(color: RewardColors.onPrimary.withOpacity(0.18),
                  shape: BoxShape.circle, border: Border.all(color: RewardColors.onPrimary.withOpacity(0.30))),
                child: const Icon(Icons.person_rounded, color: RewardColors.onPrimary, size: 36)),
              const SizedBox(width: 9),
              const Icon(Icons.verified_user_outlined,
                color: RewardColors.primary, size: 27),
            ]),
          ),
          const SizedBox(height: 14),
          Card(
            color: RewardColors.surface,
            elevation: 0, margin: EdgeInsets.zero,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16),
              side: BorderSide(color: _isAccountBlocked
                ? RewardColors.error : RewardColors.primary)),
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () => showDialog<void>(
                context: context,
                builder: (dialogContext) => AlertDialog(
                  title: const Text('تأمين الحساب'),
                  content: Column(mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(_isAccountBlocked ? 'حالة الحساب: مقيّد' : 'حالة الحساب: نشط'),
                      if (_isAccountBlocked &&
                          (accountSecurity['block_reason']?.toString().trim().isNotEmpty == true))
                        Text('السبب: ' + accountSecurity['block_reason'].toString()),
                      if (_isAccountBlocked) Text(_blockExpiryLabel()),
                      if (_isWalletFrozen) const Text('المحفظة مجمّدة من الإدارة.'),
                      if (activeServiceRestrictions.isNotEmpty)
                        Text('توجد قيود على ' + activeServiceRestrictions.length.toString() + ' من خدمات الحساب.'),
                    ]),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(dialogContext),
                      child: const Text('إغلاق')),
                    if (_isAccountBlocked)
                      FilledButton(onPressed: () {
                        Navigator.pop(dialogContext);
                        _openSupportCenter(appeal: true);
                      }, child: const Text('تقديم طعن')),
                  ],
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
                child: Row(children: [
                  Icon(Icons.shield_moon_outlined,
                    color: _isAccountBlocked ? Theme.of(context).colorScheme.onErrorContainer
                      : RewardColors.primary, size: 28),
                  const SizedBox(width: 12),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('تأمين الحساب',
                        style: TextStyle(fontWeight: FontWeight.w900, fontSize: 15)),
                      const SizedBox(height: 4),
                      Text('حالة الحساب والحماية',
                        style: TextStyle(fontSize: 11, color: Theme.of(context).colorScheme.onSurfaceVariant)),
                    ])),
                  Text(_isAccountBlocked ? 'مقيّد'
                    : accountSecurityLoading ? 'جارٍ التحقق' : 'نشط',
                    style: TextStyle(
                      color: _isAccountBlocked ? RewardColors.error : RewardColors.success,
                      fontWeight: FontWeight.w900, fontSize: 12)),
                  const SizedBox(width: 4),
                  Icon(Icons.chevron_left_rounded, color: Theme.of(context).colorScheme.onSurfaceVariant),
                ]),
              ),
            ),
          ),
          const SizedBox(height: 24),
          const Padding(padding: EdgeInsets.only(right: 3, bottom: 10),
            child: Text('إعدادات الحساب',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900))),
          _accountMenuTile(Icons.badge_outlined, 'المعلومات الشخصية',
            'الاسم والبريد الإلكتروني وبيانات الملف',
            () => _openAccountSubPage('المعلومات الشخصية', personalInfoPage)),
          _accountMenuTile(Icons.people_alt_outlined, 'الإحالات',
            'كود الدعوة ومتابعة الأصدقاء',
            () => _openAccountSubPage('الإحالات', referralsPage)),
          _accountMenuTile(Icons.settings_outlined, 'إعدادات التطبيق',
            'كلمة المرور والإشعارات والجلسة',
            () => _openAccountSubPage('إعدادات التطبيق', settingsPage)),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              foregroundColor: RewardColors.error,
              side: const BorderSide(color: RewardColors.error),
              padding: const EdgeInsets.symmetric(vertical: 13),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
            onPressed: signOut,
            icon: const Icon(Icons.logout_rounded),
            label: const Text('تسجيل الخروج',
              style: TextStyle(fontWeight: FontWeight.w800)),
          ),
        ],
      ),
    );
  }

  Widget _referralStat(String label, int value, IconData icon) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      borderRadius: BorderRadius.circular(14),
    ),
    child: Row(children: [
      Icon(icon, color: brandBlue, size: 20),
      const SizedBox(width: 8),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('$value', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 17)),
        Text(label, style: TextStyle(fontSize: 11, color: Theme.of(context).colorScheme.onSurfaceVariant)),
      ])),
    ]),
  );

  Widget _profileInfoRow(IconData icon, String label, String value) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
    child: Row(children: [
      Icon(icon, color: brandBlue, size: 20),
      const SizedBox(width: 12),
      Expanded(child: Text(label, style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, fontSize: 13))),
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
                    color: RewardColors.primary,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  alignment: Alignment.center,
                  child: const Text('R', style: TextStyle(
                    color: RewardColors.onPrimary, fontSize: 26, fontWeight: FontWeight.w900,
                  )),
                ),
                const SizedBox(width: 10),
                const Text('REWARD', style: TextStyle(
                  color: RewardColors.text, fontSize: 21, fontWeight: FontWeight.w900,
                  letterSpacing: 2,
                )),
              ],
            ),
            SizedBox(height: compact ? 14 : 24),
            Container(
              height: compact ? 330 : 390,
              decoration: BoxDecoration(
                color: RewardColors.primary,
                borderRadius: BorderRadius.circular(34),
                boxShadow: [
                  BoxShadow(
                    color: RewardColors.primary.withOpacity(0.22),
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
                        border: Border.all(color: RewardColors.text.withOpacity(0.07), width: 26),
                      ),
                    ),
                  ),
                  Positioned(
                    right: -52, bottom: -72,
                    child: Container(
                      width: 220, height: 220,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: RewardColors.reward.withOpacity(0.10),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 26, right: 26,
                    child: _welcomePill(Icons.bolt_rounded, 'اكسب نقاطاً'),
                  ),
                  Positioned(
                    top: 82, left: 24,
                    child: _floatingReward(Icons.stars_rounded, RewardColors.reward, 54),
                  ),
                  Positioned(
                    top: 136, right: 0, left: 0,
                    child: Column(
                      children: [
                        Container(
                          width: 118, height: 118,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: RewardColors.text.withOpacity(0.09),
                            border: Border.all(color: RewardColors.text.withOpacity(0.22), width: 1.5),
                            boxShadow: [
                              BoxShadow(color: RewardColors.reward.withOpacity(0.18), blurRadius: 34),
                            ],
                          ),
                          child: const Center(
                            child: Icon(Icons.workspace_premium_rounded, size: 66, color: RewardColors.reward),
                          ),
                        ),
                        const SizedBox(height: 15),
                        const Text('كل مهمة تقرّبك لمكافأتك',
                          style: TextStyle(color: RewardColors.onPrimary, fontSize: 18, fontWeight: FontWeight.w800),
                          textAlign: TextAlign.center),
                        const SizedBox(height: 7),
                        Text('اجمع النقاط، وتابع رصيدك، واستمتع بالمزايا',
                          style: TextStyle(color: RewardColors.onPrimary.withOpacity(0.72), fontSize: 12),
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
                    child: _floatingReward(Icons.auto_awesome_rounded, RewardColors.success, 42),
                  ),
                ],
              ),
            ),
            SizedBox(height: compact ? 22 : 30),
            const Text(
              'مرحباً بك في Reward',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 25, fontWeight: FontWeight.w900, color: RewardColors.text),
            ),
            const SizedBox(height: 8),
            const Text(
              'ابدأ رحلتك واجعل إنجازاتك تستحق المكافأة',
              textAlign: TextAlign.center,
              style: TextStyle(color: RewardColors.muted, fontSize: 14),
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
                  backgroundColor: RewardColors.primary,
                  foregroundColor: RewardColors.onPrimary,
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
                  foregroundColor: Theme.of(context).colorScheme.primary,
                  side: const BorderSide(color: RewardColors.primary, width: 1.4),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(19)),
                  backgroundColor: RewardColors.surface,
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
                Icon(Icons.shield_outlined, size: 15, color: RewardColors.muted),
                SizedBox(width: 6),
                Text('تجربة بسيطة وآمنة للبدء', style: TextStyle(color: RewardColors.muted, fontSize: 12)),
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
      color: RewardColors.onPrimary.withOpacity(0.12),
      borderRadius: BorderRadius.circular(30),
      border: Border.all(color: RewardColors.onPrimary.withOpacity(0.18)),
    ),
    child: Row(mainAxisSize: MainAxisSize.min, children: [
      Icon(icon, size: 16, color: RewardColors.primary),
      const SizedBox(width: 6),
      Text(label, style: const TextStyle(color: RewardColors.onPrimary, fontSize: 11, fontWeight: FontWeight.w700)),
    ]),
  );

  Widget _floatingReward(IconData icon, Color color, double size) => Container(
    width: size, height: size,
    decoration: BoxDecoration(
      color: RewardColors.onPrimary.withOpacity(0.12),
      shape: BoxShape.circle,
      border: Border.all(color: RewardColors.onPrimary.withOpacity(0.20)),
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
        style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: RewardColors.onPrimary),
      ),
      const SizedBox(height: 8),
      Text(
        createAccountMode ? 'أدخل معلوماتك لإنشاء حساب Reward.' : 'سجّل الدخول للمتابعة إلى حسابك.',
        style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, fontSize: 14),
      ),
      const SizedBox(height: 22),
      Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(26),
          boxShadow: [
            BoxShadow(color: RewardColors.surface.withOpacity(0.06), blurRadius: 24, offset: const Offset(0, 8)),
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
                  backgroundColor: RewardColors.primary,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  elevation: 0,
                ),
                child: authLoading
                    ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: RewardColors.onPrimary))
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
    padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
    decoration: BoxDecoration(
      color: RewardColors.primary,
      borderRadius: BorderRadius.circular(22),
      boxShadow: [
        BoxShadow(color: RewardColors.selected.withOpacity(0.14),
          blurRadius: 18, offset: const Offset(0, 8)),
      ],
    ),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        const Icon(Icons.account_balance_wallet_rounded,
          color: RewardColors.onPrimary, size: 20),
        const SizedBox(width: 8),
        const Expanded(child: Text('رصيدك الحالي',
          style: TextStyle(color: RewardColors.onPrimary, fontWeight: FontWeight.w700))),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: RewardColors.onPrimary.withOpacity(0.12),
            borderRadius: BorderRadius.circular(20),
          ),
          child: const Text('POINTS',
            style: TextStyle(color: RewardColors.onPrimary, fontSize: 10, fontWeight: FontWeight.w900)),
        ),
      ]),
      const SizedBox(height: 12),
      Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
        Flexible(child: Text('$points',
          style: const TextStyle(color: RewardColors.onPrimary, fontSize: 38,
            height: 1, fontWeight: FontWeight.w900, letterSpacing: 0.3))),
        const Padding(
          padding: EdgeInsets.only(left: 8, bottom: 3),
          child: Text('نقطة',
            style: TextStyle(color: RewardColors.onPrimary, fontSize: 14, fontWeight: FontWeight.w700)),
        ),
      ]),
      const SizedBox(height: 15),
      Container(height: 1, color: RewardColors.onPrimary.withOpacity(0.16)),
      const SizedBox(height: 12),
      Row(children: [
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('النقاط المحجوزة',
            style: TextStyle(color: RewardColors.onPrimary, fontSize: 11)),
          const SizedBox(height: 3),
          Text('$reservedPoints نقطة',
            style: const TextStyle(color: RewardColors.onPrimary, fontSize: 14, fontWeight: FontWeight.w800)),
        ])),
        TextButton.icon(
          onPressed: () => setState(() => tab = 1),
          style: TextButton.styleFrom(foregroundColor: RewardColors.onPrimary),
          icon: const Icon(Icons.arrow_back_rounded, size: 16),
          label: const Text('المحفظة'),
        ),
      ]),
    ]),
  );

  Widget taskCard(IconData icon, String title, String subtitle) => Card(color: Theme.of(context).colorScheme.surface, elevation: 0,
    child: Padding(padding: const EdgeInsets.all(14), child: Column(
      crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(icon, color: brandBlue, size: 34), const SizedBox(height: 10),
        Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
        Text(subtitle, style: const TextStyle(color: RewardColors.muted, fontSize: 12)),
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
          Card(color: RewardColors.selected, child: const Padding(
            padding: EdgeInsets.all(14),
            child: Text('لديك طعن مفتوح بالفعل. افتح التذكرة من القائمة لمتابعة الردود.'),
          )),
        if (showForm) Card(color: Theme.of(context).colorScheme.surface,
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
                icon: sending ? const SizedBox(width:16,height:16,child:CircularProgressIndicator(strokeWidth:2,color:RewardColors.onPrimary))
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
        ...tickets.map((ticket) => Card(color: Theme.of(context).colorScheme.surface,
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
                  color: isUser ? RewardColors.selected : RewardColors.selected,
                  borderRadius: BorderRadius.circular(12)),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(isUser ? 'أنت' : 'الدعم', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 12)),
                  const SizedBox(height: 5),
                  Text(m['body']?.toString() ?? ''),
                  const SizedBox(height: 4),
                  Text(DateTime.tryParse(m['created_at']?.toString() ?? '')?.toLocal().toString().split('.').first ?? '',
                    style: const TextStyle(fontSize: 10, color: RewardColors.muted)),
                ]),
              ));
          }).toList())),
        if (widget.ticket['status'] != 'closed')
          SafeArea(top: false, child: Padding(padding: const EdgeInsets.all(12), child: Row(children: [
            Expanded(child: TextField(controller: reply, minLines: 1, maxLines: 4,
              decoration: const InputDecoration(hintText: 'اكتب ردك...', border: OutlineInputBorder()))),
            const SizedBox(width: 8),
            IconButton.filled(onPressed: sending ? null : _sendReply,
              icon: sending ? const SizedBox(width:16,height:16,child:CircularProgressIndicator(strokeWidth:2,color:RewardColors.text))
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
  void didChangeDependencies() {
    super.didChangeDependencies();
    controller.setBackgroundColor(Theme.of(context).scaffoldBackgroundColor);
  }

  @override
  void initState() {
    super.initState();
    controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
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
          // Keep task flows inside Reward; block external app/deep-link handoffs.
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('هذا الرابط يتطلب تطبيقاً خارجياً ولا يمكن فتحه داخل Reward.')),
            );
          }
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
        title: const Text('إكمال المهمة'),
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
      Card(color: Theme.of(context).colorScheme.surface, elevation: 0, child: Padding(padding: const EdgeInsets.all(18),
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
          const Text('شروط الصرف: طلب واحد كل 48 ساعة، وتتم مراجعة الطلب خلال مدة تصل إلى 48 ساعة.', style: TextStyle(color: RewardColors.muted, fontSize: 12)),
          const SizedBox(height:14),
          FilledButton(onPressed:loading?null:submit,child:loading?const CircularProgressIndicator():const Text('إرسال الطلب')),
        ]))),
      const SizedBox(height:20),
      const Text('طلباتي السابقة',style:TextStyle(fontSize:20,fontWeight:FontWeight.w800)),
      if(requests.isEmpty) const Text('لا توجد طلبات بعد.')
      else ...requests.map((raw){
        final r = Map<String, dynamic>.from(raw as Map);
        final pending = r['status'] == 'pending';
        return Card(color: Theme.of(context).colorScheme.surface,elevation:0,child:ListTile(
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
      return Card(color: Theme.of(context).colorScheme.surface,elevation:0,child:Padding(padding:const EdgeInsets.all(14),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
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
    textAlign: TextAlign.center, style: TextStyle(color: RewardColors.muted, fontSize: 11));
}


class RewardNotificationsPage extends StatefulWidget {
  const RewardNotificationsPage({super.key});
  @override
  State<RewardNotificationsPage> createState() => _RewardNotificationsPageState();
}

class _RewardNotificationsPageState extends State<RewardNotificationsPage> {
  bool loading = true;
  bool busy = false;
  List<Map<String, dynamic>> notifications = [];
  Map<String, Map<String, dynamic>> receipts = {};

  @override
  void initState() { super.initState(); load(); }

  Future<void> load() async {
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) {
      if (mounted) setState(() { notifications = []; loading = false; });
      return;
    }
    setState(() => loading = true);
    try {
      final rows = await Supabase.instance.client
          .from('app_notifications')
          .select('id,user_id,title,body,created_at,read_at')
          .or('user_id.is.null,user_id.eq.${user.id}')
          .order('created_at', ascending: false)
          .limit(100);
      final readRows = await Supabase.instance.client
          .from('app_notification_reads')
          .select('notification_id,user_id,read_at,dismissed_at')
          .eq('user_id', user.id);
      final nextReceipts = <String, Map<String, dynamic>>{
        for (final row in readRows)
          row['notification_id'].toString(): Map<String, dynamic>.from(row),
      };
      final nextNotifications = List<Map<String, dynamic>>.from(rows)
          .where((row) => nextReceipts[row['id'].toString()]?['dismissed_at'] == null)
          .toList();
      if (!mounted) return;
      setState(() {
        notifications = nextNotifications;
        receipts = nextReceipts;
        loading = false;
      });
    } catch (_) {
      if (mounted) {
        setState(() => loading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تعذر تحميل الإشعارات. حاول مجدداً.')),
        );
      }
    }
  }

  bool _isRead(Map<String, dynamic> row) {
    final receipt = receipts[row['id'].toString()];
    return receipt?['read_at'] != null || row['read_at'] != null;
  }

  Future<void> _saveReceipt(Map<String, dynamic> row, {bool dismiss = false}) async {
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) return;
    final id = row['id'].toString();
    final now = DateTime.now().toUtc().toIso8601String();
    final current = receipts[id] ?? {};
    await Supabase.instance.client.from('app_notification_reads').upsert({
      'notification_id': id,
      'user_id': user.id,
      'read_at': current['read_at'] ?? now,
      'dismissed_at': dismiss ? now : current['dismissed_at'],
    }, onConflict: 'notification_id,user_id');
    receipts[id] = {
      ...current,
      'notification_id': id,
      'user_id': user.id,
      'read_at': current['read_at'] ?? now,
      'dismissed_at': dismiss ? now : current['dismissed_at'],
    };
  }

  Future<void> markRead(Map<String, dynamic> row) async {
    if (_isRead(row)) return;
    try {
      await _saveReceipt(row);
      if (mounted) setState(() {});
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تعذر تحديث حالة الإشعار.')),
      );
    }
  }

  Future<void> dismissOne(Map<String, dynamic> row) async {
    final index = notifications.indexWhere((item) => item['id'] == row['id']);
    if (index < 0) return;
    setState(() => notifications.removeAt(index));
    try {
      await _saveReceipt(row, dismiss: true);
    } catch (_) {
      if (mounted) {
        setState(() {
          if (!notifications.any((item) => item['id'] == row['id'])) {
            notifications.insert(index.clamp(0, notifications.length).toInt(), row);
          }
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تعذر حذف الإشعار. أُعيد إلى القائمة.')),
        );
      }
    }
  }

  Future<void> openNotification(Map<String, dynamic> row) async {
    await markRead(row);
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          backgroundColor: RewardColors.surface,
          title: Text(
            row['title']?.toString() ?? 'إشعار',
            style: const TextStyle(color: RewardColors.text, fontWeight: FontWeight.w800),
          ),
          content: SingleChildScrollView(
            child: Text(
              row['body']?.toString() ?? '',
              style: const TextStyle(color: RewardColors.muted, height: 1.6),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('إغلاق', style: TextStyle(color: RewardColors.primary)),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmAndClear({required bool readOnly}) async {
    final selected = readOnly
        ? notifications.where(_isRead).toList()
        : List<Map<String, dynamic>>.from(notifications);
    if (selected.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(readOnly ? 'لا توجد إشعارات مقروءة لتنظيفها.' : 'لا توجد إشعارات لتنظيفها.')),
      );
      return;
    }
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(readOnly ? 'تنظيف الإشعارات المقروءة' : 'تنظيف جميع الإشعارات'),
        content: Text(readOnly
            ? 'سيتم إخفاء ${selected.length} إشعار مقروء من حسابك فقط.'
            : 'سيتم إخفاء ${selected.length} إشعار من حسابك فقط، دون حذفها من سجلات الإدارة.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('إلغاء')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('تنظيف')),
        ],
      ),
    );
    if (ok != true) return;
    setState(() => busy = true);
    try {
      for (final row in selected) {
        await _saveReceipt(row, dismiss: true);
      }
      if (!mounted) return;
      setState(() {
        final ids = selected.map((e) => e['id']).toSet();
        notifications.removeWhere((row) => ids.contains(row['id']));
        busy = false;
      });
    } catch (_) {
      if (mounted) {
        setState(() => busy = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تعذر تنظيف الإشعارات. حاول مجدداً.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final unread = notifications.where((row) => !_isRead(row)).length;

    String notificationText(Map<String, dynamic> row) =>
        '${row['title'] ?? ''} ${row['body'] ?? ''}'
            .toLowerCase()
            .replaceAll(RegExp(r'[\u064B-\u065F\u0670ـ]'), '');

    IconData iconFor(Map<String, dynamic> row) {
      final value = notificationText(row);
      if (value.contains('مكاف') || value.contains('نقاط') || value.contains('ربح') || value.contains('reward') || value.contains('point')) return Icons.card_giftcard_rounded;
      if (value.contains('مهم') || value.contains('عرض') || value.contains('استبيان') || value.contains('استطلاع') || value.contains('task') || value.contains('offer') || value.contains('survey')) return Icons.assignment_turned_in_rounded;
      if (value.contains('محفظ') || value.contains('رصيد') || value.contains('سحب') || value.contains('شحن') || value.contains('تعبئ') || value.contains('wallet') || value.contains('payment')) return Icons.account_balance_wallet_rounded;
      if (value.contains('دعم') || value.contains('رسالة') || value.contains('تذكر') || value.contains('شكوى') || value.contains('support') || value.contains('ticket')) return Icons.support_agent_rounded;
      if (value.contains('امن') || value.contains('حظر') || value.contains('تقييد') || value.contains('تحقق') || value.contains('دخول') || value.contains('security') || value.contains('blocked')) return Icons.shield_rounded;
      if (value.contains('احال') || value.contains('دعوة') || value.contains('صديق') || value.contains('referral')) return Icons.group_add_rounded;
      if (value.contains('تحديث') || value.contains('صيان') || value.contains('نظام') || value.contains('update') || value.contains('system')) return Icons.campaign_rounded;
      return Icons.info_outline_rounded;
    }

    Color iconColor(Map<String, dynamic> row) {
      final value = notificationText(row);
      if (value.contains('مكاف') || value.contains('نقاط') || value.contains('ربح') || value.contains('reward') || value.contains('point')) return RewardColors.primary;
      if (value.contains('مهم') || value.contains('عرض') || value.contains('استبيان') || value.contains('استطلاع') || value.contains('task') || value.contains('offer') || value.contains('survey')) return RewardColors.success;
      if (value.contains('محفظ') || value.contains('رصيد') || value.contains('سحب') || value.contains('شحن') || value.contains('تعبئ') || value.contains('wallet') || value.contains('payment')) return RewardColors.primary;
      if (value.contains('دعم') || value.contains('رسالة') || value.contains('تذكر') || value.contains('شكوى') || value.contains('support') || value.contains('ticket')) return RewardColors.reserved;
      if (value.contains('امن') || value.contains('حظر') || value.contains('تقييد') || value.contains('تحقق') || value.contains('دخول') || value.contains('security') || value.contains('blocked')) return RewardColors.error;
      if (value.contains('احال') || value.contains('دعوة') || value.contains('صديق') || value.contains('referral')) return RewardColors.primary;
      if (value.contains('تحديث') || value.contains('صيان') || value.contains('نظام') || value.contains('update') || value.contains('system')) return RewardColors.primary;
      return RewardColors.primary;
    }

    Color iconBackground(Map<String, dynamic> row) {
      final c = iconColor(row);
      if (c == RewardColors.primary) return RewardColors.selected;
      if (c == RewardColors.success) return RewardColors.selected;
      if (c == RewardColors.primary) return RewardColors.selected;
      if (c == RewardColors.reserved) return RewardColors.selected;
      if (c == RewardColors.error) return RewardColors.selected;
      if (c == RewardColors.primary) return RewardColors.selected;
      if (c == RewardColors.primary) return RewardColors.selected;
      return RewardColors.selected;
    }

    String shortTime(dynamic raw) {
      final date = DateTime.tryParse(raw?.toString() ?? '')?.toLocal();
      if (date == null) return '';
      final diff = DateTime.now().difference(date);
      if (diff.inMinutes < 1) return 'الآن';
      if (diff.inHours < 1) return 'منذ ${diff.inMinutes} دقيقة';
      if (diff.inDays < 1) return 'منذ ${diff.inHours} ساعة';
      if (diff.inDays == 1) return 'أمس';
      return 'منذ ${diff.inDays} أيام';
    }

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Material(
        color: Theme.of(context).colorScheme.surface,
        child: Column(children: [
          Container(
            padding: const EdgeInsets.fromLTRB(12, 8, 14, 8),
            decoration: const BoxDecoration(
              color: RewardColors.selected,
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
            child: Row(children: [
              Expanded(child: Text(
                unread > 0 ? '$unread إشعارات جديدة' : '${notifications.length} إشعارات',
                style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontSize: 15, fontWeight: FontWeight.w800),
              )),
              IconButton(
                visualDensity: VisualDensity.compact,
                tooltip: 'إغلاق',
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.close_rounded, color: RewardColors.text, size: 21),
              ),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 5, 12, 3),
            child: Row(children: [
              Expanded(child: Text(
                '${notifications.length} إشعار',
                style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, fontSize: 11, fontWeight: FontWeight.w600),
              )),
              TextButton(
                style: TextButton.styleFrom(visualDensity: VisualDensity.compact, padding: const EdgeInsets.symmetric(horizontal: 6)),
                onPressed: busy || unread == 0 ? null : () async {
                  setState(() => busy = true);
                  try {
                    for (final row in notifications.where((row) => !_isRead(row)).toList()) {
                      await _saveReceipt(row);
                    }
                    if (mounted) setState(() => busy = false);
                  } catch (_) {
                    if (mounted) setState(() => busy = false);
                    if (mounted) ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('تعذر تحديث حالة الإشعارات.')),
                    );
                  }
                },
                child: Text('تحديد الكل كمقروء', style: TextStyle(color: Theme.of(context).colorScheme.primary, fontSize: 11)),
              ),
            ]),
          ),
          if (busy) const LinearProgressIndicator(minHeight: 2),
          Expanded(
            child: loading
              ? const Center(child: CircularProgressIndicator())
              : notifications.isEmpty
                ? Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
                    Icon(Icons.notifications_off_outlined, size: 38, color: RewardColors.muted),
                    SizedBox(height: 8),
                    Text('لا توجد إشعارات حالياً', style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, fontSize: 12, fontWeight: FontWeight.w700)),
                  ]))
                : RefreshIndicator(
                    onRefresh: load,
                    child: ListView.separated(
                      padding: const EdgeInsets.fromLTRB(10, 4, 10, 8),
                      itemCount: notifications.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 2),
                      itemBuilder: (context, index) {
                        final row = notifications[index];
                        final read = _isRead(row);
                        return Dismissible(
                          key: ValueKey('notification-${row['id']}'),
                          direction: DismissDirection.horizontal,
                          background: Container(
                            alignment: Alignment.centerRight,
                            padding: const EdgeInsets.symmetric(horizontal: 18),
                            decoration: BoxDecoration(color: RewardColors.error, borderRadius: BorderRadius.circular(12)),
                            child: const Icon(Icons.delete_outline_rounded, color: RewardColors.text),
                          ),
                          secondaryBackground: Container(
                            alignment: Alignment.centerLeft,
                            padding: const EdgeInsets.symmetric(horizontal: 18),
                            decoration: BoxDecoration(color: RewardColors.error, borderRadius: BorderRadius.circular(12)),
                            child: const Icon(Icons.delete_outline_rounded, color: RewardColors.text),
                          ),
                          onDismissed: (_) => dismissOne(row),
                          child: AnimatedContainer(
                          duration: const Duration(milliseconds: 220),
                          curve: Curves.easeOutCubic,
                          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 6),
                          decoration: BoxDecoration(
                            color: read ? Theme.of(context).colorScheme.surfaceContainerLow : Theme.of(context).colorScheme.surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
                            Container(
                              width: 32, height: 32,
                              decoration: BoxDecoration(color: iconBackground(row), borderRadius: BorderRadius.circular(10)),
                              child: Icon(iconFor(row), color: iconColor(row), size: 18),
                            ),
                            const SizedBox(width: 8),
                            Expanded(child: InkWell(
                              borderRadius: BorderRadius.circular(7),
                              onTap: () => openNotification(row),
                              child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                                Row(children: [
                                  Expanded(child: Text(
                                    row['title']?.toString() ?? 'إشعار',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontWeight: read ? FontWeight.w600 : FontWeight.w800, fontSize: 11),
                                  )),
                                  if (!read) Container(
                                    margin: const EdgeInsets.only(right: 4),
                                    padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                                    decoration: BoxDecoration(color: RewardColors.primary, borderRadius: BorderRadius.circular(10)),
                                    child: const Text('جديد', style: TextStyle(color: RewardColors.text, fontSize: 8, fontWeight: FontWeight.w700)),
                                  ),
                                ]),
                                const SizedBox(height: 2),
                                Text(
                                  row['body']?.toString() ?? '',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, fontSize: 10, height: 1.2),
                                ),
                                const SizedBox(height: 2),
                                Text(shortTime(row['created_at']), style: TextStyle(fontSize: 9, color: Theme.of(context).colorScheme.onSurfaceVariant)),
                              ]),
                            )),
                            IconButton(
                              tooltip: 'حذف الإشعار',
                              visualDensity: VisualDensity.compact,
                              constraints: const BoxConstraints.tightFor(width: 28, height: 28),
                              padding: EdgeInsets.zero,
                              onPressed: busy ? null : () => dismissOne(row),
                              icon: Icon(Icons.close_rounded, color: Theme.of(context).colorScheme.onSurfaceVariant, size: 16),
                            ),
                          ]),
                          ),
                        );
                      },
                    ),
                  ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 2, 10, 8),
            child: Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                style: TextButton.styleFrom(visualDensity: VisualDensity.compact, padding: const EdgeInsets.symmetric(horizontal: 6)),
                onPressed: busy ? null : () => _confirmAndClear(readOnly: true),
                child: Text('تنظيف المقروءة', style: TextStyle(color: Theme.of(context).colorScheme.primary, fontSize: 10)),
              ),
            ),
          ),
        ]),
      ),
    );
  }
}

class ProviderOffersPage extends StatefulWidget {
  const ProviderOffersPage({super.key, required this.providerKey});
  final String providerKey;
  @override
  State<ProviderOffersPage> createState() => _ProviderOffersPageState();
}

class _ProviderOffersPageState extends State<ProviderOffersPage> {
  bool loading = true;
  String? errorMessage;
  List<Map<String, dynamic>> items = [];
  final Set<String> expandedConditions = <String>{};

  bool get isCpx => widget.providerKey == 'cpx_research';
  String get functionName => isCpx ? 'cpx-research-surveys' : 'cpalead-offers';
  String get pageTitle => isCpx ? 'استبيانات' : 'العروض';

  @override
  void initState() { super.initState(); load(); }

  Future<void> load() async {
    if (mounted) setState(() { loading = true; errorMessage = null; });
    try {
      final prefs = await SharedPreferences.getInstance();
      final deviceId = prefs.getString('reward_security_device_install_id');
      final response = await Supabase.instance.client.functions.invoke(
        functionName,
        headers: deviceId == null || deviceId.isEmpty ? {} : {'x-device-id': deviceId},
      ).timeout(const Duration(seconds: 25));
      final data = response.data;
      if (response.status != 200 || data is! Map) {
        throw Exception('تعذر جلب البيانات حالياً.');
      }
      final raw = data[isCpx ? 'surveys' : 'offers'];
      if (raw is! List) throw Exception('استجابة الخدمة غير صالحة.');
      final parsed = List<Map<String, dynamic>>.from(
        raw.map((item) => Map<String, dynamic>.from(item as Map)),
      );
      if (!mounted) return;
      setState(() { items = parsed; loading = false; });
    } on FunctionException catch (e) {
      final details = e.details;
      var message = 'تعذر تحميل البيانات حالياً.';
      if (details is Map) {
        final code = details['error']?.toString() ?? '';
        if (code == 'service_restricted') message = 'هذه الخدمة مقيّدة على حسابك حالياً. راجع التنبيه أعلى الصفحة.';
        if (code == 'ip_blocked' || code == 'device_blocked') message = 'تم تقييد الوصول لأسباب أمنية. تواصل مع الدعم للمراجعة.';
        if (code == 'cpx_not_configured') message = 'الخدمة غير مكتملة الإعداد حالياً.';
        if (code == 'rate_limited') message = 'تم الوصول إلى حد الطلبات مؤقتاً. حاول بعد قليل.';
      }
      if (mounted) setState(() { errorMessage = message; loading = false; });
    } on TimeoutException {
      if (mounted) setState(() { errorMessage = 'استغرق تحميل البيانات وقتاً أطول من المعتاد. تحقق من الإنترنت وحاول مجدداً.'; loading = false; });
    } catch (_) {
      if (mounted) setState(() {
        errorMessage = 'تعذر تحميل البيانات حالياً. تحقق من اتصال الإنترنت وحاول مجدداً.';
        loading = false;
      });
    }
  }

  Future<void> openOffer(Map<String, dynamic> item) async {
    final raw = item['href'] ?? item['link'];
    final uri = Uri.tryParse(raw?.toString() ?? '');
    if (uri == null || uri.scheme != 'https') {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('رابط الاستبيان غير صالح.')),
      );
      return;
    }
    await Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => OfferwallWebViewPage(uri: uri),
    ));
  }

  String _offerText(dynamic value, [String fallback = '']) {
    final text = value?.toString().trim() ?? '';
    return text.isEmpty || text.toLowerCase() == 'null' ? fallback : text;
  }

  IconData _offerIcon(Map<String, dynamic> item) {
    final text = [item['title'], item['description'], item['long_description'],
      item['conversion'], item['payout_type']]
      .map((v) => v?.toString().toLowerCase() ?? '').join(' ');
    if (RegExp(r'game|لعبة|ألعاب').hasMatch(text)) return Icons.sports_esports_rounded;
    if (RegExp(r'app|application|install|تطبيق|تثبيت').hasMatch(text)) return Icons.smartphone_rounded;
    if (RegExp(r'sign.?up|register|account|تسجيل|حساب').hasMatch(text)) return Icons.person_add_alt_1_rounded;
    if (RegExp(r'shop|shopping|purchase|شراء|تسوق|متجر').hasMatch(text)) return Icons.shopping_bag_rounded;
    if (RegExp(r'survey|question|استبيان|استطلاع').hasMatch(text)) return Icons.assignment_rounded;
    if (RegExp(r'video|watch|فيديو|مشاهدة').hasMatch(text)) return Icons.play_circle_rounded;
    if (RegExp(r'download|تحميل').hasMatch(text)) return Icons.download_rounded;
    if (RegExp(r'website|web|visit|موقع|زيارة').hasMatch(text)) return Icons.language_rounded;
    return Icons.local_offer_rounded;
  }

  Widget _offerDetail(String label, dynamic value) {
    final text = _offerText(value);
    if (text.isEmpty) return const SizedBox.shrink();
    return Padding(padding: const EdgeInsets.only(bottom: 4),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('$label: ', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w800)),
        Expanded(child: Text(text, style: const TextStyle(fontSize: 10, height: 1.35))),
      ]));
  }

  Widget _offerCard(Map<String, dynamic> item) {
    final id = _offerText(item['id'], _offerText(item['title'], 'offer'));
    final expanded = expandedConditions.contains(id);
    final title = _offerText(item['title'], 'عرض');
    final description = _offerText(item['description'], _offerText(item['long_description']));
    final points = item['reward_points'] is num
      ? (item['reward_points'] as num).round()
      : int.tryParse(item['reward_points']?.toString() ?? '') ?? 0;
    final events = item['events'] is List ? List<dynamic>.from(item['events'] as List) : <dynamic>[];
    final device = _offerText(item['device']);
    return Card(color: Theme.of(context).colorScheme.surface, elevation: 0, margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(11),
        side: BorderSide(color: Theme.of(context).colorScheme.outlineVariant)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(children: [
            Container(width: 34, height: 34,
              decoration: BoxDecoration(color: Theme.of(context).colorScheme.surfaceContainerHighest, borderRadius: BorderRadius.circular(9)),
              child: Icon(_offerIcon(item), color: RewardColors.primary, size: 19)),
            const SizedBox(width: 8),
            Expanded(flex: 5, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, maxLines: 1, overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: Theme.of(context).colorScheme.onSurface)),
              if (device.isNotEmpty || events.isNotEmpty)
                Text([device, if (events.isNotEmpty) '${events.length} مراحل'].where((v) => v.isNotEmpty).join(' · '),
                  maxLines: 1, overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 10, color: Theme.of(context).colorScheme.onSurface)),
            ])),
            Expanded(flex: 3, child: Column(children: [
              Text(points > 0 ? points.toString() : '—',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w900, color: Theme.of(context).colorScheme.onSurface)),
              Text('نقطة', style: TextStyle(fontSize: 9, color: Theme.of(context).colorScheme.onSurface)),
            ])),
            Expanded(flex: 4, child: TextButton(
              style: TextButton.styleFrom(minimumSize: const Size(0, 30),
                padding: const EdgeInsets.symmetric(horizontal: 2), tapTargetSize: MaterialTapTargetSize.shrinkWrap),
              onPressed: () => setState(() {
                if (expanded) { expandedConditions.remove(id); }
                else { expandedConditions.add(id); }
              }),
              child: Text(expanded ? 'إخفاء التفاصيل' : 'الشروط والتفاصيل',
                textAlign: TextAlign.center, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700)),
            )),
          ]),
          if (description.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(description, maxLines: 2, overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 10, color: Theme.of(context).colorScheme.onSurface, height: 1.35)),
          ],
          if (expanded) ...[
            const SizedBox(height: 7),
            Container(
              padding: const EdgeInsets.all(9),
              decoration: BoxDecoration(color: Theme.of(context).colorScheme.surfaceContainerHighest, borderRadius: BorderRadius.circular(8)),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('تفاصيل العرض', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w900)),
                const SizedBox(height: 5),
                if (events.isNotEmpty) ...[
                  const Text('مراحل الإنجاز', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800)),
                  ...events.map((event) {
                    if (event is! Map) return const SizedBox.shrink();
                    final row = Map<String, dynamic>.from(event);
                    final name = _offerText(row['title'] ?? row['name'] ?? row['description'], 'مرحلة');
                    final reward = row['reward_points'] ?? row['points'] ?? row['reward'];
                    return Padding(padding: const EdgeInsets.only(top: 4),
                      child: Row(children: [
                        const Icon(Icons.check_circle_outline, size: 13, color: RewardColors.muted),
                        const SizedBox(width: 5),
                        Expanded(child: Text(name, style: const TextStyle(fontSize: 10))),
                        if (reward != null) Text('$reward نقطة', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w800)),
                      ]));
                  }),
                  const SizedBox(height: 5),
                ],
                _offerDetail('الأجهزة', item['device']),
                _offerDetail('الدول المؤهلة', item['countries']),
                _offerDetail('طريقة الإنجاز', item['conversion']),
                _offerDetail('نوع المكافأة', item['payout_type']),
                _offerDetail('طريقة التحقق', item['verification_method']),
                _offerDetail('مدة المراجعة', item['review_period_hours'] == null ? null : '${item['review_period_hours']} ساعة'),
                _offerDetail('شروط الدفع', item['payment_terms_label']),
                _offerDetail('الحد اليومي', item['daily_cap']),
              ]),
            ),
          ],
          const SizedBox(height: 7),
          Align(alignment: Alignment.centerLeft, child: FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size(88, 32),
              visualDensity: VisualDensity.compact, padding: const EdgeInsets.symmetric(horizontal: 13),
              backgroundColor: Theme.of(context).colorScheme.primary, foregroundColor: RewardColors.text),
            onPressed: () => openOffer(item),
            child: const Text('ابدأ العرض', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700)),
          )),
        ]),
      ),
    );
  }

  Widget _surveyCard(Map<String, dynamic> item) {
    final id = item['id']?.toString() ?? '';
    final expanded = expandedConditions.contains(id);
    final payout = (item['payout'] as num?)?.toDouble() ?? 0;
    // CPX account currency factor: 300 user points per USD payout.
    final points = (payout * 300).round();
    final duration = (item['loi'] as num?)?.toInt() ?? 0;
    final ratingValue = (item['statistics_rating_avg'] as num?)?.toDouble() ?? 0;
    final rating = ratingValue > 0 ? ratingValue.toStringAsFixed(1) : '—';

    return Card(color: Theme.of(context).colorScheme.surface,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => openOffer(item),
        child: Padding(
          padding: const EdgeInsets.all(11),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text('استبيان',
                      style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text('متاح',
                      style: TextStyle(color: RewardColors.success, fontSize: 10, fontWeight: FontWeight.w700)),
                  ),
                ],
              ),
              const SizedBox(height: 9),
              Row(
                children: [
                  Expanded(child: _surveyMetric('النقاط', '$points نقطة')),
                  Expanded(child: _surveyMetric('التقييم', rating, showStar: true)),
                  Expanded(child: _surveyMetric('المدة', duration > 0 ? '$duration دقيقة' : '—')),
                ],
              ),
              const SizedBox(height: 8),
              const Divider(height: 1, color: RewardColors.outline),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  style: TextButton.styleFrom(
                    minimumSize: const Size(0, 32),
                    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  onPressed: () {
                    setState(() {
                      if (expanded) {
                        expandedConditions.remove(id);
                      } else {
                        expandedConditions.add(id);
                      }
                    });
                  },
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(expanded ? 'إخفاء الشروط' : 'عرض الشروط',
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                      const SizedBox(width: 4),
                      Icon(expanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down, size: 18),
                    ],
                  ),
                ),
              ),
              if (expanded)
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(top: 3),
                  padding: const EdgeInsets.all(9),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('شروط المشاركة',
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800)),
                      SizedBox(height: 5),
                      Text('• أجب عن الأسئلة بصدق ودقة.',
                        style: TextStyle(fontSize: 11, height: 1.5)),
                      Text('• أكمل جميع الأسئلة المطلوبة.',
                        style: TextStyle(fontSize: 11, height: 1.5)),
                      Text('• تُضاف النقاط بعد تأكيد إكمال الاستبيان.',
                        style: TextStyle(fontSize: 11, height: 1.5)),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _surveyMetric(String label, String value, {bool showStar = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(fontSize: 10, color: Theme.of(context).colorScheme.onSurface)),
        const SizedBox(height: 3),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (showStar && value != '—') ...[
              const Icon(Icons.star_rounded, color: RewardColors.reward, size: 14),
              const SizedBox(width: 2),
            ],
            Flexible(
              child: Text(value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: Theme.of(context).colorScheme.onSurface)),
            ),
          ],
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          elevation: 0,
          title: Text(pageTitle),
        ),
        body: loading
            ? const Center(child: CircularProgressIndicator())
            : errorMessage != null
                ? Center(child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                      const Icon(Icons.cloud_off_outlined, size: 44, color: RewardColors.muted),
                      const SizedBox(height: 12),
                      Text(errorMessage!, textAlign: TextAlign.center),
                      const SizedBox(height: 12),
                      FilledButton.icon(onPressed: load,
                        icon: const Icon(Icons.refresh_rounded), label: const Text('إعادة المحاولة')),
                    ]),
                  ))
                : items.isEmpty
                    ? Center(child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(isCpx
                          ? 'لا توجد استبيانات متاحة الآن. جرّب لاحقاً.'
                          : 'لا توجد عروض متاحة حالياً.',
                          textAlign: TextAlign.center),
                      ))
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(12, 12, 12, 20),
                        itemCount: items.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 8),
                        itemBuilder: (context, index) {
                          final item = items[index];
                          if (isCpx) return _surveyCard(item);
                          return _offerCard(item);
                        },
                      ),
      ),
    );
  }
}
