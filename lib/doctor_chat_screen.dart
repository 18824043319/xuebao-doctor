// 医生端 · 问诊聊天页
// 医生与患者对话：患者描述症状 → 医生回复 + 发诊疗建议卡片
// 医生可快捷提问、发建议、查看患者历史数据

import 'package:flutter/material.dart';
import 'app_bus.dart';
import 'doctor_patient_list.dart' show doctorPatients;

class _DocMsg {
  final String? from; // null=系统卡片
  final String text;
  final String time;
  final bool me; // 医生发的
  final bool patient; // 患者发的
  final SharedMsg? advice; // 诊疗建议卡片
  const _DocMsg({this.from, required this.text, required this.time, this.me = false, this.patient = false, this.advice});
}

// 全局患者聊天记录（内存态，Demo）
final Map<String, List<_DocMsg>> _patientChats = {
  'p1': [
    const _DocMsg(from: '张爸爸', text: '李医生好，我今早测血压146/92，比上周高了一些，还有点头晕。', time: '09:30', patient: true),
    const _DocMsg(from: '医生', text: '收到。服药了吗？几点服的？', time: '09:32', me: true),
    const _DocMsg(from: '张爸爸', text: '吃了，7点空腹吃的缬沙坦80mg。', time: '09:33', patient: true),
  ],
  'p2': [
    const _DocMsg(from: '张爷爷', text: '李医生，空腹血糖6.3，下周要去复查吗？', time: '09:18', patient: true),
    const _DocMsg(from: '医生', text: '是的，下周复查糖化和空腹血糖。最近饮食控制得怎么样？', time: '09:20', me: true),
  ],
  'p3': [
    const _DocMsg(from: '李奶奶', text: '谢谢医生，今天感觉不错，腿也不疼了。', time: '昨天', patient: true),
  ],
  'p4': [
    const _DocMsg(from: '王妈妈', text: '最近睡眠不好，多梦，白天没精神。', time: '昨天', patient: true),
  ],
};

class DoctorChatScreen extends StatefulWidget {
  final dynamic patient; // _Patient，但为避免跨文件私有类型，用 dynamic
  const DoctorChatScreen({super.key, required this.patient});

  @override
  State<DoctorChatScreen> createState() => _DoctorChatScreenState();
}

class _DoctorChatScreenState extends State<DoctorChatScreen> {
  final _ctl = TextEditingController();
  final _scroll = ScrollController();
  late List<_DocMsg> _msgs;

  @override
  void initState() {
    super.initState();
    final id = widget.patient.id as String;
    _msgs = _patientChats[id] ??= [];
  }

  @override
  void dispose() {
    _ctl.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _after() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(_scroll.position.maxScrollExtent, duration: const Duration(milliseconds: 200), curve: Curves.easeOut);
      }
    });
  }

  String _now() {
    final d = DateTime.now();
    return '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
  }

  void _send() {
    final t = _ctl.text.trim();
    if (t.isEmpty) return;
    setState(() {
      _msgs.add(_DocMsg(from: '医生', text: t, time: _now(), me: true));
    });
    _ctl.clear();
    _after();
    // 模拟患者回复
    Future.delayed(const Duration(milliseconds: 1000), () {
      setState(() {
        _msgs.add(_DocMsg(from: widget.patient.name, text: _mockPatientReply(t), time: _now(), patient: true));
      });
      _after();
    });
  }

  String _mockPatientReply(String doctorMsg) {
    if (doctorMsg.contains('药') || doctorMsg.contains('服药')) return '按时吃了，早上7点空腹。';
    if (doctorMsg.contains('头晕') || doctorMsg.contains('症状')) return '今早头晕明显，休息后稍好。';
    if (doctorMsg.contains('饮食') || doctorMsg.contains('吃')) return '饮食有控制，少盐少油。';
    if (doctorMsg.contains('运动') || doctorMsg.contains('锻炼')) return '每天快走30分钟。';
    if (doctorMsg.contains('睡眠')) return '最近睡眠不太好，容易醒。';
    if (doctorMsg.contains('复查')) return '好的，我按时去复查。';
    return '好的医生，我明白了。';
  }

  // ============ 医生快捷提问 ============
  void _showQuickAsk() {
    final asks = [
      '今天测量血压了吗？数值是多少？',
      '服药情况如何？有没有漏服？',
      '最近有什么不适症状？',
      '饮食和运动控制得怎么样？',
      '睡眠质量如何？',
      '有没有按时复查？',
    ];
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Padding(padding: EdgeInsets.all(14), child: Text('快捷问诊', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700))),
            const Divider(height: 1),
            ...asks.map((q) => ListTile(
              leading: const Icon(Icons.help_outline, size: 20, color: Color(0xFF168A5B)),
              title: Text(q, style: const TextStyle(fontSize: 13)),
              onTap: () {
                Navigator.pop(context);
                _sendQuickAsk(q);
              },
            )),
          ],
        ),
      ),
    );
  }

  void _sendQuickAsk(String q) {
    setState(() {
      _msgs.add(_DocMsg(from: '医生', text: q, time: _now(), me: true));
    });
    _after();
    Future.delayed(const Duration(milliseconds: 1000), () {
      setState(() {
        _msgs.add(_DocMsg(from: widget.patient.name, text: _mockPatientReply(q), time: _now(), patient: true));
      });
      _after();
    });
  }

  // ============ 发送诊疗建议 ============
  void _showAdviceEditor() {
    showDialog(
      context: context,
      builder: (ctx) {
        final titleCtl = TextEditingController();
        final detailCtl = TextEditingController(text: '建议：\n1. \n2. \n3. ');
        return AlertDialog(
          title: const Text('发送诊疗建议', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          content: SizedBox(
            width: double.maxFinite,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleCtl,
                  decoration: const InputDecoration(
                    labelText: '建议标题',
                    hintText: '如：降压方案调整建议',
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: detailCtl,
                  decoration: const InputDecoration(
                    labelText: '建议详情',
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                  maxLines: 5,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('取消')),
            ElevatedButton(
              onPressed: () {
                if (titleCtl.text.trim().isEmpty) return;
                _sendAdvice(titleCtl.text.trim(), detailCtl.text.trim());
                Navigator.pop(ctx);
              },
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF168A5B), foregroundColor: Colors.white),
              child: const Text('发送'),
            ),
          ],
        );
      },
    );
  }

  void _sendAdvice(String title, String detail) {
    final advice = SharedMsg(SharedMsgType.doctorAdvice, title, detail, '', const Color(0xFF168A5B));
    setState(() {
      _msgs.add(_DocMsg(from: '医生', text: '诊疗建议：$title', time: _now(), me: true, advice: advice));
    });
    _after();
    // 同时推送到家族群
    AppBus.instance.shareToFamily(advice);
    _toast('诊疗建议已发送给患者，并同步到家族群');
  }

  // ============ 查看患者历史数据 ============
  void _showPatientData() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (_) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        maxChildSize: 0.9,
        minChildSize: 0.3,
        expand: false,
        builder: (_, controller) => Column(children: [
          Container(width: 40, height: 4, margin: const EdgeInsets.symmetric(vertical: 8), decoration: BoxDecoration(color: const Color(0xFFE6EAF0), borderRadius: BorderRadius.circular(2))),
          Padding(padding: const EdgeInsets.all(14), child: Row(children: [
            CircleAvatar(backgroundColor: widget.patient.color, child: Text(widget.patient.avatar, style: const TextStyle(color: Colors.white))),
            const SizedBox(width: 10),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('${widget.patient.name} · 健康历史', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
              Text(widget.patient.mainIssue, style: const TextStyle(fontSize: 12, color: Color(0xFF9AA5B5))),
            ])),
          ])),
          const Divider(height: 1),
          Expanded(child: ListView.builder(
            controller: controller,
            padding: const EdgeInsets.all(12),
            itemCount: widget.patient.history.length,
            itemBuilder: (_, i) {
              final h = widget.patient.history[i];
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8)),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(h.time, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF2E7CF6))),
                  const SizedBox(height: 6),
                  Row(children: [
                    _dataTag('血压', '${h.sys}/${h.dia}', const Color(0xFFE5484D)),
                    _dataTag('心率', h.hr, const Color(0xFF2E7CF6)),
                    if (h.glucose != null) _dataTag('血糖', h.glucose!, const Color(0xFFE08E00)),
                  ]),
                ]),
              );
            },
          )),
        ]),
      ),
    );
  }

  Widget _dataTag(String k, String v, Color c) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Text('$k ', style: const TextStyle(fontSize: 11, color: Color(0xFF9AA5B5))),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
          decoration: BoxDecoration(color: c.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(4)),
          child: Text(v, style: TextStyle(fontSize: 11, color: c, fontWeight: FontWeight.w600)),
        ),
      ]),
    );
  }

  void _toast(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg), duration: const Duration(seconds: 2), behavior: SnackBarBehavior.floating));
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.patient;
    return Scaffold(
      backgroundColor: const Color(0xFFEDEDED),
      appBar: AppBar(
        title: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(p.name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
          Text('${p.gender} · ${p.age}岁 · ${p.mainIssue}', style: const TextStyle(fontSize: 11, color: Colors.white70)),
        ]),
        backgroundColor: const Color(0xFF168A5B),
        foregroundColor: Colors.white,
        leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => Navigator.pop(context)),
        actions: [
          IconButton(icon: const Icon(Icons.history_outlined, size: 20), onPressed: _showPatientData, tooltip: '健康历史'),
        ],
      ),
      body: Column(children: [
        // 患者风险提示条
        Container(
          width: double.infinity,
          color: p.riskLevel == 2 ? const Color(0xFFFFF0F0) : (p.riskLevel == 1 ? const Color(0xFFFFF4E5) : const Color(0xFFE8F8EE)),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(children: [
            Icon(Icons.info_outline, size: 16, color: p.riskLevel == 2 ? const Color(0xFFE5484D) : (p.riskLevel == 1 ? const Color(0xFFE08E00) : const Color(0xFF22C55E))),
            const SizedBox(width: 6),
            Expanded(child: Text(
              p.riskLevel == 2 ? '高危患者，建议加强监测频率' : (p.riskLevel == 1 ? '需关注，建议2周复查' : '指标稳定，继续维持'),
              style: TextStyle(fontSize: 12, color: p.riskLevel == 2 ? const Color(0xFFE5484D) : (p.riskLevel == 1 ? const Color(0xFF8A5A00) : const Color(0xFF1A7E3D))),
            )),
          ]),
        ),
        // 消息列表
        Expanded(child: ListView.builder(
          controller: _scroll,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          itemCount: _msgs.length,
          itemBuilder: (_, i) {
            final m = _msgs[i];
            if (m.advice != null) return _adviceBubble(m);
            return _bubble(m);
          },
        )),
        // 输入栏
        Container(
          padding: const EdgeInsets.fromLTRB(6, 6, 6, 8),
          decoration: const BoxDecoration(color: Color(0xFFF7F7F7), border: Border(top: BorderSide(color: Color(0xFFD9D9D9)))),
          child: Row(children: [
            IconButton(onPressed: _showQuickAsk, icon: const Icon(Icons.help_outline, color: Color(0xFF168A5B), size: 26), tooltip: '快捷问诊'),
            IconButton(onPressed: _showAdviceEditor, icon: const Icon(Icons.edit_document, color: Color(0xFF168A5B), size: 24), tooltip: '发诊疗建议'),
            Expanded(
              child: Container(
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(6)),
                child: TextField(
                  controller: _ctl,
                  decoration: const InputDecoration(
                    hintText: '回复患者…',
                    hintStyle: TextStyle(color: Color(0xFF9AA5B5), fontSize: 14),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                    isDense: true,
                  ),
                  style: const TextStyle(fontSize: 14),
                  onSubmitted: (_) => _send(),
                ),
              ),
            ),
            const SizedBox(width: 4),
            IconButton(onPressed: _send, icon: const Icon(Icons.send, color: Color(0xFF168A5B), size: 24)),
          ]),
        ),
      ]),
    );
  }

  Widget _bubble(_DocMsg m) {
    final isMe = m.me;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!isMe) CircleAvatar(radius: 16, backgroundColor: widget.patient.color, child: Text(widget.patient.avatar, style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600))),
          if (!isMe) const SizedBox(width: 8),
          Flexible(child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.7),
            decoration: BoxDecoration(
              color: isMe ? const Color(0xFF95EC69) : Colors.white,
              borderRadius: BorderRadius.only(
                topLeft: const Radius.circular(4),
                topRight: const Radius.circular(4),
                bottomLeft: Radius.circular(isMe ? 4 : 0),
                bottomRight: Radius.circular(isMe ? 0 : 4),
              ),
            ),
            child: SelectableText(m.text, style: const TextStyle(fontSize: 14, height: 1.5, color: Color(0xFF1F2733))),
          )),
          if (isMe) const SizedBox(width: 8),
          if (isMe) const CircleAvatar(radius: 16, backgroundColor: Color(0xFF168A5B), child: Text('医', style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600))),
        ],
      ),
    );
  }

  Widget _adviceBubble(_DocMsg m) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Flexible(child: Container(
            constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.8),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(4), border: Border.all(color: const Color(0xFFCBEFD8), width: 1)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: const BoxDecoration(color: Color(0xFFE8F8EE), borderRadius: BorderRadius.only(topLeft: Radius.circular(3), topRight: Radius.circular(3))),
                child: Row(children: const [
                  Icon(Icons.medical_services, size: 14, color: Color(0xFF168A5B)),
                  SizedBox(width: 4),
                  Text('诊疗建议', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Color(0xFF168A5B))),
                ]),
              ),
              Padding(padding: const EdgeInsets.all(10), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(m.advice!.title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Color(0xFF1F2733))),
                const SizedBox(height: 6),
                Text(m.advice!.summary, style: const TextStyle(fontSize: 13, height: 1.5, color: Color(0xFF1F2733))),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(color: const Color(0xFFE8F8EE), borderRadius: BorderRadius.circular(4)),
                  child: const Text('已同步至患者家族群', style: TextStyle(fontSize: 10, color: Color(0xFF168A5B))),
                ),
              ])),
            ]),
          )),
          const SizedBox(width: 8),
          const CircleAvatar(radius: 16, backgroundColor: Color(0xFF168A5B), child: Text('医', style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600))),
        ],
      ),
    );
  }
}
