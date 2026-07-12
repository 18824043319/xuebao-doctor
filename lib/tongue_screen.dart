// 舌诊自测页（升级版：望闻问切分步引导 + 长期追踪）
// 依据中医"望闻问切"四诊思路，一步步引导用户完成自测
// 规则：只做客观视觉描述 + 安全提示，绝不诊断疾病或判断体质
// 长期追踪：每次识别结果记入历史，可查看历史记录 + 与上次对比

import 'package:flutter/material.dart';
import 'app_bus.dart';

class _TongueRecord {
  final DateTime time;
  final String colorDesc; // 舌色
  final String coatingDesc; // 舌苔
  final String moisture; // 湿润度
  final String? warning; // 需就医提示（如有）
  const _TongueRecord(
    this.time,
    this.colorDesc,
    this.coatingDesc,
    this.moisture,
    this.warning,
  );
}

// 全局内存态历史（Demo 阶段；正式版云端同步三端）
final _history = <_TongueRecord>[
  _TongueRecord(DateTime(2026, 6, 28, 9, 0), '淡红', '薄白', '适中', null),
  _TongueRecord(DateTime(2026, 7, 5, 9, 15), '偏淡', '薄白略多', '偏润', null),
  _TongueRecord(DateTime(2026, 7, 11, 9, 0), '淡红', '薄白', '适中', null),
];

class TongueScreen extends StatefulWidget {
  const TongueScreen({super.key});

  @override
  State<TongueScreen> createState() => _TongueScreenState();
}

class _TongueScreenState extends State<TongueScreen> {
  // 当前步骤：0=望, 1=闻, 2=问, 3=结果
  int _step = 0;
  bool _loading = false;

  // 望诊结果
  String _tongueColor = '';
  String _tongueCoating = '';
  String _tongueMoisture = '';

  // 闻诊选择
  String _voiceFeature = ''; // 声音特征
  String _breathFeature = ''; // 口气特征

  // 问诊选择
  final _selectedSymptoms = <String>{};

  // 最终结果
  String _result = '';

  static const _tongueColors = ['淡红', '偏淡', '偏红', '暗红', '紫暗'];
  static const _coatings = ['薄白', '薄白略多', '白厚', '黄薄', '黄厚', '剥苔'];
  static const _moistures = ['适中', '偏润', '偏干', '水滑'];

  static const _voiceOptions = [
    ('声音洪亮', '正常'),
    ('声低懒言', '气虚'),
    ('声音嘶哑', '肺气不宣'),
    ('少气乏力', '气虚'),
  ];

  static const _breathOptions = [
    ('口气清新', '正常'),
    ('口苦', '肝胆湿热'),
    ('口臭', '胃热/食积'),
    ('口干不欲饮', '阴虚/瘀血'),
    ('口干欲饮', '津伤/热证'),
  ];

  static const _symptomOptions = [
    ('怕冷手脚凉', '阳虚/气虚'),
    ('容易疲劳', '气虚'),
    ('睡眠浅多梦', '气郁/阴虚'),
    ('口干口苦', '湿热/阴虚'),
    ('饭后腹胀', '脾胃虚弱'),
    ('大便黏滞', '湿热/痰湿'),
    ('压力大易叹气', '气郁'),
    ('舌苔厚腻', '痰湿/湿热'),
  ];

  void _simulateCapture() {
    setState(() => _loading = true);
    Future.delayed(const Duration(milliseconds: 800), () {
      setState(() {
        _loading = false;
        _tongueColor = '淡红';
        _tongueCoating = '薄白';
        _tongueMoisture = '适中';
      });
    });
  }

  void _next() {
    if (_step < 3) {
      if (_step == 2) {
        // 问诊完成，生成结果
        _result = _generateResult();
      }
      setState(() => _step++);
    }
  }

  void _prev() {
    if (_step > 0) setState(() => _step--);
  }

  void _reset() {
    setState(() {
      _step = 0;
      _tongueColor = '';
      _tongueCoating = '';
      _tongueMoisture = '';
      _voiceFeature = '';
      _breathFeature = '';
      _selectedSymptoms.clear();
      _result = '';
    });
  }

  String _generateResult() {
    final now = DateTime.now();
    final last = _history.isNotEmpty ? _history.last : null;
    _history.add(_TongueRecord(now, _tongueColor, _tongueCoating, _tongueMoisture, null));

    final b = StringBuffer();

    // 望诊总结
    b.writeln('## 望诊');
    b.writeln('- 舌色：$_tongueColor');
    b.writeln('- 舌苔：$_tongueCoating');
    b.writeln('- 湿润度：$_tongueMoisture\n');

    // 闻诊总结
    b.writeln('## 闻诊');
    b.writeln('- 声音：$_voiceFeature');
    b.writeln('- 口气：$_breathFeature\n');

    // 问诊总结
    b.writeln('## 问诊');
    if (_selectedSymptoms.isEmpty) {
      b.writeln('- 无明显不适自评\n');
    } else {
      for (final s in _selectedSymptoms) {
        b.writeln('- $s');
      }
      b.writeln();
    }

    // 综合提示
    final score = <String, int>{};
    for (final option in _symptomOptions.where((o) => _selectedSymptoms.contains(o.$1))) {
      for (final type in option.$2.split('/')) {
        score[type] = (score[type] ?? 0) + 1;
      }
    }
    final ranked = score.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    final top = ranked.take(2).map((e) => e.key).join('、');

    b.writeln('## 综合提示');
    if (top.isNotEmpty) {
      b.writeln('从四诊线索看，当前更值得关注的方向是：**$top**。这不是体质诊断，只是健康管理优先级提示。');
    } else {
      b.writeln('各项指标基本正常，建议保持规律作息和健康饮食。');
    }
    b.writeln();

    // 调理建议
    b.writeln('## 调理建议');
    if (score.containsKey('气虚')) {
      b.writeln('- 气虚相关：保持规律作息，避免连续熬夜；运动从快走、八段锦等低强度开始。');
    }
    if (score.containsKey('阳虚')) {
      b.writeln('- 阳虚相关：注意腹部和下肢保暖，少喝冰饮，避免大汗后受凉。');
    }
    if (score.containsKey('脾胃虚弱')) {
      b.writeln('- 脾胃相关：晚餐少油腻，细嚼慢咽，记录腹胀与饮食的关系。');
    }
    if (score.containsKey('湿热') || score.containsKey('痰湿')) {
      b.writeln('- 湿热/痰湿相关：减少甜饮、酒精、油炸夜宵，增加日常步数和饮水。');
    }
    if (score.containsKey('气郁') || score.containsKey('阴虚')) {
      b.writeln('- 情志/阴虚相关：固定睡前放松流程，减少睡前刷屏，若长期失眠需就医评估。');
    }
    b.writeln();

    // 与上次对比
    if (last != null) {
      b.writeln('## 与上次对比');
      final diffs = <String>[];
      if (last.colorDesc != _tongueColor) diffs.add('舌色：${last.colorDesc} → $_tongueColor');
      if (last.coatingDesc != _tongueCoating) diffs.add('舌苔：${last.coatingDesc} → $_tongueCoating');
      if (last.moisture != _tongueMoisture) diffs.add('湿润度：${last.moisture} → $_tongueMoisture');
      if (diffs.isEmpty) {
        b.writeln('与上次（${_fmt(last.time)}）相比，客观特征无明显变化。');
      } else {
        b.writeln('与上次（${_fmt(last.time)}）相比：');
        for (final d in diffs) b.writeln('- $d');
      }
      b.writeln();
    }

    b.writeln('## 安全提示');
    b.writeln('⚠️ 本功能**仅作客观描述演示**，不能凭舌象诊断疾病，也不能判断中医体质。');
    b.writeln('- 中医体质辨识需由执业中医师面诊望闻问切综合判断；');
    b.writeln('- 若有持续不适，请尽快就医。\n');
    b.writeln('> 本内容仅用于功能演示和健康科普，不能替代医生面诊、检查、诊断或治疗。');
    return b.toString();
  }

  String _fmt(DateTime t) {
    return '${t.month}/${t.day} ${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
  }

  void _shareToFamily() {
    AppBus.instance.shareToFamily(
      SharedMsg(
        SharedMsgType.constitution,
        '舌象追踪结果',
        '最近舌象记录（${_fmt(DateTime.now())}）：舌色$_tongueColor、舌苔$_tongueCoating、湿润度$_tongueMoisture。声音$_voiceFeature，口气$_breathFeature。',
        '本功能仅做客观描述，不诊断疾病。中医体质辨识需由执业中医师面诊综合判断。',
        const Color(0xFF7C4DFF),
      ),
    );
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('已转发到家族群'), duration: Duration(seconds: 2), behavior: SnackBarBehavior.floating),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: const Text('中医自测 · 望闻问切', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
        backgroundColor: const Color(0xFF2E7CF6),
        foregroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => Navigator.pop(context)),
        actions: [
          IconButton(
            icon: const Icon(Icons.history, size: 20),
            onPressed: _showHistory,
            tooltip: '历史追踪',
          ),
        ],
      ),
      body: Column(
        children: [
          _stepIndicator(),
          Expanded(child: _stepContent()),
          _bottomBar(),
        ],
      ),
    );
  }

  // 顶部步骤进度条
  Widget _stepIndicator() {
    const steps = ['望', '闻', '问', '果'];
    const stepNames = ['望诊', '闻诊', '问诊', '结果'];
    const stepIcons = [Icons.visibility_outlined, Icons.hearing_outlined, Icons.question_answer_outlined, Icons.assignment_outlined];
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      color: Colors.white,
      child: Row(
        children: List.generate(steps.length * 2 - 1, (i) {
          if (i.isOdd) {
            // 连接线
            final completed = i ~/ 2 < _step;
            return Expanded(
              child: Container(
                height: 3,
                margin: const EdgeInsets.symmetric(horizontal: 2),
                decoration: BoxDecoration(
                  color: completed ? const Color(0xFF2E7CF6) : const Color(0xFFE6EAF0),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            );
          }
          final idx = i ~/ 2;
          final current = idx == _step;
          final completed = idx < _step;
          final color = current
              ? const Color(0xFF2E7CF6)
              : (completed ? const Color(0xFF22C55E) : const Color(0xFFB5BCC8));
          return GestureDetector(
            onTap: () {
              if (idx < _step) setState(() => _step = idx);
            },
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: current ? color : (completed ? color : Colors.white),
                    shape: BoxShape.circle,
                    border: Border.all(color: color, width: 2),
                  ),
                  child: Icon(
                    completed ? Icons.check : stepIcons[idx],
                    size: 18,
                    color: current ? Colors.white : (completed ? Colors.white : color),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  stepNames[idx],
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: current ? FontWeight.w700 : FontWeight.normal,
                    color: current ? const Color(0xFF2E7CF6) : const Color(0xFF9AA5B5),
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }

  // 各步骤内容
  Widget _stepContent() {
    switch (_step) {
      case 0:
        return _buildWangStep();
      case 1:
        return _buildWenStep();
      case 2:
        return _buildWenQuestionStep();
      case 3:
        return _buildResultStep();
      default:
        return const SizedBox.shrink();
    }
  }

  // ============ 第1步：望诊 ============
  Widget _buildWangStep() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _stepHeader('望诊', '观察舌象，了解舌色、舌苔、湿润度', Icons.visibility_outlined, const Color(0xFF2E7CF6)),
        const SizedBox(height: 14),
        // 拍摄区
        Container(
          height: 160,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFE6EAF0), width: 1.5),
          ),
          child: _loading
              ? const Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  CircularProgressIndicator(color: Color(0xFF2E7CF6), strokeWidth: 2),
                  SizedBox(height: 8),
                  Text('正在识别舌象…', style: TextStyle(fontSize: 12, color: Color(0xFF9AA5B5))),
                ]))
              : _tongueColor.isNotEmpty
                  ? Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                      Icon(Icons.check_circle, size: 44, color: const Color(0xFF22C55E).withValues(alpha: 0.8)),
                      const SizedBox(height: 6),
                      const Text('舌象已识别', style: TextStyle(fontSize: 13, color: Color(0xFF22C55E), fontWeight: FontWeight.w600)),
                    ]))
                  : Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                      Icon(Icons.camera_alt_outlined, size: 44, color: Colors.grey.shade400),
                      const SizedBox(height: 8),
                      const Text('舌象图片占位', style: TextStyle(fontSize: 13, color: Color(0xFF9AA5B5))),
                      const SizedBox(height: 4),
                      const Text('（点下方按钮模拟拍摄）', style: TextStyle(fontSize: 11, color: Color(0xFFB5BCC8))),
                    ])),
        ),
        const SizedBox(height: 12),
        if (_tongueColor.isEmpty)
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _loading ? null : _simulateCapture,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2E7CF6),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              icon: const Icon(Icons.camera_alt, size: 18),
              label: const Text('模拟拍摄舌象', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
            ),
          )
        else ...[
          // 识别结果
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('客观识别结果', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                const SizedBox(height: 10),
                Row(children: [
                  _resultTag('舌色', _tongueColor, const Color(0xFFE5484D)),
                  const SizedBox(width: 8),
                  _resultTag('舌苔', _tongueCoating, const Color(0xFFE08E00)),
                  const SizedBox(width: 8),
                  _resultTag('湿润度', _tongueMoisture, const Color(0xFF2E7CF6)),
                ]),
                const SizedBox(height: 10),
                const Text(
                  '以上为客观视觉描述，不诊断疾病、不判断体质。',
                  style: TextStyle(fontSize: 11, color: Color(0xFF9AA5B5), height: 1.4),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          // 拍摄前检查
          _captureChecklist(),
        ],
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(color: const Color(0xFFEAF1FF), borderRadius: BorderRadius.circular(8)),
          child: const Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Icon(Icons.info_outline, size: 14, color: Color(0xFF2E7CF6)),
            SizedBox(width: 6),
            Expanded(child: Text(
              '望诊：通过观察舌象了解健康状况。建议自然光下正面拍摄，伸舌自然、不歪斜。',
              style: TextStyle(fontSize: 11, color: Color(0xFF2E7CF6), height: 1.5),
            )),
          ]),
        ),
      ],
    );
  }

  // ============ 第2步：闻诊 ============
  Widget _buildWenStep() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _stepHeader('闻诊', '了解声音特征与口气情况', Icons.hearing_outlined, const Color(0xFF7C4DFF)),
        const SizedBox(height: 14),
        // 声音特征
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                const Icon(Icons.record_voice_over, size: 16, color: Color(0xFF7C4DFF)),
                const SizedBox(width: 6),
                const Text('声音特征', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
              ]),
              const SizedBox(height: 10),
              Wrap(spacing: 8, runSpacing: 8, children: _voiceOptions.map((o) {
                final sel = _voiceFeature == o.$1;
                return ChoiceChip(
                  label: Text(o.$1, style: TextStyle(fontSize: 12, color: sel ? Colors.white : const Color(0xFF1F2733))),
                  selected: sel,
                  selectedColor: const Color(0xFF7C4DFF),
                  onSelected: (_) => setState(() => _voiceFeature = o.$1),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8), side: BorderSide(color: sel ? const Color(0xFF7C4DFF) : const Color(0xFFE6EAF0))),
                );
              }).toList()),
              if (_voiceFeature.isNotEmpty) ...[
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(color: const Color(0xFFF3EDFF), borderRadius: BorderRadius.circular(6)),
                  child: Text('参考：${_voiceOptions.firstWhere((o) => o.$1 == _voiceFeature).$2}', style: const TextStyle(fontSize: 11, color: Color(0xFF7C4DFF))),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 12),
        // 口气特征
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                const Icon(Icons.air, size: 16, color: Color(0xFF7C4DFF)),
                const SizedBox(width: 6),
                const Text('口气特征', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
              ]),
              const SizedBox(height: 10),
              Wrap(spacing: 8, runSpacing: 8, children: _breathOptions.map((o) {
                final sel = _breathFeature == o.$1;
                return ChoiceChip(
                  label: Text(o.$1, style: TextStyle(fontSize: 12, color: sel ? Colors.white : const Color(0xFF1F2733))),
                  selected: sel,
                  selectedColor: const Color(0xFF7C4DFF),
                  onSelected: (_) => setState(() => _breathFeature = o.$1),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8), side: BorderSide(color: sel ? const Color(0xFF7C4DFF) : const Color(0xFFE6EAF0))),
                );
              }).toList()),
              if (_breathFeature.isNotEmpty) ...[
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(color: const Color(0xFFF3EDFF), borderRadius: BorderRadius.circular(6)),
                  child: Text('参考：${_breathOptions.firstWhere((o) => o.$1 == _breathFeature).$2}', style: const TextStyle(fontSize: 11, color: Color(0xFF7C4DFF))),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(color: const Color(0xFFF3EDFF), borderRadius: BorderRadius.circular(8)),
          child: const Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Icon(Icons.info_outline, size: 14, color: Color(0xFF7C4DFF)),
            SizedBox(width: 6),
            Expanded(child: Text(
              '闻诊：通过听声音、闻口气辅助了解健康状态。请根据近期真实情况选择。',
              style: TextStyle(fontSize: 11, color: Color(0xFF7C4DFF), height: 1.5),
            )),
          ]),
        ),
      ],
    );
  }

  // ============ 第3步：问诊 ============
  Widget _buildWenQuestionStep() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _stepHeader('问诊', '选择近 2 周常见身体状态', Icons.question_answer_outlined, const Color(0xFFE08E00)),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('身体状态自评', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
              const SizedBox(height: 4),
              const Text('可多选，建议选 2-4 项最符合的', style: TextStyle(fontSize: 11, color: Color(0xFF9AA5B5))),
              const SizedBox(height: 12),
              Wrap(spacing: 8, runSpacing: 8, children: _symptomOptions.map((o) {
                final sel = _selectedSymptoms.contains(o.$1);
                return FilterChip(
                  selected: sel,
                  label: Text(o.$1, style: TextStyle(fontSize: 12, color: sel ? const Color(0xFFE08E00) : const Color(0xFF1F2733))),
                  selectedColor: const Color(0xFFFFF4E5),
                  checkmarkColor: const Color(0xFFE08E00),
                  side: BorderSide(color: sel ? const Color(0xFFE08E00) : const Color(0xFFE6EAF0)),
                  onSelected: (v) => setState(() {
                    if (v) {
                      _selectedSymptoms.add(o.$1);
                    } else {
                      _selectedSymptoms.remove(o.$1);
                    }
                  }),
                );
              }).toList()),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(color: const Color(0xFFFFF4E5), borderRadius: BorderRadius.circular(8)),
          child: const Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Icon(Icons.info_outline, size: 14, color: Color(0xFFE08E00)),
            SizedBox(width: 6),
            Expanded(child: Text(
              '问诊：参考中医问诊思路，选择近期身体状态。如无症状可选"无"，系统将生成健康管理提示。',
              style: TextStyle(fontSize: 11, color: Color(0xFFE08E00), height: 1.5),
            )),
          ]),
        ),
      ],
    );
  }

  // ============ 第4步：结果 ============
  Widget _buildResultStep() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _stepHeader('综合结果', '四诊合参 · 健康管理提示', Icons.assignment_outlined, const Color(0xFF22C55E)),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)),
          child: SelectableText(_result, style: const TextStyle(fontSize: 13.5, height: 1.6, color: Color(0xFF1F2733))),
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: _shareToFamily,
            icon: const Icon(Icons.share, size: 15),
            label: const Text('转发到家族群', style: TextStyle(fontSize: 13)),
            style: OutlinedButton.styleFrom(
              foregroundColor: const Color(0xFF7C4DFF),
              side: const BorderSide(color: Color(0xFF7C4DFF)),
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: _reset,
            icon: const Icon(Icons.refresh, size: 15),
            label: const Text('重新自测', style: TextStyle(fontSize: 13)),
            style: OutlinedButton.styleFrom(
              foregroundColor: const Color(0xFF2E7CF6),
              side: const BorderSide(color: Color(0xFF2E7CF6)),
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
          ),
        ),
      ],
    );
  }

  // ============ 底部操作栏 ============
  Widget _bottomBar() {
    final canNext = _step == 0
        ? _tongueColor.isNotEmpty
        : _step == 1
            ? _voiceFeature.isNotEmpty && _breathFeature.isNotEmpty
            : true;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
      decoration: BoxDecoration(color: Colors.white, border: Border(top: BorderSide(color: const Color(0xFFEFF2F6), width: 1))),
      child: Row(
        children: [
          if (_step > 0 && _step < 3)
            OutlinedButton(
              onPressed: _prev,
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFF6B7685),
                side: const BorderSide(color: Color(0xFFE6EAF0)),
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              child: const Text('上一步', style: TextStyle(fontSize: 13)),
            ),
          const Spacer(),
          if (_step < 3)
            ElevatedButton(
              onPressed: canNext ? _next : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2E7CF6),
                foregroundColor: Colors.white,
                disabledBackgroundColor: const Color(0xFFB5BCC8),
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              child: const Text('下一步', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
            ),
        ],
      ),
    );
  }

  // ============ 辅助组件 ============
  Widget _stepHeader(String title, String subtitle, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [color.withValues(alpha: 0.1), color.withValues(alpha: 0.03)]),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(children: [
        Container(
          width: 40, height: 40,
          decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(10)),
          child: Icon(icon, color: Colors.white, size: 22),
        ),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: color)),
          const SizedBox(height: 2),
          Text(subtitle, style: const TextStyle(fontSize: 12, color: Color(0xFF6B7685))),
        ])),
      ]),
    );
  }

  Widget _resultTag(String k, String v, Color c) {
    return Expanded(child: Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(color: c.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(8)),
      child: Column(children: [
        Text(k, style: TextStyle(fontSize: 10, color: c.withValues(alpha: 0.8))),
        const SizedBox(height: 2),
        Text(v, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: c)),
      ]),
    ));
  }

  Widget _captureChecklist() {
    const items = [
      '自然光拍摄，避免黄光、暗光和背光。',
      '镜头正对舌面，不开美颜、滤镜或磨皮。',
      '饭后、喝咖啡/茶、刷牙后建议等待 30 分钟。',
      '舌头自然伸出，不用力过度；连续追踪尽量固定时间和角度。',
    ];
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Row(children: [
          Icon(Icons.fact_check_outlined, size: 16, color: Color(0xFF2E7CF6)),
          SizedBox(width: 6),
          Text('拍摄前检查', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
        ]),
        const SizedBox(height: 8),
        ...items.map((item) => Padding(
          padding: const EdgeInsets.only(bottom: 5),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Icon(Icons.check_circle_outline, size: 14, color: Color(0xFF22C55E)),
            const SizedBox(width: 6),
            Expanded(child: Text(item, style: const TextStyle(fontSize: 12, height: 1.4, color: Color(0xFF1F2733)))),
          ]),
        )),
      ]),
    );
  }

  // ============ 历史追踪弹窗 ============
  void _showHistory() {
    final reversed = _history.reversed.toList();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (_) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        maxChildSize: 0.9,
        minChildSize: 0.4,
        expand: false,
        builder: (_, controller) => Column(children: [
          Container(
            width: 40, height: 4,
            margin: const EdgeInsets.symmetric(vertical: 8),
            decoration: BoxDecoration(color: const Color(0xFFE6EAF0), borderRadius: BorderRadius.circular(2)),
          ),
          const Padding(padding: EdgeInsets.all(14), child: Row(children: [
            Icon(Icons.history, size: 18, color: Color(0xFF2E7CF6)),
            SizedBox(width: 6),
            Text('历史追踪', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
          ])),
          const Divider(height: 1),
          Expanded(child: ListView.builder(
            controller: controller,
            padding: const EdgeInsets.all(14),
            itemCount: reversed.length,
            itemBuilder: (_, i) {
              final r = reversed[i];
              final isLatest = i == 0;
              final prev = i + 1 < reversed.length ? reversed[i + 1] : null;
              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: isLatest ? const Color(0xFF2E7CF6) : const Color(0xFFEFF2F6), width: isLatest ? 1.5 : 1),
                ),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    Icon(Icons.camera_alt, size: 14, color: isLatest ? const Color(0xFF2E7CF6) : const Color(0xFF9AA5B5)),
                    const SizedBox(width: 6),
                    Text(_fmt(r.time), style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: isLatest ? const Color(0xFF2E7CF6) : const Color(0xFF1F2733))),
                    if (isLatest) ...[
                      const SizedBox(width: 6),
                      Container(padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1), decoration: BoxDecoration(color: const Color(0xFF2E7CF6), borderRadius: BorderRadius.circular(4)), child: const Text('本次', style: TextStyle(fontSize: 10, color: Colors.white))),
                    ],
                    const Spacer(),
                    Text('第 ${_history.length - i} / ${_history.length} 次', style: const TextStyle(fontSize: 10, color: Color(0xFF9AA5B5))),
                  ]),
                  const SizedBox(height: 8),
                  Wrap(spacing: 10, runSpacing: 4, children: [
                    _tag('舌色', r.colorDesc),
                    _tag('舌苔', r.coatingDesc),
                    _tag('湿润度', r.moisture),
                  ]),
                  if (prev != null) ...[
                    const SizedBox(height: 8),
                    const Divider(height: 1, color: Color(0xFFEFF2F6)),
                    const SizedBox(height: 6),
                    Text('对比上次（${_fmt(prev.time)}）：${prev.colorDesc == r.colorDesc && prev.coatingDesc == r.coatingDesc && prev.moisture == r.moisture ? "客观特征无明显变化" : "见本次识别详情"}', style: const TextStyle(fontSize: 11, color: Color(0xFF6B7685))),
                  ],
                ]),
              );
            },
          )),
        ]),
      ),
    );
  }

  Widget _tag(String k, String v) {
    return Row(mainAxisSize: MainAxisSize.min, children: [
      Text('$k ', style: const TextStyle(fontSize: 11, color: Color(0xFF9AA5B5))),
      Container(padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1), decoration: BoxDecoration(color: const Color(0xFFF5F7FA), borderRadius: BorderRadius.circular(4)), child: Text(v, style: const TextStyle(fontSize: 11, color: Color(0xFF1F2733), fontWeight: FontWeight.w600))),
    ]);
  }
}
