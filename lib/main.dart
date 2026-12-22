import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:share_plus/share_plus.dart';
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

class _HomePageState extends State<HomePage> {
  int tab = 0;
  int points = 0;
  int reservedPoints = 0;
  bool notificationsLoading = false;
  int unreadNotificationCount = 0;
  Timer? _homeRefreshTimer;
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
  bool profileMediaBusy = false;
  bool profileLoaded = false;
  String? identityVerificationStatus;
  String? identityReviewReason;
  Map<String, Map<String, dynamic>> activeRestrictions = {};
  Map<String, dynamic> profileData = {};
  List<Map<String, dynamic>> myReferrals = [];
  bool referralsLoading = false;
  bool referralLoadFailed = false;
  bool tasksLoading = false;
  bool taskSubmitting = false;
  List<Map<String, dynamic>> availableTasks = [];
  Map<String, bool> offerProviderVisibility = {
    'offerwall': true, 'cpx_research': true, 'cpalead': true, 'tplayad': true,
  };
  final Map<String, Map<String, dynamic>> latestTaskCompletions = {};
  final Map<String, Map<String, dynamic>> taskProgressById = {};

  @override
  void dispose() {
    authSubscription?.cancel();
    _homeRefreshTimer?.cancel();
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
    _loadWallet();
    _loadProfile();
    _loadRestrictions();
    _loadReferralStats();
    _loadTasks();
    _loadOfferProviderVisibility();
    _loadUnreadNotificationCount();
    _homeRefreshTimer = Timer.periodic(const Duration(seconds: 45), (_) {
      if (!mounted) return;
      _loadUnreadNotificationCount();
      if (Supabase.instance.client.auth.currentUser != null) {
        _loadRestrictions();
        _refreshCurrentTab();
      }
    });
    _checkRewardAdmin();
    authSubscription = Supabase.instance.client.auth.onAuthStateChange.listen((data) async {
      if (data.event == AuthChangeEvent.passwordRecovery && mounted) {
        setState(() => isPasswordRecovery = true);
        return;
      }
      final user = data.session?.user;
      if (user != null && user.emailConfirmedAt == null) {
        await Supabase.instance.client.auth.signOut();
        if (mounted) notice('يجب تأكيد بريدك الإلكتروني قبل الدخول إلى Reward.');
        return;
      }
      if (mounted) {
        setState(() {});
        if (data.session != null) {
          await _loadWallet();
          await _loadProfile();
          await _loadRestrictions();
          await _loadReferralStats();
          await _loadTasks();
          await _loadUnreadNotificationCount();
          await _loadOfferProviderVisibility();
          await _checkRewardAdmin();
        } else {
          await _loadUnreadNotificationCount();
          setState(() {
            points = 0;
            reservedPoints = 0;
            entries.clear();
            profileData.clear();
            activeRestrictions.clear();
            profileLoaded = false;
            myReferrals.clear();
            availableTasks.clear();
            latestTaskCompletions.clear();
        taskProgressById.clear();
          });
        }
      }
    });
    final currentUser = Supabase.instance.client.auth.currentUser;
    if (currentUser != null && currentUser.emailConfirmedAt == null) {
      Supabase.instance.client.auth.signOut();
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
          .select('first_name,last_name,date_of_birth,city,postal_code,referral_code,username,public_id,avatar_url,avatar_path')
          .eq('id', user.id)
          .maybeSingle();
      final verificationRows = await Supabase.instance.client
          .from('id_verification_requests')
          .select('status,review_reason')
          .eq('user_id', user.id)
          .order('created_at', ascending: false)
          .limit(1);
      if (!mounted || Supabase.instance.client.auth.currentUser?.id != user.id) return;
      final latestVerification = verificationRows.isEmpty
          ? null : Map<String, dynamic>.from(verificationRows.first as Map);
      setState(() {
        profileData = row == null ? {} : Map<String, dynamic>.from(row);
        identityVerificationStatus = latestVerification?['status']?.toString();
        identityReviewReason = latestVerification?['review_reason']?.toString();
        profileLoaded = true;
      });
    } catch (_) {
      if (mounted) notice('تعذر تحميل بيانات الحساب. حاول تحديث الصفحة.');
    } finally {
      if (mounted) setState(() => profileLoading = false);
    }
  }

  String _imageExtension(XFile file) {
    final ext = file.name.split('.').last.toLowerCase();
    return const ['jpg', 'jpeg', 'png', 'webp'].contains(ext) ? ext : '';
  }

  String _imageMime(String ext) {
    switch (ext) {
      case 'jpg':
      case 'jpeg': return 'image/jpeg';
      case 'png': return 'image/png';
      case 'webp': return 'image/webp';
      default: return 'application/octet-stream';
    }
  }

  Future<void> _pickAndUploadAvatar() async {
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null || profileMediaBusy) return;
    try {
      final file = await ImagePicker().pickImage(
        source: ImageSource.gallery, imageQuality: 86, maxWidth: 1600, maxHeight: 1600,
      );
      if (file == null) return;
      final ext = _imageExtension(file);
      if (ext.isEmpty) {
        notice('الصيغ المسموحة: JPG وPNG وWEBP.');
        return;
      }
      final bytes = await file.readAsBytes();
      if (bytes.length > 5 * 1024 * 1024) {
        notice('حجم الصورة الشخصية يجب ألا يتجاوز 5 ميغابايت.');
        return;
      }
      setState(() => profileMediaBusy = true);
      final client = Supabase.instance.client;
      final path = '${user.id}/avatar_${DateTime.now().millisecondsSinceEpoch}.$ext';
      await client.storage.from('profile-avatars').uploadBinary(
        path, bytes, fileOptions: FileOptions(contentType: _imageMime(ext), upsert: true),
      );
      final oldPath = profileData['avatar_path']?.toString();
      final url = client.storage.from('profile-avatars').getPublicUrl(path);
      await client.from('profiles').update({'avatar_url': url, 'avatar_path': path}).eq('id', user.id);
      if (oldPath != null && oldPath.isNotEmpty && oldPath != path) {
        try { await client.storage.from('profile-avatars').remove([oldPath]); } catch (_) {}
      }
      await _loadProfile();
      if (mounted) notice('تم تحديث صورتك الشخصية.');
    } catch (_) {
      if (mounted) notice('تعذر رفع الصورة الشخصية. تحقق من اتصال الإنترنت وحاول مجدداً.');
    } finally {
      if (mounted) setState(() => profileMediaBusy = false);
    }
  }

  Future<void> _deleteAvatar() async {
    final user = Supabase.instance.client.auth.currentUser;
    final path = profileData['avatar_path']?.toString();
    if (user == null || path == null || path.isEmpty || profileMediaBusy) return;
    setState(() => profileMediaBusy = true);
    try {
      await Supabase.instance.client.storage.from('profile-avatars').remove([path]);
      await Supabase.instance.client.from('profiles')
          .update({'avatar_url': null, 'avatar_path': null}).eq('id', user.id);
      await _loadProfile();
      if (mounted) notice('تم حذف الصورة الشخصية.');
    } catch (_) {
      if (mounted) notice('تعذر حذف الصورة الشخصية. حاول مجدداً.');
    } finally {
      if (mounted) setState(() => profileMediaBusy = false);
    }
  }

  Future<void> _submitIdentityVerification() async {
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null || profileMediaBusy || identityVerificationStatus == 'pending' ||
        identityVerificationStatus == 'approved') return;
    try {
      final picker = ImagePicker();
      final front = await picker.pickImage(source: ImageSource.gallery, imageQuality: 90, maxWidth: 2200);
      if (front == null) return;
      final back = await picker.pickImage(source: ImageSource.gallery, imageQuality: 90, maxWidth: 2200);
      if (back == null) return;
      final frontExt = _imageExtension(front);
      final backExt = _imageExtension(back);
      if (frontExt.isEmpty || backExt.isEmpty) {
        notice('الصيغ المسموحة لصور الهوية: JPG وPNG وWEBP.');
        return;
      }
      final frontBytes = await front.readAsBytes();
      final backBytes = await back.readAsBytes();
      if (frontBytes.length > 8 * 1024 * 1024 || backBytes.length > 8 * 1024 * 1024) {
        notice('يجب ألا يتجاوز حجم كل صورة 8 ميغابايت.');
        return;
      }
      setState(() => profileMediaBusy = true);
      final client = Supabase.instance.client;
      final stamp = DateTime.now().millisecondsSinceEpoch;
      final frontPath = '${user.id}/${stamp}_front.$frontExt';
      final backPath = '${user.id}/${stamp}_back.$backExt';
      try {
        await client.storage.from('identity-documents').uploadBinary(
          frontPath, frontBytes, fileOptions: FileOptions(contentType: _imageMime(frontExt)),
        );
        await client.storage.from('identity-documents').uploadBinary(
          backPath, backBytes, fileOptions: FileOptions(contentType: _imageMime(backExt)),
        );
        await client.from('id_verification_requests').insert({
          'user_id': user.id,
          'front_image_path': frontPath,
          'back_image_path': backPath,
          'status': 'pending',
        });
      } catch (_) {
        try { await client.storage.from('identity-documents').remove([frontPath, backPath]); } catch (_) {}
        rethrow;
      }
      await _loadProfile();
      if (mounted) notice('تم إرسال صور الهوية للمراجعة اليدوية. ستظهر النتيجة في حسابك.');
    } catch (_) {
      if (mounted) notice('تعذر إرسال طلب التوثيق. قد يكون لديك طلب قيد المراجعة بالفعل.');
    } finally {
      if (mounted) setState(() => profileMediaBusy = false);
    }
  }

  Future<void> _loadRestrictions() async {
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) {
      if (mounted) setState(() => activeRestrictions.clear());
      return;
    }
    try {
      final now = DateTime.now().toUtc().toIso8601String();
      final rows = await Supabase.instance.client
          .from('user_service_restrictions')
          .select('id,service_key,reason,starts_at,ends_at')
          .eq('user_id', user.id)
          .isFilter('revoked_at', null)
          .lte('starts_at', now)
          .or('ends_at.is.null,ends_at.gt.$now');
      if (!mounted || Supabase.instance.client.auth.currentUser?.id != user.id) return;
      final next = <String, Map<String, dynamic>>{};
      for (final raw in rows) {
        final row = Map<String, dynamic>.from(raw as Map);
        next[row['service_key'].toString()] = row;
      }
      setState(() => activeRestrictions = next);
    } catch (_) {
      // Keep the last known restriction state if a refresh temporarily fails.
    }
  }

  bool _isRestricted(String service) =>
      activeRestrictions.containsKey('app') || activeRestrictions.containsKey(service);

  String _restrictionReason(String service) {
    final row = activeRestrictions[service] ?? activeRestrictions['app'];
    final reason = row?['reason']?.toString().trim() ?? '';
    return reason.isEmpty ? 'تم تقييد هذه الخدمة مؤقتاً من الإدارة.' : reason;
  }

  String _restrictionLabel(String service) {
    switch (service) {
      case 'app': return 'التطبيق بالكامل';
      case 'tasks': return 'المهام والتحديات';
      case 'offers': return 'العروض';
      case 'referrals': return 'الإحالات';
      case 'store': return 'المتجر';
      case 'topups': return 'تعبئة الرصيد';
      case 'support': return 'الدعم';
      default: return service;
    }
  }

  Widget _restrictionCard(String service) => Card(
    color: const Color(0xFFFFF5F2),
    elevation: 0,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16),
      side: const BorderSide(color: Color(0xFFF2C7BC))),
    child: ListTile(
      leading: const Icon(Icons.lock_outline_rounded, color: Color(0xFFB54735)),
      title: Text('خدمة ${_restrictionLabel(service)} مقيّدة',
        style: const TextStyle(fontWeight: FontWeight.w900, color: Color(0xFF9E3829))),
      subtitle: Text(_restrictionReason(service)),
    ),
  );

  Widget restrictedAppScreen() => Directionality(
    textDirection: TextDirection.rtl,
    child: Scaffold(
      appBar: AppBar(title: const Text('حالة الحساب')),
      body: Center(child: SingleChildScrollView(padding: const EdgeInsets.all(24),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.lock_person_rounded, size: 64, color: Color(0xFFB54735)),
          const SizedBox(height: 16),
          const Text('تم تقييد الوصول إلى التطبيق',
            style: TextStyle(fontSize: 21, fontWeight: FontWeight.w900)),
          const SizedBox(height: 10),
          Text(_restrictionReason('app'), textAlign: TextAlign.center),
          const SizedBox(height: 18),
          if (!_isRestricted('support'))
            FilledButton.icon(onPressed: _openSupportCenter,
              icon: const Icon(Icons.support_agent_rounded), label: const Text('التواصل مع الدعم')),
          TextButton(onPressed: signOut, child: const Text('تسجيل الخروج')),
        ]),
      )),
    ),
  );

  Future<void> _refreshAccount() async {
    await Future.wait([
      _loadProfile(),
      _loadRestrictions(),
      _loadReferralStats(),
      _loadWallet(),
    ]);
  }

  Future<void> _inviteFriends() async {
    if (_isRestricted('referrals')) { notice(_restrictionReason('referrals')); return; }
    if (profileLoading) return;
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
        taskProgressById.clear();
      });
      return;
    }
    if (mounted) setState(() => tasksLoading = true);
    try {
      final client = Supabase.instance.client;
      final taskRows = await client
          .from('tasks')
          .select('id,title_ar,description_ar,task_type,reward_points,daily_limit,task_config,reward_tiers,max_participants')
          .eq('is_active', true)
          .order('created_at', ascending: false);
      final completionRows = await client
          .from('task_completions')
          .select('task_id,status,completed_at')
          .eq('user_id', user.id)
          .order('completed_at', ascending: false);
      final progressRows = await client.rpc('get_my_task_progress');
      await _loadWallet();
      final progressById = <String, Map<String, dynamic>>{};
      for (final raw in progressRows as List) {
        final row = Map<String, dynamic>.from(raw as Map);
        progressById[row['task_id'].toString()] = row;
      }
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
        taskProgressById
          ..clear()
          ..addAll(progressById);
      });
    } catch (_) {
      if (mounted) notice('تعذر تحميل المهام الآن. حاول تحديث الصفحة.');
    } finally {
      if (mounted) setState(() => tasksLoading = false);
    }
  }

  Future<bool> _submitTask(String taskId, {String? proofReference}) async {
    if (taskSubmitting) return false;
    setState(() => taskSubmitting = true);
    try {
      if (proofReference == null) {
        await Supabase.instance.client.rpc(
          'submit_task_completion',
          params: {'p_task_id': taskId},
        );
      } else {
        await Supabase.instance.client.rpc(
          'submit_task_completion_with_proof',
          params: {'p_task_id': taskId, 'p_proof_reference': proofReference},
        );
      }
      await _loadTasks();
      await _loadWallet();
      if (mounted) notice('تم إرسال إنجاز المهمة إلى التحقق.');
      return true;
    } on PostgrestException catch (e) {
      if (mounted) {
        final message = e.message.toLowerCase();
        if (message.contains('service_restricted')) {
          notice('تم تقييد خدمة المهام في حسابك. ' + _restrictionReason('tasks'));
        } else if (message.contains('task_limit_reached') || e.code == '23505') {
          notice('لقد حصلت على مكافأة هذه المهمة بالفعل ضمن الفترة المسموحة.');
        } else if (message.contains('task_not_available') || e.code == 'P0002') {
          notice('هذه المهمة لم تعد متاحة.');
        } else if (message.contains('task_proof_required') || message.contains('invalid_task_proof')) {
          notice('تعذر التحقق من الإثبات. أعد إرفاقه وتأكد من صحته.');
        } else {
          notice('تعذر تسجيل المهمة. حاول مرة أخرى لاحقاً.');
        }
      }
      return false;
    } catch (_) {
      if (mounted) notice('تعذر الاتصال بالخادم. لم تتم إضافة أي نقاط.');
      return false;
    } finally {
      if (mounted) setState(() => taskSubmitting = false);
    }
  }

  Future<void> _submitManualTask(String taskId, Map<String, dynamic> config) async {
    final method = config['proof_method']?.toString() ?? 'admin_review';
    if (method == 'url') {
      final controller = TextEditingController();
      final formKey = GlobalKey<FormState>();
      final value = await showDialog<String>(context: context,
        builder: (ctx) => Directionality(textDirection: TextDirection.rtl, child: AlertDialog(
          title: const Text('إرفاق رابط الإثبات'),
          content: Form(key: formKey, child: TextFormField(
            controller: controller, keyboardType: TextInputType.url,
            decoration: const InputDecoration(labelText: 'رابط يبدأ بـ https://'),
            validator: (v) {
              final uri = Uri.tryParse(v?.trim() ?? '');
              return uri == null || uri.scheme != 'https' || uri.host.isEmpty
                  ? 'أدخل رابطاً صحيحاً وآمناً يبدأ بـ https://' : null;
            },
          )),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
            FilledButton(onPressed: () {
              if (formKey.currentState?.validate() != true) return;
              Navigator.pop(ctx, controller.text.trim());
            }, child: const Text('إرسال الإثبات')),
          ],
        )));
      controller.dispose();
      if (value != null) await _submitTask(taskId, proofReference: value);
      return;
    }
    if (method == 'image') {
      final user = Supabase.instance.client.auth.currentUser;
      if (user == null) return;
      final file = await ImagePicker().pickImage(
        source: ImageSource.gallery, imageQuality: 88, maxWidth: 2000, maxHeight: 2000,
      );
      if (file == null) return;
      final ext = _imageExtension(file);
      if (ext.isEmpty) {
        notice('الصيغ المسموحة للإثبات: JPG وPNG وWEBP.');
        return;
      }
      final bytes = await file.readAsBytes();
      if (bytes.length > 8 * 1024 * 1024) {
        notice('حجم صورة الإثبات يجب ألا يتجاوز 8 ميغابايت.');
        return;
      }
      final path = '${user.id}/${taskId}_${DateTime.now().millisecondsSinceEpoch}.$ext';
      try {
        await Supabase.instance.client.storage.from('task-proofs').uploadBinary(
          path, bytes, fileOptions: FileOptions(contentType: _imageMime(ext)),
        );
        final submitted = await _submitTask(taskId, proofReference: path);
        if (!submitted) {
          try { await Supabase.instance.client.storage.from('task-proofs').remove([path]); } catch (_) {}
        }
      } catch (_) {
        if (mounted) notice('تعذر رفع صورة الإثبات. حاول مرة أخرى.');
      }
      return;
    }
    await _submitTask(taskId);
  }

  Future<void> _checkRewardAdmin() async {
    if (Supabase.instance.client.auth.currentUser == null) return;
    try {
      await Supabase.instance.client.rpc('admin_list_topup_requests');
      if (mounted) setState(() => isRewardAdmin = true);
    } catch (_) { if (mounted) setState(() => isRewardAdmin = false); }
  }

  Future<void> _loadOfferProviderVisibility() async {
    try {
      final rows = await Supabase.instance.client
          .from('offer_provider_settings')
          .select('provider_key,is_enabled');
      final next = <String, bool>{};
      for (final raw in rows) {
        final row = Map<String, dynamic>.from(raw as Map);
        final key = row['provider_key']?.toString();
        if (key != null) next[key] = row['is_enabled'] == true;
      }
      if (!mounted) return;
      setState(() {
        offerProviderVisibility = {
          'offerwall': next['offerwall'] ?? true,
          'cpx_research': next['cpx_research'] ?? true,
          'cpalead': next['cpalead'] ?? true,
          'tplayad': next['tplayad'] ?? true,
        };
      });
    } catch (_) {
      // Keep existing cards visible if settings cannot be fetched.
    }
  }

  Future<void> _openOfferwall() async {
    if (_isRestricted('offers')) { notice(_restrictionReason('offers')); return; }
    if (Supabase.instance.client.auth.currentUser == null) {
      notice('سجّل الدخول أولاً لعرض المهام المتاحة.');
      return;
    }
    try {
      final response = await Supabase.instance.client.functions.invoke(
        'offerwall-gg-link',
        method: HttpMethod.post,
      );
      final data = response.data;
      final rawUrl = data is Map ? data['url']?.toString() ?? '' : '';
      final uri = Uri.tryParse(rawUrl);
      if (response.status != 200 || uri == null ||
          uri.scheme != 'https' || uri.host != 'offerwall.gg') {
        throw Exception('invalid_offerwall_link');
      }
      await Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => OfferwallWebViewPage(uri: uri),
      ));
      await _loadWallet();
    } on FunctionException {
      if (mounted) notice('تعذر فتح Offerwall.GG حالياً. حاول لاحقاً.');
    } catch (_) {
      if (mounted) notice('تعذر فتح Offerwall.GG حالياً. حاول لاحقاً.');
    }
  }

  Future<void> _openTplayad() async {
    if (_isRestricted('offers')) { notice(_restrictionReason('offers')); return; }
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

  Future<void> _openCpxResearch() async {
    if (_isRestricted('offers')) { notice(_restrictionReason('offers')); return; }
    if (Supabase.instance.client.auth.currentUser == null) {
      notice('يرجى تسجيل الدخول أولاً لعرض استبيانات CPX Research.');
      return;
    }
    await Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => const CpxResearchSurveysPage(),
    ));
    await _loadWallet();
  }

  Future<void> _openCpaLead() async {
    if (_isRestricted('offers')) { notice(_restrictionReason('offers')); return; }
    if (Supabase.instance.client.auth.currentUser == null) {
      notice('سجّل الدخول أولاً لعرض عروض CPAlead.');
      return;
    }
    await Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => const CpaLeadOffersPage(),
    ));
    await _loadWallet();
  }

  Future<void> _openTopUp() async {
    if (_isRestricted('topups')) { notice(_restrictionReason('topups')); return; }
    await Navigator.of(context).push(MaterialPageRoute(builder: (_) => const TopUpPage()));
    await _loadWallet();
  }
  Future<void> _openAdminTopUps() async {
    await Navigator.of(context).push(MaterialPageRoute(builder: (_) => const AdminTopUpsPage()));
    await _loadWallet();
  }

  void notice(String message) => ScaffoldMessenger.of(context)
      .showSnackBar(SnackBar(content: Text(message)));

  Future<void> _openSupportCenter() async {
    if (_isRestricted('support')) { notice(_restrictionReason('support')); return; }
    await Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SupportCenterPage()));
  }

  Future<void> _openRewardStore() async {
    if (_isRestricted('store')) { notice(_restrictionReason('store')); return; }
    await Navigator.of(context).push(MaterialPageRoute(builder: (_) => const RewardStorePage()));
    await _loadWallet();
  }

  Future<void> _loadUnreadNotificationCount() async {
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) {
      if (mounted) setState(() => unreadNotificationCount = 0);
      return;
    }
    try {
      final client = Supabase.instance.client;
      final personalRows = await client.from('app_notifications')
          .select('id').eq('user_id', user.id).isFilter('read_at', null);
      final broadcastRows = await client.from('app_notifications')
          .select('id').isFilter('user_id', null).isFilter('read_at', null);
      final receipts = await client.from('app_notification_reads')
          .select('notification_id').eq('user_id', user.id);
      final readIds = receipts.map((row) => row['notification_id'].toString()).toSet();
      final unreadBroadcastCount = broadcastRows
          .where((row) => !readIds.contains(row['id'].toString())).length;
      if (mounted && Supabase.instance.client.auth.currentUser?.id == user.id) {
        setState(() => unreadNotificationCount = personalRows.length + unreadBroadcastCount);
      }
    } catch (_) {}
  }

  Future<void> _openNotifications() async {
    await Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => const NotificationsPage(),
    ));
    await _loadUnreadNotificationCount();
  }

  Future<void> _refreshCurrentTab() async {
    switch (tab) {
      case 0:
        await Future.wait([_loadWallet(), _loadProfile(), _loadRestrictions(), _loadReferralStats(), _loadTasks()]);
        break;
      case 1:
        await Future.wait([_loadTasks(), _loadOfferProviderVisibility()]);
        break;
      case 2:
        await _loadWallet();
        break;
      case 3:
        await _refreshAccount();
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = Supabase.instance.client.auth.currentUser;
    if (user != null && _isRestricted('app')) return restrictedAppScreen();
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
          leading: tab == 0 ? null : IconButton(
            tooltip: 'رجوع إلى الخلف',
            icon: const Icon(Icons.arrow_back_rounded),
            onPressed: () => setState(() => tab = 0),
          ),
          title: Text(tab == 1 ? 'مهام يومية وتحديات' : 'Reward', style: const TextStyle(fontWeight: FontWeight.w800)),
          actions: [
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 8),
              child: IconButton(
                tooltip: 'الإشعارات',
                onPressed: _openNotifications,
                icon: Stack(clipBehavior: Clip.none, children: [
                  const Icon(Icons.notifications_none_rounded),
                  if (unreadNotificationCount > 0)
                    PositionedDirectional(end: -7, top: -5, child: Container(
                      constraints: const BoxConstraints(minWidth: 17, minHeight: 17),
                      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                      decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle),
                      alignment: Alignment.center,
                      child: Text(unreadNotificationCount > 99 ? '99+' : '$unreadNotificationCount',
                        style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w800)),
                    )),
                ]),
              ),
            ),
          ],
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
      Expanded(child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: (offerProviderVisibility['cpalead'] ?? true) && !_isRestricted('offers') ? _openCpaLead : null,
        child: taskCard(Icons.play_circle_fill, 'المهام', 'افتح عروض CPAlead واربح النقاط مباشرة'),
      )),
      const SizedBox(width: 12),
      Expanded(child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: (offerProviderVisibility['cpx_research'] ?? true) && !_isRestricted('offers') ? _openCpxResearch : null,
        child: taskCard(Icons.assignment, 'استطلاع رأي', 'اعرض الاستبيانات ومكافآتها مباشرة'),
      )),
    ]),
    const SizedBox(height: 12),
    Row(children: [
      Expanded(child: InkWell(onTap: _isRestricted('tasks') && _isRestricted('offers') ? null : () => setState(() => tab = 1),
        child: taskCard(Icons.emoji_events_rounded, 'مهام يومية وتحديات', _isRestricted('tasks') ? 'المهام مقيّدة حالياً' : 'أنجز التحديات واكتشف بقية العروض'))),
      const SizedBox(width: 12),
      Expanded(child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: _isRestricted('referrals') ? null : _inviteFriends,
        child: taskCard(Icons.people, 'ادع أصدقاءك', _isRestricted('referrals') ? 'الإحالات مقيّدة حالياً' : 'اربح مع أصدقائك'),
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
      onTap: _isRestricted('topups') ? null : _openTopUp,
    )),
    if (isRewardAdmin) Card(color: Colors.white, elevation: 0, child: ListTile(
      leading: const Icon(Icons.admin_panel_settings, color: brandBlue),
      title: const Text('إدارة طلبات التعبئة'),
      subtitle: const Text('مراجعة الطلبات وتأكيد تنفيذ التعبئة'),
      trailing: const Icon(Icons.chevron_left),
      onTap: _openAdminTopUps,
    )),

    Card(color: Colors.white, elevation: 0, child: ListTile(
      leading: const CircleAvatar(backgroundColor: Color(0xFFE7F2FF), child: Icon(Icons.storefront_outlined, color: brandBlue)),
      title: const Text('متجر النقاط', style: TextStyle(fontWeight: FontWeight.w800)),
      subtitle: const Text('استبدل نقاطك بمكافآت متاحة وتابع طلباتك'),
      trailing: const Icon(Icons.chevron_left_rounded), onTap: _isRestricted('store') ? null : _openRewardStore,
    )),
    Card(color: Colors.white, elevation: 0, child: ListTile(
      leading: const CircleAvatar(backgroundColor: Color(0xFFE7F2FF), child: Icon(Icons.support_agent_rounded, color: brandBlue)),
      title: const Text('الدعم والشكاوى', style: TextStyle(fontWeight: FontWeight.w800)),
      subtitle: const Text('أرسل استفساراً أو شكوى وتابع رد فريق الدعم'),
      trailing: const Icon(Icons.chevron_left_rounded), onTap: _openSupportCenter,
    )),
    const SizedBox(height: 18), const PrototypeNote(),
  ]);

  Widget tasks() => RefreshIndicator(
    onRefresh: _loadTasks,
    child: ListView(padding: const EdgeInsets.all(20), children: [
      const Text('مهام يومية وتحديات', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
      const SizedBox(height: 8),
      const Text('تابع التحديات اليومية والمهام المتاحة، أو انتقل إلى بقية عروض الربح.'),
      const SizedBox(height: 14),
      if (_isRestricted('offers')) _restrictionCard('offers'),
      if ((offerProviderVisibility['offerwall'] ?? true) && !_isRestricted('offers')) Card(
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
      if ((offerProviderVisibility['cpalead'] ?? true) && !_isRestricted('offers')) Card(
        color: Colors.white,
        elevation: 0,
        child: ListTile(
          leading: const CircleAvatar(
            backgroundColor: Color(0xFFE9F8EF),
            child: Icon(Icons.rocket_launch_rounded, color: Color(0xFF168A4A)),
          ),
          title: const Text('عروض CPAlead',
            style: TextStyle(fontWeight: FontWeight.w800)),
          subtitle: const Text('اكتشف عروض التطبيقات واكسب نقاطاً بعد تأكيد الإنجاز.'),
          trailing: const Icon(Icons.open_in_new_rounded),
          onTap: _openCpaLead,
        ),
      ),
      if ((offerProviderVisibility['cpx_research'] ?? true) && !_isRestricted('offers')) Card(
        color: Colors.white,
        elevation: 0,
        child: ListTile(
          leading: const CircleAvatar(
            backgroundColor: Color(0xFFE7F2FF),
            child: Icon(Icons.poll_rounded, color: brandBlue),
          ),
          title: const Text('استطلاعات CPX Research',
            style: TextStyle(fontWeight: FontWeight.w800)),
          subtitle: const Text('استكشف الاستبيانات المتاحة ومكافآتها.'),
          trailing: const Icon(Icons.open_in_new_rounded),
          onTap: _openCpxResearch,
        ),
      ),
      if ((offerProviderVisibility['tplayad'] ?? true) && !_isRestricted('offers')) Card(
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
      if (_isRestricted('tasks')) _restrictionCard('tasks')
      else if (tasksLoading && availableTasks.isEmpty)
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
          final config = task['task_config'] is Map
              ? Map<String, dynamic>.from(task['task_config'] as Map) : <String, dynamic>{};
          final conditionType = config['condition_type']?.toString() ?? '';
          final automaticProgress = const ['tasks','referrals','friend_tasks','daily'].contains(conditionType);
          final progressRow = taskProgressById[taskId] ?? <String, dynamic>{};
          final progressValue = (progressRow['progress'] as num?)?.toInt() ?? 0;
          final nextThreshold = (progressRow['next_threshold'] as num?)?.toInt();
          final firstTier = task['reward_tiers'] is List && (task['reward_tiers'] as List).isNotEmpty
              ? (task['reward_tiers'] as List).first : null;
          final configuredThreshold = (conditionType == 'referrals' || conditionType == 'friend_tasks')
              ? config['friend_count'] : config['threshold'];
          final fallbackThreshold = int.tryParse(configuredThreshold?.toString() ?? '') ??
              (firstTier is Map ? int.tryParse(firstTier['threshold']?.toString() ?? '') : null) ?? 1;
          final progressTarget = nextThreshold ?? fallbackThreshold;
          final earnedProgressPoints = (progressRow['earned_points'] as num?)?.toInt() ?? 0;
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
          final canClaim = isDaily && !automaticProgress && !pending && !approved;
          final canSubmitManual = conditionType == 'manual' && !pending && !approved;
          final statusText = automaticProgress
              ? (nextThreshold == null && progressValue >= fallbackThreshold
                  ? 'اكتملت مراحل التحدي' : 'التقدم يُحتسب تلقائياً')
              : pending
                  ? 'قيد التحقق'
                  : approved
                      ? (isDaily ? 'تم اليوم' : 'مكتملة')
                      : status == 'rejected'
                          ? 'مرفوضة — يمكنك المحاولة لاحقاً'
                          : 'متاحة';
          final typeText = conditionType == 'tasks' ? 'تحدي إكمال المهام' :
              conditionType == 'referrals' ? 'تحدي دعوة الأصدقاء' :
              conditionType == 'friend_tasks' ? 'تحدي إنجازات الأصدقاء' :
              conditionType == 'daily' ? 'تحدٍ يومي' :
              isDaily ? 'مهمة يومية' :
              type == 'video' ? 'مشاهدة إعلان' :
              type == 'survey' ? 'استطلاع' :
              type == 'offer' ? 'عرض' : 'تحدٍ';
          return Card(
            color: Colors.white,
            elevation: 0,
            margin: const EdgeInsets.only(bottom: 14),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18),
              side: BorderSide(color: pending ? Colors.orange.withOpacity(.25) : const Color(0xFFE9EEF5))),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  CircleAvatar(radius: 22, backgroundColor: const Color(0xFFEAF2FF),
                    child: Icon(isDaily ? Icons.calendar_today_rounded : type == 'survey' ? Icons.poll_rounded : type == 'video' ? Icons.play_circle_outline_rounded : Icons.task_alt_rounded,
                      color: brandBlue)),
                  const SizedBox(width: 11),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(task['title_ar']?.toString() ?? 'مهمة',
                      style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
                    const SizedBox(height: 5),
                    Text(typeText, style: const TextStyle(fontSize: 12, color: Colors.black54)),
                  ])),
                  Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                    decoration: BoxDecoration(color: const Color(0xFFEAF8EF), borderRadius: BorderRadius.circular(12)),
                    child: Text('+ ${task['reward_points']} نقطة',
                      style: const TextStyle(color: Color(0xFF168A4A), fontWeight: FontWeight.w900, fontSize: 12))),
                ]),
                const SizedBox(height: 12),
                Text(task['description_ar']?.toString() ?? typeText,
                  style: const TextStyle(color: Color(0xFF5F6B7A), height: 1.45)),
                if (conditionType == 'manual' && (config['proof_instructions']?.toString() ?? '').trim().isNotEmpty) ...[
                  const SizedBox(height: 7),
                  Text(config['proof_instructions'].toString(),
                    style: const TextStyle(color: Color(0xFF8A6826), fontSize: 12, height: 1.4)),
                ],
                if (automaticProgress) ...[
                  const SizedBox(height: 12),
                  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                    const Text('تقدمك في التحدي', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800)),
                    Text('$progressValue / ${progressTarget > 0 ? progressTarget : 1}',
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: brandBlue)),
                  ]),
                  const SizedBox(height: 7),
                  ClipRRect(borderRadius: BorderRadius.circular(20), child: LinearProgressIndicator(
                    minHeight: 8,
                    value: progressTarget > 0 ? (progressValue / progressTarget).clamp(0.0, 1.0) : 0,
                    backgroundColor: const Color(0xFFE9EEF5),
                    color: const Color(0xFFC6A45A),
                  )),
                  if (task['reward_tiers'] is List && (task['reward_tiers'] as List).isNotEmpty) ...[
                    const SizedBox(height: 9),
                    Wrap(spacing: 7, runSpacing: 7, children: (task['reward_tiers'] as List)
                      .whereType<Map>().map((tier) => Container(
                        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
                        decoration: BoxDecoration(color: const Color(0xFFFFF8E8),
                          borderRadius: BorderRadius.circular(9),
                          border: Border.all(color: const Color(0xFFEEDDB7))),
                        child: Text('عند ${tier['threshold']} إنجاز • ${tier['points']} نقطة',
                          style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w800,
                            color: Color(0xFF8A6826))),
                      )).toList()),
                  ],
                  if (earnedProgressPoints > 0) ...[
                    const SizedBox(height: 6),
                    Text('مكافآت المراحل المستلمة: $earnedProgressPoints نقطة',
                      style: const TextStyle(color: Color(0xFF168A4A), fontSize: 12, fontWeight: FontWeight.w800)),
                  ],
                ],
                const SizedBox(height: 12),
                Container(padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
                  decoration: BoxDecoration(color: pending ? const Color(0xFFFFF5E5) : approved ? const Color(0xFFEAF8EF) : const Color(0xFFF2F5F9),
                    borderRadius: BorderRadius.circular(10)),
                  child: Row(children: [
                    Icon(pending ? Icons.hourglass_top_rounded : approved ? Icons.check_circle_outline_rounded : Icons.radio_button_unchecked_rounded,
                      size: 16, color: pending ? Colors.orange : approved ? Colors.green : Colors.blueGrey),
                    const SizedBox(width: 7),
                    Text(statusText, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800,
                      color: pending ? Colors.orange.shade800 : approved ? Colors.green.shade800 : Colors.blueGrey)),
                  ])),
                const SizedBox(height: 12),
                if (automaticProgress)
                  OutlinedButton.icon(
                    onPressed: null,
                    icon: Icon(Icons.auto_awesome_rounded),
                    label: Text('يتم احتساب التقدم والمكافأة تلقائياً'),
                  )
                else if (canSubmitManual)
                  FilledButton.icon(
                    onPressed: taskSubmitting ? null : () => _submitManualTask(taskId, config),
                    icon: const Icon(Icons.upload_file_rounded),
                    label: Text(config['proof_method'] == 'image' ? 'رفع صورة الإثبات' :
                      config['proof_method'] == 'url' ? 'إرسال رابط الإثبات' : 'إرسال للمراجعة'),
                  )
                else if (canClaim)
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
        child: ListTile(
          leading: Icon(
            e.amount < 0 ? Icons.remove_circle_outline_rounded : Icons.add_circle_outline_rounded,
            color: e.amount < 0 ? Colors.red : Colors.green,
          ),
          title: Text(e.label),
          subtitle: Text('${e.date.day}/${e.date.month}/${e.date.year}'),
          trailing: Text(
            '${e.amount > 0 ? '+' : ''}${e.amount}',
            style: TextStyle(fontWeight: FontWeight.w900, color: e.amount < 0 ? Colors.red : Colors.green),
          ),
        ))),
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
          await auth.signOut();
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
        setState(() { tab = 0; });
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
              Stack(clipBehavior: Clip.none, children: [
                CircleAvatar(
                  radius: 31,
                  backgroundColor: Colors.white.withOpacity(0.16),
                  backgroundImage: (profileData['avatar_url']?.toString().isNotEmpty ?? false)
                      ? NetworkImage(profileData['avatar_url'].toString()) : null,
                  child: (profileData['avatar_url']?.toString().isNotEmpty ?? false)
                      ? null : const Icon(Icons.person_rounded, color: Colors.white, size: 32),
                ),
                Positioned(bottom: -8, right: -9, child: IconButton(
                  tooltip: 'تغيير الصورة الشخصية',
                  onPressed: profileMediaBusy ? null : _pickAndUploadAvatar,
                  icon: const Icon(Icons.add_a_photo_rounded, color: Colors.white, size: 18),
                )),
              ]),
              const SizedBox(width: 14),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(fullName.isEmpty ? 'مرحباً بك في Reward' : fullName,
                  style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w900)),
                const SizedBox(height: 4),
                Text(user.email ?? 'لا يوجد بريد إلكتروني',
                  style: const TextStyle(color: Colors.white70, fontSize: 12)),
                const SizedBox(height: 4),
                Row(children: [
                  Flexible(child: Text('@${profileData['username'] ?? 'user'}  •  ${profileData['public_id'] ?? '—'}',
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Color(0xFFFFD98A), fontSize: 12, fontWeight: FontWeight.w800))),
                  IconButton(
                    tooltip: 'نسخ المعرف العام',
                    visualDensity: VisualDensity.compact,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(minWidth: 30, minHeight: 30),
                    onPressed: () async {
                      final publicId = profileData['public_id']?.toString() ?? '';
                      if (publicId.isEmpty) return;
                      await Clipboard.setData(ClipboardData(text: publicId));
                      if (mounted) notice('تم نسخ المعرف العام.');
                    },
                    icon: const Icon(Icons.copy_rounded, color: Color(0xFFFFD98A), size: 15),
                  ),
                  if (identityVerificationStatus == 'approved') ...[
                    const SizedBox(width: 5),
                    const Icon(Icons.verified_rounded, color: Color(0xFF75E0A1), size: 17),
                  ],
                ]),
              ])),
              const Icon(Icons.verified_user_outlined, color: Color(0xFF8CE7FF)),
            ]),
          ),
          const SizedBox(height: 14),
          Card(
            color: Colors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
            child: ListTile(
              leading: Icon(
                identityVerificationStatus == 'approved' ? Icons.verified_rounded : Icons.badge_outlined,
                color: identityVerificationStatus == 'approved' ? Colors.green : brandBlue,
              ),
              title: Text(identityVerificationStatus == 'approved'
                  ? 'الحساب موثّق' : 'توثيق الهوية (اختياري)',
                style: const TextStyle(fontWeight: FontWeight.w800)),
              subtitle: Text(
                identityVerificationStatus == 'approved' ? 'تمت مراجعة هويتك واعتمادها. سيتم حذف الصور بعد 90 يوماً من قرار المراجعة.' :
                identityVerificationStatus == 'pending' ? 'طلبك قيد المراجعة اليدوية.' :
                identityVerificationStatus == 'rejected'
                    ? 'تم رفض الطلب: ${identityReviewReason ?? 'راجع الإدارة لمزيد من التفاصيل.'} سيتم حذف الصور بعد 90 يوماً من قرار المراجعة.'
                    : 'أرسل صورة الوجه الأمامي والخلفي لبطاقة الهوية للمراجعة. الصور خاصة وتُحذف تلقائياً بعد 90 يوماً من قرار المراجعة.',
              ),
              trailing: identityVerificationStatus == 'pending' || identityVerificationStatus == 'approved'
                  ? const Icon(Icons.lock_clock_rounded, color: Colors.black45)
                  : profileMediaBusy ? const SizedBox(width: 22,height: 22,child: CircularProgressIndicator(strokeWidth: 2))
                  : IconButton(icon: const Icon(Icons.upload_file_rounded),
                      onPressed: _submitIdentityVerification),
            ),
          ),
          if (activeRestrictions.isNotEmpty) ...[
            const SizedBox(height: 12),
            const Text('حالة الخدمات', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900)),
            const SizedBox(height: 6),
            ...activeRestrictions.keys.map((key) => _restrictionCard(key)),
          ],
          if (profileData['avatar_path'] != null)
            Align(alignment: Alignment.centerLeft, child: TextButton.icon(
              onPressed: profileMediaBusy ? null : _deleteAvatar,
              icon: const Icon(Icons.delete_outline_rounded, size: 18),
              label: const Text('حذف الصورة الشخصية'),
            )),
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



class OfferwallOffersPage extends StatefulWidget {
  const OfferwallOffersPage({super.key});
  @override
  State<OfferwallOffersPage> createState() => _OfferwallOffersPageState();
}

class _OfferwallOffersPageState extends State<OfferwallOffersPage> {
  List<Map<String, dynamic>> offers = [];
  bool loading = true;
  String? error;
  Timer? refreshTimer;

  @override
  void initState() {
    super.initState();
    loadOffers();
    refreshTimer = Timer.periodic(const Duration(seconds: 120), (_) => loadOffers());
  }

  @override
  void dispose() {
    refreshTimer?.cancel();
    super.dispose();
  }

  Future<void> loadOffers() async {
    if (loading && offers.isNotEmpty) return;
    if (mounted) setState(() { loading = true; error = null; });
    try {
      final response = await Supabase.instance.client.functions.invoke(
        'offerwall-gg-offers',
        method: HttpMethod.post,
      );
      final data = response.data;
      if (response.status != 200 || data is! Map || data['status'] != 'success') {
        final reason = data is Map ? data['error']?.toString() : null;
        throw Exception(reason ?? 'تعذر تحميل العروض');
      }
      final raw = data['offers'];
      final next = raw is List
          ? raw.whereType<Map>().map((item) => Map<String, dynamic>.from(item)).toList()
          : <Map<String, dynamic>>[];
      if (!mounted) return;
      setState(() { offers = next; loading = false; error = null; });
    } on FunctionException catch (e) {
      if (!mounted) return;
      final details = e.details;
      setState(() {
        loading = false;
        error = details is Map && details['error'] == 'client_ip_unavailable'
            ? 'تعذر تحديد اتصال الإنترنت الخاص بجهازك. أعد المحاولة بعد لحظات.'
            : 'تعذر جلب العروض حالياً. حاول لاحقاً.';
      });
    } catch (_) {
      if (!mounted) return;
      setState(() { loading = false; error = 'تعذر تحميل العروض. تحقق من اتصال الإنترنت وحاول لاحقاً.'; });
    }
  }

  Future<void> openOffer(Map<String, dynamic> offer) async {
    final raw = offer['click_url']?.toString() ?? '';
    final uri = Uri.tryParse(raw);
    if (uri == null || uri.scheme != 'https' || uri.host != 'offerwall.gg') {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('رابط العرض غير صالح.')),
      );
      return;
    }
    await Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => OfferwallWebViewPage(uri: uri),
    ));
    if (mounted) await loadOffers();
  }

  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: TextDirection.rtl,
    child: Scaffold(
      appBar: AppBar(title: const Text('عروض متنوعة')),
      body: loading && offers.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : error != null && offers.isEmpty
              ? ListView(children: [
                  const SizedBox(height: 90),
                  const Icon(Icons.cloud_off_rounded, size: 48, color: Colors.blueGrey),
                  const SizedBox(height: 12),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 28),
                    child: Text(error!, textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.black54)),
                  ),
                ])
              : offers.isEmpty
                  ? ListView(children: const [
                      SizedBox(height: 90),
                      Icon(Icons.local_offer_outlined, size: 52, color: brandBlue),
                      SizedBox(height: 12),
                      Center(child: Text('لا توجد عروض متاحة الآن',
                        style: TextStyle(fontWeight: FontWeight.w800))),
                      SizedBox(height: 6),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 28),
                        child: Text('تتغير العروض حسب بلدك وجهازك. سنبحث عن عروض جديدة تلقائياً.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.black54)),
                      ),
                    ])
                  : ListView(
                      padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
                      children: [
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: const Color(0xFFEAF7EF),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Row(children: [
                            Icon(Icons.verified_outlined, color: Color(0xFF168A4A)),
                            SizedBox(width: 9),
                            Expanded(child: Text(
                              'المكافأة المعروضة هي حصتك الصافية 30%، وتضاف بعد تأكيد إتمام العرض.',
                              style: TextStyle(fontSize: 12, height: 1.4),
                            )),
                          ]),
                        ),
                        const SizedBox(height: 12),
                        ...offers.map((offer) {
                          final variable = offer['reward_is_variable'] == true;
                          final reward = (offer['reward_points'] as num?)?.round() ?? 0;
                          final description = offer['description']?.toString() ?? '';
                          final requirements = offer['requirements']?.toString() ?? '';
                          final devices = (offer['devices'] as List?)?.map((e) => e.toString()).join('، ') ?? '';
                          final categories = (offer['categories'] as List?)?.map((e) => e.toString()).join('، ') ?? '';
                          return Card(
                            color: Colors.white,
                            elevation: 0,
                            margin: const EdgeInsets.only(bottom: 10),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                              side: const BorderSide(color: Color(0xFFE8EDF4)),
                            ),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(16),
                              onTap: () => openOffer(offer),
                              child: Padding(
                                padding: const EdgeInsets.all(15),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.stretch,
                                  children: [
                                    Row(children: [
                                      const CircleAvatar(
                                        backgroundColor: Color(0xFFEAF3FF),
                                        child: Icon(Icons.local_offer_outlined, color: brandBlue),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(child: Text(
                                        offer['name']?.toString() ?? 'عرض',
                                        style: const TextStyle(fontWeight: FontWeight.w900),
                                      )),
                                      if (offer['featured'] == true) const Chip(
                                        label: Text('مميز', style: TextStyle(fontSize: 10)),
                                        visualDensity: VisualDensity.compact,
                                      ),
                                    ]),
                                    if (description.isNotEmpty) ...[
                                      const SizedBox(height: 9),
                                      Text(description,
                                        style: const TextStyle(color: Colors.black54, height: 1.35)),
                                    ],
                                    if (requirements.isNotEmpty) ...[
                                      const SizedBox(height: 8),
                                      Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                        const Icon(Icons.task_alt_rounded, size: 17, color: brandBlue),
                                        const SizedBox(width: 7),
                                        Expanded(child: Text(requirements,
                                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600))),
                                      ]),
                                    ],
                                    const SizedBox(height: 13),
                                    Row(children: [
                                      Expanded(child: _offerwallMetric(
                                        Icons.stars_rounded,
                                        (variable ? 'حتى ' : '') + reward.toString() + ' نقطة',
                                        'مكافأتك الصافية')),
                                      Expanded(child: _offerwallMetric(
                                        Icons.devices_rounded, devices.isEmpty ? 'متعدد' : devices, 'الأجهزة')),
                                      Expanded(child: _offerwallMetric(
                                        Icons.category_outlined, categories.isEmpty ? 'متنوع' : categories, 'التصنيف')),
                                    ]),
                                    const SizedBox(height: 13),
                                    SizedBox(
                                      height: 43,
                                      child: FilledButton(
                                        onPressed: () => openOffer(offer),
                                        child: const Text('ابدأ العرض'),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        }),
                        if (loading) const Padding(
                          padding: EdgeInsets.all(12),
                          child: Center(child: LinearProgressIndicator()),
                        ),
                        if (error != null) Padding(
                          padding: const EdgeInsets.all(8),
                          child: Text(error!, textAlign: TextAlign.center,
                            style: const TextStyle(color: Colors.black54, fontSize: 12)),
                        ),
                        const SizedBox(height: 8),
                        const Text('يتم تحديث قائمة العروض تلقائياً كل دقيقتين.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.black45, fontSize: 11)),
                      ],
                    ),
    ),
  );

  Widget _offerwallMetric(IconData icon, String value, String label) => Column(
    children: [
      Icon(icon, size: 18, color: brandBlue),
      const SizedBox(height: 4),
      Text(value, textAlign: TextAlign.center,
        style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 13)),
      Text(label, style: const TextStyle(color: Colors.black54, fontSize: 10)),
    ],
  );
}

class CpaLeadOffersPage extends StatefulWidget {
  const CpaLeadOffersPage({super.key});
  @override
  State<CpaLeadOffersPage> createState() => _CpaLeadOffersPageState();
}

class _CpaLeadOffersPageState extends State<CpaLeadOffersPage> {
  List<Map<String, dynamic>> offers = [];
  bool loading = true;
  String? error;
  Timer? refreshTimer;

  @override
  void initState() {
    super.initState();
    loadOffers();
    refreshTimer = Timer.periodic(const Duration(seconds: 120), (_) => loadOffers());
  }

  @override
  void dispose() {
    refreshTimer?.cancel();
    super.dispose();
  }

  Future<void> loadOffers() async {
    if (loading && offers.isNotEmpty) return;
    if (mounted) setState(() { loading = true; error = null; });
    try {
      final response = await Supabase.instance.client.functions.invoke(
        'cpalead-offers',
        method: HttpMethod.post,
      );
      final data = response.data;
      if (response.status != 200 || data is! Map || data['status'] != 'success') {
        final reason = data is Map ? data['error']?.toString() : null;
        throw Exception(reason ?? 'تعذر تحميل العروض');
      }
      final raw = data['offers'];
      final next = raw is List
          ? raw.whereType<Map>().map((item) => Map<String, dynamic>.from(item)).toList()
          : <Map<String, dynamic>>[];
      if (!mounted) return;
      setState(() { offers = next; loading = false; error = null; });
    } catch (_) {
      if (!mounted) return;
      setState(() { loading = false; error = 'تعذر جلب عروض CPAlead حالياً. حاول لاحقاً.'; });
    }
  }

  Future<void> openOffer(Map<String, dynamic> offer) async {
    final raw = offer['link']?.toString() ?? '';
    final uri = Uri.tryParse(raw);
    if (uri == null || uri.scheme != 'https' || uri.host.isEmpty || uri.userInfo.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('رابط العرض غير صالح.')),
      );
      return;
    }
    await Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => OfferwallWebViewPage(uri: uri),
    ));
    if (mounted) await loadOffers();
  }

  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: TextDirection.rtl,
    child: Scaffold(
      appBar: AppBar(title: const Text('عروض CPAlead')),
      body: loading && offers.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : error != null && offers.isEmpty
              ? ListView(children: [
                  const SizedBox(height: 90),
                  const Icon(Icons.cloud_off_rounded, size: 48, color: Colors.blueGrey),
                  const SizedBox(height: 12),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 28),
                    child: Text(error!, textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.black54)),
                  ),
                ])
              : offers.isEmpty
                  ? ListView(children: const [
                      SizedBox(height: 90),
                      Icon(Icons.local_offer_outlined, size: 52, color: brandBlue),
                      SizedBox(height: 12),
                      Center(child: Text('لا توجد عروض متاحة الآن',
                        style: TextStyle(fontWeight: FontWeight.w800))),
                      SizedBox(height: 6),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 28),
                        child: Text('تتغير العروض حسب بلدك ونوع جهازك. سنبحث عن عروض جديدة تلقائياً.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.black54)),
                      ),
                    ])
                  : ListView(
                      padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
                      children: [
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: const Color(0xFFEAF7EF),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Row(children: [
                            Icon(Icons.verified_outlined, color: Color(0xFF168A4A)),
                            SizedBox(width: 9),
                            Expanded(child: Text(
                              'المكافأة المعروضة هي حصتك الصافية فقط، وتضاف بعد تأكيد CPAlead لإتمام العرض.',
                              style: TextStyle(fontSize: 12, height: 1.4),
                            )),
                          ]),
                        ),
                        const SizedBox(height: 12),
                        ...offers.map((offer) {
                          final events = (offer['events'] as List?)
                              ?.whereType<Map>()
                              .map((e) => Map<String, dynamic>.from(e))
                              .toList() ?? <Map<String, dynamic>>[];
                          final eventTotal = events.fold<int>(0, (sum, e) =>
                              sum + ((e['reward_points'] as num?)?.round() ?? 0));
                          final reward = eventTotal > 0
                              ? eventTotal
                              : ((offer['reward_points'] as num?)?.round() ?? 0);
                          final conversion = offer['conversion']?.toString() ?? '';
                          final description = offer['description']?.toString() ?? '';
                          final device = offer['device']?.toString() ?? '';
                          final payoutType = offer['payout_type']?.toString() ?? '';
                          return Card(
                            color: Colors.white,
                            elevation: 0,
                            margin: const EdgeInsets.only(bottom: 10),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                              side: const BorderSide(color: Color(0xFFE8EDF4)),
                            ),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(16),
                              onTap: () => openOffer(offer),
                              child: Padding(
                                padding: const EdgeInsets.all(15),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.stretch,
                                  children: [
                                    Row(children: [
                                      const CircleAvatar(
                                        backgroundColor: Color(0xFFE9F8EF),
                                        child: Icon(Icons.rocket_launch_rounded,
                                            color: Color(0xFF168A4A)),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(child: Text(
                                        offer['title']?.toString() ?? 'عرض CPAlead',
                                        style: const TextStyle(fontWeight: FontWeight.w900),
                                      )),
                                      if (payoutType.isNotEmpty) Chip(
                                        label: Text(payoutType,
                                            style: const TextStyle(fontSize: 10)),
                                        visualDensity: VisualDensity.compact,
                                      ),
                                    ]),
                                    if (description.isNotEmpty) ...[
                                      const SizedBox(height: 9),
                                      Text(description,
                                        style: const TextStyle(color: Colors.black54, height: 1.35)),
                                    ],
                                    if (conversion.isNotEmpty) ...[
                                      const SizedBox(height: 8),
                                      Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                        const Icon(Icons.task_alt_rounded, size: 17, color: brandBlue),
                                        const SizedBox(width: 7),
                                        Expanded(child: Text(conversion,
                                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600))),
                                      ]),
                                    ],
                                    const SizedBox(height: 13),
                                    Row(children: [
                                      Expanded(child: _offerMetric(
                                        Icons.stars_rounded, '$reward نقطة', 'مكافأتك الصافية')),
                                      Expanded(child: _offerMetric(
                                        Icons.devices_rounded, device.isEmpty ? 'متعدد' : device, 'الأجهزة')),
                                      Expanded(child: _offerMetric(
                                        Icons.flag_outlined,
                                        (offer['countries'] as List?)?.length.toString() ?? 'متاح',
                                        'الدول')),
                                    ]),
                                    if (events.isNotEmpty) ...[
                                      const SizedBox(height: 12),
                                      const Text('مكافآت مراحل العرض',
                                        style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12)),
                                      const SizedBox(height: 6),
                                      ...events.map((event) => Padding(
                                        padding: const EdgeInsets.only(bottom: 5),
                                        child: Row(children: [
                                          Expanded(child: Text(
                                            event['name']?.toString() ?? 'إنجاز',
                                            style: const TextStyle(fontSize: 12))),
                                          Text(((event['reward_points'] as num?)?.round() ?? 0).toString() + ' نقطة',
                                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800)),
                                        ]),
                                      )),
                                    ],
                                    const SizedBox(height: 13),
                                    SizedBox(
                                      height: 43,
                                      child: FilledButton(
                                        onPressed: () => openOffer(offer),
                                        child: const Text('ابدأ العرض'),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        }),
                        if (loading) const Padding(
                          padding: EdgeInsets.all(12),
                          child: Center(child: LinearProgressIndicator()),
                        ),
                        if (error != null) Padding(
                          padding: const EdgeInsets.all(8),
                          child: Text(error!, textAlign: TextAlign.center,
                            style: const TextStyle(color: Colors.black54, fontSize: 12)),
                        ),
                        const SizedBox(height: 8),
                        const Text('يتم تحديث قائمة العروض تلقائياً كل دقيقتين.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.black45, fontSize: 11)),
                      ],
                    ),
    ),
  );

  Widget _offerMetric(IconData icon, String value, String label) => Column(
    children: [
      Icon(icon, size: 18, color: brandBlue),
      const SizedBox(height: 4),
      Text(value, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 13)),
      Text(label, style: const TextStyle(color: Colors.black54, fontSize: 10)),
    ],
  );
}

class CpxResearchSurveysPage extends StatefulWidget {
  const CpxResearchSurveysPage({super.key});
  @override
  State<CpxResearchSurveysPage> createState() => _CpxResearchSurveysPageState();
}

class _CpxResearchSurveysPageState extends State<CpxResearchSurveysPage> {
  List<Map<String, dynamic>> surveys = [];
  bool loading = true;
  String? error;
  Timer? refreshTimer;

  @override
  void initState() {
    super.initState();
    loadSurveys();
    refreshTimer = Timer.periodic(const Duration(seconds: 120), (_) => loadSurveys());
  }

  @override
  void dispose() {
    refreshTimer?.cancel();
    super.dispose();
  }

  Future<void> loadSurveys() async {
    if (loading && surveys.isNotEmpty) return;
    if (mounted) setState(() { loading = true; error = null; });
    try {
      final response = await Supabase.instance.client.functions.invoke(
        'cpx-research-surveys',
        method: HttpMethod.post,
      );
      final data = response.data;
      if (response.status != 200 || data is! Map || data['status'] != 'success') {
        final reason = data is Map ? data['error']?.toString() : null;
        throw Exception(reason ?? 'تعذر تحميل الاستبيانات');
      }
      final raw = data['surveys'];
      final next = raw is List
          ? raw.whereType<Map>().map((item) => Map<String, dynamic>.from(item)).toList()
          : <Map<String, dynamic>>[];
      if (!mounted) return;
      setState(() {
        surveys = next;
        loading = false;
        error = null;
      });
    } on FunctionException catch (e) {
      if (!mounted) return;
      setState(() {
        loading = false;
        error = e.details is Map && e.details['error'] == 'client_ip_unavailable'
            ? 'تعذر تحديد اتصالك الحالي. أعد فتح الصفحة بعد لحظات.'
            : 'تعذر جلب الاستبيانات حالياً. حاول لاحقاً.';
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        loading = false;
        error = 'تعذر تحميل الاستبيانات. تحقق من اتصال الإنترنت وحاول لاحقاً.';
      });
    }
  }

  Future<void> openSurvey(Map<String, dynamic> survey) async {
    final raw = survey['href']?.toString() ?? '';
    final uri = Uri.tryParse(raw);
    if (uri == null || uri.scheme != 'https' ||
        !(uri.host == 'cpx-research.com' || uri.host.endsWith('.cpx-research.com'))) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('رابط الاستبيان غير صالح.')),
      );
      return;
    }
    await Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => OfferwallWebViewPage(uri: uri),
    ));
    if (mounted) await loadSurveys();
  }

  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: TextDirection.rtl,
    child: Scaffold(
      appBar: AppBar(
        title: const Text('استبيانات CPX Research'),
      ),
      body: loading && surveys.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : error != null && surveys.isEmpty
              ? ListView(children: [
                  const SizedBox(height: 90),
                  const Icon(Icons.cloud_off_rounded, size: 48, color: Colors.blueGrey),
                  const SizedBox(height: 12),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 28),
                    child: Text(error!, textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.black54)),
                  ),
                ])
              : surveys.isEmpty
                  ? ListView(children: const [
                      SizedBox(height: 90),
                      Icon(Icons.assignment_outlined, size: 52, color: brandBlue),
                      SizedBox(height: 12),
                      Center(child: Text('لا توجد استبيانات متاحة الآن',
                        style: TextStyle(fontWeight: FontWeight.w800))),
                      SizedBox(height: 6),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 28),
                        child: Text('تتغير الاستبيانات حسب بلدك وملفك الشخصي. سنبحث عن استبيانات جديدة تلقائياً.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.black54)),
                      ),
                    ])
                  : ListView(
                      padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
                      children: [
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: const Color(0xFFEAF3FF),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Row(children: [
                            Icon(Icons.info_outline_rounded, color: brandBlue),
                            SizedBox(width: 9),
                            Expanded(child: Text(
                              'اختر استبياناً مناسباً. قد تتغير الأهلية بعد الإجابة عن أسئلة التأهيل.',
                              style: TextStyle(fontSize: 12, height: 1.4),
                            )),
                          ]),
                        ),
                        const SizedBox(height: 12),
                        ...surveys.map((survey) {
                          final payout = (survey['payout'] as num?)?.round() ?? 0;
                          final minutes = (survey['loi'] as num?)?.round() ?? 0;
                          final quality = (survey['quality_score'] as num?)?.toDouble() ?? 0;
                          final top = survey['top'] == true;
                          final webcam = survey['webcam'] == true;
                          return Card(
                            color: Colors.white,
                            elevation: 0,
                            margin: const EdgeInsets.only(bottom: 10),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                              side: const BorderSide(color: Color(0xFFE8EDF4)),
                            ),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(16),
                              onTap: () => openSurvey(survey),
                              child: Padding(
                                padding: const EdgeInsets.all(15),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.stretch,
                                  children: [
                                    Row(children: [
                                      const CircleAvatar(
                                        backgroundColor: Color(0xFFEAF3FF),
                                        child: Icon(Icons.poll_rounded, color: brandBlue),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(child: Text(
                                        'استبيان رقم ${survey['id']}',
                                        style: const TextStyle(fontWeight: FontWeight.w900),
                                      )),
                                      if (top) const Chip(
                                        label: Text('مميز', style: TextStyle(fontSize: 10)),
                                        visualDensity: VisualDensity.compact,
                                      ),
                                    ]),
                                    const SizedBox(height: 13),
                                    Row(children: [
                                      Expanded(child: _surveyMetric(Icons.stars_rounded,
                                        '$payout نقطة', 'مكافأتك الصافية')),
                                      Expanded(child: _surveyMetric(Icons.schedule_rounded,
                                        '$minutes دقائق', 'المدة')),
                                      Expanded(child: _surveyMetric(Icons.thumb_up_alt_outlined,
                                        quality > 0 ? quality.toStringAsFixed(1) : '—', 'الجودة')),
                                    ]),
                                    if (webcam) ...[
                                      const SizedBox(height: 9),
                                      const Text('قد يتطلب هذا الاستبيان استخدام الكاميرا.',
                                        style: TextStyle(fontSize: 11, color: Colors.deepOrange)),
                                    ],
                                    const SizedBox(height: 13),
                                    SizedBox(
                                      height: 43,
                                      child: FilledButton(
                                        onPressed: () => openSurvey(survey),
                                        child: const Text('ابدأ الاستبيان'),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        }),
                        if (loading) const Padding(
                          padding: EdgeInsets.all(12),
                          child: Center(child: LinearProgressIndicator()),
                        ),
                        if (error != null) Padding(
                          padding: const EdgeInsets.all(8),
                          child: Text(error!, textAlign: TextAlign.center,
                            style: const TextStyle(color: Colors.black54, fontSize: 12)),
                        ),
                        const SizedBox(height: 8),
                        const Text('يتم تحديث قائمة الاستبيانات تلقائياً كل دقيقتين.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.black45, fontSize: 11)),
                      ],
                    ),
    ),
  );

  Widget _surveyMetric(IconData icon, String value, String label) => Column(
    children: [
      Icon(icon, size: 18, color: brandBlue),
      const SizedBox(height: 4),
      Text(value, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 13)),
      Text(label, style: const TextStyle(color: Colors.black54, fontSize: 10)),
    ],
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
    appBar:AppBar(title:const Text('إدارة طلبات التعبئة')),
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


class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key});
  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  List<Map<String, dynamic>> notifications = [];
  bool loading = false;
  String? error;
  Timer? _refreshTimer;

  @override
  void initState() {
    super.initState();
    refresh();
    _refreshTimer = Timer.periodic(const Duration(seconds: 30), (_) => refresh());
  }

  @override
  void dispose() { _refreshTimer?.cancel(); super.dispose(); }

  Future<void> refresh() async {
    if (loading) return;
    setState(() { loading = true; error = null; });
    try {
      final client = Supabase.instance.client;
      final rows = await client.from('app_notifications')
          .select('id,user_id,title,body,created_at,read_at')
          .order('created_at', ascending: false)
          .limit(50);
      if (!mounted) return;
      final user = client.auth.currentUser;
      if (user != null) {
        final broadcastIds = rows.where((row) => row['user_id'] == null)
            .map((row) => row['id'].toString()).toList();
        final receipts = broadcastIds.isEmpty ? <dynamic>[] : await client
            .from('app_notification_reads').select('notification_id,read_at')
            .eq('user_id', user.id).inFilter('notification_id', broadcastIds);
        final receiptById = <String, String>{
          for (final receipt in receipts)
            receipt['notification_id'].toString(): receipt['read_at'].toString(),
        };
        final now = DateTime.now().toUtc().toIso8601String();
        final personalUnread = rows.where((row) =>
            row['user_id'] == user.id && row['read_at'] == null).toList();
        if (personalUnread.isNotEmpty) {
          await client.from('app_notifications').update({'read_at': now})
              .eq('user_id', user.id).isFilter('read_at', null);
        }
        final broadcastUnread = rows.where((row) =>
            row['user_id'] == null && row['read_at'] == null &&
            !receiptById.containsKey(row['id'].toString())).toList();
        if (broadcastUnread.isNotEmpty) {
          await client.from('app_notification_reads').insert(
            broadcastUnread.map((row) => {
              'notification_id': row['id'],
              'user_id': user.id,
              'read_at': now,
            }).toList(),
          );
        }
        for (final row in rows) {
          if (row['user_id'] == user.id && row['read_at'] == null) {
            row['read_at'] = now;
          } else if (row['user_id'] == null && row['read_at'] == null) {
            row['read_at'] = receiptById[row['id'].toString()] ?? now;
          }
        }
      }
      if (!mounted) return;
      setState(() {
        notifications = rows.map((row) => Map<String, dynamic>.from(row as Map)).toList();
      });
    } catch (_) {
      if (mounted) setState(() => error = 'تعذر تحميل الإشعارات. تحقق من اتصال الإنترنت وحاول مجدداً.');
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> markAsRead(Map<String, dynamic> item) async {
    if (item['read_at'] != null) return;
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) return;
    try {
      final now = DateTime.now().toUtc().toIso8601String();
      if (item['user_id'] == null) {
        await Supabase.instance.client.from('app_notification_reads').insert({
          'notification_id': item['id'],
          'user_id': user.id,
          'read_at': now,
        });
      } else if (item['user_id'] == user.id) {
        await Supabase.instance.client.from('app_notifications')
            .update({'read_at': now})
            .eq('id', item['id'])
            .eq('user_id', user.id);
      }
      if (!mounted) return;
      setState(() {
        final index = notifications.indexWhere((n) => n['id'] == item['id']);
        if (index >= 0) notifications[index]['read_at'] = now;
      });
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تعذر تحديث حالة الإشعار.')),
      );
    }
  }

  Future<void> openNotification(Map<String, dynamic> item) async {
    await markAsRead(item);
    if (!mounted) return;
    await showDialog<void>(context: context, builder: (ctx) => Directionality(
      textDirection: TextDirection.rtl, child: AlertDialog(
        title: Text(item['title']?.toString() ?? 'إشعار من Reward'),
        content: SingleChildScrollView(child: Text(item['body']?.toString() ?? '')),
        actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إغلاق'))],
      )));
  }

  String _dateLabel(dynamic value) {
    final date = DateTime.tryParse(value?.toString() ?? '')?.toLocal();
    if (date == null) return '';
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year} • ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: TextDirection.rtl,
    child: Scaffold(
      appBar: AppBar(title: const Text('الإشعارات')),
      body: RefreshIndicator(
        onRefresh: refresh,
        child: loading && notifications.isEmpty
            ? const Center(child: CircularProgressIndicator())
            : error != null && notifications.isEmpty
                ? ListView(children: [
                    const SizedBox(height: 100),
                    Center(child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(error!, textAlign: TextAlign.center),
                    )),
                  ])
                : notifications.isEmpty
                    ? ListView(children: const [
                        SizedBox(height: 100),
                        Icon(Icons.notifications_off_outlined, size: 48, color: Colors.black38),
                        SizedBox(height: 12),
                        Center(child: Text('لا توجد إشعارات حالياً')),
                      ])
                    : ListView.separated(
                        padding: const EdgeInsets.all(16),
                        itemCount: notifications.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 8),
                        itemBuilder: (context, index) {
                          final item = notifications[index];
                          final unread = item['read_at'] == null;
                          return Card(
                            color: Colors.white,
                            elevation: 0,
                            child: ListTile(
                              onTap: () => openNotification(item),
                              leading: CircleAvatar(
                                backgroundColor: unread ? const Color(0xFFE7F2FF) : const Color(0xFFF0F1F4),
                                child: Icon(
                                  unread ? Icons.notifications_active_outlined : Icons.notifications_none_rounded,
                                  color: unread ? brandBlue : Colors.black45,
                                ),
                              ),
                              title: Text(
                                item['title']?.toString() ?? 'إشعار من Reward',
                                style: TextStyle(fontWeight: unread ? FontWeight.w800 : FontWeight.w600),
                              ),
                              subtitle: Padding(
                                padding: const EdgeInsets.only(top: 6),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(item['body']?.toString() ?? ''),
                                    const SizedBox(height: 6),
                                    Text(_dateLabel(item['created_at']), style: const TextStyle(fontSize: 11, color: Colors.black45)),
                                  ],
                                ),
                              ),
                              trailing: unread ? const Icon(Icons.circle, size: 9, color: brandBlue) : null,
                            ),
                          );
                        },
                      ),
      ),
    ),
  );
}

class SupportCenterPage extends StatefulWidget {
  const SupportCenterPage({super.key});
  @override
  State<SupportCenterPage> createState() => _SupportCenterPageState();
}

class _SupportCenterPageState extends State<SupportCenterPage> {
  List<Map<String, dynamic>> tickets = [];
  Map<String, List<Map<String, dynamic>>> supportMessagesByTicket = {};
  bool loading = false;
  bool sending = false;
  bool adminOnline = false;
  String? error;
  Timer? _refreshTimer;
  Timer? _presenceTimer;

  @override
  void initState() {
    super.initState();
    refresh();
    checkAdminPresence();
    _refreshTimer = Timer.periodic(const Duration(seconds: 25), (_) => refresh());
    _presenceTimer = Timer.periodic(const Duration(seconds: 25), (_) => checkAdminPresence());
  }

  @override
  void dispose() { _refreshTimer?.cancel(); _presenceTimer?.cancel(); super.dispose(); }

  Future<void> checkAdminPresence() async {
    try {
      final value = await Supabase.instance.client.rpc('is_support_admin_online');
      if (mounted) setState(() => adminOnline = value == true);
    } catch (_) { if (mounted) setState(() => adminOnline = false); }
  }

  Future<void> refresh() async {
    if (loading) return;
    setState(() { loading = true; error = null; });
    try {
      final client = Supabase.instance.client;
      final rows = await client.from('support_tickets')
        .select('id,subject,message,status,admin_reply,created_at,updated_at')
        .order('created_at', ascending: false).limit(50);
      final ticketRows = rows.map((r) => Map<String, dynamic>.from(r as Map)).toList();
      final ticketIds = ticketRows.map((r) => r['id'].toString()).toList();
      final messageRows = ticketIds.isEmpty ? <dynamic>[] : await client
        .from('support_messages')
        .select('id,ticket_id,sender_role,body,created_at')
        .inFilter('ticket_id', ticketIds)
        .order('created_at', ascending: true);
      final grouped = <String, List<Map<String, dynamic>>>{};
      for (final raw in messageRows) {
        final row = Map<String, dynamic>.from(raw as Map);
        final key = row['ticket_id'].toString();
        grouped.putIfAbsent(key, () => []).add(row);
      }
      if (!mounted) return;
      setState(() {
        tickets = ticketRows;
        supportMessagesByTicket = grouped;
      });
    } catch (_) {
      if (mounted) setState(() => error = 'تعذر تحميل طلبات الدعم. حاول مرة أخرى.');
    } finally { if (mounted) setState(() => loading = false); }
  }

  Future<void> createTicket() async {
    final subject = TextEditingController();
    final message = TextEditingController();
    final formKey = GlobalKey<FormState>();
    final values = await showDialog<Map<String, String>>(context: context,
      builder: (ctx) => Directionality(textDirection: TextDirection.rtl, child: AlertDialog(
        title: const Text('إرسال طلب دعم'),
        content: SizedBox(width: 420, child: Form(key: formKey,
          child: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
            TextFormField(controller: subject, maxLength: 100,
              decoration: const InputDecoration(labelText: 'عنوان الطلب'),
              validator: (v) => v == null || v.trim().length < 3 ? 'اكتب عنواناً واضحاً' : null),
            const SizedBox(height: 8),
            TextFormField(controller: message, minLines: 4, maxLines: 7, maxLength: 2000,
              decoration: const InputDecoration(labelText: 'تفاصيل الطلب', alignLabelWithHint: true),
              validator: (v) => v == null || v.trim().length < 10 ? 'اكتب تفاصيل لا تقل عن 10 أحرف' : null),
            const SizedBox(height: 4),
            const Text('لا ترسل كلمة المرور أو بياناتك السرية في رسالة الدعم.',
              style: TextStyle(fontSize: 11, color: Colors.black54)),
          ])))),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
          FilledButton(onPressed: () {
            if (formKey.currentState?.validate() != true) return;
            Navigator.pop(ctx, {'subject': subject.text.trim(), 'message': message.text.trim()});
          }, child: const Text('متابعة')),
        ],
      )),
    );
    subject.dispose();
    message.dispose();
    if (values == null || sending) return;
    setState(() => sending = true);
    try {
      final user = Supabase.instance.client.auth.currentUser;
      if (user == null) throw Exception('authentication_required');
      await Supabase.instance.client.from('support_tickets').insert({
        'user_id': user.id, 'subject': values['subject'], 'message': values['message'],
      });
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم إرسال طلبك إلى فريق الدعم.')));
      await refresh();
    } on PostgrestException catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('تعذر إرسال الطلب: ' + e.message)));
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تعذر إرسال الطلب. تحقق من اتصالك وحاول مجدداً.')));
    } finally { if (mounted) setState(() => sending = false); }
  }

  String statusLabel(String s) {
    switch (s) {
      case 'open': return 'جديد';
      case 'in_progress': return 'قيد المعالجة';
      case 'answered': return 'تم الرد';
      case 'closed': return 'مغلق';
      default: return 'قيد المتابعة';
    }
  }

  Color statusColor(String s) {
    switch (s) {
      case 'answered': return Colors.green;
      case 'closed': return Colors.blueGrey;
      case 'in_progress': return Colors.orange;
      default: return brandBlue;
    }
  }

  String dateLabel(dynamic value) {
    final d = DateTime.tryParse(value?.toString() ?? '')?.toLocal();
    if (d == null) return '';
    return d.day.toString().padLeft(2, '0') + '/' + d.month.toString().padLeft(2, '0') + '/' + d.year.toString();
  }

  Future<void> replyToTicket(Map<String, dynamic> t) async {
    final controller = TextEditingController();
    final formKey = GlobalKey<FormState>();
    final reply = await showDialog<String>(context: context,
      builder: (ctx) => Directionality(textDirection: TextDirection.rtl, child: AlertDialog(
        title: const Text('الرد على فريق الدعم'),
        content: Form(key: formKey, child: TextFormField(
          controller: controller, minLines: 3, maxLines: 6, maxLength: 2000,
          decoration: const InputDecoration(labelText: 'اكتب ردك', alignLabelWithHint: true),
          validator: (v) => v == null || v.trim().length < 2 ? 'اكتب تفاصيل إضافية' : null,
        )),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
          FilledButton(onPressed: () {
            if (formKey.currentState?.validate() != true) return;
            Navigator.pop(ctx, controller.text.trim());
          }, child: const Text('إرسال الرد')),
        ],
      )));
    controller.dispose();
    if (reply == null) return;
    try {
      await Supabase.instance.client.rpc('user_reply_support_ticket', params: {
        'p_ticket_id': t['id'], 'p_reply': reply,
      });
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم إرسال ردك إلى فريق الدعم.')));
      await refresh();
    } on PostgrestException catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('تعذر إرسال الرد: ${e.message}')));
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تعذر إرسال الرد. حاول مرة أخرى.')));
    }
  }

  Widget chatBubble(String label, String message, dynamic timestamp, {required bool fromAdmin}) {
    final date = DateTime.tryParse(timestamp?.toString() ?? '')?.toLocal();
    final time = date == null ? '' : '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')} • ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
    final color = fromAdmin ? const Color(0xFFEAF2FF) : const Color(0xFFF1F4F8);
    return Align(alignment: fromAdmin ? Alignment.centerLeft : Alignment.centerRight,
      child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 330),
        child: Container(margin: const EdgeInsets.symmetric(vertical: 5), padding: const EdgeInsets.all(13),
          decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(15),
            border: Border.all(color: fromAdmin ? const Color(0xFFD8E6FA) : const Color(0xFFE4E9F0))),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(label, style: TextStyle(fontWeight: FontWeight.w900, fontSize: 12,
              color: fromAdmin ? brandBlue : const Color(0xFF526174))),
            const SizedBox(height: 6), Text(message, style: const TextStyle(height: 1.4)),
            if (time.isNotEmpty) ...[const SizedBox(height: 7), Align(alignment: AlignmentDirectional.bottomEnd,
              child: Text(time, style: const TextStyle(fontSize: 10, color: Colors.black45)))],
          ]),
        ),
      ),
    );
  }

  void showTicket(Map<String, dynamic> t) {
    final isClosed = t['status']?.toString() == 'closed';
    showModalBottomSheet<void>(context: context, isScrollControlled: true, showDragHandle: true,
      builder: (ctx) => Directionality(textDirection: TextDirection.rtl, child: SafeArea(
        child: Padding(padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
          child: SingleChildScrollView(child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
              Text(t['subject']?.toString() ?? 'طلب دعم',
                style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w900)),
              const SizedBox(height: 8),
              Text('الحالة: ' + statusLabel(t['status']?.toString() ?? ''),
                style: TextStyle(color: statusColor(t['status']?.toString() ?? ''))),
              const SizedBox(height: 14),
              const Text('المحادثة', style: TextStyle(fontWeight: FontWeight.w900)),
              const SizedBox(height: 10),
              ...(() {
                final messages = supportMessagesByTicket[t['id']?.toString() ?? ''] ?? [];
                if (messages.isNotEmpty) {
                  return messages.map((message) {
                    final fromAdmin = message['sender_role']?.toString() == 'admin';
                    return chatBubble(
                      fromAdmin ? 'فريق الدعم' : 'أنت',
                      message['body']?.toString() ?? '',
                      message['created_at'],
                      fromAdmin: fromAdmin,
                    );
                  }).toList();
                }
                final raw = t['message']?.toString() ?? '';
                final parts = raw.split('[متابعة من المستخدم] ');
                final widgets = <Widget>[chatBubble('أنت', parts.first.trim(), t['created_at'], fromAdmin: false)];
                for (final part in parts.skip(1)) {
                  if (part.trim().isNotEmpty) widgets.add(chatBubble('متابعة منك', part.trim(), t['updated_at'], fromAdmin: false));
                }
                final adminReply = t['admin_reply']?.toString() ?? '';
                if (adminReply.trim().isNotEmpty) widgets.add(chatBubble('فريق الدعم', adminReply, t['updated_at'], fromAdmin: true));
                return widgets;
              })(),
              if ((t['admin_reply']?.toString() ?? '').trim().isEmpty) ...[
                const SizedBox(height: 8),
                const Text('لم يصل رد من فريق الدعم بعد.', style: TextStyle(color: Colors.black54)),
              ],
              const SizedBox(height: 12),
              Text('تاريخ الإرسال: ' + dateLabel(t['created_at']),
                style: const TextStyle(fontSize: 11, color: Colors.black45)),
              const SizedBox(height: 16),
              if (!isClosed)
                FilledButton.icon(
                  onPressed: () => replyToTicket(t),
                  icon: const Icon(Icons.reply_rounded),
                  label: const Text('الرد على فريق الدعم'),
                )
              else
                const Text('تم إغلاق هذه الحالة، ولا يمكن إرسال رد جديد.',
                  textAlign: TextAlign.center, style: TextStyle(color: Colors.black54)),
            ],
          )),
        ),
      )),
    );
  }

  @override
  Widget build(BuildContext context) => Directionality(textDirection: TextDirection.rtl,
    child: Scaffold(
      appBar: AppBar(title: Row(children: [
        const Expanded(child: Text('الدعم والشكاوى')),
        Container(width: 9, height: 9, decoration: BoxDecoration(
          color: adminOnline ? Colors.green : Colors.grey, shape: BoxShape.circle)),
        const SizedBox(width: 6),
        Text(adminOnline ? 'متصل' : 'غير متصل', style: const TextStyle(fontSize: 12)),
      ])),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: sending ? null : createTicket,
        icon: const Icon(Icons.add_comment_outlined), label: const Text('طلب دعم جديد')),
      body: RefreshIndicator(onRefresh: refresh, child:
        loading && tickets.isEmpty ? const Center(child: CircularProgressIndicator()) :
        error != null && tickets.isEmpty ? ListView(children: [
          const SizedBox(height: 100), Center(child: Text(error!, textAlign: TextAlign.center)),
        ]) :
        tickets.isEmpty ? ListView(children: const [
          SizedBox(height: 100), Icon(Icons.support_agent_rounded, size: 52, color: brandBlue),
          SizedBox(height: 12), Center(child: Text('لا توجد طلبات دعم حتى الآن')),
          SizedBox(height: 6), Center(child: Text('اضغط على «طلب دعم جديد» لمراسلة الفريق.',
            style: TextStyle(color: Colors.black54))),
        ]) :
        ListView.separated(padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
          itemCount: tickets.length, separatorBuilder: (_, __) => const SizedBox(height: 9),
          itemBuilder: (context, index) {
            final t = tickets[index];
            final s = t['status']?.toString() ?? 'open';
            final replied = (t['admin_reply']?.toString() ?? '').trim().isNotEmpty;
            return Card(color: Colors.white, elevation: 0, child: ListTile(
              onTap: () => showTicket(t),
              leading: CircleAvatar(backgroundColor: statusColor(s).withOpacity(0.10),
                child: Icon(Icons.support_agent_rounded, color: statusColor(s))),
              title: Text(t['subject']?.toString() ?? 'طلب دعم',
                style: const TextStyle(fontWeight: FontWeight.w800)),
              subtitle: Padding(padding: const EdgeInsets.only(top: 5),
                child: Text(statusLabel(s) + ' • ' + dateLabel(t['created_at']) + (replied ? ' • يوجد رد' : ''))),
              trailing: const Icon(Icons.chevron_left_rounded),
            ));
          },
        ),
      ),
    ),
  );
}

class RewardStorePage extends StatefulWidget {
  const RewardStorePage({super.key});
  @override
  State<RewardStorePage> createState() => _RewardStorePageState();
}

class _RewardStorePageState extends State<RewardStorePage> {
  List<Map<String, dynamic>> rewards = [];
  List<Map<String, dynamic>> redemptions = [];
  bool loading = false;
  String? error;
  String selectedCategory = 'all';
  bool storeEnabled = true;
  Set<String> enabledCategories = {'mobile_topup','game_topup','gift_card','voucher','subscription','other'};
  Timer? _refreshTimer;

  List<Map<String, dynamic>> get visibleRewards => rewards.where((r) {
    final category = r['category']?.toString() ?? 'other';
    return enabledCategories.contains(category) &&
        (selectedCategory == 'all' || category == selectedCategory);
  }).toList();

  String categoryLabel(String key) {
    switch (key) {
      case 'mobile_topup': return 'تعبئة الهاتف';
      case 'game_topup': return 'تعبئة الألعاب';
      case 'gift_card': return 'بطاقات الهدايا';
      case 'voucher': return 'قسائم الخصم';
      case 'subscription': return 'اشتراكات رقمية';
      default: return 'أخرى';
    }
  }

  @override
  void initState() {
    super.initState();
    refresh();
    _refreshTimer = Timer.periodic(const Duration(seconds: 45), (_) => refresh());
  }

  @override
  void dispose() { _refreshTimer?.cancel(); super.dispose(); }

  Future<void> refresh() async {
    if (loading) return;
    setState(() { loading = true; error = null; });
    try {
      final client = Supabase.instance.client;
      final results = await Future.wait([
        client.from('reward_catalog').select('id,title_ar,description_ar,points_cost,stock_quantity,image_url,category,delivery_mode,product_kind').eq('is_active', true).order('points_cost'),
        client.from('reward_redemptions').select('id,reward_id,points_spent,status,admin_note,delivery_details,delivered_at,created_at,reward_catalog(title_ar)').order('created_at', ascending: false).limit(30),
        client.from('reward_store_settings').select('store_enabled').eq('id', 1).maybeSingle(),
        client.from('reward_store_categories').select('category_key,is_enabled'),
      ]);
      if (!mounted) return;
      final settings = results[2] as Map<String, dynamic>?;
      final categoryRows = (results[3] as List).map((r) => Map<String, dynamic>.from(r as Map)).toList();
      final enabled = categoryRows.where((r) => r['is_enabled'] == true)
          .map((r) => r['category_key'].toString()).toSet();
      setState(() {
        rewards = (results[0] as List).map((r) => Map<String, dynamic>.from(r as Map)).toList();
        redemptions = (results[1] as List).map((r) => Map<String, dynamic>.from(r as Map)).toList();
        storeEnabled = settings?['store_enabled'] != false;
        enabledCategories = enabled.isEmpty ? <String>{} : enabled;
        if (selectedCategory != 'all' && !enabledCategories.contains(selectedCategory)) {
          selectedCategory = 'all';
        }
      });
    } catch (_) {
      if (mounted) setState(() => error = 'تعذر تحميل المتجر. تحقق من اتصال الإنترنت وحاول مجدداً.');
    } finally { if (mounted) setState(() => loading = false); }
  }

  String statusLabel(String s) {
    switch (s) {
      case 'pending': return 'قيد المراجعة — النقاط محجوزة';
      case 'approved': return 'تمت الموافقة';
      case 'rejected': return 'مرفوض — أُعيدت النقاط';
      case 'fulfilled': return 'تم تسليم المكافأة';
      default: return 'قيد المعالجة';
    }
  }

  Color statusColor(String s) {
    switch (s) {
      case 'fulfilled': return Colors.green;
      case 'rejected': return Colors.red;
      case 'approved': return Colors.teal;
      default: return Colors.orange;
    }
  }

  Future<void> redeem(Map<String, dynamic> reward) async {
    if (!storeEnabled || !enabledCategories.contains(reward['category']?.toString() ?? 'other')) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('المتجر أو هذه الفئة غير متاحة حالياً.')));
      return;
    }
    final cost = (reward['points_cost'] as num).toInt();
    final confirmed = await showDialog<bool>(context: context,
      builder: (ctx) => Directionality(textDirection: TextDirection.rtl, child: AlertDialog(
        title: const Text('تأكيد الاستبدال'),
        content: Text('هل تريد طلب استبدال ' + cost.toString() + ' نقطة بمكافأة «' + reward['title_ar'].toString() + '»؟ ستُحجز النقاط مؤقتاً، ولا يُعتمد الخصم النهائي إلا بعد موافقة الإدارة، وتُعاد النقاط المتاحة إذا رُفض الطلب.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('إلغاء')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('تأكيد الاستبدال')),
        ],
      )),
    );
    if (confirmed != true) return;
    try {
      await Supabase.instance.client.rpc('redeem_reward', params: {'p_reward_id': reward['id']});
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم إرسال طلب الاستبدال وحجز النقاط.')));
      await refresh();
    } on PostgrestException catch (e) {
      if (!mounted) return;
      final m = e.message.toLowerCase();
      final label = m.contains('service_restricted') ? 'تم تقييد خدمة المتجر في حسابك.' :
        m.contains('insufficient_points') ? 'نقاطك غير كافية لهذه المكافأة.' :
        m.contains('reward_redemptions_one_open_per_product') ? 'لديك طلب سابق لهذه المكافأة لم يكتمل تسليمه بعد.' :
        (m.contains('out_of_stock') || m.contains('unavailable') || m.contains('store_closed')) ? 'هذه المكافأة أو المتجر غير متاح حالياً.' :
        'تعذر إرسال طلب الاستبدال. حاول مرة أخرى.';
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(label)));
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تعذر الاتصال بالخادم. حاول مجدداً.')));
    }
  }

  @override
  Widget build(BuildContext context) => Directionality(textDirection: TextDirection.rtl,
    child: Scaffold(
      appBar: AppBar(title: const Text('متجر النقاط')),
      body: RefreshIndicator(onRefresh: refresh, child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 30),
        children: [
          Container(padding: const EdgeInsets.all(18), decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [Color(0xFF101B2D), Color(0xFFC6A45A)],
              begin: Alignment.topRight, end: Alignment.bottomLeft),
            borderRadius: BorderRadius.circular(20)),
            child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Icon(Icons.card_giftcard_rounded, color: Colors.white, size: 30),
              SizedBox(height: 10),
              Text('نقاطك تمنحك مكافآت أكثر', style: TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.w900)),
              SizedBox(height: 5),
              Text('اختر مكافأتك، أرسل طلب الاستبدال، وتابع حالة التسليم.', style: TextStyle(color: Colors.white70)),
            ]),
          ),
          const SizedBox(height: 20),
          const Text('المكافآت المتاحة', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w900)),
          const SizedBox(height: 8),
          if (storeEnabled && rewards.isNotEmpty && enabledCategories.isNotEmpty)
            SizedBox(height: 42, child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                ChoiceChip(
                  label: const Text('الكل'),
                  selected: selectedCategory == 'all',
                  onSelected: (_) => setState(() => selectedCategory = 'all'),
                ),
                ...enabledCategories.map((category) =>
                  Padding(padding: const EdgeInsets.only(right: 6), child: ChoiceChip(
                    label: Text(categoryLabel(category)),
                    selected: selectedCategory == category,
                    onSelected: (_) => setState(() => selectedCategory = category),
                  )),
                ),
              ],
            )),
          const SizedBox(height: 8),
          if (!storeEnabled)
            Card(color: const Color(0xFFFFF6E8), elevation: 0, child: Padding(
              padding: const EdgeInsets.all(18), child: Row(children: [
                const Icon(Icons.pause_circle_outline_rounded, color: Color(0xFF9A6B18), size: 28),
                const SizedBox(width: 10),
                const Expanded(child: Text('المتجر متوقف مؤقتاً. يمكنك متابعة طلبات الاستبدال السابقة من الأسفل.',
                  style: TextStyle(fontWeight: FontWeight.w700))),
              ]),
            ))
          else if (loading && rewards.isEmpty) const Center(child: Padding(padding: EdgeInsets.all(24), child: CircularProgressIndicator()))
          else if (error != null && rewards.isEmpty) Text(error!, textAlign: TextAlign.center)
          else if (rewards.isEmpty || visibleRewards.isEmpty) Card(color: Colors.white, elevation: 0, child: Padding(
            padding: const EdgeInsets.all(22), child: Column(children: [
              const Icon(Icons.card_giftcard_outlined, size: 42, color: brandBlue),
              const SizedBox(height: 10),
              Text(selectedCategory == 'all' ? 'لا توجد مكافآت منشورة حالياً' : 'لا توجد مكافآت في هذه الفئة حالياً.',
                style: const TextStyle(fontWeight: FontWeight.w800)),
              const SizedBox(height: 5),
              const Text('ستظهر المكافآت هنا عندما يضيفها فريق Reward.', textAlign: TextAlign.center, style: TextStyle(color: Colors.black54)),
            ]),
          ))
          else ...visibleRewards.map((r) {
            final stock = r['stock_quantity'] as int?;
            return Card(color: Colors.white, elevation: 0, margin: const EdgeInsets.only(bottom: 10),
              child: Padding(padding: const EdgeInsets.all(15), child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  if ((r['image_url']?.toString() ?? '').isNotEmpty)
                    ClipRRect(borderRadius: BorderRadius.circular(13), child: Image.network(
                      r['image_url'].toString(), height: 132, width: double.infinity, fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(height: 72, color: const Color(0xFFF2F5F9),
                        alignment: Alignment.center, child: const Icon(Icons.card_giftcard_rounded, color: brandBlue)),
                    )),
                  Text(categoryLabel(r['category']?.toString() ?? 'other'),
                    style: const TextStyle(color: brandBlue, fontSize: 11, fontWeight: FontWeight.w800)),
                  Text(r['title_ar']?.toString() ?? 'مكافأة', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
                  if ((r['description_ar']?.toString() ?? '').isNotEmpty) ...[
                    const SizedBox(height: 5), Text(r['description_ar'].toString(), style: const TextStyle(color: Colors.black54)),
                  ],
                  const SizedBox(height: 10),
                  Row(children: [
                    const Icon(Icons.stars_rounded, color: Color(0xFFE5A000), size: 19),
                    const SizedBox(width: 6),
                    Expanded(child: Text(r['points_cost'].toString() + ' نقطة', style: const TextStyle(fontWeight: FontWeight.w900))),
                    if (stock != null) Text('المتبقي: ' + stock.toString(), style: const TextStyle(fontSize: 12, color: Colors.black54)),
                  ]),
                  const SizedBox(height: 10),
                  FilledButton(onPressed: stock == 0 ? null : () => redeem(r), child: const Text('استبدال النقاط')),
                ],
              )),
            );
          }),
          const SizedBox(height: 20),
          const Text('طلبات الاستبدال', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w900)),
          const SizedBox(height: 8),
          if (redemptions.isEmpty) const Text('لا توجد طلبات استبدال حتى الآن.', style: TextStyle(color: Colors.black54))
          else ...redemptions.map((r) {
            final s = r['status']?.toString() ?? 'pending';
            final joined = r['reward_catalog'];
            final title = joined is Map ? joined['title_ar']?.toString() : null;
            final note = r['admin_note']?.toString() ?? '';
            final delivery = r['delivery_details']?.toString() ?? '';
            final deliveredAt = DateTime.tryParse(r['delivered_at']?.toString() ?? '')?.toLocal();
            final deliveredLabel = deliveredAt == null ? '' :
              deliveredAt.day.toString().padLeft(2, '0') + '/' +
              deliveredAt.month.toString().padLeft(2, '0') + '/' +
              deliveredAt.year.toString();
            return Card(color: Colors.white, elevation: 0, margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: Icon(Icons.redeem_rounded, color: statusColor(s)),
                title: Text(title ?? 'طلب استبدال', style: const TextStyle(fontWeight: FontWeight.w800)),
                subtitle: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(r['points_spent'].toString() + ' نقطة • ' + statusLabel(s) + (note.isNotEmpty ? '\n' + note : '')),
                  if (s == 'fulfilled' && delivery.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEFFAF3),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: const Color(0xFFD3EBDD)),
                      ),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        const Text('بيانات التسليم', style: TextStyle(fontWeight: FontWeight.w900, color: Color(0xFF176B3A))),
                        const SizedBox(height: 5),
                        SelectableText(delivery, style: const TextStyle(fontWeight: FontWeight.w700)),
                        if (deliveredLabel.isNotEmpty) ...[
                          const SizedBox(height: 5),
                          Text('تاريخ التسليم: ' + deliveredLabel, style: const TextStyle(fontSize: 11, color: Colors.black54)),
                        ],
                      ]),
                    ),
                  ],
                ]),
                trailing: const Icon(Icons.chevron_left_rounded),
              ),
            );
          }),
        ],
      )),
    ),
  );
}
