// 启动闪屏：雪宝医生品牌 Logo + 口号 + 1 秒淡出 → 身份选择 → 主框架
// 思路：StatefulWidget 启动计时，到点 setState 切到身份选择页；淡出用 AnimatedOpacity

import 'package:flutter/material.dart';

import 'main.dart' show MainShell;
import 'doctor_shell.dart';
import 'app_bus.dart';

class Splash extends StatefulWidget {
  const Splash({super.key});

  @override
  State<Splash> createState() => _SplashState();
}

class _SplashState extends State<Splash> {
  bool _fading = false;

  @override
  void initState() {
    super.initState();
    // 1 秒后开始淡出
    Future.delayed(const Duration(milliseconds: 1000), () {
      if (mounted) setState(() => _fading = true);
    });
    // 1.6 秒后跳身份选择页
    Future.delayed(const Duration(milliseconds: 1600), () {
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        PageRouteBuilder(
          transitionDuration: const Duration(milliseconds: 300),
          pageBuilder: (_, _, _) => const IdentityPicker(),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedOpacity(
      opacity: _fading ? 0.0 : 1.0,
      duration: const Duration(milliseconds: 500),
      child: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF168A5B), Color(0xFF2F5D50)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Logo
              Container(
                width: 108,
                height: 108,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(28),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.15),
                      blurRadius: 24,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: const Center(
                  child: Text(
                    '雪',
                    style: TextStyle(
                      fontSize: 64,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF168A5B),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 22),
              const Text(
                '雪宝医生',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                  letterSpacing: 2,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                '每日问诊 · 舌象观察 · 调养复盘',
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.white70,
                  letterSpacing: 1,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                '把中医调养变成每天做得到的小事',
                style: TextStyle(fontSize: 11, color: Colors.white54),
              ),
              const SizedBox(height: 60),
              SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation(
                    Colors.white.withValues(alpha: 0.7),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 身份选择页：患者端 / 医生端
class IdentityPicker extends StatelessWidget {
  const IdentityPicker({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Logo
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [Color(0xFF168A5B), Color(0xFF2F5D50)]),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: const Center(child: Text('雪', style: TextStyle(fontSize: 42, fontWeight: FontWeight.w800, color: Colors.white))),
              ),
              const SizedBox(height: 14),
              const Text('雪宝医生', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: Color(0xFF1F2733))),
              const SizedBox(height: 6),
              const Text('选择身份登录', style: TextStyle(fontSize: 13, color: Color(0xFF9AA5B5))),
              const SizedBox(height: 36),
              // 患者端
              _identityCard(
                context: context,
                icon: Icons.family_restroom,
                title: '患者端',
                subtitle: '家族健康管理 · AI问诊 · 健康档案',
                gradient: const [Color(0xFF2E7CF6), Color(0xFF4A90FF)],
                onTap: () => _enter(context, AppIdentity.patient),
              ),
              const SizedBox(height: 14),
              // 医生端
              _identityCard(
                context: context,
                icon: Icons.medical_services,
                title: '医生端',
                subtitle: '查看患者健康数据 · 在线问诊 · 发诊疗建议',
                gradient: const [Color(0xFF168A5B), Color(0xFF22C55E)],
                onTap: () => _enter(context, AppIdentity.doctor),
              ),
              const SizedBox(height: 30),
              const Text('Demo 模式，点击即登录', style: TextStyle(fontSize: 11, color: Color(0xFFB5BCC8))),
            ],
          ),
        ),
      ),
    );
  }

  void _enter(BuildContext context, AppIdentity id) {
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 300),
        pageBuilder: (_, _, _) => id.isDoctor ? const DoctorShell() : const MainShell(),
      ),
    );
  }

  Widget _identityCard({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String subtitle,
    required List<Color> gradient,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: gradient, begin: Alignment.topLeft, end: Alignment.bottomRight),
          borderRadius: BorderRadius.circular(18),
          boxShadow: [BoxShadow(color: gradient[0].withValues(alpha: 0.3), blurRadius: 16, offset: const Offset(0, 6))],
        ),
        child: Row(children: [
          Container(
            width: 52, height: 52,
            decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(14)),
            child: Icon(icon, color: Colors.white, size: 28),
          ),
          const SizedBox(width: 14),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.white)),
            const SizedBox(height: 2),
            Text(subtitle, style: TextStyle(fontSize: 11, color: Colors.white.withValues(alpha: 0.85))),
          ])),
          const Icon(Icons.arrow_forward_ios, color: Colors.white70, size: 16),
        ]),
      ),
    );
  }
}

