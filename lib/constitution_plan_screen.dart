import 'package:flutter/material.dart';

class ConstitutionPlanScreen extends StatelessWidget {
  final String topType;
  const ConstitutionPlanScreen({super.key, required this.topType});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: const Text(
          '7 天调理计划',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
        ),
        backgroundColor: const Color(0xFF2E7CF6),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          _hero(),
          const SizedBox(height: 12),
          ..._days().asMap().entries.map((e) => _dayCard(e.key + 1, e.value)),
          const SizedBox(height: 12),
          _safety(),
        ],
      ),
    );
  }

  Widget _hero() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF2E7CF6), Color(0xFF7C4DFF)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.calendar_month_outlined,
                size: 20,
                color: Colors.white,
              ),
              SizedBox(width: 8),
              Text(
                '中医健康管理计划',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            '当前方向：$topType',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '目标：改善疲劳、睡眠、压力和饮食节律。计划只做生活方式建议，不开方。',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.82),
              fontSize: 12,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  List<String> _days() {
    return const [
      '早睡 30 分钟，晚餐少油少盐，记录今日疲劳程度。',
      '饭后散步 20 分钟，减少冰饮和甜饮。',
      '记录睡眠时长、醒来次数和情绪压力来源。',
      '晚餐七分饱，观察腹胀、大便和口干口苦变化。',
      '做 10 分钟拉伸或八段锦，避免突然高强度运动。',
      '复盘血压、血糖、步数和用药完成情况。',
      '生成家庭健康周报，把需复查项目转发家族群。',
    ];
  }

  Widget _dayCard(int day, String text) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: const Color(0xFFEAF1FF),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Center(
              child: Text(
                'D$day',
                style: const TextStyle(
                  fontSize: 12,
                  color: Color(0xFF2E7CF6),
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 13,
                height: 1.5,
                color: Color(0xFF1F2733),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _safety() {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF4E5),
        borderRadius: BorderRadius.circular(8),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.warning_amber_rounded, size: 16, color: Color(0xFFE08E00)),
          SizedBox(width: 6),
          Expanded(
            child: Text(
              '本计划仅用于健康管理演示；若症状明显、持续加重或正在用药，请咨询医生或执业中医师。',
              style: TextStyle(
                fontSize: 11,
                color: Color(0xFF8A5A00),
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
