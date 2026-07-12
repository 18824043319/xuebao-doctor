// 健康档案页（Demo 可交互版）
// 功能：手动录体征 + 华为穿戴设备同步 → 历史列表 → 简易趋势图 → 异常标红+预警
// 内存态存储，体现"录入/同步-可视化-预警"闭环；正式版接后端云端同步

import 'package:flutter/material.dart';
import 'app_bus.dart';
import 'health_kit_adapter.dart';
import 'med_reminder_screen.dart';
import 'constitution_screen.dart';
import 'tongue_screen.dart';
import 'weekly_report_screen.dart';
import 'life_advice_screen.dart';

class _Record {
  final DateTime time;
  final int sys; // 收缩压
  final int dia; // 舒张压
  final int hr; // 心率
  final double? glucose; // 血糖（可空）
  const _Record(this.time, this.sys, this.dia, this.hr, this.glucose);

  bool get bpAbnormal => sys >= 140 || dia >= 90;
  bool get hrAbnormal => hr > 100 || hr < 50;
  bool get glucoseAbnormal =>
      glucose != null && (glucose! >= 7.0 || glucose! < 3.9);
  bool get anyAbnormal => bpAbnormal || hrAbnormal || glucoseAbnormal;
}

class HealthScreen extends StatefulWidget {
  const HealthScreen({super.key});

  @override
  State<HealthScreen> createState() => _HealthScreenState();
}

class _HealthScreenState extends State<HealthScreen> {
  final _records = <_Record>[
    // 预填近 3 个月历史数据，让每周/每月趋势切换有意义
    // 5 月（每月初/中/末各一条，体现长期趋势）
    _Record(DateTime(2026, 5, 2, 8, 0), 122, 78, 72, 5.1),
    _Record(DateTime(2026, 5, 10, 8, 5), 124, 80, 74, 5.2),
    _Record(DateTime(2026, 5, 18, 8, 0), 126, 81, 75, 5.3),
    _Record(DateTime(2026, 5, 25, 8, 10), 128, 82, 76, 5.4),
    // 6 月
    _Record(DateTime(2026, 6, 1, 8, 0), 128, 83, 76, 5.4),
    _Record(DateTime(2026, 6, 8, 8, 5), 130, 84, 77, 5.5),
    _Record(DateTime(2026, 6, 15, 8, 0), 132, 85, 78, 5.6),
    _Record(DateTime(2026, 6, 22, 8, 10), 134, 86, 78, 5.7),
    _Record(DateTime(2026, 6, 29, 8, 0), 136, 87, 79, 5.8),
    // 7 月（本周密集记录）
    _Record(DateTime(2026, 7, 5, 8, 0), 132, 85, 76, 5.6),
    _Record(DateTime(2026, 7, 7, 8, 10), 138, 88, 78, 5.9),
    _Record(DateTime(2026, 7, 9, 8, 5), 142, 90, 80, 6.1),
    _Record(DateTime(2026, 7, 11, 8, 0), 146, 92, 82, 6.3),
  ];

  // 趋势图时间范围
  String _trendRange = 'week'; // week / month / all

  final _sysCtl = TextEditingController();
  final _diaCtl = TextEditingController();
  final _hrCtl = TextEditingController();
  final _gluCtl = TextEditingController();

  @override
  void dispose() {
    _sysCtl.dispose();
    _diaCtl.dispose();
    _hrCtl.dispose();
    _gluCtl.dispose();
    super.dispose();
  }

  void _add() {
    final sys = int.tryParse(_sysCtl.text.trim());
    final dia = int.tryParse(_diaCtl.text.trim());
    final hr = int.tryParse(_hrCtl.text.trim());
    final glu = double.tryParse(_gluCtl.text.trim());

    if (sys == null || dia == null || hr == null) {
      _toast('请填写完整的血压和心率');
      return;
    }
    setState(() {
      _records.insert(0, _Record(DateTime.now(), sys, dia, hr, glu));
    });
    _sysCtl.clear();
    _diaCtl.clear();
    _hrCtl.clear();
    _gluCtl.clear();

    // 异常预警
    final r = _records.first;
    if (r.bpAbnormal || r.hrAbnormal || r.glucoseAbnormal) {
      _showAlert(r);
      // 自动推送到家族群
      AppBus.instance.pushHealthAlert(
        SharedMsg(
          SharedMsgType.healthAlert,
          '家人健康预警',
          '记录到异常体征：血压 ${r.sys}/${r.dia} mmHg，心率 ${r.hr} 次/分${r.glucose != null ? "，血糖 ${r.glucose} mmol/L" : ""}',
          '请家人关注并提醒复查；若伴有急症请立即拨打 120。',
          const Color(0xFFE5484D),
        ),
      );
    } else {
      _toast('已记录，指标正常');
    }
  }

  void _toast(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), duration: const Duration(seconds: 2)),
    );
  }

  // ============ 华为穿戴设备同步 ============
  SyncStatus _syncStatus = SyncStatus.idle;
  DeviceHealthData? _lastSync;
  String _syncMsg = '';

  Future<void> _syncFromDevice() async {
    final adapter = HealthKitRegistry.instance.current;
    setState(() {
      _syncStatus = SyncStatus.connecting;
      _syncMsg = '正在连接${adapter.displayName}…';
    });

    // 申请授权
    final authed = await adapter.requestAuth();
    if (!authed) {
      setState(() {
        _syncStatus = SyncStatus.denied;
        _syncMsg = '授权被拒绝，请在系统设置中允许${adapter.displayName}访问健康数据';
      });
      return;
    }

    setState(() {
      _syncStatus = SyncStatus.syncing;
      _syncMsg = '正在从${adapter.displayName}同步今日数据…';
    });

    final data = await adapter.syncToday();
    if (data == null) {
      setState(() {
        _syncStatus = SyncStatus.failed;
        _syncMsg = '同步失败，请检查设备连接';
      });
      return;
    }

    setState(() {
      _syncStatus = SyncStatus.success;
      _lastSync = data;
      _syncMsg = '同步成功 · ${data.source} · ${_fmtTime(data.timestamp)}';
    });

    // 写入健康档案趋势数据
    setState(() {
      _records.insert(
        0,
        _Record(
          data.timestamp,
          data.systolic,
          data.diastolic,
          data.heartRate,
          null,
        ),
      );
    });

    // 异常自动预警 + 推送家族群
    final r = _records.first;
    final sleepDetail = data.bedTime != null
        ? '睡眠 ${_fmtSleep(data.sleepMinutes)}（${data.bedTime}入睡→${data.wakeTime}起床，夜醒${data.awakeCount ?? 0}次）'
        : '睡眠 ${_fmtSleep(data.sleepMinutes)}';
    if (r.bpAbnormal || r.hrAbnormal) {
      _showAlert(r);
      AppBus.instance.pushHealthAlert(
        SharedMsg(
          SharedMsgType.healthAlert,
          '家人健康预警（穿戴设备）',
          '${data.source} 同步到异常体征：血压 ${r.sys}/${r.dia} mmHg，心率 ${r.hr} 次/分，血氧 ${data.spo2 ?? "--"}%，步数 ${data.steps}，$sleepDetail',
          '请家人关注并提醒复查；若伴有急症请立即拨打 120。',
          const Color(0xFFE5484D),
        ),
      );
    } else {
      _toast(
        '已同步：步数 ${data.steps} · 心率 ${data.heartRate} · $sleepDetail',
      );
    }
  }

  String _fmtTime(DateTime d) {
    return '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
  }

  String _fmtSleep(int mins) {
    final h = mins ~/ 60;
    final m = mins % 60;
    return '${h}h${m}m';
  }

  void _switchAdapter(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Padding(
              padding: EdgeInsets.all(14),
              child: Text(
                '选择健康数据源',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
              ),
            ),
            const Divider(height: 1),
            ...HealthKitRegistry.instance.all.map((a) {
              final selected =
                  a.vendorId == HealthKitRegistry.instance.current.vendorId;
              final available = a.vendorId == 'huawei'; // Demo 只华为可同步
              return ListTile(
                leading: Icon(
                  a.vendorId == 'huawei'
                      ? Icons.watch
                      : (a.vendorId == 'apple'
                            ? Icons.apple
                            : Icons.watch_outlined),
                  color: available
                      ? const Color(0xFF2E7CF6)
                      : const Color(0xFFB5BCC8),
                ),
                title: Text(
                  a.displayName,
                  style: const TextStyle(fontSize: 14),
                ),
                subtitle: Text(
                  available ? '已可同步（Demo）' : '预留接口，正式版接入',
                  style: TextStyle(
                    fontSize: 11,
                    color: available
                        ? const Color(0xFF22C55E)
                        : const Color(0xFF9AA5B5),
                  ),
                ),
                trailing: selected
                    ? const Icon(
                        Icons.check_circle,
                        color: Color(0xFF2E7CF6),
                        size: 18,
                      )
                    : null,
                onTap: available
                    ? () {
                        HealthKitRegistry.instance.switchTo(a.vendorId);
                        Navigator.pop(context);
                        setState(() {});
                      }
                    : null,
              );
            }),
            const Padding(
              padding: EdgeInsets.all(12),
              child: Text(
                '适配器架构：业务代码只依赖抽象接口，切换数据源无需修改业务逻辑。',
                style: TextStyle(fontSize: 11, color: Color(0xFF9AA5B5)),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSyncCard() {
    final syncing =
        _syncStatus == SyncStatus.connecting ||
        _syncStatus == SyncStatus.syncing;
    final adapter = HealthKitRegistry.instance.current;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF2E7CF6), Color(0xFF4A90FF)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.watch, color: Colors.white, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${adapter.displayName} · 穿戴设备同步',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      _syncStatus == SyncStatus.idle
                          ? '点击同步今日步数、心率、睡眠、血压数据'
                          : _syncMsg,
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.white.withValues(alpha: 0.85),
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: () => _switchAdapter(context),
                icon: const Icon(
                  Icons.swap_horiz,
                  color: Colors.white,
                  size: 18,
                ),
                tooltip: '切换数据源',
              ),
            ],
          ),
          if (_lastSync != null) ...[
            const SizedBox(height: 10),
            // 第一行：核心体征
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  _syncStat('步数', '${_lastSync!.steps}', '步'),
                  _syncStat('心率', '${_lastSync!.heartRate}', '次/分'),
                  _syncStat(
                    '血压',
                    '${_lastSync!.systolic}/${_lastSync!.diastolic}',
                    'mmHg',
                  ),
                  _syncStat('血氧', '${_lastSync!.spo2 ?? "--"}', '%'),
                ],
              ),
            ),
            const SizedBox(height: 8),
            // 第二行：睡眠详情卡
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.bedtime, color: Colors.white, size: 14),
                      const SizedBox(width: 4),
                      Text(
                        '睡眠详情 · 总时长 ${_fmtSleep(_lastSync!.sleepMinutes)}',
                        style: const TextStyle(fontSize: 12, color: Colors.white, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      _sleepSeg('入睡', _lastSync!.bedTime ?? '--'),
                      _sleepSeg('起床', _lastSync!.wakeTime ?? '--'),
                      _sleepSeg('夜醒', '${_lastSync!.awakeCount ?? 0}次'),
                    ],
                  ),
                  const SizedBox(height: 8),
                  // 睡眠结构条
                  _sleepBar(),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      _sleepLegend(const Color(0xFF1E3A8A), '深睡 ${_fmtSleep(_lastSync!.deepSleepMinutes ?? 0)}'),
                      const SizedBox(width: 10),
                      _sleepLegend(const Color(0xFF60A5FA), '浅睡 ${_fmtSleep(_lastSync!.lightSleepMinutes ?? 0)}'),
                      const SizedBox(width: 10),
                      _sleepLegend(const Color(0xFFA78BFA), 'REM ${_fmtSleep(_lastSync!.remSleepMinutes ?? 0)}'),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            // 第三行：活动与压力
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  _syncStat('热量', '${_lastSync!.calories ?? "--"}', 'kcal'),
                  _syncStat('活动', '${_lastSync!.activeMinutes ?? "--"}', '分钟'),
                  _syncStat('压力', '${_lastSync!.stress ?? "--"}', '/100'),
                ],
              ),
            ),
          ],
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: syncing ? null : _syncFromDevice,
              icon: syncing
                  ? const SizedBox(
                      width: 14,
                      height: 14,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.blue,
                      ),
                    )
                  : const Icon(Icons.sync, size: 16),
              label: Text(
                syncing ? '同步中…' : '立即同步',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: const Color(0xFF2E7CF6),
                padding: const EdgeInsets.symmetric(vertical: 10),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                elevation: 0,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _syncStat(String label, String value, String unit) {
    return Expanded(
      child: Column(
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              color: Colors.white.withValues(alpha: 0.7),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
          if (unit.isNotEmpty)
            Text(
              unit,
              style: TextStyle(
                fontSize: 9,
                color: Colors.white.withValues(alpha: 0.7),
              ),
            ),
        ],
      ),
    );
  }

  // 睡眠时段小格（入睡/起床/夜醒）
  Widget _sleepSeg(String label, String value) {
    return Expanded(
      child: Column(
        children: [
          Text(label, style: TextStyle(fontSize: 10, color: Colors.white.withValues(alpha: 0.7))),
          const SizedBox(height: 2),
          Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Colors.white)),
        ],
      ),
    );
  }

  // 睡眠结构条（深睡/浅睡/REM 占比可视化）
  Widget _sleepBar() {
    final d = _lastSync!.deepSleepMinutes ?? 0;
    final l = _lastSync!.lightSleepMinutes ?? 0;
    final r = _lastSync!.remSleepMinutes ?? 0;
    final total = d + l + r;
    if (total == 0) return const SizedBox.shrink();
    return ClipRRect(
      borderRadius: BorderRadius.circular(4),
      child: SizedBox(
        height: 8,
        child: Row(
          children: [
            Expanded(flex: d, child: Container(color: const Color(0xFF1E3A8A))),
            Expanded(flex: l, child: Container(color: const Color(0xFF60A5FA))),
            Expanded(flex: r, child: Container(color: const Color(0xFFA78BFA))),
          ],
        ),
      ),
    );
  }

  // 睡眠图例（小圆点 + 文字）
  Widget _sleepLegend(Color c, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(width: 8, height: 8, decoration: BoxDecoration(color: c, shape: BoxShape.circle)),
        const SizedBox(width: 3),
        Text(text, style: TextStyle(fontSize: 10, color: Colors.white.withValues(alpha: 0.85))),
      ],
    );
  }

  void _showAlert(_Record r) {
    final tips = <String>[];
    if (r.bpAbnormal) tips.add('血压 ${r.sys}/${r.dia} mmHg 偏高（≥140/90）');
    if (r.hrAbnormal) tips.add('心率 ${r.hr} 次/分异常（正常 50–100）');
    if (r.glucoseAbnormal) tips.add('血糖 ${r.glucose} mmol/L 异常');
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: Color(0xFFE5484D)),
            SizedBox(width: 8),
            Text('健康预警'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '本次记录检测到异常：',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            ...tips.map(
              (t) => Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '• ',
                      style: TextStyle(color: Color(0xFFE5484D)),
                    ),
                    Expanded(
                      child: Text(t, style: const TextStyle(fontSize: 13)),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              '建议择期复查并咨询医生；若伴有胸痛、严重头痛、视物模糊等，请立即就医。',
              style: TextStyle(fontSize: 12, color: Color(0xFF6B7685)),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('知道了'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // 按时间范围筛选
    final now = DateTime(2026, 7, 12);
    List<_Record> filtered;
    String rangeLabel;
    if (_trendRange == 'week') {
      filtered = _records.where((r) => r.time.isAfter(now.subtract(const Duration(days: 8)))).toList();
      rangeLabel = '本周';
    } else if (_trendRange == 'month') {
      filtered = _records.where((r) => r.time.isAfter(now.subtract(const Duration(days: 31)))).toList();
      rangeLabel = '本月';
    } else {
      filtered = List.from(_records);
      rangeLabel = '全部';
    }
    final sysList = filtered.map((r) => r.sys.toDouble()).toList();
    final diaList = filtered.map((r) => r.dia.toDouble()).toList();
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: const Text(
          '全家健康档案',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
        ),
        backgroundColor: const Color(0xFF2E7CF6),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          // 置顶卡片网格：生活建议 + 周报 + 用药 + 体质 + 舌诊
          Row(
            children: [
              Expanded(child: _topCard(
                '今日生活建议',
                '基于个人数据的五维建议',
                Icons.lightbulb_outline,
                const Color(0xFF22C55E),
                const Color(0xFFE8F8EE),
                () => Navigator.push(context, MaterialPageRoute(builder: (_) => const LifeAdviceScreen())),
              )),
              const SizedBox(width: 10),
              Expanded(child: _topCard(
                '家庭健康周报',
                '一键生成本周周报',
                Icons.assessment,
                const Color(0xFF2E7CF6),
                const Color(0xFFEAF1FF),
                () => Navigator.push(context, MaterialPageRoute(builder: (_) => const WeeklyReportScreen())),
              )),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(child: _topCard(
                '用药备忘录',
                '今日 2/3 已服',
                Icons.medication_liquid_outlined,
                const Color(0xFFE08E00),
                const Color(0xFFFFF4E5),
                () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MedReminderScreen())),
              )),
              const SizedBox(width: 10),
              Expanded(child: _topCard(
                '中医体质辨识',
                '气虚质 · 偏阳虚',
                Icons.spa_outlined,
                const Color(0xFF7C4DFF),
                const Color(0xFFF3EDFF),
                () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ConstitutionScreen())),
              )),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(child: _topCard(
                '舌象追踪',
                '4 条记录',
                Icons.camera_alt_outlined,
                const Color(0xFFE5484D),
                const Color(0xFFFFF0F0),
                () => Navigator.push(context, MaterialPageRoute(builder: (_) => const TongueScreen())),
              )),
              const SizedBox(width: 10),
              const Expanded(child: SizedBox()),
            ],
          ),
          const SizedBox(height: 12),
          // 华为穿戴设备同步卡
          _buildSyncCard(),
          const SizedBox(height: 12),
          // 录入卡
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '录入体征',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    _numField(_sysCtl, '收缩压', 'mmHg'),
                    const SizedBox(width: 8),
                    _numField(_diaCtl, '舒张压', 'mmHg'),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    _numField(_hrCtl, '心率', '次/分'),
                    const SizedBox(width: 8),
                    _numField(_gluCtl, '血糖(可选)', 'mmol/L', isDouble: true),
                  ],
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _add,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF2E7CF6),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    icon: const Icon(Icons.add, size: 18),
                    label: const Text('保存并分析'),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          // 趋势图卡
          Container(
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
                      '血压趋势',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const Spacer(),
                    _dot(const Color(0xFF2E7CF6), '收缩压'),
                    const SizedBox(width: 8),
                    _dot(const Color(0xFFE5484D), '舒张压'),
                  ],
                ),
                const SizedBox(height: 10),
                // 时间范围切换
                Row(
                  children: [
                    _rangeChip('本周', 'week'),
                    const SizedBox(width: 6),
                    _rangeChip('本月', 'month'),
                    const SizedBox(width: 6),
                    _rangeChip('全部', 'all'),
                  ],
                ),
                const SizedBox(height: 10),
                SizedBox(
                  height: 150,
                  child: filtered.isEmpty
                      ? const Center(
                          child: Text('该时间段暂无记录', style: TextStyle(fontSize: 12, color: Color(0xFF9AA5B5))),
                        )
                      : CustomPaint(
                          size: Size.infinite,
                          painter: _TrendPainter(sysList, diaList),
                        ),
                ),
                const SizedBox(height: 4),
                Text(
                  '$rangeLabel · ${filtered.length} 次记录 · 正常血压应 < 140/90 mmHg',
                  style: const TextStyle(
                    fontSize: 11,
                    color: Color(0xFF9AA5B5),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          // 历史记录
          Container(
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
                      '历史记录',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '${_records.length} 条',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF9AA5B5),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                if (_records.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 20),
                    child: Center(
                      child: Text(
                        '暂无记录',
                        style: TextStyle(color: Color(0xFF9AA5B5)),
                      ),
                    ),
                  )
                else
                  ..._records.map((r) => _recordRow(r)),
              ],
            ),
          ),
          const SizedBox(height: 8),
          // 提示
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 14),
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFFEAF1FF),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.cloud_outlined, size: 14, color: Color(0xFF2E7CF6)),
                SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'Demo 为本地存储；正式版将云端同步三端、支持穿戴设备数据接入（心率/睡眠/步数/运动）。',
                    style: TextStyle(
                      fontSize: 11,
                      color: Color(0xFF2E7CF6),
                      height: 1.5,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _numField(
    TextEditingController c,
    String label,
    String unit, {
    bool isDouble = false,
  }) {
    return Expanded(
      child: TextField(
        controller: c,
        keyboardType: isDouble
            ? const TextInputType.numberWithOptions(decimal: true)
            : TextInputType.number,
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(fontSize: 12),
          suffixText: unit,
          suffixStyle: const TextStyle(fontSize: 11, color: Color(0xFF9AA5B5)),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 10,
            vertical: 10,
          ),
          isDense: true,
        ),
        style: const TextStyle(fontSize: 14),
      ),
    );
  }

  Widget _dot(Color c, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: c, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(fontSize: 11, color: Color(0xFF6B7685))),
      ],
    );
  }

  // 置顶大卡片（生活建议/周报）
  Widget _topCard(String title, String subtitle, IconData icon, Color iconColor, Color bgColor, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: iconColor.withValues(alpha: 0.2), width: 1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: iconColor,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: Colors.white, size: 20),
            ),
            const SizedBox(height: 10),
            Text(title, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: iconColor)),
            const SizedBox(height: 2),
            Text(subtitle, style: const TextStyle(fontSize: 11, color: Color(0xFF6B7685), height: 1.4)),
          ],
        ),
      ),
    );
  }

  Widget _rangeChip(String label, String value) {
    final sel = _trendRange == value;
    return GestureDetector(
      onTap: () => setState(() => _trendRange = value),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: sel ? const Color(0xFF2E7CF6) : const Color(0xFFF5F7FA),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: sel ? const Color(0xFF2E7CF6) : const Color(0xFFE6EAF0),
            width: 1,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: sel ? FontWeight.w600 : FontWeight.w400,
            color: sel ? Colors.white : const Color(0xFF6B7685),
          ),
        ),
      ),
    );
  }

  Widget _recordRow(_Record r) {
    final abnormal = r.anyAbnormal;
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: abnormal ? const Color(0xFFFFF0F0) : const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: abnormal ? const Color(0xFFFFCDD2) : const Color(0xFFEFF2F6),
        ),
      ),
      child: Row(
        children: [
          Icon(
            abnormal ? Icons.warning_amber_rounded : Icons.check_circle_outline,
            size: 18,
            color: abnormal ? const Color(0xFFE5484D) : const Color(0xFF22C55E),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${r.sys}/${r.dia} mmHg　心率 ${r.hr}${r.glucose != null ? "　血糖 ${r.glucose}" : ""}',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  _fmtTime(r.time),
                  style: const TextStyle(
                    fontSize: 11,
                    color: Color(0xFF9AA5B5),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// 简易折线趋势图（无第三方依赖）
class _TrendPainter extends CustomPainter {
  final List<double> sys;
  final List<double> dia;
  _TrendPainter(this.sys, this.dia);

  @override
  void paint(Canvas canvas, Size size) {
    if (sys.length < 2) {
      // 单点：画一个点
      if (sys.length == 1) {
        final p = Offset(size.width / 2, size.height / 2);
        canvas.drawCircle(p, 4, Paint()..color = const Color(0xFF2E7CF6));
      }
      return;
    }
    _drawLine(canvas, size, sys, const Color(0xFF2E7CF6), 80, 180);
    _drawLine(canvas, size, dia, const Color(0xFFE5484D), 50, 120);
  }

  void _drawLine(
    Canvas canvas,
    Size size,
    List<double> data,
    Color color,
    double vMin,
    double vMax,
  ) {
    final n = data.length;
    final stepX = size.width / (n - 1);
    final path = Path();
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    for (int i = 0; i < n; i++) {
      final x = i * stepX;
      final norm = ((data[i] - vMin) / (vMax - vMin)).clamp(0.0, 1.0);
      final y = size.height - norm * size.height;
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
      canvas.drawCircle(Offset(x, y), 3, Paint()..color = color);
    }
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _TrendPainter old) =>
      old.sys.length != sys.length || old.dia.length != dia.length;
}
