// 用药备忘录页（对应需求四.3：定时用药备忘录提醒）
// 功能：添加用药提醒 → 列表展示 → 勾选已服 → 模拟到点提醒 → 推送家族群
// 串联：到点提醒可"通知家人提醒服药"，强化家庭关怀闭环

import 'package:flutter/material.dart';
import 'app_bus.dart';

class MedReminder {
  final String id;
  final String member; // 谁吃药
  final String medicine; // 药名
  final String dose; // 剂量
  final String time; // 服药时间 HH:mm
  final String note; // 备注（饭前/饭后）
  bool taken; // 是否已服
  MedReminder({
    required this.id,
    required this.member,
    required this.medicine,
    required this.dose,
    required this.time,
    required this.note,
    this.taken = false,
  });
}

class MedReminderScreen extends StatefulWidget {
  const MedReminderScreen({super.key});

  @override
  State<MedReminderScreen> createState() => _MedReminderScreenState();
}

class _MedReminderScreenState extends State<MedReminderScreen> {
  // 筛选模式：all=全部，pending=待完成，done=已完成
  String _filter = 'all';
  final _reminders = <MedReminder>[
    MedReminder(
      id: '1',
      member: '爷爷',
      medicine: '二甲双胍',
      dose: '0.5g',
      time: '07:30',
      note: '早餐后',
    ),
    MedReminder(
      id: '2',
      member: '爷爷',
      medicine: '二甲双胍',
      dose: '0.5g',
      time: '18:30',
      note: '晚餐后',
    ),
    MedReminder(
      id: '3',
      member: '爸爸',
      medicine: '缬沙坦',
      dose: '80mg',
      time: '08:00',
      note: '降压药·空腹',
    ),
    MedReminder(
      id: '4',
      member: '奶奶',
      medicine: '钙片',
      dose: '1片',
      time: '21:00',
      note: '睡前',
    ),
  ];

  final _members = ['爷爷', '奶奶', '爸爸', '妈妈', '我'];
  final _medCtl = TextEditingController();
  final _doseCtl = TextEditingController();
  String _selectedMember = '爷爷';
  TimeOfDay _selectedTime = const TimeOfDay(hour: 8, minute: 0);
  String _note = '饭后';

  void _toggleTaken(MedReminder r) {
    setState(() => r.taken = !r.taken);
    if (r.taken) {
      _toast('${r.member} 已服 ${r.medicine} ${r.dose} ✓');
    }
  }

  void _notifyFamily(MedReminder r) {
    AppBus.instance.shareToFamily(
      SharedMsg(
        SharedMsgType.healthAlert,
        '用药提醒',
        '${r.member} 该吃药了：${r.medicine} ${r.dose}（${r.note}）',
        '请家人提醒服药并确认。用药需遵医嘱，勿擅自调整剂量。',
        const Color(0xFFE08E00),
      ),
    );
    _toast('已通知家族群提醒 ${r.member} 服药');
  }

  void _addReminder() {
    if (_medCtl.text.trim().isEmpty) {
      _toast('请输入药品名称');
      return;
    }
    final timeStr =
        '${_selectedTime.hour.toString().padLeft(2, '0')}:${_selectedTime.minute.toString().padLeft(2, '0')}';
    setState(() {
      _reminders.add(
        MedReminder(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          member: _selectedMember,
          medicine: _medCtl.text.trim(),
          dose: _doseCtl.text.trim().isEmpty ? '1片' : _doseCtl.text.trim(),
          time: timeStr,
          note: _note,
        ),
      );
      _reminders.sort((a, b) => a.time.compareTo(b.time));
    });
    _medCtl.clear();
    _doseCtl.clear();
    Navigator.pop(context);
    _toast('已添加用药提醒');
  }

  void _deleteReminder(MedReminder r) {
    setState(() => _reminders.remove(r));
    _toast('已删除');
  }

  void _showAddSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) {
          return Padding(
            padding: EdgeInsets.fromLTRB(
              16,
              16,
              16,
              16 + MediaQuery.of(ctx).viewInsets.bottom,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Center(
                  child: Text(
                    '添加用药提醒',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  '服药人',
                  style: TextStyle(fontSize: 12, color: Color(0xFF6B7685)),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  children: _members.map((m) {
                    final sel = m == _selectedMember;
                    return ChoiceChip(
                      label: Text(m, style: const TextStyle(fontSize: 12)),
                      selected: sel,
                      onSelected: (_) => setS(() => _selectedMember = m),
                      selectedColor: const Color(0xFFEAF1FF),
                      labelStyle: TextStyle(
                        color: sel
                            ? const Color(0xFF2E7CF6)
                            : const Color(0xFF6B7685),
                        fontWeight: sel ? FontWeight.w600 : FontWeight.normal,
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _medCtl,
                        decoration: const InputDecoration(
                          labelText: '药品名称',
                          labelStyle: TextStyle(fontSize: 13),
                          border: OutlineInputBorder(),
                          isDense: true,
                        ),
                        style: const TextStyle(fontSize: 14),
                      ),
                    ),
                    const SizedBox(width: 8),
                    SizedBox(
                      width: 90,
                      child: TextField(
                        controller: _doseCtl,
                        decoration: const InputDecoration(
                          labelText: '剂量',
                          labelStyle: TextStyle(fontSize: 13),
                          border: OutlineInputBorder(),
                          isDense: true,
                        ),
                        style: const TextStyle(fontSize: 14),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        onTap: () async {
                          final t = await showTimePicker(
                            context: ctx,
                            initialTime: _selectedTime,
                          );
                          if (t != null) setS(() => _selectedTime = t);
                        },
                        child: InputDecorator(
                          decoration: const InputDecoration(
                            labelText: '服药时间',
                            labelStyle: TextStyle(fontSize: 13),
                            border: OutlineInputBorder(),
                            isDense: true,
                          ),
                          child: Text(
                            '${_selectedTime.hour.toString().padLeft(2, '0')}:${_selectedTime.minute.toString().padLeft(2, '0')}',
                            style: const TextStyle(fontSize: 14),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: _note,
                        decoration: const InputDecoration(
                          labelText: '备注',
                          labelStyle: TextStyle(fontSize: 13),
                          border: OutlineInputBorder(),
                          isDense: true,
                        ),
                        items: const [
                          DropdownMenuItem(
                            value: '饭前',
                            child: Text('饭前', style: TextStyle(fontSize: 13)),
                          ),
                          DropdownMenuItem(
                            value: '饭后',
                            child: Text('饭后', style: TextStyle(fontSize: 13)),
                          ),
                          DropdownMenuItem(
                            value: '空腹',
                            child: Text('空腹', style: TextStyle(fontSize: 13)),
                          ),
                          DropdownMenuItem(
                            value: '睡前',
                            child: Text('睡前', style: TextStyle(fontSize: 13)),
                          ),
                        ],
                        onChanged: (v) => setS(() => _note = v ?? '饭后'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _addReminder,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF2E7CF6),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text(
                      '保存提醒',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
              ],
            ),
          );
        },
      ),
    );
  }

  void _toast(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  void dispose() {
    _medCtl.dispose();
    _doseCtl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pending = _reminders.where((r) => !r.taken).length;
    final done = _reminders.length - pending;
    // 筛选后的列表
    final filtered = _filter == 'pending'
        ? _reminders.where((r) => !r.taken).toList()
        : _filter == 'done'
            ? _reminders.where((r) => r.taken).toList()
            : _reminders;
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: const Text(
          '用药备忘录',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
        ),
        backgroundColor: const Color(0xFF2E7CF6),
        foregroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddSheet,
        backgroundColor: const Color(0xFF2E7CF6),
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          // 顶部摘要（点击待服数字跳转待完成）
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF2E7CF6), Color(0xFF4A90FF)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                const Icon(Icons.medication, color: Colors.white, size: 28),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        '今日用药',
                        style: TextStyle(fontSize: 12, color: Colors.white70),
                      ),
                      Row(
                        children: [
                          GestureDetector(
                            onTap: () => setState(() => _filter = 'pending'),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                '待完成 $pending',
                                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Colors.white),
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          GestureDetector(
                            onTap: () => setState(() => _filter = 'done'),
                            child: Text(
                              '已完成 $done',
                              style: TextStyle(fontSize: 12, color: Colors.white.withValues(alpha: 0.7)),
                            ),
                          ),
                          const SizedBox(width: 6),
                          GestureDetector(
                            onTap: () => setState(() => _filter = 'all'),
                            child: Text(
                              '全部 ${_reminders.length}',
                              style: TextStyle(fontSize: 12, color: Colors.white.withValues(alpha: 0.7)),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                TextButton.icon(
                  onPressed: () {
                    // 模拟"到点提醒"：取第一条未服的，通知家族群
                    final r = _reminders.firstWhere(
                      (r) => !r.taken,
                      orElse: () => _reminders.first,
                    );
                    _notifyFamily(r);
                  },
                  icon: const Icon(
                    Icons.notifications_active,
                    size: 14,
                    color: Colors.white,
                  ),
                  label: const Text(
                    '模拟到点',
                    style: TextStyle(fontSize: 11, color: Colors.white),
                  ),
                  style: TextButton.styleFrom(
                    backgroundColor: Colors.white.withValues(alpha: 0.2),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          // 筛选标签条
          Row(
            children: [
              _filterChip('全部', 'all', _reminders.length),
              const SizedBox(width: 6),
              _filterChip('待完成', 'pending', pending, highlight: true),
              const SizedBox(width: 6),
              _filterChip('已完成', 'done', done),
            ],
          ),
          const SizedBox(height: 10),
          // 筛选后的提醒列表
          if (filtered.isEmpty)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 40),
              child: Center(
                child: Column(
                  children: [
                    Icon(
                      _filter == 'pending' ? Icons.check_circle_outline : Icons.inbox_outlined,
                      size: 48,
                      color: const Color(0xFFB5BCC8),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _filter == 'pending' ? '全部已完成，真棒！' : '暂无记录',
                      style: const TextStyle(fontSize: 13, color: Color(0xFF9AA5B5)),
                    ),
                  ],
                ),
              ),
            )
          else
            ...filtered.map((r) => _reminderCard(r)),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF4E5),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.info_outline, size: 14, color: Color(0xFFE08E00)),
                SizedBox(width: 6),
                Expanded(
                  child: Text(
                    '到点将自动提醒服药，并可通知家人协助提醒。用药需遵医嘱，请勿自行调整剂量。',
                    style: TextStyle(
                      fontSize: 11,
                      color: Color(0xFF8A5A00),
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

  // 筛选标签
  Widget _filterChip(String label, String value, int count, {bool highlight = false}) {
    final sel = _filter == value;
    final color = highlight ? const Color(0xFFE5484D) : const Color(0xFF2E7CF6);
    return GestureDetector(
      onTap: () => setState(() => _filter = value),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: sel ? color : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: sel ? color : const Color(0xFFE6EAF0)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: sel ? Colors.white : const Color(0xFF6B7685),
              ),
            ),
            const SizedBox(width: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 0),
              decoration: BoxDecoration(
                color: sel ? Colors.white.withValues(alpha: 0.25) : const Color(0xFFF5F7FA),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                '$count',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: sel ? Colors.white : const Color(0xFF9AA5B5),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _reminderCard(MedReminder r) {
    return Dismissible(
      key: ValueKey(r.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        margin: const EdgeInsets.only(bottom: 8),
        decoration: BoxDecoration(
          color: const Color(0xFFE5484D),
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      onDismissed: (_) => _deleteReminder(r),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: r.taken ? const Color(0xFFE8F8EE) : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: r.taken
                ? const Color(0xFF22C55E).withValues(alpha: 0.3)
                : const Color(0xFFE6EAF0),
          ),
        ),
        child: Row(
          children: [
            // 时间
            Container(
              width: 52,
              padding: const EdgeInsets.symmetric(vertical: 6),
              decoration: BoxDecoration(
                color: r.taken
                    ? const Color(0xFF22C55E)
                    : const Color(0xFF2E7CF6),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                children: [
                  Text(
                    r.time,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            // 信息
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 5,
                          vertical: 1,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF5F7FA),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          r.member,
                          style: const TextStyle(
                            fontSize: 10,
                            color: Color(0xFF6B7685),
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        r.medicine,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: r.taken
                              ? const Color(0xFF1A7E3D)
                              : const Color(0xFF1F2733),
                          decoration: r.taken
                              ? TextDecoration.lineThrough
                              : null,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        r.dose,
                        style: TextStyle(
                          fontSize: 12,
                          color: r.taken
                              ? const Color(0xFF1A7E3D)
                              : const Color(0xFF6B7685),
                          decoration: r.taken
                              ? TextDecoration.lineThrough
                              : null,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    r.note,
                    style: const TextStyle(
                      fontSize: 11,
                      color: Color(0xFF9AA5B5),
                    ),
                  ),
                  if (r.taken)
                    const Padding(
                      padding: EdgeInsets.only(top: 2),
                      child: Text(
                        '已服药 ✓',
                        style: TextStyle(
                          fontSize: 10,
                          color: Color(0xFF1A7E3D),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            // 操作
            IconButton(
              icon: Icon(
                r.taken ? Icons.check_circle : Icons.radio_button_unchecked,
                color: r.taken
                    ? const Color(0xFF22C55E)
                    : const Color(0xFF9AA5B5),
                size: 22,
              ),
              onPressed: () => _toggleTaken(r),
              tooltip: r.taken ? '取消已服' : '标记已服',
            ),
            IconButton(
              icon: const Icon(
                Icons.family_restroom,
                color: Color(0xFFE08E00),
                size: 18,
              ),
              onPressed: () => _notifyFamily(r),
              tooltip: '通知家人提醒',
            ),
          ],
        ),
      ),
    );
  }
}
