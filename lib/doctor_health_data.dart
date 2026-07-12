// 医生端 · 健康数据总览页
// 查看所有患者健康趋势 + 高危预警

import 'package:flutter/material.dart';
import 'doctor_patient_list.dart';

class DoctorHealthData extends StatelessWidget {
  const DoctorHealthData({super.key});

  @override
  Widget build(BuildContext context) {
    final patients = doctorPatients;
    final highRisk = patients.where((p) => p.riskLevel == 2).toList();
    final watch = patients.where((p) => p.riskLevel == 1).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: const Text('健康数据', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
        backgroundColor: const Color(0xFF168A5B),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          // 总览卡
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Color(0xFF168A5B), Color(0xFF22C55E)], begin: Alignment.topLeft, end: Alignment.bottomRight),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('今日健康总览', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Colors.white)),
              const SizedBox(height: 10),
              Row(children: [
                _overview('在管患者', '${patients.length}', Icons.people),
                _overview('高危预警', '${highRisk.length}', Icons.warning),
                _overview('需关注', '${watch.length}', Icons.visibility),
                _overview('异常指标', '3', Icons.trending_up),
              ]),
            ]),
          ),
          const SizedBox(height: 14),
          // 高危预警列表
          if (highRisk.isNotEmpty) ...[
            const Text('高危预警', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Color(0xFF1F2733))),
            const SizedBox(height: 8),
            ...highRisk.map((p) => _alertCard(p)),
            const SizedBox(height: 14),
          ],
          // 需关注
          if (watch.isNotEmpty) ...[
            const Text('需关注', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Color(0xFF1F2733))),
            const SizedBox(height: 8),
            ...watch.map((p) => _watchCard(p)),
            const SizedBox(height: 14),
          ],
          // 全部患者血压趋势
          const Text('患者血压趋势', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Color(0xFF1F2733))),
          const SizedBox(height: 8),
          ...patients.map((p) => _trendCard(p)),
        ],
      ),
    );
  }

  Widget _overview(String label, String value, IconData icon) {
    return Expanded(child: Column(children: [
      Icon(icon, color: Colors.white.withValues(alpha: 0.85), size: 20),
      const SizedBox(height: 4),
      Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.white)),
      const SizedBox(height: 2),
      Text(label, style: TextStyle(fontSize: 10, color: Colors.white.withValues(alpha: 0.85))),
    ]));
  }

  Widget _alertCard(dynamic p) {
    final last = p.history.first;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFFFFCDD2), width: 1.2)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          CircleAvatar(radius: 16, backgroundColor: p.color, child: Text(p.avatar, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600))),
          const SizedBox(width: 8),
          Expanded(child: Text(p.name, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Color(0xFF1F2733)))),
          Container(padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2), decoration: BoxDecoration(color: const Color(0xFFE5484D), borderRadius: BorderRadius.circular(4)), child: const Text('高危', style: TextStyle(fontSize: 10, color: Colors.white, fontWeight: FontWeight.w700))),
        ]),
        const SizedBox(height: 8),
        Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6), decoration: BoxDecoration(color: const Color(0xFFFFF0F0), borderRadius: BorderRadius.circular(6)), child: Row(children: [
          const Icon(Icons.warning_amber, size: 14, color: Color(0xFFE5484D)),
          const SizedBox(width: 4),
          Expanded(child: Text('最近血压 ${last.sys}/${last.dia} mmHg 偏高（${last.time}）', style: const TextStyle(fontSize: 12, color: Color(0xFFE5484D)))),
        ])),
        const SizedBox(height: 6),
        Text('建议：加强监测，调整用药方案，2周后复查', style: const TextStyle(fontSize: 11, color: Color(0xFF6B7685))),
      ]),
    );
  }

  Widget _watchCard(dynamic p) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFFFFE0B2), width: 1)),
      child: Row(children: [
        CircleAvatar(radius: 16, backgroundColor: p.color, child: Text(p.avatar, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600))),
        const SizedBox(width: 8),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(p.name, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF1F2733))),
          Text(p.mainIssue, style: const TextStyle(fontSize: 11, color: Color(0xFF9AA5B5))),
        ])),
        Container(padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2), decoration: BoxDecoration(color: const Color(0xFFFFF4E5), borderRadius: BorderRadius.circular(4)), child: const Text('关注', style: TextStyle(fontSize: 10, color: Color(0xFFE08E00), fontWeight: FontWeight.w600))),
      ]),
    );
  }

  Widget _trendCard(dynamic p) {
    final history = p.history as List;
    // 简易文本趋势
    final sysValues = history.map((h) => h.sys).toList();
    final latest = sysValues.isNotEmpty ? sysValues.first : '-';
    final oldest = sysValues.isNotEmpty ? sysValues.last : '-';
    final trend = (int.tryParse(latest) ?? 0) - (int.tryParse(oldest) ?? 0);
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          CircleAvatar(radius: 14, backgroundColor: p.color, child: Text(p.avatar, style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600))),
          const SizedBox(width: 8),
          Expanded(child: Text(p.name, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF1F2733)))),
          Text('最近: ${latest} mmHg', style: const TextStyle(fontSize: 11, color: Color(0xFF2E7CF6), fontWeight: FontWeight.w600)),
        ]),
        const SizedBox(height: 8),
        Row(children: [
          Text('血压变化：$oldest → $latest mmHg', style: const TextStyle(fontSize: 11, color: Color(0xFF6B7685))),
          const Spacer(),
          if (trend > 0)
            Row(children: [const Icon(Icons.arrow_upward, size: 12, color: Color(0xFFE5484D)), Text('+$trend', style: const TextStyle(fontSize: 11, color: Color(0xFFE5484D), fontWeight: FontWeight.w600))])
          else if (trend < 0)
            Row(children: [const Icon(Icons.arrow_downward, size: 12, color: Color(0xFF22C55E)), Text('$trend', style: const TextStyle(fontSize: 11, color: Color(0xFF22C55E), fontWeight: FontWeight.w600))])
          else
            const Text('稳定', style: TextStyle(fontSize: 11, color: Color(0xFF9AA5B5))),
        ]),
      ]),
    );
  }
}
