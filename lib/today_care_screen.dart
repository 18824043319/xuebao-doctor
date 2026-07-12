import 'package:flutter/material.dart';

import 'app_bus.dart';
import 'constitution_screen.dart';
import 'life_advice_screen.dart';
import 'tongue_screen.dart';
import 'weekly_report_screen.dart';

class TodayCareScreen extends StatelessWidget {
  const TodayCareScreen({super.key});

  void _shareDailyPlan(BuildContext context) {
    AppBus.instance.shareToFamily(
      SharedMsg(
        SharedMsgType.systemInfo,
        '今日调养计划',
        '今日重点：气虚调养、血压观察、饭后散步 20 分钟、23:00 前入睡。',
        '这是一份生活调养计划，仅用于日常记录和家人提醒。',
        const Color(0xFF168A5B),
      ),
    );
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('今日调养计划已同步到家族群'),
        behavior: SnackBarBehavior.floating,
        duration: Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F8F5),
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: 220,
            backgroundColor: const Color(0xFF168A5B),
            foregroundColor: Colors.white,
            automaticallyImplyLeading: false,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF168A5B), Color(0xFF2E7CF6)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(18, 26, 18, 18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          '雪宝医生',
                          style: TextStyle(color: Colors.white70, fontSize: 13),
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          '今日调养',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 30,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '气虚偏阳虚 · 血压需观察 · 睡眠需稳定',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.84),
                            fontSize: 13,
                          ),
                        ),
                        const Spacer(),
                        Row(
                          children: [
                            _heroMetric('健康分', '82'),
                            _heroMetric('待完成', '3'),
                            _heroMetric('家人关注', '2'),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          SliverList(
            delegate: SliverChildListDelegate([
              const SizedBox(height: 12),
              _processCard(context),
              const SizedBox(height: 12),
              _todayTasks(context),
              const SizedBox(height: 12),
              _observationCard(context),
              const SizedBox(height: 12),
              _familyCard(context),
              const SizedBox(height: 24),
            ]),
          ),
        ],
      ),
    );
  }

  Widget _heroMetric(String label, String value) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(vertical: 9),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 17,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.74),
                fontSize: 10,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _processCard(BuildContext context) {
    return _panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '望闻问切主线',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: Color(0xFF1F2733),
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            '先问诊，再采舌象，最后生成生活调养方案。只做日常管理，不做诊断和开方。',
            style: TextStyle(
              fontSize: 12,
              height: 1.5,
              color: Color(0xFF6B7685),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              _flowStep('问', '体质自评', const Color(0xFF168A5B)),
              _flowLine(),
              _flowStep('望', '舌象采集', const Color(0xFF7C4DFF)),
              _flowLine(),
              _flowStep('养', '调养计划', const Color(0xFFE08E00)),
            ],
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ConstitutionScreen()),
              ),
              icon: const Icon(Icons.spa_outlined, size: 17),
              label: const Text(
                '开始问诊',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF168A5B),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                elevation: 0,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _todayTasks(BuildContext context) {
    return _panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text(
                '今日三件事',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
              ),
              const Spacer(),
              GestureDetector(
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const LifeAdviceScreen()),
                ),
                child: const Text(
                  '查看建议',
                  style: TextStyle(
                    fontSize: 12,
                    color: Color(0xFF168A5B),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _task(
            Icons.restaurant_outlined,
            '晚餐少盐少糖',
            '血压和血糖都需要稳住，不靠猛控，靠连续记录。',
            const Color(0xFFE08E00),
          ),
          _task(
            Icons.directions_walk,
            '饭后散步 20 分钟',
            '低强度即可，今天不做剧烈运动。',
            const Color(0xFF22C55E),
          ),
          _task(
            Icons.bedtime_outlined,
            '23:00 前入睡',
            '气虚/气郁线索较多，先把睡眠节律拉回来。',
            const Color(0xFF7C4DFF),
          ),
        ],
      ),
    );
  }

  Widget _observationCard(BuildContext context) {
    return _panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '今日观察',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _obs(
                  '舌象',
                  '淡红 · 薄白',
                  Icons.camera_alt_outlined,
                  const Color(0xFF7C4DFF),
                  () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const TongueScreen()),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _obs(
                  '血压',
                  '146/92',
                  Icons.favorite_outline,
                  const Color(0xFFE5484D),
                  () {},
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _obs(
                  '血糖',
                  '6.3',
                  Icons.water_drop_outlined,
                  const Color(0xFFE08E00),
                  () {},
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _obs(
                  '用药',
                  '2/3',
                  Icons.medication_liquid_outlined,
                  const Color(0xFF2E7CF6),
                  () {},
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _familyCard(BuildContext context) {
    return _panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '家庭协作',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          const Text(
            '把调养任务同步给家人，晚饭后一起完成散步和复测提醒。',
            style: TextStyle(
              fontSize: 12,
              height: 1.5,
              color: Color(0xFF6B7685),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _shareDailyPlan(context),
                  icon: const Icon(Icons.ios_share, size: 16),
                  label: const Text('同步家族群', style: TextStyle(fontSize: 12)),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF168A5B),
                    side: const BorderSide(color: Color(0xFF168A5B)),
                    padding: const EdgeInsets.symmetric(vertical: 11),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const WeeklyReportScreen(),
                    ),
                  ),
                  icon: const Icon(Icons.insights_outlined, size: 16),
                  label: const Text('看周报', style: TextStyle(fontSize: 12)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2E7CF6),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 11),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    elevation: 0,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _panel({required Widget child}) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE8EEE9)),
      ),
      child: child,
    );
  }

  Widget _flowStep(String mark, String label, Color color) {
    return Column(
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Text(
              mark,
              style: TextStyle(
                fontSize: 16,
                color: color,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ),
        const SizedBox(height: 5),
        Text(
          label,
          style: const TextStyle(fontSize: 11, color: Color(0xFF6B7685)),
        ),
      ],
    );
  }

  Widget _flowLine() {
    return Expanded(
      child: Container(
        height: 1,
        margin: const EdgeInsets.only(bottom: 22, left: 8, right: 8),
        color: const Color(0xFFE6EAF0),
      ),
    );
  }

  Widget _task(IconData icon, String title, String desc, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 17, color: color),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1F2733),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  desc,
                  style: const TextStyle(
                    fontSize: 11,
                    height: 1.45,
                    color: Color(0xFF6B7685),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _obs(
    String label,
    String value,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: const Color(0xFFF6F8F5),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 16, color: color),
            const SizedBox(height: 8),
            Text(
              label,
              style: const TextStyle(fontSize: 11, color: Color(0xFF6B7685)),
            ),
            const SizedBox(height: 2),
            Text(
              value,
              style: TextStyle(
                fontSize: 14,
                color: color,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
