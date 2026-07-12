// 占位页面：用于展示产品完整度（家族群/健康档案/广场）
// 评委能看到整体产品蓝图，知道这不是"只有一个 AI 聊天"

import 'package:flutter/material.dart';

class PlaceholderScreen extends StatelessWidget {
  final String title;
  final String desc;
  final IconData icon;
  const PlaceholderScreen({
    super.key,
    required this.title,
    required this.desc,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: Text(title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
        backgroundColor: const Color(0xFF2E7CF6),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(30),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 96,
                height: 96,
                decoration: BoxDecoration(
                  color: const Color(0xFFEAF1FF),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Icon(icon, size: 48, color: const Color(0xFF2E7CF6)),
              ),
              const SizedBox(height: 20),
              Text(
                title,
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: Color(0xFF1F2733)),
              ),
              const SizedBox(height: 12),
              Text(
                desc,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 14, height: 1.6, color: Color(0xFF6B7685)),
              ),
              const SizedBox(height: 30),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF4E5),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.construction, size: 14, color: Color(0xFFE08E00)),
                    SizedBox(width: 6),
                    Text('Demo 阶段 · 架构已预留', style: TextStyle(fontSize: 12, color: Color(0xFFE08E00))),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
