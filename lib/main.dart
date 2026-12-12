import 'package:flutter/material.dart';

void main() {
  runApp(const RewardApp());
}

const rewardPurple = Color(0xFF7041C8);
const rewardBackground = Color(0xFFF8F6FC);

class RewardApp extends StatelessWidget {
  const RewardApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Reward',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: rewardBackground,
        colorScheme: ColorScheme.fromSeed(seedColor: rewardPurple),
        fontFamily: 'Roboto',
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int selectedTab = 0;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: rewardBackground,
          title: const Text('Reward', style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: 0.4)),
          actions: [
            IconButton(
              tooltip: 'الإشعارات',
              onPressed: () => _notice('لا توجد إشعارات جديدة'),
              icon: const Icon(Icons.notifications_none_rounded),
            ),
            const SizedBox(width: 8),
          ],
        ),
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
            children: [
              const Text('مرحبا بك 👋', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
              const SizedBox(height: 5),
              Text('اجمع النقاط واستبدلها بتعبئة رصيد هاتفك', style: TextStyle(color: Colors.grey.shade700)),
              const SizedBox(height: 20),
              _balanceCard(),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('اربح النقاط', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800)),
                  TextButton(onPressed: () => _notice('ستتوفر المهام قريبا'), child: const Text('كل المهام')),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(child: _taskCard(Icons.play_circle_fill_rounded, 'شاهد فيديو', 'اكسب نقاطا', const Color(0xFFEDE5FF))),
                  const SizedBox(width: 12),
                  Expanded(child: _taskCard(Icons.assignment_rounded, 'استطلاع رأي', 'شارك برأيك', const Color(0xFFE3F5EF))),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(child: _taskCard(Icons.calendar_month_rounded, 'مكافأة يومية', 'افتح التطبيق', const Color(0xFFFFF0D9))),
                  const SizedBox(width: 12),
                  Expanded(child: _taskCard(Icons.people_alt_rounded, 'ادع أصدقاءك', 'اربح مع أصدقائك', const Color(0xFFFFE7ED))),
                ],
              ),
              const SizedBox(height: 24),
              const Text('تعبئة رصيد الهاتف', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800)),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
                child: Row(
                  children: [
                    const Icon(Icons.phone_android_rounded, color: rewardPurple, size: 30),
                    const SizedBox(width: 12),
                    const Expanded(child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('اتصالات المغرب • Orange • inwi', style: TextStyle(fontWeight: FontWeight.w700)),
                        SizedBox(height: 4),
                        Text('اختر المبلغ واطلب التعبئة', style: TextStyle(color: Colors.black54, fontSize: 12)),
                      ],
                    )),
                    FilledButton(
                      style: FilledButton.styleFrom(backgroundColor: rewardPurple),
                      onPressed: () => _notice('خدمة التعبئة قيد الإعداد'),
                      child: const Text('تعبئة'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              const Center(child: Text('نسخة أولية تجريبية • لا توجد نقاط أو تعبئة حقيقية بعد', style: TextStyle(color: Colors.black45, fontSize: 11))),
            ],
          ),
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: selectedTab,
          onDestinationSelected: (index) => setState(() => selectedTab = index),
          destinations: const [
            NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home_rounded), label: 'الرئيسية'),
            NavigationDestination(icon: Icon(Icons.assignment_outlined), label: 'المهام'),
            NavigationDestination(icon: Icon(Icons.account_balance_wallet_outlined), label: 'المحفظة'),
            NavigationDestination(icon: Icon(Icons.person_outline_rounded), label: 'حسابي'),
          ],
        ),
      ),
    );
  }

  Widget _balanceCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [Color(0xFF8055D6), Color(0xFF6034B6)], begin: Alignment.topRight, end: Alignment.bottomLeft),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [BoxShadow(color: rewardPurple.withValues(alpha: 0.22), blurRadius: 18, offset: const Offset(0, 9))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('رصيد نقاطك', style: TextStyle(color: Colors.white70, fontSize: 14)),
          const SizedBox(height: 8),
          const Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text('0', style: TextStyle(color: Colors.white, fontSize: 38, fontWeight: FontWeight.w900)),
              SizedBox(width: 8),
              Padding(padding: EdgeInsets.only(bottom: 7), child: Text('نقطة', style: TextStyle(color: Colors.white))),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              const Expanded(child: Text('ابدأ أول مهمة واجمع نقاطك', style: TextStyle(color: Colors.white, fontSize: 12))),
              OutlinedButton(
                onPressed: () => _notice('قريبا: تفاصيل المحفظة'),
                style: OutlinedButton.styleFrom(foregroundColor: Colors.white, side: const BorderSide(color: Colors.white70)),
                child: const Text('المحفظة'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _taskCard(IconData icon, String title, String subtitle, Color tint) {
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: () => _notice('هذه المهمة ستتوفر بعد تجهيز نظام النقاط'),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(width: 42, height: 42, decoration: BoxDecoration(color: tint, borderRadius: BorderRadius.circular(13)), child: Icon(icon, color: rewardPurple)),
            const SizedBox(height: 12),
            Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
            const SizedBox(height: 4),
            Text(subtitle, style: const TextStyle(color: Colors.black54, fontSize: 12)),
          ],
        ),
      ),
    );
  }

  void _notice(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }
}
