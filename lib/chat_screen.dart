// 雪宝医生问诊助手：聊天对话 + 报告整理 + 中医调养入口
// 功能：聊天对话 + 体检报告粘贴/加载演示 + 结构化解读 + 多轮追问

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'ai_service.dart';
import 'report_parser.dart';
import 'tongue_screen.dart';
import 'constitution_screen.dart';
import 'app_bus.dart';

enum _MsgFrom { xuebao, user }

class _Msg {
  final _MsgFrom from;
  final String text;
  final bool loading;
  final bool shareable; // 是否可转发到家族群（仅报告解读类）
  const _Msg(
    this.from,
    this.text, {
    this.loading = false,
    this.shareable = false,
  });
}

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _controller = TextEditingController();
  final _scroll = ScrollController();
  final _msgs = <_Msg>[
    const _Msg(
      _MsgFrom.xuebao,
      '你好，我是雪宝问诊。\n\n'
      '我可以帮你把健康信息整理成每日调养线索：\n'
      '• 整理体检报告，标出需要复查和观察的项目\n'
      '• 记录舌象和问诊自评，只做生活调养提示\n'
      '• 把今日调养任务同步给家人一起完成\n\n'
      '这里不做诊断、不开方；如果指标持续异常或身体不适，请及时就医。',
    ),
  ];
  bool _sending = false;

  @override
  void dispose() {
    _controller.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _push(_Msg m) {
    setState(() => _msgs.add(m));
    _after();
  }

  void _setLast(_Msg m) {
    setState(() {
      _msgs[_msgs.length - 1] = m;
    });
    _after();
  }

  void _after() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(
          _scroll.position.maxScrollExtent,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _send() async {
    final text = _controller.text.trim();
    if (text.isEmpty || _sending) return;
    _controller.clear();
    _push(_Msg(_MsgFrom.user, text));
    setState(() => _sending = true);
    _push(const _Msg(_MsgFrom.xuebao, '正在分析…', loading: true));

    // 简单分流：如果输入像体检报告（含多个数值行），走报告解读；否则走问答
    String reply;
    bool shareable = false;
    if (_looksLikeReport(text)) {
      final report = ReportParser.parse(text);
      if (report.items.isEmpty) {
        reply =
            '我没能在输入中识别出体检指标，请检查格式或点"加载演示报告"试一下。\n\n格式参考：项目名  数值  单位  参考区间  ↑/↓';
      } else {
        reply = await AiService.interpretReport(report);
        shareable = true;
      }
    } else {
      reply = await AiService.answerQuestion(text, []);
    }

    _setLast(_Msg(_MsgFrom.xuebao, reply, shareable: shareable));
    setState(() => _sending = false);
  }

  bool _looksLikeReport(String t) {
    // 含 3 行以上"数字"行的，判为报告
    final lines = t.split(RegExp(r'[\r\n]+'));
    int numLines = 0;
    for (final l in lines) {
      if (RegExp(r'\d+(\.\d+)?').hasMatch(l)) numLines++;
    }
    return numLines >= 3;
  }

  Future<void> _loadDemo() async {
    if (_sending) return;
    _push(_Msg(_MsgFrom.user, '（已加载演示体检报告）'));
    setState(() => _sending = true);
    _push(const _Msg(_MsgFrom.xuebao, '正在解读演示报告…', loading: true));

    final report = ReportParser.parse(DemoReport.text);
    final reply = await AiService.interpretReport(report);
    _setLast(_Msg(_MsgFrom.xuebao, reply, shareable: true));
    setState(() => _sending = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
          tooltip: '返回',
        ),
        title: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 16,
              backgroundColor: Colors.white,
              child: Text(
                '雪',
                style: TextStyle(fontSize: 16, color: Color(0xFF168A5B)),
              ),
            ),
            SizedBox(width: 8),
            Text(
              '雪宝问诊',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
            ),
          ],
        ),
        backgroundColor: const Color(0xFF168A5B),
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline),
            onPressed: _showAbout,
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // 顶部模块提示条
            Container(
              width: double.infinity,
              color: const Color(0xFFEAF1FF),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              child: const Text(
                '每日问诊 · 舌象观察 · 调养复盘',
                style: TextStyle(fontSize: 11, color: Color(0xFF168A5B)),
              ),
            ),
            // 消息列表
            Expanded(
              child: ListView.builder(
                controller: _scroll,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                itemCount: _msgs.length,
                itemBuilder: (_, i) => _bubble(_msgs[i]),
              ),
            ),
            // 快捷操作
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 4),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    OutlinedButton.icon(
                      onPressed: _sending ? null : _loadDemo,
                      icon: const Icon(Icons.description_outlined, size: 16),
                      label: const Text('演示报告', style: TextStyle(fontSize: 12)),
                    ),
                    const SizedBox(width: 8),
                    OutlinedButton.icon(
                      onPressed: _sending ? null : _pasteReport,
                      icon: const Icon(Icons.content_paste, size: 16),
                      label: const Text('粘贴报告', style: TextStyle(fontSize: 12)),
                    ),
                    const SizedBox(width: 8),
                    OutlinedButton.icon(
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const TongueScreen()),
                      ),
                      icon: const Icon(Icons.camera_alt_outlined, size: 16),
                      label: const Text(
                        '舌诊/问诊',
                        style: TextStyle(fontSize: 12),
                      ),
                    ),
                    const SizedBox(width: 8),
                    OutlinedButton.icon(
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const ConstitutionScreen(),
                        ),
                      ),
                      icon: const Icon(Icons.spa_outlined, size: 16),
                      label: const Text('中医体质', style: TextStyle(fontSize: 12)),
                    ),
                  ],
                ),
              ),
            ),
            // 快捷症状演示（演示急症红旗 + 风险分级）
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 6),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _quickChip('胸痛胸闷', urgent: true),
                    const SizedBox(width: 6),
                    _quickChip('头痛'),
                    const SizedBox(width: 6),
                    _quickChip('乏力头晕'),
                    const SizedBox(width: 6),
                    _quickChip('血糖偏高'),
                  ],
                ),
              ),
            ),
            // 输入栏
            Container(
              padding: const EdgeInsets.fromLTRB(12, 4, 8, 8),
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(top: BorderSide(color: Color(0xFFE6EAF0))),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      maxLines: 4,
                      minLines: 1,
                      textInputAction: TextInputAction.send,
                      decoration: const InputDecoration(
                        hintText: '输入健康问题，或粘贴体检报告…',
                        hintStyle: TextStyle(
                          color: Color(0xFF9AA5B5),
                          fontSize: 14,
                        ),
                        border: InputBorder.none,
                      ),
                      onSubmitted: (_) => _send(),
                    ),
                  ),
                  IconButton(
                    onPressed: _sending ? null : _send,
                    icon: const Icon(Icons.send),
                    color: const Color(0xFF168A5B),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _bubble(_Msg m) {
    final isMe = m.from == _MsgFrom.user;
    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 5),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.86,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: isMe ? const Color(0xFF2E7CF6) : Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(14),
            topRight: const Radius.circular(14),
            bottomLeft: Radius.circular(isMe ? 14 : 4),
            bottomRight: Radius.circular(isMe ? 4 : 14),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: m.loading
            ? const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: 14,
                    height: 14,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Color(0xFF2E7CF6),
                    ),
                  ),
                  SizedBox(width: 8),
                  Text(
                    '正在分析…',
                    style: TextStyle(fontSize: 13, color: Color(0xFF6B7685)),
                  ),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  SelectableText(
                    m.text,
                    style: TextStyle(
                      fontSize: 14,
                      height: 1.5,
                      color: isMe ? Colors.white : const Color(0xFF1F2733),
                    ),
                  ),
                  if (m.shareable && !isMe) ...[
                    const SizedBox(height: 8),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton.icon(
                        onPressed: () => _shareToFamily(m.text),
                        icon: const Icon(Icons.share_outlined, size: 12),
                        label: const Text(
                          '转发到家族群',
                          style: TextStyle(fontSize: 11),
                        ),
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          foregroundColor: const Color(0xFF2E7CF6),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
      ),
    );
  }

  void _pasteReport() async {
    final data = await Clipboard.getData('text/plain');
    if (data?.text != null && data!.text!.isNotEmpty) {
      _controller.text = data.text!;
      _send();
    } else {
      _push(const _Msg(_MsgFrom.xuebao, '剪贴板没有内容，请先复制体检报告文本，或点"加载演示报告"。'));
    }
  }

  /// 报告整理结果转发到家族群（通过 AppBus 投递）
  void _shareToFamily(String fullText) {
    // 提取摘要：取前 2 行 + 异常项数
    final lines = fullText
        .split('\n')
        .where((l) => l.trim().isNotEmpty)
        .toList();
    String summary = lines.isNotEmpty ? lines.first : '体检报告解读';
    if (lines.length > 1) summary = lines.take(2).join('\n');

    AppBus.instance.shareToFamily(
      SharedMsg(
        SharedMsgType.aiReport,
        '体检报告整理',
        summary.length > 120 ? '${summary.substring(0, 120)}…' : summary,
        '完整内容已保存在问诊助手对话中，仅用于复查和生活管理参考。',
        const Color(0xFF168A5B),
      ),
    );

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('已转发到「相亲相爱一家人」家族群'),
        duration: Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Widget _quickChip(String text, {bool urgent = false}) {
    return ActionChip(
      label: Text(
        text,
        style: TextStyle(
          fontSize: 12,
          color: urgent ? const Color(0xFFE5484D) : const Color(0xFF2E7CF6),
        ),
      ),
      avatar: Icon(
        urgent ? Icons.warning_amber_rounded : Icons.chat_bubble_outline,
        size: 14,
        color: urgent ? const Color(0xFFE5484D) : const Color(0xFF2E7CF6),
      ),
      backgroundColor: urgent
          ? const Color(0xFFFFF0F0)
          : const Color(0xFFEAF1FF),
      side: BorderSide(
        color: urgent ? const Color(0xFFFFCDD2) : const Color(0xFFD6E4FF),
      ),
      onPressed: _sending
          ? null
          : () {
              _controller.text = '最近$text，请帮我判断严重程度';
              _send();
            },
    );
  }

  void _showAbout() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('关于雪宝问诊'),
        content: const Text(
          '这是「每日调养」流程里的问诊助手。\n\n'
          '当前能力：\n'
          '• 整理体检报告，提示复查和观察重点\n'
          '• 记录舌象、问诊自评和生活调养计划\n'
          '• 发现急症红旗时提醒及时就医\n\n'
          '所有内容仅用于健康管理参考，不做诊断、不开方。',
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
}
