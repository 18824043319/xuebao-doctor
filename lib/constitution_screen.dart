import 'package:flutter/material.dart';
import 'app_bus.dart';
import 'constitution_plan_screen.dart';

class _ConstitutionItem {
  final String label;
  final String type;
  const _ConstitutionItem(this.label, this.type);
}

const _items = [
  _ConstitutionItem('容易疲劳', '气虚'),
  _ConstitutionItem('少气懒言', '气虚'),
  _ConstitutionItem('怕冷手脚凉', '阳虚'),
  _ConstitutionItem('喜热饮', '阳虚'),
  _ConstitutionItem('口干咽燥', '阴虚'),
  _ConstitutionItem('睡眠浅多梦', '阴虚'),
  _ConstitutionItem('大便黏滞', '痰湿'),
  _ConstitutionItem('舌苔厚腻', '痰湿'),
  _ConstitutionItem('口苦口黏', '湿热'),
  _ConstitutionItem('易长痘', '湿热'),
  _ConstitutionItem('压力大易叹气', '气郁'),
  _ConstitutionItem('胸胁胀闷', '气郁'),
];

class ConstitutionScreen extends StatefulWidget {
  const ConstitutionScreen({super.key});

  @override
  State<ConstitutionScreen> createState() => _ConstitutionScreenState();
}

class _ConstitutionScreenState extends State<ConstitutionScreen> {
  final _selected = <String>{'容易疲劳', '怕冷手脚凉', '压力大易叹气'};

  @override
  Widget build(BuildContext context) {
    final ranked = _rankTypes();
    final top = ranked.isEmpty ? '待评估' : ranked.first.key;
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: const Text(
          '中医体质自评',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
        ),
        backgroundColor: const Color(0xFF2E7CF6),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          _hero(top, ranked),
          const SizedBox(height: 12),
          _questionCard(),
          const SizedBox(height: 12),
          _resultCard(ranked),
          const SizedBox(height: 12),
          _safetyCard(),
        ],
      ),
    );
  }

  Widget _hero(String top, List<MapEntry<String, int>> ranked) {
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
              Icon(Icons.spa_outlined, color: Colors.white, size: 20),
              SizedBox(width: 8),
              Text(
                '望诊 + 问诊 + 调理建议',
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
            ranked.isEmpty ? '选择状态后生成倾向提示' : '当前关注：$top 倾向',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            '参考中医健康管理流程做演示，不替代执业中医师面诊辨证。',
            style: TextStyle(color: Colors.white70, fontSize: 12, height: 1.5),
          ),
        ],
      ),
    );
  }

  Widget _questionCard() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '最近 2 周常见状态',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _items.map((item) {
              final selected = _selected.contains(item.label);
              return FilterChip(
                label: Text(item.label, style: const TextStyle(fontSize: 12)),
                selected: selected,
                selectedColor: const Color(0xFFEAF1FF),
                checkmarkColor: const Color(0xFF2E7CF6),
                side: BorderSide(
                  color: selected
                      ? const Color(0xFF2E7CF6)
                      : const Color(0xFFE6EAF0),
                ),
                onSelected: (v) {
                  setState(() {
                    if (v) {
                      _selected.add(item.label);
                    } else {
                      _selected.remove(item.label);
                    }
                  });
                },
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _resultCard(List<MapEntry<String, int>> ranked) {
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
              const Text(
                '自评报告',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
              ),
              const Spacer(),
              Text(
                '${_selected.length} 项',
                style: const TextStyle(fontSize: 12, color: Color(0xFF9AA5B5)),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (ranked.isEmpty)
            const Text(
              '请至少选择 1 项状态。',
              style: TextStyle(fontSize: 13, color: Color(0xFF6B7685)),
            )
          else ...[
            ...ranked.take(3).map((e) => _scoreRow(e.key, e.value)),
            const SizedBox(height: 12),
            Text(
              _adviceFor(ranked.first.key),
              style: const TextStyle(
                fontSize: 13,
                height: 1.6,
                color: Color(0xFF1F2733),
              ),
            ),
            const SizedBox(height: 12),
            _followUpCard(ranked.first.key),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _shareToFamily(ranked),
                    icon: const Icon(Icons.share, size: 15),
                    label: const Text('转发家族群', style: TextStyle(fontSize: 12)),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFF7C4DFF),
                      side: const BorderSide(color: Color(0xFF7C4DFF)),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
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
                        builder: (_) =>
                            ConstitutionPlanScreen(topType: ranked.first.key),
                      ),
                    ),
                    icon: const Icon(Icons.calendar_month_outlined, size: 15),
                    label: const Text('7 天计划', style: TextStyle(fontSize: 12)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF2E7CF6),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _followUpCard(String topType) {
    final questions = _followUpQuestions(topType);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF5F7FA),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE6EAF0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.forum_outlined, size: 15, color: Color(0xFF2E7CF6)),
              SizedBox(width: 6),
              Text(
                '下一步追问',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ...questions.map(
            (q) => Padding(
              padding: const EdgeInsets.only(bottom: 5),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '• ',
                    style: TextStyle(fontSize: 12, color: Color(0xFF6B7685)),
                  ),
                  Expanded(
                    child: Text(
                      q,
                      style: const TextStyle(
                        fontSize: 12,
                        height: 1.4,
                        color: Color(0xFF1F2733),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<String> _followUpQuestions(String type) {
    switch (type) {
      case '阳虚':
        return const ['最近是否更容易疲劳？', '是否喜欢热饮、怕吹空调？', '睡眠和大便是否规律？'];
      case '湿热':
      case '痰湿':
        return const ['是否熬夜较多？', '是否爱吃辛辣、油炸或甜食？', '大便是否黏滞或不爽？'];
      case '气郁':
        return const ['最近压力主要来自哪里？', '睡眠是否变浅或多梦？', '是否胸闷、叹气或食欲下降？'];
      default:
        return const ['症状出现多久了？', '饮食、睡眠、运动最近有什么变化？', '是否有既往病史或正在用药？'];
    }
  }

  Widget _scoreRow(String type, int score) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          SizedBox(
            width: 52,
            child: Text(
              type,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
            ),
          ),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: (score / 4).clamp(0.12, 1.0),
                minHeight: 8,
                backgroundColor: const Color(0xFFEAF1FF),
                valueColor: const AlwaysStoppedAnimation(Color(0xFF2E7CF6)),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '$score',
            style: const TextStyle(fontSize: 12, color: Color(0xFF6B7685)),
          ),
        ],
      ),
    );
  }

  Widget _safetyCard() {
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
              '体质辨识需要望闻问切综合判断。本 Demo 只展示产品流程和健康建议，不做诊断、不开方。',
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

  List<MapEntry<String, int>> _rankTypes() {
    final score = <String, int>{};
    for (final item in _items.where((i) => _selected.contains(i.label))) {
      score[item.type] = (score[item.type] ?? 0) + 1;
    }
    final ranked = score.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return ranked;
  }

  String _adviceFor(String type) {
    switch (type) {
      case '气虚':
        return '调理建议：优先保证睡眠和三餐规律，运动从快走、八段锦等低强度开始，避免突然高强度消耗。';
      case '阳虚':
        return '调理建议：注意腹部和下肢保暖，少喝冰饮，运动后及时擦汗换衣；长期怕冷明显建议面诊评估。';
      case '阴虚':
        return '调理建议：减少熬夜和辛辣刺激，建立固定睡前放松流程；若口干盗汗明显或长期失眠需就医。';
      case '痰湿':
        return '调理建议：少甜饮、少油腻夜宵，增加日常步数，记录体重和腰围变化。';
      case '湿热':
        return '调理建议：减少酒精、油炸、重口味饮食，保持排便规律；皮肤或口苦长期明显建议就医。';
      case '气郁':
        return '调理建议：记录压力来源，安排固定运动和放松时间；若情绪低落持续超过两周，请寻求专业帮助。';
      default:
        return '调理建议：保持规律作息、均衡饮食和适度运动，并持续观察变化。';
    }
  }

  void _shareToFamily(List<MapEntry<String, int>> ranked) {
    final top = ranked.take(2).map((e) => e.key).join('、');
    AppBus.instance.shareToFamily(
      SharedMsg(
        SharedMsgType.constitution,
        '中医体质自评结果',
        '当前关注方向：$top。已选 ${_selected.length} 项状态，建议结合调理方案持续观察。',
        _adviceFor(ranked.first.key),
        const Color(0xFF7C4DFF),
      ),
    );
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('已转发到家族群'),
        duration: Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
