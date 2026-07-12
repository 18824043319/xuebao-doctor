// 雪宝医生 · 每日调养 App · Demo 主框架
// 布局：底部 4 Tab（今日调养 / 健康档案 / 家族群 / 我的）+ 全局问诊助手
// 主叙事：今日调养 → 望闻问切 → 调养计划 → 家庭协作

import 'package:flutter/material.dart';

import 'chat_screen.dart';
import 'health_screen.dart';
import 'family_screen.dart';
import 'profile_screen.dart';
import 'splash.dart';
import 'app_bus.dart';
import 'today_care_screen.dart';

void main() {
  runApp(const XuebaoApp());
}

class XuebaoApp extends StatelessWidget {
  const XuebaoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '雪宝医生',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF168A5B),
          primary: const Color(0xFF168A5B),
        ),
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF5F7FA),
      ),
      home: const Splash(),
    );
  }
}

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell>
    with SingleTickerProviderStateMixin {
  int _index = 0;

  final _tabs = const [
    _Tab('今日', Icons.spa_outlined, TodayCareScreen()),
    _Tab('健康档案', Icons.favorite_outline, HealthScreen()),
    _Tab('家族群', Icons.groups_outlined, FamilyScreen()),
    _Tab('我的', Icons.person_outline, ProfileScreen()),
  ];

  late AnimationController _fabPulse;
  bool _chatOpened = false;

  @override
  void initState() {
    super.initState();
    _fabPulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _fabPulse.dispose();
    super.dispose();
  }

  void _onTap(int i) {
    setState(() => _index = i);
    if (i == 2) AppBus.instance.markFamilyRead();
    if (i == 1) AppBus.instance.markHealthRead();
  }

  void _openChat() {
    setState(() => _chatOpened = true);
    Navigator.of(context)
        .push(
          PageRouteBuilder(
            pageBuilder: (_, _, _) => const ChatScreen(),
            transitionsBuilder: (_, anim, _, child) {
              // 从底部滑入 + 渐显
              final slide =
                  Tween<Offset>(
                    begin: const Offset(0, 1),
                    end: Offset.zero,
                  ).animate(
                    CurvedAnimation(parent: anim, curve: Curves.easeOutCubic),
                  );
              return SlideTransition(
                position: slide,
                child: FadeTransition(opacity: anim, child: child),
              );
            },
            transitionDuration: const Duration(milliseconds: 320),
          ),
        )
        .then((_) => setState(() => _chatOpened = false));
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppBus.instance,
      builder: (context, _) {
        final bus = AppBus.instance;
        return Scaffold(
          body: Stack(
            children: [
              // 主内容（IndexedStack 保留各 Tab 状态）
              IndexedStack(
                index: _index,
                children: _tabs.map((t) => t.screen).toList(),
              ),
              // 问诊助手悬浮球（全局 overlay）
              Positioned(
                right: 18,
                bottom: 96,
                child: _AiFab(
                  pulse: _fabPulse,
                  onTap: _openChat,
                  active: _chatOpened,
                ),
              ),
            ],
          ),
          bottomNavigationBar: NavigationBar(
            selectedIndex: _index,
            onDestinationSelected: _onTap,
            backgroundColor: Colors.white,
            indicatorColor: const Color(0xFFEAF1FF),
            destinations: [
              _navDest(_tabs[0], 0),
              _navDest(_tabs[1], bus.healthUnread),
              _navDest(_tabs[2], bus.familyUnread),
              _navDest(_tabs[3], 0),
            ],
          ),
        );
      },
    );
  }

  NavigationDestination _navDest(_Tab t, int badge) {
    return NavigationDestination(
      icon: Badge(
        isLabelVisible: badge > 0,
        label: Text(badge > 99 ? '99+' : '$badge'),
        backgroundColor: const Color(0xFFE5484D),
        textColor: Colors.white,
        child: Icon(t.icon),
      ),
      selectedIcon: Icon(t.icon, color: const Color(0xFF2E7CF6)),
      label: t.label,
    );
  }
}

/// 问诊助手：呼吸光晕 + 点击进入聊天
class _AiFab extends StatelessWidget {
  final AnimationController pulse;
  final VoidCallback onTap;
  final bool active;
  const _AiFab({
    required this.pulse,
    required this.onTap,
    required this.active,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: 64,
        height: 64,
        child: Stack(
          alignment: Alignment.center,
          children: [
            // 呼吸光晕
            AnimatedBuilder(
              animation: pulse,
              builder: (_, child) {
                final v = pulse.value;
                return Transform.scale(
                  scale: 1.0 + v * 0.18,
                  child: Opacity(
                    opacity: (1 - v) * 0.4,
                    child: Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            const Color(0xFF168A5B).withValues(alpha: 0.55),
                            const Color(0xFF168A5B).withValues(alpha: 0),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
            // 主球体
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                  colors: [Color(0xFF168A5B), Color(0xFF2E7CF6)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF168A5B).withValues(alpha: 0.35),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: const Icon(
                Icons.forum_outlined,
                color: Colors.white,
                size: 27,
              ),
            ),
            // 在线小点
            Positioned(
              right: 6,
              top: 6,
              child: Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: const Color(0xFF22C55E),
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Tab {
  final String label;
  final IconData icon;
  final Widget screen;
  const _Tab(this.label, this.icon, this.screen);
}
