import 'package:flutter/material.dart';

import 'app_bus.dart';
import 'life_advice_service.dart';

class WeeklyReportScreen extends StatefulWidget {
  const WeeklyReportScreen({super.key});

  @override
  State<WeeklyReportScreen> createState() => _WeeklyReportScreenState();
}

class _WeeklyReportScreenState extends State<WeeklyReportScreen> {
  bool _shared = false;

  void _shareToFamily() {
    AppBus.instance.shareToFamily(
      SharedMsg(
        SharedMsgType.weeklyReport,
        '家庭健康周报',
        '本周共记录 18 条健康数据，发现 2 个需关注趋势：爸爸血压偏高、爷爷空腹血糖偏高；全家打卡完成率 86%。',
        '建议周日复查血压/血糖；晚餐继续低盐低糖；奶奶步数达标，可作为家庭榜样。',
        const Color(0xFF168A5B),
      ),
    );
    setState(() => _shared = true);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('家庭健康周报已转发到家族群'),
        behavior: SnackBarBehavior.floating,
        duration: Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: const Text(
          '家庭健康周报',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
        ),
        backgroundColor: const Color(0xFF2E7CF6),
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          TextButton.icon(
            onPressed: _shared ? null : _shareToFamily,
            icon: Icon(
              _shared ? Icons.check_circle : Icons.ios_share,
              size: 16,
              color: Colors.white,
            ),
            label: Text(
              _shared ? '已转发' : '转家族群',
              style: const TextStyle(fontSize: 12, color: Colors.white),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          _heroCard(),
          const SizedBox(height: 12),
          _section(
            icon: Icons.warning_amber_rounded,
            color: const Color(0xFFE5484D),
            title: '本周重点关注',
            children: const [
              _ReportLine('爸爸血压 146/92 mmHg，连续 3 次偏高，建议周日复查。'),
              _ReportLine('爷爷空腹血糖 6.3 mmol/L，处于糖尿病前期风险区间。'),
              _ReportLine('家庭盐分和夜宵摄入偏高，影响血压与血脂管理。'),
            ],
          ),
          const SizedBox(height: 12),
          _section(
            icon: Icons.spa_outlined,
            color: const Color(0xFF7C4DFF),
            title: '中医健康观察',
            children: const [
              _ReportLine('本周舌象追踪 4 次，客观特征整体稳定。'),
              _ReportLine('中医自评提示：气虚/气郁线索较多，建议优先改善睡眠和压力管理。'),
              _ReportLine('仅作健康管理提示，不作体质诊断，不替代中医师面诊。'),
            ],
          ),
          const SizedBox(height: 12),
          _section(
            icon: Icons.family_restroom,
            color: const Color(0xFF22C55E),
            title: '家庭协作',
            children: const [
              _ReportLine('亲情打卡 6/7 天，完成率 86%。'),
              _ReportLine('奶奶本周平均步数 6,200，达标 5 天。'),
              _ReportLine('建议由妈妈发起周日复查提醒，家族群同步结果。'),
            ],
          ),
          const SizedBox(height: 12),
          _actionPlan(),
        ],
      ),
    );
  }

  Widget _heroCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF2E7CF6), Color(0xFF31A66A)],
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
              Icon(Icons.insights_outlined, color: Colors.white, size: 20),
              SizedBox(width: 8),
              Text(
                '2026/07/06 - 07/12',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Text(
            '家庭健康评分 82',
            style: TextStyle(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '比上周 +4 · 数据完整度 91% · 2 个趋势需关注',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.82),
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              _metric('记录', '18'),
              _metric('预警', '2'),
              _metric('打卡', '86%'),
              _metric('用药', '93%'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _metric(String label, String value) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.72),
                fontSize: 10,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _section({
    required IconData icon,
    required Color color,
    required String title,
    required List<Widget> children,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 17, color: color),
              const SizedBox(width: 6),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ...children,
        ],
      ),
    );
  }

  Widget _actionPlan() {
    final advices = LifeAdviceService.generate(LifeAdviceService.buildProfile());
    final topAdvice = advices.expand((g) => g.items).take(4).toList();
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFEAF1FF),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.task_alt, size: 17, color: Color(0xFF2E7CF6)),
              SizedBox(width: 6),
              Text(
                '下周行动计划',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF2E7CF6),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          for (var i = 0; i < topAdvice.length; i++)
            _suggestion('${i + 1}', topAdvice[i]),
        ],
      ),
    );
  }

  Widget _suggestion(String index, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$index. ',
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: Color(0xFF2E7CF6),
            ),
          ),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 13,
                height: 1.45,
                color: Color(0xFF1F2733),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ReportLine extends StatelessWidget {
  final String text;
  const _ReportLine(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '• ',
            style: TextStyle(fontSize: 13, color: Color(0xFF6B7685)),
          ),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 13,
                height: 1.45,
                color: Color(0xFF1F2733),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
