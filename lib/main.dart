import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'theme/reward_colors.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';

RewardPalette _rewardPalette(BuildContext context) => Theme.of(context).extension<RewardPalette>()!;

// Apply the active theme's foreground color to every Material text role.
// This prevents label/button/title styles from retaining an unsuitable color
// when the app switches between light and dark themes.
TextTheme _textThemeWithColor(TextTheme source, Color color) => source.copyWith(
  displayLarge: source.displayLarge?.copyWith(color: color),
  displayMedium: source.displayMedium?.copyWith(color: color),
  displaySmall: source.displaySmall?.copyWith(color: color),
  headlineLarge: source.headlineLarge?.copyWith(color: color),
  headlineMedium: source.headlineMedium?.copyWith(color: color),
  headlineSmall: source.headlineSmall?.copyWith(color: color),
  titleLarge: source.titleLarge?.copyWith(color: color),
  titleMedium: source.titleMedium?.copyWith(color: color),
  titleSmall: source.titleSmall?.copyWith(color: color),
  bodyLarge: source.bodyLarge?.copyWith(color: color),
  bodyMedium: source.bodyMedium?.copyWith(color: color),
  bodySmall: source.bodySmall?.copyWith(color: color),
  labelLarge: source.labelLarge?.copyWith(color: color),
  labelMedium: source.labelMedium?.copyWith(color: color),
  labelSmall: source.labelSmall?.copyWith(color: color),
);

final supabaseUrl = 'https://bfehvjgegfomcosspueo.supabase.co';
final supabasePublishableKey = 'sb_publishable_hjhicr61SMBvqKfVaB4oFg_i70pmsKS';
final authRedirectUrl = 'com.otmanebenay.reward://login-callback/';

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
  runApp( RewardApp());
}
final ValueNotifier<ThemeMode> rewardThemeMode = ValueNotifier<ThemeMode>(ThemeMode.system);

class RewardApp extends StatelessWidget {
   RewardApp({super.key});

  ThemeData _darkTheme() => ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: const ColorScheme(
      brightness: Brightness.dark,
      primary: Color(0xFF00E5FF), onPrimary: Color(0xFF0F1424),
      secondary: Color(0xFF00E5FF), onSecondary: Color(0xFF0F1424),
      error: Color(0xFFFF8A80), onError: Color(0xFF0F1424),
      surface: Color(0xFF1B2740), onSurface: Color(0xFFF4F7FB),
      surfaceContainerHighest: Color(0xFF26344F), onSurfaceVariant: Color(0xFFB4C0D6),
      outline: Color(0xFF40516F), outlineVariant: Color(0xFF40516F),
      shadow: Colors.black, scrim: Colors.black, inverseSurface: Color(0xFFF4F7FB),
      onInverseSurface: Color(0xFF0F1424), inversePrimary: Color(0xFF00E5FF),
      surfaceTint: Colors.transparent,
    ),
    extensions: const [RewardPalette(
      background: Color(0xFF0F1424), surface: Color(0xFF1B2740),
      selected: Color(0xFF26344F), primary: Color(0xFF00E5FF),
      onPrimary: Color(0xFF0F1424), text: Color(0xFFF4F7FB),
      muted: Color(0xFFB4C0D6), reward: Color(0xFFFFD27A),
      success: Color(0xFF6EE7A0), reserved: Color(0xFFFFB74D),
      error: Color(0xFFFF8A80), outline: Color(0xFF40516F),
    )],
    scaffoldBackgroundColor: const Color(0xFF0F1424),
    cardTheme: const CardThemeData(color: Color(0xFF1B2740), surfaceTintColor: Colors.transparent, elevation: 0),
    appBarTheme: const AppBarTheme(backgroundColor: Color(0xFF0F1424), foregroundColor: Color(0xFFF4F7FB), surfaceTintColor: Colors.transparent, elevation: 0),
    dividerColor: const Color(0xFF40516F),
    textTheme: _textThemeWithColor(ThemeData.dark(useMaterial3: true).textTheme, const Color(0xFFF4F7FB)),
    iconTheme: const IconThemeData(color: Color(0xFF00E5FF)),
  );

  ThemeData _lightTheme() {
    final scheme = ColorScheme.fromSeed(
      seedColor:  Color(0xFF007C91),
      brightness: Brightness.light,
      surface:  Color(0xFFFFFFFF),
    ).copyWith(
      primary:  Color(0xFF007C91),
      onPrimary: Colors.white,
      secondary:  Color(0xFF287C8C),
      error:  Color(0xFFB3261E),
      surface:  Color(0xFFFFFFFF),
      onSurface:  Color(0xFF172033),
      surfaceContainerHighest:  Color(0xFFEAF0F6),
      onSurfaceVariant:  Color(0xFF536176),
      outline:  Color(0xFFCAD3DF),
      outlineVariant:  Color(0xFFD8E0E9),
    );
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: scheme,
      extensions: const [RewardPalette(
        background: Color(0xFFF4F7FB), surface: Colors.white,
        selected: Color(0xFFEAF0F6), primary: Color(0xFF007C91),
        onPrimary: Colors.white, text: Color(0xFF172033),
        muted: Color(0xFF536176), reward: Color(0xFF946200),
        success: Color(0xFF147D46), reserved: Color(0xFF995500),
        error: Color(0xFFB3261E), outline: Color(0xFFCAD3DF),
      )],
      scaffoldBackgroundColor:  Color(0xFFF4F7FB),
      appBarTheme:  AppBarTheme(
        backgroundColor: Color(0xFFF4F7FB),
        foregroundColor: Color(0xFF172033),
        surfaceTintColor: Colors.transparent,
        elevation: 0,
      ),
      cardTheme:  CardThemeData(
        color: Colors.white, surfaceTintColor: Colors.transparent, elevation: 0,
      ),
      dividerColor:  Color(0xFFD8E0E9),
      textTheme: _textThemeWithColor(ThemeData.light(useMaterial3: true).textTheme, const Color(0xFF172033)),
      iconTheme:  IconThemeData(color: Color(0xFF007C91)),
      primaryIconTheme:  IconThemeData(color: Color(0xFF007C91)),
      navigationBarTheme:  NavigationBarThemeData(
        backgroundColor: Colors.white,
        indicatorColor: Color(0xFFD9F2F5),
        elevation: 0,
      ),
      inputDecorationTheme:  InputDecorationTheme(
        filled: true,
        fillColor: Color(0xFFEAF0F6),
        labelStyle: TextStyle(color: Color(0xFF536176)),
        hintStyle: TextStyle(color: Color(0xFF536176)),
      ),
      snackBarTheme:  SnackBarThemeData(
        backgroundColor: Color(0xFF172033),
        contentTextStyle: TextStyle(color: Colors.white),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<ThemeMode>(
    valueListenable: rewardThemeMode,
    builder: (context, mode, _) {
      return MaterialApp(
      title: 'Reward',
      debugShowCheckedModeBanner: false,
      theme: _lightTheme(),
      darkTheme: _darkTheme(),
      themeMode: mode,
      themeAnimationDuration: Duration.zero,
      builder: (context, child) {
        final isDark = Theme.of(context).brightness == Brightness.dark;
        final systemStyle = SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
          statusBarBrightness: isDark ? Brightness.dark : Brightness.light,
          systemNavigationBarColor: isDark
              ? Theme.of(context).scaffoldBackgroundColor
              :  Color(0xFFF4F7FB),
          systemNavigationBarIconBrightness: isDark
              ? Brightness.light
              : Brightness.dark,
          systemNavigationBarDividerColor: isDark
              ? Theme.of(context).colorScheme.outline
              :  Color(0xFFD8E0E9),
        );
        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: systemStyle,
          child: child ??  SizedBox.shrink(),
        );
      },
      home:  HomePage(),
    );
    },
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
   HomePage({super.key});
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
  static final moroccanCities = <String>['الرباط','سلا','تمارة','الدار البيضاء','المحمدية','القنيطرة','فاس','مكناس','طنجة','تطوان','شفشاون','الحسيمة','وجدة','الناظور','بركان','تاوريرت','مراكش','آسفي','الصويرة','أكادير','إنزكان','تارودانت','تيزنيت','ورزازات','العيون','الداخلة','بني ملال','خريبكة','سطات','الجديدة','آسفي','الرشيدية','كلميم','الفقيه بن صالح','تازة','جرسيف','خنيفرة','إفران','سيدي قاسم','سيدي سليمان','اليوسفية','بنجرير','قلعة السراغنة'];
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
    final key = 'reward_security_device_install_id';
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
      ).timeout( Duration(seconds: 4));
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
          .timeout( Duration(seconds: 20));
      final transactions = await client
          .from('wallet_transactions')
          .select('points, transaction_type, description, created_at')
          .eq('user_id', user.id)
          .order('created_at', ascending: false)
          .limit(100)
          .timeout( Duration(seconds: 20));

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
    final labels = <String, String>{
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
    margin:  EdgeInsets.fromLTRB(12, 4, 12, 8),
    padding:  EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: _rewardPalette(context).selected,
      border: Border.all(color: _rewardPalette(context).reserved),
      borderRadius: BorderRadius.circular(12),
    ),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
       Row(children: [
        Icon(Icons.warning_amber_rounded, color: _rewardPalette(context).reserved),
        SizedBox(width: 8),
        Expanded(child: Text('تنبيه: توجد خدمات مقيّدة على حسابك',
          style: TextStyle(fontWeight: FontWeight.w900, color: _rewardPalette(context).reserved))),
      ]),
       SizedBox(height: 8),
      ...activeServiceRestrictions.map((row) => Padding(
        padding:  EdgeInsets.only(bottom: 6),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('• ' + _serviceLabel(row['service_key']?.toString() ?? ''),
            style:  TextStyle(fontWeight: FontWeight.w800, color: _rewardPalette(context).reserved)),
          if ((row['reason']?.toString() ?? '').trim().isNotEmpty)
            Text(row['reason'].toString(),
              style:  TextStyle(fontSize: 12, color: _rewardPalette(context).reserved)),
          if (row['ends_at'] != null)
            Text('ينتهي التقييد: ' +
              ((DateTime.tryParse(row['ends_at'].toString())?.toLocal().toString().split('.').first) ?? '—'),
              style:  TextStyle(fontSize: 11, color: _rewardPalette(context).reserved)),
        ]),
      )),
       Text('يمكنك التواصل مع الدعم إذا كنت تعتقد أن هذا الإجراء غير صحيح.',
        style: TextStyle(fontSize: 11, color: _rewardPalette(context).reserved)),
      Align(
        alignment: Alignment.centerLeft,
        child: TextButton.icon(
          onPressed: () => _openSupportCenter(),
          icon:  Icon(Icons.support_agent_rounded, size: 18),
          label:  Text('التواصل مع الدعم'),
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
    margin:  EdgeInsets.fromLTRB(12, 4, 12, 8),
    padding:  EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: _rewardPalette(context).selected,
      border: Border.all(color: _rewardPalette(context).reserved),
      borderRadius: BorderRadius.circular(12),
    ),
    child: Row(children: [
       Icon(Icons.account_balance_wallet_outlined, color: _rewardPalette(context).reserved),
       SizedBox(width: 8),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
         Text('⚠️ المحفظة مجمّدة من الإدارة',
          style: TextStyle(fontWeight: FontWeight.w900, color: _rewardPalette(context).reserved)),
        Text((accountSecurity['wallet_freeze_reason']?.toString().trim().isNotEmpty == true)
          ? accountSecurity['wallet_freeze_reason'].toString()
          : 'عمليات استخدام الرصيد والاستبدال مقيّدة مؤقتاً.',
          style:  TextStyle(fontSize: 12, color: _rewardPalette(context).reserved)),
      ])),
    ]),
  );

  Future<bool> _canUseService(String serviceKey) async {
    final providerKey =  <String, String>{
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
    margin:  EdgeInsets.fromLTRB(12, 10, 12, 8),
    padding:  EdgeInsets.symmetric(horizontal: 12, vertical: 10),
    decoration: BoxDecoration(
      color: _rewardPalette(context).selected,
      border: Border.all(color: _rewardPalette(context).reserved),
      borderRadius: BorderRadius.circular(12),
    ),
    child: Row(children: [
       Icon(Icons.gpp_bad_outlined, color: _rewardPalette(context).reserved, size: 28),
       SizedBox(width: 10),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
         Text('تم حظر استخدام حسابك', style: TextStyle(fontWeight: FontWeight.w900, color: _rewardPalette(context).reserved)),
         SizedBox(height: 3),
        Text('السبب: ' + (accountSecurity['block_reason']?.toString().trim().isNotEmpty == true
          ? accountSecurity['block_reason'].toString() : 'راجع مركز الدعم للمزيد من التفاصيل'),
          style:  TextStyle(fontSize: 12, color: _rewardPalette(context).reserved)),
         SizedBox(height: 2),
        Text(_blockExpiryLabel(), style:  TextStyle(fontSize: 11, color: _rewardPalette(context).reserved)),
      ])),
       SizedBox(width: 8),
      FilledButton(
        style: FilledButton.styleFrom(backgroundColor: _rewardPalette(context).reserved, foregroundColor: _rewardPalette(context).onPrimary,
          padding:  EdgeInsets.symmetric(horizontal: 12, vertical: 9)),
        onPressed: () => _openSupportCenter(appeal: true),
        child:  Text('تقديم طعن'),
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
          title:  Text('تحديث بياناتي'),
          content: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                TextFormField(controller: first, decoration:  InputDecoration(labelText: 'الاسم الشخصي'),
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'أدخل الاسم الشخصي' : null),
                TextFormField(controller: last, decoration:  InputDecoration(labelText: 'النسب'),
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'أدخل النسب' : null),
                TextFormField(controller: birth, decoration:  InputDecoration(labelText: 'تاريخ الازدياد', hintText: 'YYYY-MM-DD'),
                  validator: (v) => (v == null || v.trim().isEmpty || DateTime.tryParse(v.trim()) == null) ? 'أدخل التاريخ بصيغة YYYY-MM-DD' : null),
                TextFormField(controller: city, decoration:  InputDecoration(labelText: 'المدينة'),
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'أدخل المدينة' : null),
                TextFormField(controller: postal, keyboardType: TextInputType.number,
                  decoration:  InputDecoration(labelText: 'الرمز البريدي'),
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'أدخل الرمز البريدي' : null),
              ]),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(dialogContext), child:  Text('إلغاء')),
            FilledButton(onPressed: () {
              if (formKey.currentState?.validate() != true) return;
              Navigator.pop(dialogContext, {
                'first_name': first.text.trim(),
                'last_name': last.text.trim(),
                'date_of_birth': birth.text.trim(),
                'city': city.text.trim(),
                'postal_code': postal.text.trim(),
              });
            }, child:  Text('حفظ التعديلات')),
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

  Widget _buildAppSettingsPage() => Builder(
    builder: (pageContext) => ListView(
      padding: EdgeInsets.fromLTRB(16, 16, 16, 24),
      children: [
        SizedBox(height: 12),
        _settingsGroup(pageContext, 'اللغة', [
          ListTile(
            leading: Icon(Icons.language_rounded, color: _rewardPalette(pageContext).primary),
            title: Text('لغة التطبيق'),
            subtitle: Text(appLanguage),
            trailing: Icon(Icons.chevron_left_rounded),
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
        SizedBox(height: 12),
        _settingsGroup(pageContext, 'المظهر', [
          SwitchListTile.adaptive(
            secondary: Icon(
              Theme.of(pageContext).brightness == Brightness.dark
                  ? Icons.dark_mode_outlined : Icons.light_mode_outlined,
              color: Theme.of(pageContext).colorScheme.primary,
            ),
            title: Text('الوضع الداكن'),
            subtitle: Text(Theme.of(pageContext).brightness == Brightness.dark
                ? 'الوضع الداكن مفعّل' : 'الوضع الفاتح مفعّل'),
            value: Theme.of(pageContext).brightness == Brightness.dark,
            onChanged: _setAppDarkModeEnabled,
          ),
        ]),
        SizedBox(height: 12),
        _settingsGroup(pageContext, 'إصدار التطبيق', [
          ListTile(
            leading: Icon(Icons.info_outline_rounded, color: _rewardPalette(pageContext).primary),
            title: Text('إصدار التطبيق'),
            subtitle: Text('Reward 0.1.0+1'),
          ),
        ]),
        SizedBox(height: 12),
        _settingsGroup(pageContext, 'المساعدة والمعلومات', [
          _settingsLink(pageContext, Icons.quiz_outlined, 'الأسئلة الشائعة',
              () => _openFrequentlyAskedQuestions()),
          _settingsLink(pageContext, Icons.privacy_tip_outlined, 'سياسة الخصوصية',
              () => _openLegalPage('سياسة الخصوصية')),
          _settingsLink(pageContext, Icons.description_outlined, 'شروط الاستخدام',
              () => _openLegalPage('شروط الاستخدام')),
          _settingsLink(pageContext, Icons.info_outline_rounded, 'حول Reward',
              () => _openLegalPage('حول Reward')),
        ]),
      ],
    ),
  );

  Widget _settingsGroup(BuildContext pageContext, String title, List<Widget> children) => Card(
    color: Theme.of(pageContext).colorScheme.surface,
    surfaceTintColor: Colors.transparent,
    elevation: 0,
    margin: EdgeInsets.zero,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
      side: BorderSide(color: Theme.of(pageContext).dividerColor.withOpacity(0.45)),
    ),
    child: Padding(
      padding: EdgeInsets.symmetric(vertical: 6),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Padding(
          padding: EdgeInsets.fromLTRB(16, 10, 16, 2),
          child: Text(title, style: TextStyle(fontWeight: FontWeight.w900)),
        ),
        ...children,
      ]),
    ),
  );

  Widget _settingsLink(BuildContext pageContext, IconData icon, String title, VoidCallback onTap) => ListTile(
    leading: Icon(icon, color: _rewardPalette(pageContext).primary),
    title: Text(title),
    trailing: Icon(Icons.chevron_left_rounded),
    onTap: onTap,
  );

  Future<void> _chooseAppSetting(String title, List<String> options,
      String selected, Future<void> Function(String) onSelect) async {
    String value = selected;
    await showModalBottomSheet<void>(
      context: context, showDragHandle: true,
      builder: (sheetContext) => StatefulBuilder(builder: (context, setSheetState) =>
        SafeArea(child: Padding(
          padding:  EdgeInsets.fromLTRB(16, 8, 16, 24),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text(title, style:  TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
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
    final faqs = <Map<String, String>>[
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
        title:  Text('الأسئلة الشائعة'),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView(
            shrinkWrap: true,
            children: faqs.map((item) => ExpansionTile(
              tilePadding: EdgeInsets.zero,
              title: Text(item['q']!, style:  TextStyle(fontWeight: FontWeight.w700)),
              children: [Padding(
                padding:  EdgeInsets.only(bottom: 12),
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
          child:  Text('إغلاق'),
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
        child:  Text('إغلاق'))],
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
            padding:  EdgeInsets.fromLTRB(20, 8, 20, 24),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
               Text('إعدادات الحساب', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
              ListTile(
                leading:  Icon(Icons.lock_reset, color: _rewardPalette(context).primary),
                title:  Text('تغيير كلمة المرور'),
                subtitle:  Text('سنرسل رابطاً آمناً إلى بريدك الإلكتروني'),
                onTap: () {
                  Navigator.pop(sheetContext);
                  emailController.text = user.email ?? '';
                  requestPasswordReset();
                },
              ),
              ListTile(
                leading:  Icon(Icons.logout, color: _rewardPalette(context).error),
                title:  Text('تسجيل الخروج'),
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
          .timeout( Duration(seconds: 20));
      final completionRows = await client
          .from('task_completions')
          .select('task_id,status,completed_at')
          .eq('user_id', user.id)
          .order('completed_at', ascending: false)
          .timeout( Duration(seconds: 20));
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
    await Navigator.of(context).push(MaterialPageRoute(builder: (_) =>  TopUpPage()));
    await _loadWallet();
  }
  Future<void> _openRewardStore(String categoryKey) async {
    if (!await _canUseService('store:$categoryKey')) return;
    await Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => RewardStorePage(categoryKey: categoryKey),
    ));
    await _loadWallet();
  }
  Future<void> _openAdminTopUps() async {
    await Navigator.of(context).push(MaterialPageRoute(builder: (_) =>  AdminTopUpsPage()));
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
              constraints:  BoxConstraints(maxWidth: 520),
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
                constraints:  BoxConstraints(maxWidth: 520),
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
          title: Text(tab == 2 ? 'حسابي' : 'REWARD', style:  TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1.1)),
          actions: [
            if (tab != 2) IconButton(
              tooltip: 'حسابي',
              onPressed: () => setState(() => tab = 2),
              icon:  Icon(Icons.person_outline_rounded),
            ),
            IconButton(
              tooltip: 'الإشعارات',
              onPressed: () async {
                await showGeneralDialog<void>(
                  context: context,
                  barrierDismissible: true,
                  barrierLabel: 'إغلاق الإشعارات',
                  barrierColor: _rewardPalette(context).background.withOpacity(0.62),
                  transitionDuration:  Duration(milliseconds: 320),
                  pageBuilder: (dialogContext, animation, secondaryAnimation) {
                    final size = MediaQuery.of(dialogContext).size;
                    return SafeArea(child: Align(
                      alignment: Alignment.bottomCenter,
                      child: SizedBox(
                        width: size.width * 0.96,
                        height: size.height * 0.90,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(24),
                          child:  RewardNotificationsPage(),
                        ),
                      ),
                    ));
                  },
                  transitionBuilder: (context, animation, secondaryAnimation, child) {
                    final curved = CurvedAnimation(parent: animation,
                      curve: Curves.easeOutCubic, reverseCurve: Curves.easeInCubic);
                    return FadeTransition(opacity: curved,
                      child: SlideTransition(
                        position: Tween<Offset>(begin:  Offset(0, 0.16), end: Offset.zero).animate(curved),
                        child: child,
                      ),
                    );
                  },
                );
                await _loadNotificationCount();
              },
              icon: Stack(clipBehavior: Clip.none, children: [
                 Icon(Icons.notifications_none_rounded),
                if (unreadNotificationCount > 0)
                  Positioned(right: -5, top: -5,
                    child: Container(
                      padding:  EdgeInsets.all(3),
                      decoration:  BoxDecoration(color: _rewardPalette(context).error, shape: BoxShape.circle),
                      constraints:  BoxConstraints(minWidth: 17, minHeight: 17),
                      child: Text(unreadNotificationCount > 99 ? '99+' : '$unreadNotificationCount',
                        textAlign: TextAlign.center,
                        style:  TextStyle(color: _rewardPalette(context).onPrimary, fontSize: 9, fontWeight: FontWeight.w800)),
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
          destinations:  [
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
    child: ListView(padding:  EdgeInsets.all(16), children: [
      balanceCard(),
       SizedBox(height: 22),
       Text('اكتشف طرق الربح',
        style: TextStyle(fontSize: 19, fontWeight: FontWeight.w900)),
       SizedBox(height: 10),
      GridView.count(
        crossAxisCount: 2,
        shrinkWrap: true,
        physics:  NeverScrollableScrollPhysics(),
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        childAspectRatio: 1.55,
        children: [
          if (providerEnabled['cpx_research'] == true)
            _homeProviderTile('cpx_research', 'استبيانات مدفوعة',
              _rewardPalette(context).selected, _rewardPalette(context).primary, Icons.poll_outlined),
          if (providerEnabled['cpalead'] == true)
            _homeProviderTile('cpalead', 'عروض CPAlead',
              _rewardPalette(context).selected, _rewardPalette(context).success, Icons.card_giftcard_outlined),
          if (providerEnabled['offerwall'] == true)
            _homeProviderTile('offerwall', 'Offerwall.GG',
              _rewardPalette(context).selected, _rewardPalette(context).reserved, Icons.redeem_outlined),
          if (providerEnabled['tplayad'] == true)
            _homeProviderTile('tplayad', 'TPlayAd',
              _rewardPalette(context).surface, _rewardPalette(context).primary, Icons.monetization_on_outlined),
        ],
      ),
       SizedBox(height: 22),
       Text('فرص اليوم',
        style: TextStyle(fontSize: 19, fontWeight: FontWeight.w900)),
       SizedBox(height: 10),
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
         SizedBox(width: 10),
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
             SizedBox(height: 18),
       Text('استبدل مكافآتك',
        style: TextStyle(fontSize: 19, fontWeight: FontWeight.w900)),
       SizedBox(height: 10),
      Row(children: [
        _homeRedeemTile(
          Icons.credit_card_rounded, 'بطاقات الهدايا', () => _openRewardStore('gift_card')),
         SizedBox(width: 8),
        _homeRedeemTile(
          Icons.phone_android_rounded, 'تعبئة الهاتف', _openTopUp),
      ]),
       SizedBox(height: 8),
      Row(children: [
        _homeRedeemTile(
          Icons.sports_esports_outlined, 'شحن الألعاب', () => _openRewardStore('game_topup')),
         SizedBox(width: 8),
        _homeRedeemTile(
          Icons.subscriptions_outlined, 'الاشتراكات', () => _openRewardStore('subscription')),
      ]),
       SizedBox(height: 18),
    ]),
  );

  Widget surveys() => RefreshIndicator(
    onRefresh: _loadServiceConfiguration,
    child: ListView(padding:  EdgeInsets.all(18), children: [
       Text('الاستبيانات',
        style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900)),
       SizedBox(height: 8),
       Text('شارك برأيك في الاستبيانات المتاحة واكسب النقاط بعد التحقق.'),
       SizedBox(height: 14),
      ..._providerCards(onlyKeys:  {'cpx_research'}),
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
        padding:  EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Theme.of(context).colorScheme.primary, size: 25),
             SizedBox(height: 7),
            Text(title, style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontWeight: FontWeight.w900)),
             SizedBox(height: 2),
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
          padding:  EdgeInsets.all(13),
          child: Row(children: [
            Icon(icon, color: Theme.of(context).colorScheme.primary, size: 25),
             SizedBox(width: 9),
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

  Widget _homeRedeemTile(IconData icon, String title, VoidCallback onTap) =>
      Expanded(
        child: Material(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(14),
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: onTap,
            child: Padding(
              padding:  EdgeInsets.symmetric(vertical: 14, horizontal: 5),
              child: Column(children: [
                Icon(icon, size: 23,
                  color: Theme.of(context).colorScheme.primary),
                 SizedBox(height: 6),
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
    final descriptions = <String, String>{
      'cpx_research': 'استبيانات مدفوعة تظهر حسب بلدك وملفك الشخصي.',
      'cpalead': 'عروض CPAlead المتاحة لجهازك وبلدك.',
      'offerwall': 'عروض ومكافآت Offerwall.GG.',
      'tplayad': 'اكتشف عروض TPlayAd واكسب النقاط.',
    };
    final icons = <String, IconData>{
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
            leading: Icon(Icons.info_outline, color: _rewardPalette(context).primary),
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
          child: Icon(icons[key] ?? Icons.local_offer_outlined, color: _rewardPalette(context).primary),
        ),
        title: Text(providerTitles[key] ?? key,
          style:  TextStyle(fontWeight: FontWeight.w800)),
        subtitle: Text(descriptions[key] ?? 'عروض ومكافآت إضافية.'),
        trailing:  Icon(Icons.open_in_new_rounded),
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
    final regularTypes = {'daily', 'video', 'survey', 'offer'};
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
            icon:  Icon(Icons.refresh_rounded)),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await _loadTasks();
          rebuild();
        },
        child: ListView(padding:  EdgeInsets.all(20), children: [
          Text(challengesOnly
            ? 'تابع تقدمك وأنجز مراحل التحدي.'
            : 'أنجز المهمات المؤهلة لتحصل على النقاط بعد التحقق.'),
           SizedBox(height: 14),
      if (tasksLoading && visibleTasks.isEmpty)
         Center(child: Padding(padding: EdgeInsets.all(32),
          child: CircularProgressIndicator()))
      else if (tasksLoadFailed && visibleTasks.isEmpty)
        Card(color: Theme.of(context).colorScheme.surface, elevation: 0,
          child: Padding(padding:  EdgeInsets.all(22), child: Column(children: [
            Icon(Icons.cloud_off_outlined, size: 40, color: Theme.of(context).colorScheme.error),
             SizedBox(height: 10),
             Text('تعذر تحميل البيانات. تحقق من الاتصال ثم أعد المحاولة.', textAlign: TextAlign.center),
             SizedBox(height: 10),
            FilledButton.icon(onPressed: tasksLoading ? null : () async { await _loadTasks(); rebuild(); },
              icon:  Icon(Icons.refresh_rounded), label:  Text('إعادة المحاولة')),
          ])))
      else if (visibleTasks.isEmpty)
        Card(color: Theme.of(context).colorScheme.surface, elevation: 0,
          child: Padding(padding: EdgeInsets.all(24), child: Column(children: [
            Icon(Icons.assignment_outlined, size: 42, color: _rewardPalette(context).primary),
            SizedBox(height: 10),
            Text(challengesOnly ? 'لا توجد تحديات متاحة حالياً' : 'لا توجد مهمات متاحة حالياً',
              style: TextStyle(fontWeight: FontWeight.w700)),
            SizedBox(height: 6),
            Text(challengesOnly ? 'ستظهر التحديات هنا عند تفعيلها.' : 'ستظهر المهمات هنا عند تفعيلها.',
              textAlign: TextAlign.center,
              style: TextStyle(color: _rewardPalette(context).muted)),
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
            margin:  EdgeInsets.only(bottom: 12),
            child: Padding(
              padding:  EdgeInsets.all(16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Row(children: [
                  Expanded(child: Text(task['title_ar']?.toString() ?? 'مهمة',
                    style:  TextStyle(fontWeight: FontWeight.w800, fontSize: 16))),
                  Text('+ ${task['reward_points']} نقطة',
                    style:  TextStyle(color: _rewardPalette(context).success, fontWeight: FontWeight.w800)),
                ]),
                 SizedBox(height: 5),
                Text(task['description_ar']?.toString() ?? typeText,
                  style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant)),
                 SizedBox(height: 10),
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  Text(typeText, style:  TextStyle(fontSize: 12, color: _rewardPalette(context).muted)),
                  Text(statusText, style: TextStyle(fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: pending ? _rewardPalette(context).reserved : approved ? _rewardPalette(context).success : _rewardPalette(context).muted)),
                ]),
                 SizedBox(height: 10),
                if (canClaim)
                  FilledButton.icon(
                    onPressed: taskSubmitting ? null : () async {
                      await _submitTask(taskId);
                      rebuild();
                    },
                    icon:  Icon(Icons.verified_outlined),
                    label:  Text('تحقق واحصل على المكافأة'),
                  )
                else if (pending)
                   OutlinedButton(onPressed: null,
                    child: Text('بانتظار التحقق'))
                else if (approved)
                   OutlinedButton(onPressed: null,
                    child: Text('تم استلام المكافأة'))
                else
                   OutlinedButton(onPressed: null,
                    child: Text('يتطلب ربط مزود تحقق موثوق')),
              ]),
            ),
          );
        }),
        ]),
      ),
    );
  }

  Widget wallet() => ListView(padding:  EdgeInsets.all(20), children: [
     Text('المحفظة', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
     SizedBox(height: 16), balanceCard(),  SizedBox(height: 24),
    Card(color: Theme.of(context).colorScheme.surface, elevation: 0, child: Padding(padding:  EdgeInsets.all(16), child: Column(children: [
      _walletAmountRow('النقاط المتاحة', points, _rewardPalette(context).success),
       Divider(),
      _walletAmountRow('النقاط المحجوزة', reservedPoints, _rewardPalette(context).reserved),
       Divider(),
      _walletAmountRow('إجمالي النقاط', points + reservedPoints, _rewardPalette(context).primary),
    ]))),
     SizedBox(height: 18),
     Text('سجل النقاط', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800)),
     SizedBox(height: 10),
    if (entries.isEmpty)
      Card(color: Theme.of(context).colorScheme.surface, elevation: 0,
        child: Padding(padding: EdgeInsets.all(24),
          child: Column(children: [Icon(Icons.receipt_long, size: 38, color: _rewardPalette(context).primary),
            SizedBox(height: 8), Text('لا توجد معاملات بعد')])))
    else
      ...entries.map((e) => Card(color: Theme.of(context).colorScheme.surface, elevation: 0,
        child: ListTile(leading:  Icon(Icons.add_circle, color: _rewardPalette(context).success),
          title: Text(e.label),
          subtitle: Text('${e.date.day}/${e.date.month}/${e.date.year}'),
          trailing: Text('+ ${e.amount}')))),
     SizedBox(height: 16),  PrototypeNote(),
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
    padding:  EdgeInsets.all(24),
    shrinkWrap: true,
    children: [
       Icon(Icons.lock_reset_rounded, size: 64, color: _rewardPalette(context).primary),
       SizedBox(height: 18),
       Text('إعادة تعيين كلمة المرور', textAlign: TextAlign.center,
        style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: _rewardPalette(context).text)),
       SizedBox(height: 10),
       Text('أدخل كلمة المرور الجديدة لتأمين حسابك.', textAlign: TextAlign.center,
        style: TextStyle(color: _rewardPalette(context).muted)),
       SizedBox(height: 24),
      TextField(controller: newPasswordController, obscureText: true,
        decoration:  InputDecoration(labelText: 'كلمة المرور الجديدة', prefixIcon: Icon(Icons.lock_outline))),
       SizedBox(height: 14),
      TextField(controller: confirmNewPasswordController, obscureText: true,
        decoration:  InputDecoration(labelText: 'تأكيد كلمة المرور الجديدة', prefixIcon: Icon(Icons.lock_reset))),
       SizedBox(height: 22),
      FilledButton(
        onPressed: authLoading ? null : saveNewPassword,
        child: authLoading ?  CircularProgressIndicator(color: _rewardPalette(context).text)
          :  Text('حفظ كلمة المرور الجديدة'),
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
        title: Text(title, style:  TextStyle(fontWeight: FontWeight.w800)),
      ),
      body: SafeArea(child: child),
    ),
  );

  Widget _accountMenuTile(
    IconData icon, String title, String subtitle, VoidCallback onTap,
  ) => Card(color: Theme.of(context).colorScheme.surface,
    elevation: 0,
    margin:  EdgeInsets.only(bottom: 9),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
    child: ListTile(
      contentPadding:  EdgeInsets.symmetric(horizontal: 15, vertical: 3),
      leading: Container(
        width: 40, height: 40,
        decoration: BoxDecoration(color: Theme.of(context).colorScheme.secondaryContainer,
          borderRadius: BorderRadius.circular(12)),
        child: Icon(icon, color: Theme.of(context).colorScheme.onSecondaryContainer, size: 21),
      ),
      title: Text(title, style:  TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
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
      padding:  EdgeInsets.all(16),
      children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
           Text('بياناتك المسجلة',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900)),
          TextButton.icon(
            onPressed: profileSaving ? null : _editProfile,
            icon:  Icon(Icons.edit_outlined, size: 17),
            label:  Text('تعديل'),
          ),
        ]),
        if (profileLoading && !profileLoaded)
           Center(child: Padding(padding: EdgeInsets.all(24),
            child: CircularProgressIndicator()))
        else
          Card(color: Theme.of(context).colorScheme.surface, elevation: 0,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(17)),
            child: Column(children: [
              _profileInfoRow(Icons.person_outline, 'الاسم الشخصي',
                firstName.isEmpty ? 'غير محدد' : firstName),
               Divider(height: 1, indent: 54),
              _profileInfoRow(Icons.badge_outlined, 'النسب',
                lastName.isEmpty ? 'غير محدد' : lastName),
               Divider(height: 1, indent: 54),
              _profileInfoRow(Icons.email_outlined, 'البريد الإلكتروني', email),
               Divider(height: 1, indent: 54),
              _profileInfoRow(Icons.cake_outlined, 'تاريخ الازدياد',
                profileData['date_of_birth']?.toString() ?? 'غير محدد'),
               Divider(height: 1, indent: 54),
              _profileInfoRow(Icons.location_city_outlined, 'المدينة',
                profileData['city']?.toString() ?? 'غير محدد'),
               Divider(height: 1, indent: 54),
              _profileInfoRow(Icons.markunread_mailbox_outlined, 'الرمز البريدي',
                profileData['postal_code']?.toString() ?? 'غير محدد'),
            ]),
          ),
      ],
    );

    final referralsPage = ListView(
      padding:  EdgeInsets.all(16),
      children: [
        Card(color: Theme.of(context).colorScheme.surface, elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(17)),
          child: Padding(
            padding:  EdgeInsets.all(16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
               Row(children: [
                Icon(Icons.card_giftcard_rounded, color: _rewardPalette(context).primary),
                SizedBox(width: 8),
                Text('كود دعوة الأصدقاء',
                  style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
              ]),
               SizedBox(height: 13),
              if (referralCode.isEmpty)
                 Text('سيظهر كود الإحالة هنا عند تفعيل نظام الإحالة.')
              else
                Row(children: [
                  Expanded(child: SelectableText(referralCode,
                    style:  TextStyle(fontSize: 21, fontWeight: FontWeight.w900,
                      letterSpacing: 1.2))),
                  IconButton(
                    tooltip: 'نسخ الكود',
                    onPressed: () async {
                      await Clipboard.setData(ClipboardData(text: referralCode));
                      if (mounted) notice('تم نسخ كود الإحالة.');
                    },
                    icon:  Icon(Icons.copy_rounded, color: _rewardPalette(context).primary),
                  ),
                ]),
               SizedBox(height: 8),
               Text('مكافأة الدعوة: 20 نقطة لك و15 نقطة للصديق بعد استيفاء الشروط.',
                style: TextStyle(color: _rewardPalette(context).muted, fontSize: 12)),
               SizedBox(height: 14),
              FilledButton.icon(onPressed: profileLoading ? null : _inviteFriends,
                icon:  Icon(Icons.share_rounded), label:  Text('دعوة الأصدقاء')),
            ]),
          ),
        ),
         SizedBox(height: 14),
         Text('ملخص الإحالات',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900)),
         SizedBox(height: 9),
        if (referralsLoading)
           LinearProgressIndicator(minHeight: 2)
        else if (referralLoadFailed)
          Card(color: Theme.of(context).colorScheme.surface, elevation: 0, child: ListTile(
            leading:  Icon(Icons.error_outline, color: _rewardPalette(context).error),
            title:  Text('تعذر تحميل الإحالات'),
            trailing: IconButton(onPressed: _loadReferralStats,
              icon:  Icon(Icons.refresh_rounded)),
          ))
        else ...[
          Row(children: [
            Expanded(child: _referralStat('إحالات ناجحة', rewardedReferrals,
              Icons.check_circle_outline_rounded)),
             SizedBox(width: 8),
            Expanded(child: _referralStat('قيد التأهيل', pendingReferrals,
              Icons.hourglass_bottom_rounded)),
          ]),
           SizedBox(height: 8),
          _referralStat('إحالات غير مؤهلة', rejectedReferrals,
            Icons.remove_circle_outline_rounded),
          if (myReferrals.isEmpty)
             Padding(padding: EdgeInsets.only(top: 14),
              child: Text('لا توجد إحالات حتى الآن.',
                textAlign: TextAlign.center, style: TextStyle(color: _rewardPalette(context).muted))),
        ],
      ],
    );

    final settingsPage = _buildAppSettingsPage();

    return RefreshIndicator(
      onRefresh: _refreshAccount,
      child: ListView(
        padding:  EdgeInsets.fromLTRB(16, 10, 16, 22),
        children: [
          Container(
            padding:  EdgeInsets.symmetric(horizontal: 17, vertical: 18),
            decoration: BoxDecoration(
              color: _rewardPalette(context).primary,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Row(children: [
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(fullName.isEmpty ? 'مرحباً بك' : fullName,
                  maxLines: 1, overflow: TextOverflow.ellipsis,
                  style:  TextStyle(color: _rewardPalette(context).onPrimary,
                    fontSize: 19, fontWeight: FontWeight.w900)),
                 SizedBox(height: 5),
                Text(username.isNotEmpty ? '@$username' : email,
                  maxLines: 1, overflow: TextOverflow.ellipsis,
                  style:  TextStyle(color: _rewardPalette(context).onPrimary,
                    fontSize: 12, fontWeight: FontWeight.w700)),
                if (publicId.isNotEmpty) ...[
                   SizedBox(height: 3),
                  Text(publicId, style:  TextStyle(color: _rewardPalette(context).onPrimary, fontSize: 11)),
                ],
              ])),
               SizedBox(width: 12),
              Container(width: 62, height: 62,
                decoration: BoxDecoration(color: _rewardPalette(context).onPrimary.withOpacity(0.18),
                  shape: BoxShape.circle, border: Border.all(color: _rewardPalette(context).onPrimary.withOpacity(0.30))),
                child:  Icon(Icons.person_rounded, color: _rewardPalette(context).onPrimary, size: 36)),
               SizedBox(width: 9),
               Icon(Icons.verified_user_outlined,
                color: _rewardPalette(context).primary, size: 27),
            ]),
          ),
           SizedBox(height: 14),
          Card(
            color: _rewardPalette(context).surface,
            elevation: 0, margin: EdgeInsets.zero,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16),
              side: BorderSide(color: _isAccountBlocked
                ? _rewardPalette(context).error : _rewardPalette(context).primary)),
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () => showDialog<void>(
                context: context,
                builder: (dialogContext) => AlertDialog(
                  title:  Text('تأمين الحساب'),
                  content: Column(mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(_isAccountBlocked ? 'حالة الحساب: مقيّد' : 'حالة الحساب: نشط'),
                      if (_isAccountBlocked &&
                          (accountSecurity['block_reason']?.toString().trim().isNotEmpty == true))
                        Text('السبب: ' + accountSecurity['block_reason'].toString()),
                      if (_isAccountBlocked) Text(_blockExpiryLabel()),
                      if (_isWalletFrozen)  Text('المحفظة مجمّدة من الإدارة.'),
                      if (activeServiceRestrictions.isNotEmpty)
                        Text('توجد قيود على ' + activeServiceRestrictions.length.toString() + ' من خدمات الحساب.'),
                    ]),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(dialogContext),
                      child:  Text('إغلاق')),
                    if (_isAccountBlocked)
                      FilledButton(onPressed: () {
                        Navigator.pop(dialogContext);
                        _openSupportCenter(appeal: true);
                      }, child:  Text('تقديم طعن')),
                  ],
                ),
              ),
              child: Padding(
                padding:  EdgeInsets.symmetric(horizontal: 15, vertical: 15),
                child: Row(children: [
                  Icon(Icons.shield_moon_outlined,
                    color: _isAccountBlocked ? Theme.of(context).colorScheme.onErrorContainer
                      : _rewardPalette(context).primary, size: 28),
                   SizedBox(width: 12),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                       Text('تأمين الحساب',
                        style: TextStyle(fontWeight: FontWeight.w900, fontSize: 15)),
                       SizedBox(height: 4),
                      Text('حالة الحساب والحماية',
                        style: TextStyle(fontSize: 11, color: Theme.of(context).colorScheme.onSurfaceVariant)),
                    ])),
                  Text(_isAccountBlocked ? 'مقيّد'
                    : accountSecurityLoading ? 'جارٍ التحقق' : 'نشط',
                    style: TextStyle(
                      color: _isAccountBlocked ? _rewardPalette(context).error : _rewardPalette(context).success,
                      fontWeight: FontWeight.w900, fontSize: 12)),
                   SizedBox(width: 4),
                  Icon(Icons.chevron_left_rounded, color: Theme.of(context).colorScheme.onSurfaceVariant),
                ]),
              ),
            ),
          ),
           SizedBox(height: 24),
           Padding(padding: EdgeInsets.only(right: 3, bottom: 10),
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
           SizedBox(height: 12),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              foregroundColor: _rewardPalette(context).error,
              side:  BorderSide(color: _rewardPalette(context).error),
              padding:  EdgeInsets.symmetric(vertical: 13),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
            onPressed: signOut,
            icon:  Icon(Icons.logout_rounded),
            label:  Text('تسجيل الخروج',
              style: TextStyle(fontWeight: FontWeight.w800)),
          ),
        ],
      ),
    );
  }

  Widget _referralStat(String label, int value, IconData icon) => Container(
    padding:  EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      borderRadius: BorderRadius.circular(14),
    ),
    child: Row(children: [
      Icon(icon, color: _rewardPalette(context).primary, size: 20),
       SizedBox(width: 8),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('$value', style:  TextStyle(fontWeight: FontWeight.w900, fontSize: 17)),
        Text(label, style: TextStyle(fontSize: 11, color: Theme.of(context).colorScheme.onSurfaceVariant)),
      ])),
    ]),
  );

  Widget _profileInfoRow(IconData icon, String label, String value) => Padding(
    padding:  EdgeInsets.symmetric(horizontal: 14, vertical: 13),
    child: Row(children: [
      Icon(icon, color: _rewardPalette(context).primary, size: 20),
       SizedBox(width: 12),
      Expanded(child: Text(label, style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, fontSize: 13))),
       SizedBox(width: 8),
      Flexible(child: Text(value, textAlign: TextAlign.left,
        style:  TextStyle(fontWeight: FontWeight.w700, fontSize: 13))),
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
                    color: _rewardPalette(context).primary,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  alignment: Alignment.center,
                  child:  Text('R', style: TextStyle(
                    color: _rewardPalette(context).onPrimary, fontSize: 26, fontWeight: FontWeight.w900,
                  )),
                ),
                 SizedBox(width: 10),
                 Text('REWARD', style: TextStyle(
                  color: _rewardPalette(context).text, fontSize: 21, fontWeight: FontWeight.w900,
                  letterSpacing: 2,
                )),
              ],
            ),
            SizedBox(height: compact ? 14 : 24),
            Container(
              height: compact ? 330 : 390,
              decoration: BoxDecoration(
                color: _rewardPalette(context).primary,
                borderRadius: BorderRadius.circular(34),
                boxShadow: [
                  BoxShadow(
                    color: _rewardPalette(context).primary.withOpacity(0.22),
                    blurRadius: 30,
                    offset:  Offset(0, 16),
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
                        border: Border.all(color: _rewardPalette(context).text.withOpacity(0.07), width: 26),
                      ),
                    ),
                  ),
                  Positioned(
                    right: -52, bottom: -72,
                    child: Container(
                      width: 220, height: 220,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: _rewardPalette(context).reward.withOpacity(0.10),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 26, right: 26,
                    child: _welcomePill(Icons.bolt_rounded, 'اكسب نقاطاً'),
                  ),
                  Positioned(
                    top: 82, left: 24,
                    child: _floatingReward(Icons.stars_rounded, _rewardPalette(context).reward, 54),
                  ),
                  Positioned(
                    top: 136, right: 0, left: 0,
                    child: Column(
                      children: [
                        Container(
                          width: 118, height: 118,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: _rewardPalette(context).text.withOpacity(0.09),
                            border: Border.all(color: _rewardPalette(context).text.withOpacity(0.22), width: 1.5),
                            boxShadow: [
                              BoxShadow(color: _rewardPalette(context).reward.withOpacity(0.18), blurRadius: 34),
                            ],
                          ),
                          child:  Center(
                            child: Icon(Icons.workspace_premium_rounded, size: 66, color: _rewardPalette(context).reward),
                          ),
                        ),
                         SizedBox(height: 15),
                         Text('كل مهمة تقرّبك لمكافأتك',
                          style: TextStyle(color: _rewardPalette(context).onPrimary, fontSize: 18, fontWeight: FontWeight.w800),
                          textAlign: TextAlign.center),
                         SizedBox(height: 7),
                        Text('اجمع النقاط، وتابع رصيدك، واستمتع بالمزايا',
                          style: TextStyle(color: _rewardPalette(context).onPrimary.withOpacity(0.72), fontSize: 12),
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
                    child: _floatingReward(Icons.auto_awesome_rounded, _rewardPalette(context).success, 42),
                  ),
                ],
              ),
            ),
            SizedBox(height: compact ? 22 : 30),
             Text(
              'مرحباً بك في Reward',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 25, fontWeight: FontWeight.w900, color: _rewardPalette(context).text),
            ),
             SizedBox(height: 8),
             Text(
              'ابدأ رحلتك واجعل إنجازاتك تستحق المكافأة',
              textAlign: TextAlign.center,
              style: TextStyle(color: _rewardPalette(context).muted, fontSize: 14),
            ),
             SizedBox(height: 22),
            SizedBox(
              height: 58,
              child: FilledButton(
                onPressed: () => setState(() {
                  createAccountMode = true;
                  authChoiceSelected = true;
                }),
                style: FilledButton.styleFrom(
                  backgroundColor: _rewardPalette(context).primary,
                  foregroundColor: _rewardPalette(context).onPrimary,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(19)),
                  elevation: 0,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children:  [
                    Icon(Icons.rocket_launch_rounded, size: 20),
                    SizedBox(width: 10),
                    Text('إنشاء حساب جديد', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                  ],
                ),
              ),
            ),
             SizedBox(height: 13),
            SizedBox(
              height: 58,
              child: OutlinedButton(
                onPressed: () => setState(() {
                  createAccountMode = false;
                  authChoiceSelected = true;
                }),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Theme.of(context).colorScheme.primary,
                  side:  BorderSide(color: _rewardPalette(context).primary, width: 1.4),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(19)),
                  backgroundColor: _rewardPalette(context).surface,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children:  [
                    Icon(Icons.login_rounded, size: 20),
                    SizedBox(width: 10),
                    Text('تسجيل الدخول', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                  ],
                ),
              ),
            ),
             SizedBox(height: 18),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children:  [
                Icon(Icons.shield_outlined, size: 15, color: _rewardPalette(context).muted),
                SizedBox(width: 6),
                Text('تجربة بسيطة وآمنة للبدء', style: TextStyle(color: _rewardPalette(context).muted, fontSize: 12)),
              ],
            ),
          ],
        ),
      );
    },
  );

  Widget _welcomePill(IconData icon, String label) => Container(
    padding:  EdgeInsets.symmetric(horizontal: 12, vertical: 9),
    decoration: BoxDecoration(
      color: _rewardPalette(context).onPrimary.withOpacity(0.12),
      borderRadius: BorderRadius.circular(30),
      border: Border.all(color: _rewardPalette(context).onPrimary.withOpacity(0.18)),
    ),
    child: Row(mainAxisSize: MainAxisSize.min, children: [
      Icon(icon, size: 16, color: _rewardPalette(context).primary),
       SizedBox(width: 6),
      Text(label, style:  TextStyle(color: _rewardPalette(context).onPrimary, fontSize: 11, fontWeight: FontWeight.w700)),
    ]),
  );

  Widget _floatingReward(IconData icon, Color color, double size) => Container(
    width: size, height: size,
    decoration: BoxDecoration(
      color: _rewardPalette(context).onPrimary.withOpacity(0.12),
      shape: BoxShape.circle,
      border: Border.all(color: _rewardPalette(context).onPrimary.withOpacity(0.20)),
    ),
    child: Icon(icon, color: color, size: size * 0.52),
  );

  Widget authFormScreen() => ListView(
    padding:  EdgeInsets.fromLTRB(20, 12, 20, 28),
    children: [
      Align(
        alignment: Alignment.centerRight,
        child: TextButton.icon(
          onPressed: authLoading ? null : () => setState(() => authChoiceSelected = false),
          icon:  Icon(Icons.arrow_forward_rounded),
          label:  Text('رجوع'),
        ),
      ),
       SizedBox(height: 4),
      Text(
        createAccountMode ? 'إنشاء حساب جديد' : 'مرحباً بعودتك',
        style:  TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: _rewardPalette(context).onPrimary),
      ),
       SizedBox(height: 8),
      Text(
        createAccountMode ? 'أدخل معلوماتك لإنشاء حساب Reward.' : 'سجّل الدخول للمتابعة إلى حسابك.',
        style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, fontSize: 14),
      ),
       SizedBox(height: 22),
      Container(
        padding:  EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(26),
          boxShadow: [
            BoxShadow(color: _rewardPalette(context).surface.withOpacity(0.06), blurRadius: 24, offset:  Offset(0, 8)),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (createAccountMode) ...[
              TextField(
                controller: firstNameController,
                textCapitalization: TextCapitalization.words,
                decoration:  InputDecoration(labelText: 'الاسم الأول', prefixIcon: Icon(Icons.person_outline_rounded)),
              ),
               SizedBox(height: 14),
              TextField(
                controller: lastNameController,
                textCapitalization: TextCapitalization.words,
                decoration:  InputDecoration(labelText: 'الاسم الثاني / النسب', prefixIcon: Icon(Icons.person_outline_rounded)),
              ),
               SizedBox(height: 14),
            ],
            TextField(
              controller: emailController,
              keyboardType: TextInputType.emailAddress,
              autocorrect: false,
              decoration:  InputDecoration(labelText: 'البريد الإلكتروني', prefixIcon: Icon(Icons.email_outlined)),
            ),
            if (createAccountMode) ...[
               SizedBox(height: 14),
              InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: pickBirthDate,
                child: InputDecorator(
                  decoration:  InputDecoration(labelText: 'تاريخ الازدياد', prefixIcon: Icon(Icons.calendar_month_rounded)),
                  child: Text(
                    selectedBirthDate == null
                        ? 'اختر تاريخ الازدياد'
                        : '${selectedBirthDate!.day.toString().padLeft(2, '0')}/${selectedBirthDate!.month.toString().padLeft(2, '0')}/${selectedBirthDate!.year}',
                  ),
                ),
              ),
               SizedBox(height: 14),
              DropdownButtonFormField<String>(
                value: selectedCity,
                isExpanded: true,
                decoration:  InputDecoration(labelText: 'المدينة', prefixIcon: Icon(Icons.location_city_rounded)),
                hint:  Text('اختر مدينتك'),
                items: moroccanCities.toSet().map((city) => DropdownMenuItem(value: city, child: Text(city))).toList(),
                onChanged: (value) => setState(() => selectedCity = value),
              ),
               SizedBox(height: 14),
              TextField(
                controller: postalCodeController,
                keyboardType: TextInputType.number,
                decoration:  InputDecoration(labelText: 'الرمز البريدي', prefixIcon: Icon(Icons.markunread_mailbox_outlined)),
              ),
               SizedBox(height: 14),
              TextField(
                controller: referralCodeController,
                textCapitalization: TextCapitalization.characters,
                autocorrect: false,
                decoration:  InputDecoration(
                  labelText: 'كود الإحالة (اختياري)',
                  helperText: 'أدخل كود الشخص الذي دعاك إن وجد',
                  prefixIcon: Icon(Icons.card_giftcard_outlined),
                ),
              ),
            ],
             SizedBox(height: 14),
            TextField(
              controller: passwordController,
              obscureText: true,
              decoration:  InputDecoration(labelText: 'كلمة المرور', prefixIcon: Icon(Icons.lock_outline_rounded)),
            ),
            if (createAccountMode) ...[
               SizedBox(height: 14),
              TextField(
                controller: confirmPasswordController,
                obscureText: true,
                decoration:  InputDecoration(labelText: 'تأكيد كلمة المرور', prefixIcon: Icon(Icons.lock_reset_rounded)),
              ),
            ],
             SizedBox(height: 22),
            SizedBox(
              height: 54,
              child: FilledButton(
                onPressed: authLoading ? null : authenticate,
                style: FilledButton.styleFrom(
                  backgroundColor: _rewardPalette(context).primary,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  elevation: 0,
                ),
                child: authLoading
                    ?  SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: _rewardPalette(context).onPrimary))
                    : Text(createAccountMode ? 'إنشاء الحساب' : 'تسجيل الدخول', style:  TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
              ),
            ),
            if (!createAccountMode) ...[
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton(
                  onPressed: authLoading ? null : requestPasswordReset,
                  child:  Text('نسيت كلمة المرور؟'),
                ),
              ),
            ],
             SizedBox(height: 10),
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
    padding:  EdgeInsets.fromLTRB(20, 18, 20, 16),
    decoration: BoxDecoration(
      color: _rewardPalette(context).primary,
      borderRadius: BorderRadius.circular(22),
      boxShadow: [
        BoxShadow(color: _rewardPalette(context).selected.withOpacity(0.14),
          blurRadius: 18, offset:  Offset(0, 8)),
      ],
    ),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
         Icon(Icons.account_balance_wallet_rounded,
          color: _rewardPalette(context).onPrimary, size: 20),
         SizedBox(width: 8),
         Expanded(child: Text('رصيدك الحالي',
          style: TextStyle(color: _rewardPalette(context).onPrimary, fontWeight: FontWeight.w700))),
        Container(
          padding:  EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: _rewardPalette(context).onPrimary.withOpacity(0.12),
            borderRadius: BorderRadius.circular(20),
          ),
          child:  Text('POINTS',
            style: TextStyle(color: _rewardPalette(context).onPrimary, fontSize: 10, fontWeight: FontWeight.w900)),
        ),
      ]),
       SizedBox(height: 12),
      Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
        Flexible(child: Text('$points',
          style:  TextStyle(color: _rewardPalette(context).onPrimary, fontSize: 38,
            height: 1, fontWeight: FontWeight.w900, letterSpacing: 0.3))),
         Padding(
          padding: EdgeInsets.only(left: 8, bottom: 3),
          child: Text('نقطة',
            style: TextStyle(color: _rewardPalette(context).onPrimary, fontSize: 14, fontWeight: FontWeight.w700)),
        ),
      ]),
       SizedBox(height: 15),
      Container(height: 1, color: _rewardPalette(context).onPrimary.withOpacity(0.16)),
       SizedBox(height: 12),
      Row(children: [
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
           Text('النقاط المحجوزة',
            style: TextStyle(color: _rewardPalette(context).onPrimary, fontSize: 11)),
           SizedBox(height: 3),
          Text('$reservedPoints نقطة',
            style:  TextStyle(color: _rewardPalette(context).onPrimary, fontSize: 14, fontWeight: FontWeight.w800)),
        ])),
        TextButton.icon(
          onPressed: () => setState(() => tab = 1),
          style: TextButton.styleFrom(foregroundColor: _rewardPalette(context).onPrimary),
          icon:  Icon(Icons.arrow_back_rounded, size: 16),
          label:  Text('المحفظة'),
        ),
      ]),
    ]),
  );

  Widget taskCard(IconData icon, String title, String subtitle) => Card(color: Theme.of(context).colorScheme.surface, elevation: 0,
    child: Padding(padding:  EdgeInsets.all(14), child: Column(
      crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(icon, color: _rewardPalette(context).primary, size: 34),  SizedBox(height: 10),
        Text(title, style:  TextStyle(fontWeight: FontWeight.w800)),
        Text(subtitle, style:  TextStyle(color: _rewardPalette(context).muted, fontSize: 12)),
      ])),
  );
}




class SupportCenterPage extends StatefulWidget {
   SupportCenterPage({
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
      appBar: AppBar(title:  Text('مركز الدعم')),
      body: ListView(padding:  EdgeInsets.all(16), children: [
        if (widget.initialAppeal && existingAppeal)
          Card(color: _rewardPalette(context).selected, child:  Padding(
            padding: EdgeInsets.all(14),
            child: Text('لديك طعن مفتوح بالفعل. افتح التذكرة من القائمة لمتابعة الردود.'),
          )),
        if (showForm) Card(color: Theme.of(context).colorScheme.surface,
          child: Padding(padding:  EdgeInsets.all(16), child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(widget.initialAppeal ? 'تقديم طعن على حظر الحساب' : 'إرسال طلب جديد',
                style:  TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
               SizedBox(height: 12),
              TextField(controller: subject, readOnly: widget.initialAppeal,
                decoration:  InputDecoration(labelText: 'عنوان الطلب', border: OutlineInputBorder())),
               SizedBox(height: 10),
              TextField(controller: message, minLines: 5, maxLines: 8,
                decoration:  InputDecoration(labelText: 'اكتب رسالتك للدعم', alignLabelWithHint: true,
                  border: OutlineInputBorder())),
               SizedBox(height: 12),
              FilledButton.icon(onPressed: sending ? null : _createTicket,
                icon: sending ?  SizedBox(width:16,height:16,child:CircularProgressIndicator(strokeWidth:2,color:_rewardPalette(context).onPrimary))
                  :  Icon(Icons.send_rounded),
                label: Text(widget.initialAppeal ? 'إرسال الطعن' : 'إرسال الطلب')),
            ],
          )),
        ),
        if (!widget.initialAppeal && !showForm)
          Align(alignment: Alignment.centerRight, child: FilledButton.icon(
            onPressed: () => setState(() => showForm = true),
            icon:  Icon(Icons.add), label:  Text('طلب دعم جديد'))),
         SizedBox(height: 12),
         Text('طلباتي السابقة', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
        if (loading)  Padding(padding: EdgeInsets.all(18), child: Center(child: CircularProgressIndicator())),
        if (!loading && tickets.isEmpty)
           Card(child: Padding(padding: EdgeInsets.all(20), child: Text('لا توجد تذاكر دعم بعد.'))),
        ...tickets.map((ticket) => Card(color: Theme.of(context).colorScheme.surface,
          child: ListTile(
            leading: Icon(ticket['subject'] == 'طعن في حظر الحساب' ? Icons.gpp_bad_outlined : Icons.support_agent,
              color: _rewardPalette(context).primary),
            title: Text(ticket['subject']?.toString() ?? 'طلب دعم'),
            subtitle: Text(_statusLabel(ticket['status']?.toString()) + ' • ' +
              (DateTime.tryParse(ticket['created_at']?.toString() ?? '')?.toLocal().toString().split('.').first ?? '')),
            trailing:  Icon(Icons.chevron_left),
            onTap: () => Navigator.of(context).push(MaterialPageRoute(
              builder: (_) => SupportTicketDetailPage(ticket: ticket))),
          ),
        )),
      ]),
    ),
  );
}

class SupportTicketDetailPage extends StatefulWidget {
   SupportTicketDetailPage({super.key, required this.ticket});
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
      if (mounted) ScaffoldMessenger.of(context).showSnackBar( SnackBar(content: Text('تعذر إرسال الرد.')));
    } finally { if (mounted) setState(() => sending = false); }
  }

  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: TextDirection.rtl,
    child: Scaffold(
      appBar: AppBar(title: Text(widget.ticket['subject']?.toString() ?? 'تذكرة الدعم')),
      body: Column(children: [
        Expanded(child: loading ?  Center(child: CircularProgressIndicator())
          : ListView(padding:  EdgeInsets.all(14), children: messages.map((m) {
            final isUser = m['sender_role'] == 'user';
            return Align(alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
              child: Container(
                constraints:  BoxConstraints(maxWidth: 340),
                margin:  EdgeInsets.symmetric(vertical: 5),
                padding:  EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: isUser ? _rewardPalette(context).selected : _rewardPalette(context).selected,
                  borderRadius: BorderRadius.circular(12)),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(isUser ? 'أنت' : 'الدعم', style:  TextStyle(fontWeight: FontWeight.w900, fontSize: 12)),
                   SizedBox(height: 5),
                  Text(m['body']?.toString() ?? ''),
                   SizedBox(height: 4),
                  Text(DateTime.tryParse(m['created_at']?.toString() ?? '')?.toLocal().toString().split('.').first ?? '',
                    style:  TextStyle(fontSize: 10, color: _rewardPalette(context).muted)),
                ]),
              ));
          }).toList())),
        if (widget.ticket['status'] != 'closed')
          SafeArea(top: false, child: Padding(padding:  EdgeInsets.all(12), child: Row(children: [
            Expanded(child: TextField(controller: reply, minLines: 1, maxLines: 4,
              decoration:  InputDecoration(hintText: 'اكتب ردك...', border: OutlineInputBorder()))),
             SizedBox(width: 8),
            IconButton.filled(onPressed: sending ? null : _sendReply,
              icon: sending ?  SizedBox(width:16,height:16,child:CircularProgressIndicator(strokeWidth:2,color:_rewardPalette(context).text))
                :  Icon(Icons.send_rounded)),
          ]))),
      ]),
    ),
  );
}

class OfferwallWebViewPage extends StatefulWidget {
   OfferwallWebViewPage({super.key, required this.uri});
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
               SnackBar(content: Text('هذا الرابط يتطلب تطبيقاً خارجياً ولا يمكن فتحه داخل Reward.')),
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
        title:  Text('إكمال المهمة'),
        leading: IconButton(
          tooltip: 'رجوع',
          icon:  Icon(Icons.arrow_back),
          onPressed: _goBack,
        ),
        actions: [
          IconButton(
            tooltip: 'تحديث',
            icon:  Icon(Icons.refresh),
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
                preferredSize:  Size.fromHeight(3),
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
                margin:  EdgeInsets.all(24),
                child: Padding(
                  padding:  EdgeInsets.all(20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                       Icon(Icons.wifi_off, size: 40, color: _rewardPalette(context).primary),
                       SizedBox(height: 10),
                       Text(
                        'تعذر تحميل صفحة العروض. تحقق من اتصال الإنترنت ثم أعد المحاولة.',
                        textAlign: TextAlign.center,
                      ),
                       SizedBox(height: 12),
                      FilledButton.icon(
                        onPressed: () {
                          setState(() {
                            loadFailed = false;
                            progress = 0;
                          });
                          controller.reload();
                        },
                        icon:  Icon(Icons.refresh),
                        label:  Text('إعادة المحاولة'),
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



class RewardStorePage extends StatefulWidget {
  const RewardStorePage({super.key, required this.categoryKey});
  final String categoryKey;

  @override
  State<RewardStorePage> createState() => _RewardStorePageState();
}

class _RewardStorePageState extends State<RewardStorePage> {
  bool loading = true;
  bool busy = false;
  bool storeOpen = true;
  String? error;
  String categoryTitle = 'المكافآت الرقمية';
  List<Map<String, dynamic>> rewards = [];
  String? selectedRewardId;
  String? selectedProviderKey;
  int availablePoints = 0;

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    if (mounted) setState(() { loading = true; error = null; });
    try {
      final client = Supabase.instance.client;
      final settings = await client
          .from('reward_store_settings')
          .select('store_enabled')
          .eq('id', 1)
          .maybeSingle();
      final category = await client
          .from('reward_store_categories')
          .select('title_ar,is_enabled')
          .eq('category_key', widget.categoryKey)
          .maybeSingle();

      if (settings?['store_enabled'] != true) {
        if (mounted) setState(() {
          storeOpen = false;
          rewards = [];
          loading = false;
        });
        return;
      }
      if (category == null || category['is_enabled'] != true) {
        if (mounted) setState(() {
          storeOpen = false;
          rewards = [];
          categoryTitle = category?['title_ar']?.toString() ?? categoryTitle;
          loading = false;
        });
        return;
      }

      try {
        final userId = client.auth.currentUser?.id;
        if (userId != null) {
          final wallet = await client.from('wallets')
              .select('available_points').eq('user_id', userId).maybeSingle();
          availablePoints = (wallet?['available_points'] as num?)?.toInt() ?? 0;
        } else {
          availablePoints = 0;
        }
      } catch (_) {
        // Wallet display must not prevent the reward catalog from loading.
      }

      final rows = await client
          .from('reward_catalog')
          .select('id,title_ar,description_ar,points_cost,stock_quantity,image_url,is_active,category,delivery_mode,product_kind')
          .eq('category', widget.categoryKey)
          .eq('is_active', true)
          .eq('product_kind', 'digital')
          .eq('delivery_mode', 'manual')
          .order('created_at', ascending: false)
          .limit(100);
      if (!mounted) return;
      setState(() {
        categoryTitle = category['title_ar']?.toString() ?? categoryTitle;
        rewards = List<Map<String, dynamic>>.from(rows);
        final providers = _providerKeys(rewards);
        if (providers.isNotEmpty && !providers.contains(selectedProviderKey)) {
          selectedProviderKey = providers.first;
        } else if (providers.isEmpty) {
          selectedProviderKey = null;
        }
        storeOpen = true;
        loading = false;
      });
    } on PostgrestException catch (e) {
      if (mounted) setState(() { error = e.message; loading = false; });
    } catch (_) {
      if (mounted) setState(() {
        error = 'تعذر تحميل المكافآت. تحقق من اتصال الإنترنت وحاول مجدداً.';
        loading = false;
      });
    }
  }

  Future<void> redeem(Map<String, dynamic> reward) async {
    if (busy) return;
    final points = (reward['points_cost'] as num?)?.toInt() ?? 0;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('تأكيد الاستبدال'),
        content: Text(
          'هل تريد استبدال "${reward['title_ar']}" مقابل $points نقطة؟ '
          'سيتم حجز النقاط حتى تتم مراجعة الطلب وتسليم المكافأة.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('تأكيد الاستبدال'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    setState(() => busy = true);
    try {
      await Supabase.instance.client.rpc(
        'redeem_reward',
        params: {'p_reward_id': reward['id']},
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تم إرسال طلب الاستبدال وحجز النقاط.')),
      );
      await load();
    } on PostgrestException catch (e) {
      if (!mounted) return;
      final raw = e.message.toLowerCase();
      final message = raw.contains('insufficient_points')
          ? 'رصيد نقاطك غير كافٍ لهذه المكافأة.'
          : raw.contains('reward_out_of_stock')
              ? 'نفدت كمية هذه المكافأة.'
              : raw.contains('store_closed')
                  ? 'المتجر متوقف مؤقتاً.'
                  : raw.contains('reward_unavailable')
                      ? 'هذه المكافأة لم تعد متاحة.'
                      : raw.contains('wallet_frozen')
                          ? 'محفظتك موقوفة مؤقتاً. تواصل مع الدعم.'
                          : 'تعذر تنفيذ الاستبدال. حاول مرة أخرى لاحقاً.';
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تعذر الاتصال بالخادم. لم يتم تنفيذ الاستبدال.')),
        );
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = _rewardPalette(context);
    Map<String, dynamic>? selectedReward;
    for (final reward in rewards) {
      if (reward['id']?.toString() == selectedRewardId) {
        selectedReward = reward;
        break;
      }
    }
    final selectedStock = selectedReward?['stock_quantity'];
    final selectedOutOfStock = selectedStock is num && selectedStock <= 0;
    final selectedPoints = (selectedReward?['points_cost'] as num?)?.toInt() ?? 0;
    final providers = _providerKeys(rewards);
    final sortedRewards = List<Map<String, dynamic>>.from(rewards)
      ..sort((a, b) => ((a['points_cost'] as num?)?.toInt() ?? 0)
          .compareTo((b['points_cost'] as num?)?.toInt() ?? 0));
    final visibleRewards = sortedRewards.where((reward) {
      if (selectedProviderKey == null) return true;
      return _brandKey(reward['title_ar']?.toString() ?? '') == selectedProviderKey;
    }).toList();
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: Text(categoryTitle),
          actions: [
            IconButton(
              tooltip: 'تحديث',
              onPressed: loading || busy ? null : load,
              icon: const Icon(Icons.refresh),
            ),
          ],
        ),
        body: loading
            ? const Center(child: CircularProgressIndicator())
            : error != null
                ? Center(child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                      const Icon(Icons.cloud_off_outlined, size: 42),
                      const SizedBox(height: 12),
                      Text(error!, textAlign: TextAlign.center),
                      const SizedBox(height: 12),
                      FilledButton.icon(onPressed: load,
                        icon: const Icon(Icons.refresh),
                        label: const Text('إعادة المحاولة')),
                    ]),
                  ))
                : !storeOpen
                    ? const Center(child: Padding(
                        padding: EdgeInsets.all(24),
                        child: Text('المتجر أو هذا القسم متوقف حالياً. يرجى المحاولة لاحقاً.',
                          textAlign: TextAlign.center),
                      ))
                    : ListView(
                        padding: const EdgeInsets.fromLTRB(16, 20, 16, 28),
                        children: [
                          Text('اختر المنتج الذي تريد استبداله بنقاطك.',
                            style: TextStyle(color: palette.muted, fontSize: 14)),
                          const SizedBox(height: 16),
                          if (rewards.isEmpty)
                            Padding(
                              padding: const EdgeInsets.only(top: 36),
                              child: Column(children: [
                                Icon(Icons.card_giftcard_outlined, size: 48, color: palette.muted),
                                const SizedBox(height: 12),
                                const Text('لا توجد منتجات متاحة حالياً',
                                  style: TextStyle(fontWeight: FontWeight.w800)),
                                const SizedBox(height: 6),
                                Text('ستظهر المنتجات هنا عند إضافتها وتفعيلها من لوحة الإدارة.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(color: palette.muted, fontSize: 12)),
                              ]),
                            )
                          else ...[
                            if (providers.isNotEmpty) ...[
                              const Text('اختر الخدمة',
                                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w900)),
                              const SizedBox(height: 10),
                              SizedBox(
                                height: 62,
                                child: ListView.separated(
                                  scrollDirection: Axis.horizontal,
                                  itemCount: providers.length,
                                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                                  itemBuilder: (context, index) {
                                    final provider = providers[index];
                                    final selected = provider == selectedProviderKey;
                                    return InkWell(
                                      borderRadius: BorderRadius.circular(13),
                                      onTap: busy ? null : () => setState(() {
                                        selectedProviderKey = provider;
                                        selectedRewardId = null;
                                      }),
                                      child: AnimatedContainer(
                                        duration: const Duration(milliseconds: 220),
                                        curve: Curves.easeOutCubic,
                                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                        decoration: BoxDecoration(
                                          color: selected
                                              ? palette.primary.withValues(alpha: 0.10)
                                              : Theme.of(context).colorScheme.surface,
                                          borderRadius: BorderRadius.circular(13),
                                          border: Border.all(
                                            color: selected ? palette.primary : palette.outline,
                                            width: selected ? 1.8 : 1,
                                          ),
                                        ),
                                        child: Row(mainAxisSize: MainAxisSize.min, children: [
                                          _brandLogo(provider, size: 27),
                                          const SizedBox(width: 7),
                                          Text(_brandLabel(provider),
                                            style: TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w800,
                                              color: selected ? palette.primary : Theme.of(context).colorScheme.onSurface,
                                            )),
                                        ]),
                                      ),
                                    );
                                  },
                                ),
                              ),
                              const SizedBox(height: 18),
                            ],
                            const Text('البطاقات المتاحة',
                              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900)),
                            const SizedBox(height: 10),
                            AnimatedSwitcher(
                              duration: const Duration(milliseconds: 240),
                              switchInCurve: Curves.easeOutCubic,
                              switchOutCurve: Curves.easeInCubic,
                              transitionBuilder: (child, animation) => FadeTransition(
                                opacity: animation,
                                child: SlideTransition(
                                  position: Tween<Offset>(
                                    begin: const Offset(0, 0.025),
                                    end: Offset.zero,
                                  ).animate(animation),
                                  child: child,
                                ),
                              ),
                              child: Column(
                                key: ValueKey(selectedProviderKey ?? 'all'),
                                children: visibleRewards.map((reward) {
                                  final id = reward['id']?.toString() ?? '';
                                  final selected = id.isNotEmpty && id == selectedRewardId;
                                  final stock = reward['stock_quantity'];
                                  final outOfStock = stock is num && stock <= 0;
                                  final points = (reward['points_cost'] as num?)?.toInt() ?? 0;
                                  final title = reward['title_ar']?.toString() ?? 'منتج';
                                  final description = reward['description_ar']?.toString().trim() ?? '';
                                  final imageUrl = reward['image_url']?.toString();
                                  return Padding(
                                    padding: const EdgeInsets.only(bottom: 9),
                                    child: Material(
                                      color: selected ? palette.selected : Theme.of(context).colorScheme.surface,
                                      borderRadius: BorderRadius.circular(14),
                                      child: InkWell(
                                        borderRadius: BorderRadius.circular(14),
                                        onTap: busy || outOfStock || id.isEmpty ? null : () {
                                          setState(() => selectedRewardId = id);
                                        },
                                        child: Container(
                                          padding: const EdgeInsets.all(12),
                                          decoration: BoxDecoration(
                                            borderRadius: BorderRadius.circular(14),
                                            border: Border.all(
                                              color: selected ? palette.primary : palette.outline,
                                              width: selected ? 2 : 1,
                                            ),
                                          ),
                                          child: Row(children: [
                                            ClipRRect(
                                              borderRadius: BorderRadius.circular(10),
                                              child: imageUrl != null && imageUrl.isNotEmpty
                                                  ? Image.network(imageUrl, width: 52, height: 52, fit: BoxFit.contain,
                                                      errorBuilder: (_, __, ___) => _rewardImageFallback(context, title, size: 52))
                                                  : SizedBox(width: 52, height: 52,
                                                      child: _rewardImageFallback(context, title)),
                                            ),
                                            const SizedBox(width: 12),
                                            Expanded(child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Text(title, maxLines: 2, overflow: TextOverflow.ellipsis,
                                                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w900)),
                                                if (description.isNotEmpty) ...[
                                                  const SizedBox(height: 3),
                                                  Text(description, maxLines: 2, overflow: TextOverflow.ellipsis,
                                                    style: TextStyle(fontSize: 11, color: palette.muted)),
                                                ],
                                                const SizedBox(height: 4),
                                                Text('$points نقطة',
                                                  style: TextStyle(fontSize: 14, color: palette.primary,
                                                    fontWeight: FontWeight.w900)),
                                                const SizedBox(height: 7),
                                                Row(children: [
                                                  Expanded(
                                                    child: ClipRRect(
                                                      borderRadius: BorderRadius.circular(20),
                                                      child: LinearProgressIndicator(
                                                        minHeight: 5,
                                                        value: points <= 0 ? 1 : (availablePoints / points).clamp(0.0, 1.0),
                                                        backgroundColor: palette.outline.withValues(alpha: 0.35),
                                                        valueColor: AlwaysStoppedAnimation<Color>(
                                                          availablePoints >= points ? palette.success : palette.primary,
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                  const SizedBox(width: 8),
                                                  Text(
                                                    availablePoints >= points
                                                        ? 'جاهزة للاستبدال'
                                                        : 'باقي ${points - availablePoints} نقطة',
                                                    style: TextStyle(
                                                      fontSize: 10,
                                                      fontWeight: FontWeight.w700,
                                                      color: availablePoints >= points ? palette.success : palette.muted,
                                                    ),
                                                  ),
                                                ]),
                                                if (outOfStock)
                                                  Text('نفدت الكمية',
                                                    style: TextStyle(fontSize: 10, color: Theme.of(context).colorScheme.error)),
                                              ],
                                            )),
                                            const SizedBox(width: 8),
                                            Icon(selected ? Icons.check_circle_rounded : Icons.circle_outlined,
                                              color: selected ? palette.primary : palette.muted, size: 23),
                                          ]),
                                        ),
                                      ),
                                    ),
                                  );
                                }).toList(),
                              ),
                            ),
                          ],
                          if (selectedReward != null) ...[
                            const SizedBox(height: 10),
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: palette.primary,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                                const Text('ملخص الاستبدال',
                                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900)),
                                const SizedBox(height: 10),
                                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                                  const Text('المنتج', style: TextStyle(color: Colors.white70)),
                                  Flexible(child: Text(selectedReward['title_ar']?.toString() ?? '',
                                    textAlign: TextAlign.left,
                                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800))),
                                ]),
                                const SizedBox(height: 8),
                                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                                  const Text('النقاط المطلوبة', style: TextStyle(color: Colors.white70)),
                                  Text('$selectedPoints نقطة',
                                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900)),
                                ]),
                                const SizedBox(height: 14),
                                FilledButton(
                                  onPressed: busy || selectedOutOfStock || selectedReward == null ? null : () => redeem(selectedReward!),
                                  style: FilledButton.styleFrom(
                                    backgroundColor: Colors.white,
                                    foregroundColor: palette.primary,
                                    padding: const EdgeInsets.symmetric(vertical: 14),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                  ),
                                  child: Text(busy ? 'جارٍ التنفيذ...' : 'متابعة الاستبدال ←',
                                    style: const TextStyle(fontWeight: FontWeight.w900)),
                                ),
                              ]),
                            ),
                          ],
                        ],
                      ),
      ),
    );
  }

  Widget _brandLogo(String key, {double size = 27}) {
    const slugs = <String, String>{
      'playstation': 'playstation', 'googleplay': 'googleplay',
      'paypal': 'paypal', 'apple': 'apple', 'appstore': 'appstore',
      'steam': 'steam', 'netflix': 'netflix', 'spotify': 'spotify',
      'youtube': 'youtube', 'canva': 'canva', 'pubg': 'pubg',
      'garena': 'garena', 'roblox': 'roblox',
      'mobilelegends': 'mobilelegends', 'orange': 'orange',
    };
    const colors = <String, String>{
      'playstation': '003791', 'googleplay': '4285F4',
      'paypal': '003087', 'apple': '000000', 'appstore': '0D96F6',
      'steam': '171A21', 'netflix': 'E50914', 'spotify': '1DB954',
      'youtube': 'FF0000', 'canva': '00C4CC', 'pubg': 'F2A900',
      'garena': 'E21B1B', 'roblox': '000000',
      'mobilelegends': '00A8FF', 'orange': 'FF7900',
    };
    final slug = slugs[key];
    final fallback = key == 'iam' ? 'IAM' : _brandLabel(key);
    return Container(
      width: size + 8,
      height: size + 8,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(8),
      ),
      child: slug == null
          ? Text(fallback, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w900,
              color: key == 'inwi' ? const Color(0xFF159B55) : const Color(0xFF2452A4)))
          : SvgPicture.network(
              'https://cdn.simpleicons.org/$slug/${colors[key] ?? '333333'}',
              width: size,
              height: size,
              fit: BoxFit.contain,
              placeholderBuilder: (_) => SizedBox(
                width: size, height: size,
                child: Center(child: Text(fallback.characters.first,
                  style: TextStyle(fontWeight: FontWeight.w900, color: _rewardPalette(context).primary))),
              ),
            ),
    );
  }

  String? _brandKey(String title) {
    final value = title.toLowerCase();
    const brands = <String, String>{
      'paypal': 'paypal', 'بايبال': 'paypal',
      'google play': 'googleplay', 'جوجل بلاي': 'googleplay',
      'apple': 'apple', 'آبل': 'apple', 'app store': 'appstore',
      'playstation': 'playstation', 'بلايستيشن': 'playstation',
      'steam': 'steam', 'ستيم': 'steam',
      'orange': 'orange', 'أورنج': 'orange',
      'inwi': 'inwi', 'إينوي': 'inwi',
      'iam': 'iam', 'اتصالات المغرب': 'iam',
      'pubg': 'pubg', 'ببجي': 'pubg',
      'free fire': 'garena', 'فري فاير': 'garena',
      'roblox': 'roblox', 'روبلوكس': 'roblox',
      'mobile legends': 'mobilelegends',
      'نتفلكس': 'netflix', 'netflix': 'netflix',
      'spotify': 'spotify', 'سبوتيفاي': 'spotify',
      'youtube': 'youtube', 'يوتيوب': 'youtube',
      'canva': 'canva', 'كانفا': 'canva',
    };
    for (final entry in brands.entries) {
      if (value.contains(entry.key)) return entry.value;
    }
    return null;
  }

  List<String> _providerKeys(List<Map<String, dynamic>> items) {
    const priority = <String>[
      'playstation', 'googleplay', 'paypal', 'apple', 'appstore',
      'steam', 'netflix', 'spotify', 'youtube', 'canva', 'pubg',
      'garena', 'roblox', 'mobilelegends',
    ];
    final found = items
        .map((item) => _brandKey(item['title_ar']?.toString() ?? ''))
        .whereType<String>()
        .toSet();
    return found.toList()
      ..sort((a, b) {
        final ai = priority.indexOf(a);
        final bi = priority.indexOf(b);
        return (ai < 0 ? priority.length : ai)
            .compareTo(bi < 0 ? priority.length : bi);
      });
  }

  String _brandLabel(String key) {
    const labels = <String, String>{
      'playstation': 'PlayStation', 'googleplay': 'Google Play',
      'paypal': 'PayPal', 'apple': 'Apple', 'appstore': 'App Store',
      'steam': 'Steam', 'netflix': 'Netflix', 'spotify': 'Spotify',
      'youtube': 'YouTube', 'canva': 'Canva', 'pubg': 'PUBG',
      'garena': 'Free Fire', 'roblox': 'Roblox',
      'mobilelegends': 'Mobile Legends', 'orange': 'Orange',
      'inwi': 'inwi', 'iam': 'Maroc Telecom',
    };
    return labels[key] ?? key;
  }

  String? _brandLogoUrl(String title) {
    final key = _brandKey(title);
    const domains = <String, String>{
      'playstation': 'playstation.com',
      'googleplay': 'play.google.com',
      'paypal': 'paypal.com',
      'apple': 'apple.com',
      'appstore': 'apps.apple.com',
      'steam': 'store.steampowered.com',
      'netflix': 'netflix.com',
      'spotify': 'spotify.com',
      'youtube': 'youtube.com',
      'canva': 'canva.com',
      'pubg': 'pubgmobile.com',
      'garena': 'garena.com',
      'roblox': 'roblox.com',
      'mobilelegends': 'mobilelegends.com',
      'orange': 'orange.ma',
      'inwi': 'inwi.ma',
      'iam': 'iam.ma',
    };
    final domain = key == null ? null : domains[key];
    return domain == null
        ? null
        : 'https://www.google.com/s2/favicons?domain=$domain&sz=128';
  }

  Widget _rewardImageFallback(BuildContext context, String title, {double size = 82}) {
    final logoUrl = _brandLogoUrl(title);
    return Container(
      width: size,
      height: size,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(13),
      ),
      alignment: Alignment.center,
      child: logoUrl == null
          ? Icon(Icons.card_giftcard_outlined,
              color: _rewardPalette(context).muted, size: 30)
          : Image.network(
              logoUrl,
              fit: BoxFit.contain,
              errorBuilder: (_, __, ___) => Icon(
                Icons.card_giftcard_outlined,
                color: _rewardPalette(context).muted,
                size: 30,
              ),
            ),
    );
  }
}


class TopUpPage extends StatefulWidget {
  TopUpPage({super.key});
  @override
  State<TopUpPage> createState() => _TopUpPageState();
}

class _TopUpPageState extends State<TopUpPage> {
  static const operators = {'orange': 'Orange', 'inwi': 'inwi', 'maroc_telecom': 'IAM'};
  static const amounts = [5, 10, 20, 50];
  static const brandColors = {
    'orange': Color(0xFFF47721), 'inwi': Color(0xFF159B55),
    'maroc_telecom': Color(0xFF2452A4),
  };
  static const brandBackgrounds = {
    'orange': Color(0xFFFFF0E5), 'inwi': Color(0xFFEAF8F0),
    'maroc_telecom': Color(0xFFEAF0FF),
  };
  final phone = TextEditingController();
  String operator = 'orange';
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
        'p_operator': operator,
        'p_phone_number': phone.text.trim().replaceAll(' ', ''),
        'p_amount_mad': amount,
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

  Widget _operatorCard(String key) {
    final selected = operator == key;
    final logo = key == 'orange' ? 'O' : key == 'inwi' ? 'inwi' : 'IAM';
    return InkWell(
      onTap: loading ? null : () => setState(() => operator = key),
      borderRadius: BorderRadius.circular(13),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
        decoration: BoxDecoration(
          color: selected ? brandBackgrounds[key] : Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(13),
          border: Border.all(
            color: selected ? brandColors[key]! : _rewardPalette(context).outline,
            width: selected ? 2 : 1,
          ),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Container(
            width: 34, height: 34,
            decoration: BoxDecoration(color: brandBackgrounds[key], borderRadius: BorderRadius.circular(9)),
            alignment: Alignment.center,
            child: key == 'orange'
                ? SvgPicture.network('https://cdn.simpleicons.org/orange/FF7900',
                    width: 25, height: 25, fit: BoxFit.contain,
                    placeholderBuilder: (_) => Text(logo, style: TextStyle(color: brandColors[key],
                      fontWeight: FontWeight.w900, fontSize: 18)))
                : Text(logo, style: TextStyle(color: brandColors[key],
                    fontWeight: FontWeight.w900, fontSize: key == 'inwi' ? 11 : 13)),
          ),
          const SizedBox(width: 8),
          Text(operators[key]!, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800)),
          if (selected) ...[
            const SizedBox(width: 5),
            Icon(Icons.check_circle_rounded, size: 16, color: brandColors[key]),
          ],
        ]),
      ),
    );
  }

  Widget _amountOption(int value) {
    final selected = amount == value;
    final palette = _rewardPalette(context);
    return InkWell(
      onTap: loading ? null : () => setState(() => amount = value),
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: selected ? palette.primary : palette.outline, width: selected ? 2 : 1),
        ),
        child: Row(children: [
          Container(
            width: 56, height: 56,
            decoration: BoxDecoration(color: const Color(0xFFFFF0E5), borderRadius: BorderRadius.circular(11)),
            alignment: Alignment.center,
            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Text('$value', style: const TextStyle(color: Color(0xFFF47721), fontSize: 18, fontWeight: FontWeight.w900)),
              const Text('DH', style: TextStyle(color: Color(0xFFF47721), fontSize: 10, fontWeight: FontWeight.w700)),
            ]),
          ),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('تعبئة ${operators[operator]}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
            const SizedBox(height: 3),
            Text('${value * 100} نقطة', style: TextStyle(color: palette.primary, fontSize: 16, fontWeight: FontWeight.w900)),
          ])),
          Icon(selected ? Icons.check_circle_rounded : Icons.circle_outlined,
            color: selected ? palette.primary : palette.muted, size: 23),
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = _rewardPalette(context);
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(title: const Text('طلب تعبئة الهاتف')),
        body: ListView(padding: const EdgeInsets.all(16), children: [
          const Text('اختر شركة الاتصالات', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
          const SizedBox(height: 12),
          SizedBox(
            height: 58,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                _operatorCard('orange'),
                const SizedBox(width: 9),
                _operatorCard('inwi'),
                const SizedBox(width: 9),
                _operatorCard('maroc_telecom'),
              ],
            ),
          ),
          const SizedBox(height: 22),
          const Text('اختر مبلغ التعبئة', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900)),
          const SizedBox(height: 10),
          ...amounts.map((v) => Padding(
            padding: const EdgeInsets.only(bottom: 9), child: _amountOption(v))),
          const SizedBox(height: 5),
          TextField(controller: phone, keyboardType: TextInputType.phone,
            decoration: const InputDecoration(
              labelText: 'رقم الهاتف', hintText: '06XXXXXXXX',
              border: OutlineInputBorder(), prefixIcon: Icon(Icons.phone_android_rounded))),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: palette.primary, borderRadius: BorderRadius.circular(16)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                const Text('الشركة', style: TextStyle(color: Colors.white)),
                Text(operators[operator]!, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
              ]),
              const SizedBox(height: 9),
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                const Text('المبلغ المختار', style: TextStyle(color: Colors.white)),
                Text('$amount DH', style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w900)),
              ]),
              const SizedBox(height: 9),
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                const Text('النقاط المطلوبة', style: TextStyle(color: Colors.white70)),
                Text('${amount * 100} نقطة', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
              ]),
              const SizedBox(height: 14),
              FilledButton(
                onPressed: loading ? null : submit,
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.white, foregroundColor: palette.primary,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                child: loading
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Text('متابعة الاستبدال ←', style: TextStyle(fontWeight: FontWeight.w900)),
              ),
            ]),
          ),
          const SizedBox(height: 20),
          const Text('طلباتي السابقة', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
          if (requests.isEmpty) const Text('لا توجد طلبات بعد.')
          else ...requests.map((raw) {
            final r = Map<String, dynamic>.from(raw as Map);
            final pending = r['status'] == 'pending';
            return Card(
              color: Theme.of(context).colorScheme.surface, elevation: 0,
              child: ListTile(
                title: Text('${operators[r['operator']] ?? r['operator']} • ${r['amount_mad']} دراهم'),
                subtitle: Text('${r['phone_number']}\n${statusText(r['status'].toString())}'),
                trailing: pending
                  ? TextButton(onPressed: loading ? null : () => cancelRequest(r), child: const Text('إلغاء الحجز'))
                  : Text('${r['points_reserved']} نقطة'),
              ),
            );
          }),
        ]),
      ),
    );
  }
}

class AdminTopUpsPage extends StatefulWidget {
   AdminTopUpsPage({super.key});
  @override
  State<AdminTopUpsPage> createState() => _AdminTopUpsPageState();
}
class _AdminTopUpsPageState extends State<AdminTopUpsPage> {
  List<dynamic> requests = [];
  bool loading = false;
  static final operators = {'maroc_telecom':'اتصالات المغرب','orange':'Orange','inwi':'inwi'};
  @override
  void initState(){super.initState();refresh();}
  Future<void> refresh() async {
    try { final rows=await Supabase.instance.client.rpc('admin_list_topup_requests'); if(mounted)setState(()=>requests=rows as List<dynamic>); }
    catch(_){if(mounted)ScaffoldMessenger.of(context).showSnackBar( SnackBar(content:Text('تعذر تحميل الطلبات أو لا توجد صلاحية المشرف.')));}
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
    catch(_){if(mounted)ScaffoldMessenger.of(context).showSnackBar( SnackBar(content:Text('تعذرت معالجة الطلب.')));}
    finally{if(mounted)setState(()=>loading=false);}
  }
  @override
  Widget build(BuildContext context)=>Scaffold(
    appBar:AppBar(title: Text('إدارة طلبات التعبئة'),actions:[IconButton(onPressed:loading?null:refresh,icon: Icon(Icons.refresh))]),
    body:requests.isEmpty? Center(child:Text('لا توجد طلبات حالياً.'))
    :ListView(padding: EdgeInsets.all(16),children:requests.map((raw){
      final r=Map<String,dynamic>.from(raw as Map);
      final pending=r['status']=='pending'||r['status']=='processing';
      return Card(color: Theme.of(context).colorScheme.surface,elevation:0,child:Padding(padding: EdgeInsets.all(14),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
        Text((operators[r['operator']]??r['operator']).toString()+' • '+r['amount_mad'].toString()+' دراهم',style: TextStyle(fontWeight:FontWeight.w800)),
        Text('الهاتف: '+r['phone_number'].toString()),
        Text('النقاط عند النجاح: '+r['points_reserved'].toString()),
        Text('الحالة: '+r['status'].toString()),
        if(pending) Row(children:[
          Expanded(child:OutlinedButton(onPressed:loading?null:()=>finish(r,false),child: Text('رفض الطلب'))),
           SizedBox(width:8),
          Expanded(child:FilledButton(onPressed:loading?null:()=>finish(r,true),child: Text('تأكيد التعبئة'))),
        ]),
      ])));
    }).toList()),
  );
}

class PrototypeNote extends StatelessWidget {
   PrototypeNote({super.key});
  @override
  Widget build(BuildContext context) =>  Text(
    'تنبيه: هذه نسخة تجريبية. نقاط الاختبار تُحفظ محلياً على هذا الهاتف فقط، ولا يمكن استبدالها برصيد هاتف أو نقلها إلى حساب.',
    textAlign: TextAlign.center, style: TextStyle(color: _rewardPalette(context).muted, fontSize: 11));
}


class RewardNotificationsPage extends StatefulWidget {
   RewardNotificationsPage({super.key});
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
           SnackBar(content: Text('تعذر تحميل الإشعارات. حاول مجدداً.')),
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
         SnackBar(content: Text('تعذر تحديث حالة الإشعار.')),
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
           SnackBar(content: Text('تعذر حذف الإشعار. أُعيد إلى القائمة.')),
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
          backgroundColor: _rewardPalette(context).surface,
          title: Text(
            row['title']?.toString() ?? 'إشعار',
            style:  TextStyle(color: _rewardPalette(context).text, fontWeight: FontWeight.w800),
          ),
          content: SingleChildScrollView(
            child: Text(
              row['body']?.toString() ?? '',
              style:  TextStyle(color: _rewardPalette(context).muted, height: 1.6),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child:  Text('إغلاق', style: TextStyle(color: _rewardPalette(context).primary)),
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
          TextButton(onPressed: () => Navigator.pop(ctx, false), child:  Text('إلغاء')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child:  Text('تنظيف')),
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
           SnackBar(content: Text('تعذر تنظيف الإشعارات. حاول مجدداً.')),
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
      if (value.contains('مكاف') || value.contains('نقاط') || value.contains('ربح') || value.contains('reward') || value.contains('point')) return _rewardPalette(context).primary;
      if (value.contains('مهم') || value.contains('عرض') || value.contains('استبيان') || value.contains('استطلاع') || value.contains('task') || value.contains('offer') || value.contains('survey')) return _rewardPalette(context).success;
      if (value.contains('محفظ') || value.contains('رصيد') || value.contains('سحب') || value.contains('شحن') || value.contains('تعبئ') || value.contains('wallet') || value.contains('payment')) return _rewardPalette(context).primary;
      if (value.contains('دعم') || value.contains('رسالة') || value.contains('تذكر') || value.contains('شكوى') || value.contains('support') || value.contains('ticket')) return _rewardPalette(context).reserved;
      if (value.contains('امن') || value.contains('حظر') || value.contains('تقييد') || value.contains('تحقق') || value.contains('دخول') || value.contains('security') || value.contains('blocked')) return _rewardPalette(context).error;
      if (value.contains('احال') || value.contains('دعوة') || value.contains('صديق') || value.contains('referral')) return _rewardPalette(context).primary;
      if (value.contains('تحديث') || value.contains('صيان') || value.contains('نظام') || value.contains('update') || value.contains('system')) return _rewardPalette(context).primary;
      return _rewardPalette(context).primary;
    }

    Color iconBackground(Map<String, dynamic> row) {
      final c = iconColor(row);
      if (c == _rewardPalette(context).primary) return _rewardPalette(context).selected;
      if (c == _rewardPalette(context).success) return _rewardPalette(context).selected;
      if (c == _rewardPalette(context).primary) return _rewardPalette(context).selected;
      if (c == _rewardPalette(context).reserved) return _rewardPalette(context).selected;
      if (c == _rewardPalette(context).error) return _rewardPalette(context).selected;
      if (c == _rewardPalette(context).primary) return _rewardPalette(context).selected;
      if (c == _rewardPalette(context).primary) return _rewardPalette(context).selected;
      return _rewardPalette(context).selected;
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
            padding:  EdgeInsets.fromLTRB(12, 8, 14, 8),
            decoration:  BoxDecoration(
              color: _rewardPalette(context).selected,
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
                icon:  Icon(Icons.close_rounded, color: _rewardPalette(context).text, size: 21),
              ),
            ]),
          ),
          Padding(
            padding:  EdgeInsets.fromLTRB(12, 5, 12, 3),
            child: Row(children: [
              Expanded(child: Text(
                '${notifications.length} إشعار',
                style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, fontSize: 11, fontWeight: FontWeight.w600),
              )),
              TextButton(
                style: TextButton.styleFrom(visualDensity: VisualDensity.compact, padding:  EdgeInsets.symmetric(horizontal: 6)),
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
                       SnackBar(content: Text('تعذر تحديث حالة الإشعارات.')),
                    );
                  }
                },
                child: Text('تحديد الكل كمقروء', style: TextStyle(color: Theme.of(context).colorScheme.primary, fontSize: 11)),
              ),
            ]),
          ),
          if (busy)  LinearProgressIndicator(minHeight: 2),
          Expanded(
            child: loading
              ?  Center(child: CircularProgressIndicator())
              : notifications.isEmpty
                ? Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
                    Icon(Icons.notifications_off_outlined, size: 38, color: _rewardPalette(context).muted),
                    SizedBox(height: 8),
                    Text('لا توجد إشعارات حالياً', style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, fontSize: 12, fontWeight: FontWeight.w700)),
                  ]))
                : RefreshIndicator(
                    onRefresh: load,
                    child: ListView.separated(
                      padding:  EdgeInsets.fromLTRB(10, 4, 10, 8),
                      itemCount: notifications.length,
                      separatorBuilder: (_, __) =>  SizedBox(height: 2),
                      itemBuilder: (context, index) {
                        final row = notifications[index];
                        final read = _isRead(row);
                        return Dismissible(
                          key: ValueKey('notification-${row['id']}'),
                          direction: DismissDirection.horizontal,
                          background: Container(
                            alignment: Alignment.centerRight,
                            padding:  EdgeInsets.symmetric(horizontal: 18),
                            decoration: BoxDecoration(color: _rewardPalette(context).error, borderRadius: BorderRadius.circular(12)),
                            child:  Icon(Icons.delete_outline_rounded, color: _rewardPalette(context).text),
                          ),
                          secondaryBackground: Container(
                            alignment: Alignment.centerLeft,
                            padding:  EdgeInsets.symmetric(horizontal: 18),
                            decoration: BoxDecoration(color: _rewardPalette(context).error, borderRadius: BorderRadius.circular(12)),
                            child:  Icon(Icons.delete_outline_rounded, color: _rewardPalette(context).text),
                          ),
                          onDismissed: (_) => dismissOne(row),
                          child: Container(
                          padding:  EdgeInsets.symmetric(horizontal: 7, vertical: 6),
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
                             SizedBox(width: 8),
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
                                    margin:  EdgeInsets.only(right: 4),
                                    padding:  EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                                    decoration: BoxDecoration(color: _rewardPalette(context).primary, borderRadius: BorderRadius.circular(10)),
                                    child:  Text('جديد', style: TextStyle(color: _rewardPalette(context).text, fontSize: 8, fontWeight: FontWeight.w700)),
                                  ),
                                ]),
                                 SizedBox(height: 2),
                                Text(
                                  row['body']?.toString() ?? '',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, fontSize: 10, height: 1.2),
                                ),
                                 SizedBox(height: 2),
                                Text(shortTime(row['created_at']), style: TextStyle(fontSize: 9, color: Theme.of(context).colorScheme.onSurfaceVariant)),
                              ]),
                            )),
                            IconButton(
                              tooltip: 'حذف الإشعار',
                              visualDensity: VisualDensity.compact,
                              constraints:  BoxConstraints.tightFor(width: 28, height: 28),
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
            padding:  EdgeInsets.fromLTRB(10, 2, 10, 8),
            child: Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                style: TextButton.styleFrom(visualDensity: VisualDensity.compact, padding:  EdgeInsets.symmetric(horizontal: 6)),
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
   ProviderOffersPage({super.key, required this.providerKey});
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
      ).timeout( Duration(seconds: 25));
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
         SnackBar(content: Text('رابط الاستبيان غير صالح.')),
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
    if (text.isEmpty) return  SizedBox.shrink();
    return Padding(padding:  EdgeInsets.only(bottom: 4),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('$label: ', style:  TextStyle(fontSize: 10, fontWeight: FontWeight.w800)),
        Expanded(child: Text(text, style:  TextStyle(fontSize: 10, height: 1.35))),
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
        padding:  EdgeInsets.symmetric(horizontal: 10, vertical: 9),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(children: [
            Container(width: 34, height: 34,
              decoration: BoxDecoration(color: Theme.of(context).colorScheme.surfaceContainerHighest, borderRadius: BorderRadius.circular(9)),
              child: Icon(_offerIcon(item), color: _rewardPalette(context).primary, size: 19)),
             SizedBox(width: 8),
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
              style: TextButton.styleFrom(minimumSize:  Size(0, 30),
                padding:  EdgeInsets.symmetric(horizontal: 2), tapTargetSize: MaterialTapTargetSize.shrinkWrap),
              onPressed: () => setState(() {
                if (expanded) { expandedConditions.remove(id); }
                else { expandedConditions.add(id); }
              }),
              child: Text(expanded ? 'إخفاء التفاصيل' : 'الشروط والتفاصيل',
                textAlign: TextAlign.center, style:  TextStyle(fontSize: 10, fontWeight: FontWeight.w700)),
            )),
          ]),
          if (description.isNotEmpty) ...[
             SizedBox(height: 6),
            Text(description, maxLines: 2, overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 10, color: Theme.of(context).colorScheme.onSurface, height: 1.35)),
          ],
          if (expanded) ...[
             SizedBox(height: 7),
            Container(
              padding:  EdgeInsets.all(9),
              decoration: BoxDecoration(color: Theme.of(context).colorScheme.surfaceContainerHighest, borderRadius: BorderRadius.circular(8)),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                 Text('تفاصيل العرض', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w900)),
                 SizedBox(height: 5),
                if (events.isNotEmpty) ...[
                   Text('مراحل الإنجاز', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800)),
                  ...events.map((event) {
                    if (event is! Map) return  SizedBox.shrink();
                    final row = Map<String, dynamic>.from(event);
                    final name = _offerText(row['title'] ?? row['name'] ?? row['description'], 'مرحلة');
                    final reward = row['reward_points'] ?? row['points'] ?? row['reward'];
                    return Padding(padding:  EdgeInsets.only(top: 4),
                      child: Row(children: [
                         Icon(Icons.check_circle_outline, size: 13, color: _rewardPalette(context).muted),
                         SizedBox(width: 5),
                        Expanded(child: Text(name, style:  TextStyle(fontSize: 10))),
                        if (reward != null) Text('$reward نقطة', style:  TextStyle(fontSize: 10, fontWeight: FontWeight.w800)),
                      ]));
                  }),
                   SizedBox(height: 5),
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
           SizedBox(height: 7),
          Align(alignment: Alignment.centerLeft, child: FilledButton(
            style: FilledButton.styleFrom(minimumSize:  Size(88, 32),
              visualDensity: VisualDensity.compact, padding:  EdgeInsets.symmetric(horizontal: 13),
              backgroundColor: Theme.of(context).colorScheme.primary, foregroundColor: _rewardPalette(context).text),
            onPressed: () => openOffer(item),
            child:  Text('ابدأ العرض', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700)),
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
          padding:  EdgeInsets.all(11),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                   Expanded(
                    child: Text('استبيان',
                      style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
                  ),
                  Container(
                    padding:  EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child:  Text('متاح',
                      style: TextStyle(color: _rewardPalette(context).success, fontSize: 10, fontWeight: FontWeight.w700)),
                  ),
                ],
              ),
               SizedBox(height: 9),
              Row(
                children: [
                  Expanded(child: _surveyMetric('النقاط', '$points نقطة')),
                  Expanded(child: _surveyMetric('التقييم', rating, showStar: true)),
                  Expanded(child: _surveyMetric('المدة', duration > 0 ? '$duration دقيقة' : '—')),
                ],
              ),
               SizedBox(height: 8),
               Divider(height: 1, color: _rewardPalette(context).outline),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  style: TextButton.styleFrom(
                    minimumSize:  Size(0, 32),
                    padding:  EdgeInsets.symmetric(horizontal: 4, vertical: 2),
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
                        style:  TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                       SizedBox(width: 4),
                      Icon(expanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down, size: 18),
                    ],
                  ),
                ),
              ),
              if (expanded)
                Container(
                  width: double.infinity,
                  margin:  EdgeInsets.only(top: 3),
                  padding:  EdgeInsets.all(9),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child:  Column(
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
         SizedBox(height: 3),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (showStar && value != '—') ...[
               Icon(Icons.star_rounded, color: _rewardPalette(context).reward, size: 14),
               SizedBox(width: 2),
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
            ?  Center(child: CircularProgressIndicator())
            : errorMessage != null
                ? Center(child: Padding(
                    padding:  EdgeInsets.all(24),
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                       Icon(Icons.cloud_off_outlined, size: 44, color: _rewardPalette(context).muted),
                       SizedBox(height: 12),
                      Text(errorMessage!, textAlign: TextAlign.center),
                       SizedBox(height: 12),
                      FilledButton.icon(onPressed: load,
                        icon:  Icon(Icons.refresh_rounded), label:  Text('إعادة المحاولة')),
                    ]),
                  ))
                : items.isEmpty
                    ? Center(child: Padding(
                        padding:  EdgeInsets.all(24),
                        child: Text(isCpx
                          ? 'لا توجد استبيانات متاحة الآن. جرّب لاحقاً.'
                          : 'لا توجد عروض متاحة حالياً.',
                          textAlign: TextAlign.center),
                      ))
                    : ListView.separated(
                        padding:  EdgeInsets.fromLTRB(12, 12, 12, 20),
                        itemCount: items.length,
                        separatorBuilder: (_, __) =>  SizedBox(height: 8),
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
